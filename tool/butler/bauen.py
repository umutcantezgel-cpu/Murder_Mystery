#!/usr/bin/env python3
"""Baut content/butler/vorrat.json aus den Texten in diesem Ordner und prüft sie."""
import json, re, sys
from pathlib import Path

hier = Path(__file__).parent
ZIMMER = ['salon', 'bibliothek', 'kueche', 'halle', 'schlaf', 'garten', 'keller', 'treppe', 'haupt']
HAUPT = ['torte', 'flur', 'polonaise', 'menue']
fehler = []


def paar(text, wo, leer=False):
    teile = [t.strip() for t in text.split('|')]
    if len(teile) != 2 or (not leer and not all(teile)):
        fehler.append(f'{wo}: braucht Deutsch | Englisch: {text[:60]}')
        return [text, text]
    for t in teile:
        if re.search(r'\d', t):
            fehler.append(f'{wo}: Ziffer in „{t[:60]}“')
        if re.search(r'[–—]| - ', t):
            fehler.append(f'{wo}: Gedankenstrich in „{t[:60]}“')
        for satz in re.split(r'(?<=[.!?])[“”"]?\s+', t):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: {len(satz.split())} Wörter: „{satz[:80]}“')
    return teile


def zeilen(name):
    for z in (hier / name).read_text(encoding='utf-8').splitlines():
        z = z.strip()
        if z and not z.startswith('#'):
            yield z


def bloecke(name):
    kopf, inhalt = None, []
    for z in zeilen(name):
        if z.startswith('['):
            if kopf is not None:
                yield kopf, inhalt
            kopf, inhalt = z[1:-1].strip(), []
        else:
            inhalt.append(tuple(z.split(':', 1)))
    if kopf is not None:
        yield kopf, inhalt


aus = {'aufgaben': {}, 'worte': {}, 'zimmer': {}, 'leute': [], 'abende': [], 'schluss': {'text': []}, 'zeugnis': []}
for kopf, inhalt in bloecke('aufgaben.txt'):
    k, raum = kopf.split()
    e = {'zimmer': raum} | {a: paar(b, k) for a, b in inhalt}
    if raum not in ZIMMER or (raum == 'haupt') != (k in HAUPT):
        fehler.append(f'{k}: unbekanntes Zimmer {raum}')
    if set(e) != {'zimmer', 'befehl', 'wie', 'zeugnis', 'klar'}:
        fehler.append(f'{k}: es fehlt etwas')
    for t in e['befehl']:
        if len(t) > 24:
            fehler.append(f'{k}: Befehl zu lang: {t}')
    aus['aufgaben'][k] = e
for kopf, inhalt in bloecke('worte.txt'):
    if kopf == 'zimmer':
        aus['zimmer'] = {a: paar(b, kopf) for a, b in inhalt}
        if list(aus['zimmer']) != ZIMMER:
            fehler.append('Die Zimmer müssen in der Reihenfolge von `Zimmer` stehen.')
    elif kopf == 'leute':
        aus['leute'] = [paar(b, kopf) for a, b in inhalt if a == 'gast']
        aus |= {a: paar(b, kopf) for a, b in inhalt if a != 'gast'}
    else:
        aus['worte'][kopf] = [paar(b, kopf) for _, b in inhalt]
if len(aus['leute']) != 8:
    fehler.append('Es müssen acht Gäste sein.')
gesehen = set()
for kopf, inhalt in bloecke('abende.txt'):
    vorn, dienst = kopf.split('|')
    wirt, schwer, tempo, haupt = vorn.split()
    dienst = dienst.split()
    wo = f'Abend {len(aus["abende"]) + 1}'
    e = {'wirt': int(wirt) if wirt.isdigit() else wirt, 'schwer': int(schwer), 'tempo': float(tempo), 'haupt': haupt, 'aufgaben': dienst} | {a: paar(b, f'{wo} {a}', a == 'ding') for a, b in inhalt}
    if set(e) != {'wirt', 'schwer', 'tempo', 'haupt', 'aufgaben', 'titel', 'ding', 'vor', 'gut', 'schlecht'}:
        fehler.append(f'{wo}: es fehlt etwas')
    for a in dienst:
        if a not in aus['aufgaben'] or a in HAUPT:
            fehler.append(f'{wo}: unbekannte Aufgabe {a}')
    if haupt not in HAUPT or len(set(dienst)) != len(dienst):
        fehler.append(f'{wo}: Hauptgang oder doppelte Aufgabe')
    gesehen |= set(dienst)
    aus['abende'].append(e)
if len(aus['abende']) != 12:
    fehler.append('Es müssen zwölf Abende sein.')
for a in aus['aufgaben']:
    if a not in HAUPT and a not in gesehen:
        fehler.append(f'{a} kommt an keinem Abend vor.')
for z in zeilen('schluss.txt'):
    a, b = z.split(':', 1)
    if a == 'titel':
        aus['schluss']['titel'] = paar(b, 'schluss')
    else:
        aus['schluss']['text'].append(paar(b, 'schluss'))
for kopf, inhalt in bloecke('zeugnis.txt'):
    p = [paar(b, f'Zeugnis {kopf}') for _, b in inhalt]
    if [a for a, _ in inhalt] != ['satz', 'klar'] * (len(inhalt) // 2):
        fehler.append(f'Zeugnis {kopf}: satz und klar immer im Wechsel')
    s = [{'satz': p[i], 'klar': p[i + 1]} for i in range(0, len(p), 2)]
    if kopf == 'fleck':
        aus['fleck'] = s
    else:
        aus['zeugnis'].append(s)
if fehler:
    sys.exit('\n'.join(fehler))
ziel = hier.parent.parent / 'content' / 'butler' / 'vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(aus["aufgaben"])} Aufgaben, {len(aus["abende"])} Abende, {ziel.stat().st_size // 1024} KB')
