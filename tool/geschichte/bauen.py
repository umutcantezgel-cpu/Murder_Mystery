#!/usr/bin/env python3
"""Baut Nachtradio und Zustellungen der großen Geschichte aus ihren Drehbüchern.

Quellen: tool/geschichte/uebersicht.txt (`frei=ja` an einem Teil: steht für sich, von Anfang an offen), nachtradio.txt und post/*.txt, Deutsch und Englisch Zeile
unter Zeile wie in tool/ermittlung/FORMAT.md. Ergebnis: content/geschichte/*.json und die englische
Tafel content/sprachen/en/geschichte.json.

    python3 tool/geschichte/bauen.py

nachtradio.txt:  @folge <nr> nach=<teil>, `# ` Titel, `* ` Untertitel, Zeilen der Sendung,
                 `$ zeiten: [0, 6.2, …]` und `$ zeiten_en: […]` (Sekunde, in der jede Zeile beginnt),
                 +frage loesung=<nr> mit `# ` Frage, `- ` Antworten, `? ` Tipp, `! ` Auflösung.
post/*.txt:      @post <id> nach=<teil>, `# ` Titel, `* ` Fundort, Einleitung, `- ` Zeilen des halben Blatts,
                 +spur (`# ` Titel, `* ` was es ist, Text, `- ` Zeilen), +schritt loesung=<nr> (wie +frage),
                 +raetsel <id> art=<art> als Schritt zum Anfassen: Felder wie bei @raetsel in den Kapiteln,
                 die Teile eine Stufe tiefer (`++fund …`), `! ` steht nachher auf der Seite,
                 +ganz (`- ` Zeilen des ganzen Blatts), +antwort (`# ` Absender, Text).
"""
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(WURZEL / 'tool/ermittlung'))
from bauen import Drehbuch, Fehler, raetsel, titel  # noqa: E402

QUELLEN = WURZEL / 'tool/geschichte'
ZIEL = WURZEL / 'content/geschichte'
EN = {}


def eins(b, zeichen):
    t = b.worte_text(zeichen)
    if len(t) != 1:
        raise Fehler(f'Zeile {b.nr}: @{b.typ} braucht genau eine Zeile mit „{zeichen}“')
    return t[0]


def frage(b):
    antworten = b.worte_text('-')
    n = int(b.werte['loesung'])
    if not 1 <= n <= len(antworten) or len(antworten) < 3:
        raise Fehler(f'Zeile {b.nr}: Antworten oder Lösung stimmen nicht')
    return {'frage': titel(b), 'punkte': antworten, 'loesung': n - 1, 'tipp': eins(b, '?'), 'erklaerung': ' '.join(b.worte_text('!'))}


def aufgabe(d, b, post):
    """Ein Schritt zum Anfassen: dasselbe Rätsel wie in den Kapiteln, dazu der Satz, der danach auf der Seite steht."""
    if not b.worte_text('!') or not b.worte_text(''):
        raise Fehler(f'Zeile {b.nr}: +raetsel braucht eine Aufgabe und eine Auflösung („! “)')
    r = raetsel(d, b, f'post_{post}')
    r.pop('geloest', None)
    return {'art': r['art'], 'titel': r['titel'], 'zeilen': b.worte_text(''), 'erklaerung': ' '.join(b.worte_text('!')), 'daten': {k: v for k, v in r.items() if k != 'funde' and v != []}}


def verbinde(d, zeilen):
    """Mehrere Zeilen werden ein Absatz, auch auf Englisch."""
    if len(zeilen) > 1:
        d.en[' '.join(zeilen)] = ' '.join(d.en[z] for z in zeilen)
    return ' '.join(zeilen)


def lies(pfad):
    d = Drehbuch(pfad)
    for b in d.bloecke:
        for t in [b, *b.kinder]:
            if len(t.worte_text('!')) > 1:
                verbinde(d, t.worte_text('!'))
    return d


def merke(d):
    for t, e in d.en.items():
        if EN.get(t, e) != e:
            raise Fehler(f'{d.pfad.name}: zwei Übersetzungen für „{t[:60]}“')
        EN[t] = e


