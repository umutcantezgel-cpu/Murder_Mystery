#!/usr/bin/env python3
"""Das Stadtmuseum an einem Samstag im Oktober, für das zweite Buch der großen Geschichte.

Derselbe Rundgang wie bei Nacht (museum.py), nur ohne Schnee. Rechts dazugekommen ist Saal vier, in den es hineinregnet:
Dort wird heute versteigert. Dahinter liegen die Direktion und der Packraum, aus dem die Bilder kommen.

    python3 tool/ermittlung/orte/museum_herbst.py
"""
import museum as nacht
from detektei import ding, person, raum, tuer
from hafen import kleidung
from pruefung import bekannte, schreibe_ort

# Kennung -> Merkmale und Beschreibung im Oktober, dazu ein anderer Zuschnitt oder Boden
ANDERS = {
    'halle': (['Kasse', 'Pult mit dem Besucherbuch', 'neun Eimer'], 'Schachbrettfliesen, eine Kasse und neun Eimer. Jeder Eimer hat einen anderen Ton. Zusammen klingen sie wie ein sehr langsames Lied.', {}),
    'werkstatt': (['Zeichentisch', 'Regal mit Leim', 'Schneiderpuppe'], 'Es riecht nach Leim und Bienenwachs. Hier wird repariert, was in den Sälen steht, und manchmal auch, wer davorstand.', {}),
    'dinge': (['fünf Vitrinen', 'das Samtkissen mit dem Stopfpilz', 'Pinnwand mit Leihgaben'], 'Hier steht alles, von dem niemand mehr weiß, wozu es gut war. Der Stopfpilz liegt wieder auf seinem Kissen und sieht zufrieden aus.', {}),
    'lieferhof': (['Rampe', 'Hoftor', 'alter Ahorn'], 'Nasses Laub in allen Farben, zwei Laternen und eine Rampe. Der Lieferwagen des Museums hat immer noch keine Räder, aber jetzt wohnt ein Igel darunter.', {'b': 32, 'boden': 'gravel'}),
}
NEUE_RAEUME = [
    raum('saal_vier', 'Saal vier, Das große Lachen', 32, 1, 14, 9, 'parquet', ['Das Hochzeitsbild', 'Pult mit dem Hammer', 'Klappstühle'],
         'Elf Jahre war dieser Saal geschlossen, weil es hineinregnet. Heute ist er offen, weil es hineinregnet. An der Stirnwand lachen neun Leute.'),
    raum('direktion', 'Direktion', 32, 11, 8, 4, 'carpet', ['Unterschriftenmappe', 'Eingangsbuch', 'elf offene Füller'],
         'Ein Schreibtisch, auf dem nichts liegen bleibt. Hier wird unterschrieben, und zwar schnell.'),
    raum('packraum', 'Packraum', 41, 11, 5, 4, 'planks', ['Regal mit Bildern', 'Decken und Gurte', 'Tür zum Hof'],
         'Hier warten die Dinge, bis sie hereingetragen werden. Es liegen Decken da, Gurte und ein Paar weiße Handschuhe.'),
]
NEUE_TUEREN = [
    tuer('dinge_vier', 'Bogen zu Saal vier', 'dinge', 'saal_vier', 31, 4, 'Bogen mit einer Kordel davor'),
    tuer('direktion_tuer', 'Tür zur Direktion', 'saal_vier', 'direktion', 35, 10, 'Tür mit Messingschild'),
    tuer('packraum_tuer', 'Tür zum Packraum', 'saal_vier', 'packraum', 43, 10, 'breite Schwingtür'),
    tuer('packhof_tuer', 'Tor vom Packraum zum Hof', 'packraum', 'lieferhof', 43, 15, 'breites Tor'),
]

