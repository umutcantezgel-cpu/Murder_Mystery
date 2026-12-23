#!/usr/bin/env python3
"""Baut den Ort „Paris im Schnee“ für das letzte Kapitel von „Nachtexpress“.

Unten liegt die Straße mit Gefängnis und Café, in der Mitte die Passage, darüber das
Ausschnittbüro mit Schneidezimmer und Archiv. Man kann im Kreis gehen.

    python3 tool/ermittlung/orte/paris.py
"""
import json

from detektei import WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/paris'

RAEUME = [
    raum('bureau', 'Ausschnittbüro', 1, 1, 8, 5, 'planks', ['Tresen', 'Schränke mit kleinen Schubladen', 'zwei Sessel am Fenster'],
         'Ein heller Laden mit sehr vielen kleinen Schubladen. Am Fenster stehen zwei Sessel. Man möchte sofort bleiben.'),
    raum('schneidezimmer', 'Schneidezimmer', 10, 1, 9, 5, 'planks', ['langer Tisch', 'fünf Hocker', 'Stapel von Zeitungen'],
         'Ein langer Tisch, fünf Hocker und Zeitungen aus elf Ländern. Der Boden ist weiß von Papier.'),
    raum('archiv_paris', 'Archiv', 20, 1, 9, 5, 'stone', ['fünf Regale', 'Schreibtisch', 'Ofen'],
         'Fünf Regale bis unter die Decke. Auf jedem Kasten stehen ein Ort und eine Jahreszahl. Auf manchen steht noch nichts.'),
    raum('passage', 'Passage du Miroir', 1, 7, 28, 3, 'tiles', ['Glasdach', 'Schaufenster', 'Spiegel'],
         'Eine lange Halle unter einem Dach aus Glas. Oben liegt der Schnee, unten gehen Leute spazieren, die nichts kaufen.'),
    raum('pforte_paris', 'Pforte', 1, 11, 5, 5, 'stone', ['Pult', 'Wartebank', 'Schlüsselbrett'],
         'Ein Pult, eine Bank und ein Ofen, der nur aus Höflichkeit warm ist. An der Wand hängt ein Bild vom Meer.'),
    raum('besuch_paris', 'Besuchszimmer', 7, 11, 7, 5, 'planks', ['Tisch', 'zwei Stühle', 'altes Harmonium'],
         'Ein Tisch, zwei Stühle und ein altes Harmonium, das der Kapelle zu traurig war. Der Boden steht still.'),
    raum('zelle_neun', 'Zelle neun', 15, 11, 4, 5, 'stone', ['Pritsche', 'Waschschüssel', 'kleines Fenster'],
         'Eine Pritsche, eine Schüssel und ein Fenster, durch das man genau einen Schornstein sieht.'),
    raum('torbogen', 'Torbogen', 20, 11, 2, 5, 'stone', ['Laterne', 'Schild zur Passage'],
         'Ein schmaler Gang von der Straße in die Passage. Der Wind geht hier immer zuerst.'),
    raum('cafe', 'Café zur halben Tasse', 23, 11, 6, 5, 'checker', ['Theke', 'zwei Tische', 'Garderobe'],
         'Ein kleines Café mit beschlagenen Scheiben. Der Wirt füllt jede Tasse nur halb, damit man noch einmal bestellt.'),
    raum('strasse_paris', 'Rue de la Lune', 1, 17, 28, 4, 'snow', ['Laternen', 'Zeitungsstand', 'Bank'],
         'Eine schmale Straße im Schnee. Auf der einen Seite das Gefängnis, auf der anderen das Café. Dazwischen liegen dreißig Schritte.'),
]

