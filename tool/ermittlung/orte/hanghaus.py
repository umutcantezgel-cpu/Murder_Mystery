#!/usr/bin/env python3
"""Baut den Ort „Haus am Hang“: Karte und Personen für das vorletzte Kapitel der großen Geschichte.

Ein altes Altenheim über der Stadt, nachts zwischen den Jahren. Oben liegen von links nach rechts Heddas
Zimmer, Schwesternzimmer, Tagesraum und Wintergarten, darunter quer der Flur von Station drei, unten Keller,
Teeküche und Eingang. Rechts vor allem die Terrasse im Schnee. Zwei Wege führen im Kreis: Flur, Tagesraum,
Wintergarten, Terrasse, Eingang, Flur. So kommt man an der Pforte vorbei, ohne an der Pforte vorbeizukommen.

    python3 tool/ermittlung/orte/hanghaus.py
"""
import json

from detektei import WURZEL, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/hanghaus'
BREITE, HOEHE = 40, 21

RAEUME = [
    raum('zimmer_hedda', 'Heddas Zimmer', 1, 1, 9, 6, 'carpet', ['Sessel am Fenster', 'neunundneunzig Kontobücher', 'altes Mischpult'],
         'Ein Bett, ein Sessel, ein Fenster. Der Sessel steht nicht zum Fernseher, denn es gibt keinen. Er steht zur Tannenhöhe.'),
    raum('schwesternzimmer', 'Schwesternzimmer', 11, 1, 7, 6, 'linoleum', ['Schreibtisch', 'Pritsche', 'Kinderzeichnungen'],
         'Neonlicht, das niemand mag, und eine kleine Lampe, die alle mögen. Die kleine brennt.'),
    raum('tagesraum', 'Tagesraum', 19, 1, 11, 6, 'parquet', ['Klavier', 'Aquarium', 'langer Tisch'],
         'Hier ist immer Tag, sagt das Schild. Um diese Zeit gehört der Raum elf Fischen und einem angefangenen Kartenspiel.'),
    raum('wintergarten', 'Wintergarten', 31, 1, 8, 6, 'tiles', ['Fernrohr', 'Korbsessel', 'Zimmerpalme'],
         'Glas auf drei Seiten. Drinnen ist Süden, draußen Dezember. Dazwischen beschlägt die Scheibe.'),
    raum('flur', 'Flur von Station drei', 1, 8, 29, 3, 'linoleum', ['Dienstplan', 'Rufanlage', 'Wagen'],
         'Ein langer Flur mit einem Handlauf aus Holz. Das Haus steht am Hang, darum liegt Station drei zu ebener Erde. Eins und zwei hat nie jemand gefunden.'),
    raum('keller', 'Keller', 1, 12, 10, 8, 'stone', ['Wäscherei', 'Rohrpost', 'Heizkessel'],
         'Warm, feucht und voller Laken. An der Wand enden vier Messingrohre, die vor langer Zeit einmal wichtig waren.'),
    raum('teekueche', 'Teeküche', 12, 12, 6, 6, 'checker', ['Bord mit Tassen', 'Kühlschrank mit Zetteln', 'Kuchen'],
         'Vierzig Tassen, vierzig Namen. In der Mitte steht ein halber Kuchen, den laut Liste niemand angeschnitten hat.'),
    raum('eingang', 'Eingang', 19, 12, 11, 8, 'planks', ['Pforte aus dunklem Holz', 'Gästebuch', 'Christbaum'],
         'Eine Pforte aus dunklem Holz, ein Gästebuch und ein Christbaum mit Schnee aus Watte. An der Wand hängt die Hausordnung. Sie ist kürzer als die Liste der Ausnahmen.'),
    raum('terrasse', 'Terrasse', 31, 8, 8, 12, 'snow', ['Laternen', 'Bank', 'Blick über die Stadt'],
         'Schnee, so glatt wie ein frisches Laken. Unten liegt die Stadt mit allen Lichtern. Gegenüber blinkt der Mast, rot und geduldig.'),
]


def doppeltuer(id_, name, von, nach, x, y, art):
    return tuer(id_, name, von, nach, x, y, art) | {'kacheln': [[x, y], [x + 1, y]]}


