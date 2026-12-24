#!/usr/bin/env python3
"""Prüft den Ton der Drehbücher: verbotene Wörter, Gedankenstriche, Ziffern, Klammern, zu lange Sätze.

Regeln aus content/party/textregeln.json. Gilt für den deutschen Text; Gedankenstriche auch im Englischen.

    python3 tool/ermittlung/stil.py [pfad …]      ohne Pfad: alle Drehbücher
"""
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
REGELN = json.loads((WURZEL / 'content/party/textregeln.json').read_text(encoding='utf-8'))
VERBOTEN = {w for liste in REGELN['verboten'].values() for w in liste}
AUSNAHMEN = {a.split(':')[0]: a.split(':')[1] for a in REGELN['ausnahmen'] if ':' in a}
LANG = REGELN['saetze']['hoechstens']
# Namen wie „Vier Wahrheiten“ zählen nicht; Jahreszahlen stehen nur auf Schriftstücken.
ZIFFER = re.compile(r'\d')


def pruefe(pfad):
    aus = []
    saetze = []
    for nr, z in enumerate(pfad.read_text(encoding='utf-8').splitlines(), 1):
        z = z.strip()
        if not z or z.startswith(('//', '@', '+', '$')):
            continue
        if re.search('[–—]', z):
            aus.append((nr, 'Gedankenstrich', z))
        if z.startswith('= '):
            continue
        t = re.sub(r'^[#?!>*~-] ', '', z)
        schrift = z.startswith('- ')
        t = re.sub(r'^[a-z][a-z0-9_]*: ', '', t)
        worte = re.findall(r'[A-Za-zÄÖÜäöüß-]+', t)
        for w in worte:
            k = w.lower()
            if k in VERBOTEN and not (k in AUSNAHMEN and AUSNAHMEN[k].lower() in t.lower()):
                aus.append((nr, f'verbotenes Wort „{w}“', t))
        if ZIFFER.search(t) and not schrift:
            aus.append((nr, 'Ziffer', t))
        if re.search(r'[()\[\]]', t):
            aus.append((nr, 'Klammer', t))
        for s in re.split(r'(?<=[.!?:“])\s+', t):
            n = len(s.split())
            if n > LANG:
                aus.append((nr, f'{n} Wörter in einem Satz', s))
            if n:
                saetze.append(n)
    return aus, saetze


def main():
    pfade = [Path(p) for p in sys.argv[1:]] or sorted([*(WURZEL / 'tool/ermittlung').glob('*/[0-9][0-9].txt'), *(WURZEL / 'tool/geschichte').rglob('*.txt')])
    schlecht = 0
    for p in pfade:
        aus, saetze = pruefe(p)
        for nr, was, t in aus:
            print(f'{p.parent.name}/{p.name}:{nr}: {was}: {t[:110]}')
        schlecht += len(aus)
        if saetze:
            print(f'{p.parent.name}/{p.name}: im Schnitt {sum(saetze) / len(saetze):.1f} Wörter je Satz')
    sys.exit(1 if schlecht else 0)


if __name__ == '__main__':
    main()
