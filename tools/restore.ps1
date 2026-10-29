<#
.SYNOPSIS
  Lista los backups o vuelve a uno de ellos.

.EXAMPLE
  tools\restore.ps1 -List                 # muestra los backups disponibles
  tools\restore.ps1 -Number 3             # extrae el backup 3 en restored\0003 (NO toca el proyecto)
  tools\restore.ps1 -Number 3 -InPlace    # vuelve el proyecto a ese estado (antes hace un backup de seguridad)

  Despues de un -InPlace conviene cerrar Godot y reabrir el proyecto (o Proyecto > Recargar proyecto actual).
#>
param(
	[int]$Number = 0,
	[switch]$List,
	[switch]$InPlace
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$backupDir = Join-Path $root "backups"
$exclude = @(".godot", "build", "backups", "restored", ".git")

if ($List -or $Number -le 0) {
	$zips = @(Get-ChildItem -LiteralPath $backupDir -Filter "*.zip" -ErrorAction SilentlyContinue | Sort-Object Name)
	if ($zips.Count -eq 0) { Write-Host "No hay backups todavia."; return }
	Write-Host "Backups disponibles:"
	foreach ($z in $zips) {
		Write-Host ("  {0}  ({1} KB)" -f $z.Name, [math]::Round($z.Length / 1KB))
	}
	Write-Host ""
	Write-Host "Para volver: tools\restore.ps1 -Number N [-InPlace]   (detalle en backups\INDEX.md)"
	return
}

$zip = Get-ChildItem -LiteralPath $backupDir -Filter ("{0:D4}_*.zip" -f $Number) -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $zip) { throw ("No existe el backup {0:D4}. Usa -List para ver los disponibles." -f $Number) }

$temp = Join-Path $env:TEMP ("office-restore-" + [guid]::NewGuid().ToString("N"))
Expand-Archive -LiteralPath $zip.FullName -DestinationPath $temp -Force

if (-not $InPlace) {
	$dest = Join-Path $root ("restored\{0:D4}" -f $Number)
	if (Test-Path -LiteralPath $dest) { Remove-Item -Recurse -Force -LiteralPath $dest }
	New-Item -ItemType Directory -Force -Path (Split-Path -Parent $dest) | Out-Null
	Move-Item -LiteralPath $temp -Destination $dest
	Write-Host ("Backup {0:D4} extraido en: {1}" -f $Number, $dest)
	Write-Host "El proyecto actual NO se modifico. Abri esa carpeta en Godot para revisarla, o usa -InPlace para volver a ese estado."
	return
}

# Restauracion en el lugar: primero una copia de seguridad del estado actual
& (Join-Path $PSScriptRoot "backup.ps1") -Message ("seguridad antes de restaurar {0:D4}" -f $Number)

$inZip = @(Get-ChildItem -Force -LiteralPath $temp | ForEach-Object { $_.Name })

# Lo que hoy existe y el backup no tenia, se elimina (menos tools, cache y backups)
foreach ($item in (Get-ChildItem -Force -LiteralPath $root)) {
	if ($exclude -contains $item.Name -or $item.Name -eq "tools") { continue }
	if ($inZip -notcontains $item.Name) {
		Remove-Item -Recurse -Force -LiteralPath $item.FullName
	}
}
# Lo que tenia el backup se reemplaza (tools no se toca para no pisar este script)
foreach ($item in (Get-ChildItem -Force -LiteralPath $temp)) {
	if ($item.Name -eq "tools") { continue }
	$target = Join-Path $root $item.Name
	if (Test-Path -LiteralPath $target) { Remove-Item -Recurse -Force -LiteralPath $target }
	Copy-Item -Recurse -Force -LiteralPath $item.FullName -Destination $target
}
Remove-Item -Recurse -Force -LiteralPath $temp

& (Join-Path $PSScriptRoot "backup.ps1") -Message ("restaurado al estado del backup {0:D4}" -f $Number)
Write-Host ("Proyecto restaurado al backup {0:D4}. Cerra Godot y reabri el proyecto (o Proyecto > Recargar proyecto actual)." -f $Number)
