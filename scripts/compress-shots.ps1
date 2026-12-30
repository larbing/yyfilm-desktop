# compress-shots.ps1 — PNG 截图批量压缩为 JPEG（README/文档体积友好）
# 用法：pwsh -File scripts/compress-shots.ps1 -Src a.png,b.png -Dst a.jpg,b.jpg [-Quality 82]
#       Src 与 Dst 数量需一致，一一对应。
param(
    [Parameter(Mandatory)] [string[]]$Src,
    [Parameter(Mandatory)] [string[]]$Dst,
    [int]$Quality = 82
)

$ErrorActionPreference = 'Stop'
if ($Src.Count -ne $Dst.Count) { throw "Src 与 Dst 数量不一致（$($Src.Count) vs $($Dst.Count)）" }
Add-Type -AssemblyName System.Drawing

# JPEG 编码器 + quality 参数
$codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
$ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
$ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [long]$Quality)

for ($i = 0; $i -lt $Src.Count; $i++) {
    $src = Get-Item $Src[$i]
    $img = [System.Drawing.Image]::FromFile($src.FullName)
    try {
        $img.Save($Dst[$i], $codec, $ep)
        $dst = Get-Item $Dst[$i]
        '{0,-14} {1,6:N0} KB -> {2,5:N0} KB   ({3}x{4})' -f (Split-Path $Dst[$i] -Leaf), ($src.Length/1KB), ($dst.Length/1KB), $img.Width, $img.Height
    } finally {
        $img.Dispose()
    }
}
