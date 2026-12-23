#!/usr/bin/env python3
"""Baut den Ort „Detektei“: Karte und wiederkehrende Personen der großen Geschichte.

Ergebnis: content/ermittlung/orte/detektei/{raeume,figuren,setting}.json im Aufbau einer Akte.
Die Personen aus den Akten werden von dort übernommen, damit sie überall gleich aussehen.

    python3 tool/ermittlung/orte/detektei.py
"""
import json
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[3]
ZIEL = WURZEL / 'content/ermittlung/orte/detektei'


def raum(id_, name, x, y, b, l, boden, merkmale, text):
    return {'id': id_, 'name': name, 'anzeigename': name, 'widthMeters': b, 'rechteck': {'x': x, 'y': y, 'b': b, 'l': l},
            'boden': boden, 'features': merkmale, 'beschreibung': text}


RAEUME = [
    raum('buero', 'Büro', 1, 1, 10, 6, 'parquet', ['zwei Schreibtische', 'der verschlossene Schrank', 'Radio'],
         'Zwei Schreibtische, ein grünes Sofa und ein Kachelofen, der nur eine Seite wärmt. Hinter Glas stehen Akten bis unter die Decke.'),
    raum('vorzimmer', 'Vorzimmer', 12, 1, 5, 6, 'carpet', ['Wartebank', 'Garderobe', 'Empfang'],
         'Hier wartet, wer etwas verloren hat. Die Bank ist hart. So überlegt man vorher, ob es wichtig ist.'),
    raum('teekueche', 'Teeküche', 18, 1, 6, 6, 'tiles', ['Herd', 'Küchentisch', 'Kühlschrank mit Zetteln'],
         'Gelbe Fliesen, ein runder Tisch und siebzehn Tassen, von denen keine zur anderen passt.'),
    raum('treppenhaus', 'Treppenhaus', 12, 8, 12, 3, 'checker', ['Briefkästen', 'Büste', 'Kellertreppe'],
         'Schachbrettfliesen, Briefkästen aus Messing und eine Büste mit abgegriffener Nase.'),
    raum('archiv', 'Archiv', 1, 8, 10, 8, 'stone', ['fünf Regale', 'Lesetisch', 'Heizkessel'],
         'Der Keller. Fünf Regale, ein Lesetisch, ein Heizkessel, der seufzt. Hier liegt alles, was gelöst ist.'),
    raum('hinterhof', 'Hinterhof', 12, 12, 12, 6, 'gravel', ['Kastanie', 'Laterne', 'Hoftor'],
         'Kies, eine Kastanie und eine Laterne. Am Hoftor klebt seit Jahren ein Zettel: Bitte leise schließen.'),
]


def tuer(id_, name, von, nach, x, y, art, zustand='offen', quietscht=False):
    return {'id': id_, 'name': name, 'von': von, 'nach': nach, 'kacheln': [[x, y]], 'art': art, 'zustand': zustand, 'quietscht': quietscht}


TUEREN = [
    tuer('buero_tuer', 'Bürotür', 'buero', 'vorzimmer', 11, 4, 'Tür mit Milchglas'),
    tuer('kuechen_tuer', 'Küchentür', 'vorzimmer', 'teekueche', 17, 3, 'weiße Holztür'),
    tuer('wohnungstuer', 'Eingangstür der Detektei', 'vorzimmer', 'treppenhaus', 14, 7, 'schwere Tür mit Messingschild'),
    tuer('keller_tuer', 'Kellertreppe', 'treppenhaus', 'archiv', 11, 9, 'schmale Tür zur Kellertreppe', quietscht=True),
    tuer('hof_tuer', 'Hoftür', 'treppenhaus', 'hinterhof', 18, 11, 'Tür mit Riegel'),
]


def ding(id_, name, typ, x, y, blockiert=True, **mehr):
    return {'id': id_, 'name': name, 'typ': typ, 'x': x, 'y': y, 'blockiert': blockiert, **mehr}