TUEREN = [
    tuer('tuer_laden', 'Ladentür mit Glocke', 'passage', 'bureau', 5, 6, 'Glastür mit einer kleinen Glocke'),
    tuer('tuer_schneide', 'Tür hinter dem Tresen', 'bureau', 'schneidezimmer', 9, 3, 'schmale Tür mit Vorhang'),
    tuer('tuer_archiv', 'Tür zum Archiv', 'schneidezimmer', 'archiv_paris', 19, 3, 'schwere Eichentür', quietscht=True),
    tuer('tuer_hinten', 'Hintertür des Archivs', 'archiv_paris', 'passage', 25, 6, 'unauffällige Tür ohne Schild'),
    tuer('tuer_passage', 'Eingang der Passage', 'torbogen', 'passage', 20, 10, 'offener Bogen'),
    tuer('tuer_bogen', 'Torbogen zur Straße', 'strasse_paris', 'torbogen', 21, 16, 'offener Bogen'),
    tuer('tuer_cafe_hinten', 'Tür vom Café zur Passage', 'cafe', 'passage', 26, 10, 'Glastür'),
    tuer('tuer_cafe', 'Tür zum Café', 'strasse_paris', 'cafe', 25, 16, 'Glastür mit beschlagener Scheibe'),
    tuer('tuer_tor', 'Kleine Tür im Gefängnistor', 'strasse_paris', 'pforte_paris', 3, 16, 'schwere Tür mit Klappe', quietscht=True),
    tuer('tuer_besuch', 'Tür zum Besuchszimmer', 'pforte_paris', 'besuch_paris', 6, 13, 'Eichentür'),
    tuer('tuer_zelle', 'Tür von Zelle neun', 'besuch_paris', 'zelle_neun', 14, 13, 'Eisentür', quietscht=True),
]

