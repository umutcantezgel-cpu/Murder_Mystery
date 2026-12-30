#!/usr/bin/env python3
"""Baut die Verhandlungen aus tool/verhandlung/<akte>.txt nach content/verhandlung/.

    python3 tool/verhandlung/bauen.py

Format: tool/verhandlung/FORMAT.md. Prüft Ton, Kennungen und ob sich alle zwölf Stühle gewinnen lassen, auch
wenn jemand nur die Fakten kennt, die in den Kapiteln jeder findet.
"""
import itertools
import json
import random
import sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
WURZEL = HIER.parents[1]
sys.path.insert(0, str(HIER.parent / 'ermittlung'))
import stil  # noqa: E402

ZIEL = WURZEL / 'content/verhandlung'
ERMITTLUNG = WURZEL / 'content/ermittlung'
ARTEN = ('ding', 'aussage', 'schrift', 'gedanke')
RAENDER = ('schnitt', 'riss', 'biss')


class Fehler(Exception):
    pass


def paare(zeilen):
    """Jede deutsche Zeile mit der englischen darunter."""
    aus = []
    for nr, z in zeilen:
        if z.startswith('= '):
            if not aus or aus[-1][3] is not None:
                raise Fehler(f'Zeile {nr}: Übersetzung ohne Satz')
            aus[-1][3] = z[2:]
            continue
        zeichen = ''
        if z[:2] in ('# ', '* ', '~ ', '? ', '! '):
            zeichen, z = z[0], z[2:]
        aus.append([nr, zeichen, z, None])
    for nr, _, z, en in aus:
        if en is None:
            raise Fehler(f'Zeile {nr}: ohne Übersetzung: {z}')
    return aus


def satz(p, leute):
    """Eine Zeile einer Szene: [wer, deutsch, englisch]."""
    wer, trenner, text = p[2].partition(': ')
    if trenner and wer in leute:
        return [wer, text, p[3]]
    if trenner and wer.islower() and ' ' not in wer:
        raise Fehler(f'Zeile {p[0]}: „{wer}“ ist nicht im Saal')
    return [None, p[2], p[3]]


def eins(ps, zeichen, wo):
    da = [[p[2], p[3]] for p in ps if p[1] == zeichen]
    if len(da) != 1:
        raise Fehler(f'{wo}: genau eine Zeile mit „{zeichen}“ erwartet, {len(da)} gefunden')
    return da[0]


def kopf(zeile):
    worte = zeile.split()
    return worte[0], [w for w in worte[1:] if '=' not in w], dict(w.split('=', 1) for w in worte[1:] if '=' in w)


