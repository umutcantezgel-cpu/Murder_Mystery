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

berichte=~/Library/Logs/DiagnosticReports

# Der Simulator zeichnet über einen eigenen Dienst (SimMetalHost). Stürzt der ab, nimmt er die App mit, ohne dass
# sie etwas dafür kann. Der Absturzbericht kommt erst nach zwei bis drei Minuten.
grafikdienst_weg() {
  local seit="$1" bericht
  for _ in $(seq 40); do
    bericht="$(find "$berichte" -name 'Runner*.ips' -newer "$seit" 2>/dev/null | head -n 1)"
    if [ -n "$bericht" ]; then
      grep -q 'Connection to SimMetalHost' "$bericht"
      return
    fi
    sleep 5
  done
  return 1
}

# Installiert die App und spielt den Abend: spielen <art> <gerät>
spielen() {
  local art="$1" id="$2" protokoll bis="" ergebnis=0
  xcrun simctl boot "$id" || return 1
  xcrun simctl bootstatus "$id" -b || return 1
  xcrun simctl install "$id" "$app" || return 1
  protokoll="$PWD/$ziel/$art-protokoll.txt"
  xcrun simctl launch --stdout="$protokoll" --stderr="$protokoll" "$id" "$paket" || return 1
  # Auf dem iPad reicht der Weg bis zur Karte, auf dem iPhone wird bis zum Ende gespielt.
  if [ "$art" = iPad ]; then bis=karte; fi
  BIS="$bis" PAUSE_BEI=zur-ermittlung \
  PAUSE_BEFEHL="xcrun simctl launch $id com.apple.Preferences; sleep 8; xcrun simctl launch $id $paket; sleep 5" \
    bash "$hier/geraet_bilder.sh" "$ziel/$art" "xcrun simctl io $id screenshot \"\$BILD\"" || ergebnis=1
  # Eine Einladung aus dem Browser (lib/geraet/schnellstart.dart). Der Simulator fragt vorher, ob er die App öffnen soll.
  if [ "$art" != iPad ]; then
    xcrun simctl openurl "$id" "mordakte://app/beitreten?raum=ABC-DEF" || true
    sleep 6
    xcrun simctl io "$id" screenshot "$ziel/$art/90-einladung.png" || true
  fi
  xcrun simctl terminate "$id" "$paket" || true
  xcrun simctl shutdown "$id" || true
  return "$ergebnis"
}

gut=1
marke="$(mktemp)"
for art in ${GERAETE:-iPhone iPad}; do
  if [ "$art" = klein ]; then
    id="$(xcrun simctl create klein com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation)"
  else
    gefunden="$(geraet "$art")"
    echo "$gefunden"
    id="${gefunden%% *}"
  fi
  touch "$marke"
  if spielen "$art" "$id"; then continue; fi
  # Der Grafikdienst fällt manchmal zweimal hintereinander um. Neu begonnen wird nur, wenn ein frischer Bericht das zeigt.
  geschafft=0
  for _ in 1 2 3; do
    if ! grafikdienst_weg "$marke"; then break; fi
    echo "Der Grafikdienst des Simulators ist abgestürzt, nicht die App. Der Abend beginnt von vorn."
    touch "$marke"
    if spielen "$art" "$id"; then
      geschafft=1
      break
    fi
  done
  if [ "$geschafft" = 0 ]; then gut=0; fi
done
for bericht in "$berichte"/Runner*.ips "$berichte"/SimMetalHost*.ips; do
  if [ -f "$bericht" ]; then head -c 20000 "$bericht" >"$ziel/absturz-$(basename "$bericht" .ips).txt"; fi
done
if grep -E "Unhandled Exception|Terminating app due to" "$ziel"/*-protokoll.txt; then exit 1; fi
[ "$gut" = 1 ]