WEG = {'tannenbaum', 'tanne_1', 'busch_1', 'busch_2', 'kissen_siebzehn', 'bank_halle'}
NEU = [
    # Halle
    *[ding(f'eimer_halle_{i}', 'Eimer mit Regenwasser', 'crate', x, y) for i, (x, y) in enumerate([(12, 11), (19, 11), (13, 13)], 1)],
    ding('halle_bank', 'Bank für müde Füße', 'party_bank', 11, 14), ding('apfelwagen', 'Gerahmte Äpfel an der Wand', 'cabinet', 20, 14),
    # Saal fünf
    ding('kissen_stopfpilz', 'Samtkissen mit dem Stopfpilz', 'table', 26, 4),
    # Saal vier
    ding('hochzeitsbild', 'Das große Hochzeitsbild', 'cabinet', 38, 1), *[ding(f'kordel_{i}', 'Rote Kordel', 'crate', 36 + i, 2) for i in (1, 2, 3)],
    ding('hammerpult', 'Lesepult mit dem kleinen Hammer', 'desk', 42, 2), ding('stehleiter', 'Stehleiter unter dem Loch', 'cabinet', 33, 2), ding('eimer_vier_1', 'Eimer unter dem Loch', 'crate', 34, 3), ding('eimer_vier_2', 'Eimer Nummer zwei', 'crate', 45, 4),
    *[ding(f'saalstuhl_{i}', 'Klappstuhl', 'chair', x, y) for i, (x, y) in enumerate([(x, y) for y in (5, 7) for x in (34, 35, 36, 40, 41, 42)], 1)],
    ding('schnittchen', 'Tisch mit Schnittchen', 'table', 32, 8), ding('saallampe_1', 'Stehlampe', 'lamp', 32, 1), ding('saallampe_2', 'Stehlampe', 'lamp', 45, 1), ding('saallampe_3', 'Stehlampe', 'lamp', 45, 9), ding('saalfarn', 'Farn', 'plant', 32, 6),
    # Direktion
    ding('direktionstisch', 'Schreibtisch mit der Unterschriftenmappe', 'desk', 34, 12), ding('direktionsstuhl', 'Stuhl der Direktorin', 'chair', 34, 11), ding('eingangsbuch', 'Sekretär mit dem Eingangsbuch', 'desk', 38, 11), ding('direktionsakten', 'Aktenschrank', 'cabinet', 32, 11),
    ding('direktionslampe', 'Schreibtischlampe', 'lamp', 36, 11), ding('direktionsfarn', 'Farn', 'plant', 39, 14), ding('direktionssessel', 'Sessel für Bittsteller', 'armchair', 32, 14),
    # Packraum
    ding('bilderregal_1', 'Regal mit Bildern', 'cabinet', 41, 11), ding('bilderregal_2', 'Regal mit Bildern, zweite Reihe', 'cabinet', 42, 11), ding('packtisch', 'Tisch mit Decken und Gurten', 'table', 45, 12), ding('packkiste', 'Kiste mit Packstroh, halb leer', 'crate', 45, 14), ding('packlampe', 'Stehlampe', 'lamp', 45, 11), ding('packhocker', 'Hocker', 'chair', 41, 13),
    # Lieferhof
    ding('ahorn_1', 'Alter Ahorn', 'tree', 34, 18), ding('ahorn_2', 'Ahorn', 'tree', 40, 20), ding('ahorn_3', 'Kastanie', 'tree', 30, 16), ding('strauch_1', 'Haselstrauch', 'bush', 14, 21), ding('strauch_2', 'Haselstrauch', 'bush', 22, 21), ding('strauch_3', 'Haselstrauch', 'bush', 36, 21),
    ding('auktionswagen', 'Lieferwagen der Spedition', 'car', 44, 19), ding('hoflaterne_3', 'Hoflaterne', 'party_laterne', 41, 16), ding('hofbank_2', 'Bank unter dem Ahorn', 'party_bank', 36, 16), ding('hofbank_3', 'Bank unter dem Ahorn', 'party_bank', 37, 16), ding('laubhaufen', 'Laubhaufen mit einem Bewohner', 'crate', 32, 20),
]
ORTE_NEU = [
    ('an_der_hallenbank', 'halle', 12.5, 13.5, 'an der Bank'),
    ('an_den_eimern', 'halle', 13.5, 11.5, 'zwischen den Eimern'), ('an_den_aepfeln', 'halle', 19.5, 13.5, 'bei den gerahmten Äpfeln'),
    ('am_stopfpilz', 'dinge', 26.5, 5.5, 'am Samtkissen mit dem Stopfpilz'),
    ('vor_dem_bild', 'saal_vier', 38.5, 3.5, 'vor dem Hochzeitsbild'), ('links_vom_bild', 'saal_vier', 36.5, 1.5, 'links neben dem Bild'), ('rechts_vom_bild', 'saal_vier', 40.5, 1.5, 'rechts neben dem Bild'),
    ('am_hammerpult', 'saal_vier', 42.5, 1.5, 'hinter dem Pult mit dem Hammer'), ('neben_dem_hammer', 'saal_vier', 43.5, 2.5, 'neben dem Pult'), ('an_der_stehleiter', 'saal_vier', 33.5, 4.5, 'unter dem Loch im Dach'),
    ('erste_reihe_links', 'saal_vier', 35.5, 4.5, 'in der ersten Reihe, links'), ('erste_reihe_gang', 'saal_vier', 37.5, 4.5, 'in der ersten Reihe, am Gang'), ('erste_reihe_rechts', 'saal_vier', 41.5, 4.5, 'in der ersten Reihe, rechts'),
    ('zweite_reihe_links', 'saal_vier', 35.5, 6.5, 'in der zweiten Reihe, links'), ('zweite_reihe_rechts', 'saal_vier', 41.5, 6.5, 'in der zweiten Reihe, rechts'), ('ganz_hinten', 'saal_vier', 39.5, 8.5, 'ganz hinten im Saal'), ('an_den_schnittchen', 'saal_vier', 33.5, 8.5, 'bei den Schnittchen'), ('im_gang', 'saal_vier', 38.5, 6.5, 'im Gang zwischen den Stühlen'),
    ('an_der_mappe', 'direktion', 34.5, 13.5, 'am Schreibtisch der Direktorin'), ('am_eingangsbuch', 'direktion', 37.5, 12.5, 'am Eingangsbuch'), ('auf_dem_bittstuhl', 'direktion', 33.5, 13.5, 'am Sessel für Bittsteller'),
    ('im_packraum', 'packraum', 43.5, 13.5, 'mitten im Packraum'), ('am_packtisch', 'packraum', 44.5, 12.5, 'am Tisch mit den Decken'), ('am_bilderregal', 'packraum', 42.5, 12.5, 'am Regal mit den Bildern'), ('auf_dem_packhocker', 'packraum', 41.5, 14.5, 'am Hocker im Packraum'),
    ('unter_dem_ahorn', 'lieferhof', 36.5, 17.5, 'unter dem alten Ahorn'), ('am_auktionswagen', 'lieferhof', 42.5, 18.5, 'am Wagen der Spedition'), ('am_packtor', 'lieferhof', 43.5, 16.5, 'vor dem Tor zum Packraum'), ('im_laub', 'lieferhof', 31.5, 18.5, 'mitten im Laub'),
    ('an_den_kartenroehren', 'depot', 11.5, 17.5, 'an den Kartenröhren'),
]