EINRICHTUNG = [
    # Büro
    ding('kachelofen', 'Kachelofen', 'stove', 1, 1),
    ding('aktenschrank', 'Aktenschrank', 'cabinet', 3, 1),
    ding('vales_schrank', 'Der verschlossene Schrank', 'wardrobe', 4, 1),
    ding('radio', 'Kommode mit dem Radio', 'cabinet', 6, 1),
    ding('buecherregal', 'Regal mit Nachschlagewerken', 'bookshelf', 8, 1),
    ding('standuhr', 'Standuhr', 'clock', 10, 1),
    ding('dein_schreibtisch', 'Dein Schreibtisch', 'desk', 4, 4),
    ding('dein_stuhl', 'Dein Stuhl', 'chair', 4, 5),
    ding('marlies_schreibtisch', 'Marlies’ Schreibtisch', 'desk', 8, 3),
    ding('sessel_buero', 'Ohrensessel', 'armchair', 1, 4),
    ding('sofa_buero', 'Grünes Sofa', 'sofa', 1, 6),
    ding('gummibaum', 'Gummibaum', 'plant', 10, 6),
    ding('teppich_1', 'Teppich', 'rug', 6, 4, False),
    # Vorzimmer
    ding('garderobe', 'Garderobe', 'jackenstaender', 12, 1, darstellung='wardrobe'),
    ding('empfang', 'Empfang mit dem Telefon', 'desk', 15, 2),
    ding('wartebank', 'Wartebank', 'seat', 12, 6),
    ding('farn', 'Farn', 'plant', 16, 6),
    # Teeküche
    ding('spuele', 'Spüle', 'sink', 18, 1),
    ding('herd', 'Herd', 'stove', 19, 1),
    ding('tassenregal', 'Bord mit siebzehn Tassen', 'counter', 20, 1),
    ding('kuehlschrank', 'Kühlschrank mit Zetteln', 'fridge', 22, 1),
    ding('kuechentisch', 'Küchentisch', 'table', 21, 4),
    ding('kuechenstuhl_1', 'Küchenstuhl', 'chair', 22, 4),
    ding('kuechenstuhl_2', 'Küchenstuhl', 'chair', 21, 5),
    # Treppenhaus
    ding('briefkaesten', 'Briefkästen', 'cabinet', 13, 8),
    ding('bueste', 'Büste von Vale', 'statue', 17, 8),
    ding('fahrstuhl', 'Fahrstuhl, außer Betrieb', 'wardrobe', 21, 8),
    # Archiv
    ding('regal_1891', 'Regal 1891', 'bookshelf', 1, 8),
    ding('regal_1927', 'Regal 1927', 'bookshelf', 3, 8),
    ding('regal_1931', 'Regal 1931', 'bookshelf', 5, 8),
    ding('regal_1961', 'Regal 1961', 'bookshelf', 7, 8),
    ding('regal_1986', 'Regal 1986', 'bookshelf', 9, 8),
    ding('lesetisch', 'Lesetisch', 'table', 5, 12),
    ding('lesesessel', 'Lesesessel', 'armchair', 6, 12),
    ding('leselampe', 'Leselampe', 'lamp', 4, 12),
    ding('tonbandgeraet', 'Tisch mit dem Tonbandgerät', 'desk', 1, 12),
    ding('heizkessel', 'Heizkessel', 'stove', 10, 15),
    ding('kisten_1', 'Umzugskisten', 'crate', 7, 15),
    ding('kisten_2', 'Umzugskisten', 'crate', 8, 15),
    ding('seekiste', 'Alte Seekiste', 'party_truhe', 1, 15),
    # Hinterhof
    ding('kastanie', 'Kastanie', 'tree', 14, 14),
    ding('laterne', 'Hoflaterne', 'party_laterne', 21, 13),
    ding('hofbank', 'Bank unter der Kastanie', 'party_bank', 15, 16),
    ding('regentonne', 'Regentonne', 'barrel', 23, 17),
    ding('altpapier', 'Altpapier', 'crate', 23, 15),
    ding('hoftor', 'Hoftor', 'party_tor', 18, 17),
    ding('busch_hof', 'Buchsbaum', 'bush', 12, 17),
]

