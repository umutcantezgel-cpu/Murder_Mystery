#!/usr/bin/env bash
# Legt die freigestellten Figuren aus plakate_test.dart als WebP nach assets/plakate/.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p assets/plakate
for b in build/plakate/*.png; do
  convert "$b" -quality 82 -define webp:method=6 -define webp:alpha-quality=90 "assets/plakate/$(basename "$b" .png).webp"
done
du -sh assets/plakate
echo "Danach tool/bild/plakate_klein.sh: Die Startseite zeigt kleine fertige Plakate."
