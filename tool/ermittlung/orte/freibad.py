#!/usr/bin/env python3
"""Baut den Ort „Freibad“: Freibad Lerchenfeld an einem heißen Samstag im Juli.

Oben der Vorplatz am Zaun, die Kassenhalle, die Umkleiden und die Schwimmmeisterei. In der Mitte Kiosk,
Liegewiese und Schwimmerbecken, unten Planschbecken, Sprungbecken mit dem Turm und der Pumpenkeller. Ganz
links unten steht hinter der Hecke das alte Kassenhaus. Dorthin führt nur ein Loch, das man erst finden muss.

    python3 tool/ermittlung/orte/freibad.py
"""
from detektei import ding, person, raum, tuer
from hafen import kleidung
from pruefung import bekannte, schreibe_ort

RAEUME = [
    raum('vorplatz', 'Vorplatz', 1, 1, 12, 6, 'gravel', ['Fahrräder', 'Zaun', 'Kastanie'],
         'Achtzig Fahrräder, eine Kastanie und ein Zaun, durch den man alles sieht, was Geld kostet.'),
    raum('kassenhalle', 'Kasse', 14, 1, 7, 6, 'tiles', ['Drehkreuz', 'Preistafel', 'Kassenbuch'],
         'Ein Drehkreuz, eine Glasscheibe mit einem Loch zum Sprechen und dahinter ein Buch, in dem jeder Tag eine Zeile hat.'),
    raum('umkleiden', 'Umkleiden', 22, 1, 11, 6, 'tiles', ['Kabinen', 'Schließfächer', 'Haartrockner'],
         'Nasse Fliesen, sechs Kabinen und ein Haartrockner, der so laut ist, dass sich hier noch nie zwei Leute verstanden haben.'),
    raum('meisterei', 'Schwimmmeisterei', 34, 1, 9, 6, 'linoleum', ['Mikrofon', 'Fundsachen', 'Pflaster'],
         'Ein Mikrofon, ein Verbandskasten und ein Regal mit neunundvierzig einzelnen Badeschuhen. Sie warten noch.'),
    raum('kiosk', 'Kiosk', 1, 8, 8, 10, 'gravel', ['Pommes in sieben Größen', 'Stehtische', 'Lautsprecher'],
         'Pommes in sieben Größen, von klein bis unvernünftig. Der Lautsprecher auf dem Dach sagt heute nichts.'),
    raum('liegewiese', 'Liegewiese', 10, 8, 12, 10, 'grass', ['Handtücher', 'Sonnenschirme', 'Kastanie'],
         'Handtuch an Handtuch, bis an die Hecke. Es riecht nach Sonnencreme, Gummi und warmem Apfel.'),
    raum('becken', 'Schwimmerbecken', 23, 8, 20, 10, 'gravel', ['fünfzig Meter', 'Startblöcke', 'Hochstuhl'],
         'Fünfzig Meter Türkis. Die Steine am Rand sind so heiß, dass alle auf Zehenspitzen gehen und dabei sehr wichtig aussehen.'),
    raum('altkasse', 'Altes Kassenhaus', 1, 19, 8, 8, 'planks', ['blinde Scheibe', 'alte Preistafel', 'Fernrohr'],
         'Hier ging man früher hinein. Dann kam der neue Eingang, und um diesen herum wuchs die Hecke. Sie hat ihn einfach behalten.'),
    raum('planschbecken', 'Planschbecken', 10, 19, 12, 8, 'gravel', ['Wasserpilz', 'Rutsche', 'Hecke'],
         'Knietief und so warm wie Suppe. In der Mitte steht ein Pilz aus Beton, aus dem es seit fünfundsiebzig Jahren regnet.'),
    raum('sprungbecken', 'Sprungbecken', 23, 19, 14, 8, 'gravel', ['der Zehner', 'Dreimeterbrett', 'Kette'],
         'Der Turm ist weiß und hat drei Stockwerke: fünf, siebeneinhalb und zehn Meter. Das oberste nennt man hier nur den Zehner.'),
    raum('pumpenkeller', 'Pumpenkeller', 38, 19, 5, 8, 'stone', ['Pumpen', 'Ventile', 'Regal mit Dosen'],
         'Drei Pumpen brummen im selben Ton. Wer lange genug hier unten steht, summt mit und merkt es nicht.'),
]

