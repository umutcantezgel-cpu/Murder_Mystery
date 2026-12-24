#!/usr/bin/env python3
"""Baut content/zeitung/blatt.json aus blatt.txt und den beiden Wortlisten und prüft dabei die Texte.

    python3 tool/zeitung/bauen.py
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).parent
WURZEL = HIER.parent.parent
TEILE = {'aufmacher': 2, 'festtag': 2, 'kurz': 1, 'anzeige': 1, 'wetter': 1, 'rat': 2, 'loesung': 2, 'bild': 2, 'detektei': 1}
# So lang darf der längste Teil einer Meldung sein, sonst sprengt sie ihre Spalte.
LAENGE = {'aufmacher': 330, 'festtag': 330, 'kurz': 175, 'anzeige': 130, 'wetter': 150, 'rat': 190, 'loesung': 90, 'bild': 170, 'detektei': 230}
VERBOTEN = re.compile(r'\b(wein|bier|schnaps|sekt|zigarett\w*|zigarre\w*|rauch\w*|blut\w*|droge\w*|wine|beer|whisky|cigar\w*|blood\w*)\b', re.I)

fehler = []


def gitter(wort):
    w = wort.upper()
    for a, b in (('Ä', 'AE'), ('Ö', 'OE'), ('Ü', 'UE'), ('ß', 'SS'), ('ẞ', 'SS')):
        w = w.replace(a, b)
    return w


def pruefe(text, wo):
    if re.search(r'\d', text):
        fehler.append(f'{wo}: Ziffer in „{text}“')
    if re.search(r'[–—]|\s-\s', text):
        fehler.append(f'{wo}: Gedankenstrich in „{text}“')
    if VERBOTEN.search(text):
        fehler.append(f'{wo}: passt nicht zum Ton: „{text}“')
    for satz in re.split(r'(?<=[.!?:])\s+', text):
        if len(satz.split()) > 25:
            fehler.append(f'{wo}: zu langer Satz: „{satz}“')


def bedingungen(text, kapitel):
    """Aus `monate=12,1 nach=siegel_*` wird das, was die Zeitung vergleicht."""
    aus = {}
    letzte = {}
    for k in kapitel:
        akte = k.rsplit('_', 1)[0]
        letzte[akte] = max(letzte.get(akte, k), k)
    for teil in text.split():
        name, wert = teil.split('=')
        if name in ('monate', 'woche'):
            aus[name] = [int(x) for x in wert.split(',')]
        elif name == 'tag':
            aus['tag'] = [int(x) for x in wert.split('.')]
        elif name == 'ab':
            aus['ab'] = int(wert)
        elif name == 'ding':
            aus['ding'] = wert
        elif name == 'nach':
            aus['nach'] = sorted(letzte.values()) if wert == 'alle' else [letzte[wert[:-2]] if wert.endswith('_*') else wert]
            for k in aus['nach']:
                if k not in kapitel:
                    fehler.append(f'Kapitel {k} gibt es nicht')
        else:
            fehler.append(f'unbekannte Bedingung {name}')
    return aus


def lies_blatt(kapitel):
    blatt, teil = {t: [] for t in TEILE}, None
    for nr, zeile in enumerate((HIER / 'blatt.txt').read_text('utf8').splitlines(), 1):
        zeile = zeile.strip()
        if not zeile or zeile.startswith('#'):
            continue
        if zeile.startswith('== '):
            teil = zeile[3:]
            continue
        wo, eintrag = f'blatt.txt:{nr}', {}
        if m := re.match(r'\[([^\]]+)\]\s*', zeile):
            eintrag.update(bedingungen(m[1], kapitel))
            zeile = zeile[m.end():]
        haelften = [h.strip() for h in zeile.split('||')]
        if len(haelften) != 2:
            fehler.append(f'{wo}: braucht genau ein ||')
            continue
        if teil == 'bild':
            motiv, haelften[0] = [x.strip() for x in haelften[0].split('|')]
            eintrag['motiv'] = motiv
        for sprache, h in zip(('de', 'en'), haelften):
            stuecke = [s.strip() for s in h.split('|')]
            if len(stuecke) != (1 if teil == 'bild' else TEILE[teil]):
                fehler.append(f'{wo}: {sprache} hat {len(stuecke)} Teile')
            for s in stuecke:
                pruefe(s, wo)
            if len(stuecke[-1]) > LAENGE[teil]:
                fehler.append(f'{wo}: {sprache} zu lang ({len(stuecke[-1])})')
            if teil == 'loesung' and not re.fullmatch('[A-Z]{3,12}', gitter(stuecke[0])):
                fehler.append(f'{wo}: Lösungswort {stuecke[0]}')
            eintrag[sprache] = stuecke if len(stuecke) > 1 else stuecke[0]
        blatt[teil].append(eintrag)
    return blatt


def lies_woerter(sprache):
    aus, da = [], set()
    for nr, zeile in enumerate((HIER / f'woerter_{sprache}.txt').read_text('utf8').splitlines(), 1):
        if not zeile.strip() or zeile.startswith('#'):
            continue
        wort, hinweis = [x.strip() for x in zeile.split('|')]
        wo, g = f'woerter_{sprache}.txt:{nr}', gitter(wort)
        if not re.fullmatch('[A-Z]{3,9}', g):
            fehler.append(f'{wo}: „{wort}“ passt nicht ins Gitter')
        if g in da:
            fehler.append(f'{wo}: „{wort}“ kommt zweimal vor')
        if len(hinweis) > 80:
            fehler.append(f'{wo}: Hinweis zu lang ({len(hinweis)})')
        if g in gitter(hinweis).split():
            fehler.append(f'{wo}: Der Hinweis verrät „{wort}“')
        pruefe(hinweis, wo)
        da.add(g)
        aus.append([wort, hinweis.replace("'", '’')])
    return aus


def main():
    kapitel = json.loads((WURZEL / 'content/ermittlung/index.json').read_text('utf8'))['kapitel']
    aus = {**lies_blatt(set(kapitel)), 'woerter': {s: lies_woerter(s) for s in ('de', 'en')}}
    if fehler:
        sys.exit('\n'.join(fehler))
    ziel = WURZEL / 'content/zeitung/blatt.json'
    ziel.parent.mkdir(exist_ok=True)
    ziel.write_text(json.dumps(aus, ensure_ascii=False, separators=(',', ':')) + '\n', 'utf8')
    print(ziel.relative_to(WURZEL), f'{ziel.stat().st_size // 1024} KB,', ', '.join(f'{len(v)} {k}' for k, v in aus.items() if k != 'woerter'), ', '.join(f"{len(v)} Wörter {k}" for k, v in aus['woerter'].items()))


if __name__ == '__main__':
    main()
