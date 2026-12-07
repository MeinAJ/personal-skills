#!/bin/zsh
# Example from CleanMac (a disk cleaner). Builds $HOME/CleanMacDemo with junk, installers, large files,
# duplicates and demo apps. Needs /tmp/demo-icon (from scripts/demo-icon.swift) and /tmp/demo-stub (from scripts/stub.c).
# Delete the folder and unregister the demo apps (lsregister -u) after taking screenshots.
# Builds a demo home folder for store screenshots. Big files are APFS clones of a few base files,
# so they report their full size but share disk blocks.
set -e
H="$HOME/CleanMacDemo"
rm -rf "$H"; mkdir -p "$H"
B="$H/.base"; mkdir -p "$B"
mkfile 1g "$B/g1"; mkfile 700m "$B/m700"; mkfile 300m "$B/m300"; mkfile 120m "$B/m120"; mkfile 40m "$B/m40"; mkfile 6m "$B/m6"
c() { mkdir -p "$(dirname "$H/$2")"; cp -c "$B/$1" "$H/$2"; printf "%s" "$2" | dd of="$H/$2" bs=1 seek=0 conv=notrunc 2>/dev/null; }
# Identical copy of an existing demo file (a real duplicate).
d() { mkdir -p "$(dirname "$H/$2")"; cp -c "$H/$1" "$H/$2"; }

# Junk: app caches, browser caches, logs, leftovers of removed apps
c m700 "Library/Caches/com.demo.streamer/Data/cache.db"; c m300 "Library/Caches/com.demo.streamer/Data/storage.db"
c m700 "Library/Caches/Google/Chrome/Default/Cache/data_1"; c m120 "Library/Caches/Google/Chrome/Default/Code Cache/js"
c m300 "Library/Caches/com.demo.designer/cache.bin"; c m120 "Library/Caches/com.demo.designer/fonts.bin"
c m300 "Library/Caches/com.demo.chat/Cache/data_0"
c m120 "Library/Caches/com.demo.updater/update.zip"
c m120 "Library/Caches/com.demo.photoeditor/previews.db"; c m40 "Library/Caches/com.demo.photoeditor/thumbs.db"
c m40 "Library/Logs/com.demo.designer/main.log"; c m6 "Library/Logs/DiagnosticReports/Designer-2026-11-30-101010.ips"
c m40 "Library/Logs/DemoTools/tools.log"
c m120 "Library/Application Support/com.demo.photoeditor/catalog.db"
c m6 "Library/Preferences/com.demo.photoeditor.plist"

# Installers and archives
c m700 "Downloads/Developer Tools.xip"; c m300 "Downloads/Design App 2026.dmg"; c m120 "Downloads/Container Tool.dmg"
c m120 "Downloads/Music Player Installer.pkg"; c m40 "Downloads/Fonts.zip"; c m120 "Desktop/Old Projects.zip"

# Large files
c g1 "Movies/Vacation 2026 4K.mov"; c m700 "Movies/Family Reunion.mp4"; c g1 "Documents/Backups/Project Archive.tar"
c m300 "Music/Live Session.wav"; c m300 "Documents/Design/Brand Assets.psd"; c m120 "Pictures/Panorama.tiff"

# Duplicates (identical content)
c m120 "Documents/Reports/Annual Report 2026.pdf"; d "Documents/Reports/Annual Report 2026.pdf" "Downloads/Annual Report 2026 (1).pdf"
d "Documents/Design/Brand Assets.psd" "Documents/Design/Brand Assets copy.psd"; c m40 "Desktop/Invoice-1024.pdf"; d "Desktop/Invoice-1024.pdf" "Downloads/Invoice-1024.pdf"
d "Movies/Vacation 2026 4K.mov" "Desktop/Vacation 2026 4K.mov"
mkdir -p "$H/Applications"
rm -rf "$B"
du -sh "$H" | cat