def lies(pfad):
    bloecke = []
    for nr, roh in enumerate(pfad.read_text(encoding='utf-8').splitlines(), 1):
        z = roh.strip()
        if not z or z.startswith('//'):
            continue
        if z.startswith('@'):
            bloecke.append((nr, z[1:], [], []))
        elif z.startswith('+'):
            bloecke[-1][3].append((nr, z[1:], []))
        else:
            (bloecke[-1][3][-1][2] if bloecke[-1][3] else bloecke[-1][2]).append((nr, z))

    k = {'format': 'verhandlung/1', 'leute': {}, 'stuehle': [], 'mappe': [], 'szenen': {}, 'halbe': [], 'zeugen': [], 'saetze': [], 'urteile': []}
    for nr, zeile, _, _ in bloecke:
        was, worte, felder = kopf(zeile)
        if was == 'aus':
            for w in worte[1:]:
                k['leute'][w] = {'aus': [worte[0], w]}
            for rolle, w in felder.items():
                k['leute'][rolle] = {'aus': [worte[0], w]}
        elif was == 'person':
            k['leute'][worte[0]] = {}
    leute = {*k['leute'], 'ich'}
    for nr, zeile, zeilen, dazu in bloecke:
        was, worte, felder = kopf(zeile)
        wo = f'{pfad.name}:{nr} @{was}'
        ps = paare(zeilen)
        szene = [satz(p, leute) for p in ps if not p[1]]
        if was == 'verhandlung':
            rand = felder.get('rand', 'schnitt')
            k |= {'akte': felder['akte'], 'nach': felder['nach'], 'aufrufe': int(felder['zeugen']), 'angeklagt': felder['angeklagt'], 'saal': felder.get('saal', 'fenster'), 'titel': eins(ps, '#', wo), 'untertitel': eins(ps, '*', wo), 'wann': eins(ps, '~', wo)}
        elif was == 'aus':
            continue
        elif was == 'person':
            k['leute'][worte[0]] = {'name': eins(ps, '#', wo), 'rolle': eins(ps, '*', wo), 'look': felder}
        elif was == 'stuhl':
            traut = felder.pop('traut')
            k['stuehle'].append({'id': worte[0], 'traut': traut, 'name': eins(ps, '#', wo), 'text': eins(ps, '*', wo), 'look': felder})
        elif was == 'mappe':
            k['mappe'] += worte
        elif was == 'szene':
            k['szenen'][worte[0]] = szene
        elif was == 'halb':
            antworten = []
            for n, z, inhalt in dazu:
                _, w, _ = kopf(z)
                qs = paare(inhalt)
                antworten.append({'fakt': w[0], 'stark': 'stark' in w[1:], 'rest': eins(qs, '~', f'{pfad.name}:{n}'), 'zeilen': [satz(q, leute) for q in qs if not q[1]]})
            kante = felder.get('rand', rand)
            if kante not in RAENDER:
                raise Fehler(f'{wo}: rand={kante} gibt es nicht')
            k['halbe'].append({'id': worte[0], **({'rand': kante} if kante != 'schnitt' else {}), 'auftakt': szene, 'satz': eins(ps, '#', wo), 'hilfe': eins(ps, '?', wo), 'falsch': eins(ps, '!', wo), 'antworten': antworten})
        elif was == 'zeuge':
            z = {'person': worte[0], 'rolle': eins(ps, '*', wo), 'auftakt': szene, 'fragen': []}
            if any(p[1] == '#' for p in ps):
                z['name'] = eins(ps, '#', wo)
            for x in ('gewinnt', 'bild'):
                if x in felder:
                    z[x] = felder[x]
            for n, zz, inhalt in dazu:
                _, w, fe = kopf(zz)
                qs = paare(inhalt)
                z['fragen'].append({'id': w[0], 'text': eins(qs, '#', f'{pfad.name}:{n}'), 'zeilen': [satz(q, leute) for q in qs if not q[1]], **({'gewinnt': fe['gewinnt']} if 'gewinnt' in fe else {}), **({'verliert': True} if 'verliert' in w else {})})
            k['zeugen'].append(z)
        elif was == 'satz':
            k['saetze'].append({'traut': None if worte[0] == 'falsch' else worte[0], 'text': eins(ps, '#', wo), 'zeilen': szene})
        elif was == 'urteil':
            k['urteile'].append({'ab': int(felder['ab']), 'titel': eins(ps, '#', wo), 'zeilen': szene})
        else:
            raise Fehler(f'{wo}: unbekannt')
    return k


def fakten():
    """Alle Fakten, die bleiben: Kennung → (Art, am Rand)."""
    aus = {}
    for p in ERMITTLUNG.glob('*/[0-9][0-9].json'):
        for f in json.loads(p.read_text(encoding='utf-8')).get('fakten', []):
            if f.get('bleibt'):
                aus[f['id']] = (f.get('art', 'ding'), f.get('amRand', False), f"{p.parent.name}_{p.stem}")
    return aus


