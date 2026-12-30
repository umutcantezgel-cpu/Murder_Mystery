#!/usr/bin/env python3
"""Baut `content/altstadt/stadt.json` (Deutsch) und `en/stadt.json`: alles, was in der freien
Altstadt geschieht. Quelle sind die Dateien in diesem Ordner. Prüft Orte, Leute, Sachen,
Bedingungen und Texte.

    python3 tool/altstadt/bauen.py
"""
import importlib
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
WURZEL = HIER.parents[1]
ZIEL = WURZEL / 'content/altstadt'
sys.path[:0] = [str(HIER), str(HIER.parent / 'beschattung/auftraege')]

GEGENDEN = importlib.import_module('kalender').GEGENDEN
BLICKE = ('nord', 'ost', 'sued', 'west', 'kamera')
TUT = 'uhr notiz tasse verschraenkt umsehen reden zuhoeren lachen jubel hurra zeitung geben winken foto tanz'.split()
LAST = 'koffer arzttasche laterne aktentasche paket umschlag blumen korb buecher geigenkasten tuete schirm schirmzu'.split()


def sprache(o, i):
    if isinstance(o, str):
        t = o.split(' // ')
        return t[i if len(t) > 1 else 0].strip()
    if isinstance(o, dict):
        return {k: sprache(v, i) for k, v in o.items()}
    if isinstance(o, (list, tuple)):
        return [sprache(v, i) for v in o]
    return o


def sammle():
    teile = [importlib.import_module(p.stem) for p in sorted(HIER.glob('*.py')) if p.stem not in ('bauen', 'bausteine')]

    def alle(name):
        return [x for t in teile for x in getattr(t, name, [])]

    def zusammen(name):
        return {k: v for t in teile for k, v in getattr(t, name, {}).items()}
    return dict(
        format='altstadt/1', gegenden=GEGENDEN, kalender=alle('KALENDER'), leute=alle('LEUTE'), passanten=alle('PASSANTEN'), dinge=alle('DINGE'), tiere=alle('TIERE'), motive=alle('MOTIVE'),
        gruppen=zusammen('GRUPPEN'), fundsachen=alle('FUNDSACHEN'), sachen=zusammen('SACHEN'), kleider=alle('KLEIDER'), gefallen=alle('GEFALLEN'),
        steckbriefe=zusammen('STECKBRIEFE'), vorfaelle=alle('VORFAELLE'), falltexte=zusammen('FALLTEXTE'))


