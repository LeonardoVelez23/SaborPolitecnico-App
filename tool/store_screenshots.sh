#!/usr/bin/env bash
# Regenera las capturas de la ficha de Google Play en
# docs/store/play/screenshots/ (1080 × 1920 px, tema claro, español).
#
# Descarga una vez la fuente Inter (la de la app; google_fonts la baja en
# tiempo de ejecución y en las pruebas no hay red) a build/store_fonts/ y
# ejecuta test/store/store_screenshots_test.dart con --update-goldens.
set -euo pipefail
cd "$(dirname "$0")/.."

FONTS=build/store_fonts
if [ ! -f "$FONTS/Inter-Regular.ttf" ]; then
  mkdir -p "$FONTS"
  tmp=$(mktemp -d)
  curl -sSL -o "$tmp/inter.zip" \
    https://github.com/rsms/inter/releases/download/v4.1/Inter-4.1.zip
  for w in Regular Medium SemiBold Bold ExtraBold; do
    unzip -j -o -q "$tmp/inter.zip" "extras/ttf/Inter-$w.ttf" -d "$FONTS"
  done
  rm -rf "$tmp"
fi

STORE_SCREENSHOTS=1 STORE_FONTS_DIR="$PWD/$FONTS" \
  flutter test --update-goldens test/store/store_screenshots_test.dart
