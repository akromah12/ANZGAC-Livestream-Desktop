# Renders the ANZGAC "Beyond Sight" stinger: a slanted forest-green wipe edged with the flame colours
# (red / gold / green), ANZGAC logo at the cut. 1.2 s, 50 fps, 1920x1080 with alpha, cut point 600 ms.
# Encoded to QuickTime Animation (alpha) with the ffmpeg that ships with vMix.
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\Graphics')).Path,
      [string]$Ffmpeg = 'C:\Program Files (x86)\vMix\streaming\ffmpeg6.exe')
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase, System.Xaml
$refs = [AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { @('PresentationCore', 'PresentationFramework', 'WindowsBase', 'System.Xaml') -contains $_.GetName().Name } | ForEach-Object { $_.Location }
Add-Type -ReferencedAssemblies ($refs + 'System.Xml') -TypeDefinition @'
using System; using System.IO; using System.Windows; using System.Windows.Media; using System.Windows.Media.Imaging;
public static class Sting {
  static Color C(string h, double a) { var c = (Color)ColorConverter.ConvertFromString(h); c.A = (byte)(Math.Max(0, Math.Min(1, a)) * 255); return c; }
  static Geometry Para(double l, double w, double skew) {
    var g = new StreamGeometry(); using (var c = g.Open()) { c.BeginFigure(new Point(l + skew, 0), true, true); c.LineTo(new Point(l + skew + w, 0), true, false); c.LineTo(new Point(l + w, 1080), true, false); c.LineTo(new Point(l, 1080), true, false); } g.Freeze(); return g;
  }
  static double Smooth(double a, double b, double t) { t = Math.Max(0, Math.Min(1, (t - a) / (b - a))); return t * t * (3 - 2 * t); }
  public static void Render(string logoPath, string dir, int frames) {
    var logo = new BitmapImage(); logo.BeginInit(); logo.CacheOption = BitmapCacheOption.OnLoad; logo.UriSource = new Uri(logoPath); logo.EndInit(); logo.Freeze();
    const double SKEW = 420, FOREST = 2900, LMID = -680, DIST = 6400;
    string[] lead = { "#0B6B35", "#12924A", "#FFC23D", "#D7263D" };   // right (leading) edge, inner -> outer
    double[] lw = { 60, 70, 46, 34 };
    var forest = new LinearGradientBrush(C("#03140B", 1), C("#0B4A2B", 1), new Point(0, 1), new Point(1, 0)); forest.Freeze();
    for (int f = 0; f < frames; f++) {
      double t = (f + .5) / frames;
      double u = t + .86 * Math.Sin(2 * Math.PI * t) / (2 * Math.PI);          // fast in, slow over the cut, fast out
      double L = LMID + (u - .5) * DIST;
      var dv = new DrawingVisual(); using (var dc = dv.RenderOpen()) {
        dc.DrawGeometry(forest, null, Para(L, FOREST, SKEW));
        // glow inside the wipe
        var glow = new RadialGradientBrush(C("#FFC23D", .28), C("#FFC23D", 0)) { Center = new Point(L + FOREST / 2 + SKEW / 2, 540), GradientOrigin = new Point(L + FOREST / 2 + SKEW / 2, 540), RadiusX = 900, RadiusY = 700, MappingMode = BrushMappingMode.Absolute };
        dc.PushClip(Para(L, FOREST, SKEW)); dc.DrawRectangle(glow, null, new Rect(-200, 0, 2400, 1080)); dc.Pop();
        double x = L + FOREST;   // leading stripes
        for (int i = 0; i < lead.Length; i++) { dc.DrawGeometry(new SolidColorBrush(C(lead[i], 1)), null, Para(x + 10 * i, lw[i], SKEW)); x += lw[i] + 10 * (i == 0 ? 0 : 1); }
        x = L;                   // trailing stripes (mirror)
        for (int i = 0; i < lead.Length; i++) { x -= lw[i] + (i == 0 ? 0 : 10); dc.DrawGeometry(new SolidColorBrush(C(lead[i], 1)), null, Para(x, lw[i], SKEW)); }
        // logo at the cut
        double a = Smooth(.36, .46, t) * (1 - Smooth(.56, .66, t));
        if (a > 0) { double s = .9 + .1 * Smooth(.36, .6, t), w = 760 * s, h = w * logo.PixelHeight / logo.PixelWidth;
          dc.PushOpacity(a); dc.DrawImage(logo, new Rect(960 - w / 2, 540 - h / 2, w, h)); dc.Pop(); }
      }
      var rt = new RenderTargetBitmap(1920, 1080, 96, 96, PixelFormats.Pbgra32); rt.Render(dv);
      var e = new PngBitmapEncoder(); e.Frames.Add(BitmapFrame.Create(rt));
      using (var fs = File.Create(Path.Combine(dir, string.Format("f{0:D3}.png", f)))) e.Save(fs);
    }
  }
}
'@
$tmp = Join-Path $env:TEMP ('anzgac-stinger-' + [guid]::NewGuid().ToString('N').Substring(0, 8)); New-Item -ItemType Directory $tmp | Out-Null
[Sting]::Render((Join-Path $Root 'logo\anzgac-logo-white.png'), $tmp, 60)
$out = Join-Path $Root 'stinger'; New-Item -ItemType Directory -Force $out | Out-Null
$mov = Join-Path $out 'Stinger - Beyond Sight (50fps, cut at 600ms).mov'
& $Ffmpeg -hide_banner -loglevel error -y -framerate 50 -i (Join-Path $tmp 'f%03d.png') -c:v qtrle -pix_fmt argb $mov
Copy-Item (Join-Path $tmp 'f030.png') (Join-Path $out 'cut-frame-preview.png') -Force
Copy-Item (Join-Path $tmp 'f018.png') (Join-Path $env:TEMP 'anzgac-stinger-f018.png') -Force
Remove-Item $tmp -Recurse -Force -Confirm:$false
Get-Item $mov | Select-Object Name, Length