TUEREN = [
    tuer('zimmer_tuer', 'Zimmertür mit Namensschild', 'zimmer_hedda', 'flur', 6, 7, 'breite Tür mit Namensschild'),
    tuer('schwestern_tuer', 'Tür zum Schwesternzimmer', 'schwesternzimmer', 'flur', 14, 7, 'Tür mit Glasscheibe'),
    doppeltuer('tages_tuer', 'Tür zum Tagesraum', 'tagesraum', 'flur', 24, 7, 'zweiflügelige Glastür'),
    tuer('winter_tuer', 'Tür zum Wintergarten', 'tagesraum', 'wintergarten', 30, 4, 'Glastür'),
    tuer('keller_tuer', 'Kellertreppe', 'flur', 'keller', 5, 11, 'schmale Tür zur Kellertreppe', quietscht=True),
    tuer('kuechen_tuer', 'Tür zur Teeküche', 'flur', 'teekueche', 14, 11, 'Schwingtür'),
    doppeltuer('eingangs_tuer', 'Tür zum Eingang', 'flur', 'eingang', 24, 11, 'zweiflügelige Tür'),
    tuer('haustuer', 'Haustür', 'eingang', 'terrasse', 30, 15, 'schwere Haustür mit Klingel'),
    tuer('garten_tuer', 'Gartentür', 'wintergarten', 'terrasse', 34, 7, 'Glastür mit Riegel'),
]

