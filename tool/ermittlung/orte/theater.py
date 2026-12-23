#!/usr/bin/env python3
"""Baut den Ort „Kammerspiele am Markt“: Karte und Personen für das Archivkapitel nach dem Sendeschluss.

Oben die Bühne mit dem Bild zu „Frau Holle“, davor ohne Wand der Saal mit hundertelf Plätzen, unten das
Foyer. Links liegen Garderobe, Unterbühne und Fundus übereinander: Man kommt also hinter dem
Publikum herum von der Bühne ins Foyer. Rechts Seitenbühne, Lichtraum und der Marktplatz.

    python3 tool/ermittlung/orte/theater.py
"""
import json
from pathlib import Path

from detektei import AUS_AKTEN, WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/theater'

RAEUME = [
    raum('garderobe', 'Künstlergarderobe', 1, 1, 7, 6, 'carpet', ['Schminktisch mit Glühbirnen', 'Sofa', 'Papierkorb'],
         'Ein Spiegel mit elf Glühbirnen, von denen neun wollen. An der Wand hängen die Fotos aller, die hier schon Lampenfieber hatten.'),
    raum('buehne', 'Bühne', 9, 1, 14, 6, 'planks', ['Brunnen', 'Backofen', 'Bett der Frau Holle'],
         'Ein Brunnen, ein Backofen, ein Apfelbaum und ein Bett voller Federn. Davor steht ein Lesepult und wundert sich.'),
    raum('seitenbuehne', 'Seitenbühne', 24, 1, 9, 6, 'planks', ['Schneemaschine', 'Säcke voll Schnee', 'Requisitentisch'],
         'Hier wohnt der Schnee, in Säcken. Hier wohnen auch der Mond, zwei Gewitter und ein Apfel aus Gips.'),
    raum('unterbuehne', 'Unterbühne', 1, 8, 7, 7, 'stone', ['Matratze unter dem Brunnen', 'Treppe zum Souffleurkasten', 'Kisten'],
         'Niedrige Balken, eine Matratze und eine schmale Stiege. Man hört jeden Schritt von oben und niemanden von unten.'),
    raum('saal', 'Zuschauerraum', 9, 7, 14, 9, 'carpet', ['vier Reihen Samtsitze', 'Mittelgang'],
         'Hundertelf Plätze, roter Samt. Der Platz dreizehn quietscht, und alle Stammgäste wissen das.'),
    raum('lichtraum', 'Lichtraum', 24, 8, 9, 5, 'linoleum', ['Lichtpult', 'Fenster zum Saal', 'Tonbandgerät'],
         'Eine Kammer mit einem Fenster zum Saal. Von hier aus macht man Morgen, Abend und das, was dazwischen liegt.'),
    raum('fundus', 'Kostümfundus', 1, 16, 7, 7, 'planks', ['Kleiderstangen', 'Perücken', 'Nähtisch'],
         'Vierzig Jahre Prinzessinnen auf drei Stangen. Es riecht nach Mottenpulver und Applaus.'),
    raum('foyer', 'Foyer', 9, 17, 14, 6, 'checker', ['Kassenhäuschen', 'Pausengong', 'Münztelefon'],
         'Schachbrettboden, ein Kassenhäuschen und ein Münztelefon, das noch geht. Es weiß nur keiner mehr, wie.'),
    raum('markt', 'Marktplatz', 24, 14, 9, 9, 'snow', ['Laternen', 'Bank', 'Schaukasten'],
         'Frischer Schnee und zwei Laternen. Im Schaukasten hängt ein Plakat, auf dem Marlies sehr überrascht aussieht.'),
]

