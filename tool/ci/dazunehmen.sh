#!/usr/bin/env bash
# Nimmt offene Pull Requests nur für diesen Lauf dazu, damit das ganze Spiel zu sehen ist und nicht nur der
# eigene Zweig. Was schon in main steckt oder sich nicht zusammenführen lässt, wird übersprungen.
#   tool/ci/dazunehmen.sh <nummer> …
set -euo pipefail
git config user.name ci
git config user.email ci@localhost
for nr in "$@"; do
  git fetch -q origin "pull/$nr/head"
  if git merge -q --no-edit FETCH_HEAD; then
    echo "Pull Request $nr ist dabei."
  else
    git merge --abort || true
    echo "::warning::Pull Request $nr ließ sich nicht dazunehmen."
  fi
done