TUEREN = [
    tuer('haupteingang', 'Eingang zur Kasse', 'vorplatz', 'kassenhalle', 13, 4, 'gläserne Schwingtür'),
    tuer('drehkreuz', 'Drehkreuz', 'kassenhalle', 'liegewiese', 17, 7, 'Drehkreuz', quietscht=True),
    tuer('kabinen_tuer', 'Gang zu den Umkleiden', 'kassenhalle', 'umkleiden', 21, 4, 'offener Durchgang'),
    tuer('dusch_tuer', 'Durchgang zum Becken', 'umkleiden', 'becken', 27, 7, 'Durchgang mit Fußbecken'),
    tuer('meister_tuer', 'Tür zur Schwimmmeisterei', 'umkleiden', 'meisterei', 33, 4, 'blaue Tür'),
    tuer('meister_becken', 'Glastür zum Becken', 'meisterei', 'becken', 38, 7, 'Glastür'),
    tuer('kiosk_weg', 'Trampelpfad zum Kiosk', 'kiosk', 'liegewiese', 9, 12, 'Trampelpfad'),
    tuer('wiesen_weg', 'Weg zum Becken', 'liegewiese', 'becken', 22, 13, 'Weg aus Platten'),
    tuer('plansch_weg', 'Weg zum Planschbecken', 'liegewiese', 'planschbecken', 15, 18, 'Weg aus Platten'),
    tuer('turm_weg', 'Weg zum Sprungturm', 'becken', 'sprungbecken', 29, 18, 'Weg aus Platten'),
    tuer('turm_plansch', 'Weg am Beckenrand', 'planschbecken', 'sprungbecken', 22, 24, 'Weg aus Platten'),
    tuer('pumpen_tuer', 'Stahltür zu den Pumpen', 'sprungbecken', 'pumpenkeller', 37, 25, 'Stahltür', quietscht=True),
    tuer('pumpen_stiege', 'Stiege in den Pumpenkeller', 'becken', 'pumpenkeller', 40, 18, 'steile Stiege'),
    tuer('heckenloch', 'Loch in der Hecke', 'planschbecken', 'altkasse', 9, 24, 'Loch in der Hecke'),
]


def wasser(name, x, y, b, l):
    """Ein Becken aus Kacheln, durch die man waten kann."""
    return [ding(f'becken_{name}_{i}_{j}', 'Wasser', 'puddle', i, j, blockiert=False) for j in range(y, y + l) for i in range(x, x + b)]


