#!/usr/bin/env python3
"""Baut content/vogelfrei/vorrat.json aus den Texten in diesem Ordner und prüft sie."""
import json, re, sys
from pathlib import Path

hier = Path(__file__).parent
FIGUREN = ['lok', 'schranke', 'telegraf', 'dackel', 'fernrohr', 'blatt']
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
        for satz in re.split(r'(?<=[.!?])[“”"]?\s+', t):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: {len(satz.split())} Wörter: „{satz[:80]}“')
    return teile


def bloecke(name):
    kopf, zeilen = None, []
    for z in (hier / name).read_text(encoding='utf-8').splitlines():
        z = z.strip()
        if not z or z.startswith('#'):
            continue
        if z.startswith('['):
            if kopf is not None:
                yield kopf, zeilen
            kopf, zeilen = z[1:-1], []
        else:
            zeilen.append(z)
    if kopf is not None:
        yield kopf, zeilen


aus = {'figuren': [], 'saetze': {}, 'abende': [], 'morgen': {}}
for kopf, zeilen in bloecke('figuren.txt'):
    e = {'id': kopf}
    for z in zeilen:
        k, v = z.split(': ', 1)
        e[k] = json.loads(v) if k == 'look' else paar(v, kopf)
    aus['figuren'].append(e)
if [f['id'] for f in aus['figuren']] != FIGUREN:
    fehler.append('Die Figuren müssen in der Reihenfolge von `Figur` stehen.')
for kopf, zeilen in bloecke('saetze.txt'):
    aus['saetze'][kopf] = [paar(z, kopf) for z in zeilen]
    for d, e in aus['saetze'][kopf]:
        if sorted(re.findall(r'\{\w+\}', d)) != sorted(re.findall(r'\{\w+\}', e)):
            fehler.append(f'{kopf}: andere Lücken im Englischen: {d[:50]}')
for kopf, zeilen in bloecke('abende.txt'):
    if kopf == 'morgen':
        aus['morgen'] = {'titel': None, 'text': []}
        for z in zeilen:
            k, v = z.split(': ', 1)
            if k == 'titel':
                aus['morgen']['titel'] = paar(v, 'morgen')
            else:
                aus['morgen']['text'].append(paar(v, 'morgen'))
        continue
    seite, schlau, naechte, beute, karten, kniffe, entwischt, wetter, figuren = kopf.split()
    assert seite in ('elster', 'polizei'), kopf
    e = {'seite': seite, 'schlau': int(schlau), 'plan': [int(naechte), int(beute), 6, int(wetter), int(kniffe), int(karten), int(entwischt), [FIGUREN.index(f) for f in figuren.split(',')]]}
    for z in zeilen:
        k, v = z.split(': ', 1)
        e[k] = paar(v, f'Abend {len(aus["abende"]) + 1} {k}')
    if set(e) != {'seite', 'schlau', 'plan', 'titel', 'wer', 'vor', 'gut', 'schlecht'}:
        fehler.append(f'Abend {len(aus["abende"]) + 1}: es fehlt etwas')
    aus['abende'].append(e)
if len(aus['abende']) != 12:
    fehler.append('Es müssen zwölf Abende sein.')
if fehler:
    sys.exit('\n'.join(fehler))
ziel = hier.parent.parent / 'content' / 'vogelfrei' / 'vorrat.json'
ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{ziel.relative_to(hier.parent.parent)}: {ziel.stat().st_size // 1024} KB')
