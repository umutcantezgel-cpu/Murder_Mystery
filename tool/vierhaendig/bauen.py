#!/usr/bin/env python3
"""Baut content/vierhaendig/vorrat.json aus texte/*.txt und prüft sie.

Die Listen der freien Möbel und der Leute je Kapitel legt `flutter test --no-pub tool/vierhaendig/plaetze_test.dart`
nach build/vierhaendig/. Fehlt eine, wird nur der Text geprüft.
"""
import collections, json, re, sys
from pathlib import Path

hier = Path(__file__).parent
wurzel = hier.parent.parent
ARTEN = ['lampe', 'klopfen', 'schmiere', 'tragen', 'schluessel', 'plan', 'foto', 'safe', 'seil']
fehler = []


def paar(text, wo):
    teile = [t.strip() for t in text.split(' | ')]
    if len(teile) != 2 or not all(teile):
        fehler.append(f'{wo}: braucht Deutsch | Englisch: {text[:70]}')
        return [text, text]
    for t in teile:
        if re.search(r'[\d()\[\]]', t):
            fehler.append(f'{wo}: Ziffer oder Klammer in „{t[:60]}“')
        if re.search(r'[–—]| - ', t):
            fehler.append(f'{wo}: Gedankenstrich in „{t[:60]}“')
        if "'" in t or '"' in t:
            fehler.append(f'{wo}: gerade Anführungszeichen in „{t[:60]}“')
        glatt = re.sub(r'\b(Mr|Mrs|Dr|Miss)\.', r'\1', t)
        for satz in re.split(r'(?<=[.!?])[“”"]?\s+', glatt):
            if len(satz.split()) > 25:
                fehler.append(f'{wo}: {len(satz.split())} Wörter: „{satz[:80]}“')
    return teile


def plaetze():
    aus = {}
    for datei in (wurzel / 'build/vierhaendig').glob('*.txt'):
        kapitel = None
        for z in datei.read_text(encoding='utf-8').splitlines():
            if z.startswith('== '):
                kapitel = z[3:].split(':')[0]
                aus[kapitel] = (set(), set())
            elif z.startswith('   Leute:'):
                aus[kapitel][0].update(p.split('@')[0] for p in z[10:].split(', ') if p.strip())
            elif z.startswith('   Stellen:') or kapitel is None:
                pass
            else:
                aus[kapitel][1].update(re.findall(r'(?:: |, )([a-z0-9_]+)=', z))
    return aus


frei = plaetze()
stellen = {}
for datei in sorted((hier / 'texte').glob('*.txt')):
    s = None
    for z in datei.read_text(encoding='utf-8').splitlines():
        z = z.strip()
        if not z or z.startswith('#'):
            continue
        if z.startswith('['):
            kapitel, ding, auftrag, hilft = [t.strip() for t in z[1:-1].split('|')]
            art, stufe = auftrag.split()
            if kapitel in stellen:
                fehler.append(f'{kapitel}: steht doppelt da')
            if art not in ARTEN or int(stufe) not in (0, 1, 2):
                fehler.append(f'{kapitel}: Aufgabe „{auftrag}“ gibt es nicht')
            if kapitel in frei:
                leute, dinge = frei[kapitel]
                if ding not in dinge:
                    fehler.append(f'{kapitel}: „{ding}“ ist kein freies Möbel')
                if leute and hilft not in leute:  # auf die Tannenhöhe kommen alle erst mit der Gondel
                    fehler.append(f'{kapitel}: „{hilft}“ ist nicht dabei')
            elif frei:
                fehler.append(f'{kapitel}: Kapitel ohne Liste')
            s = stellen[kapitel] = dict(ding=ding, art=art, stufe=int(stufe), hilft=hilft, name=None, anlass=None, rand=[], antworten=[])
            continue
        was, wert = z.split(':', 1)
        if was in ('name', 'anlass'):
            s[was] = paar(wert, kapitel)
        elif was in ('L', 'M', 'S'):
            s['rand'].append([was, *paar(wert, kapitel)])
        elif was == '?':
            de, en = [t.strip() for t in wert.split(' | ')] if wert.count(' | ') == 1 else ('', '')
            if ' > ' not in de or ' > ' not in en:
                fehler.append(f'{kapitel}: Antwort braucht Text > Reaktion | text > reaction: {wert[:60]}')
                continue
            (td, dd), (te, de2) = de.split(' > '), en.split(' > ')
            s['antworten'].append(dict(text=paar(f'{td} | {te}', kapitel), dann=paar(f'{dd} | {de2}', kapitel)))
        else:
            fehler.append(f'{kapitel}: Zeile verstehe ich nicht: {z[:60]}')

je_akte = collections.defaultdict(collections.Counter)
for k, s in stellen.items():
    je_akte[k.rsplit('_', 1)[0]][s['art']] += 1
    if not s['name'] or not s['anlass'] or not s['rand']:
        fehler.append(f'{k}: Name, Anlass oder Rand fehlt')
    if len(s['antworten']) not in (0, 3):
        fehler.append(f'{k}: {len(s["antworten"])} Antworten statt drei')
for akte, arten in je_akte.items():
    if max(arten.values()) - min(arten.get(a, 0) for a in ARTEN) > 1:
        fehler.append(f'{akte}: Aufgaben ungleich verteilt: {dict(arten)}')

reihe = list(json.loads((wurzel / 'content/ermittlung/index.json').read_text(encoding='utf-8'))['uebersicht'])
fehlt = [k for k in reihe if k not in stellen]
if fehlt and '--teil' not in sys.argv:
    fehler.append(f'{len(fehlt)} Kapitel ohne Stelle: {", ".join(fehlt[:6])} …')
for k in stellen:
    if k not in reihe:
        fehler.append(f'{k}: gibt es nicht')

if fehler:
    print('\n'.join(fehler))
if fehler and '--trotzdem' not in sys.argv:
    sys.exit(f'{len(fehler)} Fehler')
(wurzel / 'content/vierhaendig/vorrat.json').write_text(json.dumps({k: stellen[k] for k in reihe if k in stellen}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
print(f'{len(stellen)} Stellen, es fehlen {len(fehlt)}')
