<#
.SYNOPSIS
  Crea un backup numerado del proyecto: un .zip en backups/ + un commit git local con su etiqueta.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tools\backup.ps1 -Message "antes: sumar nivel 4"

  Se hace uno ANTES de tocar algo y otro DESPUES. Para volver atras: tools\restore.ps1
#>
param(
	[Parameter(Mandatory = $true)][string]$Message
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$backupDir = Join-Path $root "backups"
# Cosas que NO se copian: cache del editor, builds, los propios backups y el repo git.
$exclude = @(".godot", "build", "backups", "restored", ".git")

New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

# Numero siguiente (0001, 0002, ...)
$numbers = @(Get-ChildItem -LiteralPath $backupDir -Filter "*.zip" -ErrorAction SilentlyContinue | ForEach-Object {
		if ($_.Name -match '^(\d{4})_') { [int]$Matches[1] }
	})
$next = 1
if ($numbers.Count -gt 0) { $next = [int](($numbers | Measure-Object -Maximum).Maximum) + 1 }

$slug = ($Message.ToLower() -replace '[^a-z0-9]+', '-').Trim('-')
if ($slug.Length -gt 40) { $slug = $slug.Substring(0, 40).Trim('-') }
if ([string]::IsNullOrEmpty($slug)) { $slug = "backup" }
$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$name = "{0:D4}_{1}_{2}.zip" -f $next, $stamp, $slug
$zipPath = Join-Path $backupDir $name

$items = @(Get-ChildItem -Force -LiteralPath $root | Where-Object { $exclude -notcontains $_.Name } | ForEach-Object { $_.FullName })
Compress-Archive -LiteralPath $items -DestinationPath $zipPath -CompressionLevel Optimal

# Commit y etiqueta en el git local (si existe)
$commit = "-"
if ((Test-Path -LiteralPath (Join-Path $root ".git")) -and (Get-Command git -ErrorAction SilentlyContinue)) {
	Push-Location $root
	$ErrorActionPreference = "Continue"
	try {
		git add -A 2>$null | Out-Null
		git commit --allow-empty -q -m ("[backup {0:D4}] {1}" -f $next, $Message) 2>$null | Out-Null
		$commit = (git rev-parse --short HEAD 2>$null | Out-String).Trim()
		git tag -f ("backup-{0:D4}" -f $next) 2>$null | Out-Null
	}
	finally {
		$ErrorActionPreference = "Stop"
		Pop-Location
	}
}

# Indice legible
$indexPath = Join-Path $backupDir "INDEX.md"
if (-not (Test-Path -LiteralPath $indexPath)) {
	Set-Content -LiteralPath $indexPath -Encoding UTF8 -Value @(
		"# Indice de backups",
		"",
		"Cada fila es un punto al que se puede volver con ``tools\restore.ps1 -Number N``.",
		"",
		"| N | Fecha | Mensaje | Archivo | Commit | KB |",
		"|---|---|---|---|---|---|"
	)
}
$kb = [math]::Round((Get-Item -LiteralPath $zipPath).Length / 1KB)
$date = Get-Date -Format "yyyy-MM-dd HH:mm"
$line = "| {0:D4} | {1} | {2} | {3} | {4} | {5} |" -f $next, $date, ($Message -replace '\|', '/'), $name, $commit, $kb
Add-Content -LiteralPath $indexPath -Encoding UTF8 -Value $line

Write-Host ("Backup {0:D4} creado: {1} ({2} KB) commit {3}" -f $next, $name, $kb, $commit)