EINRICHTUNG = [
    # Vorplatz
    ding('raeder_1', 'Fahrrad mit Korb', 'crate', 2, 1),
    ding('raeder_2', 'Fahrrad, sehr klein', 'crate', 3, 1),
    ding('raeder_3', 'Fahrrad mit einer Luftmatratze', 'crate', 4, 1),
    ding('raeder_4', 'Fahrrad ohne Sattel', 'crate', 5, 1),
    ding('vorkastanie', 'Alte Kastanie', 'tree', 9, 2),
    ding('vorbank', 'Bank unter der Kastanie', 'party_bank', 8, 3),
    ding('schaukasten_bad', 'Schaukasten mit fünfundsiebzig Sommern', 'cabinet', 11, 1),
    ding('zaunhecke_1', 'Buchsbaum am Zaun', 'bush', 1, 6),
    ding('zaunhecke_2', 'Buchsbaum am Zaun', 'bush', 2, 6),
    ding('zaunhecke_3', 'Buchsbaum am Zaun', 'bush', 6, 6),
    ding('zaunhecke_4', 'Buchsbaum am Zaun', 'bush', 7, 6),
    ding('vorlaterne', 'Laterne am Eingang', 'party_laterne', 12, 6),
    ding('vormuell', 'Mülltonne voller Eispapier', 'barrel', 12, 1),
    # Kasse
    ding('kassentheke', 'Kasse hinter Glas', 'counter', 15, 3),
    ding('kassentheke_2', 'Kasse mit dem Kassenbuch', 'counter', 16, 3),
    ding('kassentheke_3', 'Kasse mit der Klingel', 'counter', 17, 3),
    ding('kassenstuhl', 'Drehstuhl mit Kissen', 'chair', 16, 1),
    ding('kassentresor', 'Kleiner Geldschrank', 'cabinet', 14, 1),
    ding('kassenbuecher', 'Regal mit dreiunddreißig Kassenbüchern', 'bookshelf', 18, 1),
    ding('preistafel_neu', 'Schwarzes Brett mit den Preisen', 'cabinet', 20, 1),
    ding('kassenventilator', 'Ventilator, sehr bemüht', 'lamp', 14, 6),
    ding('kassenpalme', 'Palme aus Plastik', 'plant', 20, 6),
    # Umkleiden
    ding('kabine_1', 'Badekabine eins', 'wardrobe', 22, 1),
    ding('kabine_2', 'Badekabine zwei', 'wardrobe', 23, 1),
    ding('kabine_3', 'Badekabine drei', 'wardrobe', 24, 1),
    ding('kabine_4', 'Badekabine vier', 'wardrobe', 25, 1),
    ding('kabine_5', 'Badekabine fünf', 'wardrobe', 26, 1),
    ding('kabine_6', 'Badekabine sechs', 'wardrobe', 27, 1),
    ding('faecher_1', 'Schließfächer eins bis vierzig', 'cabinet', 29, 1),
    ding('faecher_2', 'Schließfächer einundvierzig bis achtzig', 'cabinet', 30, 1),
    ding('faecher_3', 'Schließfächer, die klemmen', 'cabinet', 31, 1),
    ding('haartrockner', 'Trockner für Haare, sehr laut', 'cabinet', 32, 6),
    ding('umkleidebank_1', 'Nasse Bank', 'party_bank', 24, 4),
    ding('umkleidebank_2', 'Nasse Bank', 'party_bank', 29, 4),
    ding('waschbecken_bad', 'Waschbecken', 'sink', 22, 6),
    ding('spiegel_bad', 'Standspiegel mit Sprung', 'cabinet', 24, 6),
    # Schwimmmeisterei
    ding('meisterpult', 'Pult mit dem Mikrofon', 'desk', 37, 3),
    ding('meisterstuhl', 'Drehstuhl', 'chair', 37, 2),
    ding('fundregal', 'Regal mit einzelnen Badeschuhen', 'bookshelf', 34, 1),
    ding('fundregal_2', 'Regal mit Vergessenem', 'bookshelf', 35, 1),
    ding('fundkiste', 'Truhe mit Fundsachen', 'crate', 35, 5),
    ding('verbandskasten', 'Schrank mit Pflastern', 'cabinet', 40, 1),
    ding('meisterliege', 'Pritsche für Sonnenstiche', 'bed', 41, 3),
    ding('schluesselbrett_bad', 'Schlüsselbrett', 'cabinet', 38, 1),
    ding('rettungsringe', 'Rettungsring am Haken', 'cabinet', 42, 1),
    ding('meistertisch', 'Tisch mit Thermoskanne', 'table', 34, 3),
    # Kiosk
    ding('kiosktheke_1', 'Theke mit Pommes', 'counter', 3, 10),
    ding('kiosktheke_2', 'Theke mit Eis', 'counter', 4, 10),
    ding('kiosktheke_3', 'Theke mit der Kaffeemaschine', 'counter', 5, 10),
    ding('fritteuse', 'Herd mit zwei Körben', 'stove', 3, 8),
    ding('eistruhe', 'Tiefkühltruhe mit Eis', 'crate', 5, 8),
    ding('kioskkisten', 'Getränkekisten', 'crate', 1, 8),
    ding('kioskkisten_2', 'Getränkekisten', 'crate', 1, 9),
    ding('lautsprecher_kiosk', 'Schrank mit dem Verstärker', 'cabinet', 7, 8),
    ding('stehtisch_1', 'Stehtisch', 'table', 2, 13),
    ding('stehtisch_2', 'Stehtisch', 'table', 6, 14),
    ding('klappstuhl_1', 'Klappstuhl', 'chair', 3, 16),
    ding('klappstuhl_2', 'Klappstuhl', 'chair', 5, 16),
    ding('kioskmuell', 'Mülltonne mit Wespen', 'barrel', 1, 17),
    ding('kiosklaterne', 'Lampionmast', 'party_laterne', 8, 8),
    # Liegewiese
    ding('wiesenkastanie', 'Große Kastanie', 'tree', 11, 9),
    ding('wiesenbaum', 'Birke', 'tree', 20, 9),
    ding('liege_1', 'Liegestuhl mit Handtuch', 'sofa', 12, 12),
    ding('liege_2', 'Liegestuhl', 'sofa', 14, 12),
    ding('liege_3', 'Liegestuhl unter dem Sonnenschirm', 'sofa', 19, 12),
    ding('liege_4', 'Liegestuhl mit einem Roman', 'sofa', 20, 15),
    ding('schirm_1', 'Sonnenschirm, gestreift', 'party_laterne', 13, 11),
    ding('schirm_2', 'Sonnenschirm, gelb', 'party_laterne', 18, 11),
    ding('schirm_3', 'Sonnenschirm mit Fransen', 'party_laterne', 21, 16),
    ding('picknick', 'Korb mit Broten', 'crate', 11, 15),
    ding('wiesenhecke_1', 'Hecke', 'bush', 10, 17),
    ding('wiesenhecke_2', 'Hecke', 'bush', 11, 17),
    ding('wiesenhecke_3', 'Hecke', 'bush', 12, 17),
    ding('rednerpult', 'Lesepult für die Festrede', 'desk', 17, 15),
    # Schwimmerbecken
    *wasser('bahn', 27, 11, 14, 4),
    ding('startblock_1', 'Startblock eins', 'crate', 26, 11),
    ding('startblock_2', 'Startblock zwei', 'crate', 26, 12),
    ding('startblock_3', 'Startblock drei', 'crate', 26, 13),
    ding('startblock_4', 'Startblock vier', 'crate', 26, 14),
    ding('hochstuhl', 'Hochstuhl der Aufsicht', 'armchair', 33, 9),
    ding('leiter_becken', 'Beckenleiter', 'crate', 42, 13),
    ding('stoppuhr_bad', 'Große Stoppuhr', 'clock', 24, 8),
    ding('dusche_bad', 'Dusche, eiskalt', 'bathtub', 30, 8),
    ding('liege_5', 'Liegestuhl am Becken', 'sofa', 36, 17),
    ding('liege_6', 'Liegestuhl am Becken', 'sofa', 38, 17),
    ding('ring_schwimmer', 'Rettungsring mit langer Leine', 'cabinet', 24, 17),
    ding('laterne_schwimmer', 'Laterne am Becken', 'party_laterne', 42, 8),
    # Altes Kassenhaus
    ding('altkassentheke', 'Alte Kasse mit blinder Scheibe', 'counter', 3, 22),
    ding('altkassentheke_2', 'Alte Kasse mit Schublade', 'counter', 4, 22),
    ding('preistafel_alt', 'Alte Preistafel', 'cabinet', 2, 19),
    ding('fernrohr_bad', 'Fernrohr auf drei Beinen', 'statue', 6, 20),
    ding('altschemel', 'Hocker', 'seat', 5, 20),
    ding('altkisten', 'Kiste mit Eintrittskarten', 'crate', 1, 19),
    ding('altdrehkreuz', 'Rostiges Drehkreuz', 'crate', 5, 25),
    ding('altkanne', 'Klapptisch mit Thermoskanne', 'table', 7, 19),
    ding('altlampe', 'Lampe mit Spinnweben', 'lamp', 1, 25),
    ding('altranke', 'Flieder, der hereinwächst', 'bush', 8, 21),
    # Planschbecken
    *wasser('plansch', 13, 21, 5, 3),
    ding('wasserpilz', 'Wasserpilz aus Beton', 'party_brunnen', 15, 20),
    ding('kinderrutsche', 'Kleine Wasserrutsche', 'crate', 18, 20),
    ding('planschhecke_1', 'Hecke', 'bush', 10, 20),
    ding('planschhecke_2', 'Hecke', 'bush', 10, 21),
    ding('planschhecke_3', 'Hecke', 'bush', 10, 22),
    ding('planschhecke_4', 'Hecke', 'bush', 10, 26),
    ding('planschbank', 'Bank für Großeltern', 'party_bank', 14, 26),
    ding('planscheimer', 'Eimer und Schaufel', 'crate', 19, 23),
    ding('planschschirm', 'Sonnenschirm mit Elefanten', 'party_laterne', 20, 20),
    # Sprungbecken
    *wasser('sprung', 25, 21, 7, 4),
    ding('sprungturm', 'Sprungturm mit dem Zehner', 'cabinet', 34, 22),
    ding('turmfuss', 'Leiter zum Sprungturm', 'cabinet', 34, 23),
    ding('dreimeter', 'Sprungbrett, drei Meter', 'cabinet', 28, 20),
    ding('einmeter', 'Sprungbrett, ein Meter', 'cabinet', 26, 20),
    ding('turmkette', 'Schild am Turm', 'crate', 33, 24),
    ding('turmbank', 'Bank mit Blick nach oben', 'party_bank', 30, 26),
    ding('turmlaterne', 'Laterne am Turm', 'party_laterne', 36, 19),
    ding('turmring', 'Rettungsring', 'cabinet', 23, 19),
    # Pumpenkeller
    ding('pumpe_1', 'Pumpe eins', 'barrel', 39, 21),
    ding('pumpe_2', 'Pumpe zwei', 'barrel', 39, 22),
    ding('pumpe_3', 'Pumpe drei', 'barrel', 39, 23),
    ding('ventile', 'Schrank mit Ventilen', 'cabinet', 42, 19),
    ding('dosenregal', 'Regal mit dreiunddreißig Dosen', 'bookshelf', 42, 21),
    ding('chlorfass', 'Tonne mit einem Warnschild und einer Schleife', 'barrel', 42, 24),
    ding('pumpenlampe', 'Kellerlampe', 'lamp', 38, 26),
    ding('pumpentisch', 'Werkbank mit Zangen', 'table', 41, 26),
]

