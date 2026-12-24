#!/usr/bin/env bash
# Kleine Plakate der Startseite: zeichnet sie und legt sie als WebP nach assets/plakate/klein/.
set -euo pipefail
cd "$(dirname "$0")/../.."
flutter test --no-pub tool/bild/plakate_klein_test.dart
mkdir -p assets/plakate/klein
for b in build/plakate_klein/*.png; do
  convert "$b" -quality 84 -define webp:method=6 "assets/plakate/klein/$(basename "$b" .png).webp"
done
du -sh assets/plakate/klein
