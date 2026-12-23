#!/usr/bin/env python3
"""Baut den Ort „Das Haus“: alle Wohnungen um das Treppenhaus der Detektei, am Heiligabend.

Oben der erste Stock: Herr Petersen links, in der Mitte Büro und Küche der Detektei, rechts Frau
Doktor Yilmaz. Unten, über Treppen erreichbar: Frau Sommerfeld im zweiten, Milo im dritten Stock,
Herr Kubin im Erdgeschoss und der verschneite Hof.

    python3 tool/ermittlung/orte/haus.py
"""
import json

from detektei import AUS_AKTEN, WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/haus'

RAEUME = [
    raum('petersen', 'Herrn Petersens Wohnung', 1, 1, 8, 7, 'carpet', ['Sessel am Fenster', 'ein Gedeck', 'Regal mit Reiseführern'],
         'Ein Sessel, ein Teller, eine Tasse, ein Fenster. Alles ist einmal da, und alles steht gerade.'),
    raum('buero', 'Büro der Detektei', 10, 1, 13, 7, 'parquet', ['die lange Tafel', 'Kachelofen', 'Christbaum'],
         'Beide Schreibtische sind an die Wand gerückt. Dazwischen steht eine lange Tafel mit einem weißen Tuch und sehr viel Platz.'),
    raum('kueche', 'Teeküche', 24, 1, 6, 7, 'tiles', ['Herd mit dem großen Topf', 'Tassen', 'Klappe zum Büro'],
         'Gelbe Fliesen, zwanzig Tassen und ein Topf, in dem man ein Kind baden könnte. Es riecht nach Lorbeer.'),
    raum('yilmaz', 'Wohnung von Frau Doktor Yilmaz', 31, 1, 8, 7, 'parquet', ['Bücher', 'Akkordeon', 'gepackte Tasche'],
         'Bücher in Stapeln, ein Skelett mit Schal und ein Akkordeon, das jeden vorwurfsvoll ansieht.'),
    raum('treppenhaus', 'Treppenhaus', 1, 9, 38, 3, 'checker', ['Briefkästen', 'Büste', 'Fahrstuhl', 'Fußmatten'],
         'Schachbrettfliesen, neun Briefkästen und vor jeder Tür eine Fußmatte. Von oben und unten kommt Licht.'),
    raum('sommerfeld', 'Frau Sommerfelds Wohnung', 1, 13, 9, 7, 'carpet', ['Klavier', 'Metronom', 'Notenschrank'],
         'Ein Klavier und rundherum das Nötigste. Auf dem Klavier stehen die Gesichter von vierzig Jahren Schülern.'),
    raum('milo', 'Bei Milo', 11, 13, 8, 7, 'planks', ['Radio', 'Dachfenster', 'Küchentisch'],
         'Ganz oben unter der Schräge. Ein Tisch für zwei, ein Radio für einen und überall Zeichnungen.'),
    raum('kubin', 'Herrn Kubins Reich', 20, 13, 8, 7, 'stone', ['Heizkessel', 'Werkbank', 'Schlüsselbrett'],
         'Erdgeschoss, hinten. Hier wohnt Herr Kubin, und daneben wohnt der Heizkessel. Sie teilen sich die Wärme.'),
    raum('hof', 'Hof', 29, 13, 10, 7, 'snow', ['Kastanie', 'Laterne', 'Hoftor'],
         'Seit dem Nachmittag schneit es. Die Kastanie trägt einen weißen Mantel und ihr blaues Samtband.'),
]

TUEREN = [
    tuer('tuer_petersen', 'Tür von Herrn Petersen', 'petersen', 'treppenhaus', 5, 8, 'weiße Tür mit kleinem Schild'),
    tuer('tuer_buero', 'Eingangstür der Detektei', 'buero', 'treppenhaus', 16, 8, 'schwere Tür mit Messingschild'),
    tuer('tuer_kueche', 'Küchentür', 'buero', 'kueche', 23, 4, 'weiße Holztür'),
    tuer('tuer_yilmaz', 'Tür von Frau Doktor Yilmaz', 'yilmaz', 'treppenhaus', 34, 8, 'weiße Tür mit Klingel für Notfälle'),
    tuer('tuer_sommerfeld', 'Treppe in den zweiten Stock', 'treppenhaus', 'sommerfeld', 5, 12, 'Tür mit einem Notenschlüssel'),
    tuer('tuer_milo', 'Treppe in den dritten Stock', 'treppenhaus', 'milo', 14, 12, 'Tür mit einer Zeichnung', quietscht=True),
    tuer('tuer_kubin', 'Treppe ins Erdgeschoss', 'treppenhaus', 'kubin', 23, 12, 'graue Tür mit fünf Schildern'),
    tuer('tuer_hof', 'Haustür zum Hof', 'treppenhaus', 'hof', 33, 12, 'schwere Haustür'),
]