TUEREN = [
    tuer('garderobe_tuer', 'Tür zur Bühne', 'garderobe', 'buehne', 8, 3, 'Tür mit rotem Licht'),
    tuer('seiten_tuer', 'Gasse zur Seitenbühne', 'buehne', 'seitenbuehne', 23, 3, 'offene Gasse'),
    tuer('unter_tuer', 'Treppe unter die Bühne', 'garderobe', 'unterbuehne', 4, 7, 'schmale Treppe', quietscht=True),
    tuer('fundus_tuer', 'Tür zum Fundus', 'unterbuehne', 'fundus', 4, 15, 'niedrige Tür'),
    tuer('foyer_fundus', 'Tür „Nur für Personal“', 'fundus', 'foyer', 8, 19, 'Tür mit Schild'),
    {'id': 'saal_tuer', 'name': 'Saaltür', 'von': 'saal', 'nach': 'foyer', 'kacheln': [[15, 16], [16, 16]], 'art': 'gepolsterte Flügeltür', 'zustand': 'offen', 'quietscht': False},
    tuer('licht_tuer', 'Tür zum Lichtraum', 'saal', 'lichtraum', 23, 10, 'schmale Tür'),
    tuer('licht_seite', 'Leiter zur Seitenbühne', 'seitenbuehne', 'lichtraum', 28, 7, 'schmale Tür'),
    tuer('eingang_tuer', 'Eingang vom Markt', 'foyer', 'markt', 23, 19, 'Glastür mit Messinggriff'),
]

