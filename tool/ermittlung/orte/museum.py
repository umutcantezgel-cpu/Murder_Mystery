#!/usr/bin/env python3
"""Baut den Ort „Museum bei Nacht“: Karte und Personen für das Archivkapitel nach dem roten Siegel.

Der Rundgang führt im Kreis: Eingangshalle, Tal des Mondes, Uhren, Dinge ohne Namen,
Wächterstube. Darunter liegen Werkstatt, Depot und Lieferhof.

    python3 tool/ermittlung/orte/museum.py
"""
import json
from pathlib import Path

from detektei import AUS_AKTEN, WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/museum'

RAEUME = [
    raum('tal', 'Saal zwei, Tal des Mondes', 1, 1, 12, 7, 'planks', ['Nachbau eines Grabungszelts', 'Steintür aus Gips', 'Glasvitrine'],
         'Ein halbes Zelt, eine Tür aus Gips und echter Sand in Säcken. An der Decke hängt ein Mond aus Pappe.'),
    raum('uhren', 'Saal drei, Die Uhren', 14, 1, 8, 7, 'parquet', ['zwölf Standuhren', 'Vitrinen mit Taschenuhren'],
         'Vierzig Uhren, und alle gehen. Man hört erst eine, dann alle und nach einer Weile keine mehr.'),
    raum('dinge', 'Saal fünf, Dinge ohne Namen', 23, 1, 8, 7, 'carpet', ['fünf Vitrinen', 'ein leeres Samtkissen', 'Pinnwand mit Leihgaben'],
         'Hier steht alles, von dem niemand mehr weiß, wozu es gut war. Auf den Schildern steht nur eine Nummer.'),
    raum('halle', 'Eingangshalle', 11, 9, 10, 6, 'checker', ['Kasse', 'Pult mit dem Besucherbuch', 'Regal mit den Hörern'],
         'Schachbrettfliesen, eine Kasse ohne Kundschaft und ein Tannenbaum, der noch im Netz steckt.'),
    raum('wache', 'Wächterstube', 22, 9, 9, 6, 'planks', ['Radio', 'Schlüsselschrank', 'Ohrensessel'],
         'Ein Sessel, ein Radio und ein Teekessel. An der Wand hängen sechzig Schlüssel, und jeder hat einen eigenen Haken.'),
    raum('werkstatt', 'Werkstatt', 1, 9, 9, 6, 'linoleum', ['Zeichentisch', 'Regal mit Leim', 'Schneiderpuppe'],
         'Es riecht nach Leim und Bienenwachs. Auf dem Tisch liegt ein Teller, der seit neun Jahren trocknet.'),
    raum('depot', 'Depot', 1, 16, 12, 6, 'stone', ['Regale mit Scherben', 'ein kleiner Schreibtisch', 'Kisten unter Tüchern'],
         'Der Keller. Hier liegt alles, was keinen Platz in den Sälen hat. Also fast alles.'),
    raum('lieferhof', 'Lieferhof', 14, 16, 17, 6, 'snow', ['Rampe', 'Hoftor', 'alter Lieferwagen'],
         'Frischer Schnee, zwei Laternen und eine Rampe. Der Lieferwagen des Museums hat seit Jahren keine Räder mehr.'),
]

TUEREN = [
    tuer('tal_tuer', 'Durchgang zum Tal des Mondes', 'halle', 'tal', 12, 8, 'hoher Durchgang'),
    tuer('uhren_tuer', 'Durchgang zu den Uhren', 'halle', 'uhren', 17, 8, 'hoher Durchgang'),
    tuer('tal_uhren', 'Bogen zwischen Saal zwei und drei', 'tal', 'uhren', 13, 4, 'Bogen'),
    tuer('uhren_dinge', 'Bogen zwischen Saal drei und fünf', 'uhren', 'dinge', 22, 4, 'Bogen'),
    tuer('dinge_wache', 'Tapetentür', 'dinge', 'wache', 27, 8, 'schmale Tapetentür', quietscht=True),
    tuer('wache_tuer', 'Tür zur Wächterstube', 'halle', 'wache', 21, 11, 'Tür mit Guckloch'),
    tuer('werkstatt_tuer', 'Werkstatttür', 'halle', 'werkstatt', 10, 11, 'Tür mit Milchglas'),
    tuer('depot_tuer', 'Kellertür zum Depot', 'werkstatt', 'depot', 5, 15, 'schwere Kellertür', quietscht=True),
    tuer('rampe_tuer', 'Rampentür', 'depot', 'lieferhof', 13, 18, 'breites Rolltor'),
    tuer('hof_tuer', 'Hintertür', 'wache', 'lieferhof', 26, 15, 'Tür mit Riegel'),
]

