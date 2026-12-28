#!/usr/bin/env bash
# StudyBoard · instalador local para macOS.
# Instala StudyBoard.app en /Applications (o ~/Applications) a partir del DMG
# de dist/ o de la build local en build/. No descarga nada de internet.
#
# Uso:
#   bash macos_app/scripts/install.sh
#   bash macos_app/scripts/install.sh --dir ~/Applications
#   bash macos_app/scripts/install.sh --app-only
set -euo pipefail
cd "$(dirname "$0")/../.."

ROOT="$PWD"
VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' macos_app/Info.plist)"
DEST="${STUDYBOARD_INSTALL_DIR:-/Applications}"
APP_ONLY=0

usage() {
  cat <<'EOF'
StudyBoard · instalador local para macOS

Uso:
  install.sh [--dir CARPETA] [--app-only]

Opciones:
  --dir CARPETA  Carpeta de destino (por defecto /Applications o STUDYBOARD_INSTALL_DIR).
  --app-only     Instala build/StudyBoard.app sin intentar usar el DMG de dist/.
  -h, --help     Muestra esta ayuda.

El script usa dist/StudyBoard-<versión>.dmg si existe (y verifica SHA256SUMS.txt);
si no, instala build/StudyBoard.app. Para generar el DMG:
  bash macos_app/scripts/make-dmg.sh
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dir)
      [ $# -ge 2 ] || { echo "Error: falta la carpeta después de --dir" >&2; exit 2; }
      DEST="$2"; shift 2 ;;
    --app-only) APP_ONLY=1; shift ;;
    -*) echo "Opción desconocida: $1" >&2; usage >&2; exit 2 ;;
    *) echo "Argumento desconocido: $1" >&2; usage >&2; exit 2 ;;
  esac
done

if ! command -v hdiutil >/dev/null 2>&1; then
  echo "Error: este instalador requiere macOS con hdiutil." >&2
  exit 1
fi

if pgrep -x StudyBoard >/dev/null 2>&1; then
  echo "Error: StudyBoard está abierto. Ciérralo (⌘Q) y vuelve a ejecutar el instalador." >&2
  exit 1
fi

if [ "$DEST" = "/Applications" ] && [ ! -w "/Applications" ]; then
  DEST="$HOME/Applications"
  echo "Aviso: /Applications no es escribible; se instalará en $DEST"
fi
mkdir -p "$DEST"

DMG="$ROOT/dist/StudyBoard-$VERSION.dmg"
SOURCE_APP="$ROOT/build/StudyBoard.app"

if [ "$APP_ONLY" -eq 0 ] && [ -f "$DMG" ]; then
  echo "→ Verificando SHA-256 del DMG…"
  if [ ! -f "$ROOT/dist/SHA256SUMS.txt" ]; then
    echo "Error: falta dist/SHA256SUMS.txt junto al DMG." >&2
    exit 1
  fi
  (
    cd "$ROOT/dist"
    grep " StudyBoard-$VERSION.dmg\$" SHA256SUMS.txt | shasum -a 256 -c - >/dev/null
  )
  echo "  Hash verificado correctamente."

  TMP_DIR="$(mktemp -d)"
  MNT_DIR="$TMP_DIR/mnt"
  mkdir -p "$MNT_DIR"
  MOUNTED=0
  cleanup() {
    if [ "$MOUNTED" = "1" ]; then
      hdiutil detach "$MNT_DIR" >/dev/null 2>&1 || true
    fi
    rm -rf "$TMP_DIR"
  }
  trap cleanup EXIT

  echo "→ Montando el DMG…"
  hdiutil attach -nobrowse -readonly -mountpoint "$MNT_DIR" "$DMG" >/dev/null
  MOUNTED=1
  if [ ! -d "$MNT_DIR/StudyBoard.app" ]; then
    echo "Error: el DMG no contiene StudyBoard.app." >&2
    exit 1
  fi
  echo "→ Instalando en $DEST/StudyBoard.app…"
  rm -rf "$DEST/StudyBoard.app"
  ditto "$MNT_DIR/StudyBoard.app" "$DEST/StudyBoard.app"
  hdiutil detach "$MNT_DIR" >/dev/null 2>&1 || true
  MOUNTED=0
elif [ -d "$SOURCE_APP" ]; then
  echo "→ Instalando build/StudyBoard.app en $DEST/StudyBoard.app…"
  rm -rf "$DEST/StudyBoard.app"
  ditto "$SOURCE_APP" "$DEST/StudyBoard.app"
else
  echo "Error: no hay DMG en dist/ ni app en build/." >&2
  echo "Compila primero con: bash macos_app/build.sh" >&2
  exit 1
fi

xattr -dr com.apple.quarantine "$DEST/StudyBoard.app" 2>/dev/null || true
codesign --verify --deep --strict "$DEST/StudyBoard.app"

echo ""
echo "✓ StudyBoard $VERSION instalado en $DEST/StudyBoard.app"
echo "  Ábrelo con: open \"$DEST/StudyBoard.app\""
