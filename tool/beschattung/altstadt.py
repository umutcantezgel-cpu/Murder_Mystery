#!/usr/bin/env python3
"""Baut die begehbare Altstadt der Beschattungen: Gassen, Markt, Lindenallee, Park und Kai.

Ergebnis: content/beschattung/altstadt/{raeume,figuren,setting,welt}.json, im Aufbau der eigenen
Orte der großen Geschichte (tool/ermittlung/orte/), dazu `bauten`: die Häuser als Grundrisse.

    python3 tool/beschattung/altstadt.py
"""
import json
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(WURZEL / 'tool/ermittlung/orte'))
from detektei import ding, raum, tuer  # noqa: E402

ZIEL = WURZEL / 'content/beschattung/altstadt'
BREITE, HOEHE = 50, 36

RAEUME = [
    raum('faerbergasse', 'Färbergasse', 4, 4, 44, 4, 'gasse', ['Läden', 'Laternen'],
         'Eine lange Gasse mit Läden auf der einen und Hinterhäusern auf der anderen Seite.'),
    raum('domgasse', 'Domgasse', 4, 8, 4, 26, 'gasse', ['schmale Häuser', 'Schaukästen'],
         'Schmale Häuser, die sich aneinander festhalten. Vom Dom sieht man hier nur den Schatten.'),
    raum('katzengasse', 'Katzengasse', 20, 8, 2, 4, 'gasse', ['zwei Kacheln breit'],
         'So schmal, dass man grüßen muss. Meistens grüßt eine Katze.'),
    raum('markt', 'Markt', 8, 12, 26, 12, 'gasse', ['Brunnen', 'Marktstände', 'Plakatsäule'],
         'Der Brunnen, sechs Stände und immer jemand, der einen kennt.'),
    raum('lindenallee', 'Lindenallee', 34, 8, 4, 26, 'gasse', ['Haltestelle', 'Linden'],
         'Hier hält die Straßenbahn. Auf der einen Seite der Markt, auf der anderen der Park.'),
    raum('park', 'Stadtpark', 38, 8, 10, 26, 'grass', ['Teich', 'Pavillon', 'Hecken'],
         'Hecken, Bänke und ein Teich, auf dem die Enten das Sagen haben.'),
    raum('kai', 'Am Kanal', 8, 30, 26, 4, 'gasse', ['Bänke am Wasser', 'Bootssteg'],
         'Das Wasser riecht nach Regen. Auf den Bänken sitzt, wer Zeit hat oder so tut.'),
    raum('buchgasse', 'Buchgässchen', 17, 24, 2, 6, 'gasse', ['Bücherkarren'],
         'Vor der Buchhandlung steht der Karren mit den billigen Büchern.'),
    raum('buchladen', 'Buchhandlung Amsel', 9, 25, 7, 4, 'planks', ['volle Regale', 'Leiter'],
         'Regale bis unter die Decke. Wer hier etwas sucht, findet etwas anderes.'),
    raum('cafe', 'Café Krone', 20, 25, 7, 4, 'checker', ['sechs Tische', 'Kuchentheke'],
         'Sechs Tische, eine Kuchentheke und Fenster zum Markt und zum Wasser.'),
]

TUEREN = [
    tuer('laden_markt', 'Ladentür der Buchhandlung', 'markt', 'buchladen', 12, 24, 'Ladentür mit Glocke'),
    tuer('laden_kai', 'Hintertür der Buchhandlung', 'buchladen', 'kai', 10, 29, 'schmale Hintertür'),
    tuer('cafe_markt', 'Tür zum Café', 'markt', 'cafe', 23, 24, 'Glastür'),
    tuer('cafe_kai', 'Terrassentür des Cafés', 'cafe', 'kai', 25, 29, 'Glastür'),
]

# --- Häuser --------------------------------------------------------------------
# Grundriss (x, y, b, l), Front nach Süden oder Osten. Der Samen entscheidet über Art, Höhe,
# Laden und Tür, siehe `Altstadt.stadthaus`.
BAUTEN = []


