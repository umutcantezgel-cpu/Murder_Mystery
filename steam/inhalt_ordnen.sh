#!/usr/bin/env bash
# Legt die Artefakte des Laufs „PC-Builds“ so ab, wie die Depots sie erwarten:
#   <ziel>/windows, <ziel>/linux, <ziel>/macos/Mordakte.app
# Aufruf: steam/inhalt_ordnen.sh <ordner mit Artefakten> <ziel>
set -euo pipefail
quelle="${1:?Ordner mit den Artefakten fehlt}"
ziel="${2:?Zielordner fehlt}"
if [ -e "$ziel" ] && [ -n "$(ls -A "$ziel")" ]; then
  echo "$ziel ist nicht leer. Bitte einen leeren Ordner nehmen." >&2
  exit 1
fi
mkdir -p "$ziel"
if [ -d "$quelle/mordakte-windows" ]; then
  cp -R "$quelle/mordakte-windows" "$ziel/windows"
  test -f "$ziel/windows/mordakte.exe"
fi
if [ -f "$quelle/mordakte-linux/mordakte-linux.tar.gz" ]; then
  mkdir -p "$ziel/linux"
  tar -C "$ziel/linux" -xzf "$quelle/mordakte-linux/mordakte-linux.tar.gz"
  test -x "$ziel/linux/mordakte"
fi
if [ -f "$quelle/mordakte-macos/mordakte-macos.zip" ]; then
  mkdir -p "$ziel/macos"
  unzip -q "$quelle/mordakte-macos/mordakte-macos.zip" -d "$ziel/macos"
  test -d "$ziel/macos/Mordakte.app"
fi
du -sh "$ziel"/*
