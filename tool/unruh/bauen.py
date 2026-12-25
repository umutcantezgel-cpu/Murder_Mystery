#!/usr/bin/env python3
"""Baut content/unruh/vorrat.json aus den Texten in diesem Ordner und prüft sie.

    python3 tool/unruh/bauen.py
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauchen|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|smoking|blood|gore)\b', re.I)
WERKE = ('schnuere', 'zeichen', 'papagei', 'glocke', 'maus', 'ahnen', 'kommode', 'rohrpost', 'mosaik', 'hebel', 'spieluhr', 'wetterhaus')
ZIMMER = ('flur', 'kueche', 'stube', 'bibliothek', 'wintergarten', 'dachboden')
WORTE = {
    'zimmer': 6, 'farbe': 5, 'knopffarbe': 4, 'knopfwort': 4, 'fensterbild': 4, 'wappen': 4, 'zahlwort': 6, 'platz': 6, 'griff': 4, 'tier': 8, 'muster': 12,
    'mond': 4, 'figur': 3, 'wochentag': 7, 'zeichen': 24, 'frauen': 10, 'maenner': 10,
}
FRAGEN = {'keine', 'genauEine', 'mehrere', 'erste', 'letzte', 'farbe', 'wort', 'ungerade', 'kerzen1', 'kerzen2', 'wappen', 'sonst'}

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


def bloecke(datei):
    aus = {}
    for roh in (HIER / datei).read_text(encoding='utf-8').splitlines():
        z = roh.strip()
        if z.startswith('== '):
            aus[kopf := z[3:].strip()] = []
        elif z and not z.startswith('#'):
            aus[kopf].append(z)
    return aus


def genau(datei, was, erwartet):
    if tuple(was) != tuple(erwartet):
        fehler.append(f'{datei}: erwartet {tuple(erwartet)}, gefunden {tuple(was)}')


briefe = bloecke('briefe.txt')
genau('briefe.txt', briefe, ZIMMER)
schraenke = []
for zimmer, zeilen in briefe.items():
    if len(zeilen) != 12:
        fehler.append(f'briefe.txt: {zimmer} braucht vier Schränke zu je drei Zeilen, hat {len(zeilen)} Zeilen')
    for i in range(0, len(zeilen) - 2, 3):
        wo = f'briefe.txt {zimmer} {i // 3 + 1}'
        schraenke.append({'name': paar(zeilen[i], wo, 28), 'anselm': paar(zeilen[i + 1], wo, 300), 'wilhelmine': paar(zeilen[i + 2], wo, 300)})

worte = bloecke('worte.txt')
genau('worte.txt', sorted(worte), sorted(WORTE))
for kopf, n in WORTE.items():
    if len(worte.get(kopf, ())) != n:
        fehler.append(f'worte.txt: „{kopf}“ braucht {n} Zeilen, hat {len(worte.get(kopf, ()))}')
worte = {k: [paar(z, f'worte.txt {k}', 40) for z in v] for k, v in worte.items()}

papagei = {k: [w.strip() for w in ' '.join(v).split(',')] for k, v in bloecke('papagei.txt').items()}
for sprache, liste in papagei.items():
    if len(liste) != 28 or len(set(liste)) != 28:
        fehler.append(f'papagei.txt {sprache}: 28 verschiedene Wörter, gefunden {len(set(liste))} von {len(liste)}')

regeln = {}
for kopf, zeilen in bloecke('regeln.txt').items():
    regeln[kopf] = {}
    for z in zeilen:
        name, text = z.split(': ', 1)
        regeln[kopf][name] = paar(text, f'regeln.txt {name}', 60)
if set(regeln['frage']) != FRAGEN:
    fehler.append(f'regeln.txt: {FRAGEN ^ set(regeln["frage"])}')

seiten = bloecke('seiten.txt')
genau('seiten.txt', seiten, WERKE)
for werk, zeilen in seiten.items():
    if len(zeilen) != 4:
        fehler.append(f'seiten.txt: {werk} braucht vier Zeilen')
seiten = {w: dict(zip(('buch', 'buchtext', 'schrank', 'schranktext'), (paar(z, f'seiten.txt {w}', 280) for z in v))) for w, v in seiten.items()}

stimmen = {k: [paar(z, f'stimmen.txt {k}', 340) for z in v] for k, v in bloecke('stimmen.txt').items()}
if len(stimmen['auftrag']) != 2 or len(stimmen['pflaume']) != 4 or len(stimmen['pflaume_antwort']) != 4:
    fehler.append('stimmen.txt: zwei Briefe, vier Verdächtige, vier Antworten')

if fehler:
    print('\n'.join(fehler), file=sys.stderr)
    sys.exit(1)
ziel = WURZEL / 'content' / 'unruh' / 'vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps({'schraenke': schraenke, 'worte': worte, 'papagei': papagei, 'regeln': regeln, 'seiten': seiten, 'stimmen': stimmen}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(schraenke)} Schränke, {len(seiten)} Seiten im Handbuch → {ziel.relative_to(WURZEL)}')
