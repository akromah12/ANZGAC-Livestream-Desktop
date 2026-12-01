ANZGAC - 9th Annual Camp Meeting 2026 - "Beyond Sight: Discovering God Beyond the Visible"
Livestream package for vMix + BibleShow + LyricDisplay (built from the Melbourne-Ghana SDA package)

START
  1. Open vMix preset:  Documents\vMixStorage\Camp Meeting 2026.vmix   (copy in vmix\)
  2. Double-click Graphics\Start Control Panel.cmd  -> http://127.0.0.1:8091/control/Control%20Panel.html
     (MGSDA panel stays on port 8090, so both can exist side by side)
  3. BibleShow: pick an ANZ- theme (ANZ-LowerThird-Transparent over camera, ANZ-ScriptureForest etc. full screen)
  4. LyricDisplay: templates "ANZGAC Projection - Beyond Sight / Forest", "ANZGAC TV - Music Background",
     stage "ANZGAC Stage Display". Hymns: same English / Twi / English + Twi library.

CONTROL PANEL - SHOW RUNNING (top of the left menu)
  Program Rundown  Plan the whole programme once (speakers, hymns, announcements, screens) and press NEXT
                   during the service. Add / duplicate / delete items, drag or type a number to reorder,
                   several named rundowns (e.g. Friday Evening, Sabbath Morning), Export / Import to move between PCs.
                   Saved automatically to Graphics\control\data\rundowns.json (previous copy kept as .bak).
  Guests & Speakers  Type each guest once (name, title, topic, photo). "Photo LT" / "Name LT" / "Sermon LT"
                   show them now; "+ Rundown" adds them to the current rundown. Photos are copied into
                   Graphics\images\speakers. Saved to Graphics\control\data\guests.json.
  Cameras          Every camera added in vMix (capture cards, webcams, NDI, SRT / streams, video calls) appears
                   automatically with tally and Preview / Cut / Fade / Stinger. Keys 1-9 = camera 1-9 (Shift = preview).
                   No video is shown, so it adds no load.
  Layouts          Side by Side, Preacher + Presentation, Lyrics Band, Picture in Picture: pick the camera /
                   presentation for each window; the panel sizes and places them on one "LAYOUT" input in vMix
                   (made automatically; save the preset to keep it). Also as Program Rundown items.
  Recording        Start / Stop vMix recording, recording timer. vMix names the file itself (set its folder once in vMix:
                   the cog next to Record > Filename; the API cannot change it). Tell the panel that folder and where to
                   keep recordings: after each Stop it moves the new file there named "<date time> - <name>".
                   Recent recordings are listed.
  Videos           + Add video files (copied into the videos folder) and play them in vMix: Play/Pause, Restart, Loop,
                   progress, Preview / Cut / Fade / Stinger (follow LIVE / IN-HOUSE / BOTH). Videos start when they go on
                   air and pause when they come off. "+ Rundown" adds a video step. Highlights videos are listed too.
  Highlights       Show a highlights video you have already trimmed and edited in a branded frame (FRAME - Highlights).
                   + Add highlights video (copied into the highlights folder), pick the video, choose Landscape 16:9 or
                   Portrait 9:16 (phone video), type the title, description and date (shown as a lower third; title "-"
                   hides it), then Build -> PREVIEW and Fade / Cut / Stinger. The video starts from the beginning when it
                   goes on air, plays with sound, and pauses when it comes off. Play / Pause / From the start buttons,
                   "Update text live", and "+ Add to Program Rundown".
  Music link       Countdown: "Music link" play / play + fade out at zero / fade out, plus an optional song (blank = the
                   whole playlist). Welcome, Be Right Back, Thank You and After Stream: play / fade out + song.
  Videos, recordings, highlights and music files are not uploaded to GitHub (too large / per event).
  Music            Background music: add songs (Graphics\music), playlist in vMix ("MUSIC", audio only), Play / Pause,
                   Previous / Next, pick a song, Auto-play next, Loop, Shuffle, volume, Fade in, Fade out & stop.
                   Countdown can play music and fade it out at zero; Rundown has music steps. Not uploaded to GitHub.
  Presentations    Add a PowerPoint file: it is copied into Graphics\presentations and added to vMix. Then Previous /
                   Next / Go to slide, and Preview / Cut / Fade / Stinger. Keys: Right, Page Down or Space = next;
                   Left or Page Up = previous; Home = first (clickers work). Needs Microsoft PowerPoint on the vMix PC.
  vMix Inputs      Rename and reorder vMix inputs (type a number, use the arrows or drag). Press "Save vMix
                   preset" afterwards. Panel buttons follow a renamed input automatically.
  (These pages need the panel opened with Start Control Panel; opened as a plain file they only save in that browser.)
  Panel pop-ups (confirm delete, names, warnings) use SweetAlert2 v11.14.5 (MIT licence), kept locally in
  Graphics\control\vendor so it works without internet.