EINRICHTUNG = [
    # Ausschnittbüro
    ding('tresen', 'Tresen', 'counter', 3, 2), ding('tresen_b', 'Tresen mit Klingel', 'counter', 4, 2),
    ding('schubladen_a', 'Aktenschrank A bis H', 'cabinet', 1, 1), ding('schubladen_b', 'Aktenschrank I bis P', 'cabinet', 2, 1),
    ding('schubladen_c', 'Aktenschrank Q bis Z', 'cabinet', 6, 1), ding('hutablage', 'Garderobe mit Hüten', 'jackenstaender', 8, 1, darstellung='wardrobe'),
    ding('sessel_wirtin', 'Sessel am Fenster', 'armchair', 7, 3), ding('teetischchen', 'Teetischchen', 'table', 7, 4), ding('sessel_gast', 'Sessel für Gäste', 'armchair', 7, 5),
    ding('schaufenster_bureau', 'Schaukasten mit schwarzen Bildern', 'cabinet', 2, 5), ding('stehlampe_bureau', 'Stehlampe', 'lamp', 1, 4),
    # Schneidezimmer
    *[ding(f'linealtisch_{i}', 'Langer Tisch mit Linealen', 'desk', x, 3) for i, x in enumerate(range(12, 17), 1)],
    ding('hocker_1', 'Hocker', 'chair', 12, 2), ding('hocker_2', 'Hocker', 'chair', 14, 2), ding('hocker_3', 'Hocker', 'chair', 16, 2), ding('hocker_4', 'Hocker', 'chair', 13, 4), ding('hocker_5', 'Hocker', 'chair', 15, 4),
    ding('scherenbrett', 'Pinnwand mit Scheren', 'cabinet', 14, 1), ding('zeitungen_a', 'Stapel Zeitungen', 'crate', 10, 5), ding('zeitungen_b', 'Stapel Zeitungen', 'crate', 11, 5),
    ding('schnipselkorb', 'Korb mit Schnipseln', 'barrel', 18, 5), ding('schneidelampe_a', 'Lampe', 'lamp', 10, 1), ding('schneidelampe_b', 'Lampe', 'lamp', 18, 1),
    # Archiv
    ding('kaesten_a', 'Kästen bis 1899', 'bookshelf', 20, 1), ding('kaesten_b', 'Kästen bis 1910', 'bookshelf', 22, 1), ding('kaesten_c', 'Kästen bis 1920', 'bookshelf', 24, 1),
    ding('kaesten_d', 'Kästen bis 1931', 'bookshelf', 26, 1), ding('kaesten_leer', 'Kästen ohne Jahr', 'bookshelf', 28, 1),
    ding('archivschreibtisch', 'Schreibtisch mit Reiseschreibmaschine', 'desk', 23, 3), ding('archivhocker', 'Stuhl', 'chair', 23, 4), ding('archivofen', 'Ofen', 'fireplace', 28, 5),
    ding('koffer_greta', 'Überseekoffer ohne Schild', 'party_truhe', 27, 3), ding('archivkiste', 'Kiste mit leeren Umschlägen', 'crate', 20, 5), ding('archivlampe', 'Lampe', 'lamp', 22, 5),
    # Passage
    ding('fenster_puppen', 'Schaukasten mit Puppen', 'cabinet', 9, 7), ding('fenster_huete', 'Schaukasten mit Hüten', 'cabinet', 12, 7), ding('fenster_schirme', 'Schaukasten mit Schirmen', 'cabinet', 15, 7),
    ding('passagenuhr', 'Uhr der Passage', 'clock', 18, 7), ding('spiegelwand', 'Der große Standspiegel', 'cabinet', 28, 8), ding('passagenbank', 'Bank unter dem Glasdach', 'party_bank', 11, 9), ding('palme_a', 'Zimmerpalme', 'plant', 1, 7), ding('palme_b', 'Zimmerpalme', 'plant', 16, 9),
    ding('passagenlaterne_a', 'Gaslaterne', 'party_laterne', 3, 9), ding('passagenlaterne_b', 'Gaslaterne', 'party_laterne', 23, 9),
    # Gefängnis
    ding('pult_paris', 'Pult', 'desk', 3, 12), ding('schluessel_paris', 'Pinnwand mit Schlüsseln', 'cabinet', 1, 11), ding('uhr_paris', 'Wanduhr', 'clock', 5, 11), ding('bank_paris', 'Wartebank', 'party_bank', 1, 14), ding('ofen_paris', 'Kleiner Ofen', 'fireplace', 1, 12),
    ding('besuchstisch', 'Tisch', 'table', 10, 13), ding('stuhl_ruth', 'Stuhl', 'chair', 10, 12), ding('stuhl_gast', 'Stuhl', 'chair', 10, 14), ding('harmonium', 'Altes Harmonium', 'piano', 8, 15), ding('besuchslampe', 'Lampe', 'lamp', 13, 11), ding('strickkorb', 'Korb mit Strickzeug', 'crate', 7, 11),
    ding('pritsche_neun', 'Pritsche', 'bed', 18, 11), ding('schuessel_neun', 'Waschschüssel', 'sink', 15, 11), ding('hocker_neun', 'Hocker', 'chair', 17, 15),
    # Torbogen
    ding('bogenlaterne', 'Laterne', 'lamp', 21, 12),
    # Café
    ding('theke_a', 'Theke', 'counter', 23, 11), ding('theke_b', 'Theke mit Kuchen', 'counter', 24, 11), ding('garderobe_cafe', 'Garderobe', 'jackenstaender', 28, 11, darstellung='wardrobe'),
    ding('cafetisch_a', 'Runder Tisch', 'table', 27, 13), ding('cafestuhl_a', 'Stuhl', 'chair', 28, 13), ding('cafestuhl_b', 'Stuhl', 'chair', 27, 14), ding('cafetisch_b', 'Tisch am Fenster', 'table', 23, 14), ding('cafestuhl_c', 'Stuhl', 'chair', 23, 13), ding('cafeofen', 'Kohleofen', 'fireplace', 28, 15),
    # Straße
    ding('laterne_a', 'Straßenlaterne', 'party_laterne', 6, 17), ding('laterne_b', 'Straßenlaterne', 'party_laterne', 15, 17), ding('laterne_c', 'Straßenlaterne', 'party_laterne', 28, 17),
    ding('bank_strasse', 'Bank im Schnee', 'party_bank', 10, 17), ding('zeitungsstand', 'Stapel Zeitungen', 'crate', 18, 17), ding('denkmal', 'Verschneites Denkmal', 'statue', 13, 20),
    ding('baum_a', 'Verschneite Platane', 'tree', 1, 20), ding('baum_b', 'Verschneite Platane', 'tree', 20, 20), ding('busch_a', 'Verschneiter Busch', 'bush', 8, 20), ding('busch_b', 'Verschneiter Busch', 'bush', 28, 20),
]

