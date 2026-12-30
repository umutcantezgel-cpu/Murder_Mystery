#!/usr/bin/env bash
# Wählt aus den Bildern von kulissen_test.dart je Akte vier aus und legt sie als WebP nach assets/kulissen/.
# Bild 1 ist das der Startseite, 2 bis 4 wechseln am Abend.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p assets/kulissen
waehle() { local akte=$1 nr=1; shift; for k in "$@"; do
  convert "build/kulissen/${akte}_$k.png" -resize 1600x -quality 74 -define webp:method=6 "assets/kulissen/${akte}_$nr.webp"; nr=$((nr + 1)); done; }
waehle schlosskeller heute clique schloss einladung
waehle gewoelbe wart berg freunde liste
waehle ravensmoor haus tage tafel lord
waehle nachtexpress leute stahl reise berge
waehle blue_palm kueste theke motel delia
waehle sendeschluss serie heute mittwoch quast
waehle abendfrieden heute stille nachbarn halm
waehle siegel heute lager welt suche
waehle zartbitter heute tag fabrik staedtchen
waehle maskenball karneval leute palazzo stadt
du -sh assets/kulissen
