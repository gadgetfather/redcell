#!/bin/sh
# Builds dist/Redcell.app, which opens with a double-click. Run it on a Mac, from any folder.
set -eu
cd "$(dirname "$0")/.."
app=dist/Redcell.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
blood build --release redcell.main -o "$app/Contents/MacOS/Redcell"
cp logo/Redcell.icns "$app/Contents/Resources/"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>in.gadgetfather.redcell</string>
  <key>CFBundleName</key><string>Redcell</string>
  <key>CFBundleDisplayName</key><string>Redcell</string>
  <key>CFBundleExecutable</key><string>Redcell</string>
  <key>CFBundleIconFile</key><string>Redcell</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.1.0</string>
  <key>CFBundleVersion</key><string>1</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
# Without REDCELL_IDENTITY (a "Developer ID Application" certificate) the app is only for this Mac.
if [ -z "${REDCELL_IDENTITY:-}" ]; then
  codesign --force --sign - "$app"
  echo "$app"
  exit
fi
codesign --force --options runtime --timestamp --sign "$REDCELL_IDENTITY" "$app"
codesign --verify --strict "$app"
# REDCELL_PROFILE names a login saved with `xcrun notarytool store-credentials`. Apple checks the app and
# its answer is attached, so that it opens on other Macs without a warning, even offline.
if [ -n "${REDCELL_PROFILE:-}" ]; then
  ditto -c -k --keepParent "$app" dist/check.zip
  xcrun notarytool submit dist/check.zip --keychain-profile "$REDCELL_PROFILE" --wait --timeout 2h
  rm dist/check.zip
  xcrun stapler staple "$app"
  spctl -a -vv "$app"
fi
ditto -c -k --keepParent "$app" dist/Redcell.zip
echo "$app dist/Redcell.zip"
