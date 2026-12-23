"""Wer spricht im Erzähltext? „Ich auch“, sagt Milo: Dann liest nicht der Erzähler
die Worte, sondern Milo. Gefunden wird nur, was eindeutig dasteht: der Name oder
ein „sagt er“, zu dem eine Person passt, erst aus demselben Text, dann die, mit
der man gerade redet, dann aus den Zeilen davor. Aufschriften, Zettel und alles
Unklare liest der Erzähler.

    python reden.py <ordner mit content> [kapitel…]    # zeigt, wem was zugeschrieben wird
"""
import json
import re

REDET = r'(?:sagt|fragt|ruft|flüstert|murmelt|brummt|antwortet|meint|erklärt|seufzt|nuschelt|haucht|verkündet|erwidert|gähnt|verbessert|sagte|fragte)'
ZITAT = re.compile(r'[„“]([^“”]*)[“”]')
ANREDE = ('Herr', 'Frau', 'Mr', 'Mrs', 'Miss', 'Lady', 'Lord', 'Dr.', 'Doktor')
WER = r'((?:(?:der|die|Der|Die) )?(?:(?:Herr|Frau|Mr|Mrs|Miss|Lady|Lord|Doktor) )?\w+)'
# Das Team von heute. Es kommt überall vor und wird nirgends vorgestellt.
HEUTE = {
    'marlies': ({'Marlies', 'Frau Engel', 'Engel'}, 'w'), 'can': ({'Can'}, 'm'), 'fatma': ({'Fatma'}, 'w'), 'merle': ({'Merle'}, 'w'), 'walter': ({'Walter'}, 'm'),
    'kubin': ({'Kubin', 'Herr Kubin'}, 'm'), 'milo': ({'Milo'}, 'm'), 'petersen': ({'Petersen', 'Herr Petersen'}, 'm'), 'nachtradio': ({'Marcy', 'Marcy Ellison', 'Ellison'}, 'w'),
}


def leute(repo):
    """Reihe → {Kennung: (Rufnamen, Geschlecht)}: die Figuren der Akte, wen die Kapitel vorstellen und das Team von heute."""
    alle = {}

    def dazu(reihe, kennung, name, art, titel=''):
        teile = name.split()
        rufe = {name, teile[-1]} | (set() if teile[0] in ANREDE else {teile[0]})
        if re.fullmatch(r'(?:Der|Die) \w+', titel or ''):
            rufe |= {titel, titel[0].lower() + titel[1:], titel.split()[1]}
        alt = alle.setdefault(reihe, {}).get(kennung, (set(), ''))
        alle[reihe][kennung] = (alt[0] | rufe, art or alt[1])

    for f in sorted((repo / 'content/party').glob('*/figuren.json')):
        d = json.loads(f.read_text())
        for p in (d['opfer'], *d['figuren']):
            dazu(f.parent.name, p['id'], p['name'], p['geschlecht'], p.get('roleTitle'))
    for f in sorted((repo / 'content/ermittlung').glob('*/*.json')):
        for p in json.loads(f.read_text()).get('neue') or ():
            dazu(f.parent.name, p['id'], p['name'], (p.get('look') or {}).get('gender', ''))
        alle.setdefault(f.parent.name, {})
    return {reihe: {**HEUTE, **p} for reihe, p in alle.items()}


def _genannt(text, wer):
    """Wer in [text] vorkommt, in der Reihenfolge der letzten Nennung."""
    stellen = {}
    for person, (rufe, _) in wer.items():
        for m in re.finditer(r'\b(?:' + '|'.join(map(re.escape, sorted(rufe, key=len, reverse=True))) + r')\b', text):
            stellen[person] = max(stellen.get(person, -1), m.start())
    return sorted(stellen, key=stellen.get)


def sprecher(text, wer, partner=None, davor=()):
    """Je Anführung in [text] die Person, die sie sagt, oder `None`. [davor] sind die Zeilen derselben Szene davor: (Person, Text)."""
    stuecke = ZITAT.split(text)
    wer_sagt = [None] * (len(stuecke) // 2)

    def gemeint(wort, hier):
        """Name oder Fürwort neben „sagt“."""
        if namen := _genannt(wort, wer):
            return namen[-1]
        art = {'er': 'm', 'sie': 'w'}.get(wort.lower())
        if not art:
            return None
        if passend := [p for p in _genannt(hier, wer) if wer[p][1] == art]:
            return passend[-1]
        if partner in wer:
            return partner if wer[partner][1] == art else None
        for person, zeile in reversed(davor):
            namen = [p for p in _genannt(ZITAT.sub(' ', zeile), wer) if wer[p][1] == art]
            if person in wer and wer[person][1] == art:
                namen.append(person)
            if namen:
                return namen[-1]
        return None

    for i in range(len(wer_sagt)):
        vor, danach = stuecke[2 * i], stuecke[2 * i + 2]
        hier = ' '.join(stuecke[0:2 * i + 1:2])
        if m := re.match(rf'\s*,?\s*(?:{REDET}|hat|hatte)\s+(?:dann )?{WER}\b(?P<rest>[^.!?„]*)', danach):
            # „…“, hat er gesagt.
            if re.match(rf'\s*,?\s*{REDET}', danach) or 'gesagt' in m['rest'] or 'gefragt' in m['rest']:
                wer_sagt[i] = gemeint(m[1], hier)
        elif ansage := [m[1] for muster in (rf'\b{REDET}\s+{WER}\b[^.!?„“]*:\s*$', rf'{WER}\s+{REDET}\b[^.!?„“]*:\s*$') if (m := re.search(muster, vor))]:
            # Hinter dir ruft Emre: „…“
            wer_sagt[i] = next(filter(None, (gemeint(wort, hier) for wort in ansage)), None)
        elif m := re.search(rf'(?:^|[.!?…]\s+){WER}\s+(?:brummt|seufzt|schluckt|nickt|zwinkert|lacht|lächelt|räuspert sich|hebt den Kopf|schüttelt den Kopf)[^.!?„“]*\.\s*$', vor):
            # Er schluckt. „…“
            wer_sagt[i] = gemeint(m[1], hier)
        elif i and wer_sagt[i - 1]:
            # „…“, sagt sie. „…“: Es redet noch dieselbe Person. Oder: Und dann, weil er höflich ist: „…“
            zwischen = re.sub(rf'^\s*,?\s*(?:{REDET}|hat)\s+(?:dann )?{WER}', '', vor)
            if re.fullmatch(r'[^.!?:]{0,40}[.,]?\s*', zwischen) or re.search(r'(?:^\s*|[.!?]\s*)(?:Und|Dann|Nach einer Weile)\b[^.!?]*:\s*$', vor) or re.fullmatch(rf'\s*(?:Dann |Und dann )(?:zwinkert|nickt|seufzt|lächelt|lacht) (?:er|sie)\.\s*', zwischen):
                wer_sagt[i] = wer_sagt[i - 1]
    return wer_sagt


if __name__ == '__main__':
    import sys
    from pathlib import Path

    from stimme import mit_umfeld

    repo = Path(sys.argv[1])
    alle = leute(repo)
    for f in sorted((repo / 'content/ermittlung').glob('*/*.json')):
        k = json.loads(f.read_text())
        if sys.argv[2:] and k['id'] not in sys.argv[2:]:
            continue
        for _, wer, text, partner, davor in mit_umfeld(k):
            if not wer and '„' in text:
                for rede, p in zip(ZITAT.findall(text), sprecher(text, alle[f.parent.name], partner, davor)):
                    print(k['id'], (p or '-').ljust(12), rede[:70], '|', text[:170])
