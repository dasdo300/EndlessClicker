Add-Type -AssemblyName System.Drawing

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$imgDir = Join-Path $root 'Assets'
New-Item -ItemType Directory -Force -Path $imgDir | Out-Null

function New-Canvas($size) {
    $bmp = New-Object System.Drawing.Bitmap($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)
    return @{ bmp = $bmp; g = $g }
}

function Save-Png($c, $name) {
    $path = Join-Path $imgDir $name
    $c.bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $c.g.Dispose()
    $c.bmp.Dispose()
    Write-Output "saved $path"
    return $path
}

function C($hex) { [System.Drawing.ColorTranslator]::FromHtml($hex) }

# ---------- 1. cookie ----------
$c = New-Canvas 512
$g = $c.g
$r = [System.Drawing.Rectangle]::new(48, 48, 416, 416)
$grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($r, (C '#8a5a2b'), (C '#d9a464'), 45)
$g.FillEllipse($grad, $r)
$pen = New-Object System.Drawing.Pen((C '#5f3d1c'), 14)
$pen.LineJoin = [System.Drawing.Drawing2D.LineJoin]::Round
$g.DrawEllipse($pen, $r)
# chocolate chips
$chip = New-Object System.Drawing.SolidBrush((C '#3e2a12'))
$chips = @(@(150,120),@(360,150),@(256,310),@(120,350),@(395,290),@(210,180),@(330,380),@(170,260))
foreach ($p in $chips) { $g.FillEllipse($chip, $p[0], $p[1], 70, 52) }
# shine
$shine = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(170, 255, 255, 255))
$g.FillEllipse($shine, 300, 90, 150, 90)
$g.FillEllipse($shine, 60, 200, 90, 60)
$null = Save-Png $c 'cookie.png'

# ---------- 2. coin ----------
$c = New-Canvas 512
$g = $c.g
$r = [System.Drawing.Rectangle]::new(56, 56, 400, 400)
$grad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($r, (C '#ffe9a8'), (C '#d8b647'), 45)
$g.FillEllipse($grad, $r)
$inner = [System.Drawing.Rectangle]::new(150, 150, 212, 212)
$g2 = New-Object System.Drawing.Drawing2D.LinearGradientBrush($inner, (C '#fff3c4'), (C '#e6c96a'), -45)
$g.FillEllipse($g2, $inner)
$font = New-Object System.Drawing.Font('Segoe UI', 210, [System.Drawing.FontStyle]::Bold)
$sf = New-Object System.Drawing.StringFormat
$sf.Alignment = [System.Drawing.StringAlignment]::Center
$sf.LineAlignment = [System.Drawing.StringAlignment]::Center
$tb = New-Object System.Drawing.SolidBrush((C '#7a5d1f'))
$g.DrawString('$', $font, $tb, (New-Object System.Drawing.RectangleF(0, 40, 512, 460)), $sf)
$shine = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 255, 255, 255))
$g.FillEllipse($shine, 310, 70, 150, 80)
$ed = New-Object System.Drawing.Pen((C '#8a6b1f'), 10)
$g.DrawEllipse($ed, $r)
$null = Save-Png $c 'coin.png'

# ---------- 3. cursor ----------
$c = New-Canvas 512
$g = $c.g
$pts = @(
    (New-Object System.Drawing.Point(150, 100)),
    (New-Object System.Drawing.Point(330, 270)),
    (New-Object System.Drawing.Point(262, 278)),
    (New-Object System.Drawing.Point(266, 419)),
    (New-Object System.Drawing.Point(226, 419)),
    (New-Object System.Drawing.Point(222, 286)),
    (New-Object System.Drawing.Point(158, 216))
)
$white = New-Object System.Drawing.SolidBrush((C '#ffffff'))
$blue = New-Object System.Drawing.Pen((C '#2563eb'), 12)
$g.FillPolygon($white, $pts)
$g.DrawPolygon($blue, $pts)
$dot = New-Object System.Drawing.SolidBrush((C '#2563eb'))
$g.FillEllipse($dot, 330, 130, 46, 46)
$null = Save-Png $c 'cursor.png'

