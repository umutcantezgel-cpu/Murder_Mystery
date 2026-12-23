#!/usr/bin/env bash
# Macht aus dem Play-Paket eine APK zum direkten Aufspielen auf ein Android-Handy: build/store/mordakte-test.apk.
# Sie trägt immer den öffentlichen Test-Schlüssel, damit eine neue Testfassung die alte ersetzt und der
# Spielstand bleibt. Für den Store ist sie nicht gedacht. Als Angabe geht auch ein anderes AAB.
set -euo pipefail
cd "$(dirname "$0")/../.."
aab="${1:-$(ls build/store/*.aab | head -n 1)}"
werkzeug="${RUNNER_TEMP:-/tmp}/bundletool.jar"
if [ ! -f "$werkzeug" ]; then
  curl --fail --silent --show-error --location --retry 3 \
    https://github.com/google/bundletool/releases/download/1.18.1/bundletool-all-1.18.1.jar --output "$werkzeug"
fi
eval "$(python3 tool/ci/prepare_android_signing.py --test-env)"
arbeit="$(mktemp -d)"
trap 'rm -rf "$arbeit"' EXIT
java -jar "$werkzeug" build-apks --mode=universal --bundle "$aab" --output "$arbeit/alle.apks" \
  --ks "$ANDROID_KEYSTORE_PATH" --ks-pass "pass:$ANDROID_KEYSTORE_PASSWORD" \
  --ks-key-alias "$ANDROID_KEY_ALIAS" --key-pass "pass:$ANDROID_KEY_PASSWORD"
mkdir -p build/store
unzip -p "$arbeit/alle.apks" universal.apk >build/store/mordakte-test.apk
echo "Testfassung: $(wc -c <build/store/mordakte-test.apk) Bytes"
