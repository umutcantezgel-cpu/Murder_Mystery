#!/usr/bin/env bash
# Öffnet die App auf einem nachgebauten Android-Fernseher von dessen Startbildschirm aus und bedient sie nur mit den Tasten der
# Fernbedienung: Bühne aufbauen, ohne Handys weiterspielen, Name auf der Schreibmaschine, ein Kapitel. Nach jedem
# Abschnitt ein Bild. Bricht ab, wenn die App abstürzt oder nach Zurück nicht mehr da ist.
#   tool/ci/android_fernseher.sh <apk> <zielordner>
set -euo pipefail
apk="$1"
ziel="$2"
paket=de.codayweb.mordakte
mkdir -p "$ziel"

timeout 300 adb wait-for-device
for _ in $(seq 150); do
  if [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; then break; fi
  sleep 2
done
# Ohne Grafikkarte ist die volle Auflösung zu viel. 960 × 540 Einheiten bleiben es.
adb shell wm size 1280x720
adb shell wm density 213
adb install -r "$apk"
adb logcat -c
adb logcat >"$ziel/protokoll.txt" 2>/dev/null &

nr=0
bild() {
  nr=$((nr + 1))
  timeout 60 adb exec-out screencap -p >"$ziel/$(printf '%02d' "$nr")-$1.png" || true
}
# Tasten der Reihe nach: h hoch, u unten, l links, r rechts, o OK, O OK gehalten, z Zurück, eine Zahl wartet Sekunden.
druecke() {
  local zeichen
  for zeichen in $(echo "$1" | grep -o .); do
    case "$zeichen" in
      h) adb shell input keyevent KEYCODE_DPAD_UP ;;
      u) adb shell input keyevent KEYCODE_DPAD_DOWN ;;
      l) adb shell input keyevent KEYCODE_DPAD_LEFT ;;
      r) adb shell input keyevent KEYCODE_DPAD_RIGHT ;;
      o) adb shell input keyevent KEYCODE_DPAD_CENTER ;;
      O) adb shell input keyevent --duration 700 KEYCODE_DPAD_CENTER ;;
      z) adb shell input keyevent KEYCODE_BACK ;;
      *) sleep "$zeichen" ;;
    esac
    sleep 1
  done
}
offen() { timeout 20 adb shell dumpsys activity activities | grep -m1 -i 'ResumedActivity' | grep -q "$paket"; }

# Steht das Spiel auf dem Startbildschirm? Dorthin kommt nur, was sich für Fernseher anmeldet.
adb shell cmd package query-activities -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER | tee "$ziel/startbildschirm.txt" | grep -q "$paket"
adb shell am start -W -a android.intent.action.MAIN -c android.intent.category.LEANBACK_LAUNCHER -n "$paket/.MainActivity" | tee "$ziel/startzeit.txt"
sleep 25
bild buehne
druecke o99
bild foyer
druecke z5
bild nach-zurueck
offen || { echo "Zurück hat das Spiel geschlossen, obwohl noch die Bühne stand." >&2; exit 1; }

timeout 30 adb shell am start -W -a android.intent.action.VIEW -d mordakte://app/zeitung "$paket" >/dev/null || true
sleep 9
bild zeitung
druecke z5
bild startseite-oder-name
druecke o3
bild name-1
druecke rorouo2
bild name-2
druecke z2o5
bild name-3
druecke o9
bild danach
druecke o99
bild geschichte
druecke ooo5
bild geschichte-2
druecke ooooo5
bild geschichte-3
druecke ooooo9
bild kapitel
druecke rrll3
bild kapitel-gelaufen
druecke O3
bild kapitel-ok-gehalten
druecke r1o3
bild kapitel-notizbuch
druecke z3
bild kapitel-zurueck
for seite in hotel elstern heute; do
  timeout 30 adb shell am start -W -a android.intent.action.VIEW -d "mordakte://app/$seite" "$paket" >/dev/null || true
  sleep 9
  bild "$seite"
  druecke o6
  bild "$seite-ok"
done

timeout 20 adb shell dumpsys meminfo "$paket" | grep -E 'TOTAL|Graphics|Native Heap' >"$ziel/speicher.txt" || true
if grep -E "FATAL EXCEPTION|ANR in $paket|Unhandled Exception" "$ziel/protokoll.txt"; then
  echo "Fehler im Protokoll, siehe protokoll.txt." >&2
  exit 1
fi
offen || { echo "Das Spiel ist nicht mehr offen." >&2; exit 1; }
