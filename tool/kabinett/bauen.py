#!/usr/bin/env python3
"""Baut content/kabinett/vorrat.json aus tool/kabinett/vorrat.py und prüft die Texte.

    python3 tool/kabinett/bauen.py
"""
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).parent))
import vorrat  # noqa: E402

WURZEL = pathlib.Path(__file__).parents[2]


def paare(x, ort=''):
    """Alle [deutsch, englisch] mit ihrem Ort."""
    if isinstance(x, (list, tuple)) and len(x) == 2 and all(isinstance(t, str) for t in x):
        yield ort, x
    elif isinstance(x, dict):
        for k, v in x.items():
            yield from paare(v, f'{ort}.{k}')
    elif isinstance(x, (list, tuple)):
        for i, v in enumerate(x):
            yield from paare(v, f'{ort}.{i}')


def main():
    fehler = []
    kuerzel = {w for g in vorrat.AUFGABEN['schritte']['haeuser'] for r in g['raeume'] for w in (r[0],)}
    for ort, (de, en) in paare({'leute': [p[1:3] for p in vorrat.LEUTE], 'faecher': {k: v[:2] for k, v in vorrat.FAECHER.items()}, 'aufgaben': vorrat.AUFGABEN}):
        for t in (de, en):
            if re.search(r'\d', t):
                fehler.append(f'{ort}: Ziffer in „{t}“')
            if re.search(r'[–—]', t):
                fehler.append(f'{ort}: Gedankenstrich in „{t}“')
            for s in re.split(r'(?<=[.!?“”])\s+', t):
                if len(s.split()) > 25:
                    fehler.append(f'{ort}: langer Satz „{s}“')
        if set(re.findall(r'\{\w+\}', de)) != set(re.findall(r'\{\w+\}', en)) and 'paare' not in ort:
            fehler.append(f'{ort}: andere Lücken in „{en}“')
        if ort.endswith('.auftrag') and max(len(de), len(en)) > 60:
            fehler.append(f'{ort}: Auftrag zu lang')
    for g in vorrat.AUFGABEN['klopfen']['gespraeche']:
        for wort in [g[0][0], *(w[0] for w in g[1])]:
            for w in wort:
                if not re.fullmatch(r'[A-IK-Z]{2,9}', w):
                    fehler.append(f'klopfen: „{w}“ lässt sich nicht klopfen')
    for w in vorrat.AUFGABEN['scheibe']['klartext']:
        for t in w:
            if not re.fullmatch(r'[A-Z ]{12,50}', t):
                fehler.append(f'scheibe: „{t}“')
    for z in vorrat.AUFGABEN['schraffur']['zettel']:
        for text, wort in zip(z['text'], z['wort']):
            if wort not in text or text.count('\n') > 5:
                fehler.append(f'schraffur: „{wort}“ in „{text}“')
    aus = {
        'leute': [{'id': i, 'name': n, 'text': t, 'look': l} for i, n, t, l in vorrat.LEUTE],
        'zahlen': vorrat.ZAHLEN,
        'stellen': vorrat.STELLEN,
        'an': vorrat.STELLEN_AN,
        'faecher': {k: {'name': n, 'text': t, 'was': w, **({'farbe': f} if f else {})} for k, (n, t, w, f) in vorrat.FAECHER.items()},
        'aufgaben': vorrat.AUFGABEN,
    }
    ziel = WURZEL / 'content/kabinett/vorrat.json'
    ziel.parent.mkdir(parents=True, exist_ok=True)
    ziel.write_text(json.dumps(aus, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(vorrat.FAECHER)} Schubladen, {len(vorrat.AUFGABEN)} Arten frischer Aufgaben, {len(kuerzel)} Räume, {ziel.stat().st_size // 1024} KB')
    for f in fehler:
        print('   ', f)
    sys.exit(1 if fehler else 0)


if __name__ == '__main__':
    main()
