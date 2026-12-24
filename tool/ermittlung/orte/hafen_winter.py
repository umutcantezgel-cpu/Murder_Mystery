#!/usr/bin/env python3
"""Baut den Ort „Hafen im Winter“: die Landungsbrücken an den kürzesten Tagen des Jahres.

Es ist der Hafen aus dem April, nur liegt jetzt Schnee. Auf dem Speicher schläft eine Schulklasse auf Teppichen,
am Kai steht ein Weihnachtsbaum, und wo der gelbe Briefkasten war, sind vier Löcher (der Kasten fehlt nur, solange das
Kapitel es will, siehe `verborgen=` in FORMAT.md). Unter der Barkasse liegt am Ende das Deck eines Frachters.

    python3 tool/ermittlung/orte/hafen_winter.py
"""
from detektei import ding, person, raum, tuer
from hafen import EINRICHTUNG, NEUE, ORTE, RAEUME, TUEREN, kleidung
from pruefung import bekannte, schreibe_ort

# Kennung -> Merkmale und Beschreibung im Dezember
BESCHREIBUNG = {
    'grussstation': (['Mikrofon am Fenster', 'Scheinwerfer', 'Liste für morgen'], 'Jedes Schiff wird begrüßt, auch im Schneetreiben. Seit April antworten alle. Man hört es bis in die Wartehalle.'),
    'lotsenstube': (['drei Kojen', 'Ofen', 'Karten vom Fluss'], 'Der wärmste Raum im Hafen. Auf dem Ofen trocknen Handschuhe, und keiner gehört zu einem anderen.'),
    'speicherboden': (['Schlaflager', 'Teppichrollen', 'Winde im Giebel'], 'Achtundzwanzig Schlafsäcke auf neun Teppichen. Es riecht nach Pfeffer, Tee und Socken.'),
    'zollstube': (['Stempel', 'Regal mit Beschlagnahmtem', 'Papagei'], 'Neun Stempel und ein Papagei mit einer sehr kleinen Weihnachtsmütze. Er hat sie nicht selbst gewählt.'),
    'wartehalle': (['Anzeigetafel', 'Palme mit Lichterkette', 'Telefonzelle'], 'Die Tafel klappert, die Heizung auch. Jemand hat der Palme eine Lichterkette umgehängt, und sie trägt es mit Fassung.'),
    'fischbude': (['Theke', 'Bratpfanne', 'Topf mit Suppe'], 'Offen ab vier Uhr früh, im Dezember auch bis Mitternacht. Über der Theke steht: „Fragen Sie nicht. Es ist Hering.“'),
    'rundfahrtbuero': (['Schlüsselbrett', 'Fahrtenbuch', 'Haken für die Jacke'], 'Am Schlüsselbrett hängen zwölf Schlüssel an zwölf Haken. So ordentlich war es hier noch nie.'),
    'werkstatt_hafen': (['Schiffsschraube', 'Farbtöpfe', 'Werkzeugwand'], 'Es riecht nach Farbe und kaltem Eisen. An der Wand hat jedes Werkzeug seinen Umriss, damit man merkt, was fehlt.'),
    'kai': (['Weihnachtsbaum', 'Poller mit Schnee', 'Möwen'], 'Schnee auf den Pollern, Lichter in den Pfützen. Die Möwen sehen aus, als hätten sie sich das anders vorgestellt.'),
    'ponton': (['Anlegestellen', 'Eis an den Ketten', 'Pegeluhr'], 'Der Boden hebt und senkt sich, und das Eis an den Ketten klingelt dazu. Es ist sehr leise und hört nicht auf.'),
    'barkasse': (['Steuerstand', 'Plane über den Bänken', 'Schiffsglocke'], 'Die „Frieda“ ist winterfest. Alles ist aufgeräumt, geölt und zugedeckt, wie bei jemandem, der verreist.'),
}
FRACHTER = raum('frachtschiff', 'Deck der „Esperanza“', 16, 27, 22, 6, 'planks', ['Reling', 'Ladeluken', 'Lotsenleiter'],
                'Ein Deck so lang wie eine Straße. Von hier oben sieht der Hafen aus wie etwas, das man in die Tasche stecken könnte.')