ORTE = [
    ('hinter_dem_tresen', 'bureau', 3.5, 1.5, 'hinter dem Tresen'), ('am_tresen', 'bureau', 4.5, 3.5, 'am Tresen'), ('am_ladenfenster', 'bureau', 6.5, 4.5, 'an den Sesseln'),
    ('am_schneidetisch', 'schneidezimmer', 14.5, 4.5, 'am Schneidetisch'), ('vor_den_scheren', 'schneidezimmer', 13.5, 1.5, 'vor dem Brett mit den Scheren'), ('am_schnipselkorb', 'schneidezimmer', 17.5, 4.5, 'am Korb mit den Schnipseln'),
    ('am_archivschreibtisch', 'archiv_paris', 24.5, 3.5, 'am Schreibtisch im Archiv'), ('vor_den_kaesten', 'archiv_paris', 22.5, 2.5, 'vor den Kästen'), ('am_koffer', 'archiv_paris', 26.5, 3.5, 'am Überseekoffer'), ('an_der_hintertuer', 'archiv_paris', 25.5, 5.5, 'an der Hintertür'),
    ('vor_dem_bureau', 'passage', 5.5, 8.5, 'vor dem Ausschnittbüro'), ('passagenmitte', 'passage', 14.5, 8.5, 'mitten in der Passage'), ('am_puppenfenster', 'passage', 9.5, 8.5, 'vor den Puppen'), ('am_spiegel', 'passage', 27.5, 8.5, 'vor dem großen Spiegel'), ('am_passageneingang', 'passage', 20.5, 8.5, 'am Eingang der Passage'),
    ('am_pult_paris', 'pforte_paris', 3.5, 13.5, 'am Pult'), ('hinter_dem_pult', 'pforte_paris', 3.5, 11.5, 'hinter dem Pult'),
    ('ruths_platz', 'besuch_paris', 11.5, 12.5, 'auf der einen Seite des Tisches'), ('brandts_platz', 'besuch_paris', 11.5, 14.5, 'auf der anderen Seite des Tisches'), ('am_harmonium', 'besuch_paris', 8.5, 14.5, 'am Harmonium'), ('am_strickkorb', 'besuch_paris', 7.5, 12.5, 'neben dem Strickkorb'),
    ('in_zelle_neun', 'zelle_neun', 16.5, 13.5, 'in Zelle neun'),
    ('im_torbogen', 'torbogen', 20.5, 13.5, 'im Torbogen'),
    ('an_der_theke', 'cafe', 24.5, 12.5, 'an der Theke'), ('am_runden_tisch', 'cafe', 26.5, 13.5, 'am runden Tisch'), ('am_fenstertisch', 'cafe', 24.5, 14.5, 'am Tisch am Fenster'), ('cafemitte', 'cafe', 25.5, 13.5, 'mitten im Café'),
    ('vor_dem_gefaengnis', 'strasse_paris', 3.5, 18.5, 'vor dem Gefängnistor'), ('an_der_schneebank', 'strasse_paris', 10.5, 18.5, 'an der Bank'), ('strassenmitte', 'strasse_paris', 14.5, 18.5, 'mitten auf der Straße'), ('am_zeitungsstand', 'strasse_paris', 18.5, 18.5, 'am Zeitungsstand'), ('vor_dem_cafe', 'strasse_paris', 25.5, 18.5, 'vor dem Café'),
]

