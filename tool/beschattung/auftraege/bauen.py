#!/usr/bin/env python3
"""Baut `content/beschattung/auftraege.json` (Deutsch) und `en/auftraege.json`.

Quelle sind die Dateien `a*.py` in diesem Ordner. Jeder Text steht als
„Deutsch // English“; was ohne ` // ` auskommt (Namen), gilt für beide Sprachen.
Prüft Orte, Augenblicke, Rufe und Antworten.
"""
import importlib
import json
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parents[2]
ZIEL = WURZEL / 'content/beschattung'
sys.path.insert(0, str(HIER))


GEGENDEN = {
    'faerbergasse': 'Färbergasse',
    'domgasse': 'Domgasse',
    'katzengasse': 'Katzengasse',
    'markt': 'Markt // Market square',
    'lindenallee': 'Lindenallee',
    'park': 'Stadtpark // Town park',
    'kai': 'Am Kanal // Canal side',
    'buchgasse': 'Buchgasse',
    'buchladen': 'Buchladen // Bookshop',
    'cafe': 'Café // Café',
}


def sprache(o, i):
    if isinstance(o, str):
        t = o.split(' // ')
        return t[i if len(t) > 1 else 0].strip()
    if isinstance(o, dict):
        return {k: sprache(v, i) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [sprache(v, i) for v in o]
    return o


def pruefe(a, orte):
    fehler = []

    def ort(o, wo):
        if isinstance(o, str) and o not in orte:
            fehler.append(f'{wo}: Ort {o} gibt es nicht')

    momente, gerufen, gewartet = set(), set(), set()
    for n, ab in enumerate(a['abschnitte']):
        ort(ab['start'], f'Abschnitt {n}')
        kennungen = [p['id'] for p in [ab['ziel'], *ab.get('personen', [])]]
        if len(set(kennungen)) < len(kennungen):
            fehler.append(f'Abschnitt {n}: doppelte Person')
        for p in [ab['ziel'], *ab.get('personen', [])]:
            wo = f"{p['id']} in Abschnitt {n}"
            ort(p['start'], wo)
            if p.get('erst'):
                gewartet.add(p['erst'])
            for x in p['weg']:
                ort(x.get('ort'), wo)
                ort(x.get('raus'), wo)
                if isinstance(x.get('blick'), str) and x['blick'] not in ('nord', 'ost', 'sued', 'west', 'kamera'):
                    ort(x['blick'], wo)
                if x.get('moment'):
                    momente.add(x['moment'])
                if x.get('ruft'):
                    gerufen.add(x['ruft'])
                if x.get('wartet'):
                    gewartet.add(x['wartet'])
    fehler += [f'Auf „{w}“ wartet jemand, aber niemand ruft es' for w in gewartet - gerufen]
    fehler += [f'Augenblick {m} ist nicht beschrieben' for m in momente - set(a['augenblicke'])]
    fehler += [f'Augenblick {m} kommt nie vor' for m in set(a['augenblicke']) - momente]
    for f in a['wand']:
        if sum(x['richtig'] for x in f['antworten']) != 1:
            fehler.append(f"Frage ohne genau eine richtige Antwort: {f['frage']}")
        fehler += [f'Beweis {b} gibt es nicht' for b in f['beweis'] if b not in a['augenblicke'] and not b.startswith('wer:')]
    leute = {'', 'ich'} | {p['id'] for p in a['leute']}
    szenen = [a['anfang'], *[o['folge'] for o in (a.get('wahl') or {}).get('optionen', [])], *[n['zeilen'] for n in a['nachspiel']]]
    fehler += [f'Unbekannt im Gespräch: {z[0]}' for sz in szenen for z in sz if z[0] not in leute]

    def texte(o):
        if isinstance(o, str):
            if ' // ' in o:
                de, en = o.split(' // ')
                for t in (de, en):
                    if '–' in t or '—' in t:
                        fehler.append(f'Gedankenstrich: {t}')
                if '"' in o:
                    fehler.append(f'Gerade Anführungszeichen: {o}')
            elif ' ' in o and len(o) > 24:
                fehler.append(f'Ohne Englisch: {o}') if not o.startswith('Mo') and 'mantel' not in o.lower() and 'hose' not in o.lower() else None
        elif isinstance(o, dict):
            for k, v in o.items():
                if k not in ('clothing', 'feature'):
                    texte(v)
        elif isinstance(o, (list, tuple)):
            for v in o:
                texte(v)

    texte(a)
    return fehler


def main():
    raeume = json.loads((ZIEL / 'altstadt/raeume.json').read_text())
    orte = {o['id'] for o in raeume['orte']} | {e['id'] for e in raeume['einrichtung']}
    alle = [importlib.import_module(p.stem).AUFTRAG for p in sorted(HIER.glob('a[0-9]*.py'))]
    schlecht = 0
    for a in alle:
        for f in pruefe(a, orte):
            print(f"{a['id']}: {f}")
            schlecht += 1
    if schlecht:
        sys.exit(1)
    for i, pfad in enumerate([ZIEL / 'auftraege.json', ZIEL / 'en/auftraege.json']):
        pfad.parent.mkdir(parents=True, exist_ok=True)
        pfad.write_text(json.dumps({'format': 'beschattung/1', 'gegenden': sprache(GEGENDEN, i), 'auftraege': sprache(alle, i)}, ensure_ascii=False, indent=1) + '\n')
    (ZIEL / 'index.json').write_text(json.dumps({'auftraege': [a['id'] for a in alle]}) + '\n')
    woerter = sum(len(t.split(' // ')[0].split()) for t in _alle_texte(alle))
    print(f'{len(alle)} Aufträge, {woerter} Wörter Deutsch')


def _alle_texte(o):
    if isinstance(o, str):
        return [o] if ' // ' in o else []
    if isinstance(o, dict):
        return [t for v in o.values() for t in _alle_texte(v)]
    if isinstance(o, (list, tuple)):
        return [t for v in o for t in _alle_texte(v)]
    return []


if __name__ == '__main__':
    main()
