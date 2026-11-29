#!/usr/bin/env bash
# Builds the desktop app with Electron for the OS this runs on.
# Usage: bash packaging/desktop/build.sh [version]   -> files in dist/
#   Windows: kaso-dilim-ng-maynila-setup.exe + kaso-dilim-ng-maynila-portable.exe
#   Mac: kaso-dilim-ng-maynila.dmg     Linux: kaso-dilim-ng-maynila.AppImage
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
VERSION="${1:-1.0.0}"
APP="$ROOT/build/desktop-app"
rm -rf "$APP" && mkdir -p "$APP/www" "$ROOT/dist"
cp -r "$ROOT"/index.html "$ROOT"/css "$ROOT"/js "$ROOT"/assets "$APP/www/"
cp "$ROOT/packaging/desktop/main.js" "$ROOT/packaging/desktop/package.json" "$APP/"
cd "$APP"
npm pkg set version="$VERSION"
npm install --no-audit --no-fund
npx electron-builder --publish never
find out -maxdepth 1 -type f \( -name '*.exe' -o -name '*.dmg' -o -name '*.AppImage' \) -exec cp {} "$ROOT/dist/" \;
ls -la "$ROOT/dist"
