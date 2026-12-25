#!/usr/bin/env python3
"""Baut content/bunterabend/vorrat.json aus den Texten in diesem Ordner und prüft sie.

    python3 tool/bunterabend/bauen.py
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauchen|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|smoking|blood|gore)\b', re.I)
NUMMERN = ('verhoer', 'geschichten', 'skizze', 'zug', 'wette', 'unruh', 'vonuns', 'glas', 'zwoelf', 'tat')
ANSAGEN = ('eroeffnung', *NUMMERN, 'umgestellt', 'letzte')
TAFEL = ('fuehrt', 'knapp', 'wechsel', 'schluss')

fehler = []


def paar(zeile, wo, laenge):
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
        if len(text) > laenge:
            fehler.append(f'{wo}: {len(text)} Zeichen, höchstens {laenge}: „{text}“')
        for satz in re.split(r'(?<=[.!?:])\s+', text):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: zu langer Satz: „{satz}“')
    if set(re.findall(r'\{\w+\}', teile[0])) != set(re.findall(r'\{\w+\}', teile[1])):
        fehler.append(f'{wo}: verschiedene Platzhalter: {zeile}')
    return {'de': teile[0], 'en': teile[1]}


def zeilen(datei):
    for roh in (HIER / datei).read_text(encoding='utf-8').splitlines():
        z = roh.strip()
        if z and not z.startswith('#'):
            yield z


def bloecke(datei, erwartet):
    """Alles unter einer Zeile `== kopf` gehört zusammen."""
    aus = {}
    for z in zeilen(datei):
        if z.startswith('== '):
            kopf = z[3:].strip()
            aus[kopf] = []
        else:
            aus[kopf].append(paar(z, f'{datei} {kopf}', 120))
    if tuple(aus) != erwartet:
        fehler.append(f'{datei}: erwartet {erwartet}, gefunden {tuple(aus)}')
    for kopf, texte in aus.items():
        if len(texte) < 3:
            fehler.append(f'{datei}: Unter „{kopf}“ stehen weniger als drei Sätze.')
    return aus


fragen = [paar(z, 'fragen.txt', 105) for z in zeilen('fragen.txt')]
for f in fragen:
    if not f['de'].startswith('Wer von uns ') or not f['en'].startswith('Which of us') or not f['de'].endswith('?') or not f['en'].endswith('?'):
        fehler.append(f'fragen.txt: „{f["de"]}“ | „{f["en"]}“')
if len({f['de'] for f in fragen}) != len(fragen) or len({f['en'] for f in fragen}) != len(fragen):
    fehler.append('fragen.txt: Etwas steht doppelt.')

vorrat = {'fragen': fragen, 'ansagen': bloecke('ansagen.txt', ANSAGEN), 'tafel': bloecke('tafel.txt', TAFEL)}
if fehler:
    print('\n'.join(fehler), file=sys.stderr)
    sys.exit(1)
ziel = WURZEL / 'content' / 'bunterabend' / 'vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(vorrat, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(fragen)} Fragen, {sum(map(len, vorrat["ansagen"].values()))} Ansagen, {sum(map(len, vorrat["tafel"].values()))} Zwischenrufe → {ziel.relative_to(WURZEL)}')
