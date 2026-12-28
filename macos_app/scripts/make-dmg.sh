#!/usr/bin/env bash
# StudyBoard · compila y empaqueta un DMG distribuible + SHA256SUMS.txt
set -euo pipefail
cd "$(dirname "$0")/../.."

ROOT="$PWD"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' macos_app/Info.plist)"
APP="$ROOT/build/StudyBoard.app"
DIST="$ROOT/dist"
STAGE="$DIST/dmg"
DMG="$DIST/StudyBoard-$VERSION.dmg"

echo "→ Compilando StudyBoard ${VERSION}…"
bash macos_app/build.sh

if [ ! -d "$APP" ]; then
  echo "Error: no se generó $APP" >&2
  exit 1
fi

echo "→ Preparando contenido del DMG…"
rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
ditto "$APP" "$STAGE/StudyBoard.app"
ln -s /Applications "$STAGE/Aplicaciones"

echo "→ Creando ${DMG}…"
hdiutil create -volname "StudyBoard $VERSION" -srcfolder "$STAGE" -ov -format UDZO "$DMG" >/dev/null

echo "→ Calculando SHA-256…"
(
  cd "$DIST"
  shasum -a 256 "StudyBoard-$VERSION.dmg" > SHA256SUMS.txt
)
rm -rf "$STAGE"

echo ""
echo "Empaquetado: $DMG"
cat "$DIST/SHA256SUMS.txt"
