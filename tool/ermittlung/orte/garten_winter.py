"""Schauplatz „Garten im Winter“ für Kapitel 8 von „Mord im Abendfrieden“.

Derselbe Grundriss wie im Sommer (content/party/abendfrieden), aber es liegt Schnee,
das Fest ist abgebaut und einiges steht jetzt woanders.
Aufruf: python3 tool/ermittlung/orte/garten_winter.py
"""
import json
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[3]
SOMMER = WURZEL / 'content/party/abendfrieden'
ZIEL = WURZEL / 'content/ermittlung/orte/garten_winter'

# Kennung -> Merkmale und Beschreibung im Winter
RAEUME = {
    'vereinsheim': (['Ein warmer Kachelofen', 'Pokalschrank', 'Schreibtisch am Fenster'], 'Der Ofen bullert. Auf allen Stühlen trocknen Handschuhe.'),
    'waschhaus': (['Zwei Waschbecken', 'Eine Dusche mit Namensschild', 'Kernseife an einer Schnur'], 'Das Wasser ist abgestellt. Nur an der Dusche hängt ein frisches Handtuch.'),
    'schuppen': (['Leeres Zwergenregal', 'Kiste mit der Aufschrift „Belege“', 'Gestapelte Stühle'], 'Das Regal mit den eingezogenen Zwergen ist leer. Sie stehen jetzt alle draußen.'),
    'torplatz': (['Eisernes Vereinstor', 'Briefkästen', 'Ein altes Auto unter Schnee'], 'Das Tor ist geölt. Eine Schneeschaufel lehnt daran, an ihr hängt ein Dienstplan.'),
    'hauptweg': (['Schaukasten', 'Laternen', 'Frisch gestreute Asche'], 'Eine Spur ist freigeschaufelt, so gerade wie mit dem Lineal gezogen.'),
    'rosengarten': (['Rosen im Wollmantel', 'Ein alter Birnbaum', 'Rosenbank unter Schnee'], 'Jede Rose trägt einen rosa Strickmantel. Der Birnbaum steht noch.'),
    'festwiese': (['Kasimir auf seinem Sockel', 'Tisch mit Suppentöpfen', 'Lichterketten'], 'Mitten im Schnee steht ein Zwerg mit roter Mütze und leuchtet.'),
    'gewaechshaus': (['Pflanztisch', 'Kübelpflanzen im Winterquartier', 'Halms Korbsessel'], 'Hier überwintert alles, was friert. Im Korbsessel liegt eine Decke für jeden, der sich setzt.'),
    'nebenweg': (['Laternen', 'Niedrige Gartentore', 'Walters Klappstuhl'], 'Vor jedem Gartentor ist der Schnee weg. Vor deinem auch.'),
    'heckengarten': (['Eine Hecke mit Schneehaube', 'Ein alter gelber Briefkasten', 'Gartentisch'], 'Die Hecke trägt eine Haube aus Schnee, überall gleich hoch. Walter hat nachgemessen.'),
    'kraeutergarten': (['Kräuterbeete unter Stroh', 'Lehmofen', 'Regal mit Einmachgläsern'], 'Der Lehmofen ist noch warm. Im Schnee davor sind viele Fußspuren.'),
    'liegewiese': (['Ein blaues Becken', 'Liegestuhl mit Schneehaube'], 'Am Becken steht ein Schild: „Löschwasserteich. Genehmigt.“ Darunter klein: „Baden sinngemäß erlaubt.“'),
    'laube': (['Schmales Bett', 'Kleiderschrank', 'Eine dichte Tür'], 'An der Tür hängt eine Hausnummer. Drinnen steht ein Weihnachtsbaum aus Draht.'),
    'teichgarten': (['Bienenkästen mit Schneemütze', 'Eine Grube, die ein Teich wird'], 'Wo der Teich war, ist wieder eine Grube. Ein Schild sagt: „Heinz kommt im Mai.“'),
}
WEG = {f'rosenbeet_{i}' for i in range(1, 5)} | {f'kraeuterbeet_{i}' for i in range(1, 4)} | {'teichbeet_1', 'teichbeet_2'} | {f'lampion_{i}' for i in range(1, 5)} | {f'festtafel_{i}' for i in range(1, 4)} | {f'tomatenreihe_{i}' for i in range(1, 5)} | {f'gurkenreihe_{i}' for i in range(1, 5)} | {
    'buffettisch', 'buffettisch_2', 'klappstuhl_neu', 'festbank', 'messgeraet', 'rosenreihe', 'rosenreihe_2', 'rosenkuebel', 'topfpalme_1', 'topfpalme_2', 'blaue_plane', 'haengematte', 'zwergenplatz', 'zwergenregal', 'regentonne', 'imkerstuhl'}
