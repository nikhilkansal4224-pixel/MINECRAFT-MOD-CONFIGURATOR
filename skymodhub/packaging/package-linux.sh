#!/bin/sh
set -eu

VERSION="${1:-0.2.1}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) DEB_ARCH="amd64"; HOST="linux-x86_64" ;;
  aarch64|arm64) DEB_ARCH="arm64"; HOST="linux-arm64" ;;
  *) echo "Unsupported arch: $ARCH" >&2; exit 1 ;;
esac

STAGE="$DIST/skymodhub_${VERSION}_${DEB_ARCH}"
BLOOD_BIN="${BLOOD_BIN:-$(command -v blood || echo "$HOME/.blood/bin/blood")}"

echo "Building SkyModHub v$VERSION ($HOST) in release mode..."
mkdir -p "$DIST"
cd "$ROOT"
"$BLOOD_BIN" build skymodhub.main --release -o "$DIST/skymodhub-linux"

echo "Assembling Debian installer (.deb)..."
rm -rf "$STAGE"
mkdir -p \
  "$STAGE/DEBIAN" \
  "$STAGE/usr/bin" \
  "$STAGE/usr/share/applications" \
  "$STAGE/usr/share/icons/hicolor/512x512/apps"

cp "$DIST/skymodhub-linux" "$STAGE/usr/bin/skymodhub"
chmod 755 "$STAGE/usr/bin/skymodhub"
cp "$ROOT/packaging/icon.png" "$STAGE/usr/share/icons/hicolor/512x512/apps/skymodhub.png"
chmod 644 "$STAGE/usr/share/icons/hicolor/512x512/apps/skymodhub.png"

cat > "$STAGE/usr/share/applications/skymodhub.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=SkyModHub
Comment=Unified Hypixel Skyblock Mod & Config Manager
Exec=/usr/bin/skymodhub
Icon=skymodhub
Terminal=false
Categories=Game;Utility;
EOF
chmod 644 "$STAGE/usr/share/applications/skymodhub.desktop"

cat > "$STAGE/DEBIAN/control" << EOF
Package: skymodhub
Version: $VERSION
Section: games
Priority: optional
Architecture: $DEB_ARCH
Maintainer: SkyModHub <nikhilkansal4224@gmail.com>
Depends: libc6, libgtk-3-0, libx11-6, libxkbcommon0, libgl1
Description: Unified Hypixel Skyblock Mod & Config Manager
 Zero-config native desktop app that discovers Minecraft instances,
 detects overlapping mod toggles, and writes configs safely with backups.
EOF

DEB_OUT="$DIST/SkyModHub-$VERSION-$HOST.deb"
rm -f "$DEB_OUT"
dpkg-deb --build --root-owner-group "$STAGE" "$DEB_OUT"
rm -rf "$STAGE" "$DIST/skymodhub-linux"

echo "Done:"
ls -lh "$DEB_OUT"