EINRICHTUNG = [
    # Herr Petersen
    ding('fenstersessel', 'Sessel am Fenster', 'armchair', 1, 2),
    ding('petersen_tisch', 'Kleiner Tisch mit einem Gedeck', 'desk', 4, 3),
    ding('petersen_stuhl', 'Der einzige Stuhl', 'chair', 4, 4),
    ding('reiseregal', 'Regal mit Reiseführern', 'bookshelf', 6, 1),
    ding('petersen_herd', 'Herd mit Blechen voller Gebäck', 'stove', 8, 1),
    ding('petersen_anrichte', 'Anrichte mit Dosen', 'cabinet', 8, 3),
    ding('petersen_bett', 'Schmales Bett', 'bed', 1, 5),
    ding('petersen_lampe', 'Stehlampe', 'lamp', 2, 1),
    ding('petersen_garderobe', 'Garderobe mit einem Mantel', 'wardrobe', 8, 6),
    ding('petersen_farn', 'Farn', 'plant', 3, 7),
    # Büro
    ding('kachelofen', 'Kachelofen', 'stove', 10, 1),
    ding('aktenschrank', 'Aktenschrank', 'cabinet', 12, 1),
    ding('vales_schrank', 'Vales Schrank', 'wardrobe', 13, 1),
    ding('radio', 'Kommode mit dem Radio', 'cabinet', 15, 1),
    ding('christbaum', 'Christbaum', 'tree', 18, 1),
    ding('standuhr', 'Standuhr', 'clock', 20, 1),
    ding('marlies_schreibtisch', 'Marlies’ Schreibtisch', 'desk', 22, 1),
    ding('dein_schreibtisch', 'Dein Schreibtisch', 'desk', 10, 4),
    ding('sofa_buero', 'Grünes Sofa', 'sofa', 11, 7),
    ding('gummibaum', 'Gummibaum', 'plant', 10, 7),
    *[ding(f'tafel_{x}', 'Lange Tafel mit weißem Tuch', 'table', x, 4) for x in range(13, 20)],
    *[ding(f'tafelstuhl_{x}_{y}', 'Stuhl an der Tafel', 'chair', x, y) for x in (13, 15, 17, 19) for y in (3, 5)],
    ding('telefon', 'Tisch mit dem Telefon', 'desk', 20, 7),
    ding('bueroleuchte', 'Stehlampe', 'lamp', 22, 7),
    # Küche
    ding('herd', 'Herd mit dem Suppentopf', 'stove', 25, 1),
    ding('spuele', 'Spüle', 'sink', 26, 1),
    ding('tassenbord', 'Bord mit zwanzig Tassen', 'cabinet', 27, 1),
    ding('kuehlschrank', 'Kühlschrank mit lauter Zetteln', 'fridge', 29, 1),
    ding('kuechentisch', 'Küchentisch', 'table', 27, 5),
    ding('kuechenstuhl_1', 'Küchenstuhl', 'chair', 26, 5),
    ding('kuechenstuhl_2', 'Küchenstuhl', 'chair', 28, 5),
    ding('kuechenlampe', 'Kleine Lampe', 'lamp', 24, 7),
    # Frau Doktor Yilmaz
    ding('yilmaz_regal', 'Bücherwand', 'bookshelf', 31, 1),
    ding('yilmaz_regal_2', 'Noch mehr Bücher', 'bookshelf', 32, 1),
    ding('yilmaz_schreibtisch', 'Schreibtisch mit Rezeptblock', 'desk', 34, 2),
    ding('yilmaz_stuhl', 'Bürostuhl', 'chair', 34, 3),
    ding('skelett', 'Skelett mit einem Schal', 'statue', 37, 1),
    ding('akkordeon', 'Kiste mit dem Akkordeon', 'crate', 38, 3),
    ding('yilmaz_sofa', 'Sofa unter Büchern', 'sofa', 37, 6),
    ding('yilmaz_lampe', 'Leselampe', 'lamp', 38, 5),
    ding('arzttasche', 'Koffer, fertig gepackt', 'luggage', 32, 6),
    ding('yilmaz_bett', 'Bett, ungemacht', 'bed', 31, 4),
    # Treppenhaus
    ding('briefkaesten', 'Neun Briefkästen aus Messing', 'cabinet', 12, 9),
    ding('bueste', 'Büste von Vale mit Hut', 'statue', 19, 9),
    ding('fahrstuhl', 'Fahrstuhl', 'wardrobe', 27, 9),
    ding('aushang', 'Schwarzes Brett', 'cabinet', 22, 9),
    ding('treppenlampe_1', 'Wandlampe', 'lamp', 8, 9),
    ding('treppenlampe_2', 'Wandlampe', 'lamp', 31, 9),
    ding('schirmstaender', 'Eimer mit Schirmen', 'crate', 38, 9),
    ding('treppenfarn', 'Farn', 'plant', 1, 9),
    # Frau Sommerfeld
    ding('klavier', 'Klavier', 'piano', 3, 14),
    ding('klavierhocker', 'Klavierhocker', 'chair', 3, 15),
    ding('notenschrank', 'Notenschrank', 'cabinet', 7, 13),
    ding('sommerfeld_sofa', 'Sofa mit Häkeldecke', 'sofa', 8, 17),
    ding('teetischchen', 'Rundes Tischchen', 'table', 7, 18),
    ding('sommerfeld_sessel', 'Hoher Sessel', 'armchair', 1, 17),
    ding('sommerfeld_lampe', 'Lampe mit Fransen', 'lamp', 1, 14),
    ding('sommerfeld_uhr', 'Standuhr', 'clock', 9, 13),
    ding('sommerfeld_palme', 'Zimmerpflanze', 'plant', 9, 19),
    ding('sommerfeld_bett', 'Bett', 'bed', 2, 19),
    # Milo
    ding('milo_radio', 'Kommode mit dem Radio', 'cabinet', 11, 14),
    ding('milo_tisch', 'Küchentisch für zwei', 'desk', 15, 15),
    ding('milo_stuhl', 'Milos Stuhl', 'chair', 15, 16),
    ding('milo_stuhl_2', 'Stuhl der Mutter', 'chair', 16, 15),
    ding('milo_herd', 'Herd', 'stove', 18, 13),
    ding('milo_spuele', 'Spüle', 'sink', 17, 13),
    ding('milo_bett', 'Milos Bett', 'bed', 11, 18),
    ding('milo_pinnwand', 'Pinnwand mit Zeichnungen', 'cabinet', 12, 13),
    ding('milo_schrank', 'Schrank', 'wardrobe', 18, 18),
    ding('milo_lampe', 'Leuchtglobus', 'lamp', 14, 19),
    # Herr Kubin
    ding('heizkessel', 'Heizkessel', 'stove', 27, 13),
    ding('werkbank', 'Werkbank', 'table', 20, 14),
    ding('werkzeugkiste', 'Kiste mit Werkzeug', 'crate', 20, 16),
    ding('kubin_bett', 'Bett, glatt wie ein Brett', 'bed', 27, 19),
    ding('schluesselbrett', 'Schrank mit Schlüsseln', 'cabinet', 25, 13),
    ding('kubin_tisch', 'Tisch', 'table', 24, 17),
    ding('kubin_stuhl', 'Stuhl', 'chair', 23, 17),
    ding('sicherungen', 'Sicherungskasten', 'cabinet', 21, 13),
    ding('kubin_lampe', 'Kellerlampe', 'lamp', 20, 19),
    # Hof
    ding('kastanie', 'Kastanie', 'tree', 31, 15),
    ding('hoflaterne', 'Laterne', 'party_laterne', 36, 14),
    ding('hoftonnen', 'Mülltonne', 'barrel', 38, 13),
    ding('hoftonnen_2', 'Mülltonne', 'barrel', 37, 13),
    ding('hofbank', 'Bank', 'party_bank', 29, 17),
    ding('hofbusch', 'Verschneiter Buchsbaum', 'bush', 38, 19),
    ding('hofbusch_2', 'Verschneiter Buchsbaum', 'bush', 29, 19),
]

