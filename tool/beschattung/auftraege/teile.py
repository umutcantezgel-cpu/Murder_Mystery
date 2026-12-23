"""Kurzschreibweisen für Beschattungsaufträge. Texte stehen als „Deutsch // English“."""


def s(ort=None, pause=0, **k):
    """Eine Station: hingehen und so lange bleiben. Weitere Felder wie in `StationsPlan`."""
    d = {}
    if ort is not None:
        d['ort'] = list(ort) if isinstance(ort, tuple) else ort
    if pause:
        d['pause'] = pause
    if isinstance(k.get('raus'), tuple):
        k['raus'] = list(k['raus'])
    if isinstance(k.get('blick'), tuple):
        k['blick'] = list(k['blick'])
    d.update(k)
    return d


def look(coat, skin='#e8c2a4', hair='#5a3b1e', hat='none', build='normal', outfit='suit', gender='m', kleidung=None, merkmal=None, hut=None):
    d = dict(coat=coat, skin=skin, hair=hair, hat=hat, build=build, outfit=outfit, gender=gender)
    if kleidung:
        d['clothing'] = kleidung
    if merkmal:
        d['feature'] = merkmal
    if hut:
        d['headColor'] = hut
    return d


def person(id, name, aussehen, start, weg, **k):
    d = dict(id=id, name=name, look=aussehen, start=list(start) if isinstance(start, tuple) else start, weg=weg)
    d.update(k)
    return d


def moment(name, text, wichtig=True):
    return dict(name=name, text=text, wichtig=wichtig)


def frage(frage, antworten, beweis=(), belegt='', offen=''):
    """`antworten`: (Text, was darauf folgt, richtig?)."""
    return dict(frage=frage, antworten=[dict(text=a, darauf=b, richtig=c) for a, b, c in antworten], beweis=list(beweis), belegt=belegt, offen=offen)


def walzer(mx, my, r=0.42, runden=3, tempo=0.9, moment=None, versatz=0, pause=0.1):
    """Zwei tanzen umeinander: Der eine beginnt mit `versatz` 0, die andere mit 4."""
    import math
    aus = []
    for i in range(8 * runden):
        w = (i + versatz) * math.pi / 4
        d = s((round(mx + r * math.cos(w), 2), round(my + r * math.sin(w), 2)), pause, tut='tanz', blick=(mx, my), tempo=tempo)
        if moment:
            d['moment'] = moment
        aus.append(d)
    return aus


MARLIES = dict(id='marlies', name='Marlies', look=look('#8ec3dc', skin='#f2d2bd', hair='#e9e4dc', hat='bun', build='small', outfit='dress', gender='w'))
ICH = 'ich'

# Jemand in Grün. Er steht in jedem Auftrag irgendwo im Hintergrund.
LODEN = look('#46603f', skin='#e2b795', hair='#b9b2a6', hat='fedora', build='slim', kleidung='Moosgrüner Lodenmantel, graue Hose, braune Schuhe', merkmal='Grauer Schnurrbart, Brille', hut='#3b5135')


def loden(start, weg, **k):
    return person('loden', 'Jemand in Grün // Someone in green', LODEN, start, weg, **k)


# Derselbe Mann, wenn man das Grün schon kennt.
GRAU = look('#747980', skin='#e2b795', hair='#b9b2a6', hat='cap', build='slim', kleidung='Grauer Mantel, graue Hose, braune Schuhe', merkmal='Grauer Schnurrbart, Brille', hut='#4d5259')
KONRAD = 'Konrad Moos'
