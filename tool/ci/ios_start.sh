#!/usr/bin/env bash
# Spielt im Simulator einen Abend (tool/geraet/abend_spielen.dart), auf dem iPhone ganz, auf dem iPad bis zur Karte,
# und legt nach jedem Schritt ein Bild ab.
#   GERAETE="iPhone iPad" tool/ci/ios_start.sh <Runner.app> <zielordner>
# Das Gerät „klein“ ist ein iPhone SE: wenig Bildpunkte, gut für langsame Rechner.
set -euo pipefail
app="$1"
ziel="$2"
hier="$(cd "$(dirname "$0")" && pwd)"
paket=de.codayweb.mordakte
mkdir -p "$ziel"

geraet() {
  xcrun simctl list devices available --json | python3 -c '
import json, sys
wunsch = sys.argv[1]
listen = json.load(sys.stdin)["devices"]
for laufzeit in sorted((k for k in listen if "iOS" in k), key=lambda k: [int(t) for t in k.split("iOS-")[1].split("-")], reverse=True):
    for g in listen[laufzeit]:
        if g["name"].startswith(wunsch):
            print(g["udid"], laufzeit.rsplit(".", 1)[-1], g["name"])
            sys.exit()
sys.exit("Kein Simulator für " + wunsch)' "$1"
}

gut=1
for art in ${GERAETE:-iPhone iPad}; do
  if [ "$art" = klein ]; then
    id="$(xcrun simctl create klein com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation)"
  else
    gefunden="$(geraet "$art")"
    echo "$gefunden"
    id="${gefunden%% *}"
  fi
  xcrun simctl boot "$id"
  xcrun simctl bootstatus "$id" -b
  xcrun simctl install "$id" "$app"
  protokoll="$PWD/$ziel/$art-protokoll.txt"
  xcrun simctl launch --stdout="$protokoll" --stderr="$protokoll" "$id" "$paket"
  # Auf dem iPad reicht der Weg bis zur Karte, auf dem iPhone wird bis zum Ende gespielt.
  bis=""
  if [ "$art" = iPad ]; then bis=karte; fi
  BIS="$bis" PAUSE_BEI=zur-ermittlung \
  PAUSE_BEFEHL="xcrun simctl launch $id com.apple.Preferences; sleep 8; xcrun simctl launch $id $paket; sleep 5" \
    bash "$hier/geraet_bilder.sh" "$ziel/$art" "xcrun simctl io $id screenshot \"\$BILD\"" || gut=0
  xcrun simctl terminate "$id" "$paket" || true
  xcrun simctl shutdown "$id"
done
cat ~/Library/Logs/DiagnosticReports/Runner*.ips 2>/dev/null | head -c 20000 >"$ziel/abstuerze.txt" || true
if grep -E "Unhandled Exception|Terminating app due to" "$ziel"/*-protokoll.txt; then exit 1; fi
[ "$gut" = 1 ]
