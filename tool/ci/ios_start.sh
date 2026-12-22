#!/usr/bin/env bash
# Startet die App im Simulator auf einem iPhone und einem iPad und legt von beiden Bilder ab.
#   tool/ci/ios_start.sh <Runner.app> <zielordner>
set -euo pipefail
app="$1"
ziel="$2"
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

for art in "iPhone" "iPad"; do
  gefunden="$(geraet "$art")"
  echo "$gefunden"
  id="${gefunden%% *}"
  xcrun simctl boot "$id"
  xcrun simctl bootstatus "$id" -b
  xcrun simctl install "$id" "$app"
  protokoll="$PWD/$ziel/$art-protokoll.txt"
  xcrun simctl launch --stdout="$protokoll" --stderr="$protokoll" "$id" "$paket"
  sleep 6
  xcrun simctl io "$id" screenshot "$ziel/$art-1-start.png"
  sleep 45
  xcrun simctl io "$id" screenshot "$ziel/$art-2-name.png"
  # Erst ganz lesen, dann suchen: Bricht grep die Leitung früh ab, gälte die App fälschlich als beendet.
  laufend="$(xcrun simctl spawn "$id" launchctl list)"
  if [[ "$laufend" != *"$paket"* ]]; then
    echo "Die App läuft auf $art nicht mehr." >&2
    tail -n 60 "$protokoll" >&2
    cat ~/Library/Logs/DiagnosticReports/Runner*.ips 2>/dev/null | head -c 8000 >&2 || true
    exit 1
  fi
  xcrun simctl terminate "$id" "$paket" || true
  xcrun simctl shutdown "$id"
done
if grep -E "Unhandled Exception|Terminating app due to" "$ziel"/*-protokoll.txt; then exit 1; fi
