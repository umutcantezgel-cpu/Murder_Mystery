"""Schauplatz „Gefängnis“ für die letzten Kapitel der Akten.

Der Grundriss ist immer derselbe, Zeit, Farben und Leute kommen aus FASSUNGEN.
`raeume` und `dinge` ersetzen dort einzelne Beschreibungen und Namen.
Aufruf: python3 tool/ermittlung/orte/gefaengnis.py
"""
import json
from pathlib import Path

ZIEL = Path(__file__).resolve().parents[3] / 'content/ermittlung/orte'

RAEUME = [
    ('zelle_elf', 'Zelle elf', 1, 1, 5, 5, 'stone', ['Pritsche', 'Tisch mit Tintenflecken', 'vergittertes Fenster'], 'Eine Pritsche, ein Tisch, ein Fenster so groß wie ein Tablett. An der Wand übt jemand Unterschriften.'),
    ('zelle_23', 'Zelle dreiundzwanzig', 7, 1, 5, 5, 'stone', ['Pritsche', 'Tisch', 'Waschschüssel'], 'Die Decke auf der Pritsche hat keine einzige Falte. Der Blechnapf glänzt wie Silber.'),
    ('zelle_24', 'Zelle vierundzwanzig', 13, 1, 4, 5, 'stone', ['Pritsche', 'Eimer'], 'Leer. Nur ein Spinnennetz, und das ist sehr ordentlich.'),
    ('waschkueche', 'Waschküche', 18, 1, 10, 5, 'tiles', ['zwei Bottiche', 'Mangel', 'Wäscheleinen'], 'Zwei Bottiche, ein Ofen und zwölf Leinen voller grauer Hemden, alle mit Nummer.'),
    ('zellengang', 'Zellengang', 1, 7, 27, 3, 'stone', ['Eisentüren', 'Laternen', 'Hausordnung an der Wand'], 'Ein langer Gang aus Stein. Jeder Schritt kommt zweimal zurück.'),
    ('amtsstube', 'Amtsstube', 1, 11, 8, 5, 'planks', ['Schreibtisch', 'Regal mit Vorschriften', 'Ofen'], 'Ein Schreibtisch, an dem jeder Stift seinen Platz hat. An der Wand stehen elf Bände Vorschriften.'),
    ('gefaengnis_pforte', 'Pforte', 10, 11, 7, 5, 'stone', ['Pult', 'Wartebank', 'Standuhr'], 'Hinter dem Pult hängen vierundzwanzig Schlüssel. Davor steht eine Bank, auf der man Geduld lernt.'),
    ('gefaengnis_besuch', 'Besuchszimmer', 18, 11, 10, 5, 'planks', ['langer Tisch', 'zwei Stühle', 'Hocker für die Aufsicht'], 'Ein langer Tisch mit einer Leiste in der Mitte. Darüber darf keine Hand.'),
    ('gefaengnis_kammer', 'Kleiderkammer', 1, 17, 8, 5, 'planks', ['Regale mit Pappschachteln', 'Tisch', 'Waage'], 'Regale voller Schachteln. In jeder liegt, was jemand am letzten freien Tag in den Taschen hatte.'),
    ('vorplatz', 'Vorplatz', 10, 17, 7, 5, 'gravel', ['Tor', 'Laterne', 'Bank'], 'Ein eisernes Tor, eine Laterne und eine Bank, die keiner freiwillig benutzt.'),
    ('hof', 'Gefängnishof', 18, 17, 10, 5, 'gravel', ['Rundweg', 'Pfütze', 'ein einzelner Busch'], 'Ein Rundweg im Kies, von vielen Schuhen ausgetreten. In der Mitte wächst ein einziger Busch.'),
]
TUEREN = [
    ('tuer_elf', 'Zellentür elf', 'zelle_elf', 'zellengang', 3, 6, 'schwere Eisentür mit Griff', True),
    ('tuer_23', 'Zellentür dreiundzwanzig', 'zelle_23', 'zellengang', 9, 6, 'schwere Eisentür mit Griff', False),
    ('tuer_24', 'Zellentür vierundzwanzig', 'zelle_24', 'zellengang', 15, 6, 'schwere Eisentür mit Griff', True),
    ('tuer_wasch', 'Tür zur Waschküche', 'waschkueche', 'zellengang', 22, 6, 'breite Holztür', False),
    ('tuer_gitter', 'Gittertür', 'gefaengnis_pforte', 'zellengang', 13, 10, 'schwere Eisentür mit Griff', True),
    ('tuer_besuch', 'Tür zum Besuchszimmer', 'zellengang', 'gefaengnis_besuch', 22, 10, 'Eichentür', False),
    ('tuer_amt', 'Tür zur Amtsstube', 'amtsstube', 'gefaengnis_pforte', 9, 13, 'Tür mit Milchglas', False),
    ('tuer_kammer', 'Tür zur Kleiderkammer', 'amtsstube', 'gefaengnis_kammer', 4, 16, 'Holztür mit Sicherheitsschloss', True),
    ('tuer_tor', 'Kleine Tür im großen Tor', 'gefaengnis_pforte', 'vorplatz', 13, 16, 'schweres Portal mit Eisenbeschlag', True),
    ('tuer_hof', 'Hoftür', 'gefaengnis_besuch', 'hof', 25, 16, 'Stahltür mit Riegel', False),
]
# Kennung, Name, Art, x, y
DINGE = [
    ('pritsche_elf', 'Pritsche', 'bed', 1, 1), ('tisch_elf', 'Tisch mit Tintenflecken', 'table', 4, 2), ('stuhl_elf', 'Hocker', 'chair', 4, 3), ('eimer_elf', 'Eimer', 'barrel', 1, 5),
    ('pritsche_23', 'Pritsche mit glatter Decke', 'bed', 7, 1), ('tisch_23', 'Tisch', 'table', 10, 2), ('stuhl_23', 'Hocker', 'chair', 10, 3), ('schuessel_23', 'Waschschüssel', 'sink', 11, 1),
    ('pritsche_24', 'Leere Pritsche', 'bed', 13, 1), ('eimer_24', 'Eimer', 'barrel', 16, 1),
    ('bottich_a', 'Waschbottich', 'bathtub', 19, 2), ('bottich_b', 'Spülbottich', 'bathtub', 22, 2), ('waschofen', 'Ofen', 'stove', 25, 1), ('mangel', 'Wäschemangel', 'counter', 26, 3), ('waeschekiste', 'Kiste mit Hemden', 'crate', 18, 5), ('waeschekorb', 'Korb mit Handtüchern', 'crate', 27, 5),
    ('gangbank', 'Bank im Gang', 'party_bank', 18, 7), ('hausordnung', 'Hausordnung', 'bookshelf', 12, 7), ('ganglaterne_a', 'Laterne', 'lamp', 6, 7), ('ganglaterne_b', 'Laterne', 'lamp', 19, 9), ('gangkiste', 'Kiste mit Blechnäpfen', 'crate', 1, 7),
    ('amtstisch', 'Schreibtisch', 'desk', 4, 13), ('amtsstuhl', 'Stuhl', 'chair', 4, 12), ('vorschriften', 'Elf Bände Vorschriften', 'bookshelf', 2, 11), ('amtsschrank', 'Aktenschrank', 'cabinet', 6, 11), ('amtsofen', 'Kanonenofen', 'stove', 1, 15), ('poststelle', 'Tisch für die Post', 'table', 7, 15),
    ('pult', 'Pult der Pforte', 'desk', 12, 12), ('schluesselbrett', 'Schlüsselbrett', 'cabinet', 10, 11), ('pfortenuhr', 'Standuhr', 'clock', 16, 11), ('wartebank', 'Wartebank', 'party_bank', 16, 14), ('schirmstaender', 'Schirmständer', 'barrel', 10, 15),
    ('besuchstisch_a', 'Langer Tisch', 'table', 22, 13), ('besuchstisch_b', 'Langer Tisch', 'table', 23, 13), ('stuhl_innen', 'Stuhl', 'chair', 22, 12), ('stuhl_aussen', 'Stuhl', 'chair', 22, 14), ('hocker_aufsicht', 'Hocker der Aufsicht', 'chair', 26, 12), ('besuchsuhr', 'Wanduhr', 'clock', 18, 11), ('besuchsofen', 'Kalter Ofen', 'stove', 27, 11),
    ('regal_a', 'Regal eins bis zwölf', 'bookshelf', 1, 17), ('regal_b', 'Regal dreizehn bis vierundzwanzig', 'bookshelf', 6, 17), ('kammertisch', 'Tisch mit der Waage', 'table', 3, 20), ('kammertruhe', 'Truhe', 'crate', 8, 21), ('kleiderstange', 'Kleiderstange', 'wardrobe', 1, 20),
    ('tor', 'Eisernes Tor', 'party_tor', 13, 21), ('torlaterne', 'Laterne am Tor', 'party_laterne', 10, 18), ('torbank', 'Bank vor dem Tor', 'party_bank', 15, 19), ('torbusch', 'Buchsbaum', 'bush', 16, 17),
    ('hofbusch', 'Der einzige Busch', 'bush', 22, 19), ('hofpfuetze', 'Pfütze', 'puddle', 20, 20), ('hoflaterne', 'Laterne im Hof', 'party_laterne', 27, 17), ('hofbank', 'Bank im Hof', 'party_bank', 18, 21), ('holzkiste', 'Kiste mit Besen', 'crate', 27, 21),
]
ORTE = [
    ('am_pult', 'gefaengnis_pforte', 12.5, 13.5, 'am Pult der Pforte'), ('hinter_dem_pult', 'gefaengnis_pforte', 11.5, 11.5, 'hinter dem Pult'), ('an_der_wartebank', 'gefaengnis_pforte', 15.5, 13.5, 'an der Wartebank'), ('am_schluesselbrett', 'gefaengnis_pforte', 10.5, 12.5, 'am Schlüsselbrett'),
    ('am_tor', 'vorplatz', 13.5, 19.5, 'am Tor'), ('an_der_torbank', 'vorplatz', 14.5, 20.5, 'an der Bank vor dem Tor'), ('an_der_torlaterne', 'vorplatz', 11.5, 18.5, 'an der Laterne'),
    ('am_amtstisch', 'amtsstube', 4.5, 14.5, 'am Schreibtisch'), ('hinter_dem_amtstisch', 'amtsstube', 5.5, 12.5, 'hinter dem Schreibtisch'), ('an_den_vorschriften', 'amtsstube', 2.5, 12.5, 'vor den Vorschriften'), ('an_der_poststelle', 'amtsstube', 7.5, 14.5, 'am Tisch für die Post'),
    ('am_kammertisch', 'gefaengnis_kammer', 4.5, 20.5, 'am Tisch mit der Waage'), ('am_regal', 'gefaengnis_kammer', 6.5, 18.5, 'vor dem Regal'), ('am_regal_vorn', 'gefaengnis_kammer', 2.5, 18.5, 'vor dem vorderen Regal'),
    ('im_gang_links', 'zellengang', 4.5, 8.5, 'im Gang'), ('vor_23', 'zellengang', 9.5, 7.5, 'vor Zelle dreiundzwanzig'), ('an_der_hausordnung', 'zellengang', 12.5, 8.5, 'vor der Hausordnung'), ('im_gang_rechts', 'zellengang', 24.5, 8.5, 'am Ende des Gangs'), ('an_der_gangbank', 'zellengang', 18.5, 8.5, 'an der Bank im Gang'),
    ('in_elf', 'zelle_elf', 3.5, 3.5, 'in Zelle elf'), ('am_tisch_elf', 'zelle_elf', 3.5, 2.5, 'am Tisch in Zelle elf'), ('in_23', 'zelle_23', 8.5, 4.5, 'in Zelle dreiundzwanzig'), ('am_tisch_23', 'zelle_23', 9.5, 2.5, 'am Tisch in Zelle dreiundzwanzig'), ('in_24', 'zelle_24', 14.5, 4.5, 'in Zelle vierundzwanzig'),
    ('an_den_bottichen', 'waschkueche', 21.5, 3.5, 'an den Bottichen'), ('an_der_mangel', 'waschkueche', 25.5, 4.5, 'an der Mangel'),
    ('besuch_innen', 'gefaengnis_besuch', 21.5, 12.5, 'auf der einen Seite des Tisches'), ('besuch_aussen', 'gefaengnis_besuch', 21.5, 14.5, 'auf der anderen Seite des Tisches'), ('an_der_aufsicht', 'gefaengnis_besuch', 25.5, 12.5, 'auf dem Hocker der Aufsicht'), ('an_der_besuchstuer', 'gefaengnis_besuch', 22.5, 11.5, 'an der Tür zum Besuchszimmer'),
    ('am_hofbusch', 'hof', 22.5, 20.5, 'am einzigen Busch'), ('im_hof', 'hof', 25.5, 18.5, 'im Hof'), ('an_der_hofbank', 'hof', 19.5, 21.5, 'an der Bank im Hof'),
]
FASSUNGEN = {
    'gefaengnis': {
        'schauplatz': 'Das Stadtgefängnis', 'datum': 'Freitag, 13. November 1891', 'kulisse': 'moor', 'vorlage': 'content/scenarios/ravensmoor.json', 'wetter': 'fog', 'detektiv': 'ravensmoor',
        'palette': {'background': '#0b0d10', 'floor': '#56585c', 'floorAlt': '#4a4c50', 'wall': '#33373d', 'wallTop': '#565d66', 'trim': '#8d8674', 'accent': '#d8a24a', 'light': '#ffe0a8', 'danger': '#b3263a', 'text': '#f1ece2', 'fog': '#1a1e24'},
        'figuren': [
            {'id': 'bodkin', 'name': 'Mr Bodkin', 'vollerName': 'Horace Bodkin', 'age': 58, 'geschlecht': 'm', 'roleTitle': 'Der Oberaufseher', 'colorCode': '#3A4A63', 'farbname': 'Dienstblau', 'ermittlungsOrt': 'am_pult', 'look': {'haut': '#e2b596', 'haar': '#8f8a82', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}},
            {'id': 'nib', 'name': 'Mr Nib', 'vollerName': 'Percival Nib', 'age': 67, 'geschlecht': 'm', 'roleTitle': 'Gast in Zelle elf', 'colorCode': '#8A7F6A', 'farbname': 'Sandgrau', 'ermittlungsOrt': 'in_elf', 'look': {'haut': '#ecd0ba', 'haar': '#e6e2d8', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit', 'glatze': True}},
        ],
    },
    'gefaengnis_kairo': {
        'schauplatz': 'Das Frauengefängnis in Kairo', 'datum': 'Montag, 18. April 1927', 'kulisse': 'wueste', 'vorlage': 'content/scenarios/ravensmoor.json', 'wetter': 'dust', 'detektiv': 'siegel',
        'hinweis': 'Kleines Gefängnis am Rand von Kairo.',
        'palette': {'background': '#120c08', 'floor': '#a88f6c', 'floorAlt': '#97805f', 'wall': '#7d674a', 'wallTop': '#c4ab80', 'trim': '#e5d09b', 'accent': '#d9482f', 'light': '#ffe2a6', 'danger': '#c9432f', 'text': '#f6efe0', 'fog': '#2a1d13'},
        'raeume': {
            'zelle_elf': (['Pritsche', 'Tisch mit Farbflecken', 'vergittertes Fenster'], 'Eine Pritsche, ein Tisch und eine Wand voller Bilderrahmen. Die Rahmen sind mit Kreide gemalt.'),
            'zelle_23': (['Pritsche', 'Tisch', 'Waschschüssel'], 'Die Decke ist Kante auf Kante gefaltet. Auf dem Tisch liegt ein Bleistift, so kurz wie ein Fingernagel.'),
            'zelle_24': (['Pritsche', 'Eimer'], 'Leer. Auf der Fensterbank wohnt eine Taube. Sie zahlt nichts.'),
            'waschkueche': (['zwei Bottiche', 'Mangel', 'Wäscheleinen'], 'Zwei Bottiche und zwölf Leinen voller Laken. Es ist der kühlste Ort der Stadt.'),
            'zellengang': (['Eisentüren', 'Laternen', 'Hausordnung an der Wand'], 'Ein langer Gang mit runder Decke. Durch kleine Löcher fällt das Licht in Münzen auf den Boden.'),
            'amtsstube': (['Schreibtisch', 'Regal mit Büchern', 'Ofen'], 'Ein Schreibtisch, ein Regal voller Romane und eine Kanne Hibiskustee. Vorschriften gibt es auch, eine Seite.'),
            'gefaengnis_kammer': (['Regale mit Pappschachteln', 'Tisch', 'Waage'], 'Regale voller Schachteln, jede mit einem Namen darauf. Nummern gibt es hier nicht.'),
            'vorplatz': (['Tor', 'Laterne', 'Bank'], 'Ein eisernes Tor, eine Laterne und eine Bank im Schatten. Der Schatten ist um elf Uhr vergeben.'),
            'hof': (['Rundweg', 'Pfütze', 'ein einzelner Busch'], 'Ein Rundweg im Sand. In der Mitte wächst ein einziger Busch, und alle gießen ihn.'),
        },
        'dinge': {'tisch_elf': 'Tisch mit Farbflecken', 'vorschriften': 'Regal mit Romanen', 'amtsofen': 'Ofen mit Teekanne', 'hausordnung': 'Hausordnung, eine Seite'},
        'figuren': [
            {'id': 'hosni', 'name': 'Frau Hosni', 'vollerName': 'Dalila Hosni', 'age': 54, 'geschlecht': 'w', 'roleTitle': 'Die Leiterin', 'colorCode': '#2F6B62', 'farbname': 'Flaschengrün', 'ermittlungsOrt': 'am_pult', 'look': {'haut': '#b97f57', 'haar': '#4a4340', 'kopf': 'bun', 'statur': 'broad', 'schnitt': 'dress'}},
            {'id': 'colette', 'name': 'Madame Colette', 'vollerName': 'Colette Rossignol', 'age': 71, 'geschlecht': 'w', 'roleTitle': 'Gast in Zelle elf', 'colorCode': '#8C5A7A', 'farbname': 'Altrosa', 'ermittlungsOrt': 'in_elf', 'look': {'haut': '#f0d2bd', 'haar': '#ece6dc', 'kopf': 'none', 'statur': 'small', 'schnitt': 'dress'}},
        ],
    },
}


def baue(id_, f):
    raum = {r[0]: r for r in RAEUME}
    neue_raeume, neue_dinge = f.get('raeume', {}), f.get('dinge', {})
    belegt = {}
    for d in DINGE:
        if not any(r[2] <= d[3] < r[2] + r[4] and r[3] <= d[4] < r[3] + r[5] for r in RAEUME):
            raise SystemExit(f'{d[0]} steht in keinem Raum')
        if belegt.setdefault((d[3], d[4]), d[0]) != d[0]:
            raise SystemExit(f'{d[0]} und {belegt[(d[3], d[4])]} stehen aufeinander')
    for o, r, x, y, _ in ORTE:
        q = raum[r]
        if not (q[2] <= x < q[2] + q[4] and q[3] <= y < q[3] + q[5]) or belegt.get((int(x), int(y)), 'hofpfuetze') != 'hofpfuetze':
            raise SystemExit(f'{o} liegt falsch ({belegt.get((int(x), int(y)))})')
    ordner = ZIEL / id_
    ordner.mkdir(parents=True, exist_ok=True)

    def schreibe(name, j):
        (ordner / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    schreibe('raeume.json', {
        'settingId': id_, 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 29, 'hoehe': 23},
        'rooms': [{'id': i, 'name': n, 'anzeigename': n, 'widthMeters': b, 'rechteck': {'x': x, 'y': y, 'b': b, 'l': l}, 'boden': bo, 'features': neue_raeume.get(i, (fe, be))[0], 'beschreibung': neue_raeume.get(i, (fe, be))[1]} for i, n, x, y, b, l, bo, fe, be in RAEUME],
        'tueren': [{'id': i, 'name': n, 'von': v, 'nach': z, 'kacheln': [[x, y]], 'art': a, 'zustand': 'offen', 'quietscht': q} for i, n, v, z, x, y, a, q in TUEREN],
        'einrichtung': [{'id': i, 'name': neue_dinge.get(i, n), 'typ': t, 'x': x, 'y': y, 'blockiert': t != 'puddle'} for i, n, t, x, y in DINGE],
        'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
        'lichtquellen': [{'id': 'licht_gefaengnis', 'art': 'kerze' if f.get('kerzen') else 'elektrisch', 'name': 'Laternen im ganzen Haus', 'raeume': [r[0] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
        'luftzug': [],
        'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t[2], t[3]] for t in TUEREN], 'geschlossen': []},
    })
    akte = ZIEL.parents[1] / 'party' / f['detektiv'] / 'figuren.json'
    detektiv = json.loads(akte.read_text(encoding='utf-8'))['detektiv'] | {'startRoom': 'gefaengnis_pforte', 'ermittlungsOrt': 'am_pult', 'coordinates': {'x': 12.5, 'y': 13.5}}
    schreibe('figuren.json', {'settingId': id_, 'detektiv': detektiv, 'figuren': [{**x, 'isPotentialKiller': False} for x in f['figuren']]})
    schreibe('setting.json', {'settingId': id_, 'schauplatz': f['schauplatz'], 'datum': f['datum'], 'darstellung': {'palette': f['palette'], 'wetter': f['wetter'], 'blitze': False, 'tagLicht': 0.72, 'nachtLicht': 0.1, 'ratsraum': 'gefaengnis_besuch', 'vorlage': f['vorlage']}})
    schreibe('welt.json', {'format': 'welt/1', 'akte': id_, 'hinweis': f.get('hinweis', 'Kleines Gefängnis am Rand der Stadt.'), 'aussen': ['vorplatz', 'hof'], 'kulisse': f['kulisse']})


for id_, f in FASSUNGEN.items():
    baue(id_, f)
    print(id_, 'geschrieben')
