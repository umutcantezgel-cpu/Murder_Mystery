#!/usr/bin/env bash
# Baut das iOS-Archiv (build/ios/archive/Runner.xcarchive) und, wenn die Apple-Secrets gesetzt sind,
# daraus die signierte build/store/mordakte.ipa für TestFlight und den App Store.
#
# Signiert wird erst beim Export, mit dem von Apple verwalteten Zertifikat (cloud signing). Dafür
# reicht ein API-Schlüssel aus App Store Connect mit der Rolle „Admin“; ein Zertifikat oder Profil
# muss niemand anlegen. Secrets: APPLE_TEAM_ID, ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_P8 (Inhalt der .p8).
set -euo pipefail
cd "$(dirname "$0")/../.."
source tool/flutter_env.sh
python3 tool/ci/check_server_url.py

gesetzt=0
for name in APPLE_TEAM_ID ASC_KEY_ID ASC_ISSUER_ID ASC_KEY_P8; do
  if [ -n "$(printenv "$name" || true)" ]; then gesetzt=$((gesetzt + 1)); fi
done
if [ "$gesetzt" -ne 0 ] && [ "$gesetzt" -ne 4 ]; then
  echo "Apple-Signatur unvollständig: Es braucht APPLE_TEAM_ID, ASC_KEY_ID, ASC_ISSUER_ID und ASC_KEY_P8." >&2
  exit 1
fi

flutter config --enable-swift-package-manager || true
flutter pub get
# Die Tabellen für lesbare Absturzberichte liegen neben dem Archiv statt darin (store/README.md, „Absturzberichte lesen“).
args=(--release --no-codesign --split-debug-info=build/store/symbole --build-number "${MORDAKTE_BUILD_NUMMER:-${GITHUB_RUN_NUMBER:-1}}")
while IFS= read -r zeile; do
  if [ -n "$zeile" ]; then args+=("$zeile"); fi
done < <(bash tool/ci/dart_defines.sh)
# Die Klangbibliothek lädt ihre fertigen Teile beim Bauen aus dem Netz: Reißt das ab, hilft ein zweiter Versuch.
# Der zweite schreibt alles mit: Ohne Signatur nennt Flutter sonst bei jedem Fehler nur das fehlende Entwicklerteam.
if ! flutter build ipa "${args[@]}"; then
  sleep 20
  protokoll="${RUNNER_TEMP:-/tmp}/ios_bau.log"
  if ! flutter build ipa -v "${args[@]}" >"$protokoll" 2>&1; then
    echo "Archiv zweimal nicht gebaut. Was Xcode dazu sagt:" >&2
    grep -nE '(error|fatal error|Error):|No space left|Killed|Command .* failed|BUILD FAILED|ARCHIVE FAILED' "$protokoll" | cut -c1-400 | tail -60 >&2 || true
    tail -40 "$protokoll" | cut -c1-400 >&2
    df -h . >&2
    exit 1
  fi
fi

archiv=build/ios/archive/Runner.xcarchive
test -d "$archiv"
mkdir -p build/store
if [ "$gesetzt" -eq 0 ]; then
  (cd build/ios/archive && zip -qry ../../store/mordakte-unsigniert.xcarchive.zip Runner.xcarchive)
  echo "Keine Apple-Secrets: Archiv gebaut, nicht signiert."
  exit 0
fi

temp="${RUNNER_TEMP:-$(mktemp -d)}"
schluessel="$temp/AuthKey_$ASC_KEY_ID.p8"
trap 'rm -f "$schluessel"' EXIT
(umask 077 && printf '%s\n' "$ASC_KEY_P8" >"$schluessel")
optionen="$temp/ExportOptions.plist"
cat >"$optionen" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>method</key><string>app-store-connect</string>
  <key>destination</key><string>export</string>
  <key>teamID</key><string>$APPLE_TEAM_ID</string>
  <key>signingStyle</key><string>automatic</string>
  <key>uploadSymbols</key><true/>
  <key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
PLIST
rm -rf build/ios/export
xcodebuild -exportArchive -archivePath "$archiv" -exportPath build/ios/export \
  -exportOptionsPlist "$optionen" -allowProvisioningUpdates \
  -authenticationKeyPath "$schluessel" -authenticationKeyID "$ASC_KEY_ID" -authenticationKeyIssuerID "$ASC_ISSUER_ID"
cp build/ios/export/*.ipa build/store/mordakte.ipa
echo "Signierte IPA: build/store/mordakte.ipa ($(wc -c <build/store/mordakte.ipa) Bytes)"