IN-HOUSE SCREENS (projector / TVs) SEPARATE FROM LIVE
  Switch at the top of the panel: LIVE | IN-HOUSE | BOTH. Every button (graphics, hymns, Bible, Cameras, Presentations,
  Layouts, Music steps) sends to the chosen place. Program Rundown items can have their own "Send to".
  - vMix 4K / Pro / Max (and the Trial): a second mixer "IN-HOUSE" (vMix Mix input) is made automatically, with its own
    fades, cuts, stingers and lower thirds (in-house overlay channels 6 lower third, 7 bug, 8 ticker).
  - Other editions: in-house screens are switched directly (cut only, no in-house lower thirds).
  - In-house graphics use their own inputs (IH - FS A, IH - FS B, IH - LT, made when first needed), so the live graphics
    are never changed by in-house work. BOTH gives in-house its own copy too. Extra cost measured: about +1.1 GB memory,
    no extra CPU or graphics-card load to speak of.
  Screens page: + Add screen (name), Connected as (Fullscreen 1/2 = HDMI display, Output 2/3/4 = NDI or card,
  External 2), Shows (In-house / Same as live / vMix preview), Apply, Identify (shows the screen name for 5 s), Black.
  Also: "Show live on in-house now", "In-house to black", vMix Fullscreen ON/OFF. Pick the HDMI display for Fullscreen
  in vMix Settings > Outputs; turn on NDI for Output 2-4 there too. Save the vMix preset to keep the new inputs.
  The header shows what is on LIVE and on IN-HOUSE.
LOW MEMORY: SHARED vMix INPUTS (Camp Meeting 2026.vmix)
  7 browser inputs instead of 24 (measured on this PC: about 11 GB -> 4.2 GB, 147 -> 45 vMix/browser processes):
    LT - Lower Third   every lower third on Overlay 1        FS - A / FS - B   every full screen (the panel uses the one
    FRAME - Layout     both frame layouts                     that is NOT on air, so fades and stingers still work)
    LOGO - Bug (ANZGAC and Camp bug), LT - Hymn Lyrics, FS - Hymn Lyrics   unchanged
  Keep those names; the panel finds them by name. Previous preset: Documents\vMixStorage\Camp Meeting 2026.vmix.bak-before-slots

GRAPHICS
  Lower thirds  Speaker, Speaker Photo, Program, Up Next, Sermon Title, Bible Verse, Hymn, Announcement,
                Follow Us, Custom (build your own: colour, square, position, size)
  Ticker        scrolling bar on Overlay 5 (own input "LT - Ticker"): one message per line; Continuous scroll,
                Scroll once, Rotate or Static; speed; top or bottom. Stays up while other lower thirds change.
  Full screens  Countdown, Welcome, Bible Verse, Sermon, Offering, Prayer, Announcement, Be Right Back,
                Thank You, After Stream
  Hymns         LT - Hymn Lyrics and FS - Hymn Lyrics (new Camp Meeting style; old design kept as
                "FS - Hymn Lyrics Classic.html")
  Logos         ANZGAC Bug (name beside logo), Camp Bug (Camp Meeting logo + theme, uses the "LOGO - Bug" input),
                Camp Meeting full-screen logo, Camp Reveal (uses the "LOGO - Reveal" input),
                ANZGAC Reveal, Spin Loop
  Bible         BIBLESHOW - NDI (full screen) and BIBLESHOW - Lower Third (choose the
                ANZ-LowerThird-Transparent theme in BibleShow first)

FOLDERS
  Graphics\overlays      all lower thirds / full screens / logo / hymn graphics (effects off by default; fx=1 turns on)
  Graphics\backgrounds   blurred backgrounds (+ branded\ with logos, BG - Event Title holding slide)
  Graphics\logo          transparent ANZGAC + Camp Meeting logos (source\ = original artwork)
  Graphics\stinger       Stinger - Beyond Sight (50fps, cut at 600ms).mov
  bibleshow\             ANZ- themes and pictures (installed into C:\BibleShow5)
  lyricdisplay\          template JSON snapshot
  tools\                 scripts that rebuild logos, backgrounds, stinger, BibleShow themes, LyricDisplay templates

BEFORE USE
  FS - Offering: type the ANZGAC account name, BSB and account number in the Control Panel.
  The QR card only shows when you give a QR image (no MGSDA details are included).

  vMix | OBS      Box at the top right of the panel: run the service in vMix or in OBS Studio, same pages and buttons.
                   OBS needs its scenes once: close OBS, run obs\Set up OBS.cmd (in the package folder). The panel
                   connects through OBS WebSocket and switches OBS to this package's scenes. See obs\README.txt.

  iPad / phone      Run the panel from an iPad or phone on the same Wi-Fi (vMix or OBS stays on this PC).
                    Once: double-click control\Allow iPad access (run once).cmd and click Yes, then restart
                    Start Control Panel. On the panel's "iPad / phone" page set a PIN (4-8 digits); it shows
                    the address and a QR code to scan. Other devices must enter the PIN; 5 wrong tries = 1 minute
                    wait. Saving a new PIN signs every device out. "Turn off other devices" removes the PIN.
                    Lyrics in OBS: the hymn lyrics pages load through this panel's server so they can reach
                    LyricDisplay, so keep Start Control Panel open while OBS shows lyrics.
                    On a phone or iPad held upright the page list is under "☰ Menu". OBS's password stays on the PC
                    (the PC signs the OBS login for other devices). If OBS refuses its password, the panel asks for it
                    once (OBS: Tools > WebSocket Server Settings > Show Connect Info) and keeps it on this PC.
  BibleShow         Custom themes show the reference under the verse (full screen: verse in the middle, reference
                    near the bottom; lower third: reference on the last line). Re-pick the theme in BibleShow to load it.
