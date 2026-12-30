#!/usr/bin/env python3
"""Prüft die Texte der Elstern und schreibt content/elstern/vorrat.json.

Die Schreibweise steht oben in jeder Datei und in docs/ELSTERN.md. Jeder Text steht als Paar [deutsch, englisch] darin.
"""
import itertools
import json
import pathlib
import re
import sys

from karte import ort

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / 'content/elstern/vorrat.json'
ORTE = 'cafe markt museum hafen laden theater park turm amt'.split()
MERKMALE = {
    'haar': 'schwarz rot blond grau'.split(),
    'kopf': 'bar melone baske schieber'.split(),
    'merkmal': 'brille rschal gschal pflaster'.split(),
    'gepaeck': 'kaefig geige hutsch schirm'.split(),
    'marotte': 'pfeift treppen strickt tauben'.split(),
    'proviant': 'lakritz gurken minze kaese'.split(),
}
WIRKUNG = 'nichts spaeter frueher merkmal ziel'.split()
fehler = []


def pruefe(t, wo):
    if re.search(r'\d', t):
        fehler.append(f'{wo}: Ziffer in {t!r}')
    if re.search(r'[–—]| - ', t):
        fehler.append(f'{wo}: Gedankenstrich in {t!r}')
    for satz in re.split(r'(?<=[.!?:])\s', t):
        if len(satz.split()) > 25:
            fehler.append(f'{wo}: {len(satz.split())} Wörter in {satz!r}')


def paar(de, en, wo):
    de, en = de.strip(), en.strip()
    if not de or not en:
        fehler.append(f'{wo}: Deutsch oder Englisch fehlt')
    pruefe(de, wo)
    pruefe(en, wo)
    return [de, en]


def geteilt(z, wo):
    t = z.split('||')
    if len(t) != 2:
        fehler.append(f'{wo}: ein || erwartet in {z!r}')
        return ['', '']
    return paar(*t, wo)


def bloecke(name):
    """Alles ab `== Kopf` bis zum nächsten, als (Ort, Kopf, Zeilen)."""
    kopf, zeilen, wo = None, [], ''
    for nr, roh in enumerate((HIER / name).read_text(encoding='utf8').splitlines(), 1):
        z = roh.strip()
        if not z or z == '#' or z.startswith('# '):
            continue
        if z.startswith('== '):
            if kopf is not None:
                yield wo, kopf, zeilen
            kopf, zeilen, wo = [t.strip() for t in z[3:].split('|')], [], f'{name}:{nr}'
        else:
            zeilen.append(z)
    yield wo, kopf, zeilen


def staedte():
    aus = {}
    for wo, kopf, zeilen in itertools.chain(bloecke('staedte_1.txt'), bloecke('staedte_2.txt')):
        kennung, de, en, lage, danke, bild = kopf
        x, y = ort(*(float(z) for z in lage.split()))
        orte, beute, fakten, rest = [], None, [], iter(zeilen)
        for z in rest:
            if z.startswith('ort '):
                art, d, e = [t.strip() for t in z[4:].split('|')]
                if art not in ORTE:
                    fehler.append(f'{wo}: Ort {art!r} gibt es nicht')
                orte.append({'art': art, 'name': paar(d, e, wo)})
            elif z.startswith('beute '):
                was, d, e = [t.strip() for t in z[6:].split('|')]
                beute = {'was': was, 'name': paar(d, e, wo), 'text': paar(next(rest), next(rest), wo)}
            elif z == '+':
                fakten.append({'buch': paar(next(rest), next(rest), wo), 'satz': paar(next(rest), next(rest), wo)})
            else:
                fehler.append(f'{wo}: verstehe ich nicht: {z!r}')
        if len(orte) != 3 or len(fakten) != 5 or beute is None:
            fehler.append(f'{wo}: {kennung} braucht drei Orte, eine Beute und fünf Merkmale')
        if len({o['art'] for o in orte}) != 3:
            fehler.append(f'{wo}: {kennung} hat zweimal dieselbe Art Ort')
        aus[kennung] = {'name': [de, en], 'x': round(x), 'y': round(y), 'danke': danke, 'bild': bild.split(), 'orte': orte, 'beute': beute, 'fakten': fakten}
    return aus