UMBENANNT = {
    'liegestuhl': 'Liegestuhl mit Schneehaube', 'altes_auto': 'Altes Auto unter Schnee', 'rasenmaeher': 'Rasenmäher unter einer Decke', 
    'suppentopf': 'Kochplatte', 'kleiderschrank': 'Rüdigers Kleiderschrank', 'dusche': 'Dusche mit Namensschild',
}
# Kennung, Name, Art, x, y
NEU = [
    ('heimofen', 'Kachelofen', 'stove', 10, 4),
    ('leeres_regal', 'Leeres Regal für Zwerge', 'bookshelf', 17, 2),
    ('mantel_1', 'Strauch im Wollmantel', 'bush', 2, 14), ('mantel_2', 'Strauch im Wollmantel', 'bush', 2, 15), ('mantel_3', 'Großer Kübel im Wollmantel', 'bush', 8, 16),
    *[(f'lichterkette_{i}', 'Mast mit Lichterkette', 'party_laterne', x, y) for i, (x, y) in enumerate([(10, 11), (19, 11), (10, 16), (19, 16)], 1)],
    ('kasimir_sockel', 'Kasimir mit Schal', 'statue', 14, 13), ('imbisstisch', 'Imbiss von Hannes', 'table', 17, 13), ('imbisstopf', 'Kochplatte mit Suppentöpfen', 'party_herd', 18, 13), ('imbissbank', 'Bank am Imbiss', 'party_bank', 17, 15),
    *[(f'kuebel_{i}', 'Kübelpflanze im Winterquartier', 'plant', x, y) for i, (x, y) in enumerate([(21, 11), (22, 11), (26, 11), (21, 16), (22, 16), (28, 16)], 1)],
    ('palme_1', 'Topfpalme im Winterquartier', 'plant', 27, 11), ('palme_2', 'Topfpalme im Winterquartier', 'plant', 27, 16), ('eimer_mensch', 'Eimer mit Setzlingen', 'crate', 27, 13),
    *[(f'beet_{i}', 'Beet unter Tannenzweigen', 'bush', x, 11) for i, x in enumerate((2, 3, 6, 7), 1)], *[(f'stroh_{i}', n, 'crate', x, 21) for i, (n, x) in enumerate([('Minze unter Packstroh', 8), ('Thymian unter Packstroh', 9), ('Koriander unter Packstroh', 11)], 1)],
    ('harmonium', 'Harmonium unter der Decke', 'piano', 4, 2), ('sessel_hilde', 'Korbsessel mit Decken', 'armchair', 2, 4),
    ('drahtbaum', 'Weihnachtsbaum aus Draht', 'tree', 20, 23), ('schild_teich', 'Schild am Löschwasserteich', 'crate', 16, 22), ('schild_grube', 'Schild am künftigen Teich', 'crate', 26, 25),
    # Pfützen nebeneinander zeichnet die Szene als Becken.
    *[(f'grube_{y}', 'Teichgrube', 'puddle', 27, y) for y in (24, 25)], *[(f'becken_{x}_{y}', 'Löschwasserteich', 'puddle', x, y) for x in (17, 18) for y in (23, 24)],
]
ORTE_WEG = {'am_messgeraet', 'am_klappstuhl', 'am_buffettisch', 'bei_den_gurken', 'an_der_haengematte', 'an_der_rosenreihe', 'am_rosenkuebel', 'am_zwergenregal'}
ORTE_NAME = {'an_der_festtafel': 'an der Bank vor dem Imbiss', 'bei_halm': 'an Halms Korbsessel', 'an_der_plane': 'am Löschwasserteich', 'am_suppentopf': 'an der Kochplatte', 'am_teichbeet': 'an der Teichgrube', 'auf_der_festwiese': 'auf der verschneiten Festwiese'}
ORTE_NEU = [
    ('an_der_festtafel', 'festwiese', 16.5, 14.5, 'an der Bank vor dem Imbiss'), ('hinter_dem_imbiss', 'festwiese', 17.5, 12.5, 'hinter dem Imbiss'), ('bei_kasimir', 'festwiese', 13.5, 14.5, 'bei Kasimir'), ('am_heimofen', 'vereinsheim', 9.5, 3.5, 'am Kachelofen'),
    ('am_heimsofa', 'vereinsheim', 3.5, 5.5, 'am Sofa'), ('am_harmonium', 'vereinsheim', 4.5, 3.5, 'am Harmonium'), ('am_leeren_regal', 'schuppen', 17.5, 3.5, 'am leeren Zwergenregal'),
]
# Kennung -> Rolle, Platz
LEUTE = {
    'swantje': ('Vorsitzende, vorläufig', 'am_schreibtisch_swantje'), 'hannes': ('Der Koch mit dem Imbiss', 'hinter_dem_imbiss'), 'ruediger': ('Der Platzwart', 'auf_der_wegbank'), 'gisela': ('Die Rosenkönigin', 'am_birnbaum'),
    'hilde': ('Das älteste Mitglied', 'am_heimsofa'), 'tarek': ('Der Imker', 'an_den_bienenkaesten'), 'walter': ('Briefträger im Ruhestand', 'am_vereinstor'),
}