ORTE = [
    ('vor_deinem_tisch', 'buero', 5.5, 5.5, 'an deinem Schreibtisch'),
    ('an_marlies_tisch', 'buero', 9.5, 3.5, 'an Marlies’ Schreibtisch'),
    ('bei_marlies', 'buero', 7.5, 4.5, 'vor Marlies’ Schreibtisch'),
    ('am_schrank', 'buero', 4.5, 2.5, 'vor dem verschlossenen Schrank'),
    ('am_radio', 'buero', 6.5, 2.5, 'am Radio'),
    ('am_ofen', 'buero', 1.5, 2.5, 'am Kachelofen'),
    ('am_sofa', 'buero', 2.5, 5.5, 'am Sofa'),
    ('buero_mitte', 'buero', 6.5, 5.5, 'mitten im Büro'),
    ('am_buecherregal', 'buero', 8.5, 2.5, 'am Bücherregal'),
    ('am_empfang', 'vorzimmer', 15.5, 3.5, 'am Empfang'),
    ('hinter_empfang', 'vorzimmer', 15.5, 1.5, 'hinter dem Empfang'),
    ('an_der_wartebank', 'vorzimmer', 13.5, 5.5, 'an der Wartebank'),
    ('vorzimmer_mitte', 'vorzimmer', 14.5, 4.5, 'im Vorzimmer'),
    ('am_kuechentisch', 'teekueche', 20.5, 4.5, 'am Küchentisch'),
    ('am_herd', 'teekueche', 19.5, 2.5, 'am Herd'),
    ('am_kuehlschrank', 'teekueche', 22.5, 2.5, 'am Kühlschrank'),
    ('kuechenfenster', 'teekueche', 23.5, 5.5, 'am Küchenfenster'),
    ('an_den_briefkaesten', 'treppenhaus', 13.5, 9.5, 'an den Briefkästen'),
    ('an_der_bueste', 'treppenhaus', 17.5, 9.5, 'vor der Büste'),
    ('treppenhaus_ende', 'treppenhaus', 22.5, 9.5, 'am Fahrstuhl'),
    ('kellertreppe', 'archiv', 9.5, 10.5, 'am Fuß der Kellertreppe'),
    ('am_lesetisch', 'archiv', 5.5, 13.5, 'am Lesetisch'),
    ('am_tonband', 'archiv', 2.5, 12.5, 'am Tonbandgerät'),
    ('an_den_kisten', 'archiv', 7.5, 13.5, 'an den Umzugskisten'),
    ('archiv_mitte', 'archiv', 5.5, 10.5, 'zwischen den Regalen'),
    ('am_heizkessel', 'archiv', 9.5, 14.5, 'am Heizkessel'),
    ('unter_der_kastanie', 'hinterhof', 15.5, 14.5, 'unter der Kastanie'),
    ('an_der_laterne', 'hinterhof', 20.5, 14.5, 'an der Laterne'),
    ('am_hoftor', 'hinterhof', 18.5, 16.5, 'am Hoftor'),
    ('hof_mitte', 'hinterhof', 18.5, 13.5, 'mitten im Hof'),
]


def person(id_, name, voll, alter, g, rolle, ort, look, farbe, farbname, ueber):
    return {'id': id_, 'name': name, 'vollerName': voll, 'age': alter, 'geschlecht': g, 'roleTitle': rolle, 'isPotentialKiller': False,
            'colorCode': farbe, 'farbname': farbname, 'ermittlungsOrt': ort, 'motiveAndConflict': ueber, 'look': look}


