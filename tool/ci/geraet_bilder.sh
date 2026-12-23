#!/usr/bin/env bash
# Macht die Bilder zu tool/geraet/abend_spielen.dart: Die App meldet über Port 8777, wann eine Ansicht steht,
# dieses Skript nimmt sie vom Gerät auf. Endet mit Fehler, wenn der Abend nicht bis zum Schluss kommt.
#   tool/ci/geraet_bilder.sh <ordner> <befehl, der sein Bild nach $BILD schreibt>
# Mit BIS=<name> ist nach diesem Bild Schluss. Mit PAUSE_BEI=<name> und PAUSE_BEFEHL=<befehl> verlässt jemand
# nach dem genannten Bild die App und kommt zurück.
set -euo pipefail
ziel="$1"
aufnehmen="$2"
adresse="http://127.0.0.1:${PORT:-8777}"
mkdir -p "$ziel"

for _ in $(seq 60); do
  if curl -fs --max-time 5 "$adresse/bericht" >/dev/null; then break; fi
  sleep 2
done
ergebnis=abgebrochen
while true; do
  # Zwischen zwei Bildern können Minuten liegen, etwa wenn die Würfel lange kein Glück bringen.
  name="$(curl -fs --max-time 60 "$adresse/bild")" || break
  if [ "$name" = WARTE ]; then continue; fi
  if [[ "$name" == ENDE* ]]; then
    ergebnis="$name"
    break
  fi
  echo "Bild $name"
  BILD="$ziel/$name.png" bash -c "$aufnehmen" || echo "Kein Bild zu $name."
  if [ -n "${BIS:-}" ] && [[ "$name" == *"-$BIS" ]]; then
    ergebnis="ENDE gut"
    break
  fi
  if [ -n "${PAUSE_BEI:-}" ] && [[ "$name" == *"-$PAUSE_BEI" ]]; then
    echo "App verlassen und wieder öffnen."
    bash -c "$PAUSE_BEFEHL"
    BILD="$ziel/$name-zurueck.png" bash -c "$aufnehmen" || true
  fi
done
curl -fs --max-time 10 "$adresse/bericht" | tee "$ziel/bericht.txt" || echo "Die App antwortet nicht mehr." >&2
echo
echo "$ergebnis"
[ "$ergebnis" = "ENDE gut" ]