ORTE = [
    ('am_zaun', 'vorplatz', 4.5, 5.5, 'am Zaun'),
    ('unter_der_kastanie', 'vorplatz', 7.5, 4.5, 'unter der Kastanie'),
    ('am_schaukasten_bad', 'vorplatz', 11.5, 2.5, 'am Schaukasten'),
    ('an_den_fahrraedern', 'vorplatz', 3.5, 2.5, 'bei den Fahrrädern'),
    ('vor_dem_eingang_bad', 'vorplatz', 11.5, 4.5, 'vor dem Eingang'),
    ('an_der_kasse_bad', 'kassenhalle', 16.5, 4.5, 'an der Kasse'),
    ('hinter_der_kasse', 'kassenhalle', 15.5, 2.5, 'hinter der Glasscheibe'),
    ('an_den_kassenbuechern', 'kassenhalle', 18.5, 2.5, 'am Regal mit den Kassenbüchern'),
    ('an_der_preistafel', 'kassenhalle', 19.5, 3.5, 'an der Preistafel'),
    ('am_drehkreuz', 'kassenhalle', 17.5, 6.5, 'am Drehkreuz'),
    ('kassenmitte', 'kassenhalle', 15.5, 5.5, 'mitten in der Kassenhalle'),
    ('an_den_kabinen', 'umkleiden', 25.5, 2.5, 'an den Kabinen'),
    ('an_den_faechern_bad', 'umkleiden', 30.5, 2.5, 'an den Schließfächern'),
    ('am_haartrockner', 'umkleiden', 31.5, 5.5, 'am Haartrockner'),
    ('am_spiegel_bad', 'umkleiden', 25.5, 5.5, 'am Spiegel'),
    ('am_mikrofon_bad', 'meisterei', 38.5, 3.5, 'am Mikrofon'),
    ('an_den_fundsachen', 'meisterei', 36.5, 4.5, 'an der Truhe mit Fundsachen'),
    ('an_den_badeschuhen', 'meisterei', 34.5, 2.5, 'am Regal mit den Badeschuhen'),
    ('an_der_pritsche', 'meisterei', 40.5, 4.5, 'an der Pritsche'),
    ('an_der_glastuer', 'meisterei', 38.5, 5.5, 'an der Glastür'),
    ('an_der_kiosktheke', 'kiosk', 4.5, 11.5, 'an der Theke'),
    ('hinter_der_kiosktheke', 'kiosk', 4.5, 9.5, 'hinter der Theke'),
    ('am_verstaerker', 'kiosk', 7.5, 9.5, 'am Verstärker'),
    ('am_stehtisch_bad', 'kiosk', 3.5, 13.5, 'am Stehtisch'),
    ('an_den_klappstuehlen', 'kiosk', 4.5, 15.5, 'an den Klappstühlen'),
    ('unter_dem_sonnenschirm', 'liegewiese', 19.5, 13.5, 'unter dem gelben Sonnenschirm'),
    ('auf_der_wiese', 'liegewiese', 15.5, 13.5, 'mitten auf der Wiese'),
    ('am_picknickkorb', 'liegewiese', 12.5, 15.5, 'am Korb mit den Broten'),
    ('am_rednerpult', 'liegewiese', 17.5, 16.5, 'am Rednerpult'),
    ('unter_der_grossen_kastanie', 'liegewiese', 12.5, 10.5, 'unter der großen Kastanie'),
    ('hinter_dem_drehkreuz', 'liegewiese', 16.5, 9.5, 'hinter dem Drehkreuz'),
    ('an_den_startbloecken', 'becken', 25.5, 12.5, 'an den Startblöcken'),
    ('am_hochstuhl', 'becken', 34.5, 9.5, 'am Hochstuhl'),
    ('an_der_stoppuhr', 'becken', 24.5, 9.5, 'an der großen Stoppuhr'),
    ('am_beckenrand', 'becken', 31.5, 15.5, 'am Beckenrand'),
    ('im_flachen', 'becken', 28.5, 13.5, 'im flachen Wasser'),
    ('an_der_dusche_bad', 'becken', 30.5, 9.5, 'an der kalten Dusche'),
    ('an_den_beckenliegen', 'becken', 37.5, 16.5, 'bei den Liegestühlen am Becken'),
    ('an_der_alten_kasse', 'altkasse', 3.5, 23.5, 'an der alten Kasse'),
    ('hinter_der_alten_kasse', 'altkasse', 3.5, 21.5, 'hinter der blinden Scheibe'),
    ('am_fernrohr_bad', 'altkasse', 6.5, 21.5, 'am Fernrohr'),
    ('an_der_alten_preistafel', 'altkasse', 2.5, 20.5, 'an der alten Preistafel'),
    ('am_heckenloch_innen', 'altkasse', 7.5, 24.5, 'innen am Loch in der Hecke'),
    ('am_heckenloch', 'planschbecken', 11.5, 24.5, 'an der Hecke'),
    ('am_wasserpilz', 'planschbecken', 15.5, 22.5, 'unter dem Wasserpilz'),
    ('an_der_grosselternbank', 'planschbecken', 14.5, 25.5, 'an der Bank für Großeltern'),
    ('an_der_rutsche', 'planschbecken', 19.5, 21.5, 'an der Rutsche'),
    ('am_turmfuss', 'sprungbecken', 35.5, 24.5, 'am Fuß des Turms'),
    ('am_turmschild', 'sprungbecken', 33.5, 25.5, 'an der Kette mit dem Schild'),
    ('am_dreimeterbrett', 'sprungbecken', 27.5, 19.5, 'am Dreimeterbrett'),
    ('an_der_turmbank', 'sprungbecken', 29.5, 25.5, 'an der Bank mit Blick nach oben'),
    ('am_sprungbecken', 'sprungbecken', 24.5, 23.5, 'am Rand des Sprungbeckens'),
    ('im_sprungbecken', 'sprungbecken', 28.5, 23.5, 'im Sprungbecken'),
    ('hinter_dem_turm', 'sprungbecken', 35.5, 20.5, 'hinter dem Turm'),
    ('an_den_pumpen', 'pumpenkeller', 40.5, 22.5, 'an den Pumpen'),
    ('am_dosenregal', 'pumpenkeller', 41.5, 21.5, 'am Regal mit den Dosen'),
    ('an_den_ventilen', 'pumpenkeller', 41.5, 19.5, 'an den Ventilen'),
]