def haus(x, y, b, l, ost, art, stock, laden, licht, tuer_links, sorte, ecke=False):
    """art 0..6 (0, 1 Fachwerk, 2 bis 4 Putz, 5 und 6 Backstein), stock 2 oder 3, sorte der Auslage 0..3."""
    for samen in range(1, 1 << 20):
        if samen % 7 != art or (samen >> 3) % 2 != stock - 2 or (samen >> 12) % 2 != (0 if tuer_links else 1) or samen % 4 != sorte:
            continue
        w = (samen >> 5) % 5
        if (w < 4) != laden or (laden and (w < 3) != licht):
            continue
        if any(h['samen'] == samen for h in BAUTEN):
            continue
        break
    BAUTEN.append({'id': f'haus_{len(BAUTEN) + 1}', 'x': x, 'y': y, 'b': b, 'l': l, 'ost': ost, 'samen': samen, 'ecke': ecke})
    # Vor der Haustür, auf dem Gehweg.
    t = 0.62 if tuer_links else (l if ost else b) - 0.62
    return (x + b + 0.5, y + l - t) if ost else (x + t, y + l + 0.5)


TUER_ORTE = {}


def zeile(namen, x, y, breiten, tiefe, ost=False, letzte_ecke=False, arten=(2, 0, 5, 3, 1, 6, 4), start=0):
    for i, b in enumerate(breiten):
        n = start + i
        p = haus(x, y, tiefe if ost else b, b if ost else tiefe, ost, arten[n % len(arten)], 2 + (n * 5 // 3) % 2, laden=n % 5 != 3, licht=n % 3 != 1,
                 tuer_links=n % 4 in (0, 1), sorte=n % 4, ecke=(letzte_ecke and i == len(breiten) - 1) if not ost else False)
        TUER_ORTE[f'{namen}_{i + 1}'] = p
        if ost:
            y += b
        else:
            x += b


zeile('ecke', 0, 0, [4], 4, start=2)
zeile('nord', 4, 0, [5, 4, 4, 5, 3, 4, 5, 4, 5, 5], 4, start=0)
zeile('west', 0, 4, [4, 5, 4, 3, 5, 4, 5], 4, ost=True, start=3)
zeile('mitte', 8, 8, [4, 5, 3], 4, letzte_ecke=True, start=1)
zeile('ost', 22, 8, [4, 4, 4], 4, letzte_ecke=True, start=5)
zeile('sued', 28, 24, [3, 3], 6, letzte_ecke=True, start=8)

# --- Möbel ---------------------------------------------------------------------


def leer(id_, *kacheln):
    return [ding(f'stadt_leer_{id_}_{i}', 'Rand', 'crate', x, y) for i, (x, y) in enumerate(kacheln)]


def stand(nr, name, x, y):
    return [ding(f'stadt_stand_{nr}', name, 'cabinet', x, y), *leer(f'stand{nr}', (x - 1, y))]


EINRICHTUNG = [
    # Markt
    ding('stadt_brunnen', 'Marktbrunnen', 'crate', 21, 17), *leer('brunnen', (20, 17), (22, 17), (21, 16), (21, 18)),
    *stand(1, 'Stand mit Äpfeln', 11, 15), *stand(2, 'Stand mit Honig', 14, 15), *stand(3, 'Stand mit Käse', 17, 14),
    *stand(4, 'Blumenstand', 11, 20), *stand(5, 'Stand mit Töpfen', 14, 20), *stand(6, 'Stand mit Brot', 29, 20),
    ding('stadt_litfass_markt', 'Plakatsäule am Markt', 'cabinet', 30, 14),
    ding('stadt_litfass_dom', 'Plakatsäule an der Domgasse', 'cabinet', 9, 13),
    ding('stadt_bank_brunnen_1', 'Bank am Brunnen', 'party_bank', 24, 15), ding('stadt_bank_brunnen_2', 'Bank am Brunnen', 'party_bank', 18, 20),
    ding('stadt_bank_markt', 'Bank unter der Linde', 'party_bank', 27, 17),
    ding('linde_markt_1', 'Linde', 'tree', 26, 14), ding('linde_markt_2', 'Linde', 'tree', 25, 21), ding('linde_markt_3', 'Linde', 'tree', 18, 17),
    ding('telefonzelle_markt', 'Telefonzelle', 'cabinet', 32, 22),
    ding('stadt_raeder_1', 'Fahrräder', 'party_bank', 14, 12), ding('stadt_kuebel_1', 'Buchs im Kübel', 'plant', 21, 23), ding('stadt_kuebel_2', 'Buchs im Kübel', 'plant', 25, 23),
    ding('stadt_kuebel_3', 'Buchs im Kübel', 'plant', 10, 23),
    # Färbergasse
    ding('stadt_litfass_faerber', 'Plakatsäule in der Färbergasse', 'cabinet', 25, 7), ding('stadt_kuebel_4', 'Buchs im Kübel', 'plant', 14, 4),
    ding('stadt_kuebel_5', 'Buchs im Kübel', 'plant', 31, 4), ding('stadt_raeder_2', 'Fahrräder', 'party_bank', 16, 7), ding('lieferwagen_faerber', 'Lieferwagen', 'car', 30, 6),
    ding('briefkasten_gelb_1', 'Gelber Briefkasten', 'cabinet', 36, 4), ding('stadt_bank_faerber', 'Bank vor der Färberei', 'party_bank', 42, 4),
    # Domgasse
    ding('stadt_bank_dom', 'Bank in der Domgasse', 'party_bank', 4, 14), ding('stadt_kuebel_6', 'Buchs im Kübel', 'plant', 4, 10), ding('stadt_kuebel_7', 'Buchs im Kübel', 'plant', 4, 24),
    ding('stadt_raeder_3', 'Fahrräder', 'party_bank', 7, 27), ding('stadt_litfass_kai', 'Plakatsäule am Kanal', 'cabinet', 7, 31),
    # Lindenallee
    ding('linde_1', 'Linde', 'tree', 37, 10), ding('linde_2', 'Linde', 'tree', 37, 15), ding('linde_3', 'Linde', 'tree', 37, 26), ding('linde_4', 'Linde', 'tree', 37, 31),
    ding('stadt_halt', 'Haltestelle der Straßenbahn', 'party_bank', 34, 18), ding('stadt_kiosk', 'Zeitungskiosk', 'cabinet', 34, 12),
    # Park
    *[ding(f'hecke_{i}', 'Hecke', 'party_hecke', x, y) for i, (x, y) in enumerate(
        [(38, 8), (38, 9), (38, 12), (38, 13), (38, 17), (38, 18), (38, 22), (38, 23), (38, 24), (38, 28), (38, 29), (38, 32), (38, 33), (42, 13), (43, 13), (44, 13), (41, 24), (42, 24), (45, 27), (46, 27)])],
    ding('baum_park_1', 'Kastanie', 'tree', 41, 9), ding('baum_park_2', 'Kastanie', 'tree', 46, 11), ding('baum_park_3', 'Buche', 'tree', 40, 20), ding('baum_park_4', 'Buche', 'tree', 46, 22),
    ding('baum_park_5', 'Kastanie', 'tree', 41, 30), ding('baum_park_6', 'Kastanie', 'tree', 46, 32),
    ding('stadt_bank_park_1', 'Parkbank', 'party_bank', 44, 9), ding('stadt_bank_park_2', 'Parkbank am Teich', 'party_bank', 42, 16), ding('stadt_bank_park_3', 'Parkbank am Teich', 'party_bank', 45, 21),
    ding('stadt_bank_park_4', 'Parkbank', 'party_bank', 43, 29),
    ding('denkmal', 'Denkmal einer Dichterin', 'statue', 43, 26),
    ding('stadt_teich', 'Teich', 'crate', 44, 19), *leer('teich', (43, 18), (44, 18), (45, 18), (42, 19), (43, 19), (45, 19), (46, 19), (43, 20), (44, 20), (45, 20)),
    ding('stadt_boule', 'Bouleplatz', 'puddle', 44, 30, False),
    # Kai
    ding('stadt_bank_kai_1', 'Bank am Wasser', 'party_bank', 12, 33), ding('stadt_bank_kai_2', 'Bank am Wasser', 'party_bank', 19, 33), ding('stadt_bank_kai_3', 'Bank am Wasser', 'party_bank', 30, 33),
    ding('stadt_kuebel_8', 'Buchs im Kübel', 'plant', 22, 30), ding('stadt_kuebel_9', 'Buchs im Kübel', 'plant', 27, 30), ding('stadt_raeder_4', 'Fahrräder', 'party_bank', 15, 30),
    ding('faesser_kai', 'Fässer', 'barrel', 8, 30), ding('kisten_kai', 'Kisten', 'crate', 33, 30),
    ding('stadt_poller_1', 'Poller', 'party_laterne', 24, 33),
    # Buchgässchen
    ding('stadt_karren', 'Bücherkarren', 'cabinet', 18, 26),
    # Buchhandlung
    ding('regal_buch_1', 'Regal mit Romanen', 'bookshelf', 9, 25), ding('regal_buch_2', 'Regal mit Reisebüchern', 'bookshelf', 10, 25), ding('regal_buch_3', 'Regal mit Gedichten', 'bookshelf', 14, 25),
    ding('regal_buch_4', 'Regal mit Kochbüchern', 'bookshelf', 15, 25), ding('ladentisch', 'Ladentisch mit Kasse', 'desk', 15, 27), ding('lesesessel', 'Lesesessel', 'armchair', 9, 27), ding('buechertisch', 'Tisch mit Neuheiten', 'table', 12, 27),
    # Café
    ding('kuchentheke', 'Kuchentheke', 'counter', 20, 25), ding('kuchentheke_2', 'Kuchentheke', 'counter', 21, 25), ding('cafe_tisch_1', 'Tisch am Fenster', 'table', 25, 25), ding('cafe_tisch_2', 'Tisch in der Ecke', 'table', 21, 28),
    ding('cafe_tisch_3', 'Tisch an der Terrassentür', 'table', 24, 27), ding('cafe_stuhl_1', 'Stuhl', 'chair', 26, 25), ding('cafe_stuhl_2', 'Stuhl', 'chair', 20, 28), ding('cafe_stuhl_3', 'Stuhl', 'chair', 23, 27),
]
LATERNEN = [(9, 7), (20, 7), (29, 7), (37, 7), (45, 7), (7, 10), (7, 18), (7, 25), (16, 17), (24, 19), (31, 17), (15, 23), (27, 23), (33, 13), (34, 24), (34, 30), (13, 30), (18, 30), (30, 30), (40, 14), (45, 24), (40, 26)]
EINRICHTUNG += [ding(f'stadt_kandelaber_{i}', 'Laterne', 'lamp', x, y) for i, (x, y) in enumerate(LATERNEN)]

ORTE = [
    ('west_ende', 'faerbergasse', 5.5, 5.5, 'am Anfang der Färbergasse'), ('faerber_mitte', 'faerbergasse', 22.5, 5.5, 'mitten in der Färbergasse'), ('faerber_ost', 'faerbergasse', 40.5, 5.5, 'am Ende der Färbergasse'),
    ('katze', 'katzengasse', 20.8, 10.5, 'in der Katzengasse'), ('dom_oben', 'domgasse', 5.8, 13.5, 'oben in der Domgasse'), ('dom_unten', 'domgasse', 5.8, 29.5, 'unten in der Domgasse'),
    ('markt_west', 'markt', 10.5, 17.5, 'am Westrand des Markts'), ('brunnen', 'markt', 21.5, 19.8, 'am Brunnen'), ('markt_ost', 'markt', 31.5, 18.5, 'am Ostrand des Markts'),
    ('halt', 'lindenallee', 35.6, 18.5, 'an der Haltestelle'), ('allee_nord', 'lindenallee', 35.5, 9.5, 'oben in der Lindenallee'), ('allee_sued', 'lindenallee', 35.5, 31.5, 'unten in der Lindenallee'),
    ('park_tor', 'park', 39.5, 15.5, 'am Eingang des Parks'), ('teich', 'park', 42.5, 17.5, 'am Teich'), ('denkmal_platz', 'park', 43.5, 27.5, 'am Denkmal'), ('park_nord', 'park', 43.5, 10.5, 'bei den Kastanien'),
    ('kai_west', 'kai', 12.5, 31.5, 'am Kanal'), ('kai_mitte', 'kai', 21.5, 31.5, 'vor dem Café am Kanal'), ('kai_ost', 'kai', 30.5, 31.5, 'am Kanal bei den Kisten'),
    ('buchgasse_mitte', 'buchgasse', 17.6, 27.5, 'im Buchgässchen'), ('im_laden', 'buchladen', 12.5, 26.4, 'in der Buchhandlung'), ('im_cafe', 'cafe', 23.5, 26.2, 'im Café'),
]
ORTE += [(f'tuer_{n}', None, x, y, 'vor einer Haustür') for n, (x, y) in TUER_ORTE.items() if not n.startswith('ecke')]


def main():
    belegt = {}
    for e in EINRICHTUNG:
        if e['blockiert'] and belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    flaeche = {}
    for r in RAEUME:
        q = r['rechteck']
        for y in range(q['y'], q['y'] + q['l']):
            for x in range(q['x'], q['x'] + q['b']):
                if flaeche.setdefault((x, y), r['id']) != r['id']:
                    raise SystemExit(f"{r['id']} liegt auf {flaeche[(x, y)]}")
    for b in BAUTEN:
        for y in range(b['y'], b['y'] + b['l']):
            for x in range(b['x'], b['x'] + b['b']):
                if flaeche.setdefault((x, y), b['id']) != b['id']:
                    raise SystemExit(f"{b['id']} steht auf {flaeche[(x, y)]}")
    orte = []
    for id_, r, x, y, name in ORTE:
        da = flaeche.get((int(x), int(y)))
        if r is not None and da != r or da is None or da.startswith('haus') or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch ({da}, {belegt.get((int(x), int(y)))})')
        orte.append({'id': id_, 'raum': da, 'x': round(x, 2), 'y': round(y, 2), 'name': name})
    for e in EINRICHTUNG:
        if (e['x'], e['y']) not in flaeche:
            raise SystemExit(f"{e['id']} steht in der Wand")

    aussen = [r['id'] for r in RAEUME if r['id'] not in ('buchladen', 'cafe')]
    detektiv = json.loads((WURZEL / 'content/ermittlung/orte/detektei/figuren.json').read_text(encoding='utf-8'))['detektiv']
    detektiv |= {'startRoom': 'markt', 'ermittlungsOrt': 'brunnen', 'coordinates': {'x': 21.5, 'y': 19.8}}
    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'altstadt', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': BREITE, 'hoehe': HOEHE},
            'rooms': RAEUME, 'bauten': BAUTEN, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG, 'orte': orte, 'lichtquellen': [], 'luftzug': [],
            'geraeusch': {'regel': '', 'nachbarn': [], 'geschlossen': []},
        },
        # Der Kanon verlangt eine Person als „Opfer“. Hier ist niemandem etwas passiert.
        'figuren.json': {
            'settingId': 'altstadt',
            'detektiv': detektiv,
            'opfer': {'id': 'marktfrau', 'name': 'Marktfrau', 'vollerName': 'Marktfrau', 'age': 60, 'geschlecht': 'w', 'roleTitle': 'steht am Markt', 'isPotentialKiller': False, 'colorCode': '#8a7a5c',
                      'farbname': 'Sand', 'ermittlungsOrt': 'markt_west', 'motiveAndConflict': '', 'look': {'haut': '#e8c2a4', 'haar': '#5a3b1e', 'kopf': 'kopftuch', 'statur': 'normal', 'schnitt': 'dress'}},
            'figuren': [],
        },
        'welt.json': {'format': 'welt/1', 'akte': 'altstadt', 'hinweis': 'Die Altstadt rund um den Markt.', 'aussen': aussen, 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'altstadt', 'schauplatz': 'Die Altstadt', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#0a0e15', 'floor': '#6a5a4a', 'floorAlt': '#5a4c3f', 'wall': '#6d5a4c', 'wallTop': '#8a7360', 'trim': '#b79a63',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#1a222c'},
            'wetter': 'rain', 'blitze': False, 'tagLicht': 0.72, 'nachtLicht': 0.24, 'ratsraum': 'markt', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(BAUTEN)} Häuser, {len(EINRICHTUNG)} Möbel, {len(orte)} Orte')


if __name__ == '__main__':
    main()