NEUE = [
    person('wren', 'Miss Wren', 'Tilly Wren', 59, 'w', 'Leitet ein Ausschnittbüro', 'am_ladenfenster',
           {'haut': '#efd6c4', 'haar': '#b9b4b0', 'kopf': 'cloche', 'statur': 'small', 'schnitt': 'dress'}, '#6E6A78', 'Taubengrau',
           'Hört zu wie niemand sonst. Hat ein kleines Ohr, ein gerades Kinn und eine Narbe in der linken Braue.'),
    person('odile', 'Schwester Odile', 'Schwester Odile', 66, 'w', 'Hat die Schlüssel', 'hinter_dem_pult',
           {'haut': '#f0cdb6', 'haar': '#d8d2ca', 'kopf': 'kopftuch', 'statur': 'broad', 'schnitt': 'dress'}, '#3A4660', 'Nachtblau',
           'Leitet die Pforte, strickt im Gehen und singt jedes Lied auf Latein.'),
    person('aljoscha', 'Aljoscha', 'Alexej Orlow', 23, 'm', 'Kommt aus Riga', 'am_zeitungsstand',
           {'haut': '#f1d3bf', 'haar': '#6b4a33', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#7A2F4A', 'Beerenrot',
           'Dreiundzwanzig, lang und dünn, mit einem Strauß Veilchen, der die Reise nicht gut überstanden hat.'),
]
ROLLEN = {
    'singer': ('Zelle neun', 'in_zelle_neun'), 'secretary': ('Tippt mit einem Finger', 'vor_dem_bureau'), 'countess': ('Wartet auf einen Zug', 'am_runden_tisch'),
    'watchmaker': ('Hat eine Uhr zu öffnen', 'am_fenstertisch'), 'waiter': ('Zum ersten Mal selbst Gast', 'an_der_theke'), 'conductor': ('Hat Urlaub', 'an_der_schneebank'),
    'student': ('Kommt aus der ersten Reihe', 'vor_dem_cafe'), 'doctor': ('Liest wieder von vorn', 'cafemitte'),
}


def main():
    belegt = {}
    rechteck = {r['id']: r['rechteck'] for r in RAEUME}

    def drin(q, x, y):
        return q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l']
    for e in EINRICHTUNG:
        if not any(drin(q, e['x'], e['y']) for q in rechteck.values()):
            raise SystemExit(f"{e['id']} steht in keinem Raum")
        if e['blockiert'] and belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    for id_, r, x, y, _ in ORTE:
        if not drin(rechteck[r], x, y) or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch ({belegt.get((int(x), int(y)))})')
    # Kommt man überall hin?
    frei = {(x, y) for q in rechteck.values() for x in range(q['x'], q['x'] + q['b']) for y in range(q['y'], q['y'] + q['l'])} | {tuple(k) for t in TUEREN for k in t['kacheln']}
    frei -= set(belegt)
    weg, offen = {(14, 18)}, [(14, 18)]
    while offen:
        x, y = offen.pop()
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n in frei and n not in weg:
                weg.add(n)
                offen.append(n)
    if fehlt := [o[0] for o in ORTE if (int(o[2]), int(o[3])) not in weg]:
        raise SystemExit(f'Nicht zu erreichen: {fehlt}')

    j = json.loads((WURZEL / 'content/party/nachtexpress/figuren.json').read_text(encoding='utf-8'))
    figuren = list(NEUE)
    for id_, (rolle, platz) in ROLLEN.items():
        f = next(x for x in alle(j) if x['id'] == id_)
        figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                       | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
    detektiv = {k: v for k, v in j['detektiv'].items() if k not in ('auftrag', 'tatnacht')} | {'startRoom': 'strasse_paris', 'ermittlungsOrt': 'strassenmitte', 'coordinates': {'x': 14.5, 'y': 18.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, inhalt in {
        'raeume.json': {
            'settingId': 'paris', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 30, 'hoehe': 22},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_paris', 'art': 'elektrisch', 'name': 'Lampen und Laternen', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'paris', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'paris', 'hinweis': 'Eine schmale Straße in Paris, im Dezember.', 'aussen': ['strasse_paris'], 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'paris', 'schauplatz': 'Paris, Rue de la Lune', 'datum': 'Mittwoch, 16. Dezember 1931', 'darstellung': {
            'palette': {'background': '#0b0d14', 'floor': '#6a5f63', 'floorAlt': '#5d5357', 'wall': '#3b3a4c', 'wallTop': '#5f5d75', 'trim': '#c9b27c',
                        'accent': '#d8a24a', 'light': '#ffe2b0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#161a24'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.72, 'nachtLicht': 0.1, 'ratsraum': 'cafe', 'vorlage': 'content/scenarios/nachtexpress.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(inhalt, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
