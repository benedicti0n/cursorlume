#!/bin/zsh
set -e

APP_NAME="CursorLume"
BUNDLE_ID="com.cursorlume.app"
BUILD_DIR=".build/debug"
APP_BUNDLE="$APP_NAME.app"

echo "Building CursorLume..."
swift build

echo "Creating app bundle..."
rm -rf "$APP_BUNDLE"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"
cp "scripts/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
cp -R "Resources/"* "$APP_BUNDLE/Contents/Resources/" 2>/dev/null || true

echo "Created $APP_BUNDLE"
echo "You can open it with: open $APP_BUNDLE"
