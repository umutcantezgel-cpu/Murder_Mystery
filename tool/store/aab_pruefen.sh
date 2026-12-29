#!/usr/bin/env bash
# Prüft das Play-Paket: Zielversion, Rechte, 16-KB-Seiten und die Downloadgröße je Gerät.
set -euo pipefail
cd "$(dirname "$0")/../.."
aab="$(ls build/store/*.aab | head -n 1)"
werkzeug="${RUNNER_TEMP:-/tmp}/bundletool.jar"
if [ ! -f "$werkzeug" ]; then
  curl --fail --silent --show-error --location --retry 3 \
    https://github.com/google/bundletool/releases/download/1.18.1/bundletool-all-1.18.1.jar --output "$werkzeug"
fi
manifest="$(java -jar "$werkzeug" dump manifest --bundle "$aab")"
ziel="$(grep -o 'targetSdkVersion="[0-9]*"' <<<"$manifest" | grep -o '[0-9]*')"
echo "Zielversion: $ziel (Play verlangt seit 31.08.2026 mindestens 36)"
[ "$ziel" -ge 36 ]
echo "Rechte:"
grep -o 'uses-permission android:name="[^"]*"' <<<"$manifest" | sort -u
# Kein Recht darf unbemerkt über ein Plugin dazukommen; die Datenangaben im Store hängen daran.
fremd="$(grep -o 'uses-permission android:name="[^"]*"' <<<"$manifest" | grep -vE 'permission\.(INTERNET|VIBRATE|POST_NOTIFICATIONS|RECEIVE_BOOT_COMPLETED)"|DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"' || true)"
if [ -n "$fremd" ]; then
  echo "Unerwartete Rechte, store/datenangaben.md anpassen: $fremd" >&2
  exit 1
fi
# Näherung aus den gepackten Größen im Paket: Play liefert je Gerät nur eine Bibliotheksvariante aus.
unzip -v "$aab" | awk '
  $8 ~ /^base\/lib\// { split($8, teile, "/"); je[teile[3]] += $3; next }
  $8 ~ /^base\// { gemeinsam += $3 }
  END {
    for (abi in je) {
      mb = (je[abi] + gemeinsam) / 1e6
      printf "Download auf %s: etwa %.0f MB\n", abi, mb
      if (mb > groesste) groesste = mb
    }
    # Grenze für das Basismodul: 500 MB (https://support.google.com/googleplay/android-developer/answer/9859372, nachgelesen
    # am 25.12.2026, früher 200). Ab 200 MB fragt Google Play bei mobilen Daten nach, ob man wirklich laden will.
    if (groesste > 500) { print "Über 500 MB nimmt Google Play das Basismodul nicht an. Musik und Stimmen sind der größte Teil, siehe pubspec.yaml." > "/dev/stderr"; exit 1 }
    if (groesste > 200) print "::warning::Über 200 MB: Google Play fragt bei mobilen Daten nach, ob man so viel laden will."
  }'
arbeit="$(mktemp -d)"
unzip -q "$aab" 'base/lib/*' -d "$arbeit"
readelf="$(ls "${ANDROID_HOME:-/nirgends}"/ndk/*/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-readelf 2>/dev/null | tail -n 1 || command -v readelf)"
fehler=0
for so in "$arbeit"/base/lib/{arm64-v8a,x86_64}/*.so; do
  [ -f "$so" ] || continue
  klein="$("$readelf" -lW "$so" | awk '$1 == "LOAD" {print $NF}' | sort -u | tr '\n' ' ')"
  for wert in $klein; do
    if [ "$((wert))" -lt 16384 ]; then echo "Nicht auf 16 KB ausgerichtet: ${so#"$arbeit"/} ($wert)" >&2; fehler=1; fi
  done
done
rm -rf "$arbeit"
[ "$fehler" -eq 0 ] && echo "Alle 64-Bit-Bibliotheken sind auf 16-KB-Seiten ausgerichtet."
exit "$fehler"