# ---------- 4. factory ----------
$c = New-Canvas 512
$g = $c.g
$gr = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(0,0,512,512)), (C '#3d4a5c'), (C '#a8b4c2'), 90)
$g.FillRectangle($gr, 0, 0, 512, 512)
# body
$body = New-Object System.Drawing.SolidBrush((C '#6b7684'))
$g.FillRectangle($body, 128, 220, 256, 256)
$roof = New-Object System.Drawing.SolidBrush((C '#4d5662'))
$rpts = @((New-Object System.Drawing.Point(88,220)),(New-Object System.Drawing.Point(256,96)),(New-Object System.Drawing.Point(424,220)))
$g.FillPolygon($roof, $rpts)
# chimney
$ch = New-Object System.Drawing.SolidBrush((C '#3f4650'))
$g.FillRectangle($ch, 300, 110, 70, 110)
# windows
$win = New-Object System.Drawing.SolidBrush((C '#fde68a'))
for ($x = 155; $x -le 350; $x += 95) {
    $g.FillRectangle($win, $x, 300, 56, 80)
    $g.FillRectangle($win, $x, 405, 56, 56)
}
# smoke
$sm = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(160, 150, 150, 165))
$g.FillEllipse($sm, 308, 56, 50, 50)
$g.FillEllipse($sm, 328, 30, 46, 44)
$g.FillEllipse($sm, 300, 14, 40, 38)
$null = Save-Png $c 'factory.png'

# ---------- 5. farm ----------
$c = New-Canvas 512
$g = $c.g
$sky = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(0,0,512,512)), (C '#87ceeb'), (C '#e8f4ea'), 90)
$g.FillRectangle($sky, 0, 0, 512, 512)
# sun
$sun = New-Object System.Drawing.SolidBrush((C '#fde047'))
$g.FillEllipse($sun, 350, 40, 110, 110)
for ($a = 0; $a -lt 360; $a += 45) {
    $rad = $a * [Math]::PI / 180
    $x1 = 405 + [Math]::Cos($rad) * 88; $y1 = 95 + [Math]::Sin($rad) * 88
    $x2 = 405 + [Math]::Cos($rad) * 130; $y2 = 95 + [Math]::Sin($rad) * 130
    $g.DrawLine((New-Object System.Drawing.Pen((C '#fde047'), 8)), $x1, $y1, $x2, $y2)
}
# field
$field = New-Object System.Drawing.SolidBrush((C '#4d9e3c'))
$g.FillRectangle($field, 0, 300, 512, 212)
$row = New-Object System.Drawing.Pen((C '#367a2c'), 10)
for ($y = 350; $y -le 490; $y += 50) { $g.DrawLine($row, 40, $y, 472, $y) }
# barn
$wall = New-Object System.Drawing.SolidBrush((C '#c23a2e'))
$g.FillRectangle($wall, 120, 250, 140, 170)
$roof = New-Object System.Drawing.SolidBrush((C '#7a2219'))
$bpts = @((New-Object System.Drawing.Point(96,250)),(New-Object System.Drawing.Point(190,150)),(New-Object System.Drawing.Point(284,250)))
$g.FillPolygon($roof, $bpts)
$door = New-Object System.Drawing.SolidBrush((C '#3f2a1c'))
$g.FillRectangle($door, 175, 340, 30, 80)
$null = Save-Png $c 'farm.png'

# ---------- 6. mine ----------
$c = New-Canvas 512
$g = $c.g
$grd = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(0,0,512,512)), (C '#1f2937'), (C '#374151'), 90)
$g.FillRectangle($grd, 0, 0, 512, 512)
# mountain
$mt = New-Object System.Drawing.SolidBrush((C '#6f4e37'))
$mpts = @((New-Object System.Drawing.Point(60,480)),(New-Object System.Drawing.Point(256,90)),(New-Object System.Drawing.Point(452,480)))
$g.FillPolygon($mt, $mpts)
$stripe = New-Object System.Drawing.SolidBrush((C '#8a5e2f'))
$g.FillPolygon($stripe, @((New-Object System.Drawing.Point(256,90)),(New-Object System.Drawing.Point(330,300)),(New-Object System.Drawing.Point(190,300))))
# pickaxe head
$head = New-Object System.Drawing.SolidBrush((C '#b8c4d0'))
$g.FillEllipse($head, 150, 260, 210, 80)
$edge = New-Object System.Drawing.Pen((C '#e6edf4'), 8)
$g.DrawEllipse($edge, 150, 260, 210, 80)
# handle
$h = New-Object System.Drawing.SolidBrush((C '#6b3a1f'))
$g.FillRectangle($h, 300, 190, 46, 220)
$null = Save-Png $c 'mine.png'