EINRICHTUNG = [
    # Saal zwei: Tal des Mondes
    ding('steintuer', 'Steintür aus Gips', 'party_zinne', 3, 1),
    ding('zwiebelwand', 'Wandbild mit den Zwiebeln', 'party_zinne', 6, 1),
    ding('waechter_gips', 'Wächter aus Gips', 'statue', 1, 1),
    ding('grammophon', 'Grammophon', 'cabinet', 9, 1),
    ding('zeltbett', 'Feldbett aus dem Lager', 'bed', 1, 4),
    ding('zeltpult', 'Zeichentisch von Clara Winterfeld', 'table', 3, 5),
    ding('klappstuhl', 'Klappstuhl des Professors', 'chair', 5, 5),
    ding('briefvitrine', 'Vitrine mit vielen Kleinigkeiten', 'cabinet', 8, 5),
    ding('knopfvitrine', 'Vitrine mit vierhundert Knöpfen', 'cabinet', 11, 1),
    ding('sandsieb', 'Sandsieb', 'crate', 1, 7),
    ding('sandsaecke', 'Säcke mit echtem Sand', 'crate', 2, 7),
    ding('krug_vier', 'Tonkrug Nummer vier', 'crate', 5, 7),
    ding('zeltlampe', 'Lampe im Zelt', 'lamp', 4, 3),
    # Saal drei: Uhren
    *[ding(f'uhr_{i}', name, 'clock', x, y) for i, (name, x, y) in enumerate([
        ('Standuhr aus dem Rathaus', 14, 1), ('Standuhr mit Schiff', 15, 1), ('Standuhr mit Mond', 16, 1), ('Standuhr des Bäckers', 17, 1),
        ('Standuhr ohne Türchen', 18, 1), ('Standuhr mit Kuckuck', 19, 1), ('Standuhr aus dem Bahnhof', 20, 1), ('Standuhr der Schule', 21, 1),
        ('Schmale Standuhr', 21, 6), ('Dicke Standuhr', 14, 6)], 1)],
    ding('taschenuhren', 'Vitrine mit Taschenuhren', 'cabinet', 16, 4),
    ding('wecker', 'Vitrine mit Weckern', 'cabinet', 19, 4),
    ding('uhrensessel', 'Sessel für Leute mit Zeit', 'armchair', 19, 7),
    # Saal fünf: Dinge ohne Namen
    ding('ding_eins', 'Vitrine eins', 'cabinet', 24, 1),
    ding('ding_zwei', 'Vitrine zwei', 'cabinet', 26, 1),
    ding('ding_drei', 'Vitrine drei', 'cabinet', 28, 1),
    ding('ding_vier', 'Vitrine vier', 'cabinet', 30, 1),
    ding('ding_fuenf', 'Vitrine fünf', 'cabinet', 30, 4),
    ding('kissen_siebzehn', 'Samtkissen Nummer siebzehn', 'table', 26, 4),
    ding('pinnwand_leih', 'Pinnwand mit Leihgaben', 'cabinet', 23, 6),
    ding('farn_dinge', 'Farn', 'plant', 30, 7),
    # Eingangshalle
    ding('kasse', 'Kasse', 'counter', 14, 9),
    ding('hoererregal', 'Regal mit den Hörern', 'cabinet', 15, 9),
    ding('garderobe', 'Garderobe', 'jackenstaender', 19, 9, darstellung='wardrobe'),
    ding('besucherbuch', 'Pult mit dem Besucherbuch', 'desk', 18, 12),
    ding('bank_halle', 'Bank für müde Füße', 'party_bank', 12, 14),
    ding('tannenbaum', 'Tannenbaum im Netz', 'plant', 20, 14),
    ding('eingang', 'Eingangstür', 'party_tor', 16, 14),
    # Wächterstube
    ding('schluesselschrank', 'Schlüsselschrank', 'cabinet', 22, 9),
    ding('radio', 'Kommode mit dem Radio', 'cabinet', 24, 9),
    ding('kochplatte', 'Kochplatte mit Teekessel', 'party_herd', 29, 9),
    ding('wachtisch', 'Tisch mit dem Wachbuch', 'desk', 25, 12),
    ding('wachstuhl', 'Stuhl des Wächters', 'chair', 25, 13),
    ding('ohrensessel', 'Ohrensessel', 'armchair', 29, 12),
    ding('mitschnitt', 'Tisch mit dem Tonbandgerät', 'table', 30, 11),
    ding('stiefelplatz', 'Abtreter für Stiefel', 'rug', 26, 14, False),
    ding('wachlampe', 'Stehlampe', 'lamp', 30, 14),
    # Werkstatt
    ding('leimregal', 'Regal mit Leim und Papier', 'bookshelf', 2, 9),
    ding('werkbank', 'Werkbank', 'table', 5, 9),
    ding('puppe', 'Schneiderpuppe', 'statue', 9, 9),
    ding('zeichentisch', 'Großer Zeichentisch', 'table', 4, 12),
    ding('zeichenstuhl', 'Hocker', 'chair', 4, 13),
    ding('waschbecken', 'Waschbecken', 'sink', 8, 9),
    ding('kartons', 'Pappkartons', 'crate', 9, 14),
    ding('zeichenlampe', 'Lampe über dem Zeichentisch', 'lamp', 1, 12),
    # Depot
    *[ding(f'scherbenregal_{i}', f'Regal mit Scherben, {n}', 'bookshelf', x, 16) for i, (n, x) in enumerate([('A bis F', 1), ('G bis M', 3), ('N bis S', 7), ('T bis Z', 9)], 1)],
    ding('claras_tisch', 'Kleiner Schreibtisch', 'desk', 2, 20),
    ding('claras_stuhl', 'Stuhl mit Kissen', 'chair', 2, 21),
    ding('claras_lampe', 'Alte Lampe', 'lamp', 1, 20),
    ding('tuch_1', 'Etwas Großes unter einem Tuch', 'crate', 7, 21),
    ding('tuch_2', 'Etwas Kleines unter einem Tuch', 'crate', 8, 21),
    ding('kartenroehren', 'Kartenröhren', 'crate', 11, 16),
    ding('packstroh', 'Kiste mit Packstroh', 'crate', 11, 21),
    # Lieferhof
    ding('museumswagen', 'Lieferwagen des Museums, ohne Räder', 'car', 28, 20),
    ding('hoflaterne_1', 'Hoflaterne', 'party_laterne', 17, 16),
    ding('hoflaterne_2', 'Hoflaterne', 'party_laterne', 24, 21),
    ding('hofbank', 'Bank an der Mauer', 'party_bank', 20, 16),
    ding('hoftor', 'Hoftor', 'party_tor', 18, 21),
    ding('tanne_1', 'Verschneite Tanne', 'tree', 30, 16),
    ding('busch_1', 'Verschneiter Buchsbaum', 'bush', 14, 21),
    ding('busch_2', 'Verschneiter Buchsbaum', 'bush', 22, 21),
    ding('altpapier', 'Altpapier', 'crate', 15, 16),
]