ORTE = [
    ('am_fenster_petersen', 'petersen', 2.5, 3.5, 'am Fenster'),
    ('petersen_mitte', 'petersen', 5.5, 5.5, 'bei Herrn Petersen'),
    ('an_petersens_herd', 'petersen', 7.5, 2.5, 'am Herd'),
    ('an_petersens_tuer', 'petersen', 5.5, 7.5, 'hinter der Tür'),
    ('am_kachelofen', 'buero', 11.5, 2.5, 'am Kachelofen'),
    ('am_radio', 'buero', 15.5, 2.5, 'am Radio'),
    ('am_christbaum', 'buero', 18.5, 2.5, 'am Christbaum'),
    ('am_kopfende', 'buero', 21.5, 4.5, 'am Kopfende der Tafel'),
    ('am_anderen_ende', 'buero', 12.5, 4.5, 'am anderen Ende der Tafel'),
    ('vor_der_tafel', 'buero', 16.5, 6.5, 'vor der Tafel'),
    ('hinter_der_tafel', 'buero', 16.5, 2.5, 'hinter der Tafel'),
    ('an_marlies_tisch', 'buero', 21.5, 2.5, 'an Marlies’ Schreibtisch'),
    ('an_deinem_tisch', 'buero', 11.5, 4.5, 'an deinem Schreibtisch'),
    ('am_telefon', 'buero', 20.5, 6.5, 'am Telefon'),
    ('am_sofa', 'buero', 12.5, 6.5, 'am Sofa'),
    ('am_herd', 'kueche', 25.5, 2.5, 'am Herd'),
    ('an_den_tassen', 'kueche', 27.5, 2.5, 'an den Tassen'),
    ('am_kuechentisch', 'kueche', 27.5, 4.5, 'am Küchentisch'),
    ('am_kuehlschrank', 'kueche', 29.5, 2.5, 'am Kühlschrank'),
    ('kuechenmitte', 'kueche', 25.5, 4.5, 'in der Küche'),
    ('an_yilmaz_tisch', 'yilmaz', 35.5, 3.5, 'am Schreibtisch'),
    ('am_akkordeon', 'yilmaz', 37.5, 3.5, 'am Akkordeon'),
    ('an_der_buecherwand', 'yilmaz', 32.5, 2.5, 'an der Bücherwand'),
    ('yilmaz_mitte', 'yilmaz', 34.5, 5.5, 'bei Frau Doktor Yilmaz'),
    ('an_yilmaz_tuer', 'yilmaz', 34.5, 7.5, 'hinter der Tür'),
    ('matte_petersen', 'treppenhaus', 5.5, 9.5, 'vor Herrn Petersens Tür'),
    ('matte_detektei', 'treppenhaus', 16.5, 9.5, 'vor der Detektei'),
    ('matte_yilmaz', 'treppenhaus', 34.5, 9.5, 'vor der Tür von Frau Doktor Yilmaz'),
    ('matte_sommerfeld', 'treppenhaus', 5.5, 11.5, 'an der Treppe zu Frau Sommerfeld'),
    ('matte_milo', 'treppenhaus', 14.5, 11.5, 'an der Treppe zu Milo'),
    ('matte_kubin', 'treppenhaus', 23.5, 11.5, 'an der Treppe zu Herrn Kubin'),
    ('an_der_haustuer', 'treppenhaus', 33.5, 11.5, 'an der Haustür'),
    ('an_den_briefkaesten', 'treppenhaus', 12.5, 10.5, 'an den Briefkästen'),
    ('an_der_bueste', 'treppenhaus', 19.5, 10.5, 'vor der Büste'),
    ('am_fahrstuhl', 'treppenhaus', 27.5, 10.5, 'am Fahrstuhl'),
    ('am_aushang', 'treppenhaus', 22.5, 10.5, 'am Schwarzen Brett'),
    ('am_klavier', 'sommerfeld', 4.5, 15.5, 'am Klavier'),
    ('am_notenschrank', 'sommerfeld', 7.5, 14.5, 'am Notenschrank'),
    ('sommerfeld_mitte', 'sommerfeld', 5.5, 17.5, 'bei Frau Sommerfeld'),
    ('am_milo_radio', 'milo', 12.5, 14.5, 'am Radio'),
    ('am_milo_tisch', 'milo', 14.5, 15.5, 'am Küchentisch'),
    ('am_dachfenster', 'milo', 16.5, 18.5, 'am Dachfenster'),
    ('milo_mitte', 'milo', 14.5, 17.5, 'bei Milo'),
    ('am_heizkessel', 'kubin', 26.5, 14.5, 'am Heizkessel'),
    ('an_der_werkbank', 'kubin', 21.5, 14.5, 'an der Werkbank'),
    ('an_den_sicherungen', 'kubin', 22.5, 14.5, 'am Sicherungskasten'),
    ('kubin_mitte', 'kubin', 24.5, 15.5, 'bei Herrn Kubin'),
    ('unter_der_kastanie', 'hof', 32.5, 16.5, 'unter der Kastanie'),
    ('an_der_laterne', 'hof', 35.5, 15.5, 'an der Laterne'),
    ('am_hoftor', 'hof', 36.5, 18.5, 'am Hoftor'),
    ('hof_mitte', 'hof', 34.5, 16.5, 'mitten im Hof'),
]

