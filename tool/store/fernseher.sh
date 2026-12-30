#!/usr/bin/env bash
# Nimmt auf, was auf der Webseite im Fernseher und auf dem Handy davor zu sehen ist: build/fernseher/tv-*.png und tvhand-*.png.
# Aufruf: bash tool/store/fernseher.sh [de|en]      danach `node tool/store/webseite.mjs --fernseher`
# Dauert je Sprache etwa eine Viertelstunde, weil ganze Partien gespielt werden. Kein Bild zeigt, wer gräbt oder wo die Elster ist.
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/fernseher
nimm() { # Werkstatt Bild Ziel [VAR=wert…]
  local werkstatt=$1 bild=$2 ziel=$3
  shift 3
  env "$@" SPRACHE="$sprache" flutter test --no-pub -r failures-only "tool/bild/$werkstatt.dart"
  local quelle
  quelle=$(ls -t build/bild/$bild | head -1)
  cp "$quelle" "build/fernseher/$ziel-$sprache.png"
}
for sprache in ${1:-de en}; do
  ende=$([ "$sprache" = de ] || echo "_$sprache")
  nimm foyer_test 'foyer_*_wuensche_*.png' tv-foyer LEUTE=6
  nimm foyer_test 'foyer_*_handy_wunsch_*.png' tvhand-foyer LEUTE=6 HANDY=1 GROESSE=390x844
  nimm saal_partie_test 'partie_vogelfrei_[0-9]*_2_plan*.png' tv-vogelfrei SPIEL=vogelfrei LEUTE=5 BIS=2
  nimm saal_partie_test 'partie_vogelfrei_hand_*_2_plan*.png' tvhand-vogelfrei SPIEL=vogelfrei LEUTE=5 BIS=2 HANDY=1
  nimm saal_partie_test 'partie_maulwurf_[0-9]*_abstimmung*.png' tv-maulwurf SPIEL=maulwurf LEUTE=7 BIS=2
  nimm saal_partie_test 'partie_maulwurf_hand_*_abstimmung'$ende.png tvhand-maulwurf SPIEL=maulwurf LEUTE=5 BIS=2 HANDY=1
  nimm empfang_test 'empfang_*_hauben_fernseher'$ende.png tv-butler WAND=1 LEUTE=6 BIS=2
  nimm empfang_test 'empfang_*_streich_ich_handy'$ende.png tvhand-butler SCHELM=1 LEUTE=5 BIS=1
  nimm grossebuehne_test 'saal_10_*.png' tv-gesucht NUMMERN=gesucht LEUTE=5 BIS=1
  nimm grossebuehne_test 'hand_11_*.png' tvhand-gesucht NUMMERN=gesucht LEUTE=5 BIS=1 HANDY=1
done
