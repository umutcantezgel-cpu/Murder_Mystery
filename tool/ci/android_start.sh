#!/usr/bin/env bash
# Startet die Release-Fassung im Android-Emulator, geht vom Namensdialog bis in den ersten Abend und
# legt nach jedem Schritt ein Bild ab. Bricht ab, wenn die App abstürzt oder nicht mehr läuft.
#   tool/ci/android_start.sh <apk> <zielordner>
set -euo pipefail
apk="$1"
ziel="$2"
paket=de.codayweb.mordakte
mkdir -p "$ziel"

timeout 180 adb wait-for-device
for _ in $(seq 90); do
  if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; then break; fi
  sleep 2
done
adb shell settings put global window_animation_scale 0
adb shell settings put global transition_animation_scale 0
# Der Emulator zeichnet ohne Grafikkarte. In voller Auflösung ist er so ausgelastet, dass adb die Verbindung verliert.
adb shell wm size 720x1600
adb shell wm density 280
adb shell settings put secure show_ime_with_hard_keyboard 0
adb install -r "$apk"
adb logcat -c

groesse="$(adb shell wm size | tail -n 1 | grep -oE '[0-9]+x[0-9]+')"
breite="${groesse%x*}"
hoehe="${groesse#*x}"

pruefen() {
  if ! adb shell pidof "$paket" >/dev/null; then
    echo "Die App läuft nach „$1“ nicht mehr." >&2
    adb logcat -d -b crash,main | grep -iE 'fatal|androidruntime|flutter' | tail -n 60 >&2
    exit 1
  fi
}
bild() {
  for versuch in 1 2 3 4; do
    timeout 60 adb wait-for-device || true
    if timeout 60 adb exec-out screencap -p >"$ziel/$1.png" && [ -s "$ziel/$1.png" ]; then
      pruefen "$1"
      return
    fi
    echo "Bild $1: Versuch $versuch ohne Ergebnis."
    sleep 5
  done
  echo "Kein Bild zu „$1“." >&2
  adb devices >&2
  exit 1
}
# Lage in Promille der Bildschirmgröße, damit es auf jedem Gerät passt.
tippen() { adb shell input tap $((breite * $1 / 1000)) $((hoehe * $2 / 1000)); }

adb shell am start -W -n "$paket/.MainActivity" | tee "$ziel/startzeit.txt"
sleep 4
bild 1-start
sleep 16
bild 2-name
tippen 500 522
sleep 2
adb shell input text Kim
sleep 1
bild 3-eingabe
adb shell input keyevent 66
sleep 4
bild 4-detektei
tippen 500 688
sleep 12
bild 5-abend
adb shell input keyevent 4
sleep 3
bild 6-zurueck
adb shell dumpsys meminfo "$paket" | grep -E 'TOTAL|Graphics|Native Heap' >"$ziel/speicher.txt" || true
adb shell dumpsys window | grep -iE 'KEEP_SCREEN_ON|mCurrentFocus' >"$ziel/fenster.txt" || true
adb logcat -d >"$ziel/protokoll.txt"
if grep -E "FATAL EXCEPTION|ANR in $paket|Unhandled Exception" "$ziel/protokoll.txt"; then
  echo "Fehler im Protokoll, siehe protokoll.txt." >&2
  exit 1
fi