EINRICHTUNG = [
    # Garderobe
    ding('schminktisch', 'Schminktisch mit Glühbirnen', 'desk', 3, 1),
    ding('schminkstuhl', 'Stuhl vor dem Spiegel', 'chair', 3, 2),
    ding('schminktisch_2', 'Zweiter Schminktisch', 'desk', 5, 1),
    ding('garderobensofa', 'Durchgesessenes Sofa', 'sofa', 1, 4),
    ding('schreibplatz', 'Kleiner Tisch mit Schreibblock', 'desk', 6, 5),
    ding('schreibstuhl', 'Klappriger Stuhl', 'chair', 5, 5),
    ding('papierkorb', 'Korb für Papier', 'crate', 7, 6),
    ding('blumen', 'Blumen vom Intendanten', 'plant', 1, 1),
    ding('garderobenspiegel', 'Standspiegel', 'cabinet', 1, 6),
    ding('garderobenlampe', 'Stehlampe', 'lamp', 7, 1),
    # Bühne
    *[ding(f'himmel_{x}', 'Gemalter Himmel', 'cabinet', x, 1) for x in range(11, 21)],
    ding('brunnen', 'Alter Brunnen', 'party_brunnen', 12, 3),
    ding('backofen', 'Backofen aus dem Märchen', 'stove', 19, 2),
    ding('hollebett', 'Bett der Frau Holle', 'bed', 21, 2),
    ding('apfelbaum', 'Apfelbaum', 'tree', 9, 2),
    ding('lesepult', 'Lesepult', 'desk', 15, 4),
    ding('scheinwerfer_1', 'Scheinwerfer links', 'lamp', 10, 5),
    ding('scheinwerfer_2', 'Scheinwerfer rechts', 'lamp', 21, 5),
    *[ding(f'vorhang_{x}', 'Bühnenvorhang', 'cabinet', x, 6) for x in (9, 10, 11, 20, 21, 22)],
    ding('souffleurkasten', 'Souffleurkasten', 'crate', 16, 6),
    # Seitenbühne
    ding('schneemaschine', 'Schneemaschine', 'cabinet', 25, 1),
    ding('schneesack_1', 'Zwei Säcke voll Papierschnee', 'crate', 27, 1),
    ding('schneesack_2', 'Drei Säcke voll Papierschnee', 'crate', 28, 1),
    ding('requisiten', 'Tisch mit Requisiten', 'table', 31, 2),
    ding('seilzuege', 'Hebelbank für die Vorhänge', 'counter', 24, 5),
    ding('buehnenwerkbank', 'Werkbank', 'table', 30, 6),
    ding('goldeimer', 'Zwei Eimer mit Gold und Pech', 'crate', 32, 5),
    ding('kulissenkiste', 'Kiste mit Mond und Gewitter', 'crate', 32, 1),
    ding('seitenlampe', 'Arbeitslampe', 'lamp', 24, 1),
    # Unterbühne
    ding('matratze', 'Matratzenlager unter dem Brunnen', 'bed', 2, 9),
    ding('kastenstiege', 'Kiste mit Geräten für die Bühne', 'crate', 1, 8),
    ding('souffleurstuhl', 'Hocker der Souffleuse', 'seat', 7, 10),
    ding('souffleurbord', 'Kleines Bord mit Leselampe', 'cabinet', 7, 9),
    ding('unterkiste_1', 'Truhe mit altem Donner', 'crate', 1, 14),
    ding('unterkiste_2', 'Stapel leerer Kisten', 'crate', 2, 14),
    ding('kabel', 'Kabeltrommel', 'crate', 7, 14),
    ding('unterlampe', 'Kellerlampe', 'lamp', 1, 11),
    # Zuschauerraum: vier Reihen, dazwischen Platz zum Gehen
    *[ding(f'reihe_{n}_{x}', f'Reihe {wort}, rote Samtsitze', 'seat', x, y)
      for n, (wort, y) in enumerate([('eins', 9), ('zwei', 11), ('drei', 13), ('vier', 15)], 1) for x in (10, 11, 12, 13, 14, 17, 18, 19, 20, 21)],
    ding('wandlampe_1', 'Wandlampe', 'lamp', 9, 8),
    ding('wandlampe_2', 'Wandlampe', 'lamp', 22, 8),
    # Lichtraum
    ding('lichtpult', 'Lichtpult mit zwölf Reglern', 'desk', 25, 10),
    ding('lichtstuhl', 'Drehstuhl', 'chair', 26, 10),
    ding('tonbandtisch', 'Tisch mit dem Tonbandgerät', 'table', 30, 8),
    ding('filterregal', 'Regal mit Filmfolien', 'bookshelf', 32, 8),
    ding('ersatzlampen', 'Kiste mit Ersatzlampen', 'crate', 32, 12),
    ding('lichtlampe', 'Schwache Lampe', 'lamp', 24, 12),
    # Fundus
    ding('stange_1', 'Kleiderstange mit Prinzessinnen', 'wardrobe', 2, 18),
    ding('stange_2', 'Schrank mit Räuberkostümen', 'wardrobe', 3, 18),
    ding('stange_3', 'Schrank mit Königskostümen', 'wardrobe', 5, 18),
    ding('stange_4', 'Kleiderstange mit Hexen', 'wardrobe', 6, 18),
    ding('peruecken', 'Regal mit Perücken', 'bookshelf', 1, 16),
    ding('naehtisch', 'Nähtisch', 'table', 2, 21),
    ding('naehstuhl', 'Nähstuhl', 'chair', 3, 21),
    ding('schneiderpuppe', 'Schneiderpuppe', 'statue', 6, 22),
    ding('fundustruhe', 'Truhe mit Bärten', 'crate', 7, 22),
    ding('funduslampe', 'Lampe am Nähtisch', 'lamp', 1, 22),
    # Foyer
    ding('kasse', 'Kassenhäuschen', 'counter', 21, 21),
    ding('gong', 'Pausengong', 'cabinet', 18, 17),
    ding('telefon', 'Telefonzelle mit Münztelefon', 'cabinet', 9, 17),
    ding('foyergarderobe', 'Garderobe', 'wardrobe', 11, 17),
    ding('foyergarderobe_2', 'Garderobe', 'wardrobe', 12, 17),
    ding('kuchen', 'Tisch mit Schnittchen und Kuchen', 'table', 20, 17),
    ding('kuchen_2', 'Tisch mit Schnittchen und Kuchen', 'table', 21, 17),
    ding('bilderwand', 'Pinnwand mit Theaterfotos', 'cabinet', 13, 17),
    ding('foyersofa', 'Rotes Sofa', 'sofa', 11, 22),
    ding('foyersessel', 'Roter Sessel', 'armchair', 13, 22),
    ding('foyerpalme', 'Farn', 'plant', 9, 22),
    ding('stehtisch', 'Runder Tisch', 'table', 17, 21),
    ding('foyeruhr', 'Standuhr', 'clock', 22, 17),
    ding('foyerlampe_1', 'Messinglampe', 'lamp', 10, 17),
    ding('foyerlampe_2', 'Messinglampe', 'lamp', 19, 22),
    # Marktplatz
    ding('laterne_1', 'Laterne', 'party_laterne', 25, 15),
    ding('laterne_2', 'Laterne', 'party_laterne', 31, 20),
    ding('marktbank', 'Bank', 'party_bank', 28, 14),
    ding('schaukasten', 'Schaukasten mit dem Plakat', 'cabinet', 25, 17),
    ding('tanne', 'Verschneite Tanne', 'tree', 32, 14),
    ding('buchs_1', 'Verschneiter Buchsbaum', 'bush', 24, 22),
    ding('buchs_2', 'Verschneiter Buchsbaum', 'bush', 32, 22),
]