NEUE = [
    person('marlies', 'Marlies', 'Marlies Engel', 91, 'w', 'Leiterin der Detektei', 'an_marlies_tisch',
           {'haut': '#f2d2bd', 'haar': '#e9e4dc', 'kopf': 'bun', 'statur': 'small', 'schnitt': 'dress'}, '#8EC3DC', 'Himmelblau',
           'War Ansagerin beim Fernsehen, dann sechzig Jahre lang hier. Liest noch immer alles vom Zettel ab.'),
]
# Wer aus den Akten in die Detektei kommt: (Akte, Kennung, Rolle, Ort)
AUS_AKTEN = [
    ('schlosskeller', 'fatma', 'Papier und Schnitt', 'am_lesetisch'),
    ('schlosskeller', 'can', 'Der Spaßvogel', 'an_der_wartebank'),
    ('schlosskeller', 'schneider', 'Der Schlossverwalter', 'an_der_wartebank'),
    ('gewoelbe', 'merle', 'Alte Akten', 'archiv_mitte'),
    ('gewoelbe', 'rojda', 'Die Geräuschemacherin', 'am_tonband'),
    ('gewoelbe', 'burgwart', 'Der Burgwart', 'an_der_wartebank'),
    ('abendfrieden', 'walter', 'Der Zusteller', 'an_den_briefkaesten'),
    ('abendfrieden', 'swantje', 'Die Schriftführerin', 'am_kuechentisch'),
]


def alle(o):
    if isinstance(o, dict):
        if isinstance(o.get('id'), str) and ('name' in o or 'anzeigename' in o):
            yield o
        for v in o.values():
            yield from alle(v)
    elif isinstance(o, list):
        for x in o:
            yield from alle(x)


def schreibe(name, j):
    ZIEL.mkdir(parents=True, exist_ok=True)
    (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


def main():
    belegt = set()
    for e in EINRICHTUNG:
        if e['blockiert']:
            if (e['x'], e['y']) in belegt:
                raise SystemExit(f'Zwei Möbel auf {e["x"]}/{e["y"]}: {e["id"]}')
            belegt.add((e['x'], e['y']))
    raum_von = {r['id']: r['rechteck'] for r in RAEUME}
    for id_, r, x, y, _ in ORTE:
        q = raum_von[r]
        if not (q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l']) or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch')
    schreibe('raeume.json', {
        'settingId': 'detektei', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 25, 'hoehe': 19},
        'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
        'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
        'lichtquellen': [{'id': 'licht_detektei', 'art': 'elektrisch', 'name': 'Lampen im ganzen Haus', 'raeume': [r['id'] for r in RAEUME],
                          'an': [['00:00', '23:59:59']]}],
        'luftzug': [],
        'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
    })
    figuren = list(NEUE)
    for akte, id_, rolle, ort in AUS_AKTEN:
        j = json.loads((WURZEL / f'content/party/{akte}/figuren.json').read_text(encoding='utf-8'))
        f = next(x for x in alle(j) if x['id'] == id_)
        figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                       | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': ort})
    # November: Mantel und Detektivhut wie auf der Burg, nicht der Strohhut aus dem Sommer.
    detektiv = json.loads((WURZEL / 'content/party/gewoelbe/figuren.json').read_text(encoding='utf-8'))['detektiv']
    detektiv |= {'title': 'Der Detektiv / Die Detektivin', 'tatnacht': '', 'auftrag': ''}
    schreibe('figuren.json', {'settingId': 'detektei', 'detektiv': detektiv | {'startRoom': 'buero', 'ermittlungsOrt': 'vor_deinem_tisch', 'coordinates': {'x': 5.5, 'y': 5.5}}, 'figuren': figuren})
    schreibe('welt.json', {'format': 'welt/1', 'akte': 'detektei', 'hinweis': 'Altes Stadthaus mit Hinterhof.', 'aussen': ['hinterhof'], 'kulisse': 'garten'})
    schreibe('setting.json', {'settingId': 'detektei', 'schauplatz': 'Die Detektei', 'datum': 'heute', 'darstellung': {
        'palette': {'background': '#0c0a0b', 'floor': '#6b5038', 'floorAlt': '#5d4530', 'wall': '#2f3a34', 'wallTop': '#4a5a50', 'trim': '#b08d55',
                    'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#171412'},
        'wetter': 'rain', 'blitze': False, 'tagLicht': 0.78, 'nachtLicht': 0.10, 'ratsraum': 'buero', 'vorlage': 'content/scenarios/ravensmoor.json'}})
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