# Demo apps with generic names and generated icons, plus their files in Library.
mkfile 900m "$H/.b900"; mkfile 400m "$H/.b400"; mkfile 150m "$H/.b150"; mkfile 30m "$H/.b30"
app() { # app <Name> <bundle id> <symbol> <r> <g> <b> <bundle base> <container base>
  local A="$H/Applications/$1.app"
  mkdir -p "$A/Contents/MacOS" "$A/Contents/Resources"
  cp /tmp/demo-stub "$A/Contents/MacOS/$1"
  cp -c "$H/$7" "$A/Contents/Resources/Content.bin"; printf "%s" "$2" | dd of="$A/Contents/Resources/Content.bin" bs=1 conv=notrunc 2>/dev/null
  /tmp/demo-icon "$3" $4 $5 $6 /tmp/demo-icon.png
  rm -rf /tmp/demo.iconset; mkdir -p /tmp/demo.iconset
  cp /tmp/demo-icon.png /tmp/demo.iconset/icon_512x512@2x.png
  sips -z 512 512 /tmp/demo-icon.png --out /tmp/demo.iconset/icon_512x512.png >/dev/null
  sips -z 256 256 /tmp/demo-icon.png --out /tmp/demo.iconset/icon_256x256.png >/dev/null
  sips -z 128 128 /tmp/demo-icon.png --out /tmp/demo.iconset/icon_128x128.png >/dev/null
  sips -z 64 64 /tmp/demo-icon.png --out /tmp/demo.iconset/icon_32x32@2x.png >/dev/null
  sips -z 32 32 /tmp/demo-icon.png --out /tmp/demo.iconset/icon_32x32.png >/dev/null
  iconutil -c icns /tmp/demo.iconset -o "$A/Contents/Resources/AppIcon.icns"
  cat > "$A/Contents/Info.plist" <<PL
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleIdentifier</key><string>$2</string><key>CFBundleName</key><string>$1</string>
<key>CFBundleExecutable</key><string>$1</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>
PL
  codesign -s - --force --deep "$A" >/dev/null 2>&1 || true
  mkdir -p "$H/Library/Containers/$2/Data"; cp -c "$H/$8" "$H/Library/Containers/$2/Data/store.db"
  printf "%s" "$2" | dd of="$H/Library/Containers/$2/Data/store.db" bs=1 conv=notrunc 2>/dev/null
  mkdir -p "$H/Library/Caches/$2"; cp -c "$H/.b30" "$H/Library/Caches/$2/cache.db"
  mkdir -p "$H/Library/Application Support/$2"; cp -c "$H/.b30" "$H/Library/Application Support/$2/data.db"
  mkdir -p "$H/Library/Logs/$2"; printf "log" > "$H/Library/Logs/$2/app.log"
  mkdir -p "$H/Library/Preferences"; printf "prefs" > "$H/Library/Preferences/$2.plist"
}
app "Video Studio"  com.demo.videostudio  film.fill            0.95 0.35 0.35 .b900 .b900
app "Photo Lab"     com.demo.photolab     camera.fill          0.30 0.55 0.95 .b400 .b900
app "Music Maker"   com.demo.musicmaker   music.note           0.95 0.45 0.75 .b400 .b400
app "Code Editor"   com.demo.codeeditor   chevron.left.forwardslash.chevron.right 0.35 0.40 0.55 .b150 .b400
app "Game Center X" com.demo.gamecenterx  gamecontroller.fill  0.45 0.35 0.90 .b400 .b150
app "Notes Plus"    com.demo.notesplus    note.text            0.98 0.75 0.25 .b30  .b150
app "Weather Now"   com.demo.weathernow   cloud.sun.fill       0.25 0.70 0.95 .b30  .b30
app "Mail Box"      com.demo.mailbox      envelope.fill        0.20 0.60 0.85 .b150 .b30
rm -f "$H"/.b900 "$H"/.b400 "$H"/.b150 "$H"/.b30

# Realistic dates: a few days to several months old.
i=0
find "$H" -type f -not -path "*/Applications/*" | while read -r f; do
  i=$((i + 1)); touch -t $(date -v-$(( (i * 7) % 160 + 2 ))d +%Y%m%d1030) "$f"
done
du -sh "$H" | cat