EINRICHTUNG = [
    # Heddas Zimmer
    ding('bett_hedda', 'Bett mit lila Decke', 'bed', 1, 1),
    ding('nachttisch_hedda', 'Nachttisch', 'table', 2, 1),
    ding('kontobuecher', 'Regal mit neunundneunzig Kontobüchern', 'bookshelf', 3, 1),
    ding('baender', 'Regal mit Tonbändern', 'bookshelf', 4, 1),
    ding('radio_hedda', 'Kommode mit dem Radio', 'cabinet', 6, 1),
    ding('sessel_fenster', 'Sessel am Fenster', 'armchair', 8, 2),
    ding('stehlampe_hedda', 'Stehlampe', 'lamp', 7, 1),
    ding('kleiderschrank_hedda', 'Kleiderschrank', 'wardrobe', 1, 4),
    ding('mischpult', 'Altes Mischpult', 'desk', 3, 4),
    ding('hocker_mischpult', 'Hocker vor dem Mischpult', 'chair', 3, 5),
    ding('schreibmaschine', 'Tisch mit der Schreibmaschine', 'desk', 6, 4),
    ding('stuhl_schreibmaschine', 'Stuhl an der Schreibmaschine', 'chair', 6, 5),
    ding('alpenveilchen', 'Alpenveilchen', 'plant', 1, 6),
    ding('teppich_hedda', 'Teppich', 'rug', 5, 3, False),
    # Schwesternzimmer
    ding('pflasterschrank', 'Weißer Schrank mit Pflastern', 'cabinet', 11, 1),
    ding('zeichnungen', 'Pinnwand mit Kinderzeichnungen', 'cabinet', 12, 1),
    ding('aktenschrank_station', 'Aktenschrank', 'cabinet', 13, 1),
    ding('spind_brenner', 'Spind von Frau Brenner', 'wardrobe', 14, 1),
    ding('spind_leer', 'Spind ohne Namen', 'wardrobe', 15, 1),
    ding('waschbecken', 'Waschbecken', 'sink', 11, 3),
    ding('schreibtisch_schwester', 'Schreibtisch der Nachtschwester', 'desk', 14, 3),
    ding('stuhl_schwester', 'Drehstuhl', 'chair', 14, 4),
    ding('nachtlampe', 'Kleine Lampe', 'lamp', 15, 3),
    ding('pritsche', 'Pritsche für die Pause', 'bed', 11, 5),
    ding('gummibaum_station', 'Gummibaum', 'plant', 17, 2),
    # Tagesraum
    ding('grossdruck', 'Regal mit Büchern in großer Schrift', 'bookshelf', 19, 1),
    ding('spieleregal', 'Regal mit Spielen', 'bookshelf', 21, 1),
    ding('aquarium_vitrine', 'Aquarium', 'cabinet', 22, 1),
    ding('fernseher', 'Fernseher', 'tv', 25, 1),
    ding('standuhr_tag', 'Standuhr, geht nach', 'clock', 23, 1),
    ding('klavier', 'Klavier', 'piano', 19, 4),
    ding('klavierhocker', 'Klavierhocker', 'chair', 20, 4),
    ding('langer_tisch', 'Langer Tisch', 'party_tafel', 23, 4),
    ding('tisch_karten', 'Langer Tisch mit Spielkarten', 'party_tafel', 24, 4),
    ding('tisch_puzzle', 'Langer Tisch mit dem Puzzle', 'party_tafel', 25, 4),
    ding('tischstuhl_1', 'Stuhl mit Armlehnen', 'chair', 23, 5),
    ding('tischstuhl_2', 'Stuhl mit Armlehnen', 'chair', 24, 3),
    ding('tischstuhl_3', 'Stuhl mit Armlehnen', 'chair', 26, 4),
    ding('sofa_tag', 'Grünes Sofa', 'sofa', 27, 1),
    ding('ohrensessel', 'Ohrensessel', 'armchair', 28, 3),
    ding('lampe_tag', 'Stehlampe', 'lamp', 29, 2),
    # Wintergarten
    ding('zimmerpalme', 'Zimmerpalme', 'plant', 31, 1),
    ding('pflanztisch', 'Pflanztisch', 'table', 33, 1),
    ding('topfregal', 'Regal voller Blumentöpfe', 'bookshelf', 35, 1),
    ding('zitronenbaum', 'Zitronenbaum', 'plant', 38, 1),
    ding('kamera_1_fernrohr', 'Fernrohr', 'tv', 36, 3),
    ding('korbsessel_1', 'Korbsessel', 'armchair', 33, 3),
    ding('korbsessel_2', 'Korbsessel', 'armchair', 38, 4),
    ding('sternkarte', 'Tischchen mit der Sternkarte', 'table', 34, 3),
    ding('kakteen', 'Kakteen', 'plant', 31, 6),
    ding('farn_winter', 'Farn', 'plant', 38, 6),
    # Flur
    ding('hausschuhe', 'Regal mit Hausschuhen', 'bookshelf', 1, 8),
    ding('flurbank', 'Bank im Flur', 'party_bank', 3, 8),
    ding('fahrstuhl', 'Fahrstuhl', 'wardrobe', 9, 8),
    ding('waeschewagen', 'Wagen mit dem Wäschekorb', 'crate', 11, 8),
    ding('vermittlung_ruf', 'Rufanlage mit zwölf Lämpchen', 'counter', 12, 8),
    ding('dienstplan', 'Pinnwand mit dem Dienstplan', 'cabinet', 16, 8),
    ding('nachtlicht', 'Nachtlicht', 'lamp', 18, 8),
    ding('teewagen', 'Teewagen', 'counter', 20, 8),
    ding('bewohnertafel', 'Schaukasten mit den Bewohnern', 'cabinet', 22, 8),
    ding('gehstoecke', 'Korb mit Gehstöcken', 'crate', 27, 8),
    ding('flurpflanze', 'Grünlilie', 'plant', 29, 8),
    # Keller
    ding('waschmaschine_1', 'Waschmaschine', 'cabinet', 1, 12),
    ding('waschmaschine_2', 'Zweite Waschmaschine', 'cabinet', 2, 12),
    ding('trockner', 'Trockner', 'cabinet', 3, 12),
    ding('hebelbank_rohrpost', 'Alte Rohrpost', 'counter', 6, 12),
    ding('rohrpostbuechsen', 'Regal mit Büchsen für die Rohrpost', 'bookshelf', 7, 12),
    ding('heizkessel_haus', 'Heizkessel', 'stove', 9, 12),
    ding('waescheregal_haus', 'Wäscheschrank', 'cabinet', 1, 14),
    ding('buegeltisch', 'Bügeltisch', 'table', 4, 15),
    ding('waeschekorb_1', 'Wäschekorb', 'crate', 3, 15),
    ding('waeschekorb_2', 'Wäschekorb mit einzelnen Socken', 'crate', 1, 16),
    ding('werkbank', 'Werkbank des Hausmeisters', 'table', 8, 16),
    ding('fundsachen_1', 'Pappkarton mit Fundsachen', 'crate', 8, 19),
    ding('fundsachen_2', 'Pappkarton ohne Aufschrift', 'crate', 9, 19),
    ding('bett_alt', 'Ausgedientes Bett', 'bed', 1, 19),
    ding('kellerlampe', 'Kellerlampe', 'lamp', 10, 19),
    ding('pfuetze', 'Pfütze', 'puddle', 3, 13, False),
    # Teeküche
    ding('spuele', 'Spüle', 'sink', 12, 12),
    ding('herd', 'Herd', 'stove', 13, 12),
    ding('kuehlschrank', 'Kühlschrank mit Zetteln', 'fridge', 15, 12),
    ding('tassenbord', 'Bord mit vierzig Tassen', 'counter', 16, 12),
    ding('vorratsschrank', 'Vorratsschrank', 'cabinet', 12, 14),
    ding('kuchentisch', 'Tisch mit halbem Kuchen', 'table', 14, 15),
    ding('kuechenstuhl_1', 'Küchenstuhl', 'chair', 15, 15),
    ding('kuechenstuhl_2', 'Küchenstuhl', 'chair', 14, 16),
    ding('schnittlauch', 'Schnittlauch', 'plant', 12, 17),
    # Eingang
    ding('pforte_1', 'Pforte mit dem Telefon', 'counter', 20, 14),
    ding('pforte_2', 'Pforte mit dem Kreuzworträtsel', 'counter', 21, 14),
    ding('pforte_3', 'Pforte mit der Klingel', 'counter', 22, 14),
    ding('stuhl_pforte', 'Stuhl hinter der Pforte', 'chair', 20, 13),
    ding('schluesselkasten', 'Kasten mit den Schlüsseln', 'cabinet', 19, 12),
    ding('pfortenlampe', 'Lampe der Pforte', 'lamp', 22, 12),
    ding('lesepult_gaestebuch', 'Pult mit dem Gästebuch', 'desk', 23, 16),
    ding('briefkaesten_haus', 'Briefkästen der Bewohner', 'cabinet', 27, 12),
    ding('garderobe_haus', 'Garderobe', 'jackenstaender', 28, 12, darstellung='wardrobe'),
    ding('besuchersofa', 'Besuchersofa', 'sofa', 19, 17),
    ding('besuchertisch', 'Tischchen mit Zeitschriften', 'table', 20, 18),
    ding('christbaum_haus', 'Christbaum mit Watteschnee', 'tree', 28, 18),
    ding('hausordnung', 'Schaukasten mit der Hausordnung', 'cabinet', 26, 12),
    ding('fussmatte', 'Fußmatte', 'rug', 28, 15, False),
    # Terrasse
    ding('laterne_tuer', 'Laterne neben der Haustür', 'party_laterne', 31, 13),
    ding('laterne_hang', 'Laterne am Hang', 'party_laterne', 38, 9),
    ding('bank_aussicht', 'Bank mit Aussicht', 'party_bank', 36, 13),
    ding('vogelhaus_bienenkasten', 'Vogelhaus', 'cabinet', 32, 9),
    ding('liegestuhl_1', 'Liegestuhl mit Handtuch', 'seat', 36, 10),
    ding('liegestuhl_2', 'Zweiter Liegestuhl mit Handtuch', 'seat', 37, 10),
    ding('wegweiser', 'Wegweiser', 'party_laterne', 34, 16),
    ding('tanne_1', 'Verschneite Tanne', 'tree', 38, 17),
    ding('tanne_2', 'Kleine Tanne', 'tree', 31, 19),
    ding('hecke_1', 'Verschneite Hecke', 'bush', 36, 19),
    ding('hecke_2', 'Verschneite Hecke', 'bush', 37, 19),
    ding('streukiste', 'Kiste mit Streusand', 'crate', 31, 17),
    ding('gartentor', 'Tor zur Straße', 'party_tor', 34, 19),
]

