# Cuts the ANZGAC / Camp Meeting artwork (black background) into transparent PNGs.
# Alpha comes from brightness (boosted so solid colours stay solid), colour is un-premultiplied, then the image is cropped.
param([string]$Src, [string]$Out = (Join-Path $PSScriptRoot '..\Graphics\logo'))
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, WindowsBase
Add-Type -TypeDefinition @'
using System;
public static class Cut {
  // px = BGRA32. mode: 0 keep colour, 1 recolour wordmark white (region), returns nothing (in place)
  public static void Alpha(byte[] px, int w, int h, double boost) {
    for (int i = 0; i < w * h; i++) {
      int o = i * 4; int b = px[o], g = px[o + 1], r = px[o + 2];
      int m = Math.Max(r, Math.Max(g, b));
      double a = Math.Min(1.0, (m - 10) / 255.0 * boost); if (a <= 0) { px[o] = px[o+1] = px[o+2] = px[o+3] = 0; continue; }
      // un-premultiply against black, scaled so the brightest channel keeps its original value
      double s = 1.0 / Math.Max(a, m / 255.0);
      px[o] = (byte)Math.Min(255, b * s); px[o + 1] = (byte)Math.Min(255, g * s); px[o + 2] = (byte)Math.Min(255, r * s);
      px[o + 3] = (byte)(a * 255);
    }
  }
  public static void Whiten(byte[] px, int w, int h, int x0, int y0) {
    for (int y = y0; y < h; y++) for (int x = x0; x < w; x++) { int o = (y * w + x) * 4; if (px[o + 3] == 0) continue; px[o] = 244; px[o + 1] = 247; px[o + 2] = 244; }
  }
  // wordmark = green pixels right of the flame, plus everything on the tagline rows
  public static void Word(byte[] px, int w, int h, int x0, int y0, int yAll, bool clear) {
    for (int y = y0; y < h; y++) for (int x = x0; x < w; x++) { int o = (y * w + x) * 4; if (px[o + 3] == 0) continue;
      bool green = px[o + 1] > px[o + 2] + 15 && px[o + 1] >= px[o];
      if (!(green || y >= yAll)) continue;
      if (clear) { px[o] = px[o + 1] = px[o + 2] = px[o + 3] = 0; } else { px[o] = 244; px[o + 1] = 247; px[o + 2] = 244; } }
  }
  // flame = everything connected to the flame area (left side / upper part); the rest is the wordmark
  public static void Split(byte[] px, int w, int h, int xFlame, int yFlame, bool clear) {
    var seen = new bool[w * h]; var st = new System.Collections.Generic.Stack<int>();
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if ((x < xFlame || y < yFlame) && px[(y * w + x) * 4 + 3] > 40) { seen[y * w + x] = true; st.Push(y * w + x); }
    while (st.Count > 0) { int p = st.Pop(); int px0 = p % w, py0 = p / w;
      for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) { int nx = px0 + dx, ny = py0 + dy; if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue; int q = ny * w + nx; if (seen[q] || px[q * 4 + 3] <= 40) continue; seen[q] = true; st.Push(q); } }
    for (int i = 0; i < w * h; i++) { if (seen[i]) continue; int o = i * 4; if (px[o + 3] == 0) continue;
      if (clear) { px[o] = px[o + 1] = px[o + 2] = px[o + 3] = 0; } else { px[o] = 244; px[o + 1] = 247; px[o + 2] = 244; } }
  }
  // lockup: whiten the green ANZGAC wordmark (green pixels between yTop and yMax not connected to the flame above ySeed)
  public static void LockupWhite(byte[] px, int w, int h, int ySeed, int yMax) {
    var seen = new bool[w * h]; var st = new System.Collections.Generic.Stack<int>();
    for (int y = 0; y < ySeed; y++) for (int x = 0; x < w; x++) if (px[(y * w + x) * 4 + 3] > 40) { seen[y * w + x] = true; st.Push(y * w + x); }
    while (st.Count > 0) { int p = st.Pop(); int x0 = p % w, y0 = p / w;
      for (int dy = -1; dy <= 1; dy++) for (int dx = -1; dx <= 1; dx++) { int nx = x0 + dx, ny = y0 + dy; if (nx < 0 || ny < 0 || nx >= w || ny >= yMax) continue; int q = ny * w + nx; if (seen[q] || px[q * 4 + 3] <= 40) continue; seen[q] = true; st.Push(q); } }
    for (int y = ySeed; y < yMax; y++) for (int x = 0; x < w; x++) { int i = y * w + x, o = i * 4; if (seen[i] || px[o + 3] == 0) continue; px[o] = 244; px[o + 1] = 247; px[o + 2] = 244; px[o + 3] = (byte)Math.Min(255, px[o + 3] * 2); }
  }
  public static void Clear(byte[] px, int w, int h, int x0, int y0) {
    for (int y = y0; y < h; y++) for (int x = x0; x < w; x++) { int o = (y * w + x) * 4; px[o] = px[o + 1] = px[o + 2] = px[o + 3] = 0; }
  }
  public static int[] Box(byte[] px, int w, int h) {
    int x0 = w, y0 = h, x1 = -1, y1 = -1;
    for (int y = 0; y < h; y++) for (int x = 0; x < w; x++) if (px[(y * w + x) * 4 + 3] > 8) { if (x < x0) x0 = x; if (x > x1) x1 = x; if (y < y0) y0 = y; if (y > y1) y1 = y; }
    return new int[] { x0, y0, x1, y1 };
  }
}
'@
function Load($f) {
  $fs = [IO.File]::OpenRead($f)
  $fr = [Windows.Media.Imaging.BitmapDecoder]::Create($fs, 'None', 'OnLoad').Frames[0]; $fs.Close()
  $cv = New-Object Windows.Media.Imaging.FormatConvertedBitmap($fr, [Windows.Media.PixelFormats]::Bgra32, $null, 0)
  $w = $cv.PixelWidth; $h = $cv.PixelHeight; $px = New-Object byte[] ($w * $h * 4); $cv.CopyPixels($px, $w * 4, 0)
  @{ px = $px; w = $w; h = $h }
}
function Save($img, $name, $pad = 12) {
  $b = [Cut]::Box($img.px, $img.w, $img.h)
  $bmp = [Windows.Media.Imaging.BitmapSource]::Create($img.w, $img.h, 96, 96, [Windows.Media.PixelFormats]::Bgra32, $null, $img.px, $img.w * 4)
  $x = [Math]::Max(0, $b[0] - $pad); $y = [Math]::Max(0, $b[1] - $pad)
  $cw = [Math]::Min($img.w - $x, $b[2] - $b[0] + 1 + 2 * $pad); $ch = [Math]::Min($img.h - $y, $b[3] - $b[1] + 1 + 2 * $pad)
  $crop = New-Object Windows.Media.Imaging.CroppedBitmap($bmp, (New-Object Windows.Int32Rect($x, $y, $cw, $ch)))
  $e = New-Object Windows.Media.Imaging.PngBitmapEncoder; $e.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($crop))
  $o = [IO.File]::Create((Join-Path $Out $name)); $e.Save($o); $o.Close()
  "$name  ${cw}x${ch}"
}
New-Item -ItemType Directory -Force $Out | Out-Null
# 4 = ANZGAC logo, 2 = Camp Meeting lockup, 3 = Camp Meeting lockup with ANZGAC
$a = Load (Join-Path $Src '4.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 3.2); Save $a 'anzgac-logo.png'
$a = Load (Join-Path $Src '4.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 3.2); [Cut]::Split($a.px, $a.w, $a.h, 340, 900, $false); Save $a 'anzgac-logo-white.png'
$a = Load (Join-Path $Src '4.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 3.2); [Cut]::Split($a.px, $a.w, $a.h, 340, 900, $true); Save $a 'anzgac-flame.png' 6
$a = Load (Join-Path $Src '2.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 2.4); Save $a 'camp-meeting.png'
$a = Load (Join-Path $Src '3.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 2.4); Save $a 'camp-meeting-anzgac.png'

$a = Load (Join-Path $Src '3.webp'); [Cut]::Alpha($a.px, $a.w, $a.h, 2.4); [Cut]::LockupWhite($a.px, $a.w, $a.h, 540, 660); Save $a 'camp-meeting-anzgac-white.png'
