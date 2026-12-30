#!/usr/bin/env python3
"""Baut content/handschuh/vorrat.json aus den Texten in diesem Ordner und prüft sie."""
import json, re, sys
from pathlib import Path

hier = Path(__file__).parent
WAFFEN = ['monokel', 'torte', 'uhr', 'glas', 'klatsche', 'etui', 'lampe', 'glocke', 'sanduhr', 'buch']
fehler = []


def paar(text, wo):
    teile = [t.strip() for t in text.split(' | ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: braucht Deutsch | Englisch: {text[:60]}')
        return [text, text]
    for t in teile:
        if re.search(r'\d', t):
            fehler.append(f'{wo}: Ziffer in „{t[:60]}“')
        if re.search(r'[–—()]| - ', t):
            fehler.append(f'{wo}: Gedankenstrich oder Klammer in „{t[:60]}“')
        for satz in re.split(r'(?<=[.!?])\s+', t):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: {len(satz.split())} Wörter: „{satz[:80]}“')
    if '’' in teile[1]:
        fehler.append(f'{wo}: gerades Apostroph nehmen: {teile[1][:60]}')
    return [teile[0], teile[1].replace("'", '’')]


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
            kopf, inhalt = z[1:-1], []
        else:
            inhalt.append(z)
    yield kopf, inhalt


aus = {'spitzen': [paar(z, 'spitzen') for z in zeilen('spitzen.txt')], 'worte': {}, 'club': []}
for kopf, inhalt in bloecke('worte.txt'):
    aus['worte'][kopf] = [paar(z, kopf) for z in inhalt]
soll = {f'waffe {w}': 2 for w in WAFFEN} | {'meisterin': 2, 'los': 6, 'treffer': 5, 'daneben': 5, 'gleich': 3, 'sieg': 3, 'pleite': 3, 'remis': 2, 'club': 2, 'anfang': 4, 'briefe': 1, 'verdacht': 2, 'wer': 1, 'geloest': 5, 'ende': 5, 'danach': 1}
for k in soll.keys() | aus['worte'].keys():
    if len(aus['worte'].get(k, [])) < soll.get(k, 10**6):
        fehler.append(f'[{k}]: gibt es nicht oder hat zu wenige Zeilen')

EINMAL = ['name', 'amt', 'grund', 'brief', 'hallo', 'siegt', 'verliert', 'fund', 'nein', 'rueck']
for kopf, inhalt in bloecke('club.txt'):
    e = {'id': kopf, 'hat': [], 'ach': []}
    for z in inhalt:
        k, w = z.split(': ', 1)
        if k in ('hat', 'ach'):
            e[k].append(paar(w, f'{kopf} {k}'))
        elif k in EINMAL:
            if k in e:
                fehler.append(f'{kopf}: {k} steht zweimal da')
            e[k] = paar(w, f'{kopf} {k}')
        elif k in ('gut', 'schwach'):
            e[k] = [x.strip() for x in w.split(',')]
            if not set(e[k]) <= set(WAFFEN):
                fehler.append(f'{kopf}: unbekannte Waffe in {k}')
        elif k == 'look':
            farben, kleid, merkmale = [x.strip() for x in w.split(';')]
            mantel, haut, haar, hut, bau, schnitt, wer = farben.split()
            e['look'] = {'coat': mantel, 'skin': haut, 'hair': haar, 'hat': hut, 'build': bau, 'outfit': schnitt, 'gender': wer, 'clothing': kleid, 'feature': merkmale}
        else:
            fehler.append(f'{kopf}: unbekannt: {k}')
    fehlt = [k for k in EINMAL + ['gut', 'schwach', 'look'] if k not in e]
    if fehlt or len(e['hat']) < 2 or len(e['ach']) < 2:
        fehler.append(f'{kopf}: fehlt {fehlt}')
        continue
    if set(e['gut']) & set(e['schwach']):
        fehler.append(f'{kopf}: gut und schwach zugleich')
    aus['club'].append(e)
if len(aus['club']) != 12 or aus['club'][-1]['id'] != 'parade':
    fehler.append('Der Club hat zwölf Mitglieder, und zuletzt kommt die Fechtmeisterin')

if fehler:
    print('\n'.join(fehler))
    sys.exit(1)
ziel = hier.parents[1] / 'content/handschuh/vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(aus["spitzen"])} Spitzen, {len(aus["club"])} Mitglieder, {ziel.stat().st_size // 1024} KB')
