#!/bin/sh
# Builds dist/Redcell.app, which opens with a double-click. Run it on a Mac, from any folder.
set -eu
cd "$(dirname "$0")/.."
app=dist/Redcell.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build --release redcell.main -o "$app/Contents/MacOS/Redcell"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>in.gadgetfather.redcell</string>
  <key>CFBundleName</key><string>Redcell</string>
  <key>CFBundleDisplayName</key><string>Redcell</string>
  <key>CFBundleExecutable</key><string>Redcell</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
# Signed for this Mac only. A download for others needs a Developer ID.
codesign --force --sign - "$app"
echo "$app"
