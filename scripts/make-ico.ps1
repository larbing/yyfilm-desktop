# scripts/make-ico.ps1 — 应用图标与 yaoyao 站点品牌一致：
# 主色 #d97757 圆角方块（app.css --pri）+ 白色描边圆角矩形内嵌实心播放三角
# （同 saxum-apps/yaoyao web/src/routes/+layout.svelte 的 .logo 内联 SVG，24 viewBox）
# 用法：pwsh -NoProfile -File scripts/make-ico.ps1
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot\..

Add-Type -AssemblyName System.Drawing

function New-IconBitmap([int]$size) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $s = $size / 128.0   # 设计坐标系 128

    # 圆角方块底：站点 .logo 同款主色 #d97757，圆角比例同 .logo（9/28 → 128 系约 41）
    $r = 41 * $s
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = $r * 2
    $path.AddArc(0, 0, $d, $d, 180, 90)
    $path.AddArc($size - $d, 0, $d, $d, 270, 90)
    $path.AddArc($size - $d, $size - $d, $d, $d, 0, 90)
    $path.AddArc(0, $size - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    $bg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(0xD9, 0x77, 0x57))
    $g.FillPath($bg, $path)

    # 前景：品牌图形等比绘制。svg 占 .logo 方块 17/28 ≈ 60.7%，此处取 78/128，居中；
    # 24 viewBox 坐标 → 128 设计系：x' = 25 + x*3.25（缩放 k=3.25，偏移 ox=(128-78)/2），
    # 再统一乘 $s 换算到目标位图尺寸。

    # <rect x="2" y="4" width="20" height="16" rx="3" />（描边宽 2 → 6.5）
    $rx = (25 + 2 * 3.25) * $s   # 31.5
    $ry = (25 + 4 * 3.25) * $s   # 38
    $rw = 20 * 3.25 * $s         # 65
    $rh = 16 * 3.25 * $s         # 52
    $rr = 3 * 3.25 * $s          # 9.75
    $rp = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d2 = $rr * 2
    $rp.AddArc($rx, $ry, $d2, $d2, 180, 90)
    $rp.AddArc($rx + $rw - $d2, $ry, $d2, $d2, 270, 90)
    $rp.AddArc($rx + $rw - $d2, $ry + $rh - $d2, $d2, $d2, 0, 90)
    $rp.AddArc($rx, $ry + $rh - $d2, $d2, $d2, 90, 90)
    $rp.CloseFigure()
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::White, (2 * 3.25 * $s))
    $pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
    $g.DrawPath($pen, $rp)

    # <path d="M10 9.5v5l4.5-2.5z" fill="currentColor" stroke="none" />（实心三角）
    $tri = @(
        (New-Object System.Drawing.PointF(((25 + 10 * 3.25) * $s), ((25 + 9.5 * 3.25) * $s))),
        (New-Object System.Drawing.PointF(((25 + 10 * 3.25) * $s), ((25 + 14.5 * 3.25) * $s))),
        (New-Object System.Drawing.PointF(((25 + 14.5 * 3.25) * $s), ((25 + 12 * 3.25) * $s)))
    )
    $g.FillPolygon([System.Drawing.Brushes]::White, $tri)

    $g.Dispose()
    return $bmp
}

$sizes = @(16, 24, 32, 48, 64, 128, 256)
$pngs = @()
foreach ($sz in $sizes) {
    $big = New-IconBitmap 256
    $bmp = if ($sz -eq 256) { $big } else {
        $small = New-Object System.Drawing.Bitmap($sz, $sz)
        $g = [System.Drawing.Graphics]::FromImage($small)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.DrawImage($big, 0, 0, $sz, $sz)
        $g.Dispose(); $big.Dispose()
        $small
    }
    $ms = New-Object System.IO.MemoryStream
    $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
    $pngs += , @{ Size = $sz; Data = $ms.ToArray() }
}

# 打包 ICO：6 字节头 + 每尺寸 16 字节目录项 + PNG 数据（Vista+ 支持 PNG 压缩项）
$out = New-Object System.IO.MemoryStream
$bw = New-Object System.IO.BinaryWriter($out)
$bw.Write([uint16]0); $bw.Write([uint16]1); $bw.Write([uint16]$pngs.Count)
$offset = 6 + 16 * $pngs.Count
foreach ($p in $pngs) {
    $dim = if ($p.Size -ge 256) { 0 } else { $p.Size }
    $bw.Write([byte]$dim); $bw.Write([byte]$dim); $bw.Write([byte]0); $bw.Write([byte]0)
    $bw.Write([uint16]1); $bw.Write([uint16]32)
    $bw.Write([uint32]$p.Data.Length); $bw.Write([uint32]$offset)
    $offset += $p.Data.Length
}
foreach ($p in $pngs) { $bw.Write($p.Data) }
$bw.Flush()
New-Item -ItemType Directory -Force "$PWD\desktop\assets" | Out-Null
[System.IO.File]::WriteAllBytes("$PWD\desktop\assets\icon.ico", $out.ToArray())

# 预览：256 位图直接导出 PNG（与 ico 同源，供人工核对，不入库）
$pv = New-IconBitmap 256
$pv.Save("$env:TEMP\yyfilm-icon-preview.png", [System.Drawing.Imaging.ImageFormat]::Png)
$pv.Dispose()

Write-Host ">> 已生成 desktop\assets\icon.ico ($((Get-Item desktop\assets\icon.ico).Length) 字节, $($pngs.Count) 个尺寸)";
Write-Host ">> 预览: $env:TEMP\yyfilm-icon-preview.png"
