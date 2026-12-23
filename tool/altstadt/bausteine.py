"""Kurzschreibweisen für die freie Altstadt. Texte stehen als „Deutsch // English“.

Eine Zeile im Gespräch sagt die Person, um die es geht. Davor kann stehen:
`> ` für den Detektiv, `# ` für das, was das Spiel erzählt, `kolb: ` für jemand
anderen. Als Paar `(Zeile, Bedingung)` gilt sie nur dann.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'beschattung/auftraege'))
from teile import LODEN, look, s, walzer  # noqa: E402,F401

MO, DI, MI, DO, FR, SA, SO = (f'tag:{t}' for t in ('mo', 'di', 'mi', 'do', 'fr', 'sa', 'so'))
TAG, DAEMMER, ABEND = 'zeit:tag', 'zeit:daemmerung', 'zeit:abend'
REGEN, NEBEL, SCHNEE, KLAR = 'wetter:rain', 'wetter:fog', 'wetter:snow', 'wetter:clear'
WERKTAG = '|'.join((MO, DI, MI, DO, FR))


def oder(*b):
    return '|'.join(b)


def zeile(z, wer):
    wenn = None
    if isinstance(z, tuple):
        z, wenn = z
    if z.startswith('> '):
        wer, z = 'ich', z[2:]
    elif z.startswith('# '):
        wer, z = '', z[2:]
    elif m := re.match(r'([a-z_]+): ', z):
        wer, z = m.group(1), z[m.end():]
    return [wer, z, wenn] if wenn else [wer, z]


def zeilen(alle, wer):
    return [zeile(z, wer) for z in ([alle] if isinstance(alle, str) else alle)]


def liste(w):
    return [w] if isinstance(w, str) else list(w)


# --- Leute ---------------------------------------------------------------------

def plan(wenn, start, *weg, **k):
    """Ein Tagesablauf; er beginnt von vorn, wenn er durch ist (`kreis=False`: nicht)."""
    d = dict(wenn=liste(wenn), start=list(start) if isinstance(start, tuple) else start, weg=list(weg) or [s(pause=9e9)], kreis=len(weg) > 1)
    d.update(k)
    return d


def sagt(*alle, wenn=(), immer=False):
    d = dict(zeilen=list(alle), wenn=liste(wenn))
    if immer:
        d['immer'] = True
    return d


def oft(*alle, wenn=()):
    return sagt(*alle, wenn=wenn, immer=True)


def mensch(id, name, beruf, aussehen, plaene, plausch, ab=None, fremd=()):
    d = dict(id=id, name=name, beruf=beruf, look=aussehen, plaene=plaene, plausch=[{**p, 'zeilen': zeilen(p['zeilen'], id)} for p in plausch])
    if ab:
        d['ab'] = ab
    if fremd:
        d['fremd'] = [zeilen(f, id) for f in fremd]
    return d


# --- Gefallen --------------------------------------------------------------------

def gefallen(id, von, titel, anfang, schritte, ende=(), wenn=(), lohn=None, merker=None, gibt=None):
    d = dict(id=id, von=von, titel=titel, wenn=liste(wenn), anfang=zeilen(anfang, von), schritte=[x(von) for x in schritte], ende=zeilen(ende, von))
    d.update({f: w for f, w in dict(lohn=lohn, merker=merker, gibt=gibt).items() if w})
    # Wer für eine Stunde auf die Straße gestellt wird, geht mit ihr auch wieder:
    # Auftritte nach einem `warte` gelten nur unter dessen Bedingungen.
    zuletzt = None
    for x in d['schritte']:
        if x['art'] == 'warte':
            zuletzt = x.get('wenn')
        elif zuletzt and x.get('buehne') and 'wenn' not in x:
            x['wenn'] = list(zuletzt)
    return d


def _schritt(art, text, zeilen_=(), wer=None, **k):
    def baue(von):
        d = dict(art=art, text=text)
        if wer:
            d['wer'] = wer
        d['zeilen'] = zeilen(zeilen_, wer or von)
        for f, w in k.items():
            if w is None or w == () or w is False:
                continue
            if f == 'antworten':
                w = [dict(text=a[0], folge=zeilen(a[1], wer or von), **(a[2] if len(a) > 2 else {})) for a in w]
            if f in ('was', 'wenn'):
                w = liste(w)
            if isinstance(w, tuple):
                w = list(w)
            if f == 'stellen':
                w = [list(x) if isinstance(x, tuple) else x for x in w]
            d[f] = w
        return d
    return baue


def sprich(wer, text, zeilen_=(), **k):
    return _schritt('sprich', text, zeilen_, wer, **k)


def suche(text, orte, richtig, zeilen_=(), **k):
    """`orte`: Ort oder (x, y) → was man dort findet."""
    def name(o):
        return ','.join(str(z) for z in o) if isinstance(o, tuple) else o
    return _schritt('suche', text, zeilen_, orte={name(o): t for o, t in orte.items()}, richtig=name(richtig), **k)


def foto(text, was, zeilen_=(), **k):
    return _schritt('foto', text, zeilen_, was=was, **k)


def begleite(wer, hin, text, zeilen_=(), **k):
    return _schritt('begleite', text, zeilen_, wer, hin=hin, **k)


def warte(text, *wenn):
    return _schritt('warte', text, wenn=wenn)


def griff(text, hin, szene, zeilen_=(), **k):
    return _schritt('handgriff', text, zeilen_, hin=hin, szene=szene, **k)


def fange(text, tier, stellen, zeilen_=(), **k):
    return _schritt('fange', text, zeilen_, tier=tier, stellen=stellen, **k)


def bringe(text, hin, zeilen_=(), **k):
    return _schritt('bringe', text, zeilen_, hin=hin, **k)


def auftritt(id, name, aussehen, start, *weg, **k):
    """Jemand, der nur für einen Schritt auf die Straße kommt."""
    d = dict(id=id, name=name, look=aussehen, start=list(start) if isinstance(start, tuple) else start, weg=list(weg) or [s(pause=9e9)])
    d.update(k)
    return d


def hier(id, start, *weg, **k):
    """Jemand aus der Altstadt, der für einen Schritt an einem bestimmten Platz ist."""
    import leute_1
    import leute_2
    import leute_3
    m = next(m for m in leute_1.LEUTE + leute_2.LEUTE + leute_3.LEUTE if m['id'] == id)
    return auftritt(id, m['name'], m['look'], start, *weg, **k)