NEUE = [
    person('ilse', 'Frau Rademacher', 'Ilse Rademacher', 61, 'w', 'Sitzt an der Kasse', 'hinter_der_kasse',
           {'haut': '#f0c9a8', 'haar': '#9b9792', 'kopf': 'bun', 'statur': 'slim', 'schnitt': 'dress'}, '#3F7F93', 'Kachelblau',
           'Zählt alles zweimal. Seit dreiunddreißig Sommern kommt dabei dasselbe heraus: zu viel.')
    | kleidung('Hellblaue Kittelbluse, Lesebrille an einer Kette', 'Brille'),
    person('theo', 'Herr Lindemann', 'Theodor Lindemann', 80, 'm', 'Saß früher an der Kasse', 'am_fernrohr_bad',
           {'haut': '#d9a884', 'haar': '#f4f1ea', 'kopf': 'cap', 'statur': 'small', 'schnitt': 'suit'}, '#7A5C3E', 'Kassenbraun',
           'Kommt jeden Morgen um sieben als Erster. Sagt immer dasselbe und meint etwas anderes.')
    | kleidung('Kurzärmliges Hemd, Schirmmütze mit der Aufschrift Kasse', 'Fernglas'),
    person('goran', 'Herr Perko', 'Goran Perko', 47, 'm', 'Schwimmmeister', 'am_hochstuhl',
           {'haut': '#d59a72', 'haar': '#2b2523', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#C4402F', 'Trillerrot',
           'Hat eine Stimme, die bis zum Parkplatz reicht. In dieser Woche flüstert er.')
    | kleidung('Weißes Hemd mit rotem Aufdruck, kurze Hose, Trillerpfeife'),
    person('dorle', 'Frau Wieland', 'Dorle Wieland', 71, 'w', 'Springt seit sechsundfünfzig Jahren', 'an_der_turmbank',
           {'haut': '#c98d66', 'haar': '#e9e4da', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'dress'}, '#2D6FA8', 'Schwalbenblau',
           'Alle nennen sie die Schwalbe. Zum Jubiläum springt sie vom Zehner. Das steht im Programm.')
    | kleidung('Dunkelblauer Badeanzug, Bademantel mit einem gestickten Vogel'),
    person('stolze', 'Frau Doktor Stolze', 'Dr. Almut Stolze', 53, 'w', 'Stadträtin für Bäder, Parkplätze und Laub', 'am_rednerpult',
           {'haut': '#efc7a6', 'haar': '#5a3327', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'dress'}, '#6D3F72', 'Amtsviolett',
           'Ihre Rede hat vierzehn Seiten. Ihre Uhr geht auf die Sekunde. Ihre Schuhe sind für Rasen nicht gemacht.')
    | kleidung('Violettes Kostüm, Aktenmappe, spitze Schuhe', 'Klemmbrett'),
    person('bibi', 'Bibi', 'Bibi Santos', 34, 'w', 'Pommes, Eis und Meinung', 'hinter_der_kiosktheke',
           {'haut': '#a8683f', 'haar': '#1d1512', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'dress'}, '#E39A2D', 'Pommesgelb',
           'Macht die lauteste Musik im ganzen Tal. Seit Mittwoch macht sie keine und sagt nicht, warum.')
    | kleidung('Gelbe Schürze, Kopftuch, große Ohrringe'),
    person('emil', 'Emil', 'Emil Sauer', 7, 'm', 'Steht am Zaun', 'am_zaun',
           {'haut': '#f3cdae', 'haar': '#c9873d', 'kopf': 'none', 'statur': 'small', 'schnitt': 'suit'}, '#4C9A5B', 'Froschgrün',
           'Hat ein Handtuch, eine Badehose und vierzig Cent zu wenig.')
    | kleidung('Grüne Badehose, Handtuch mit Fröschen um den Hals'),
    person('rui', 'Rui', 'Rui Santos', 29, 'm', 'Stoppt die Zeiten beim Schwimmverein', 'an_den_klappstuehlen',
           {'haut': '#a8683f', 'haar': '#1d1512', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit'}, '#2F8F83', 'Startsignalgrün',
           'Bibis Bruder. Hört nichts und sieht alles. Wartet seit sieben Wochen darauf, dass ihn jemand etwas fragt.')
    | kleidung('Grünes Vereinshemd, kurze Hose, Stoppuhr um den Hals', 'Notizblock'),
    # Sie sieht aus wie im März; dort steht sie nur im Kapitel und nicht auf der Karte.
    person('jette', 'Jette', 'Jette Tietjen', 12, 'w', 'Hat keine Angst vor Brettern', 'am_sprungbecken',
           {'haut': '#efc8a8', 'haar': '#4a3626', 'kopf': 'none', 'statur': 'small', 'schnitt': 'suit'}, '#C2572B', 'Rostrot',
           'Springt zuerst und denkt danach. Bisher ging das immer gut aus.')
    | kleidung('Roter Badeanzug, darüber ein Hemd ihres Vaters'),
]

BEKANNTE = [
    ('marlies', 'theater', 'Hat einen Liegestuhl', 'unter_dem_sonnenschirm'),
    ('walter', 'haus', 'In Badehose und Dienstmütze', 'kassenmitte'),
    ('milo', 'haus', 'Hat eine Dauerkarte', 'am_dreimeterbrett'),
    ('brenner', 'haus', 'Kommt nach dem Dienst', 'an_den_beckenliegen'),
]


def main():
    schreibe_ort(
        'freibad', raster=(44, 28), raeume=RAEUME, tueren=TUEREN, einrichtung=EINRICHTUNG, orte=ORTE, figuren=NEUE + bekannte(BEKANNTE), start='vor_dem_eingang_bad',
        licht='Laternen im ganzen Bad',
        welt={'hinweis': 'Freibad Lerchenfeld, an einem heißen Samstag im Juli.',
              'aussen': ['vorplatz', 'kiosk', 'liegewiese', 'becken', 'planschbecken', 'sprungbecken'], 'kulisse': 'kleingarten'},
        setting={'schauplatz': 'Das Freibad Lerchenfeld', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#08171b', 'floor': '#c9b48c', 'floorAlt': '#bda77f', 'wall': '#3d7683', 'wallTop': '#6fa9b1', 'trim': '#f0dcae',
                        'accent': '#f2a33c', 'light': '#fff0c4', 'danger': '#d2482f', 'text': '#f8f3e4', 'fog': '#143038'},
            'wetter': 'none', 'blitze': False, 'tagLicht': 1.0, 'nachtLicht': 0.14, 'ratsraum': 'liegewiese', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