def schreibe(name, j):
    ZIEL.mkdir(parents=True, exist_ok=True)
    (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


def woerter(o):
    if isinstance(o, str):
        return len(o.split()) if ' ' in o or o[:1].isupper() else 0
    if isinstance(o, dict):
        # `daten` sagt Titel und Aufgabe eines Rätsels noch einmal.
        return sum(woerter({x: y for x, y in v.items() if x not in ('titel', 'text', 'szene')} | {'szene': {x: y for x, y in v.get('szene', {}).items() if x not in ('titel', 'auftrag')}}) if k == 'daten' else woerter(v)
                   for k, v in o.items() if k not in ('id', 'nach', 'art'))
    return sum(map(woerter, o)) if isinstance(o, list) else 0


def main():
    teile = []
    d = lies(QUELLEN / 'uebersicht.txt')
    kopf = d.eins('geschichte')
    for b in d.alle('teil'):
        teile.append({'id': b.id, 'bild': b.werte['bild'], 'kapitel': b.werte['kapitel'].split(',')} | ({'akte': b.werte['akte']} if 'akte' in b.werte else {}) | ({'frei': True} if b.werte.get('frei') == 'ja' else {})
                     | {'titel': titel(b), 'untertitel': eins(b, '*'), 'datum': eins(b, '-'), 'text': verbinde(d, b.worte_text(''))})
    text = verbinde(d, kopf.worte_text(''))
    merke(d)
    schreibe('geschichte.json', {'format': 'geschichte/1', 'titel': titel(kopf), 'untertitel': eins(kopf, '*'), 'text': text, 'teile': teile})
    namen = {t['id'] for t in teile}

    folgen = []
    if (p := QUELLEN / 'nachtradio.txt').exists():
        d = lies(p)
        for b in d.alle('folge'):
            # Die Folge steht beim ganzen Teil und läuft, sobald das letzte Kapitel der Akte gelöst ist.
            f = {'id': f'folge_{b.id}', 'nr': int(b.id), 'nach': re.sub(r'_\d+$', '', b.werte['nach']), 'ab': b.werte['nach'], 'titel': titel(b), 'untertitel': eins(b, '*'), 'zeilen': b.worte_text('')}
            if b.kinder:
                f |= frage(b.kinder[0])
            for zeichen, name, z in b.texte:
                if zeichen == '$':
                    f[name] = json.loads(z)
                    if len(f[name]) != len(f['zeilen']):
                        raise Fehler(f'Folge {b.id}: „{name}“ hat {len(f[name])} Zeiten für {len(f["zeilen"])} Zeilen')
            folgen.append(f)
        merke(d)
    schreibe('nachtradio.json', {'format': 'nachtradio/1', 'folgen': folgen})

    post = []
    for p in sorted((QUELLEN / 'post').glob('*.txt')):
        d = lies(p)
        for b in d.alle('post'):
            teil = {t: [k for k in b.kinder if k.typ == t] for t in ('spur', 'ganz', 'antwort')}
            schritte = [k for k in b.kinder if k.typ in ('schritt', 'raetsel')]
            if len(teil['spur']) < 3 or len(schritte) < 2 or len(teil['ganz']) != 1 or len(teil['antwort']) != 1:
                raise Fehler(f'{p.name}, Zeile {b.nr}: Es fehlen Teile')
            a = teil['antwort'][0]
            post.append({
                'id': b.id, 'nach': b.werte['nach'], 'titel': titel(b), 'untertitel': eins(b, '*'), 'zeilen': b.worte_text(''), 'halb': [{'text': t} for t in b.worte_text('-')],
                'spuren': [{'titel': titel(s), 'untertitel': eins(s, '*'), 'zeilen': s.worte_text(''), 'liste': [{'text': t} for t in s.worte_text('-')]} for s in teil['spur']],
                'schritte': [frage(s) if s.typ == 'schritt' else aufgabe(d, s, b.id) for s in schritte],
                'ganz': [{'text': t} for t in teil['ganz'][0].worte_text('-')],
                'antwort': {'wer': titel(a), 'zeilen': a.worte_text('')},
            })
        merke(d)
    if len({x['id'] for x in post}) != len(post):
        raise Fehler('Eine Zustellung gibt es doppelt')
    for x in folgen + post:
        if x['nach'] not in namen:
            raise Fehler(f'{x["id"]}: Den Teil „{x["nach"]}“ gibt es nicht')
    schreibe('zustellungen.json', {'format': 'zustellungen/1', 'faelle': post})

    # Der Ort der Detektei steht in derselben Tafel.
    if (p := QUELLEN / 'ort.txt').exists():
        d = lies(p)
        for b in d.bloecke:
            merke(d)
    (WURZEL / 'content/sprachen/en/geschichte.json').write_text(
        json.dumps({'format': 'sprachtafel/1', 'sprache': 'en', 'akte': 'geschichte', 'texte': dict(sorted(EN.items()))}, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    w1, w2 = woerter(folgen), woerter(post)
    print(f'{len(teile)} Teile, {len(folgen)} Folgen ({w1} Wörter), {len(post)} Zustellungen ({w2} Wörter)')
    # Zustellungen: 180 Wörter je Minute und eine Minute Nachdenken je Schritt.
    print(f'Etwa {round((w1 + w2) / 180 + sum(len(x["schritte"]) for x in post) + len(folgen))} Minuten')


if __name__ == '__main__':
    try:
        main()
    except Fehler as e:
        sys.exit(f'Fehler: {e}')
