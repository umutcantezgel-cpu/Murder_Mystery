#!/usr/bin/env python3
"""Baut content/buero/*.json aus den Textdateien in tool/buero/.

    python3 tool/buero/bauen.py

moebel.txt   der Katalog, eine Zeile je Möbel
haus.txt     was in der Detektei schon steht und wohin es führt
besuche.txt  wer im Haus wohnt, wer klopft, wer sich etwas wünscht
himmel.txt   was das Fernrohr zeigt

Der Aufbau steht jeweils im Kopf der Datei. Neue Gesichter: gesichter_test.dart.
"""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
WURZEL = HIER.parent.parent
ZIEL = WURZEL / 'content/buero'
KERN = WURZEL / 'packages/mordakte_core/lib/src/scenario'
GRUPPEN = ['andenken', 'sitzen', 'tische', 'schraenke', 'licht', 'gruen', 'boden', 'klang', 'kurios', 'hof', 'haus']
fehler = []
# Alles, was nach einem Kapitel bleibt: Entscheidungen (g_…) und mitgenommene Fakten.
_index = json.loads((WURZEL / 'content/ermittlung/index.json').read_text())
MERKER = {*_index['folgen'], *_index['bleibende'], *_index.get('merker', [])}


def paar(text, wo):
    teile = [t.strip() for t in text.split(' // ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: deutsch // englisch erwartet, da steht „{text}“')
        return [teile[0], teile[0]]
    if '—' in text or '–' in text:
        fehler.append(f'{wo}: kein Gedankenstrich')
    return teile


KLAENGE = {re.sub(r'\d+$', '', p.stem) for p in (WURZEL / 'assets/klang').glob('*.ogg')} | {'taste_rohr', 'klavier', 'spieluhr'}


def klang(name, wo):
    if name not in KLAENGE:
        fehler.append(f'{wo}: Klang „{name}“ gibt es nicht')
    return name


def moebel():
    arten = set(re.findall(r"^\s+'(\w+)': PropSpec", (KERN / 'catalog.dart').read_text(), re.M))
    gestalten = set(re.findall(r"'(\w+)':", (KERN / 'gestalt.dart').read_text()))
    reihen, aus = {}, []
    for nr, zeile in enumerate((HIER / 'moebel.txt').read_text().splitlines(), 1):
        zeile = zeile.strip()
        if not zeile or zeile.startswith('#'):
            continue
        if zeile.startswith('@'):
            name, *farben = zeile[1:].split()
            reihen[name] = farben
            continue
        wo = f'moebel.txt:{nr}'
        teile = [t.strip() for t in zeile.split(' | ')]
        if len(teile) != 8:
            fehler.append(f'{wo}: 8 Felder erwartet, {len(teile)} gefunden')
            continue
        kennung, gruppe, art, preis, farben, merkmale, name, text = teile
        art, _, gestalt = art.partition(':')
        if art not in arten:
            fehler.append(f'{wo}: Art „{art}“ gibt es nicht')
        if gestalt and gestalt not in gestalten:
            fehler.append(f'{wo}: Gestalt „{gestalt}“ gibt es nicht')
        m = {'id': kennung, 'gruppe': gruppe, 'art': art, 'preis': int(preis), 'name': paar(name, wo), 'text': paar(text, wo)}
        if gestalt:
            m['gestalt'] = gestalt
        if farben != '-':
            m['farben'] = reihen.get(farben) or farben.split()
        for k in [] if merkmale == '-' else merkmale.split():
            schluessel, _, wert = k.partition('=')
            if re.fullmatch(r'x\d+', k):
                m['anzahl'] = int(k[1:])
            elif k in ('hof', 'beide'):
                m['wo'] = k
            elif schluessel in ('nach', 'tut', 'klang') and wert:
                m[schluessel] = klang(wert, wo) if schluessel == 'klang' else wert
                if schluessel == 'nach' and not list((WURZEL / 'content/ermittlung').rglob(f'{wert.rsplit("_", 1)[1]}.json')):
                    fehler.append(f'{wo}: Kapitel „{wert}“ gibt es nicht')
            else:
                fehler.append(f'{wo}: Merkmal „{k}“ kenne ich nicht')
        aus.append(m)
    doppelt = {m['id'] for m in aus if sum(n['id'] == m['id'] for n in aus) > 1}
    if doppelt:
        fehler.append(f'moebel.txt: doppelt {sorted(doppelt)}')
    return aus, reihen


def haus(reihen):
    """Was schon da ist: wohin es führt, ob es sich verrücken lässt."""
    da = {e['id'] for e in json.loads((WURZEL / 'content/ermittlung/orte/detektei/raeume.json').read_text())['einrichtung']}
    aus = {}
    for nr, zeile in enumerate((HIER / 'haus.txt').read_text().splitlines(), 1):
        if not zeile.strip() or zeile.startswith('#'):
            continue
        wo = f'haus.txt:{nr}'
        kennung, tut, merkmale, text = (t.strip() for t in zeile.split(' | '))
        m = {'text': paar(text, wo)}
        if tut != '-':
            m['tut'] = tut
        for k in [] if merkmale == '-' else merkmale.split():
            if k == 'fest':
                m['fest'] = True
            elif k.startswith('klang='):
                m['klang'] = klang(k[6:], wo)
            elif k.startswith('farben=') and k[7:] in reihen:
                m['farben'] = reihen[k[7:]]
            else:
                fehler.append(f'{wo}: Merkmal „{k}“ kenne ich nicht')
        aus[kennung] = m
    if fehlt := da - aus.keys():
        fehler.append(f'haus.txt: es fehlen {sorted(fehlt)}')
    return aus


def wo_ist(kapitel):
    akte, nr = kapitel.rsplit('_', 1)
    return (WURZEL / 'content/ermittlung' / akte / f'{nr}.json').exists()


def bedingungen(text, wo, kennungen):
    """`nach:gewoelbe_09 !steht:jukebox` und so weiter, siehe `Bueroleben.gilt`."""
    aus = [] if text in ('', '-') else text.split()
    for b in (x.lstrip('!') for a in aus for x in a.split('|')):
        art, _, was = b.partition(':')
        gut = {
            'nach': lambda: wo_ist(was),
            'steht': lambda: was in kennungen,
            'm': lambda: was in MERKER,
            'war': lambda: True,
            'zeit': lambda: was in ('tag', 'abend', 'nacht'),
            'monat': lambda: was.isdigit() and 1 <= int(was) <= 12,
            'wetter': lambda: was in ('snow', 'rain', 'none'),
            'offen': lambda: was in ('tagesfall', 'post', 'radio'),
        }.get(art, lambda: False)()
        if not gut:
            fehler.append(f'{wo}: Bedingung „{b}“ stimmt nicht')
    return aus


def besuche(kennungen):
    """Liest besuche.txt: wer im Haus wohnt, wer kommt, wer sich etwas wünscht."""
    gesichter = json.loads((HIER / 'gesichter.json').read_text())
    leute, alle, wuensche = {}, [], []
    ziel = None  # die Liste, in die der nächste Satz gehört
    besuch = None

    def satz(zeile, wo):
        wer, _, text = zeile.partition(': ')
        wer = wer.strip()
        if wer not in ('-', 'du') and wer not in leute:
            fehler.append(f'{wo}: wer ist „{wer}“?')
        return [None if wer == '-' else wer, *paar(text, wo)]

    for nr, zeile in enumerate((HIER / 'besuche.txt').read_text().splitlines(), 1):
        wo = f'besuche.txt:{nr}'
        if not zeile.strip() or zeile.startswith('#'):
            continue
        kopf, _, rest = zeile.partition(' ')
        teile = [t.strip() for t in rest.split(' | ')]
        if kopf == '@wer':
            kennung, _, name, *mehr = teile
            p = leute[kennung] = {'name': paar(name, wo), 'look': gesichter.get(kennung)}
            if p['look'] is None:
                fehler.append(f'{wo}: kein Gesicht, erst gesichter_test.dart laufen lassen')
            if mehr:
                p['plaetze'] = mehr[0].split()
                if fremd := set(p['plaetze']) - kennungen:
                    fehler.append(f'{wo}: kein solches Möbel {sorted(fremd)}')
                p['wenn'] = bedingungen(mehr[1] if len(mehr) > 1 else '', wo, kennungen)
                p['alltag'] = []
        elif kopf == '@alltag':
            wer, wenn = (teile + [''])[:2]
            ziel = []
            leute[wer]['alltag'].append({'wenn': bedingungen(wenn, wo, kennungen), 'saetze': ziel})
        elif kopf == '@besuch':
            kennung, wer, wenn, platz, titel = teile
            ziel = []
            besuch = {'id': kennung, 'wer': wer.split(), 'wenn': bedingungen(wenn, wo, kennungen), 'titel': paar(titel, wo), 'saetze': ziel, 'antworten': [], 'eintrag': []}
            if platz != '-':
                besuch['platz'] = platz
                if platz not in kennungen:
                    fehler.append(f'{wo}: kein solches Möbel „{platz}“')
            for w in besuch['wer']:
                if w not in leute:
                    fehler.append(f'{wo}: wer ist „{w}“?')
            alle.append(besuch)
        elif kopf == '?':
            ziel = []
            besuch['antworten'].append({'text': paar(rest, wo), 'saetze': ziel})
        elif kopf == '=':
            besuch['eintrag'].append(paar(rest, wo))
        elif kopf == '@wunsch':
            kennung, wer, wenn, dinge, *mehr = teile
            w = {'id': kennung, 'wer': wer, 'wenn': bedingungen(wenn, wo, kennungen), 'dinge': dinge.split()}
            for k in (mehr[0].split() if mehr else []):
                a, _, b = k.partition('=')
                w[a] = b.split(',') if a == 'bei' else int(b) if a in ('weit', 'zahl') else b
            gruppen = {'@' + g for g in GRUPPEN}
            if fremd := {*w['dinge'], *w.get('bei', [])} - kennungen - gruppen:
                fehler.append(f'{wo}: kein solches Möbel {sorted(fremd)}')
            wuensche.append(w)
        elif kopf in ('bitte', 'dank'):
            wuensche[-1][kopf] = paar(rest, wo)
        else:
            ziel.append(satz(zeile, wo))
    for b in alle:
        if len(b['eintrag']) not in (1, len(b['antworten'])):
            fehler.append(f"Besuch {b['id']}: eine Zeile fürs Gästebuch oder je Antwort eine")
        if not b['saetze']:
            fehler.append(f"Besuch {b['id']}: niemand sagt etwas")
    namen = [b['id'] for b in alle] + [w['id'] for w in wuensche]
    for d in {n for n in namen if namen.count(n) > 1}:
        fehler.append(f'besuche.txt: „{d}“ gibt es zweimal')
    kenner = {b['id']: len(b['antworten']) for b in alle}
    for x in [w for b in alle for w in b['wenn']] + [w for p in leute.values() for a in p.get('alltag', []) for w in a['wenn']]:
        for t in (y.lstrip('!') for y in x.split('|')):
            if t.startswith('war:'):
                _, name, *antwort = t.split(':')
                if name not in kenner or antwort and int(antwort[0]) >= kenner[name]:
                    fehler.append(f'besuche.txt: „{t}“ gibt es nicht')
    return {'leute': leute, 'besuche': alle, 'wuensche': wuensche}


def himmel():
    aus, bilder = {}, []
    for nr, zeile in enumerate((HIER / 'himmel.txt').read_text().splitlines(), 1):
        if not zeile.strip() or zeile.startswith('#'):
            continue
        wo = f'himmel.txt:{nr}'
        art, *rest = (t.strip() for t in zeile.split(' | '))
        if art in ('titel', 'auftrag', 'ende'):
            aus[art] = paar(rest[0], wo)
        elif art in ('wagen', 'kassiopeia', 'schwan', 'leier', 'kepheus', 'kleiner_wagen'):
            bilder.append({'bild': art, 'name': paar(rest[0], wo), 'text': paar(rest[1], wo)})
        else:
            fehler.append(f'{wo}: Sternbild „{art}“ gibt es nicht')
    return {**aus, 'bilder': bilder}


def schreibe(name, daten):
    ZIEL.mkdir(parents=True, exist_ok=True)
    (ZIEL / name).write_text(json.dumps(daten, ensure_ascii=False, separators=(',', ':')) + '\n')
    print(f'{name}: {len(daten)}')


if __name__ == '__main__':
    m, reihen = moebel()
    h = haus(reihen)
    if beide := {x['id'] for x in m} & h.keys():
        fehler.append(f'Kennung steht im Haus und im Laden: {sorted(beide)}')
    b = besuche({x['id'] for x in m} | h.keys())
    hi = himmel()
    if fehler:
        sys.exit('\n'.join(fehler))
    schreibe('moebel.json', {'haus': h, 'laden': m})
    schreibe('besuche.json', b)
    schreibe('himmel.json', hi)
    print(', '.join(f'{len(v)} {k}' for k, v in b.items()))