ORTE = [
    ('an_der_kasse', 'halle', 14.5, 10.5, 'an der Kasse'),
    ('hinter_der_kasse', 'halle', 13.5, 9.5, 'hinter der Kasse'),
    ('am_hoererregal', 'halle', 15.5, 10.5, 'am Regal mit den Hörern'),
    ('am_besucherbuch', 'halle', 17.5, 12.5, 'am Besucherbuch'),
    ('am_eingang', 'halle', 16.5, 13.5, 'am Eingang'),
    ('hallenmitte', 'halle', 15.5, 12.5, 'mitten in der Halle'),
    ('an_der_hallenbank', 'halle', 13.5, 13.5, 'an der Bank'),
    ('an_der_steintuer', 'tal', 3.5, 2.5, 'vor der Steintür'),
    ('an_der_zwiebelwand', 'tal', 6.5, 2.5, 'vor dem Wandbild'),
    ('an_der_briefvitrine', 'tal', 8.5, 6.5, 'an der Glasvitrine'),
    ('im_zelt', 'tal', 3.5, 6.5, 'im halben Zelt'),
    ('talmitte', 'tal', 10.5, 4.5, 'im Tal des Mondes'),
    ('uhrenmitte', 'uhren', 17.5, 5.5, 'zwischen den Uhren'),
    ('an_der_rathausuhr', 'uhren', 14.5, 2.5, 'vor der Rathausuhr'),
    ('an_den_weckern', 'uhren', 19.5, 5.5, 'an den Weckern'),
    ('am_uhrensessel', 'uhren', 18.5, 6.5, 'am Sessel'),
    ('am_kissen', 'dinge', 26.5, 5.5, 'am leeren Samtkissen'),
    ('an_den_dingen', 'dinge', 27.5, 2.5, 'vor den Vitrinen'),
    ('an_der_pinnwand', 'dinge', 24.5, 6.5, 'an der Pinnwand'),
    ('am_wachtisch', 'wache', 24.5, 13.5, 'am Tisch mit dem Wachbuch'),
    ('am_wachradio', 'wache', 24.5, 10.5, 'am Radio'),
    ('am_teekessel', 'wache', 28.5, 10.5, 'am Teekessel'),
    ('am_ohrensessel', 'wache', 28.5, 12.5, 'am Ohrensessel'),
    ('am_mitschnitt', 'wache', 29.5, 11.5, 'am Tonbandgerät'),
    ('am_schluesselschrank', 'wache', 22.5, 10.5, 'am Schlüsselschrank'),
    ('an_der_hintertuer', 'wache', 26.5, 13.5, 'an der Hintertür'),
    ('am_zeichentisch', 'werkstatt', 5.5, 12.5, 'am Zeichentisch'),
    ('an_der_werkbank', 'werkstatt', 5.5, 10.5, 'an der Werkbank'),
    ('an_der_puppe', 'werkstatt', 8.5, 10.5, 'an der Schneiderpuppe'),
    ('am_kleinen_tisch', 'depot', 3.5, 20.5, 'am kleinen Schreibtisch'),
    ('an_den_scherben', 'depot', 5.5, 17.5, 'zwischen den Regalen'),
    ('am_haken', 'depot', 10.5, 17.5, 'an der Wand mit dem schwarzen Bild'),
    ('depotmitte', 'depot', 7.5, 19.5, 'mitten im Depot'),
    ('an_der_rampe', 'lieferhof', 14.5, 18.5, 'an der Rampe'),
    ('am_hoftor', 'lieferhof', 18.5, 20.5, 'am Hoftor'),
    ('an_der_hofbank', 'lieferhof', 21.5, 17.5, 'an der Bank'),
    ('am_museumswagen', 'lieferhof', 27.5, 19.5, 'am alten Lieferwagen'),
    ('hofmitte', 'lieferhof', 20.5, 18.5, 'mitten im Lieferhof'),
]