NEUE = [
    person('petersen', 'Herr Petersen', 'Hinrich Petersen', 71, 'm', 'Erster Stock links', 'am_fenster_petersen',
           {'haut': '#efcdb2', 'haar': '#a9a39a', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit'}, '#6D6A5E', 'Steingrau',
           'Grüßt seit sechs Wochen wieder zurück. Er übt noch.'),
    person('sommerfeld', 'Frau Sommerfeld', 'Adele Sommerfeld', 78, 'w', 'Klavierlehrerin aus dem zweiten Stock', 'am_klavier',
           {'haut': '#f1d3bd', 'haar': '#d8d4cc', 'kopf': 'bun', 'statur': 'slim', 'schnitt': 'dress'}, '#4A5F8A', 'Tintenblau',
           'Hat immer kalte Hände und spielt trotzdem jeden Abend.'),
    person('kubin', 'Herr Kubin', 'Alfons Kubin', 66, 'm', 'Hausmeister', 'am_heizkessel',
           {'haut': '#e6bf9d', 'haar': '#8d8a86', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#5A6470', 'Blaugrau',
           'Hält das Haus zusammen, notfalls mit Klebeband. Er redet am liebsten mit dem Heizkessel.'),
    person('milo', 'Milo', 'Milo Brenner', 12, 'm', 'Zwölf Jahre alt, dritter Stock', 'am_milo_radio',
           {'haut': '#efc9a6', 'haar': '#5b3a22', 'kopf': 'none', 'statur': 'small', 'schnitt': 'suit'}, '#C8782E', 'Kürbisorange',
           'Hört alles und malt alles. Fünf Nächte in der Woche ist er allein.'),
    person('brenner', 'Frau Brenner', 'Katja Brenner', 38, 'w', 'Milos Mutter, Nachtschwester', 'am_milo_tisch',
           {'haut': '#eec6a4', 'haar': '#7a4a28', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'dress'}, '#3F7D5A', 'Tannengrün',
           'Arbeitet nachts im Haus am Hang und schläft tagsüber, wenn man sie lässt. Heute hat sie das grüne Kleid herausgelegt.'),
    person('yilmaz', 'Frau Doktor Yilmaz', 'Selin Yilmaz', 49, 'w', 'Ärztin, erster Stock rechts', 'an_yilmaz_tisch',
           {'haut': '#d9a77f', 'haar': '#2b211d', 'kopf': 'bun', 'statur': 'tall', 'schnitt': 'suit'}, '#A33A4A', 'Kirschrot',
           'Sagt alles in einem Satz und malt den Gesunden ein lachendes Gesicht dazu.'),
]
ROLLEN = {'fatma': ('Papier und Schnitt', 'am_sofa'), 'can': ('Nimmt alles auf', 'am_radio'), 'merle': ('Alte Akten', 'am_kachelofen'),
          'walter': ('Der Zusteller', 'am_christbaum')}


def main():
    belegt = {}
    for e in EINRICHTUNG:
        if e['blockiert'] and belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    rechteck = {r['id']: r['rechteck'] for r in RAEUME}
    for id_, r, x, y, _ in ORTE:
        q = rechteck[r]
        if not (q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l']) or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch')

    detektei = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))
    figuren = [next(f for f in detektei['figuren'] if f['id'] == 'marlies') | {'ermittlungsOrt': 'am_kopfende'}, *NEUE]
    for akte, id_, _, _ in AUS_AKTEN:
        if id_ in ROLLEN:
            j = json.loads((WURZEL / f'content/party/{akte}/figuren.json').read_text(encoding='utf-8'))
            f = next(x for x in alle(j) if x['id'] == id_)
            rolle, platz = ROLLEN[id_]
            figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                           | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
    # Ohne diese Angaben bekäme der Junge von der Ableitung einen Anzug und einen Schnurrbart.
    next(f for f in figuren if f['id'] == 'milo')['visualSpecs'] = {'outfit': 'Kapuzenpulli', 'distinguishingFeature': 'glatt rasiert'}
    detektiv = detektei['detektiv'] | {'startRoom': 'buero', 'ermittlungsOrt': 'vor_der_tafel', 'coordinates': {'x': 16.5, 'y': 6.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'haus', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 40, 'hoehe': 21},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_haus', 'art': 'elektrisch', 'name': 'Lampen im ganzen Haus', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'haus', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'haus', 'hinweis': 'Altes Stadthaus am Heiligabend.', 'aussen': ['hof'], 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'haus', 'schauplatz': 'Das Haus der Detektei', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#0a0a10', 'floor': '#6b4a30', 'floorAlt': '#5c3e28', 'wall': '#37474a', 'wallTop': '#56686a', 'trim': '#c49a4e',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#12141a'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.74, 'nachtLicht': 0.12, 'ratsraum': 'buero', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
