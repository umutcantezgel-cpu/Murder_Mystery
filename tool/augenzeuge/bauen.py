#!/usr/bin/env python3
"""Baut content/augenzeuge/vorrat.json aus den Texten in diesem Ordner und prüft sie.

    python3 tool/augenzeuge/bauen.py
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauchen|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|smoking|blood|gore)\b', re.I)

# So viele Teile kennt der Baukasten (lib/augenzeuge/gesicht.dart, `Griff.teile`).
TEILE = {'haare': 7, 'haarfarbe': 6, 'hut': 9, 'brille': 2, 'bart': 3, 'schmuck': 3, 'kleidung': 10, 'farbe': 8, 'extra': 8}
URTEILE = ('genau', 'nah', 'fern', 'daneben')

fehler = []


def paar(zeile, wo, laenge=0):
    teile = [t.strip() for t in zeile.split(' | ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: braucht genau „deutsch | englisch“: {zeile}')
        return {'de': zeile, 'en': zeile}
    for text in teile:
        if re.search(r'\d', text):
            fehler.append(f'{wo}: Ziffer in „{text}“')
        if re.search(r'[–—]|\s-\s', text):
            fehler.append(f'{wo}: Gedankenstrich in „{text}“')
        if VERBOTEN.search(text):
            fehler.append(f'{wo}: passt nicht zum Ton: „{text}“')
        if laenge and len(text) > laenge:
            fehler.append(f'{wo}: {len(text)} Zeichen, höchstens {laenge}: „{text}“')
        for satz in re.split(r'(?<=[.!?:])\s+', text):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: zu langer Satz: „{satz}“')
    return {'de': teile[0], 'en': teile[1]}


def zeilen(datei):
    roh = (HIER / datei).read_text(encoding='utf-8').splitlines()
    return [z.strip() for z in roh if z.strip() and not z.startswith('#')]


def liste(datei, laenge):
    aus = [paar(z, datei, laenge) for z in zeilen(datei)]
    for s in ('de', 'en'):
        if len({t[s] for t in aus}) != len(aus):
            fehler.append(f'{datei}: Etwas steht doppelt.')
    return aus


def bloecke(datei, laenge):
    aus = {}
    for z in zeilen(datei):
        if z.startswith('== '):
            kopf, *namen = [t.strip() for t in z[3:].split(' | ')]
            aus[kopf] = {'name': paar(' | '.join(namen), kopf) if namen else None, 'texte': []}
            jetzt = aus[kopf]['texte']
        else:
            jetzt.append(paar(z, datei, laenge))
    return aus


teile = bloecke('teile.txt', 16)
if {k: len(v['texte']) for k, v in teile.items()} != TEILE:
    fehler.append('teile.txt: passt nicht zum Baukasten in lib/augenzeuge/gesicht.dart.')
urteil = bloecke('urteil.txt', 90)
if tuple(urteil) != URTEILE:
    fehler.append('urteil.txt: braucht genau ' + ', '.join(URTEILE))
vorrat = {
    'teile': teile,
    'vorgaben': liste('vorgaben.txt', 100),
    'gesucht': liste('gesucht.txt', 100),
    'urteil': {k: v['texte'] for k, v in urteil.items()},
}
if fehler:
    sys.exit('\n'.join(fehler))
ziel = WURZEL / 'content' / 'augenzeuge' / 'vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(vorrat, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
print(f"{sum(TEILE.values())} Teile, {len(vorrat['vorgaben'])} Vorgaben, {len(vorrat['gesucht'])} Gründe, {ziel.stat().st_size // 1024} KB")
