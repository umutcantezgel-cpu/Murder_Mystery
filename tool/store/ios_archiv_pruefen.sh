#!/usr/bin/env bash
# Prüft das iOS-Archiv auf das, was App Store Connect beim Hochladen ablehnt.
set -euo pipefail
cd "$(dirname "$0")/../.."
app=build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app
lies() { /usr/libexec/PlistBuddy -c "Print :$1" "$app/Info.plist"; }
echo "Kennung $(lies CFBundleIdentifier) · Version $(lies CFBundleShortVersionString) ($(lies CFBundleVersion)) · SDK $(lies DTSDKName) · ab iOS $(lies MinimumOSVersion)"
sdk="$(lies DTPlatformVersion)"
if [ "${sdk%%.*}" -lt 26 ]; then
  echo "Apple nimmt nur noch Builds mit dem iOS-26-SDK oder neuer an, dieses hat $sdk." >&2
  exit 1
fi
test -f "$app/PrivacyInfo.xcprivacy" || { echo "PrivacyInfo.xcprivacy fehlt im Paket." >&2; exit 1; }
test -f "$app/Assets.car" || { echo "Assets.car (Icon) fehlt im Paket." >&2; exit 1; }
lies CFBundleIcons:CFBundlePrimaryIcon:CFBundleIconName
echo "Größe der App: $(du -sh "$app" | cut -f1)"
