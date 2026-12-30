#!/bin/sh
set -eu

VERSION="${1:-0.2.0}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
APP="$DIST/SkyModHub.app"
DMG_STAGE="$DIST/dmg-stage"
ARCH="$(uname -m)"
if [ "$ARCH" = "x86_64" ]; then
  HOST="macos-x86_64"
else
  HOST="macos-arm64"
fi

BLOOD_BIN="${BLOOD_BIN:-$(command -v blood || echo "$HOME/.blood/bin/blood")}"

echo "Building SkyModHub v$VERSION ($HOST) in release mode..."
mkdir -p "$DIST"
cd "$ROOT"
"$BLOOD_BIN" build skymodhub.main --release -o "$DIST/skymodhub-bin"

echo "Assembling $APP..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$DIST/skymodhub-bin" "$APP/Contents/MacOS/SkyModHub"
chmod +x "$APP/Contents/MacOS/SkyModHub"
cp "$ROOT/packaging/icon.icns" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>SkyModHub</string>
    <key>CFBundleExecutable</key>
    <string>SkyModHub</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>io.skymodhub.app</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>SkyModHub</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>15.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "Ad-hoc signing $APP..."
codesign --force --deep --sign - "$APP"

ZIP_OUT="$DIST/SkyModHub-$VERSION-$HOST.zip"
rm -f "$ZIP_OUT"
(cd "$DIST" && ditto -c -k --sequesterRsrc --keepParent "SkyModHub.app" "$ZIP_OUT")

DMG_OUT="$DIST/SkyModHub-$VERSION-$HOST.dmg"
rm -rf "$DMG_STAGE" "$DMG_OUT"
mkdir -p "$DMG_STAGE"
cp -R "$APP" "$DMG_STAGE/"
ln -s /Applications "$DMG_STAGE/Applications"
hdiutil create -volname "SkyModHub" -srcfolder "$DMG_STAGE" -ov -format UDZO "$DMG_OUT"
rm -rf "$DMG_STAGE"

echo "Done:"
ls -lh "$ZIP_OUT" "$DMG_OUT"
