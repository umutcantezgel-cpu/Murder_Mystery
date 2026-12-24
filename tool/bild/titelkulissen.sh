#!/usr/bin/env bash
# Der Raum hinter dem Titel eines Kapitels der langen Geschichte: zeichnet ihn und legt ihn nach assets/kulissen/.
#   bash tool/bild/titelkulissen.sh [kapitel…]    ohne Angabe alle
set -euo pipefail
cd "$(dirname "$0")/../.."
BREIT=1 AKTE=$(IFS=,; echo "${*:-geschichte}") flutter test --no-pub tool/bild/kapitelbilder_test.dart
for b in build/titelkulissen/*.png; do
  convert "$b" -modulate 112,104 -quality 70 -define webp:method=6 "assets/kulissen/$(basename "$b" .png)_1.webp"
done
