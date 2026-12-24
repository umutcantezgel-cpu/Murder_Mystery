#!/usr/bin/env python3
"""Schauplatz „Burg Schartenfels im Juni“ für das zweite Buch der großen Geschichte.

Derselbe Grundriss wie im Gewölbe (content/party/gewoelbe), nur elf Kacheln weiter rechts. Links vom Hof liegt jetzt
der Zwinger im Gras, und unter der Burg der alte Wetterstollen: von der Speisekammer zur Zechenstube und, hinter einem
Spalt, durch den nur ein Kind passt, der Wasserstollen, der am Zwinger wieder ans Licht kommt.

    python3 tool/ermittlung/orte/burg_juni.py
"""
import json

from detektei import WURZEL, ding, person, raum, tuer
from hafen import kleidung
from pruefung import bekannte, schreibe_ort

BURG = WURZEL / 'content/party/gewoelbe'
RECHTS = 11

# Kennung -> Merkmale und Beschreibung im Juni
RAEUME = {
    'torhaus': (['Grünes Telefon', 'Schlüsselbrett', 'Sofa mit Wollsocken darunter'], 'Die Wohnung des Burgwarts. Ein Sofa, ein Ofen, ein Telefon, das nie klingelt, wenn er da ist. Das Bett ist so ordentlich, als hätte es heute Nacht frei gehabt.'),
    'hof': (['Bühne', 'Brunnen mit Geleucht', 'Klappstühle in Reihen'], 'Zwischen den alten Mauern stehen neue Klappstühle. Über dem Brunnen hängt die Grubenlampe. Sie ist aus.'),
    'wehrgang': (['dritte Zinne', 'Handyempfang', 'Dohlen'], 'Von hier sieht man bis nach Silberhau. An der dritten Zinne gibt es Empfang und meistens auch eine Dohle, die mithört.'),
    'hofebene': (['Schauvitrine', 'Hoftür', 'Toilette'], 'In der Schauvitrine liegt der Taler auf seinem Samt. Daneben ist ein runder Abdruck, wo seit gestern etwas anderes stehen sollte.'),
    'turm_absatz': (['Kunibert', 'Der kleine Ritter', 'Wendeltreppe'], 'Hier steht Kunibert, frisch geputzt, mit grünem Schal. Neben ihm steht der kleine Ritter. Niemand weiß genau, seit wann.'),
    'turm_fuss': (['Sicherungskasten', 'Holztruhe', 'Eisentür'], 'Der Fuß der Wendeltreppe. Vom Sicherungskasten laufen neue Kabel in drei Richtungen, alle beschriftet.'),
    'speisekammer': (['Regale', 'Kartoffelkisten', 'Kaffeedose'], 'Kühl und dunkel. Es riecht nach Kartoffeln, Seife und ein wenig nach Stein. Die Kaffeedose ist nicht an ihrem Platz.'),
    'kamin_gewoelbe': (['Ausstellung', 'Festtafel', 'Kamin'], '„Dreißig Jahre Burgwart“ steht auf einem Tuch. Darunter hängen alte Zeitungen, und in einer Vitrine liegt alles, was von der Grube übrig ist.'),
}
NEUE_RAEUME = [
    raum('zwinger', 'Zwinger', 1, 5, 10, 12, 'grass', ['Alter Apfelbaum', 'Bank', 'Ein Bach, der aus der Mauer kommt'],
         'Ein Streifen Gras zwischen zwei Mauern. Früher sollten sich hier Angreifer verlaufen. Heute wohnt hier ein Fuchs.'),
    raum('wasserstollen', 'Wasserstollen', 3, 18, 8, 11, 'gravel', ['Grubenwasser', 'Grubenhölzer', 'Eine Kiste als Tisch'],
         'Das Wasser läuft an der Wand entlang, so klar, dass man es erst hört und dann sieht. Hier hat jemand eine Decke, eine Kiste und sehr viele Wurstbrote.'),
    raum('kammer', 'Zechenstube', 12, 24, 8, 5, 'gravel', ['Lampenbrett mit acht Haken', 'Tisch aus Grubenholz', 'Ein Spalt im Fels'],
         'Hier haben die Bergleute gegessen, bevor es hinunterging. Der Tisch steht noch. Der Staub liegt überall gleich hoch, nur nicht auf einem Haken.'),
    raum('stollen', 'Wetterstollen', 21, 24, 12, 3, 'gravel', ['Grubenhölzer', 'Alte Lore', 'Kalte Luft'],
         'So niedrig, dass man höflich wird. Der Stollen hat früher der Grube Luft gebracht. Er atmet immer noch.'),
]

