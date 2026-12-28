#!/usr/bin/env bash
# StudyBoard · compila la app nativa de macOS (contenedor Swift + WKWebView).
# No requiere Xcode: usa Flutter (web) y las Command Line Tools de Apple.
set -euo pipefail
cd "$(dirname "$0")/.."

ROOT="$PWD"
APP="$ROOT/build/StudyBoard.app"
PLIST="$ROOT/macos_app/Info.plist"
ICON_SRC="$ROOT/assets/branding/icon.png"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$PLIST")"

for tool in flutter swiftc codesign sips iconutil; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Error: falta la herramienta '$tool'." >&2
    exit 1
  fi
done

if [ "${SKIP_WEB:-0}" != "1" ]; then
  echo "→ Compilando Flutter web (v${VERSION})…"
  flutter build web --release --no-web-resources-cdn --no-wasm-dry-run
else
  echo "→ Reutilizando build/web existente…"
  [ -f "$ROOT/build/web/index.html" ] || { echo "Error: no existe build/web; ejecuta sin SKIP_WEB=1." >&2; exit 1; }
fi

echo "→ Preparando StudyBoard.app…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$PLIST" "$APP/Contents/Info.plist"
rm -rf "$APP/Contents/Resources/web"
ditto "$ROOT/build/web" "$APP/Contents/Resources/web"

echo "→ Compilando contenedor nativo…"
swiftc -O -swift-version 5 -framework Cocoa -framework WebKit \
  "$ROOT/macos_app/main.swift" -o "$APP/Contents/MacOS/StudyBoard"

if [ -f "$ICON_SRC" ]; then
  echo "→ Generando AppIcon.icns…"
  ICONSET="$ROOT/build/StudyBoard.iconset"
  rm -rf "$ICONSET"
  mkdir -p "$ICONSET"
  for spec in \
    "16:icon_16x16.png" "32:icon_16x16@2x.png" \
    "32:icon_32x32.png" "64:icon_32x32@2x.png" \
    "128:icon_128x128.png" "256:icon_128x128@2x.png" \
    "256:icon_256x256.png" "512:icon_256x256@2x.png" \
    "512:icon_512x512.png" "1024:icon_512x512@2x.png"; do
    size="${spec%%:*}"
    name="${spec#*:}"
    sips -z "$size" "$size" "$ICON_SRC" --out "$ICONSET/$name" >/dev/null
  done
  iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
  rm -rf "$ICONSET"
fi

echo "→ Firmando en modo ad hoc…"
codesign --force --deep --sign - "$APP" >/dev/null
xattr -cr "$APP" 2>/dev/null || true

echo ""
echo "Listo: $APP"
echo "Ábrelo con: open \"$APP\""
