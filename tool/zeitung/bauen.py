#!/usr/bin/env python3
"""Baut content/zeitung/blatt.json aus blatt.txt und den beiden Wortlisten, krimi.json aus krimi.txt,
roman.json und roman2.json aus roman.txt und roman2.txt, und prüft die Texte.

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


TAGE = ('mo', 'di', 'mi', 'do', 'fr', 'sa', 'so')
MANTEL = {'dunkel': '#2f3340', 'mittel': '#6d6a66', 'hell': '#b9ad98'}
HAUT = {'1': '#f0cfb4', '2': '#e0b08c', '3': '#c68f66', '4': '#9a6540', '5': '#6b432b'}
HAAR = {'schwarz': '#1c1815', 'braun': '#4d3322', 'blond': '#c9a15c', 'grau': '#8d8a88', 'weiss': '#e4e0da', 'rot': '#a04a24'}


def aussehen(text, wo):
    """`w dunkel 2 grau hut=bun, Brille` wird ein LookDef."""
    kurz, _, merkmal = text.partition(',')
    g, mantel, haut, haar, *rest = kurz.split()
    if g not in 'wm' or mantel not in MANTEL or haut not in HAUT or haar not in HAAR:
        fehler.append(f'{wo}: Aussehen „{text}“')
        return {}
    look = {'gender': g, 'coat': MANTEL[mantel], 'skin': HAUT[haut], 'hair': HAAR[haar], 'clothing': '', 'feature': merkmal.strip()}
    if g == 'w':
        look['outfit'] = 'dress'
    for teil in rest:
        name, wert = teil.split('=')
        look[{'hut': 'hat', 'statur': 'build'}[name]] = wert
    return look


def lies_krimis():
    aus = []

    def zwei(text, wo, teile=1, laenge=400):
        haelften = [[s.strip() for s in h.split('|')] for h in text.split('||')]
        if len(haelften) != 2 or any(len(h) != teile for h in haelften):
            fehler.append(f'{wo}: braucht zwei Sprachen mit je {teile} Teilen')
            return [''] * teile, [''] * teile
        for h in haelften:
            for s in h:
                pruefe(s, wo)
                if len(s) > laenge:
                    fehler.append(f'{wo}: zu lang ({len(s)}, höchstens {laenge})')
        return haelften

    for nr, zeile in enumerate((HIER / 'krimi.txt').read_text('utf8').splitlines(), 1):
        zeile, wo = zeile.strip(), f'krimi.txt:{nr}'
        if not zeile or zeile.startswith('#'):
            continue
        if zeile.startswith('= '):
            zeile, krimi = zeile[2:], {'wer': [], 'teile': []}
            if m := re.match(r'\[tag=(\d+)\.(\d+)\]\s*', zeile):
                krimi['tag'] = [int(m[1]), int(m[2])]
                zeile = zeile[m.end():]
            (de,), (en,) = zwei(zeile, wo, laenge=40)
            krimi['titel'] = {'de': de, 'en': en}
            aus.append(krimi)
            continue
        art, _, rest = zeile.partition(': ')
        m = re.fullmatch(r'(\w+)(?: \[(frei|wars)=([\d,]+)\])?', art)
        zahlen = [int(x) for x in m[3].split(',')] if m and m[3] else []
        if art == 'frage':
            (de,), (en,) = zwei(rest, wo, laenge=60)
            krimi['frage'] = {'de': de, 'en': en}
        elif art == 'wer':
            text, _, look = rest.rstrip('>').rpartition('<')
            (nd, sd), (ne, se) = zwei(text, wo, 2, 95)
            krimi['wer'].append({'look': aussehen(look, wo), 'de': [nd, sd], 'en': [ne, se]})
        elif m and m[1] in TAGE:
            if TAGE.index(m[1]) != len(krimi['teile']):
                fehler.append(f'{wo}: {m[1]} steht an der falschen Stelle')
            (de,), (en,) = zwei(rest, wo, laenge=560)
            krimi['teile'].append({'de': de, 'en': en, **({'frei': zahlen} if m[2] == 'frei' else {})})
            if m[2] == 'wars':
                krimi['wars'] = zahlen[0]
        else:
            fehler.append(f'{wo}: „{art}“ kenne ich nicht')
    for k in aus:
        name = k['titel']['de']
        if len(k['wer']) != 5 or len(k['teile']) != 7:
            fehler.append(f'{name}: {len(k["wer"])} Verdächtige, {len(k["teile"])} Teile')
        frei = [n for t in k['teile'] for n in t.get('frei', [])]
        if sorted([*frei, k.get('wars')]) != [1, 2, 3, 4, 5]:
            fehler.append(f'{name}: Am Ende bleibt nicht genau eine Person übrig (entlastet {frei}, war es {k.get("wars")})')
    return aus


def lies_roman(datei):
    """Ein Fortsetzungsroman. Prüft auch, dass jeder Brief eine Folge hat und kein Wort vorkommt, bevor es gewählt ist."""
    roman = {'leser': {}, 'dank': {}, 'vergessen': {}, 'worte': {}, 'schluss': {}, 'teile': []}
    teile, gewaehlt = roman['teile'], {}
    for nr, zeile in enumerate((HIER / f'{datei}.txt').read_text('utf8').splitlines(), 1):
        zeile, wo = zeile.strip(), f'{datei}.txt:{nr}'
        if not zeile or zeile.startswith('#'):
            continue
        haelften = [h.strip() for h in zeile.split('||')]
        if len(haelften) != 2:
            fehler.append(f'{wo}: braucht genau ein ||')
            continue
        links, en = haelften
        if m := re.match(r'(==?|>\S*|\w+(?: \w+)?(?: <[^>]*>)?:) ?', links):
            art, de = m[1].rstrip(':'), links[m.end():]
        else:
            fehler.append(f'{wo}: Anfang unverständlich')
            continue
        for s in (de, en):
            pruefe(re.sub(r'[\[\]{}]|\.\d', '', s) if art[0] == '>' else s.replace('/', '. ').replace('+', '. '), wo)
        if art == '=':
            roman['titel'] = {'de': de, 'en': en}
        elif art in ('von', 'vorwort'):
            roman[art] = {'de': de, 'en': en}
        elif art == '==':
            teile.append({'titel': {'de': de, 'en': en}, 'notiz': {}, 'absaetze': [], 'brief': {}})
        elif art[0] == '>':
            wenn, bedingung = art[1:], {}
            if wenn in roman['leser']:
                bedingung = {'brief': wenn}
            elif m := re.fullmatch(r'schluss=(\w+)', wenn):
                bedingung = {'schluss': m[1]}
            elif m := re.fullmatch(r'(\w+)=([123])', wenn):
                bedingung = {'wort': m[1], 'ist': int(m[2]) - 1}
            elif wenn:
                fehler.append(f'{wo}: Bedingung „{wenn}“')
            luecke = re.findall(r'\[(\w+)\]', de)
            if luecke != re.findall(r'\[(\w+)\]', en) or len(luecke) > 1 or (luecke and wenn):
                fehler.append(f'{wo}: Lücken {luecke}')
            for sprache, s in (('de', de), ('en', en)):
                if len(s) > 330:
                    fehler.append(f'{wo}: {sprache} zu lang ({len(s)})')
                for name, form in re.findall(r'\{(\w+)(?:\.(\d))?\}', s):
                    if name not in gewaehlt or gewaehlt[name] == len(teile):
                        fehler.append(f'{wo}: „{name}“ ist hier noch nicht gewählt')
                    elif int(form or 1) > min(len(w) for w in roman['worte'][name][sprache]):
                        fehler.append(f'{wo}: „{name}“ hat keine Form {form}')
            for name in luecke:
                if name in gewaehlt or name not in roman['worte']:
                    fehler.append(f'{wo}: Lücke „{name}“')
                gewaehlt[name] = len(teile)
            teile[-1]['absaetze'].append({**bedingung, 'de': de, 'en': en})
        else:
            art, _, wer = art.partition(' ')
            if art == 'leser':
                wer, _, look = wer.partition(' ')
                roman['leser'][wer] = {'look': aussehen(look.strip('<>'), wo), 'de': [x.strip() for x in de.split('|')], 'en': [x.strip() for x in en.split('|')]}
            elif art in ('dank', 'vergessen'):
                roman[art].setdefault(wer, []).append({'de': de, 'en': en})
            elif art == 'wort':
                roman['worte'][wer] = {s: [[f.strip() for f in w.split('/')] for w in t.split('+')] for s, t in (('de', de), ('en', en))}
                if any(len(w) != 3 for w in roman['worte'][wer].values()):
                    fehler.append(f'{wo}: braucht drei Wörter')
            elif art == 'schluss':
                roman['schluss'][wer] = {'de': de, 'en': en}
            elif art in ('notiz', 'brief'):
                teile[-1][art][wer] = {'de': de, 'en': en}
            else:
                fehler.append(f'{wo}: „{art}“ kenne ich nicht')
    leser = sorted(roman['leser'])
    for i, t in enumerate(teile):
        name = f'{datei}, Teil {i + 1}'
        if i and (sorted(t['notiz']) != leser or {a.get('brief') for a in t['absaetze']} - {None} != set(leser)):
            fehler.append(f'{name}: Nicht jeder Brief hat eine Folge')
        if sorted(t['brief']) != ([] if i == len(teile) - 1 else leser):
            fehler.append(f'{name}: Briefe von {sorted(t["brief"])}')
    if {a.get('schluss') for a in teile[-1]['absaetze']} - {None} != set(roman['schluss']) or set(gewaehlt) != set(roman['worte']):
        fehler.append(f'{datei}: Ein Schluss oder ein Wort fehlt')
    return roman


def schreibe(name, inhalt):
    ziel = WURZEL / 'content/zeitung' / name
    ziel.parent.mkdir(exist_ok=True)
    ziel.write_text(json.dumps(inhalt, ensure_ascii=False, separators=(',', ':')) + '\n', 'utf8')
    return f'{ziel.relative_to(WURZEL)} {ziel.stat().st_size // 1024} KB'


def main():
    kapitel = json.loads((WURZEL / 'content/ermittlung/index.json').read_text('utf8'))['kapitel']
    aus = {**lies_blatt(set(kapitel)), 'woerter': {s: lies_woerter(s) for s in ('de', 'en')}}
    krimis, romane = lies_krimis(), {n: lies_roman(n) for n in ('roman', 'roman2')}
    if fehler:
        sys.exit('\n'.join(fehler))
    print(schreibe('krimi.json', krimis) + ',', len(krimis), 'Krimis')
    for name, roman in romane.items():
        print(schreibe(f'{name}.json', roman) + ',', len(roman['teile']), 'Teile')
    print(schreibe('blatt.json', aus) + ',', ', '.join(f'{len(v)} {k}' for k, v in aus.items() if k != 'woerter'), ', '.join(f"{len(v)} Wörter {k}" for k, v in aus['woerter'].items()))


if __name__ == '__main__':
    main()
