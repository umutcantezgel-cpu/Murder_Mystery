#!/usr/bin/env bash
# Baut das Play-Paket (Android App Bundle) nach build/store/. Mit den vier Signatur-Secrets heißt es
# mordakte.aab und ist bereit für die Play Console; ohne Secrets trägt es den öffentlichen
# Test-Schlüssel, heißt mordakte-testsigniert.aab und dient nur dem Nachweis, dass der Build steht.
set -euo pipefail
cd "$(dirname "$0")/../.."
source tool/flutter_env.sh
python3 tool/ci/check_server_url.py
signing="$(python3 tool/ci/prepare_android_signing.py)"
name=mordakte.aab
if [ "$signing" = test ]; then
  eval "$(python3 tool/ci/prepare_android_signing.py --test-env)"
  name=mordakte-testsigniert.aab
fi
flutter pub get
# Die Tabellen für lesbare Absturzberichte liegen neben dem Paket statt darin: Das macht den Download kleiner.
# Lesen: siehe store/README.md, „Absturzberichte lesen“.
args=(--release --split-debug-info=build/store/symbole --build-number "${MORDAKTE_BUILD_NUMMER:-${GITHUB_RUN_NUMBER:-1}}")
while IFS= read -r zeile; do
  if [ -n "$zeile" ]; then args+=("$zeile"); fi
done < <(bash tool/ci/dart_defines.sh)
# Die Klangbibliothek lädt ihre fertigen Teile beim Bauen aus dem Netz: Reißt das ab, hilft ein zweiter Versuch.
flutter build appbundle "${args[@]}" || { sleep 20; flutter build appbundle "${args[@]}"; }
mkdir -p build/store
rm -f build/store/*.aab
cp build/app/outputs/bundle/release/app-release.aab "build/store/$name"
printf '%s\n' "$signing" >build/store/signatur.txt
echo "Signatur: $signing · $name · $(wc -c <"build/store/$name") Bytes"