NEUE = [
    person('konstantin', 'Herr Zumbusch', 'Konstantin Zumbusch', 47, 'm', 'Auktionator, übt das Fragen', 'am_hammerpult',
           {'haut': '#eac6a8', 'haar': '#6f6a63', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#5A2338', 'Hammerrot',
           'Zählt alles bis drei. Fragt neuerdings vorher.')
    | kleidung('Weinroter Anzug, gestreifte Krawatte', 'Kleiner Hammer'),
    person('kamp', 'Herr Kamp', 'Herr Kamp', 62, 'm', 'Trägt die Bilder', 'rechts_vom_bild',
           {'haut': '#e6bb96', 'haar': '#c9c4ba', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#6B7076', 'Handschuhgrau',
           'Trägt alles. Sagt nichts. Man merkt es erst, wenn man danach gefragt wird.')
    | kleidung('Grauer Kittelmantel, Uniform der Spedition, weiße Handschuhe', 'Schnurrbart'),
    person('renate', 'Frau Oswald', 'Renate Oswald', 66, 'w', 'Die Braut auf dem Bild', 'erste_reihe_links',
           {'haut': '#f0c8a8', 'haar': '#b9854a', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'dress'}, '#B5523C', 'Ziegelrot',
           'Lacht auf dem Bild am lautesten. Sonst eher leise.')
    | kleidung('Ziegelrotes Kleid mit Strickjacke', 'Handtasche'),
    person('gisbert', 'Herr Oswald', 'Gisbert Oswald', 68, 'm', 'Der Bräutigam auf dem Bild', 'erste_reihe_gang',
           {'haut': '#e2b18c', 'haar': '#8d8a86', 'kopf': 'none', 'statur': 'normal', 'schnitt': 'suit'}, '#3F6B8C', 'Taubenblau',
           'Hat auf dem Standesamt „Vielleicht“ gesagt. Es war als Ja gemeint.')
    | kleidung('Blauer Sonntagsanzug, Fliege', 'Brille'),
    person('edda', 'Tante Edda', 'Edda Haferkamp', 81, 'w', 'Hat auf der Hochzeit gesungen', 'zweite_reihe_links',
           {'haut': '#eec7a8', 'haar': '#f2efe8', 'kopf': 'cloche', 'statur': 'small', 'schnitt': 'dress'}, '#6A5A7D', 'Veilchenlila',
           'Hat einmal im Leben vor Leuten gesungen. Danach nur noch vor Kartoffeln.')
    | kleidung('Veilchenfarbenes Kostüm mit Brosche', 'Fächer'),
    person('siebenhaar', 'Professor Siebenhaar', 'Prof. Dr. Lothar Siebenhaar', 59, 'm', 'Dreihundertzwölf Seiten über drei Wörter', 'zweite_reihe_rechts',
           {'haut': '#edc5a4', 'haar': '#4b4038', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#55604A', 'Bibliotheksgrün',
           'Hat ein Buch über das Bild geschrieben. Das Bild hat es nicht gelesen.')
    | kleidung('Grünes Tweedsakko, Rollkragenpullover', 'Brille', 'Dickes Buch'),
    person('cosima', 'Cosima Rehbein', 'Cosima Rehbein', 84, 'w', 'Malerin. Seit langem nur noch Äpfel', 'an_den_aepfeln',
           {'haut': '#e9bf9c', 'haar': '#e6e2d8', 'kopf': 'kopftuch', 'statur': 'small', 'schnitt': 'dress'}, '#8FAE3C', 'Apfelgrün',
           'Malt seit dreiundvierzig Jahren Äpfel. „Äpfel gehen nicht weg.“')
    | kleidung('Farbbeklecktes Kleid, grüner Mantel', 'Pinsel hinter dem Ohr'),
    person('blank', 'Frau Direktorin Blank', 'Dr. Henriette Blank', 57, 'w', 'Unterschreibt alles', 'an_der_mappe',
           {'haut': '#f1cdb2', 'haar': '#2d2826', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit'}, '#2F3E63', 'Tintenblau',
           'Unterschreibt alles, wenn der Stift schon offen ist.')
    | kleidung('Tintenblauer Hosenanzug', 'Füllfederhalter'),
    person('zobel', 'Frau Zobel', 'Vivien Zobel', 38, 'w', 'Kauft Bilder für eine Versicherung', 'ganz_hinten',
           {'haut': '#c98d66', 'haar': '#1f1a19', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'dress'}, '#1F7A78', 'Policengrün',
           'Sucht etwas Heiteres für die Schadensabteilung.')
    | kleidung('Petrolfarbenes Kostüm', 'Telefon am Ohr'),
]
BEKANNTE = [
    ('fatma', 'detektei', 'Papier und Schnitt', 'am_zeichentisch'), ('milo', 'haus', 'Zeichnet den Rand mit', 'an_der_stehleiter'), ('nachtweih', 'museum', 'Der Nachtwächter, heute am Tag', 'an_den_eimern'),
]


def main():
    raeume = []
    for r in nacht.RAEUME:
        r = {**r, 'rechteck': {**r['rechteck']}}
        if r['id'] in ANDERS:
            merkmale, text, neu = ANDERS[r['id']]
            r['features'], r['beschreibung'] = merkmale, text
            r['rechteck'] |= {k: v for k, v in neu.items() if k in ('b', 'l')}
            r |= {k: v for k, v in neu.items() if k == 'boden'}
        raeume.append(r)
    schon = {o[0] for o in ORTE_NEU} | {'am_kissen'}
    schreibe_ort(
        'museum_herbst', raster=(47, 23), raeume=raeume + NEUE_RAEUME, tueren=nacht.TUEREN + NEUE_TUEREN, einrichtung=[{**e, 'y': 21} if e['id'] == 'claras_lampe' else e for e in nacht.EINRICHTUNG if e['id'] not in WEG] + NEU,
        orte=[o for o in nacht.ORTE if o[0] not in schon] + ORTE_NEU, figuren=NEUE + bekannte(BEKANNTE), start='am_eingang', licht='Lampen im ganzen Haus',
        welt={'hinweis': 'Das Stadtmuseum am Markt, an einem Samstag im Oktober.', 'aussen': ['lieferhof'], 'kulisse': 'altstadt'},
        setting={'schauplatz': 'Das Stadtmuseum im Oktober', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#0c0a0c', 'floor': '#6a5240', 'floorAlt': '#5b4637', 'wall': '#3b3a3c', 'wallTop': '#5a4f49', 'trim': '#b98f4e',
                        'accent': '#d9862f', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#17130f'},
            'wetter': 'laub', 'blitze': False, 'tagLicht': 0.86, 'nachtLicht': 0.1, 'ratsraum': 'halle', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
