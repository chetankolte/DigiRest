#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="DigiRest"
APP_BUNDLE="$ROOT_DIR/.build/app-bundle/$APP_NAME.app"
INSTALL_DIR="$HOME/Applications"

if ! command -v swift >/dev/null 2>&1; then
  echo "Error: Swift is not installed. Install Apple's Command Line Tools with: xcode-select --install"
  exit 1
fi

if ! command -v codesign >/dev/null 2>&1; then
  echo "Error: codesign was not found. Run this script on macOS with Apple's Command Line Tools installed."
  exit 1
fi

cd "$ROOT_DIR"
echo "Building $APP_NAME in Release mode..."
swift build -c release

EXECUTABLE="$ROOT_DIR/.build/release/$APP_NAME"
if [[ ! -f "$EXECUTABLE" ]]; then
  echo "Error: build completed but executable was not found at $EXECUTABLE"
  exit 1
fi

rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"
cp "$EXECUTABLE" "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

cat > "$APP_BUNDLE/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.personal.digirest</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.3.0</string>
    <key>CFBundleVersion</key>
    <string>3</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signing is sufficient for a personal local installation.
codesign --force --deep --sign - "$APP_BUNDLE"

echo ""
echo "Built: $APP_BUNDLE"

if [[ "${1:-}" == "--install" ]]; then
  mkdir -p "$INSTALL_DIR"

  # Stop any running copy before replacing either app bundle.
  killall "$APP_NAME" 2>/dev/null || true

  rm -rf "$INSTALL_DIR/$APP_NAME.app"
  ditto "$APP_BUNDLE" "$INSTALL_DIR/$APP_NAME.app"

  # Remove legacy build output from this project directory, if present.
  rm -rf "$ROOT_DIR/dist/$APP_NAME.app"
  rmdir "$ROOT_DIR/dist" 2>/dev/null || true

  echo "Installed: $INSTALL_DIR/$APP_NAME.app"
  echo "The build copy is kept in the hidden .build directory to avoid a second Spotlight result."
  echo "Launch with: open \"$INSTALL_DIR/$APP_NAME.app\""
else
  echo "Build output: $APP_BUNDLE"
  echo "To install for your user, run: ./Scripts/build.sh --install"
fi