# ---------- 7. lab ----------
$c = New-Canvas 512
$g = $c.g
$bg = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(0,0,512,512)), (C '#1b2a3a'), (C '#2d4a5f'), 90)
$g.FillRectangle($bg, 0, 0, 512, 512)
# flask body (triangle-ish path)
$flask = New-Object System.Drawing.Drawing2D.GraphicsPath
$flask.AddLine(150, 90, 150, 360)
$flask.AddLine(150, 360, 362, 360)
$flask.AddBezier(362, 360, 430, 330, 430, 120, 362, 90)
$flask.CloseFigure()
$fbrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(210, 56, 183, 238))
$g.FillPath($fbrush, $flask)
$fpen = New-Object System.Drawing.Pen((C '#1d6ea8'), 10)
$g.DrawPath($fpen, $flask)
# neck
$n = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(220, 70, 198, 246))
$g.FillRectangle($n, 230, 60, 52, 90)
# bubbles
$bb = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(200, 176, 229, 255))
$g.FillEllipse($bb, 400, 110, 44, 44)
$g.FillEllipse($bb, 350, 160, 32, 32)
$g.FillEllipse($bb, 300, 210, 26, 26)
$glow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(80, 120, 213, 255))
$g.FillEllipse($glow, 80, 400, 140, 70)
$null = Save-Png $c 'lab.png'

# ---------- 8. prestige star ----------
$c = New-Canvas 512
$g = $c.g
$star = New-Object System.Drawing.Drawing2D.GraphicsPath
$cx = 256; $cy = 256; $r1 = 200; $r2 = 88
for ($i = 0; $i -lt 10; $i++) {
    $rad = ($i * 36 - 90) * [Math]::PI / 180
    $rr = if ($i % 2 -eq 0) { $r1 } else { $r2 }
    $px = $cx + [Math]::Cos($rad) * $rr
    $py = $cy + [Math]::Sin($rad) * $rr
    if ($i -eq 0) { $star.StartFigure() } else { $star.AddLine($lastX, $lastY, $px, $py) }
    $lastX = $px; $lastY = $py
}
$star.CloseFigure()
$sb = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(56,56,400,400)), (C '#facc15'), (C '#a855f7'), 45)
$g.FillPath($sb, $star)
$sd = New-Object System.Drawing.Pen((C '#7c2d92'), 12)
$g.DrawPath($sd, $star)
$null = Save-Png $c 'prestige.png'

# ---------- 9. app icon master 1024 ----------
$big = New-Object System.Drawing.Bitmap(1024, 1024, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$bg2 = [System.Drawing.Graphics]::FromImage($big)
$bg2.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$bg2.Clear((C '#15101c'))
$glow = New-Object System.Drawing.Drawing2D.LinearGradientBrush((New-Object System.Drawing.Rectangle(80,80,864,864)), [System.Drawing.Color]::FromArgb(220, 200, 120, 235), [System.Drawing.Color]::FromArgb(0, 200, 120, 235), 0)
$bg2.FillEllipse($glow, 80, 80, 864, 864)
$cr = [System.Drawing.Rectangle]::new(160, 160, 704, 704)
$cgrad = New-Object System.Drawing.Drawing2D.LinearGradientBrush($cr, (C '#9a6a35'), (C '#e8b878'), 45)
$bg2.FillEllipse($cgrad, $cr)
$chip2 = New-Object System.Drawing.SolidBrush((C '#3e2a12'))
foreach ($p in @(@(430,380),@(760,420),@(640,620),@(340,660),@(800,580),@(520,490),@(720,720),@(460,560))) {
    $bg2.FillEllipse($chip2, $p[0], $p[1], 160, 120)
}
$shine2 = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(180, 255, 255, 255))
$bg2.FillEllipse($shine2, 640, 230, 320, 200)
$rimg = $big.GetThumbnailImage(1024, 1024, $null, [System.IntPtr]::Zero)
# sizes for AppIcon set
$sizes = @(1024, 180, 120, 87, 80, 60, 58, 40, 29, 20)
foreach ($s in $sizes) {
    $thumb = $big.GetThumbnailImage($s, $s, $null, [System.IntPtr]::Zero)
    $out = Join-Path $imgDir ("icon-{0}x{0}.png" -f $s)
    $thumb.Save($out, [System.Drawing.Imaging.ImageFormat]::Png)
    $thumb.Dispose()
    Write-Output "saved $out"
}
$rimg.Dispose()
$bg2.Dispose()
$big.Dispose()
Write-Output "DONE"