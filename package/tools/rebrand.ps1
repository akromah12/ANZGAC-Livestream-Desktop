# One-off: turns the copied Melbourne-Ghana SDA graphics into the ANZGAC Camp Meeting 2026 package.
# Safe to re-run (replacements only match the old text). ASCII-only on purpose (PowerShell 5.1).
param([string]$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\Graphics')).Path)
$utf8 = New-Object Text.UTF8Encoding $false
$DOT = [string][char]0x00B7
$R = [ordered]@{
  # logos
  'logo/logo-mark-white.png' = 'logo/anzgac-flame.png'
  '<b>Melbourne-Ghana</b>Seventh-day Adventist Fellowship' = '<b>ANZGAC</b>9th Annual Camp Meeting ' + $DOT + ' 2026'
  # welcome / thank you / countdown wording
  '"headline": "Happy Sabbath", "line": "Melbourne-Ghana Seventh-day Adventist Fellowship", "detail": "Divine Service"' = '"headline": "Camp Meeting 2026", "line": "Beyond Sight: Discovering God Beyond the Visible", "detail": "9th Annual ANZGAC Camp Meeting"'
  '"right": "Worship · Fellowship · Mission"' = '"right": "2 Corinthians 4:18"'
  '"headline": "Happy Sabbath", "line": "See you next Sabbath · Sabbath School 9:30am · Divine Service 11:00am"' = '"headline": "God Bless You", "line": "Join us for the next session · 9th Annual Camp Meeting 2026"'
  '"right": "God bless you"' = '"right": "Beyond Sight"'
  '"service": "Sabbath Divine Service"' = '"service": "Camp Meeting 2026"'
  '"right": "Happy Sabbath"' = '"right": "Beyond Sight"'
  '"detail": "Welcome · Grab your Bible and join us"' = '"detail": "Beyond Sight · Grab your Bible and join us"'
  '"handle": "Melbourne-Ghana SDA"' = '"handle": "ANZGAC"'
  '"program": "Divine Service"' = '"program": "Morning Devotion"'
  '"title": "Divine Service"' = '"title": "Camp Meeting 2026"'
  '"headline": "Youth Camp 2027", "body": "Join us for four days of worship, friendship and adventure. Registration is now open for all young people aged 12–25."' = '"headline": "Camp Meeting Programme", "body": "Morning devotion, Bible study, seminars and evening worship. Check the programme for today''s sessions and speakers."'
  '"date": "Jan 14–17", "place": "Camp Howqua, VIC"' = '"date": "Today", "place": "Main Auditorium"'
  '"headline": "Youth Camp Registration Open", "detail": "Sign up after service · Foyer"' = '"headline": "Lunch is served after this session", "detail": "Dining hall · All welcome"'
  'Melbourne-Ghana SDA Fellowship' = 'ANZGAC Camp Meeting 2026'
  'Melbourne-Ghana Seventh-day Adventist Fellowship' = 'Australia & New Zealand Ghanaian Seventh-day Adventist Community'
  '>Melbourne-Ghana</span>' = '>ANZGAC</span>'
  '>Seventh-day Adventist</span>' = '>9th Annual Camp Meeting</span>'
  '>Fellowship</span>' = '>Beyond Sight ' + $DOT + ' 2026</span>'
  ('Worship ' + $DOT + ' Fellowship ' + $DOT + ' Mission') = 'Beyond Sight: Discovering God Beyond the Visible'
  'Melbourne-Ghana SDA' = 'ANZGAC Camp Meeting'
  # offering: no MGSDA bank details or QR; operator fills these in from the Control Panel
  '"acct": "Melbourne Ghana S.D.A Group", "bsb": "083-310", "accno": "75-910-7065"' = '"acct": "ANZGAC", "bsb": "(enter BSB)", "accno": "(enter account no.)"'
  'src="../images/qr-giving.png"' = 'src="../images/qr-placeholder.png"'
  # background names
  'Worship Warm' = 'Beyond Sight'
  'Worship Ember' = 'Camp Fire'
  'Sabbath Dawn' = 'Golden Dawn'
  'Scripture Navy' = 'Scripture Forest'
  'Prayer Navy' = 'Prayer Night'
  # colours: orange accent -> ANZGAC green, navy tints -> mint
  'rgba(245,130,31' = 'rgba(18,146,74'
  'rgba(245, 130, 31' = 'rgba(18, 146, 74'
  "'245,130,31'" = "'76,201,120'"
  "'159,179,212'" = "'143,227,192'"
  "'252,163,17', '245,130,31', '244,237,228'" = "'255,194,61', '76,201,120', '245,241,230'"
  'background:var(--orange)' = 'background:var(--chip)'
  'rgba(255, 236, 210, .22)' = 'rgba(255, 240, 200, .22)'
  # folder name / panel
  'ChurchGraphics' = 'Graphics'
  '127.0.0.1:8090' = '127.0.0.1:8091'
  'localhost:8090' = 'localhost:8091'
  '+:8090' = '+:8091'
  "'8090'" = "'8091'"
  'Stinger - Adventist Sweep (50fps, cut at 600ms).mov' = 'Stinger - Beyond Sight (50fps, cut at 600ms).mov'
}
$files = Get-ChildItem $Root -Recurse -File -Include *.html, *.css, *.js, *.ps1, *.cmd
foreach ($f in $files) {
  $t = [IO.File]::ReadAllText($f.FullName); $o = $t
  foreach ($k in $R.Keys) { $t = $t.Replace($k, $R[$k]) }
  if ($t -ne $o) { [IO.File]::WriteAllText($f.FullName, $t, $utf8); 'updated ' + $f.FullName.Substring($Root.Length + 1) }
}
foreach ($p in @(@('Worship Warm', 'Beyond Sight'), @('Worship Ember', 'Camp Fire'), @('Scripture Navy', 'Scripture Forest'), @('Prayer Navy', 'Prayer Night'))) {
  $a = Join-Path $Root ('overlays\MOTION - ' + $p[0] + '.html'); if (Test-Path $a) { Rename-Item $a ('MOTION - ' + $p[1] + '.html') }
}