ORTE = [
    ('am_sessel', 'zimmer_hedda', 8.5, 3.5, 'am Sessel'),
    ('am_fenster_hedda', 'zimmer_hedda', 8.5, 1.5, 'am Fenster'),
    ('an_den_kontobuechern', 'zimmer_hedda', 3.5, 2.5, 'vor den Kontobüchern'),
    ('am_radio_hedda', 'zimmer_hedda', 6.5, 2.5, 'am Radio'),
    ('am_mischpult', 'zimmer_hedda', 4.5, 4.5, 'am Mischpult'),
    ('an_der_schreibmaschine', 'zimmer_hedda', 7.5, 4.5, 'an der Schreibmaschine'),
    ('am_bett', 'zimmer_hedda', 1.5, 2.5, 'am Bett'),
    ('zimmer_mitte', 'zimmer_hedda', 5.5, 4.5, 'mitten im Zimmer'),
    ('am_schwestertisch', 'schwesternzimmer', 13.5, 4.5, 'am Schreibtisch'),
    ('an_den_zeichnungen', 'schwesternzimmer', 12.5, 2.5, 'an den Kinderzeichnungen'),
    ('an_den_spinden', 'schwesternzimmer', 14.5, 2.5, 'an den Spinden'),
    ('an_der_pritsche', 'schwesternzimmer', 12.5, 5.5, 'an der Pritsche'),
    ('schwester_mitte', 'schwesternzimmer', 15.5, 5.5, 'im Schwesternzimmer'),
    ('am_klavier', 'tagesraum', 20.5, 3.5, 'am Klavier'),
    ('am_aquarium', 'tagesraum', 22.5, 2.5, 'am Aquarium'),
    ('an_den_karten', 'tagesraum', 24.5, 5.5, 'an den Spielkarten'),
    ('am_puzzle', 'tagesraum', 25.5, 5.5, 'am Puzzle'),
    ('am_sofa', 'tagesraum', 27.5, 2.5, 'am grünen Sofa'),
    ('am_ohrensessel', 'tagesraum', 28.5, 4.5, 'am Ohrensessel'),
    ('tages_mitte', 'tagesraum', 21.5, 5.5, 'im Tagesraum'),
    ('am_fernrohr', 'wintergarten', 36.5, 4.5, 'am Fernrohr'),
    ('am_korbsessel', 'wintergarten', 33.5, 4.5, 'am Korbsessel'),
    ('am_pflanztisch', 'wintergarten', 33.5, 2.5, 'am Pflanztisch'),
    ('winter_mitte', 'wintergarten', 35.5, 5.5, 'im Wintergarten'),
    ('vor_dem_zimmer', 'flur', 6.5, 9.5, 'vor der Zimmertür'),
    ('an_der_rufanlage', 'flur', 12.5, 9.5, 'an der Rufanlage'),
    ('am_dienstplan', 'flur', 16.5, 9.5, 'am Dienstplan'),
    ('am_teewagen', 'flur', 20.5, 9.5, 'am Teewagen'),
    ('an_der_bewohnertafel', 'flur', 22.5, 9.5, 'am Schaukasten'),
    ('am_fahrstuhl', 'flur', 9.5, 9.5, 'am Fahrstuhl'),
    ('auf_der_flurbank', 'flur', 3.5, 9.5, 'an der Bank'),
    ('flur_ende', 'flur', 28.5, 9.5, 'am Ende des Flurs'),
    ('flur_mitte', 'flur', 17.5, 10.5, 'mitten im Flur'),
    ('kellertreppe', 'keller', 5.5, 12.5, 'am Fuß der Kellertreppe'),
    ('an_der_rohrpost', 'keller', 6.5, 13.5, 'an der Rohrpost'),
    ('an_den_maschinen', 'keller', 2.5, 13.5, 'an den Waschmaschinen'),
    ('am_heizkessel', 'keller', 9.5, 13.5, 'am Heizkessel'),
    ('am_buegeltisch', 'keller', 5.5, 15.5, 'am Bügeltisch'),
    ('an_den_fundsachen', 'keller', 8.5, 18.5, 'an den Fundsachen'),
    ('keller_mitte', 'keller', 6.5, 16.5, 'mitten im Keller'),
    ('am_kuchen', 'teekueche', 13.5, 15.5, 'am Kuchen'),
    ('am_herd', 'teekueche', 13.5, 13.5, 'am Herd'),
    ('am_kuehlschrank', 'teekueche', 15.5, 13.5, 'am Kühlschrank'),
    ('an_den_tassen', 'teekueche', 16.5, 13.5, 'an den Tassen'),
    ('hinter_der_pforte', 'eingang', 21.5, 13.5, 'hinter der Pforte'),
    ('vor_der_pforte', 'eingang', 21.5, 15.5, 'vor der Pforte'),
    ('am_gaestebuch', 'eingang', 24.5, 16.5, 'am Gästebuch'),
    ('am_christbaum', 'eingang', 27.5, 17.5, 'am Christbaum'),
    ('am_besuchersofa', 'eingang', 20.5, 17.5, 'am Besuchersofa'),
    ('an_den_briefkaesten', 'eingang', 27.5, 13.5, 'an den Briefkästen'),
    ('an_der_garderobe', 'eingang', 28.5, 13.5, 'an der Garderobe'),
    ('an_der_haustuer', 'eingang', 29.5, 15.5, 'an der Haustür'),
    ('eingang_mitte', 'eingang', 25.5, 15.5, 'mitten im Eingang'),
    ('vor_dem_haus', 'terrasse', 31.5, 15.5, 'vor der Haustür'),
    ('an_der_bank', 'terrasse', 36.5, 14.5, 'an der Bank'),
    ('am_vogelhaus', 'terrasse', 33.5, 9.5, 'am Vogelhaus'),
    ('an_den_liegen', 'terrasse', 36.5, 11.5, 'an den Liegestühlen'),
    ('am_wegweiser', 'terrasse', 33.5, 16.5, 'am Wegweiser'),
    ('am_tor', 'terrasse', 34.5, 18.5, 'am Tor'),
    ('terrasse_mitte', 'terrasse', 34.5, 13.5, 'mitten auf der Terrasse'),
]


