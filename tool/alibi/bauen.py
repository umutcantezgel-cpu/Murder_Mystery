#!/usr/bin/env python3
"""Baut content/alibi/vorrat.json aus den Texten in diesem Ordner und prüft sie.

    python3 tool/alibi/bauen.py

Die Gesichter am Tisch sind die Stammgäste aus dem Rätselkabinett (tool/kabinett/vorrat.py).
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
sys.path.insert(0, str(WURZEL / 'tool' / 'kabinett'))
import vorrat as kabinett  # noqa: E402

VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauchen|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|smoking|blood|gore)\b', re.I)
PLATZHALTER = {'entkommen': {'wer'}, 'gleichstand': {'wer'}, 'enttarnt': {'wer'}, 'geraten': {'wer'}, 'verraten': {'wer'}, 'unschuldig': {'opfer'}}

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


def bloecke(datei):
    """Alles unter einer Zeile `== kopf` gehört zusammen."""
    aus = []
    for roh in (HIER / datei).read_text(encoding='utf-8').splitlines():
        z = roh.strip()
        if not z or z.startswith('#'):
            continue
        if z.startswith('== '):
            aus.append((z[3:].strip(), []))
        else:
            aus[-1][1].append(z)
    return aus


def lies_orte():
    orte = []
    for kopf, zeilen in bloecke('orte.txt'):
        kennung, zeichen, farbe = [t.strip() for t in kopf.split('|')]
        if not re.fullmatch(r'[0-9a-f]{6}', farbe):
            fehler.append(f'{kennung}: Farbe „{farbe}“')
        rollen = [paar(z[2:], kennung, 100) for z in zeilen[2:] if z.startswith('- ')]
        if len(rollen) != 8 or len(zeilen) != 10:
            fehler.append(f'{kennung}: braucht acht Aufgaben, hat {len(rollen)}')
        orte.append({'id': kennung, 'zeichen': zeichen, 'farbe': '#' + farbe, 'wo': paar(zeilen[0], kennung), 'name': paar(zeilen[1], kennung, 34), 'rollen': rollen})
    if len(orte) % 2:
        fehler.append('orte.txt: Ein Ort hat keinen Nachbarn.')
    if len({o['id'] for o in orte}) != len(orte) or len({o['zeichen'] for o in orte}) != len(orte):
        fehler.append('orte.txt: Kennung oder Zeichen doppelt.')
    return orte


def lies_fragen():
    aus = {}
    for kopf, zeilen in bloecke('fragen.txt'):
        aus[kopf] = [paar(z, kopf, 150) for z in zeilen]
        if len({f['de'] for f in aus[kopf]}) != len(aus[kopf]):
            fehler.append(f'fragen.txt: Unter „{kopf}“ steht etwas doppelt.')
    if set(aus) != {'frage', 'mach', 'drei'}:
        fehler.append('fragen.txt: braucht genau frage, mach und drei.')
    return aus


def lies_motive():
    aus = []
    for kopf, zeilen in bloecke('motive.txt'):
        motive = [paar(z, kopf, 34) for z in zeilen]
        if len(motive) != 12:
            fehler.append(f'motive.txt: „{kopf}“ hat {len(motive)} Motive, nicht zwölf.')
        aus.append({'thema': paar(kopf, 'Thema'), 'motive': motive})
    return aus


def lies_protokoll():
    aus = {}
    for kopf, zeilen in bloecke('protokoll.txt'):
        aus[kopf] = [paar(z, kopf) for z in zeilen]
        for satz in aus[kopf]:
            de, en = (set(re.findall(r'\{(\w+)\}', satz[s])) for s in ('de', 'en'))
            if de != en or de - PLATZHALTER[kopf]:
                fehler.append(f'protokoll.txt: Platzhalter in „{satz["de"]}“')
    if set(aus) != set(PLATZHALTER):
        fehler.append('protokoll.txt: Es fehlt ein Abschnitt.')
    return aus


def lies_titel():
    aus = []
    for roh in (HIER / 'titel.txt').read_text(encoding='utf-8').splitlines():
        if not roh.strip() or roh.startswith('#'):
            continue
        kennung, de, en, fuer_de, fuer_en = [t.strip() for t in roh.split('|')]
        aus.append({'id': kennung, 'name': paar(f'{de} | {en}', kennung, 28), 'fuer': paar(f'{fuer_de} | {fuer_en}', kennung)})
    return aus


vorrat = {
    'leute': [{'id': i, 'name': dict(zip(('de', 'en'), n)), 'look': look} for i, n, _, look in kabinett.LEUTE],
    'orte': lies_orte(),
    'fragen': lies_fragen(),
    'motive': lies_motive(),
    'protokoll': lies_protokoll(),
    'titel': lies_titel(),
}
if fehler:
    sys.exit('\n'.join(fehler))
ziel = WURZEL / 'content' / 'alibi' / 'vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(vorrat, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
print(f"{len(vorrat['orte'])} Orte, {sum(len(v) for v in vorrat['fragen'].values())} Karten im Verhör, {sum(len(m['motive']) for m in vorrat['motive'])} Motive, {ziel.stat().st_size // 1024} KB")