NEUE = [
    person('nachtweih', 'Herr Nachtweih', 'Jupp Nachtweih', 63, 'm', 'Der Nachtwächter', 'an_der_kasse',
           {'haut': '#e9c6a8', 'haar': '#8f8a86', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#3F6C8F', 'Nachtblau',
           'Bewacht das Museum seit einunddreißig Jahren und grüßt jedes Stück einzeln.'),
]
ROLLEN = {'fatma': ('Papier und Schnitt', 'am_zeichentisch'), 'can': ('Wartet im Hof', 'an_der_hofbank'), 'merle': ('Alte Akten', 'hallenmitte')}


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

    figuren = list(NEUE)
    for akte, id_, _, _ in AUS_AKTEN:
        if id_ in ROLLEN:
            j = json.loads((WURZEL / f'content/party/{akte}/figuren.json').read_text(encoding='utf-8'))
            f = next(x for x in alle(j) if x['id'] == id_)
            rolle, platz = ROLLEN[id_]
            figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                           | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
    detektiv = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))['detektiv']
    detektiv |= {'startRoom': 'halle', 'ermittlungsOrt': 'am_eingang', 'coordinates': {'x': 16.5, 'y': 13.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'museum', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 32, 'hoehe': 23},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_museum', 'art': 'elektrisch', 'name': 'Nachtlicht im ganzen Haus', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'museum', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'museum', 'hinweis': 'Kleines Stadtmuseum am Markt.', 'aussen': ['lieferhof'], 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'museum', 'schauplatz': 'Das Stadtmuseum bei Nacht', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#070a10', 'floor': '#5b4a3d', 'floorAlt': '#4f4035', 'wall': '#23343d', 'wallTop': '#3a5058', 'trim': '#a88a55',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#10161d'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.72, 'nachtLicht': 0.1, 'ratsraum': 'halle', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
