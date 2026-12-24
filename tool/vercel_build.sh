#!/usr/bin/env bash
# Vercel-Build: baut die Web-App von der Repo-Wurzel aus (build.sh) und legt sie
# im Ordner ab, in dem Vercel den Build startet (Root Directory des Projekts,
# z. B. tool/e2e), unter build/web.
# Die vercel.json der Repo-Wurzel liest Vercel dann nicht. Darum liegt das Ergebnis zusätzlich
# fertig nach der Build Output API bereit (.vercel/output), mit den Kopfzeilen für das Zeichnen
# im eigenen Faden. Bilder und Schriften nimmt der Browser beim nächsten Besuch sofort aus seinem Speicher und
# fragt nebenher nach neuen; Programm, Texte und Klänge fragt er immer nach. tool/e2e/vercel.json ist aus demselben Grund eine Kopie der vercel.json.
set -euo pipefail
ziel="${1:-$PWD}"
wurzel="$(cd "$(dirname "$0")/.." && pwd)"
echo "Repo-Wurzel: $wurzel, Vercel-Ordner: $ziel"
bash "$wurzel/build.sh"
if [ "$wurzel" != "$ziel" ]; then
  rm -rf "$ziel/build"
  mkdir -p "$ziel/build"
  cp -r "$wurzel/build/web" "$ziel/build/web"
fi
ausgabe="$ziel/.vercel/output"
rm -rf "$ausgabe"
mkdir -p "$ausgabe"
cp -rl "$ziel/build/web" "$ausgabe/static" 2>/dev/null || cp -r "$ziel/build/web" "$ausgabe/static"
cat > "$ausgabe/config.json" <<'JSON'
{
  "version": 3,
  "routes": [
    {
      "src": "/(.*)",
      "headers": { "Cross-Origin-Opener-Policy": "same-origin", "Cross-Origin-Embedder-Policy": "require-corp" },
      "continue": true
    },
    {
      "src": "/assets/.*\\.(webp|ttf|otf)",
      "headers": { "Cache-Control": "public, max-age=600, stale-while-revalidate=604800" },
      "continue": true
    },
    { "handle": "filesystem" },
    { "src": "^/[^.]*$", "dest": "/index.html" }
  ]
}
JSON
echo "Build Output API: $(find "$ausgabe/static" -type f | wc -l) Dateien, Kopfzeilen für eigene Fäden"
