#!/usr/bin/env bash
# Lädt steam/ausgabe/app_build.vdf mit SteamCMD hoch.
# Umgebung: STEAM_BENUTZER (Steam-Konto nur für Builds), STEAM_CONFIG_VDF (Base64 der
# config.vdf dieses Kontos nach einer einmaligen Anmeldung mit Steam Guard).
set -euo pipefail
: "${STEAM_BENUTZER:?Secret STEAM_BENUTZER fehlt (steam/README.md)}"
: "${STEAM_CONFIG_VDF:?Secret STEAM_CONFIG_VDF fehlt (steam/README.md)}"
hier="$(cd "$(dirname "$0")" && pwd)"
werkzeug="$(mktemp -d)"
curl --fail --silent --show-error --location --retry 3 \
  https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz | tar -xz -C "$werkzeug"
sudo apt-get update -qq && sudo apt-get install --yes -qq lib32gcc-s1
mkdir -p "$HOME/Steam/config"
(umask 077 && printf '%s' "$STEAM_CONFIG_VDF" | base64 --decode > "$HOME/Steam/config/config.vdf")
trap 'rm -f "$HOME/Steam/config/config.vdf"' EXIT
"$werkzeug/steamcmd.sh" +login "$STEAM_BENUTZER" +run_app_build "$hier/ausgabe/app_build.vdf" +quit