def main():
    r = json.loads((SOMMER / 'raeume.json').read_text(encoding='utf-8'))
    for x in r['rooms']:
        x['features'], x['beschreibung'] = RAEUME[x['id']]
        x['boden'] = 'snow' if x['boden'] == 'grass' else x['boden']
    r['settingId'] = ZIEL.name
    r['einrichtung'] = [{**e, 'name': UMBENANNT.get(e['id'], e['name'])} for e in r['einrichtung'] if e['id'] not in WEG] + [
        {'id': i, 'name': n, 'typ': t, 'x': x, 'y': y, 'blockiert': t != 'puddle'} for i, n, t, x, y in NEU]
    neu = {o[0] for o in ORTE_NEU}
    r['orte'] = [{**o, 'name': ORTE_NAME.get(o['id'], o['name'])} for o in r['orte'] if o['id'] not in ORTE_WEG | neu] + [{'id': i, 'raum': z, 'x': x, 'y': y, 'name': n} for i, z, x, y, n in ORTE_NEU]
    r['lichtquellen'] = [{**r['lichtquellen'][0], 'name': 'Laternen und Lichterketten in der ganzen Anlage', 'an': [['00:00', '23:59:59']]}]
    belegt = {}
    for e in r['einrichtung']:
        if belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    for o in r['orte']:
        d = belegt.get((int(o['x']), int(o['y'])))
        if d and not d.startswith(('becken', 'grube')):
            raise SystemExit(f"{o['id']} liegt auf {d}")

    f = json.loads((SOMMER / 'figuren.json').read_text(encoding='utf-8'))
    behalten = ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look')
    leute = {x['id']: {k: x[k] for k in behalten if k in x} for x in f['figuren']}
    figuren = [{**leute[i], 'roleTitle': rolle, 'ermittlungsOrt': platz, 'isPotentialKiller': False} for i, (rolle, platz) in LEUTE.items()]
    # Im Winter der Mantel aus der Detektei statt des Sommerhemds.
    detektiv = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))['detektiv'] | {'startRoom': 'torplatz', 'ermittlungsOrt': 'am_vereinstor', 'coordinates': {'x': 26.5, 'y': 3.5}}
    s = json.loads((SOMMER / 'setting.json').read_text(encoding='utf-8'))['darstellung']
    s['palette'] |= {'background': '#0a0f16', 'floor': '#8f9aa6', 'floorAlt': '#7f8a97', 'accent': '#e0a04a', 'light': '#ffdca0', 'fog': '#1a222c'}
    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': r,
        'figuren.json': {'settingId': ZIEL.name, 'detektiv': detektiv, 'figuren': figuren},
        'setting.json': {'settingId': ZIEL.name, 'schauplatz': 'Kleingartenanlage Abendfrieden im Winter', 'datum': 'heute', 'darstellung': {**s, 'wetter': 'snow', 'blitze': False, 'tagLicht': 0.8, 'nachtLicht': 0.12, 'ratsraum': 'festwiese'}},
        'welt.json': {'format': 'welt/1', 'akte': ZIEL.name, 'hinweis': 'Die Kleingartenanlage zwischen den Jahren.', 'aussen': [x['id'] for x in r['rooms'] if x['boden'] in ('snow', 'gravel')], 'kulisse': 'kleingarten'},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(ZIEL.name, 'geschrieben,', len(r['einrichtung']), 'Dinge')


main()
