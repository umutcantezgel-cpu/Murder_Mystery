#!/usr/bin/env bash
# Verkleinert die Bilder von kapitelbilder_test.dart und legt sie als WebP nach assets/kapitel/.
#   bash tool/bild/kapitelbilder.sh [kapitel…]    ohne Angabe alle aus build/kapitel/
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p assets/kapitel
if [ $# -eq 0 ]; then for b in build/kapitel/*.png; do set -- "$@" "$(basename "$b" .png)"; done; fi
for k in "$@"; do
  convert "build/kapitel/$k.png" -resize 540x -modulate 128,106 -quality 66 -define webp:method=6 "assets/kapitel/$k.webp"
done
du -sh assets/kapitel
