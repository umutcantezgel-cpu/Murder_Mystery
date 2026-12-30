#!/usr/bin/env python3
"""Baut content/generalprobe/vorrat.json aus den Texten in diesem Ordner und prüft sie."""
import json, re, sys
from pathlib import Path

hier = Path(__file__).parent
NUMMERN = ['glas', 'zwoelf', 'tat', 'butler', 'teilen', 'fehlt', 'monokel', 'applaus']
HAT = ['strickzeug', 'opernglas', 'bleistift', 'zwilling', 'fingerhut', 'muetze', 'brille', 'haube', 'zylinder', 'matrose', 'kopftuch', 'katze']
fehler = []


def paar(text, wo):
    teile = [t.strip() for t in text.split(' | ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: braucht Deutsch | Englisch: {text[:60]}')
        return [text, text]
    for t in teile:
        if re.search(r'\d', t):
            fehler.append(f'{wo}: Ziffer in „{t[:60]}“')
        if re.search(r'[–—]| - ', t):
            fehler.append(f'{wo}: Gedankenstrich in „{t[:60]}“')
        for satz in re.split(r'(?<=[.!?])\s+', t):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: {len(satz.split())} Wörter: „{satz[:80]}“')
    return teile


def bloecke(name):
    kopf, inhalt = None, []
    for z in (hier / name).read_text(encoding='utf-8').splitlines():
        z = z.strip()
        if not z or z.startswith('#'):
            continue
        if z.startswith('['):
            if kopf is not None:
                yield kopf, inhalt
            kopf, inhalt = z[1:-1], []
        else:
            inhalt.append(z)
    yield kopf, inhalt


aus = {'kritik': {}, 'gaeste': []}
for kopf, inhalt in bloecke('kaeseblatt.txt'):
    aus['kritik'][kopf] = [paar(z, kopf) for z in inhalt]
soll = {'blatt': 3, 'anfang': 6, 'schluss': 6, 'ohne lob': 3, 'ohne tadel': 3} | {f'titel {i}': 3 for i in range(5)} | {f'{a} {n}': 3 for a in ('lob', 'tadel') for n in NUMMERN}
for k in soll | aus['kritik']:
    if len(aus['kritik'].get(k, [])) < soll.get(k, 10**6):
        fehler.append(f'[{k}]: gibt es nicht oder hat zu wenige Zeilen')
for i in range(5):
    for t in aus['kritik'].get(f'titel {i}', []):
        if max(map(len, t)) > 52:
            fehler.append(f'titel {i}: zu lang: {t}')

davor = 0
for kopf, inhalt in bloecke('stammgaeste.txt'):
    e = dict(z.split(': ', 1) for z in inhalt)
    if set(e) != {'ab', 'hat', 'name', 'text'} or e['hat'] not in HAT or int(e['ab']) <= davor:
        fehler.append(f'{kopf}: unvollständig, unbekannt oder nicht der Reihe nach')
        continue
    davor = int(e['ab'])
    aus['gaeste'].append({'id': kopf, 'ab': davor, 'hat': e['hat'], 'name': paar(e['name'], kopf), 'text': paar(e['text'], kopf)})
if len({g['hat'] for g in aus['gaeste']}) != len(HAT):
    fehler.append('Jede Stammmaus braucht ihr eigenes Erkennungszeichen')

if fehler:
    print('\n'.join(fehler))
    sys.exit(1)
ziel = hier.parents[1] / 'content/generalprobe/vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(sum(map(len, aus['kritik'].values())), 'Zeilen Kritik,', len(aus['gaeste']), 'Stammmäuse →', ziel.relative_to(hier.parents[1]))