UMBENANNT = {
    'hallengummibaum': 'Palme mit Lichterkette', 'budeneis': 'Kühlschrank mit vielen Zetteln', 'poller_2': 'Poller mit Möwe und Schnee', 'kaisaecke': 'Säcke mit Streusalz', 'teekiste_2': 'Teekiste mit Kakao',
    'teppich_1': 'Teppichrolle Nummer eins', 'teppich_2': 'Teppichrolle Nummer zwei', 'teppich_3': 'Teppichrolle Nummer drei', 'teppich_4': 'Teppichstapel, sehr alt', 'fruehstueck': 'Klapptisch unter einer Plane', 'hallenkoffer': 'Berg aus Rucksäcken',
    'werkbank_boot': 'Werkbank mit Schraubenschlüsseln', 'speicherwaage': 'Große Waage für Teppiche',
}
WEG = {'teppichtisch', 'teppichtisch_2', 'pfeffer_2'}
NEU = [
    # Speicherboden
    ding('lager_milo', 'Schlaflager am Giebel', 'bed', 22, 3), ding('lager_jette', 'Schlaflager neben den Teekisten', 'bed', 26, 3), ding('lager_3', 'Schlaflager in der Mitte', 'bed', 24, 5), ding('lager_4', 'Schlaflager an der Winde', 'bed', 28, 4),
    ding('lager_5', 'Schlaflager am Pfeffer', 'bed', 32, 3), ding('lager_6', 'Schlaflager unter der Lampe', 'bed', 22, 6), ding('teetisch', 'Kleiner Tisch mit Rahimis Kanne', 'table', 27, 6), ding('teestuhl', 'Heins alter Stuhl', 'chair', 26, 6),
    # Kai
    ding('kaibaum', 'Christbaum auf dem Kai', 'tree', 19, 17), ding('vier_loecher', 'Vier Löcher im Pflaster', 'puddle', 5, 15, False), ding('schneehaufen_kai', 'Schneehaufen', 'crate', 8, 15), ding('schneehaufen_kai_2', 'Schneehaufen mit Möwenspuren', 'crate', 28, 15),
    ding('sackkarre', 'Sackkarre', 'crate', 24, 15),
    # Ponton
    ding('eisscholle', 'Schneehaufen am Geländer', 'crate', 7, 21),
    # Werkstatt
    ding('werkzeugwand', 'Werkzeugschrank mit lauter Umrissen', 'cabinet', 34, 8),
    # Deck der Esperanza
    ding('ladeluke_1', 'Ladeluke', 'crate', 21, 29), ding('ladeluke_2', 'Ladeluke', 'crate', 22, 29), ding('ladeluke_3', 'Zweite Ladeluke', 'crate', 27, 29), ding('ladeluke_4', 'Zweite Ladeluke', 'crate', 28, 29),
    ding('deckswinde', 'Seilwinde mit Kabeltrommel', 'crate', 33, 28), ding('trosse', 'Kabeltrommel mit Trosse', 'crate', 25, 27), ding('kisten_deck_1', 'Kisten nach Valparaíso', 'crate', 18, 31), ding('kisten_deck_2', 'Kisten nach Valparaíso', 'crate', 19, 31),
    ding('kisten_deck_3', 'Säcke mit Post', 'crate', 24, 32), ding('rettungsring_deck', 'Rettungsring mit langer Leine', 'cabinet', 17, 27), ding('schiffsglocke_deck', 'Schiffsglocke', 'cabinet', 35, 27), ding('deckslampe_1', 'Deckslampe', 'party_laterne', 20, 27),
    ding('deckslampe_2', 'Deckslampe', 'party_laterne', 31, 32), ding('steuerhaus', 'Steuerstand mit dem Rad', 'desk', 36, 30),
]
TUER_NEU = [tuer('lotsenleiter', 'Lotsenleiter', 'barkasse', 'frachtschiff', 29, 26, 'Leiter aus Holz und Tau')]
ORTE_WEG = {'am_teppichtisch', 'an_den_teppichen'}
ORTE_NEU = [
    ('am_teetisch', 'speicherboden', 27.5, 5.5, 'an Rahimis Teetisch'), ('an_milos_lager', 'speicherboden', 23.5, 3.5, 'an Milos Schlafplatz'), ('an_jettes_lager', 'speicherboden', 26.5, 4.5, 'an Jettes Schlafplatz'), ('speichermitte', 'speicherboden', 25.5, 4.5, 'mitten im Schlaflager'),
    ('an_den_rollen', 'speicherboden', 21.5, 2.5, 'an den Teppichrollen'),
    ('an_den_loechern', 'kai', 5.5, 16.5, 'an den vier Löchern'), ('am_kaibaum', 'kai', 18.5, 18.5, 'am Weihnachtsbaum'), ('an_der_karre', 'kai', 24.5, 16.5, 'an der Sackkarre'), ('kai_reihe_1', 'kai', 8.5, 18.5, 'vorn am Kai, links'), ('kai_reihe_2', 'kai', 10.5, 18.5, 'vorn am Kai'), ('kai_reihe_3', 'kai', 13.5, 18.5, 'vorn am Kai, rechts'),
    ('an_der_werkzeugwand', 'werkstatt_hafen', 34.5, 9.5, 'an der Werkzeugwand'),
    ('an_der_plane', 'barkasse', 28.5, 24.5, 'an der Plane'), ('unter_der_leiter', 'barkasse', 29.5, 23.5, 'unten an der Lotsenleiter'),
    ('an_der_reling_schiff', 'frachtschiff', 28.5, 27.5, 'oben an der Reling'), ('an_der_deckswinde', 'frachtschiff', 32.5, 29.5, 'an der Winde auf dem Deck'), ('am_steuerhaus', 'frachtschiff', 35.5, 29.5, 'vor dem Steuerhaus'), ('deckmitte', 'frachtschiff', 24.5, 30.5, 'mitten auf dem Deck'),
]