WEG = {f'tafel_sued_{i}' for i in range(4, 11)}
UMBENANNT = {'punschkessel': 'Kessel mit Erdbeerpunsch', 'regal_links': 'Regal mit Einmachgläsern', 'regal_rechts': 'Regal rechts neben der Eisentür'}
# Hier zählen die Kacheln schon mit dem Zwinger, also elf weiter rechts als im Winter.
NEU = [
    # Torhaus
    ding('torofen', 'Kleiner Ofen', 'stove', 12, 1), ding('torbett', 'Bett des Burgwarts', 'bed', 17, 3), ding('torsofa', 'Sofa im Torhaus', 'sofa', 12, 3),
    ding('tortelefon', 'Tisch mit dem Telefon', 'table', 15, 1), ding('schluesselbrett', 'Schlüsselbrett', 'cabinet', 17, 1),
    # Hof
    ding('festpult', 'Lesepult mit Mikrofon', 'desk', 23, 7), ding('mischpult', 'Mischpult vom Radio', 'table', 15, 9), ding('kabeltrommel', 'Kabeltrommel', 'barrel', 25, 9), ding('tuba', 'Tuba auf einem Stuhl', 'chair', 13, 7),
    *[ding(f'hofstuhl_{i}', 'Klappstuhl', 'chair', x, y) for i, (x, y) in enumerate([(20, 9), (21, 9), (23, 9), (20, 10), (21, 10), (23, 10)], 1)],
    *[ding(f'hoflicht_{i}', 'Mast mit Lichterkette', 'party_laterne', x, y) for i, (x, y) in enumerate([(12, 5), (12, 10), (25, 10), (19, 5)], 1)],
    ding('hofscheinwerfer', 'Scheinwerfer', 'lamp', 25, 7),
    # Zwinger
    ding('apfelbaum', 'Alter Apfelbaum', 'tree', 3, 7), ding('apfelbaum_2', 'Junger Apfelbaum', 'tree', 9, 13), ding('zwingerbank', 'Bank im Zwinger', 'party_bank', 7, 6), ding('zwingertonne', 'Regentonne', 'barrel', 10, 5),
    ding('fuchsbau', 'Hecke vor dem Fuchsbau', 'bush', 1, 12), ding('zwingerbeet_1', 'Kräuterbeet', 'party_beet', 1, 8), ding('zwingerbeet_2', 'Kräuterbeet', 'party_beet', 1, 9), ding('rosenstock', 'Rosen an der Mauer', 'bush', 9, 5),
    *[ding(f'bach_{i}', 'Bach', 'puddle', x, y, False) for i, (x, y) in enumerate([(5, 16), (4, 16), (3, 16), (2, 16), (1, 16), (1, 15)], 1)],
    # Turm
    ding('kleiner_ritter', 'Der kleine Ritter', 'statue', 28, 9),
    # Speisekammer
    ding('einmachregal', 'Regal mit Einmachgläsern', 'bookshelf', 29, 22),
    # Gewölbe
    ding('zeitungstafel', 'Pinnwand mit alten Zeitungen', 'cabinet', 15, 20), ding('grubenvitrine', 'Schauvitrine mit Sachen aus der Grube', 'cabinet', 17, 20), ding('grubenmodell', 'Tisch mit dem Modell der Grube', 'table', 19, 20),
    ding('zeichentafel', 'Pinnwand mit den Klopfzeichen', 'cabinet', 21, 20), ding('feldbett_1', 'Feldbett', 'bed', 24, 21), ding('feldbett_2', 'Feldbett', 'bed', 24, 16), ding('kuchentisch', 'Tisch mit Kuchen', 'table', 24, 14),
    # Wetterstollen
    *[ding(f'stempel_{i}', 'Grubenholz', 'crate', x, y) for i, (x, y) in enumerate([(23, 24), (23, 26), (26, 24), (26, 26), (29, 24), (29, 26)], 1)], ding('alte_lore', 'Lore mit Steinen', 'crate', 32, 26),
    # Zechenstube
    ding('lampenbrett', 'Lampenbrett mit acht Haken', 'cabinet', 16, 24), ding('stubentisch', 'Tisch aus Grubenholz', 'table', 16, 26), ding('stubenbank_1', 'Hocker', 'chair', 15, 26), ding('stubenbank_2', 'Hocker', 'chair', 17, 26),
    ding('stubentruhe', 'Truhe der Bergleute', 'crate', 19, 28), ding('stubenofen', 'Alter Ofen aus Eisen', 'stove', 19, 24), ding('spalt_ost', 'Spalt im Fels', 'cabinet', 12, 26),
    ding('fels_1', 'Felsbrocken', 'crate', 12, 24), ding('fels_2', 'Felsbrocken', 'crate', 12, 28),
    # Wasserstollen
    *[ding(f'grubenwasser_{y}', 'Grubenwasser', 'puddle', 4 if y < 23 else 3, y, False) for y in range(18, 29)], ding('spalt_west', 'Spalt im Fels', 'cabinet', 10, 26), ding('lagerkiste', 'Kiste mit Wurstbroten', 'crate', 8, 24),
    ding('lagerlicht', 'Geleucht auf einem Stein', 'lamp', 10, 24), ding('lagerdecke', 'Schlaflager', 'bed', 9, 28), *[ding(f'stempel_w{i}', 'Grubenholz', 'crate', x, y) for i, (x, y) in enumerate([(8, 19), (10, 19), (8, 22), (10, 22)], 1)],
]
VERSETZT = {'waeschekorb': 32}
ORTE_NAME = {'im_raureif': 'mitten im Hof', 'geburtstagsplatz': 'an der Festtafel, rechts', 'an_der_dose': 'am Platz der Kaffeedose', 'wachs_an_eisentuer': 'neben der Eisentür', 'unter_dem_regal': 'unter dem Regal', 'an_der_torte': 'am Regal mit den Einmachgläsern'}
ORTE_NEU = [
    ('am_schluesselbrett', 'torhaus', 16.5, 2.5, 'am Schlüsselbrett'), ('am_tortelefon', 'torhaus', 15.5, 2.5, 'am grünen Telefon'), ('am_torbett', 'torhaus', 16.5, 3.5, 'am Bett des Burgwarts'), ('am_torsofa', 'torhaus', 13.5, 3.5, 'am Sofa'),
    ('am_festpult', 'hof', 23.5, 6.5, 'am Rednerpult'), ('vor_der_buehne', 'hof', 22.5, 8.5, 'vor dem Rednerpult'), ('am_mischpult', 'hof', 15.5, 8.5, 'am Mischpult'), ('an_der_kabeltrommel', 'hof', 24.5, 9.5, 'an der Kabeltrommel'), ('an_der_tuba', 'hof', 13.5, 6.5, 'bei der Tuba'),
    ('an_der_pforte', 'hof', 12.5, 8.5, 'an der kleinen Pforte'), ('hinter_den_stuehlen', 'hof', 22.5, 10.5, 'zwischen den Klappstühlen'),
    ('am_apfelbaum', 'zwinger', 4.5, 7.5, 'unter dem Apfelbaum'), ('auf_der_zwingerbank', 'zwinger', 7.5, 7.5, 'an der Bank'), ('am_fuchsbau', 'zwinger', 2.5, 12.5, 'am Fuchsbau'), ('am_mundloch', 'zwinger', 6.5, 15.5, 'am Gitter in der Mauer'), ('am_bach', 'zwinger', 3.5, 14.5, 'am Bach'), ('im_zwinger', 'zwinger', 6.5, 10.5, 'mitten im Zwinger'),
    ('am_kleinen_ritter', 'turm_absatz', 28.5, 10.5, 'beim kleinen Ritter'),
    ('am_einmachregal', 'speisekammer', 29.5, 21.5, 'am Einmachregal'), ('vor_der_kleinen_tuer', 'speisekammer', 30.5, 22.5, 'vor der kleinen Tür'),
    ('an_der_zeitungstafel', 'kamin_gewoelbe', 15.5, 19.5, 'an der Tafel mit den Zeitungen'), ('an_der_grubenvitrine', 'kamin_gewoelbe', 17.5, 19.5, 'an der Vitrine mit den Grubensachen'), ('am_grubenmodell', 'kamin_gewoelbe', 19.5, 19.5, 'am Modell der Grube'), ('an_der_zeichentafel', 'kamin_gewoelbe', 21.5, 19.5, 'an der Tafel mit den Klopfzeichen'),
    ('am_feldbett', 'kamin_gewoelbe', 23.5, 20.5, 'an deinem Feldbett'), ('am_kuchentisch', 'kamin_gewoelbe', 23.5, 14.5, 'am Kuchen'),
    ('hinter_der_kleinen_tuer', 'stollen', 30.5, 24.5, 'hinter der kleinen Tür'), ('im_wetterstollen', 'stollen', 25.5, 25.5, 'im Wetterstollen'), ('an_der_lore', 'stollen', 31.5, 25.5, 'an der alten Lore'),
    ('am_lampenbrett', 'kammer', 16.5, 25.5, 'am Lampenbrett'), ('am_spalt', 'kammer', 13.5, 26.5, 'am Spalt'), ('am_stubentisch', 'kammer', 16.5, 27.5, 'am Tisch aus Grubenholz'), ('an_der_stubentruhe', 'kammer', 18.5, 27.5, 'an der Truhe'), ('am_stubenofen', 'kammer', 18.5, 25.5, 'am eisernen Ofen'),
    ('am_lager', 'wasserstollen', 8.5, 26.5, 'am Lager des Burgwarts'), ('hinter_dem_spalt', 'wasserstollen', 9.5, 26.5, 'hinter dem Spalt'), ('am_grubenwasser', 'wasserstollen', 5.5, 23.5, 'am Grubenwasser'), ('hinter_dem_gitter', 'wasserstollen', 6.5, 19.5, 'hinter dem Gitter'),
]
NEUE = [
    person('thekla', 'Frau Doktor Harnisch', 'Dr. Thekla Harnisch', 40, 'w', 'Bürgermeisterin von Silberhau', 'am_festpult',
           {'haut': '#f0c9ab', 'haar': '#8a3f24', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'dress'}, '#7A2E4D', 'Beerenrot', 'Seit Januar im Amt. Hat für alles einen Plan und für den Plan einen zweiten.')
    | kleidung('Beerenrotes Kleid, feste Schuhe', 'Klemmbrett'),
    person('stiefel', 'Stiefel', 'Horst Klapproth', 79, 'm', 'Tuba in der Bergkapelle', 'an_der_tuba',
           {'haut': '#e2b18c', 'haar': '#efece4', 'kopf': 'cap', 'statur': 'small', 'schnitt': 'suit'}, '#20252B', 'Kohlschwarz', 'War fünfunddreißig Jahre unter Tage. Dort hieß er Stiefel, und so heißt er immer noch.')
    | kleidung('Schwarze Bergmannsuniform mit goldenen Knöpfen', 'Tuba'),
    person('moser', 'Herbert Moser', 'Herbert Moser', 59, 'm', 'Der einzige Polizist im Tal', 'an_der_vitrine',
           {'haut': '#e9bd98', 'haar': '#b9b4aa', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#3D5245', 'Forstgrün', 'Schreibt seit dem Winter nur noch auf große Blätter.')
    | kleidung('Grüne Uniformjacke, Schirmmütze', 'Großer Schreibblock'),
]
BEKANNTE = [
    ('fatma', 'detektei', 'Papier und Schnitt', 'am_brunnen'), ('merle', 'detektei', 'Hat ihn vorgeschlagen', 'an_der_zeitungstafel'), ('rojda', 'detektei', 'Überträgt es im Radio', 'am_mischpult'),
    ('burgwart', 'detektei', 'Nicht auffindbar', 'am_lager'),
]
AUS_DER_BURG = [('adnan', 'Macht das Licht', 'an_der_kabeltrommel'), ('kamil', 'Macht die Bühne', 'hinter_den_stuehlen')]


def main():
    r = json.loads((BURG / 'raeume.json').read_text(encoding='utf-8'))
    for x in r['rooms']:
        x['features'], x['beschreibung'] = RAEUME[x['id']]
        x['rechteck']['x'] += RECHTS
    for t in r['tueren']:
        t['kacheln'] = [[x + RECHTS, y] for x, y in t['kacheln']]
        t['zustand'] = 'von innen verriegelt' if t['id'] == 'burgtor' else 'offen'
        t.pop('schliesst', None), t.pop('schluessel', None)
    tueren = [t for t in r['tueren'] if t['id'] != 'burgtor'] + [
        tuer('pforte', 'Kleine Pforte', 'hof', 'zwinger', 11, 8, 'schmale Pforte, ganz rund getreten'),
        tuer('mundloch', 'Gitter in der Mauer', 'zwinger', 'wasserstollen', 6, 17, 'altes Eisengitter über einem Bach', quietscht=True),
        tuer('kleine_tuer', 'Kleine eiserne Tür', 'speisekammer', 'stollen', 30, 23, 'eiserne Tür, einen Meter zwanzig hoch', quietscht=True),
        tuer('stubentuer', 'Durchgang zur Zechenstube', 'stollen', 'kammer', 20, 25, 'Durchgang mit einem Balken in Stirnhöhe'),
    ]
    einrichtung = [{**e, 'name': UMBENANNT.get(e['id'], e['name']), 'x': VERSETZT.get(e['id'], e['x'] + RECHTS)} for e in r['einrichtung'] if e['id'] not in WEG] + NEU
    schon = {n[0] for n in ORTE_NEU}
    orte = [(o['id'], o['raum'], o['x'] + RECHTS, o['y'], ORTE_NAME.get(o['id'], o['name'])) for o in r['orte'] if not o['id'].startswith('platz_') and o['id'] not in schon] + ORTE_NEU
    f = {x['id']: x for x in json.loads((BURG / 'figuren.json').read_text(encoding='utf-8'))['figuren']}
    behalten = ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look')
    figuren = NEUE + bekannte(BEKANNTE) + [{k: f[i][k] for k in behalten if k in f[i]} | {'roleTitle': rolle, 'ermittlungsOrt': platz, 'isPotentialKiller': False} for i, rolle, platz in AUS_DER_BURG]
    palette = json.loads((BURG / 'setting.json').read_text(encoding='utf-8'))['darstellung']['palette']
    schreibe_ort(
        'burg_juni', raster=(38, 30), raeume=r['rooms'] + NEUE_RAEUME, tueren=tueren, einrichtung=einrichtung, orte=orte, figuren=figuren, start='am_burgtor', licht='Lampen in der ganzen Burg',
        welt={'hinweis': 'Burg Schartenfels im Juni, mit Zwinger und Wetterstollen.', 'aussen': ['hof', 'wehrgang', 'zwinger'], 'kulisse': 'burgsommer'},
        setting={'schauplatz': 'Burg Schartenfels über Silberhau, im Juni', 'datum': 'heute', 'darstellung': {
            'palette': palette, 'wetter': 'none', 'blitze': False, 'tagLicht': 0.94, 'nachtLicht': 0.1, 'ratsraum': 'hof', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
