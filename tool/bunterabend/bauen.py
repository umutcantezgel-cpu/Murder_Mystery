#!/usr/bin/env python3
"""Baut content/bunterabend/{vorrat,staffel}.json aus den Texten in diesem Ordner und prüft sie.

    python3 tool/bunterabend/bauen.py
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauchen|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|smoking|blood|gore)\b', re.I)
NUMMERN = ('verhoer', 'geschichten', 'skizze', 'zug', 'wette', 'unruh', 'geruecht', 'vonuns', 'glas', 'zwoelf', 'tat', 'butler', 'gesucht', 'hotel', 'teilen', 'fehlt', 'monokel', 'applaus')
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

# --- „Hinter dem Vorhang“ ---

MERKMALE = {'groesse': ('gross', 'klein'), 'hand': ('links', 'rechts'), 'schritt': ('laut', 'quietscht', 'leise')}
ORTE = ('schnuerboden', 'licht', 'loge', 'garderobe', 'maske', 'souffleur', 'graben', 'requisite', 'unterbuehne', 'kasse')
FOLGEN, VERDAECHTIGE, FUNDE = 12, 5, 7


def ensemble():
    aus = {}
    for z in zeilen('leute.txt'):
        kennung, rest = z.split(': ', 1)
        name, de, en, *merkmale = [t.strip() for t in rest.split('|')]
        if any(m not in erlaubt for m, erlaubt in zip(merkmale, MERKMALE.values(), strict=True)):
            fehler.append(f'leute.txt {kennung}: {merkmale}')
        aus[kennung] = {'name': name, 'rolle': {'de': de, 'en': en}, **dict(zip(MERKMALE, merkmale))}
    if len({tuple(p[m] for m in MERKMALE) for k, p in aus.items() if k != 'lambert'}) != len(aus) - 1:
        fehler.append('leute.txt: Zwei Leute gleichen einander in allem.')
    return aus


def uebrig(bedingung, verdaechtige, leute, wo):
    """Wer nach einem Fund noch infrage kommt."""
    if bedingung.startswith('-'):
        fort = bedingung[1:].split(',')
        if not set(fort) <= set(verdaechtige):
            fehler.append(f'{wo}: {bedingung} nennt jemanden, der nicht verdächtigt wird.')
        return [v for v in verdaechtige if v not in fort]
    for merkmal, werte in MERKMALE.items():
        if bedingung in werte:
            return [v for v in verdaechtige if leute[v][merkmal] == bedingung]
    return [v for v in verdaechtige if v in bedingung.split(',')]


def staffel(leute):
    folgen = []
    for z in zeilen('staffel.txt'):
        if z.startswith('== '):
            folgen.append({'id': z[3:].strip(), 'vorspiel': [], 'leute': [], 'orte': [], 'loesung': []})
            continue
        f, (kopf, text) = folgen[-1], z.split(': ', 1)
        wo = f'staffel.txt {f["id"]}, {kopf}'
        match kopf.split():
            case ['titel']:
                f['titel'] = paar(text, wo, 32)
            case ['zettel']:
                f['zettel'] = paar(text, wo, 190)
            case ['vorspiel']:
                f['vorspiel'].append(paar(text, wo, 170))
            case ['tat']:
                f['tat'] = text
            case ['sagt', wer]:
                f['leute'].append({'wer': wer, 'sagt': paar(text, wo, 125)})
            case ['ort', ort, bedingung]:
                f['orte'].append({'ort': ort, 'text': paar(text, wo, 190), '_': bedingung.strip('[]')})
            case ['loesung', wer]:
                f['loesung'].append({'wer': wer, 'text': paar(text, wo, 160)})
            case _:
                fehler.append(f'{wo}: unbekannt')
    if len(folgen) != FOLGEN:
        fehler.append(f'staffel.txt: {len(folgen)} statt {FOLGEN} Abende')
    for f in folgen:
        wo, verdaechtige = f'staffel.txt {f["id"]}', [p['wer'] for p in f['leute']]
        orte = [o['ort'] for o in f['orte']]
        if len(set(verdaechtige)) != VERDAECHTIGE or len(set(orte)) != FUNDE or not set(orte) <= set(ORTE):
            fehler.append(f'{wo}: braucht {VERDAECHTIGE} Verdächtige und {FUNDE} verschiedene Orte')
        if any(w not in leute for w in (*verdaechtige, *(p['wer'] for p in f['loesung']))):
            fehler.append(f'{wo}: jemand steht nicht in leute.txt')
            continue
        reste = [uebrig(o.pop('_'), verdaechtige, leute, wo) for o in f['orte']]
        for ort, rest in zip(orte, reste):
            if f['tat'] not in rest:
                fehler.append(f'{wo}: Der Fund bei {ort} entlastet, wer es war.')
            if len(rest) == VERDAECHTIGE:
                fehler.append(f'{wo}: Der Fund bei {ort} hilft niemandem.')
        for v in verdaechtige:
            weg = sum(v not in rest for rest in reste)
            if v != f['tat'] and weg < 2:
                fehler.append(f'{wo}: {v} fällt nur durch {weg} Funde weg.')
        # Im Text steht vorn, wer es war. Im Notizbuch steht jede Runde das Ensemble in derselben Reihe.
        f['leute'].sort(key=lambda p: [*leute].index(p['wer']))
        f['orte'].sort(key=lambda o: ORTE.index(o['ort']))
        f['tat'] = [p['wer'] for p in f['leute']].index(f['tat'])
    return folgen


leute = ensemble()
folgen = staffel(leute)

vorrat = {'fragen': fragen, 'ansagen': bloecke('ansagen.txt', ANSAGEN), 'tafel': bloecke('tafel.txt', TAFEL)}
if fehler:
    print('\n'.join(fehler), file=sys.stderr)
    sys.exit(1)
ziel = WURZEL / 'content' / 'bunterabend'
ziel.mkdir(parents=True, exist_ok=True)
for name, inhalt in (('vorrat', vorrat), ('staffel', {'leute': leute, 'folgen': folgen})):
    (ziel / f'{name}.json').write_text(json.dumps(inhalt, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(fragen)} Fragen, {sum(map(len, vorrat["ansagen"].values()))} Ansagen, {sum(map(len, vorrat["tafel"].values()))} Zwischenrufe, {len(folgen)} Abende hinter dem Vorhang → {ziel.relative_to(WURZEL)}')