ROLLEN = {
    'arne': ('Hat die „Frieda“ abgegeben', 'an_der_reling_schiff'), 'wiebke': ('Hat bis Mitternacht offen', 'hinter_der_theke'), 'tjark': ('Wartet auf ein Ergebnis', 'am_farbregal'), 'ohlsen': ('Hafenaufsicht', 'an_der_pegeluhr'),
    'hein': ('Fährt samstags', 'am_lotsenofen'), 'rahimi': ('Teppiche, Tee und achtundzwanzig Gäste', 'am_teetisch'), 'kapitaenin': ('Begrüßt die Schiffe', 'am_grusspult'), 'zoellner': ('Zoll', 'hinter_dem_zoll'),
}
# Bei dieser Kälte trägt sie ihre Post warm.
POST = person('behn', 'Frau Behn', 'Inken Behn', 34, 'w', 'Leert elf Kästen am Tag', 'am_wegweiser',
              {'haut': '#f0c9ab', 'haar': '#a5522d', 'kopf': 'cap', 'statur': 'normal', 'schnitt': 'suit'}, '#E3B21C', 'Postgelb',
              'Hat noch nie einen Brief zu spät geleert. Sie hat auch noch nie einen Kasten verloren.') | kleidung('Gelbe Postjacke, dicker Schal', 'Umhängetasche')
BEKANNTE = [
    ('milo', 'hanghaus_martin', 'Dreizehn, auf Klassenfahrt', 'hallenmitte'), ('jette', 'schule', 'Sieben b', 'an_der_anzeige'), ('nuri', 'schule', 'Klassensprecher und Protokoll', 'am_fenster_halle'), ('carla', 'schule', 'Sieben b', 'unter_der_hallenuhr'),
    ('bo', 'schule', 'Sieben b', 'am_fahrschein'), ('oskar', 'schule', 'Sieben b', 'an_der_telefonzelle'), ('kessler', 'schule', 'Klassenlehrer der sieben b', 'auf_der_gruenen_bank'), ('walter', 'hanghaus_martin', 'Zweite Aufsicht', 'an_den_schliessfaechern'),
    ('brenner', 'hanghaus_martin', 'Milos Mutter', 'am_heck'), ('marlies', 'hafen', 'Zum zweiten Mal in Hamburg', 'am_schiffsbuch'), ('enzo', 'hafen', 'Hat ein Licht dabei', 'am_blinker'),
]


def main():
    raeume = [{**r, 'features': BESCHREIBUNG[r['id']][0], 'beschreibung': BESCHREIBUNG[r['id']][1]} for r in RAEUME] + [FRACHTER]
    einrichtung = [{**e, 'name': UMBENANNT.get(e['id'], e['name'])} for e in EINRICHTUNG if e['id'] not in WEG] + NEU
    orte = [o for o in ORTE if o[0] not in ORTE_WEG] + ORTE_NEU
    # Der Satz über die Person gehört in den April und bleibt dort.
    hafenleute = [{k: v for k, v in f.items() if k != 'motiveAndConflict'} | {'roleTitle': ROLLEN[f['id']][0], 'ermittlungsOrt': ROLLEN[f['id']][1]} for f in NEUE]
    schreibe_ort(
        'hafen_winter', raster=(40, 34), raeume=raeume, tueren=TUEREN + TUER_NEU, einrichtung=einrichtung, orte=orte, figuren=hafenleute + [POST] + bekannte(BEKANNTE), start='hallenmitte',
        licht='Lampen am ganzen Hafen',
        welt={'hinweis': 'Landungsbrücken in Hamburg, in der längsten Nacht des Jahres.', 'aussen': ['kai', 'ponton', 'barkasse', 'frachtschiff'], 'kulisse': 'hafen'},
        setting={'schauplatz': 'Die Landungsbrücken im Schnee', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#090d15', 'floor': '#66594b', 'floorAlt': '#5a4e42', 'wall': '#2f424d', 'wallTop': '#4a616c', 'trim': '#c79a5a',
                        'accent': '#e8b04c', 'light': '#ffdcab', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#131c26'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.70, 'nachtLicht': 0.12, 'ratsraum': 'wartehalle', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
