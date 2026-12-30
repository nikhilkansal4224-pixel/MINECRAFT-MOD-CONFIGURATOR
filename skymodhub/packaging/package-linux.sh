#!/bin/sh
set -eu

VERSION="${1:-0.2.0}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DIST="$ROOT/dist"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64) HOST="linux-x86_64" ;;
  aarch64|arm64) HOST="linux-arm64" ;;
  *) HOST="linux-$ARCH" ;;
esac
STAGE="$DIST/SkyModHub-$VERSION-$HOST"
BLOOD_BIN="${BLOOD_BIN:-$(command -v blood || echo "$HOME/.blood/bin/blood")}"

echo "Building SkyModHub v$VERSION ($HOST) in release mode..."
mkdir -p "$DIST"
cd "$ROOT"
"$BLOOD_BIN" build skymodhub.main --release -o "$DIST/skymodhub-linux"

rm -rf "$STAGE"
mkdir -p "$STAGE"
cp "$DIST/skymodhub-linux" "$STAGE/skymodhub"
chmod +x "$STAGE/skymodhub"
cp "$ROOT/packaging/icon.png" "$STAGE/skymodhub.png"

cat > "$STAGE/skymodhub.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=SkyModHub
Comment=Unified Hypixel Skyblock Mod & Config Manager
Exec=skymodhub
Icon=skymodhub
Terminal=false
Categories=Game;Utility;
EOF

cat > "$STAGE/install.sh" << 'EOF'
#!/bin/sh
set -eu
DIR="$(cd "$(dirname "$0")" && pwd)"
BIN_DIR="$HOME/.local/bin"
APP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/.local/share/icons/hicolor/512x512/apps"
mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR"
cp "$DIR/skymodhub" "$BIN_DIR/skymodhub"
chmod +x "$BIN_DIR/skymodhub"
cp "$DIR/skymodhub.png" "$ICON_DIR/skymodhub.png"
sed "s|^Exec=.*|Exec=$BIN_DIR/skymodhub|" "$DIR/skymodhub.desktop" > "$APP_DIR/skymodhub.desktop"
echo "Installed SkyModHub to $BIN_DIR/skymodhub"
echo "Make sure $BIN_DIR is on your PATH."
EOF
chmod +x "$STAGE/install.sh"

TAR_OUT="$DIST/SkyModHub-$VERSION-$HOST.tar.gz"
rm -f "$TAR_OUT"
tar -C "$DIST" -czf "$TAR_OUT" "SkyModHub-$VERSION-$HOST"
rm -rf "$STAGE"

echo "Done:"
ls -lh "$TAR_OUT"