def pruefe(k, fakt):
    stuehle = {s['id']: s for s in k['stuehle']}
    if len(stuehle) != 12 or sorted(s['traut'] for s in k['stuehle']) != sorted(ARTEN * 3):
        raise Fehler('zwölf Stühle erwartet, drei je Art')
    for f in k['mappe']:
        if f not in fakt:
            raise Fehler(f'Mappe: {f} bleibt in keinem Kapitel')
    if len(set(k['mappe'])) != len(k['mappe']):
        raise Fehler('Mappe: etwas liegt doppelt darin')
    for h in k['halbe']:
        for a in h['antworten']:
            if a['fakt'] not in k['mappe']:
                raise Fehler(f"{h['id']}: {a['fakt']} liegt nicht in der Mappe")
    for name in ('auftakt', 'regeln', 'zeugen', 'schluss', 'letztes'):
        if name not in k['szenen']:
            raise Fehler(f'Szene {name} fehlt')
    for z in k['zeugen']:
        for o in (z, *z['fragen']):
            if o.get('gewinnt', 'baecker' if 'baecker' in stuehle else next(iter(stuehle))) not in stuehle:
                raise Fehler(f"Zeuge {z['person']}: Stuhl {o['gewinnt']} gibt es nicht")
        if z['person'] not in k['leute'] and 'name' not in z:
            raise Fehler(f"Zeuge {z['person']} ohne Namen")
    if [u['ab'] for u in k['urteile']] != sorted((u['ab'] for u in k['urteile']), reverse=True) or k['urteile'][-1]['ab'] != 0:
        raise Fehler('Urteile: absteigend, das letzte ab=0')

    ziele = {o['gewinnt'] for z in k['zeugen'] for o in (z, *z['fragen']) if 'gewinnt' in o}
    reihe = {a: sorted((s['id'] for s in k['stuehle'] if s['traut'] == a), key=lambda i: i in ziele) for a in ARTEN}

    def gewinne(da, art, n):
        return da | set([i for i in reihe[art] if i not in da][:n])

    def bestes(erlaubt):
        wege = {(frozenset(), frozenset())}
        for h in k['halbe']:
            wege = {(frozenset(gewinne(da, fakt[a['fakt']][0], 2 if a['stark'] else 1)), weg | {a['fakt']}) for da, weg in wege for a in h['antworten'] if a['fakt'] in erlaubt and a['fakt'] not in weg}
            if not wege:
                raise Fehler(f"{h['id']}: ohne Randfakten nicht zu ergänzen")
        saele = {da for da, _ in wege}
        punkte = [o['gewinnt'] for z in k['zeugen'] for o in (z, *z['fragen']) if 'gewinnt' in o]
        saele = {da | set(c) for da in saele for c in itertools.combinations(punkte, k['aufrufe'])}
        arten = [s['traut'] for s in k['saetze'] if s['traut']]
        best = 0
        for da in saele:
            for c in itertools.combinations(arten, 3):
                x = set(da)
                for a in c:
                    x = gewinne(x, a, 1)
                best = max(best, len(x))
        return best

    alle = set(k['mappe'])
    pflicht = {f for f in alle if not fakt[f][1]}
    wuerfel = random.Random(1)
    schnitt = []
    for _ in range(400):
        da, weg = set(), set()
        for h in k['halbe']:
            a = wuerfel.choice([a for a in h['antworten'] if a['fakt'] not in weg])
            weg.add(a['fakt'])
            da = gewinne(da, fakt[a['fakt']][0], (2 if a['stark'] else 1) - wuerfel.randint(0, 1))
        for z in wuerfel.sample(k['zeugen'], k['aufrufe']):
            o = z if 'gewinnt' in z else wuerfel.choice(z['fragen'])
            da |= {o['gewinnt']} if 'gewinnt' in o else set()
        for s in wuerfel.sample([s for s in k['saetze'] if s['traut']], 3):
            da = gewinne(da, s['traut'], 1)
        schnitt.append(len(da))
    return bestes(alle), bestes(pflicht), sum(schnitt) / len(schnitt), sorted(alle - pflicht)


def main():
    fakt = fakten()
    ZIEL.mkdir(exist_ok=True)
    index = {}
    gut = True
    for pfad in sorted(HIER.glob('*.txt')):
        try:
            k = lies(pfad)
            beste, sicher, schnitt, rand = pruefe(k, fakt)
        except Fehler as e:
            print(f'{pfad.stem}: {e}')
            gut = False
            continue
        for nr, was, t in stil.pruefe(pfad)[0]:
            print(f'{pfad.name}:{nr}: {was}: {t[:110]}')
        worte = sum(len(z.split()) for z in pfad.read_text(encoding='utf-8').splitlines() if z and z[0] not in '@+=/')
        print(f"{pfad.stem}: {worte} Wörter, höchstens {beste} Stühle, ohne Randfakten {sicher}, geraten im Schnitt {schnitt:.1f}; am Rand: {' '.join(rand)}")
        if sicher < 12:
            print(f'  {pfad.stem}: ohne Randfakten sind nicht alle zwölf zu gewinnen')
            gut = False
        (ZIEL / f'{pfad.stem}.json').write_text(json.dumps(k, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
        index[k['akte']] = {x: k[x] for x in ('nach', 'titel', 'untertitel', 'wann')}
    (ZIEL / 'index.json').write_text(json.dumps(index, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    sys.exit(not gut)


if __name__ == '__main__':
    main()
