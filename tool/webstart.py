#!/usr/bin/env python3
"""Macht den Start im Browser kurz (nach jedem `flutter build web`).

Aufruf: python3 tool/webstart.py build/web

1. Flutter holt vor dem ersten Bild jede Schrift aus `FontManifest.json`. Die Familien aus
   `lib/app/spaetschriften.dart` braucht die Startseite nicht; sie fallen aus der Liste und kommen danach.
2. Jede Datei, die der Start braucht, kennt der Browser sonst erst, wenn die davor da ist und gelaufen ist. Darum trägt
   das Skript sie in `index.html` ein (Marke `/*vorladen*/`), und alle kommen zugleich mit dem Programm.
"""
import json
import pathlib
import re
import sys
import urllib.parse

WURZEL = pathlib.Path(__file__).resolve().parent.parent
MARKE = re.compile(r'/\*vorladen\*/ \{.*?\};')


def spaete() -> dict[str, list[str]]:
    text = (WURZEL / 'lib/app/spaetschriften.dart').read_text(encoding='utf-8')
    block = text[text.index('static const dateien = {'):]
    block = block[:block.index('};')]
    return {name: re.findall(r"'([^']+)'", pfade) for name, pfade in re.findall(r"'(\w+)': \[([^\]]*)\]", block)}


def main() -> int:
    bau = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'build/web')
    assets = bau / 'assets'

    liste = assets / 'FontManifest.json'
    familien = json.loads(liste.read_text(encoding='utf-8'))
    spaet = spaete()
    bleibt = [f for f in familien if f['family'] not in spaet]
    liste.write_text(json.dumps(bleibt, separators=(',', ':')), encoding='utf-8')

    lies = lambda p: json.loads((assets / p).read_text(encoding='utf-8'))
    akten = [a['id'] for a in lies('content/party/akten.json')['akten']]
    alle = ['FontManifest.json', 'AssetManifest.bin.json']
    alle += [s['asset'] for f in bleibt for s in f['fonts']]
    alle += ['fonts/fallback/Roboto-Regular.ttf', 'assets/kulissen/haelfte_1.webp']
    alle += sorted(f'assets/plakate/klein/{p.name}' for p in (assets / 'assets/plakate/klein').glob('*.webp'))
    alle += ['content/party/akten.json', 'content/geschichte/geschichte.json', 'content/ermittlung/index.json']
    alle += ['content/einsaetze/index.json', 'content/beschattung/index.json']
    alle += [f'content/party/{a}/besetzung.json' for a in akten]
    alle += sorted(f'content/karten/{p.name}' for p in (assets / 'content/karten').glob('*.json') if not p.name.endswith('.schema.json'))
    # Übersetzungen braucht nur, wer nicht deutsch spielt.
    tafeln = lies('content/sprachen/felder.json')['tafeln']
    je = {k: ['content/sprachen/felder.json'] + [f'content/sprachen/{k}/{t}.json' for t in ['gemeinsam', 'geschichte', *akten] if t in v] for k, v in tafeln.items()}
    alle = list(dict.fromkeys(alle))
    fehlt = [p for p in [*alle, *sum(je.values(), [])] if not (assets / p).exists()]
    if fehlt:
        print(f'Vorladen: nicht im Bau: {fehlt}', file=sys.stderr)
        return 1

    adresse = lambda p: 'assets/' + urllib.parse.quote(p)
    daten = {
        'alle': [adresse(p) for p in alle],
        **{k: [adresse(p) for p in v] for k, v in je.items()},
        'wasm': [p for p in ('main.dart.wasm', 'canvaskit/skwasm.wasm') if (bau / p).exists()],
        'module': [p for p in ('main.dart.mjs', 'canvaskit/skwasm.js') if (bau / p).exists()],
    }
    seite = bau / 'index.html'
    neu, zahl = MARKE.subn(lambda _: '/*vorladen*/ ' + json.dumps(daten, separators=(',', ':')) + ';', seite.read_text(encoding='utf-8'))
    if zahl != 1:
        print(f'index.html: Marke /*vorladen*/ {zahl}-mal gefunden, erwartet einmal.', file=sys.stderr)
        return 1
    seite.write_text(neu, encoding='utf-8')
    print(f'Start: {len(alle)} Dateien vorab, {len(familien) - len(bleibt)} Schriften erst nach dem ersten Bild')
    return 0


sys.exit(main())