ORTE = [
    ('am_spiegel', 'garderobe', 4.5, 2.5, 'am Spiegel'),
    ('am_schreibblock', 'garderobe', 6.5, 4.5, 'am kleinen Tisch'),
    ('garderobenmitte', 'garderobe', 3.5, 4.5, 'in der Garderobe'),
    ('am_papierkorb', 'garderobe', 6.5, 6.5, 'am Papierkorb'),
    ('am_lesepult', 'buehne', 15.5, 3.5, 'am Lesepult'),
    ('am_brunnen', 'buehne', 13.5, 3.5, 'am Brunnen'),
    ('am_kasten', 'buehne', 17.5, 5.5, 'am Souffleurkasten'),
    ('buehnenmitte', 'buehne', 16.5, 3.5, 'mitten auf der Bühne'),
    ('am_ofen', 'buehne', 18.5, 3.5, 'am Backofen'),
    ('am_hollebett', 'buehne', 21.5, 3.5, 'am Bett der Frau Holle'),
    ('am_apfelbaum', 'buehne', 10.5, 3.5, 'am Apfelbaum'),
    ('an_der_schneemaschine', 'seitenbuehne', 25.5, 2.5, 'an der Schneemaschine'),
    ('an_den_hebeln', 'seitenbuehne', 25.5, 5.5, 'an den Vorhanghebeln'),
    ('an_den_requisiten', 'seitenbuehne', 30.5, 3.5, 'am Requisitentisch'),
    ('seitenmitte', 'seitenbuehne', 28.5, 3.5, 'auf der Seitenbühne'),
    ('unter_dem_brunnen', 'unterbuehne', 3.5, 9.5, 'unter dem Brunnen'),
    ('unter_dem_kasten', 'unterbuehne', 6.5, 11.5, 'unter dem Souffleurkasten'),
    ('unterbuehnenmitte', 'unterbuehne', 4.5, 11.5, 'unter der Bühne'),
    ('vor_reihe_eins', 'saal', 15.5, 8.5, 'vor der ersten Reihe'),
    ('im_mittelgang', 'saal', 15.5, 12.5, 'im Mittelgang'),
    ('in_reihe_drei', 'saal', 18.5, 12.5, 'vor Reihe drei'),
    ('in_reihe_zwei', 'saal', 12.5, 10.5, 'vor Reihe zwei'),
    ('in_reihe_vier', 'saal', 19.5, 14.5, 'vor Reihe vier'),
    ('an_der_saaltuer', 'saal', 16.5, 14.5, 'an der Saaltür'),
    ('am_lichtpult', 'lichtraum', 26.5, 11.5, 'am Lichtpult'),
    ('am_tonband', 'lichtraum', 30.5, 9.5, 'am Tonbandgerät'),
    ('am_saalfenster', 'lichtraum', 24.5, 9.5, 'am Fenster zum Saal'),
    ('an_den_stangen', 'fundus', 4.5, 19.5, 'an den Kleiderstangen'),
    ('am_naehtisch', 'fundus', 2.5, 20.5, 'am Nähtisch'),
    ('fundusmitte', 'fundus', 6.5, 20.5, 'im Fundus'),
    ('an_der_kasse', 'foyer', 20.5, 20.5, 'an der Kasse'),
    ('am_gong', 'foyer', 18.5, 18.5, 'am Pausengong'),
    ('am_telefon', 'foyer', 10.5, 18.5, 'am Münztelefon'),
    ('an_der_garderobe', 'foyer', 12.5, 18.5, 'an der Garderobe'),
    ('am_kuchen', 'foyer', 20.5, 18.5, 'am Kuchen'),
    ('am_foyersofa', 'foyer', 11.5, 21.5, 'am roten Sofa'),
    ('foyermitte', 'foyer', 15.5, 19.5, 'mitten im Foyer'),
    ('am_stehtisch', 'foyer', 16.5, 21.5, 'am runden Tisch'),
    ('an_der_bilderwand', 'foyer', 14.5, 18.5, 'an den Theaterfotos'),
    ('am_eingang', 'foyer', 22.5, 19.5, 'am Eingang'),
    ('auf_dem_markt', 'markt', 27.5, 18.5, 'auf dem Marktplatz'),
    ('am_schaukasten', 'markt', 26.5, 17.5, 'am Schaukasten'),
    ('vor_dem_theater', 'markt', 24.5, 19.5, 'vor dem Theater'),
]

