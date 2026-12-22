#!/usr/bin/env bash
# Erzeugt den Upload-Schlüssel für Google Play auf dem eigenen Rechner und legt ihn, wenn die
# GitHub-CLI angemeldet ist, als Secrets im Repository ab. Der Schlüssel verlässt den Rechner sonst nicht.
# Braucht Java (keytool). Aufruf: bash store/schluessel_erzeugen.sh [Zielordner]
set -euo pipefail
ordner="${1:-$HOME/mordakte-schluessel}"
datei="$ordner/mordakte-upload.p12"
command -v keytool >/dev/null || { echo "keytool fehlt. Bitte Java (JDK 17 oder neuer) installieren." >&2; exit 1; }
if [ -e "$datei" ]; then
  echo "$datei gibt es schon. Ein neuer Schlüssel würde nicht mehr zu Google Play passen, deshalb Abbruch." >&2
  exit 1
fi
if git -C "$ordner" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "$ordner liegt in einem Git-Repository. Bitte einen Ordner außerhalb wählen." >&2
  exit 1
fi
umask 077
mkdir -p "$ordner"
passwort="$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 32 || true)"
MORDAKTE_PASSWORT="$passwort" keytool -genkeypair -keystore "$datei" -storetype PKCS12 -alias upload \
  -keyalg RSA -keysize 4096 -validity 10950 -storepass:env MORDAKTE_PASSWORT -dname "CN=Mordakte Upload"
printf '%s\n' "$passwort" >"$ordner/passwort.txt"
echo "Schlüssel: $datei"
echo "Passwort:  $ordner/passwort.txt"
echo "Beides jetzt zusätzlich an einem zweiten sicheren Ort ablegen, zum Beispiel im Passwortmanager."

repo=umutcantezgel-cpu/Murder_Mystery
if command -v gh >/dev/null && gh auth status >/dev/null 2>&1; then
  read -r -p "Als Secrets in $repo ablegen? [j/N] " antwort
  if [ "$antwort" = j ]; then
    base64 <"$datei" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$repo"
    printf '%s' "$passwort" | gh secret set ANDROID_KEYSTORE_PASSWORD --repo "$repo"
    printf '%s' "$passwort" | gh secret set ANDROID_KEY_PASSWORD --repo "$repo"
    printf '%s' upload | gh secret set ANDROID_KEY_ALIAS --repo "$repo"
  fi
else
  echo "Ohne GitHub-CLI: Repository → Settings → Secrets and variables → Actions, vier Secrets anlegen:"
  echo "  ANDROID_KEYSTORE_BASE64 (Ausgabe von: base64 <\"$datei\"), ANDROID_KEYSTORE_PASSWORD und"
  echo "  ANDROID_KEY_PASSWORD (beide der Inhalt von passwort.txt), ANDROID_KEY_ALIAS (upload)"
fi
