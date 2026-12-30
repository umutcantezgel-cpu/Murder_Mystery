#!/usr/bin/env python3
"""Baut content/rueckwaerts/vorrat.json aus den Texten in diesem Ordner und prüft sie."""
import json, re, sys
from pathlib import Path

hier = Path(__file__).parent
ARTEN = ['lampe', 'klopfen', 'schmiere', 'tragen', 'schluessel', 'plan', 'foto', 'telefon', 'safe', 'seil']
BILDER = ['foto', 'pokal', 'brief', 'kalender', 'schiff', 'gemaelde', 'urkunde', 'buch', 'hut', 'instrument', 'pflanze', 'spielzeug']
fehler = []


def paar(text, wo):
    teile = [t.strip() for t in text.split(' | ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: braucht Deutsch | Englisch: {text[:70]}')
        return [text, text]
    for t in teile:
        if re.search(r'\d', t):
            fehler.append(f'{wo}: Ziffer in „{t[:60]}“')
        if re.search(r'[–—]| - ', t):
            fehler.append(f'{wo}: Gedankenstrich in „{t[:60]}“')
        if "'" in t or '"' in t:
            fehler.append(f'{wo}: gerade Anführungszeichen in „{t[:60]}“')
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
            inhalt.append(z)
    if kopf is not None:
        yield kopf, inhalt


aus = {'naechte': [], 'orte': {}, 'rahmen': {}, 'oma': {}, 'arten': {}, 'wach': [], 'gespraeche': {}, 'auftraege': []}

for kopf, inhalt in bloecke('gespraeche.txt'):
    g = {'dinge': [], 'fragen': []}
    for z in inhalt:
        if z.startswith('- '):
            g['fragen'][-1]['antworten'].append(paar(z[2:], kopf))
            continue
        a, b = z.split(':', 1)
        was, wert = a.split()
        if was == 'ding':
            if wert not in BILDER:
                fehler.append(f'{kopf}: unbekanntes Bild {wert}')
            g['dinge'].append({'was': wert, 'text': paar(b, kopf)})
        else:
            g['fragen'].append({'ding': int(wert), 'frage': paar(b, kopf), 'antworten': []})
    if len(g['dinge']) != 6 or len(g['fragen']) != 4 or any(len(f['antworten']) != 3 for f in g['fragen']):
        fehler.append(f'{kopf}: braucht sechs Dinge und vier Fragen mit je drei Antworten')
    if len({f['ding'] for f in g['fragen']}) != 4:
        fehler.append(f'{kopf}: Zwei Fragen meinen dasselbe Ding')
    aus['gespraeche'][kopf] = g

for kopf, inhalt in bloecke('naechte.txt'):
    art, wirt = kopf.split('|')
    kennung = art.split()[1]
    n = {'kennung': kennung, 'gesicht': int(wirt), 'stationen': []}
    for z in inhalt:
        a, b = z.split(':', 1)
        if a.startswith('station'):
            _, was, stufe = a.split()
            if was not in ARTEN or not 0 <= int(stufe) <= 3:
                fehler.append(f'{kennung}: unbekannte Aufgabe {a}')
            ort = [t.split('. ', 1) for t in paar(b, f'{kennung} {was}')]
            if any(len(o) != 2 for o in ort):
                fehler.append(f'{kennung} {was}: Vor dem ersten Punkt steht der Ort')
                continue
            n['stationen'].append({'art': was, 'stufe': int(stufe), 'ort': [o[0] for o in ort], 'text': [o[1] for o in ort]})
        elif a in ('vor', 'morgen', 'warum'):
            n.setdefault(a, []).append(paar(b, f'{kennung} {a}'))
        elif a == 'gespraech':
            n[a] = b.strip()
        else:
            n[a] = paar(b, f'{kennung} {a}')
    fehlt = {'titel', 'ding', 'haus', 'wirt', 'vor', 'da', 'morgen', 'warum', 'foto'} - set(n)
    if fehlt:
        fehler.append(f'{kennung}: es fehlt {fehlt}')
    if any(s['art'] == 'telefon' for s in n['stationen']) != ('gespraech' in n):
        fehler.append(f'{kennung}: Anruf und Gespräch passen nicht zusammen')
    if n.get('gespraech', 'steif') not in aus['gespraeche']:
        fehler.append(f'{kennung}: kein Gespräch {n["gespraech"]}')
    aus['naechte'].append(n)
if len(aus['naechte']) != 12:
    fehler.append('Es müssen zwölf Nächte sein.')

for z in zeilen('oma.txt'):
    a, b = z.split(':', 1)
    aus['oma'].setdefault(a, []).append(paar(b, a))

for kopf, inhalt in bloecke('worte.txt'):
    e = {}
    for z in inhalt:
        a, b = z.split(':', 1)
        e[a] = paar(b, kopf)
    if kopf in ARTEN:
        # `akte_…` gilt mitten in einem langen Kapitel (`lib/vierhaendig/`), wo es manches noch nicht gab.
        if set(e) - {'akte_null', 'akte_eins'} != {'name', 'null', 'eins'}:
            fehler.append(f'{kopf}: braucht name, null und eins')
        aus['arten'][kopf] = e
    else:
        aus[kopf] = e
if set(aus['arten']) != set(ARTEN):
    fehler.append('Nicht jede Aufgabe ist beschrieben.')

for z in zeilen('wach.txt'):
    if z.startswith('frage:'):
        aus['wach'].append({'frage': paar(z[6:], 'wach'), 'antworten': []})
    else:
        teile = [t.split(' > ') for t in paar(z[2:], 'wach')]
        if any(len(t) != 2 for t in teile):
            fehler.append(f'wach: braucht Antwort > Reaktion: {z}')
            continue
        aus['wach'][-1]['antworten'].append({'text': [t[0].strip() for t in teile], 'dann': [t[1].strip() for t in teile]})
if any(len(w['antworten']) != 3 for w in aus['wach']):
    fehler.append('wach: Jede Frage braucht drei Antworten.')

for z in zeilen('auftraege.txt'):
    teile = [t.split(';', 1) for t in paar(z, 'auftraege')]
    aus['auftraege'].append({'ding': [t[0].strip() for t in teile], 'text': [t[1].strip() for t in teile]})

for kopf, inhalt in bloecke('tag.txt'):
    saetze = [paar(z[2:], kopf) for z in inhalt]
    if kopf.startswith('ort '):
        orte = [[t.split('. ', 1) for t in s] for s in saetze]
        aus['orte'][kopf[4:]] = [{'ort': [o[0] for o in s], 'text': [o[1] for o in s]} for s in orte]
    else:
        aus['rahmen'][kopf] = saetze
if set(aus['orte']) != set(ARTEN):
    fehler.append('tag.txt: Nicht jede Aufgabe hat einen Ort.')
if len(aus['rahmen']['mann']) != 12:
    fehler.append('tag.txt: Zu jeder Nacht gehört ein Satz über das alte Foto.')

# Alles, was die Köpfe sagen oder rufen, muss es geben.
code = ''.join(p.read_text(encoding='utf-8') for p in (hier.parent.parent / 'lib/rueckwaerts').rglob('*.dart'))
for s in set(re.findall(r"'((?:lampe|klopf|schmiere|plan|foto|telefon|schluessel|safe|seil|tragen)_[a-z_]+)'", code)):
    if s not in aus['oma']:
        fehler.append(f'Oma hat keinen Satz „{s}“')

if fehler:
    print('\n'.join(fehler))
    sys.exit(1)
ziel = hier.parent.parent / 'content/rueckwaerts/vorrat.json'
ziel.parent.mkdir(parents=True, exist_ok=True)
ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(aus["naechte"])} Nächte, {sum(len(n["stationen"]) for n in aus["naechte"])} Stationen, {sum(len(v) for v in aus["oma"].values())} Sätze von Oma, {len(aus["gespraeche"])} Anrufe, {len(aus["auftraege"])} Aufträge')
