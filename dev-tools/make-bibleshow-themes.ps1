# Builds ANZGAC Camp Meeting themes for BibleShow 5 and installs them next to the existing ones.
#   bibleshow\Pictures\ANZ-*.png   -> C:\BibleShow5\Backgrounds\Pictures
#   bibleshow\Themes\ANZ-*_01.thm  -> C:\BibleShow5\Themes  (+ _01.jpg thumbnail)
# The SDA- (Melbourne-Ghana) themes and BibleShow.ini are not touched.
param([string]$Package = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path, [string]$BibleShow = 'C:\BibleShow5')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, WindowsBase
$pics = Join-Path $Package 'bibleshow\Pictures'; $thm = Join-Path $Package 'bibleshow\Themes'
New-Item -ItemType Directory -Force $pics, $thm | Out-Null
$bg = Join-Path $Package 'Graphics\backgrounds'

function SavePng($rt, $path) { $e = New-Object Windows.Media.Imaging.PngBitmapEncoder; $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rt)); $o = [IO.File]::Create($path); $e.Save($o); $o.Close() }
function Thumb($src, $path) {
  $i = [Windows.Media.Imaging.BitmapImage]::new([Uri]::new($src))
  $dv = New-Object Windows.Media.DrawingVisual; $dc = $dv.RenderOpen()
  $dc.DrawRectangle([Windows.Media.SolidColorBrush]::new([Windows.Media.Color]::FromRgb(30, 44, 36)), $null, [Windows.Rect]::new(0, 0, 320, 180))
  $dc.DrawImage($i, [Windows.Rect]::new(0, 0, 320, 180)); $dc.Close()
  $rt = [Windows.Media.Imaging.RenderTargetBitmap]::new(320, 180, 96, 96, [Windows.Media.PixelFormats]::Pbgra32); $rt.Render($dv)
  $e = New-Object Windows.Media.Imaging.JpegBitmapEncoder; $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($rt)); $o = [IO.File]::Create($path); $e.Save($o); $o.Close()
}
function C($a, $r, $g, $b) { [Windows.Media.Color]::FromArgb($a, $r, $g, $b) }

# 1. full-screen pictures (copies of the plain backgrounds)
$map = [ordered]@{ 'ANZ-BeyondSight' = 'Beyond Sight'; 'ANZ-ScriptureForest' = 'Scripture Forest'; 'ANZ-PrayerNight' = 'Prayer Night'; 'ANZ-GoldenDawn' = 'Golden Dawn'; 'ANZ-LyricsDark' = 'Lyrics Dark'; 'ANZ-CleanCharcoal' = 'Clean Charcoal'; 'ANZ-HymnLyrics' = 'Hymn Lyrics TV' }
foreach ($k in $map.Keys) { Copy-Item (Join-Path $bg ('BG - ' + $map[$k] + '.png')) (Join-Path $pics ($k + '.png')) -Force }

# 2. lower-third band: transparent top, deep-forest band at the bottom with a green-to-gold line
$dv = New-Object Windows.Media.DrawingVisual; $dc = $dv.RenderOpen()
$band = New-Object Windows.Media.LinearGradientBrush; $band.StartPoint = [Windows.Point]::new(0, 0); $band.EndPoint = [Windows.Point]::new(0, 1)
$band.GradientStops.Add([Windows.Media.GradientStop]::new((C 0 4 23 14), 0)); $band.GradientStops.Add([Windows.Media.GradientStop]::new((C 200 4 30 18), .2))
$band.GradientStops.Add([Windows.Media.GradientStop]::new((C 225 4 26 16), .55)); $band.GradientStops.Add([Windows.Media.GradientStop]::new((C 240 2 14 9), 1))
$dc.DrawRectangle($band, $null, [Windows.Rect]::new(0, 770, 1920, 310))
$glow = New-Object Windows.Media.RadialGradientBrush; $glow.GradientStops.Add([Windows.Media.GradientStop]::new((C 60 18 146 74), 0)); $glow.GradientStops.Add([Windows.Media.GradientStop]::new((C 0 18 146 74), 1))
$dc.DrawEllipse($glow, $null, [Windows.Point]::new(380, 960), 700, 220)
$line = New-Object Windows.Media.LinearGradientBrush; $line.StartPoint = [Windows.Point]::new(0, 0); $line.EndPoint = [Windows.Point]::new(1, 0)
$line.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 18 146 74), 0)); $line.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 255 194 61), .55)); $line.GradientStops.Add([Windows.Media.GradientStop]::new((C 0 255 194 61), 1))
$dc.DrawRectangle($line, $null, [Windows.Rect]::new(0, 834, 1920, 4))
# Bible icon in a green square with a gold edge (same look as the other lower thirds); verse text starts to its right
$chip = New-Object Windows.Media.RadialGradientBrush; $chip.GradientOrigin = [Windows.Point]::new(.5, .28); $chip.Center = [Windows.Point]::new(.5, .28); $chip.RadiusX = .9; $chip.RadiusY = .9
$chip.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 19 96 58), 0)); $chip.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 8 52 31), .55)); $chip.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 4 26 15), 1))
$shadow = New-Object Windows.Media.SolidColorBrush (C 90 0 0 0)
$dc.DrawRectangle($shadow, $null, [Windows.Rect]::new(70, 870, 168, 168))
$dc.DrawRectangle($chip, $null, [Windows.Rect]::new(64, 862, 168, 168))
$dc.DrawRectangle((New-Object Windows.Media.SolidColorBrush (C 255 255 194 61)), $null, [Windows.Rect]::new(64, 1025, 168, 5))
$acc = New-Object Windows.Media.LinearGradientBrush; $acc.StartPoint = [Windows.Point]::new(0, 0); $acc.EndPoint = [Windows.Point]::new(0, 1)
$acc.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 255 194 61), 0)); $acc.GradientStops.Add([Windows.Media.GradientStop]::new((C 255 18 146 74), 1))
$dc.DrawRectangle($acc, $null, [Windows.Rect]::new(232, 862, 7, 168))
$ic = New-Object Windows.Media.Imaging.BitmapImage; $ic.BeginInit(); $ic.CacheOption = 'OnLoad'; $ic.UriSource = [Uri]::new((Join-Path $Package 'Graphics\images\bible.png')); $ic.EndInit()
$isz = 112; $dc.DrawImage($ic, [Windows.Rect]::new(64 + (168 - $isz) / 2, 862 + (168 - $isz) / 2 - 2, $isz, $isz * $ic.PixelHeight / $ic.PixelWidth))
$dc.Close()
$rt = [Windows.Media.Imaging.RenderTargetBitmap]::new(1920, 1080, 96, 96, [Windows.Media.PixelFormats]::Pbgra32); $rt.Render($dv)
SavePng $rt (Join-Path $pics 'ANZ-LowerThird.png')

