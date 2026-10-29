# Junta assets/icon/icon_<tamaño>.png en un icon.ico con varios tamaños (PNG dentro del ICO).
$sizes = 16, 32, 48, 64, 128, 256
$root = Join-Path $PSScriptRoot "..\assets\icon"
$images = foreach ($s in $sizes) { ,[IO.File]::ReadAllBytes((Join-Path $root "icon_$s.png")) }
$ms = New-Object IO.MemoryStream
$w = New-Object IO.BinaryWriter($ms)
$w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $dim = if ($sizes[$i] -ge 256) { 0 } else { $sizes[$i] }
    $w.Write([byte]$dim); $w.Write([byte]$dim); $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]$images[$i].Length); $w.Write([uint32]$offset)
    $offset += $images[$i].Length
}
foreach ($img in $images) { $w.Write($img) }
[IO.File]::WriteAllBytes((Join-Path $root "icon.ico"), $ms.ToArray())
