#!/usr/bin/env bash
# Spielt im Android-Emulator einen ganzen Abend (tool/geraet/abend_spielen.dart) und legt nach jedem Schritt ein
# Bild ab. Vor der ersten Ermittlung verlässt jemand die App und kommt zurück. Bricht ab, wenn die App abstürzt.
#   tool/ci/android_start.sh <apk> <zielordner>
set -euo pipefail
apk="$1"
ziel="$2"
hier="$(cd "$(dirname "$0")" && pwd)"
paket=de.codayweb.mordakte
mkdir -p "$ziel"

timeout 180 adb wait-for-device
for _ in $(seq 90); do
  if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; then break; fi
  sleep 2
done
# Der Emulator zeichnet ohne Grafikkarte. In voller Auflösung ist er so ausgelastet, dass adb die Verbindung verliert.
adb shell wm size 720x1600
adb shell wm density 280
adb shell settings put secure show_ime_with_hard_keyboard 1
adb install -r "$apk"
adb forward tcp:8777 tcp:8777
adb logcat -c
adb logcat >"$ziel/protokoll.txt" 2>/dev/null &

adb shell am start -W -n "$paket/.MainActivity" | tee "$ziel/startzeit.txt"
gut=1
PAUSE_BEI=zur-ermittlung \
PAUSE_BEFEHL="adb shell input keyevent 3; sleep 5; adb shell am start -W -n $paket/.MainActivity; sleep 3" \
  bash "$hier/geraet_bilder.sh" "$ziel" '
    for versuch in 1 2 3; do
      if timeout 60 adb exec-out screencap -p >"$BILD" && [ -s "$BILD" ]; then exit 0; fi
      sleep 5
    done
    exit 1' || gut=0

# Eine Einladung aus dem Browser und das Menü am App-Symbol (lib/geraet/schnellstart.dart).
timeout 30 adb shell am start -W -a android.intent.action.VIEW -d "mordakte://app/beitreten?raum=ABC-DEF" || true
sleep 6
timeout 60 adb exec-out screencap -p >"$ziel/90-einladung.png" || true
# Die Sprache aus den Einstellungen von Android („App-Sprachen“, lib/app/sprachwahl.dart), während das Spiel offen ist.
timeout 20 adb shell cmd locale set-app-locales "$paket" --user 0 --locales de-DE || true
sleep 5
timeout 60 adb exec-out screencap -p >"$ziel/91-sprache-aus-android.png" || true
timeout 20 adb shell cmd locale get-app-locales "$paket" --user 0 >"$ziel/sprache.txt" 2>&1 || true

# Die Zeitung über ihre Adresse öffnen und mit der Zurück-Taste von Android wieder hinaus. Das Spiel muss dabei offen bleiben.
timeout 20 adb shell am start -W -a android.intent.action.VIEW -d mordakte://app/zeitung "$paket" >"$ziel/zurueck.txt" 2>&1 || true
sleep 8
timeout 60 adb exec-out screencap -p >"$ziel/92-zeitung.png" || true
timeout 20 adb shell input keyevent KEYCODE_BACK || true
sleep 4
timeout 60 adb exec-out screencap -p >"$ziel/93-nach-zurueck.png" || true
timeout 20 adb shell dumpsys activity activities | grep -m1 -i 'ResumedActivity' >>"$ziel/zurueck.txt" || true
timeout 20 adb shell dumpsys shortcut | grep -A40 "Package: $paket" >"$ziel/symbolmenue.txt" || true

timeout 20 adb shell dumpsys meminfo "$paket" | grep -E 'TOTAL|Graphics|Native Heap' >"$ziel/speicher.txt" || true
{
  timeout 10 adb devices || true
  pgrep -a qemu | cut -c1-200 || echo "Der Emulator läuft nicht mehr."
  free -m
  sudo dmesg 2>/dev/null | tail -n 30 || true
} >"$ziel/rechner.txt"
if grep -E "FATAL EXCEPTION|ANR in $paket|Unhandled Exception" "$ziel/protokoll.txt"; then
  echo "Fehler im Protokoll, siehe protokoll.txt." >&2
  exit 1
fi
[ "$gut" = 1 ]