def strecken(bekannt):
    aus = []
    for z in (HIER / 'strecken.txt').read_text(encoding='utf8').splitlines():
        if not z.strip() or z.startswith('#'):
            continue
        a, b, *art = z.split()
        if a not in bekannt or b not in bekannt:
            fehler.append(f'strecken.txt: {z}')
            continue
        aus.append([a, b] + art)
    grad = {s: sum(s in e[:2] for e in aus) for s in bekannt}
    for s, n in grad.items():
        if not 2 <= n <= 8:
            fehler.append(f'strecken.txt: {s} hat {n} Verbindungen')
    return aus


def bande():
    aus = []
    for wo, (de, en, geschlecht, zeichen), z in bloecke('bande.txt'):
        werte = zeichen.split()
        for art, w in zip(MERKMALE, werte, strict=True):
            if w not in MERKMALE[art]:
                fehler.append(f'{wo}: {art} {w!r} gibt es nicht')
        for anderer in aus:
            if sum(a != b for a, b in zip(werte, anderer['zeichen'])) < 4:
                fehler.append(f"{wo}: {de} sieht {anderer['name'][0]} zu ähnlich")
        aus.append({'name': [de, en], 'w': geschlecht == 'w', 'zeichen': werte, 'karte': paar(z[0], z[1], wo), 'gestaendnis': paar(z[2], z[3], wo)})
    return aus


def geschichte():
    return [{'titel': paar(*kopf, wo), 'absaetze': [paar(z[i], z[i + 1], wo) for i in range(0, len(z), 2)]} for wo, kopf, z in bloecke('geschichte.txt')]


def reden():
    aus, name = {}, None
    for nr, roh in enumerate((HIER / 'reden.txt').read_text(encoding='utf8').splitlines(), 1):
        z, wo = roh.strip(), f'reden.txt:{nr}'
        if not z or z.startswith('# '):
            continue
        if z[0] == '[':
            name = z[1:-1]
            aus[name] = []
        elif name.startswith('leute '):
            vorn, de, en = [*z.split('||')[:1], *z.split('||')[1:]]
            wd, md, we, me = [t.strip() for t in vorn.split('|')]
            aus[name].append({'w': [wd, we], 'm': [md, me], 'gruss': paar(de, en, wo)})
        elif name == 'sachen':
            vorn, de, en = z.split('||')
            kennung, d, e = [t.strip() for t in vorn.split('|')]
            aus[name].append({'id': kennung, 'name': [d, e], 'text': paar(de, en, wo)})
        else:
            aus[name].append(geteilt(z, wo))
    for art, werte in MERKMALE.items():
        for w in werte:
            if len(aus.get(f'{art} {w}', [])) != 3:
                fehler.append(f'reden.txt: [{art} {w}] braucht drei Sätze')
    for o in [*ORTE, 'bahnhof']:
        if f'leute {o}' not in aus:
            fehler.append(f'reden.txt: [leute {o}] fehlt')
    return aus


def abteil(sachen):
    aus = []
    for wo, (art, de, en), z in bloecke('abteil.txt'):
        if art not in ('zug', 'nacht', 'schiff', 'ueberall'):
            fehler.append(f'{wo}: {art!r} gibt es nicht')
        wahl = []
        for i in range(2, len(z), 3):
            d, e, wirkung = [t.strip() for t in z[i][2:].split('|')]
            if wirkung not in WIRKUNG and wirkung not in sachen:
                fehler.append(f'{wo}: Wirkung {wirkung!r} gibt es nicht')
            wahl.append({'name': paar(d, e, wo), 'wirkung': wirkung, 'text': paar(z[i + 1], z[i + 2], wo)})
        if len(wahl) < 2:
            fehler.append(f'{wo}: braucht zwei Möglichkeiten')
        aus.append({'wo': art, 'titel': paar(de, en, wo), 'text': paar(z[0], z[1], wo), 'wahl': wahl})
    return aus


def main():
    st = staedte()
    r = reden()
    alles = {
        'staedte': st,
        'strecken': strecken(st),
        'bande': bande(),
        'reden': r,
        'abteil': abteil({s['id'] for s in r['sachen']}),
        'geschichte': geschichte(),
    }
    if fehler:
        print('\n'.join(fehler))
        sys.exit(1)
    ZIEL.write_text(json.dumps(alles, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf8')
    print(len(st), 'Städte,', len(alles['strecken']), 'Strecken,', len(alles['bande']), 'Elstern,', len(alles['abteil']), 'Begegnungen,', ZIEL.stat().st_size // 1024, 'KB')


if __name__ == '__main__':
    main()