def kleidung(outfit, *zubehoer):
    return {'visualSpecs': {'outfit': outfit} | ({'accessories': list(zubehoer)} if zubehoer else {})}


NEUE = [
    person('hedda', 'Hedda', 'Hedda Seidel', 99, 'w', 'Bewohnerin, Station drei', 'am_sessel',
           {'haut': '#ecd0ba', 'haar': '#f1ede6', 'kopf': 'bun', 'statur': 'slim', 'schnitt': 'dress'}, '#D09A2C', 'Senfgelb',
           'War Tonmeisterin im Fernsehhaus auf der Tannenhöhe. Hört durch drei Wände einen Schlüssel fallen und sagt, welcher.')
    | kleidung('Senfgelbe Strickjacke über langem Kleid', 'Brille an einer Kette'),
    person('brenner', 'Frau Brenner', 'Sonja Brenner', 41, 'w', 'Die Nachtschwester', 'am_dienstplan',
           {'haut': '#e8bd9a', 'haar': '#6b3f26', 'kopf': 'bun', 'statur': 'normal', 'schnitt': 'dress'}, '#3F7D5A', 'Klinikgrün',
           'Milos Mutter. Geht seit elf Jahren nachts über diesen Flur, und der Boden knarrt für sie nicht mehr.')
    | kleidung('Grüner Kittel, weiße Turnschuhe', 'Stift in der Brusttasche'),
    person('wachsmuth', 'Herr Wachsmuth', 'Detlef Wachsmuth', 62, 'm', 'Der Nachtpförtner', 'hinter_der_pforte',
           {'haut': '#e6b996', 'haar': '#8d8a84', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#3B4F78', 'Pförtnerblau',
           'Sitzt seit zwanzig Jahren an der Pforte und löst Kreuzworträtsel. Lässt niemanden hinein, der nicht im Gästebuch steht. Hinaus hat noch nie jemand gefragt.')
    | kleidung('Dunkelblaue Uniformjacke', 'Schnurrbart'),
    person('habicht', 'Herr Habicht', 'Quirin Habicht', 88, 'm', 'War Klavierstimmer', 'am_klavier',
           {'haut': '#edc9ae', 'haar': '#e6e2da', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#7B3F3A', 'Rostrot',
           'Hat sechzig Jahre lang Klaviere gestimmt. Das hier darf er nicht anfassen, sonst merken die anderen, wie sie singen.')
    | kleidung('Rostrote Weste über weißem Hemd, Fliege'),
    person('nothnagel', 'Frau Nothnagel', 'Adele Nothnagel', 93, 'w', 'War Landvermesserin', 'am_fernrohr',
           {'haut': '#e2b48f', 'haar': '#d8d3ca', 'kopf': 'beret', 'statur': 'small', 'schnitt': 'dress'}, '#4F6F8F', 'Kartenblau',
           'Hat die ganze Gegend zu Fuß vermessen. Weiß von jedem Fenster, was man daraus sieht, und wer das nicht wissen sollte.')
    | kleidung('Blaue Strickjacke über dunklem Kleid', 'Brille'),
    person('wenk', 'Herr Wenk', 'Balthasar Wenk', 86, 'm', 'War bei der Rohrpost', 'an_den_karten',
           {'haut': '#f0cfb8', 'haar': '#c9c4ba', 'kopf': 'none', 'statur': 'small', 'schnitt': 'suit'}, '#8A6A2F', 'Messinggelb',
           'Hat vierzig Jahre lang Büchsen durch Rohre geschickt. Glaubt bis heute, dass Briefe zu Fuß nicht ankommen.')
    | kleidung('Brauner Pullover über hellem Hemd', 'Brille'),
]


def pruefe():
    """Kein Möbel in einer Wand oder auf einem anderen, jeder Ort frei und vom Eingang aus erreichbar."""
    felder = {(x, y): r['id'] for r in RAEUME for x in range(r['rechteck']['x'], r['rechteck']['x'] + r['rechteck']['b'])
              for y in range(r['rechteck']['y'], r['rechteck']['y'] + r['rechteck']['l'])}
    belegt = {}
    for e in EINRICHTUNG:
        platz = (e['x'], e['y'])
        if platz not in felder:
            raise SystemExit(f"{e['id']} steht in der Wand")
        if e['blockiert'] and belegt.setdefault(platz, e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[platz]} stehen aufeinander")
    frei = set(felder) - set(belegt)
    for t in TUEREN:
        for x, y in map(tuple, t['kacheln']):
            if (x, y) in felder:
                raise SystemExit(f"{t['id']} liegt nicht in der Wand")
            frei.add((x, y))
    erreicht, offen = set(), [(25, 15)]
    while offen:
        x, y = offen.pop()
        if (x, y) in frei and (x, y) not in erreicht:
            erreicht.add((x, y))
            offen += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for id_, r, x, y, _ in ORTE:
        if felder.get((int(x), int(y))) != r or (int(x), int(y)) not in erreicht:
            raise SystemExit(f'Ort {id_} liegt falsch')
    for e in EINRICHTUNG:
        if not any((e['x'] + dx, e['y'] + dy) in erreicht for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            raise SystemExit(f"An {e['id']} kommt niemand heran")
    if len({o[0] for o in ORTE}) != len(ORTE) or len({e['id'] for e in EINRICHTUNG}) != len(EINRICHTUNG):
        raise SystemExit('Eine Kennung kommt zweimal vor')
    return frei - erreicht


def main():
    tot = pruefe()
    if tot:
        raise SystemExit(f'Nicht erreichbar: {sorted(tot)}')
    detektei = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))
    figuren = [*NEUE, next(f for f in detektei['figuren'] if f['id'] == 'marlies') | {'roleTitle': 'Zu Besuch', 'ermittlungsOrt': 'am_bett'}]
    detektiv = detektei['detektiv'] | {'startRoom': 'eingang', 'ermittlungsOrt': 'an_der_haustuer', 'coordinates': {'x': 29.5, 'y': 15.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'hanghaus', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': BREITE, 'hoehe': HOEHE},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_hanghaus', 'art': 'elektrisch', 'name': 'Nachtbeleuchtung', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'hanghaus', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'hanghaus', 'hinweis': 'Altes Altenheim über der Stadt.', 'aussen': ['terrasse'], 'kulisse': 'tannenhoehe'},
        'setting.json': {'settingId': 'hanghaus', 'schauplatz': 'Das Haus am Hang', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#080b10', 'floor': '#5e5446', 'floorAlt': '#52493d', 'wall': '#34463f', 'wallTop': '#4d6359', 'trim': '#b79a63',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#10151c'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.70, 'nachtLicht': 0.12, 'ratsraum': 'eingang', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
