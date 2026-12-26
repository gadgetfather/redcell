#!/bin/sh
# Builds dist/Redcell.app, which opens with a double-click. Run it on a Mac, from any folder.
set -eu
cd "$(dirname "$0")/.."
app=dist/Redcell.app
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Helpers"
blood build --release redcell.main -o "$app/Contents/MacOS/Redcell"
# The command line tool, for scripts and AI agents. In MacOS/ its name would clash with the app's own.
blood build --release cli_app.main -o "$app/Contents/Helpers/redcell"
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
  <key>CFBundleShortVersionString</key><string>0.2.0</string>
  <key>CFBundleVersion</key><string>2</string>
  <key>CFBundleDocumentTypes</key><array>
    <dict><key>CFBundleTypeName</key><string>Redcell spreadsheet</string><key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Owner</string><key>LSItemContentTypes</key><array><string>in.gadgetfather.redcell.spreadsheet</string></array></dict>
    <dict><key>CFBundleTypeName</key><string>Excel spreadsheet</string><key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Alternate</string><key>LSItemContentTypes</key><array><string>org.openxmlformats.spreadsheetml.sheet</string><string>org.openxmlformats.spreadsheetml.sheet.macroenabled</string><string>org.openxmlformats.spreadsheetml.template</string></array></dict>
    <dict><key>CFBundleTypeName</key><string>Table in a text file</string><key>CFBundleTypeRole</key><string>Editor</string>
      <key>LSHandlerRank</key><string>Alternate</string><key>LSItemContentTypes</key><array><string>public.comma-separated-values-text</string><string>public.tab-separated-values-text</string></array></dict>
    <dict><key>CFBundleTypeName</key><string>Spreadsheet of another app</string><key>CFBundleTypeRole</key><string>Viewer</string>
      <key>LSHandlerRank</key><string>Alternate</string><key>LSItemContentTypes</key><array><string>com.microsoft.excel.xls</string><string>com.microsoft.excel.xlt</string><string>org.oasis-open.opendocument.spreadsheet</string><string>org.oasis-open.opendocument.spreadsheet-template</string><string>com.apple.iwork.numbers.sffnumbers</string><string>com.apple.iwork.numbers.numbers</string></array></dict>
  </array>
  <key>UTExportedTypeDeclarations</key><array>
    <dict><key>UTTypeIdentifier</key><string>in.gadgetfather.redcell.spreadsheet</string><key>UTTypeDescription</key><string>Redcell spreadsheet</string>
      <key>UTTypeIcons</key><dict><key>UTTypeIconBadgeName</key><string>Redcell</string><key>UTTypeIconText</key><string>redcell</string></dict>
      <key>UTTypeConformsTo</key><array><string>public.json</string></array>
      <key>UTTypeTagSpecification</key><dict><key>public.filename-extension</key><array><string>redcell</string></array></dict></dict>
  </array>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
  <key>NSPrincipalClass</key><string>NSApplication</string>
</dict></plist>
PLIST
# Without REDCELL_IDENTITY (a "Developer ID Application" certificate) the app is only for this Mac.
if [ -z "${REDCELL_IDENTITY:-}" ]; then
  codesign --force --sign - --identifier in.gadgetfather.redcell.cli "$app/Contents/Helpers/redcell"
  codesign --force --sign - "$app"
  echo "$app"
  exit
fi
codesign --force --options runtime --timestamp --sign "$REDCELL_IDENTITY" --identifier in.gadgetfather.redcell.cli "$app/Contents/Helpers/redcell"
codesign --force --options runtime --timestamp --sign "$REDCELL_IDENTITY" "$app"
codesign --verify --deep --strict "$app"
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
