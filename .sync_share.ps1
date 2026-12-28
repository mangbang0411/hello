$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$src = (Resolve-Path -LiteralPath '.\profile.jpg').Path
$img = [System.Drawing.Image]::FromFile($src)
$bmp = $null
$ms = $null
$clone = $null
try {
  $orient = 1
  try {
    $p = $img.GetPropertyItem(0x0112)
    if ($p -and $p.Value -and $p.Value.Length -gt 0) { $orient = [int]$p.Value[0] }
  }
  catch { $orient = 1 }

  $srcImg = $img
  if ($orient -eq 2) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::FlipX)
    $srcImg = $clone
  }
  elseif ($orient -eq 3) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::Rotate180FlipNone)
    $srcImg = $clone
  }
  elseif ($orient -eq 4) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::FlipY)
    $srcImg = $clone
  }
  elseif ($orient -eq 5) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipX)
    $srcImg = $clone
  }
  elseif ($orient -eq 6) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::Rotate90FlipNone)
    $srcImg = $clone
  }
  elseif ($orient -eq 7) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipX)
    $srcImg = $clone
  }
  elseif ($orient -eq 8) {
    $clone = New-Object System.Drawing.Bitmap($img)
    $clone.RotateFlip([System.Drawing.RotateFlipType]::Rotate270FlipNone)
    $srcImg = $clone
  }

  $width = 600
  $height = [int][Math]::Round($srcImg.Height * ($width / $srcImg.Width))

  $bmp = New-Object System.Drawing.Bitmap($width, $height)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  try {
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.DrawImage($srcImg, 0, 0, $width, $height)
  }
  finally {
    $g.Dispose()
  }

  $ms = New-Object System.IO.MemoryStream
  $bmp.Save($ms, [System.Drawing.Imaging.ImageFormat]::Jpeg)
  $bytes = $ms.ToArray()
  $b64 = [Convert]::ToBase64String($bytes)
}
finally {
  if ($ms) { $ms.Dispose() }
  if ($bmp) { $bmp.Dispose() }
  if ($clone) { $clone.Dispose() }
  $img.Dispose()
}

$index = Get-Content -Raw -LiteralPath 'index.html' -Encoding UTF8
$dataUri = 'data:image/jpeg;base64,' + $b64
if (-not $index.Contains('src="profile.jpg"')) { throw 'profile.jpg reference not found in index.html' }
$out = $index.Replace('src="profile.jpg"', 'src="' + $dataUri + '"')
[IO.File]::WriteAllText((Join-Path (Get-Location).Path 'share.html'), $out, (New-Object System.Text.UTF8Encoding($false)))
"share.html updated: base64 chars=" + $b64.Length + ", photo bytes=" + $bytes.Length + ", size=" + $width + "x" + $height