NEUE = [
    person('sacht', 'Hannelore Sacht', 'Hannelore Sacht', 64, 'w', 'Die Souffleuse', 'am_kasten',
           {'haut': '#efcfb6', 'haar': '#b9b4ab', 'kopf': 'bun', 'statur': 'slim', 'schnitt': 'dress'}, '#6B7A8C', 'Taubengrau',
           'Flüstert seit achtunddreißig Jahren anderen Leuten ihre Sätze zu. Sie hat noch nie einen vergessen.'),
    person('pfannstiel', 'Herr Pfannstiel', 'Gero Pfannstiel', 58, 'm', 'Der Intendant', 'foyermitte',
           {'haut': '#ecc7a8', 'haar': '#3a2f2a', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#7A2C54', 'Pflaumenblau',
           'Leitet das Theater seit zwanzig Jahren und spricht auch die Regieanweisungen mit.'),
    person('krall', 'Herr Krall', 'Uwe Krall', 52, 'm', 'Der Bühnentechniker', 'an_der_schneemaschine',
           {'haut': '#dfb591', 'haar': '#7a5a38', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#4E6B52', 'Werkstattgrün',
           'Macht den Schnee selbst. Er unterscheidet elf Sorten.'),
    person('pia', 'Pia', 'Pia Lorch', 24, 'w', 'Goldmarie und Pechmarie', 'am_naehtisch',
           {'haut': '#f0cdb0', 'haar': '#e0b84a', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'dress'}, '#C9992E', 'Gold',
           'Spielt beide Schwestern gleichzeitig. Von links ist sie fleißig.'),
]
ROLLEN = {'fatma': ('Papier und Schnitt', 'an_der_bilderwand'), 'can': ('Nimmt alles auf', 'am_kuchen'), 'merle': ('Alte Akten', 'an_der_garderobe'),
          'walter': ('Der Zusteller', 'am_foyersofa')}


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

    lies = lambda ort: json.loads((ZIEL.parent / ort / 'figuren.json').read_text(encoding='utf-8'))
    detektei = lies('detektei')
    figuren = list(NEUE)
    figuren.append(next(f for f in detektei['figuren'] if f['id'] == 'marlies') | {'roleTitle': 'Heute Abend auf der Bühne', 'ermittlungsOrt': 'am_spiegel'})
    figuren.append(next(f for f in lies('bahnhof')['figuren'] if f['id'] == 'enzo') | {'roleTitle': 'Macht das Licht', 'ermittlungsOrt': 'am_lichtpult'})
    for akte, id_, _, _ in AUS_AKTEN:
        if id_ in ROLLEN:
            j = json.loads((WURZEL / f'content/party/{akte}/figuren.json').read_text(encoding='utf-8'))
            f = next(x for x in alle(j) if x['id'] == id_)
            rolle, platz = ROLLEN[id_]
            figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                           | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
    detektiv = detektei['detektiv'] | {'startRoom': 'foyer', 'ermittlungsOrt': 'am_eingang', 'coordinates': {'x': 22.5, 'y': 19.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'theater', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 34, 'hoehe': 24},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_theater', 'art': 'elektrisch', 'name': 'Lampen und Scheinwerfer', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [['buehne', 'saal']] + [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'theater', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'theater', 'hinweis': 'Kleines Theater am Markt.', 'aussen': ['markt'], 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'theater', 'schauplatz': 'Die Kammerspiele am Markt', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#0b0709', 'floor': '#5f3a2c', 'floorAlt': '#523125', 'wall': '#4a1f2a', 'wallTop': '#6e3340', 'trim': '#c49a4e',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#170f13'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.74, 'nachtLicht': 0.12, 'ratsraum': 'foyer', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