# 3. theme files (same layout as the tested SDA- themes; gold reference, white verse)
$full = @"
[Theme]
Background=Picture
BgPicPath={PIC}
BgBorderThick=0
BgBorderRadius=0
BgBorderColor=#FFFFFFFF
BgEnhBrightness=0
BgEnhContrast=0
BgEnhSaturation=0
BgEnhGamma=0
BgEnhRed=0
BgEnhGreen=0
BgEnhBlue=0
SymmetricalLayout=0
ReferenceLeft=8
ReferenceWidth=84
ReferenceTop=8
ReferenceHeight=9
VerseLeft=8
VerseWidth=84
VerseTop=20
VerseHeight=68
RefFntFamily=Segoe UI
RefFntWeight=Bold
RefFntStyle=Normal
RefFntStretch=Normal
RefFntMaxSize=56
RefFntColor=#FFFFC23D
RefAlignHoriz=Center
RefAlignVert=Middle
RefOutlineThick=0
RefOutlineColor=#FF000000
RefShadowDepth=2
RefShadowAngle=315
RefShadowColor=#99000000
RefDecoration=None
VerFntFamily=Segoe UI
VerFntWeight=SemiBold
VerFntStyle=Normal
VerFntStretch=Normal
VerFntMaxSize=80
VerFntColor=#FFFFFFFF
VerAlignHoriz=Center
VerAlignVert=Middle
VerOutlineThick=0
VerOutlineColor=#FF000000
VerShadowDepth=3
VerShadowAngle=315
VerShadowColor=#AA000000
VerDecoration=None
VerGlowRadius=8
VerGlowColor=#66000000
WocFntWeight=Bold
WocFntStyle=Italic
WocDecoration=None
"@
$lt = $full.Replace('ReferenceLeft=8', 'ReferenceLeft=14').Replace('ReferenceWidth=84', 'ReferenceWidth=82').Replace('ReferenceTop=8', 'ReferenceTop=78.5').Replace('ReferenceHeight=9', 'ReferenceHeight=5').Replace('VerseLeft=8', 'VerseLeft=14').Replace('VerseWidth=84', 'VerseWidth=82').Replace('VerseTop=20', 'VerseTop=84').Replace('VerseHeight=68', 'VerseHeight=13.5').Replace('RefFntMaxSize=56', 'RefFntMaxSize=60').Replace('RefAlignHoriz=Center', 'RefAlignHoriz=Left').Replace('VerFntMaxSize=80', 'VerFntMaxSize=96').Replace('VerAlignHoriz=Center', 'VerAlignHoriz=Left').Replace('VerAlignVert=Middle', 'VerAlignVert=Top').Replace('VerShadowDepth=3', 'VerShadowDepth=4')
$themes = [ordered]@{}
foreach ($k in $map.Keys) { if ($k -ne 'ANZ-HymnLyrics') { $themes[$k] = $full.Replace('{PIC}', $k + '.png') } }
$themes['ANZ-LowerThird-Transparent'] = $lt.Replace('{PIC}', 'ANZ-LowerThird.png')
$ascii = New-Object Text.ASCIIEncoding
foreach ($k in $themes.Keys) {
  [IO.File]::WriteAllText((Join-Path $thm ($k + '_01.thm')), $themes[$k].Replace("`r`n", "`n").Replace("`n", "`r`n") + "`r`n", $ascii)
  $pic = if ($k -eq 'ANZ-LowerThird-Transparent') { 'ANZ-LowerThird' } else { $k }
  Thumb (Join-Path $pics ($pic + '.png')) (Join-Path $thm ($k + '_01.jpg'))
}
# 4. install
if (Test-Path $BibleShow) {
  Copy-Item (Join-Path $pics 'ANZ-*.png') (Join-Path $BibleShow 'Backgrounds\Pictures') -Force
  Copy-Item (Join-Path $thm 'ANZ-*') (Join-Path $BibleShow 'Themes') -Force
  'Installed ' + @(Get-ChildItem (Join-Path $BibleShow 'Themes') -Filter 'ANZ-*.thm').Count + ' ANZ- themes into ' + $BibleShow
}
