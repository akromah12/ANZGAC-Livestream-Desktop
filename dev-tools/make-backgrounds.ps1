# Renders the ANZGAC Camp Meeting backgrounds (1920x1080 PNG): soft gradients, light rays, blurred bokeh.
#   Graphics\backgrounds\BG - <name>.png           plain (for graphics, BibleShow, LyricDisplay)
#   Graphics\backgrounds\branded\BG - <name> (with logo).png
# Palette: forest #04170E / ANZGAC green #12924A / gold #FFC23D / cream #F5F1E6 / flame orange #F07B1A / red #D7263D
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\Graphics')).Path)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, PresentationFramework, WindowsBase, System.Xaml
$refs = [AppDomain]::CurrentDomain.GetAssemblies() | Where-Object { @('PresentationCore', 'PresentationFramework', 'WindowsBase', 'System.Xaml') -contains $_.GetName().Name } | ForEach-Object { $_.Location }
Add-Type -ReferencedAssemblies ($refs + 'System.Xml') -TypeDefinition @'
using System; using System.IO; using System.Windows; using System.Windows.Media; using System.Windows.Media.Effects; using System.Windows.Media.Imaging;
public class Spec {
  public string Name; public string[] Base; public double BaseAngle = 135;
  public double[][] Glows = new double[0][]; public string[] GlowCols = new string[0];   // glow: x,y,radius,alpha
  public double RayX = -1, RayY, RayA = .16; public int Rays = 0; public string RayCol = "#FFE6A8"; public double RaySpread = 70, RayDir = 90;
  public int Bokeh = 40; public string[] BokehCols = new string[] { "#FFC23D", "#F5F1E6" }; public double BokehA = .22; public double BokehMax = 90;
  public double Blur = 16; public int Seed = 7; public double Vignette = .55;
  public bool Staff = false, Divider = false, Tag = false;
}
public static class Bg {
  public static string FontDir;
  static Color C(string h, double a) { var c = (Color)ColorConverter.ConvertFromString(h); c.A = (byte)Math.Max(0, Math.Min(255, a * 255)); return c; }
  static RadialGradientBrush Glow(string h, double a) {
    var b = new RadialGradientBrush(); b.GradientStops.Add(new GradientStop(C(h, a), 0)); b.GradientStops.Add(new GradientStop(C(h, a * .45), .45)); b.GradientStops.Add(new GradientStop(C(h, 0), 1)); return b;
  }
  public static Visual Build(Spec s) {
    var root = new ContainerVisual(); var rnd = new Random(s.Seed);
    // 1. base gradient + glows
    var v = new DrawingVisual(); using (var dc = v.RenderOpen()) {
      var lg = new LinearGradientBrush(); double r = s.BaseAngle * Math.PI / 180;
      lg.StartPoint = new Point(.5 - Math.Cos(r) / 2, .5 - Math.Sin(r) / 2); lg.EndPoint = new Point(.5 + Math.Cos(r) / 2, .5 + Math.Sin(r) / 2);
      for (int i = 0; i < s.Base.Length; i++) lg.GradientStops.Add(new GradientStop(C(s.Base[i], 1), s.Base.Length == 1 ? 0 : (double)i / (s.Base.Length - 1)));
      dc.DrawRectangle(lg, null, new Rect(0, 0, 1920, 1080));
      for (int i = 0; i < s.Glows.Length; i++) { var g = s.Glows[i]; dc.DrawEllipse(Glow(s.GlowCols[i], g[3]), null, new Point(g[0], g[1]), g[2] * 1.25, g[2]); }
    }
    v.Effect = new BlurEffect { Radius = 60, KernelType = KernelType.Gaussian }; root.Children.Add(v);
    // 2. light rays
    if (s.Rays > 0) {
      var rv = new DrawingVisual(); using (var dc = rv.RenderOpen()) {
        for (int i = 0; i < s.Rays; i++) {
          double ang = (s.RayDir - s.RaySpread / 2 + s.RaySpread * (i + rnd.NextDouble() * .6) / s.Rays) * Math.PI / 180;
          double w = (1 + rnd.NextDouble() * 4) * Math.PI / 180, len = 2600;
          var g = new StreamGeometry(); using (var gc = g.Open()) {
            gc.BeginFigure(new Point(s.RayX, s.RayY), true, true);
            gc.LineTo(new Point(s.RayX + Math.Cos(ang - w) * len, s.RayY + Math.Sin(ang - w) * len), true, false);
            gc.LineTo(new Point(s.RayX + Math.Cos(ang + w) * len, s.RayY + Math.Sin(ang + w) * len), true, false); }
          var b = new RadialGradientBrush { Center = new Point(s.RayX, s.RayY), GradientOrigin = new Point(s.RayX, s.RayY), RadiusX = 1700, RadiusY = 1700, MappingMode = BrushMappingMode.Absolute };
          double a = s.RayA * (.4 + rnd.NextDouble() * .6);
          b.GradientStops.Add(new GradientStop(C(s.RayCol, a), 0)); b.GradientStops.Add(new GradientStop(C(s.RayCol, a * .5), .45)); b.GradientStops.Add(new GradientStop(C(s.RayCol, 0), 1));
          dc.DrawGeometry(b, null, g);
        }
      }
      rv.Effect = new BlurEffect { Radius = 28 }; root.Children.Add(rv);
    }
    // 3. bokeh (slightly blurred)
    var bv = new DrawingVisual(); using (var dc = bv.RenderOpen()) {
      for (int i = 0; i < s.Bokeh; i++) {
        double rr = 8 + Math.Pow(rnd.NextDouble(), 2.2) * s.BokehMax, x = rnd.NextDouble() * 1920, y = rnd.NextDouble() * 1080;
        string col = s.BokehCols[rnd.Next(s.BokehCols.Length)]; double a = s.BokehA * (.25 + rnd.NextDouble() * .75);
        var b = new RadialGradientBrush(); b.GradientStops.Add(new GradientStop(C(col, a * .75), 0)); b.GradientStops.Add(new GradientStop(C(col, a), .82)); b.GradientStops.Add(new GradientStop(C(col, a * .4), 1));
        dc.DrawEllipse(b, null, new Point(x, y), rr, rr);
      }
    }
    bv.Effect = new BlurEffect { Radius = s.Blur }; root.Children.Add(bv);
    // 4. music staff (hymn backgrounds)
    if (s.Staff) {
      var sv = new DrawingVisual(); using (var dc = sv.RenderOpen()) {
        var gold = new SolidColorBrush(C("#F2C766", .8)); var pen = new Pen(new SolidColorBrush(C("#F2C766", .55)), 2.2);
        Func<double, double> Y = x => 470 - 120 * Math.Sin((x - 120) / 1920 * Math.PI * 1.35) + 40 * Math.Sin(x / 260);
        for (int l = 0; l < 5; l++) { var g = new StreamGeometry(); using (var gc = g.Open()) { gc.BeginFigure(new Point(-20, Y(-20) + l * 16), false, false); for (double x = 0; x <= 1940; x += 10) gc.LineTo(new Point(x, Y(x) + l * 16), true, true); } dc.DrawGeometry(null, pen, g); }
        var tf = new Typeface(new FontFamily("Segoe UI Symbol"), FontStyles.Normal, FontWeights.Normal, FontStretches.Normal);
        string[] notes = { "♩", "♪", "♫", "♬", "♪", "♩", "♫", "♪", "♬" };
        double[] nx = { 470, 630, 790, 960, 1130, 1290, 1450, 1610, 1760 };
        var clef = new FormattedText(char.ConvertFromUtf32(0x1D11E), System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight, tf, 150, gold, 1.0);
        dc.DrawText(clef, new Point(250, Y(300) - 70));
        for (int i = 0; i < nx.Length; i++) { var ft = new FormattedText(notes[i], System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight, tf, 70 + (i % 3) * 8, gold, 1.0); dc.DrawText(ft, new Point(nx[i], Y(nx[i]) - 62 + ((i * 37) % 5) * 9)); }
        for (int i = 0; i < 7; i++) { var ft = new FormattedText(notes[i], System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight, tf, 34, new SolidColorBrush(C("#F2C766", .35)), 1.0); dc.DrawText(ft, new Point(560 + i * 210, 230 + ((i * 53) % 4) * 22)); }
      }
      sv.Effect = new DropShadowEffect { Color = C("#FFC23D", 1), BlurRadius = 22, ShadowDepth = 0, Opacity = .55 }; root.Children.Add(sv);
    }
    // 5. vignette + reading band
    var tv = new DrawingVisual(); using (var dc = tv.RenderOpen()) {
      var vg = new RadialGradientBrush { RadiusX = .75, RadiusY = .75 }; vg.GradientStops.Add(new GradientStop(Color.FromArgb(0, 0, 0, 0), .45)); vg.GradientStops.Add(new GradientStop(C("#000000", s.Vignette), 1));
      dc.DrawRectangle(vg, null, new Rect(0, 0, 1920, 1080));
      if (s.Staff) {
        var band = new LinearGradientBrush(C("#020906", 0), C("#020906", .82), 90); band.GradientStops.Clear();
        band.GradientStops.Add(new GradientStop(C("#020906", 0), 0)); band.GradientStops.Add(new GradientStop(C("#020906", .8), .38)); band.GradientStops.Add(new GradientStop(C("#020906", .9), 1));
        dc.DrawRectangle(band, null, new Rect(0, 640, 1920, 440));
      }
      if (s.Divider) { var dl = new LinearGradientBrush(); dl.StartPoint = new Point(0, 0); dl.EndPoint = new Point(1, 0);
        dl.GradientStops.Add(new GradientStop(C("#12924A", 0), 0)); dl.GradientStops.Add(new GradientStop(C("#12924A", .9), .25)); dl.GradientStops.Add(new GradientStop(C("#FFC23D", .9), .6)); dl.GradientStops.Add(new GradientStop(C("#FFC23D", 0), 1));
        dc.DrawRectangle(dl, null, new Rect(0, 868, 1920, 3)); }
      if (s.Tag) { var tf = new Typeface(new FontFamily(new Uri("file:///" + FontDir.Replace('\\', '/') + "/"), "./#Montserrat"), FontStyles.Normal, FontWeights.Bold, FontStretches.Normal);
        var ft = new FormattedText("CAMP MEETING 2026  •  HYMNS", System.Globalization.CultureInfo.InvariantCulture, FlowDirection.LeftToRight, tf, 20, new SolidColorBrush(C("#FFC23D", .9)), 1.0);
        dc.DrawText(ft, new Point(1824 - ft.Width, 92)); }
    }
    root.Children.Add(tv);
    return root;
  }
  public static void Save(Visual v, string path) {
    var rt = new RenderTargetBitmap(1920, 1080, 96, 96, PixelFormats.Pbgra32); rt.Render(v);
    var e = new PngBitmapEncoder(); e.Frames.Add(BitmapFrame.Create(rt)); using (var f = File.Create(path)) e.Save(f);
  }
  // overlay logos on top of an existing background
  public static void Brand(string src, string dst, string[] logos, double[][] rects) {
    var dv = new DrawingVisual(); using (var dc = dv.RenderOpen()) {
      dc.DrawImage(Load(src), new Rect(0, 0, 1920, 1080));
      for (int i = 0; i < logos.Length; i++) { var im = Load(logos[i]); var r = rects[i]; double h = r[2], w = h * im.PixelWidth / im.PixelHeight; if (r.Length > 3 && w > r[3]) { w = r[3]; h = w * im.PixelHeight / im.PixelWidth; }
        double x = r[0] < 0 ? 1920 + r[0] - w : r[0]; if (r.Length > 4) x = (1920 - w) / 2; double y = r.Length > 4 ? (1080 - h) / 2 + r[1] : r[1];
        dc.DrawImage(im, new Rect(x, y, w, h)); }
    }
    Save(dv, dst);
  }
  static BitmapImage Load(string p) { var b = new BitmapImage(); b.BeginInit(); b.CacheOption = BitmapCacheOption.OnLoad; b.UriSource = new Uri(p); b.EndInit(); return b; }
}
'@
[Bg]::FontDir = Join-Path $Root 'fonts'
function S($name, $o) { $s = New-Object Spec; $s.Name = $name; foreach ($k in $o.Keys) { $s.$k = $o[$k] }; $s }
$G = '#12924A'; $GOLD = '#FFC23D'; $CREAM = '#F5F1E6'; $OR = '#F07B1A'; $RED = '#D7263D'
$specs = @(
  (S 'Beyond Sight' @{ Base = @('#020C07', '#06301C', '#0B4A2B'); BaseAngle = 120; Glows = @(@(1380, -60, 820, .55), @(260, 980, 700, .35), @(1500, 900, 520, .18)); GlowCols = @($GOLD, $G, $G)
    RayX = 1380; RayY = -120; Rays = 11; RayA = .2; RayDir = 115; RaySpread = 80; Bokeh = 55; BokehCols = @($GOLD, $CREAM, '#7FD69B'); BokehA = .22; Seed = 11 })
  (S 'Camp Fire' @{ Base = @('#030D08', '#082416', '#0E2A18'); BaseAngle = 100; Glows = @(@(420, 1080, 760, .5), @(160, 1140, 520, .32), @(1100, 980, 600, .22), @(1600, 120, 520, .2)); GlowCols = @($OR, $RED, $GOLD, $G)
    Bokeh = 60; BokehCols = @($OR, $GOLD, '#FFD9A8'); BokehA = .26; BokehMax = 70; Seed = 21 })
  (S 'Golden Dawn' @{ Base = @('#03150C', '#0A3520', '#2D3A12'); BaseAngle = 90; Glows = @(@(960, 1180, 1100, .75), @(960, 1080, 520, .5), @(200, 100, 600, .2)); GlowCols = @($GOLD, '#FFE6A8', $G)
    RayX = 960; RayY = 1200; Rays = 13; RayA = .14; RayDir = 270; RaySpread = 120; Bokeh = 45; BokehCols = @($GOLD, $CREAM); BokehA = .2; Seed = 31 })
  (S 'Scripture Forest' @{ Base = @('#02110D', '#073026', '#0C4236'); BaseAngle = 150; Glows = @(@(1560, 140, 700, .28), @(300, 900, 640, .3)); GlowCols = @($CREAM, '#1FA37A')
    RayX = 1700; RayY = -200; Rays = 8; RayA = .13; RayCol = '#F5F1E6'; RayDir = 125; RaySpread = 50; Bokeh = 48; BokehCols = @($CREAM, '#8FE3C0', $GOLD); BokehA = .18; Seed = 41 })
  (S 'Prayer Night' @{ Base = @('#010604', '#04140D', '#061C13'); BaseAngle = 90; Glows = @(@(960, -120, 820, .3), @(960, 1200, 700, .18)); GlowCols = @($CREAM, $G)
    RayX = 960; RayY = -200; Rays = 7; RayA = .09; RayCol = '#F5F1E6'; RayDir = 90; RaySpread = 46; Bokeh = 30; BokehCols = @($CREAM, '#A8D5BA'); BokehA = .14; Seed = 51; Vignette = .65 })
  (S 'Lyrics Dark' @{ Base = @('#020805', '#05130C', '#071A11'); BaseAngle = 110; Glows = @(@(1500, 200, 600, .16), @(300, 900, 600, .14)); GlowCols = @($GOLD, $G)
    Bokeh = 26; BokehCols = @($GOLD, $CREAM); BokehA = .1; Seed = 61; Vignette = .6 })
  (S 'Offering Gold' @{ Base = @('#0A1D10', '#2A2A0C', '#3E300A'); BaseAngle = 135; Glows = @(@(1400, 760, 900, .55), @(400, 200, 640, .25)); GlowCols = @($GOLD, $G)
    RayX = 1500; RayY = 1250; Rays = 9; RayA = .12; RayDir = 240; RaySpread = 70; Bokeh = 60; BokehCols = @($GOLD, '#FFE6A8', $CREAM); BokehA = .26; Seed = 71 })
  (S 'Clean Charcoal' @{ Base = @('#0A0F0C', '#121A16', '#18221D'); BaseAngle = 135; Glows = @(@(1600, 150, 600, .12), @(250, 950, 560, .1)); GlowCols = @($G, $GOLD)
    Bokeh = 20; BokehCols = @($CREAM, $GOLD); BokehA = .08; Seed = 81 })
  (S 'Hymn Lyrics' @{ Base = @('#020A06', '#06241A', '#0A2E1C'); BaseAngle = 100; Glows = @(@(960, 420, 760, .32), @(1600, 120, 500, .16)); GlowCols = @($GOLD, $G)
    Bokeh = 40; BokehCols = @($GOLD, $CREAM); BokehA = .14; Seed = 91; Staff = $true; Divider = $true; Tag = $true })
  (S 'Hymn Lyrics TV' @{ Base = @('#020A06', '#06241A', '#0A2E1C'); BaseAngle = 100; Glows = @(@(960, 420, 760, .32), @(1600, 120, 500, .16)); GlowCols = @($GOLD, $G)
    Bokeh = 40; BokehCols = @($GOLD, $CREAM); BokehA = .14; Seed = 91; Staff = $true })
)
$bg = Join-Path $Root 'backgrounds'; $br = Join-Path $bg 'branded'; New-Item -ItemType Directory -Force $br | Out-Null
$logo = Join-Path $Root 'logo'
foreach ($s in $specs) {
  $p = Join-Path $bg ('BG - ' + $s.Name + '.png'); [Bg]::Save([Bg]::Build($s), $p)
  if ($s.Name -like 'Hymn*') {
    # hymn backgrounds carry the ANZGAC logo themselves (used full screen with lyrics in the band)
    [Bg]::Brand($p, $p, @("$logo\anzgac-logo-white.png"), [double[][]]@(, @(96, 64, 104, 320)))
  } else {
    [Bg]::Brand($p, (Join-Path $br ('BG - ' + $s.Name + ' (with logo).png')), @("$logo\anzgac-logo-white.png", "$logo\camp-meeting.png"), [double[][]]@(@(96, 64, 120, 360), @(-96, 50, 190, 330)))
  }
  'BG - ' + $s.Name
}
# event title card (holding slide, BibleShow / LyricDisplay idle)
[Bg]::Brand((Join-Path $bg 'BG - Beyond Sight.png'), (Join-Path $br 'BG - Event Title (with logo).png'), @("$logo\camp-meeting-anzgac-white.png"), [double[][]]@(, @(0, 0, 900, 1400, 1)))
'BG - Event Title (with logo)'