def gegenden_eintragen(d):
    """Wo jemand seinen Weg beginnt; danach fragt man in den kleinen Fällen."""
    r = json.loads((WURZEL / 'content/beschattung/altstadt/raeume.json').read_text())
    orte = {o['id']: o for o in r['orte']}
    for m in d['leute']:
        for p in m['plaene']:
            o = orte.get(p['start']) if isinstance(p['start'], str) else None
            if o:
                p['gegend'] = o['raum']
                continue
            x, y = p['start']
            p['gegend'] = next(z['id'] for z in r['rooms'] for q in [z['rechteck']] if q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l'])


def zeichnungen():
    return set(re.findall(r"'([a-z_]+)'", '\n'.join(p.read_text() for p in (WURZEL / 'lib/handgriffe/bild').glob('fundstuecke*.dart'))))


def pruefe(d):
    fehler = []
    raeume = json.loads((WURZEL / 'content/beschattung/altstadt/raeume.json').read_text())
    moebel = {e['id'] for e in raeume['einrichtung']}
    orte = {o['id'] for o in raeume['orte']} | moebel
    auftraege = set(json.loads((WURZEL / 'content/beschattung/index.json').read_text())['auftraege'])
    entschieden = {w['id'] for a in json.loads((WURZEL / 'content/beschattung/auftraege.json').read_text())['auftraege'] for w in (a.get('wahl') or {}).get('optionen', [])}
    zeichenbar = zeichnungen()
    leute = {m['id'] for m in d['leute']}
    gefallen = {g['id'] for g in d['gefallen']}
    merker = {f'gruen_{a}' for a in auftraege} | entschieden | {g['merker'] for g in d['gefallen'] if g.get('merker')} | {a['merker'] for g in d['gefallen'] for s in g['schritte'] for a in s.get('antworten', []) if a.get('merker')}
    sachen, funde, tiere, kleider = set(d['sachen']), {f['id'] for f in d['fundsachen']}, {t['id'] for t in d['tiere']}, {k['id'] for k in d['kleider']}
    motive = {m['id'] for m in d['motive']}
    momente = set()

    for name in ('leute', 'dinge', 'tiere', 'motive', 'fundsachen', 'kleider', 'gefallen'):
        ids = [x['id'] for x in d[name]]
        fehler += [f'{name}: {i} doppelt' for i in {i for i in ids if ids.count(i) > 1}]

    def ort(o, wo):
        if isinstance(o, str) and ',' in o:
            o = [float(z) for z in o.split(',')]
        if isinstance(o, str) and o not in orte or not isinstance(o, (str, list, tuple)):
            fehler.append(f'{wo}: Ort {o} gibt es nicht')

    def wenn(alle, wo):
        for b in alle:
            for x in b.split('|'):
                x = x.lstrip('!')
                if '>=' in x:
                    gut = x.split('>=')[0] in ('gefallen', 'motive', 'zurueck')
                elif ':' in x:
                    was, wert = x.split(':')
                    gut = wert in {'zeit': ('tag', 'daemmerung', 'abend'), 'wetter': ('clear', 'rain', 'fog', 'snow'), 'tag': ('mo', 'di', 'mi', 'do', 'fr', 'sa', 'so'), 'auftrag': auftraege, 'gefallen': gefallen, 'offen': gefallen, 'kennt': leute, 'sache': sachen | funde}.get(was, ())
                else:
                    gut = x in merker
                if not gut:
                    fehler.append(f'{wo}: Bedingung {x} gibt es nicht')

    def person(p, wo):
        ort(p['start'], wo)
        if p.get('traegt') and p['traegt'] not in LAST:
            fehler.append(f"{wo}: Last {p['traegt']}")
        for x in p['weg']:
            for f in ('ort', 'raus'):
                if x.get(f) is not None:
                    ort(x[f], wo)
            b = x.get('blick')
            if isinstance(b, (str, list)) and b not in BLICKE:
                ort(b, wo)
            if x.get('tut') and x['tut'] not in TUT:
                fehler.append(f"{wo}: {x['tut']} kann niemand tun")
            if x.get('moment'):
                momente.add(x['moment'])

    def reden(alle, wo, mehr=()):
        for z in alle:
            if z[0] not in leute and z[0] not in ('ich', '') and z[0] not in mehr:
                fehler.append(f'{wo}: {z[0]} kennt niemand')
            if len(z) > 2:
                wenn([z[2]], wo)
            if len(z[1].split(' // ')[0]) > 330:
                fehler.append(f'{wo}: sehr lange Zeile: {z[1][:50]}')

    for m in d['leute']:
        for p in m['plaene']:
            person(p, m['id'])
            wenn(p['wenn'], m['id'])
        for p in m['plausch']:
            wenn(p['wenn'], m['id'])
            reden(p['zeilen'], m['id'])
        for f in m.get('fremd', []):
            reden(f, m['id'])
        if m.get('ab'):
            wenn([m['ab']], m['id'])
        if not any(p.get('immer') and not p['wenn'] for p in m['plausch']):
            fehler.append(f"{m['id']}: sagt nichts, was immer passt")
    for g in d['gefallen']:
        wenn(g['wenn'], g['id'])
        buehne = {p['id'] for s in g['schritte'] for p in s.get('buehne', [])}
        reden(g['anfang'] + g['ende'], g['id'], buehne)
        if g['von'] not in leute:
            fehler.append(f"{g['id']}: von {g['von']}")
        if g.get('gibt') and g['gibt'] not in sachen:
            fehler.append(f"{g['id']}: Sache {g['gibt']}")
        if g.get('lohn') and g['lohn'] not in kleider:
            fehler.append(f"{g['id']}: Kleid {g['lohn']}")
        if not g['anfang'] or not g['schritte'] or g['schritte'][-1]['art'] == 'warte':
            fehler.append(f"{g['id']}: Anfang oder Ende fehlt")
        for i, x in enumerate(g['schritte']):
            wo = f"{g['id']} Schritt {i}"
            reden(x['zeilen'], wo, buehne)
            wenn(x.get('wenn', []), wo)
            for p in x.get('buehne', []):
                person(p, wo)
            for a in x.get('antworten', []):
                reden(a['folge'], wo, buehne)
            if x.get('antworten') and all(a.get('falsch') for a in x['antworten']):
                fehler.append(f'{wo}: keine richtige Antwort')
            if x.get('wer') and x['wer'] not in leute | buehne:
                fehler.append(f"{wo}: {x['wer']} kennt niemand")
            for f in ('gibt', 'nimmt'):
                if x.get(f) and x[f] not in sachen | funde:
                    fehler.append(f'{wo}: Sache {x[f]}')
            if x['art'] in ('begleite', 'bringe', 'handgriff'):
                ort(x.get('hin'), wo)
            if x['art'] == 'suche':
                for o in x['orte']:
                    ort(o, wo)
                if x['richtig'] not in x['orte']:
                    fehler.append(f'{wo}: {x["richtig"]} ist kein Suchplatz')
            for o in x.get('stellen', []):
                ort(o, wo)
            if x['art'] == 'warte' and not x.get('wenn'):
                fehler.append(f'{wo}: worauf?')
            if len(x['text'].split(' // ')[0]) > 120:
                fehler.append(f'{wo}: Notiz zu lang')
    for m in d['motive']:
        wenn(m['wenn'], m['id'])
        if m['gruppe'] not in d['gruppen']:
            fehler.append(f"{m['id']}: Gruppe {m['gruppe']}")
        if not m.get('was') and not m.get('punkt'):
            fehler.append(f"{m['id']}: zeigt nichts")

    def drauf(was, wo):
        for w in was:
            art, wert = w.split(':')
            if wert not in {'wer': leute | {p['id'] for g in d['gefallen'] for s in g['schritte'] for p in s.get('buehne', [])}, 'moment': momente, 'tier': tiere, 'motiv': motive}[art]:
                fehler.append(f'{wo}: {w} kommt nie ins Bild')
    for m in d['motive']:
        drauf(m.get('was', []), m['id'])
    for g in d['gefallen']:
        for i, x in enumerate(g['schritte']):
            drauf(x.get('was', []), f"{g['id']} Schritt {i}")
    for x in d['dinge']:
        for o in x.get('ding', []):
            if not any(m.startswith(o[:-1]) if o.endswith('*') else m == o for m in moebel):
                fehler.append(f"{x['id']}: Möbel {o} gibt es nicht")
        if x.get('ort') is not None:
            ort(x['ort'], x['id'])
        for t in x['texte']:
            wenn(t['wenn'], x['id'])
        if not any(not t['wenn'] for t in x['texte']):
            fehler.append(f"{x['id']}: kein Text, der immer passt")
    for t in d['tiere']:
        wenn(t['wenn'], t['id'])
        for o in t['orte']:
            ort(o, t['id'])
    for f in [*d['fundsachen'], *d['sachen'].values()]:
        if f['was'] not in zeichenbar:
            fehler.append(f"{f['name']}: {f['was']} lässt sich nicht zeichnen")
    for f in d['fundsachen']:
        reden(f['dank'], f['id'])
        if f['besitzer'] not in leute:
            fehler.append(f"{f['id']}: Besitzer {f['besitzer']}")
        fehler += [f"{f['id']}: {w} kennt niemand" for w in f.get('falsch', {}) if w not in leute]
        for o in f['orte']:
            ort(o, f['id'])

    # Kleine Fälle
    if fehlt := leute - set(d['steckbriefe']) - {'marlies'}:
        fehler.append(f'ohne Steckbrief: {sorted(fehlt)}')
    for w, b in d['steckbriefe'].items():
        if w not in leute or not (b['zeuge'] and b['nein'] and b['ja']):
            fehler.append(f'Steckbrief {w}: unbekannt oder unvollständig')
    notiz, spur, zug, kein = (d['falltexte'][x] for x in ('notiz', 'spur', 'zug', 'kein'))
    for z in {z for b in d['steckbriefe'].values() for z in b['zuege']}:
        if z not in notiz:
            fehler.append(f'Zug {z}: keine Notiz')
        if z not in spur and z not in zug and z != 'haar:rot':
            fehler.append(f'Zug {z}: davon erzählt nichts')
    fehler += [f'kein {z}: keine Notiz' for z in kein if f'kein:{z}' not in notiz]
    if set(d['falltexte']['wo']) != set(d['gegenden']):
        fehler.append('wo: passt nicht zu den Gegenden')
    for x in spur.values():
        if x['was'] not in zeichenbar:
            fehler.append(f"Spur {x['was']} lässt sich nicht zeichnen")
    if len({v['id'] for v in d['vorfaelle']}) != len(d['vorfaelle']):
        fehler.append('Vorfälle: Kennung doppelt')
    for v in d['vorfaelle']:
        ort(v['ort'], v['id'])
        fehler += [f"{v['id']}: {w} kennt niemand" for w in v['klient'] + v['nicht'] if w not in leute]
        if v['was'] not in zeichenbar:
            fehler.append(f"{v['id']}: {v['was']} lässt sich nicht zeichnen")
        for z in [v['anfang'], *v['gruende'], *(w['folge'] for w in v['wahl'])]:
            reden(z, v['id'], ('klient', 'taeter'))
        if len(v['wahl']) != 2 or not v['gruende']:
            fehler.append(f"{v['id']}: zwei Ausgänge und ein Grund")

    def texte(o, wo):
        if isinstance(o, str):
            if ' // ' in o:
                t = o.split(' // ')
                if len(t) != 2 or not t[0].strip() or not t[1].strip():
                    fehler.append(f'{wo}: zwei Sprachen? {o}')
                if '–' in o or '—' in o:
                    fehler.append(f'{wo}: Gedankenstrich: {o}')
                if '"' in o or "'" in o:
                    fehler.append(f'{wo}: gerade Anführungszeichen: {o}')
                if '„' in t[-1] or '”' in t[0]:
                    fehler.append(f'{wo}: Anführungszeichen vertauscht: {o}')
            elif ' ' in o.strip() and len(o) > 26 and not re.search(r'mantel|hose|jacke|schürze|kleid|kittel|hemd|bart|brille|haar', o.lower()):
                fehler.append(f'{wo}: ohne Englisch: {o}')
        elif isinstance(o, dict):
            for k, v in o.items():
                if k not in ('clothing', 'feature'):
                    texte(v, o.get('id', wo) if isinstance(o.get('id'), str) else wo)
        elif isinstance(o, (list, tuple)):
            for v in o:
                texte(v, wo)
    texte({k: v for k, v in d.items() if k != 'format'}, '?')
    return fehler


def pruefe_schach(d, leute):
    """Texte des Schachspiels (`schach.py`)."""
    fehler = []
    felder = 'start denkt schlaegt verliert dameweg schach imschach zurueck rat gewonnen verloren remis aufgegeben'.split()
    for g in d['gegner']:
        if g['id'] not in leute:
            fehler.append(f"Schach: {g['id']} kennt niemand")
        fehler += [f"Schach {g['id']}: {f} fehlt" for f in felder if not g.get(f)]
        if not 1 <= g['stufe'] <= 5 or not g['geschichten']:
            fehler.append(f"Schach {g['id']}: Stufe oder Geschichten")
    if set(d['lehre']) != set('bauer springer laeufer turm dame koenig'.split()):
        fehler.append('Schach: Die Lehre braucht alle sechs Figuren')

    return fehler + zweisprachig(d, 'Schach')


def pruefe_kanal(d, leute, kennungen):
    """Was der Magnet aus dem Kanal holt (`kanal.py`)."""
    zeichenbar = zeichnungen()
    funde = [f for s in d['sammlungen'] for f in s['funde']] + [d['kassette']['fund']]
    fehler = [f"Kanal: {i} doppelt" for i in {f['id'] for f in funde} if sum(f['id'] == i for f in funde) > 1 or i in kennungen]
    fehler += [f"Kanal: {f['was']} lässt sich nicht zeichnen" for f in [*funde, *d['schrott'], d['kassette']] if f['was'] not in zeichenbar]
    for f in funde:
        if 'besitzer' in f and f['besitzer'] not in leute:
            fehler.append(f"Kanal {f['id']}: {f['besitzer']} kennt niemand")
        fehler += [f"Kanal {f['id']}: {w} kennt niemand" for w in f.get('falsch', {}) if w not in leute]
    return fehler + zweisprachig(d, 'Kanal')


def pruefe_boule(d, leute):
    """Texte vom Bouleplatz (`boule.py`)."""
    felder = 'start sau gut schlecht lob trost schuss weg messen runde_ich runde_er gewonnen verloren aufgegeben'.split()
    fehler = [f"Boule: {g['id']} kennt niemand" for g in d['gegner'] if g['id'] not in leute]
    fehler += [f"Boule {g['id']}: {f} fehlt" for g in d['gegner'] for f in felder if not g.get(f)]
    fehler += [f"Boule {g['id']}: Stufe oder Geschichten" for g in d['gegner'] if not 1 <= g['stufe'] <= 5 or not g['geschichten']]
    fehler += [f"Boule {x['id']}: {x['von']} spielt nicht mit" for x in d['sets'][1:] if x['von'] not in {'karten', *(g['id'] for g in d['gegner'])}]
    fehler += [f"Boule {k['id']}: eine Lösung je Wurf" for k in d['kunst'] if len(k['loesung']) != k.get('wuerfe', 1)]
    return fehler + zweisprachig(d, 'Boule')


def zweisprachig(o, wo):
    """Jeder Text braucht beide Sprachen und die richtigen Zeichen."""
    if isinstance(o, str) and ' ' in o:
        t = o.split(' // ')
        return [f'{wo}: {o}'] if len(t) != 2 or not all(x.strip() for x in t) or any(z in o for z in '–—"') or "'" in o or '„' in t[-1] or '”' in t[0] else []
    if isinstance(o, (dict, list)):
        return [x for v in ([w for k, w in o.items() if k != 'look'] if isinstance(o, dict) else o) for x in zweisprachig(v, wo)]
    return []


def main():
    d = json.loads(json.dumps(sammle()))
    schach = json.loads(json.dumps(importlib.import_module('schach').SCHACH))
    gegenden_eintragen(d)
    kanal = json.loads(json.dumps(importlib.import_module('kanal').KANAL))
    boule = json.loads(json.dumps(importlib.import_module('boule').BOULE))
    leute = {m['id'] for m in d['leute']}
    fehler = pruefe(d) + pruefe_boule(boule, leute) + pruefe_schach(schach, leute) + pruefe_kanal(kanal, leute, {*d['sachen'], *(f['id'] for f in d['fundsachen'])})
    for f in fehler:
        print(f)
    if fehler:
        sys.exit(1)
    for i, pfad in enumerate([ZIEL / 'stadt.json', ZIEL / 'en/stadt.json']):
        pfad.parent.mkdir(parents=True, exist_ok=True)
        pfad.write_text(json.dumps(sprache(d, i), ensure_ascii=False, indent=1) + '\n')
        for name, was in (('schach', schach), ('kanal', kanal), ('boule', boule)):
            pfad.with_name(f'{name}.json').write_text(json.dumps(sprache(was, i), ensure_ascii=False, indent=1) + '\n')

    def worte(o):
        return len(o.split()) if isinstance(o, str) else sum(worte(v) for k, v in o.items() if k != 'look') if isinstance(o, dict) else sum(map(worte, o)) if isinstance(o, list) else 0
    de = sprache(d, 0)
    print(f"{len(d['leute'])} Leute, {sum(len(m['plausch']) for m in d['leute'])} Plaudereien, {len(d['gefallen'])} Gefallen mit {sum(len(g['schritte']) for g in d['gefallen'])} Schritten, "
          f"{len(d['motive'])} Motive, {len(d['fundsachen'])} Fundsachen, {len(d['dinge'])} Dinge, {len(d['vorfaelle'])} Vorfälle, {sum(bool(t['texte']) for t in d['tiere'])} Tiere, rund {worte(de)} Wörter Deutsch")


if __name__ == '__main__':
    main()
