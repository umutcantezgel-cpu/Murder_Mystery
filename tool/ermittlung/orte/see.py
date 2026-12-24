#!/usr/bin/env python3
"""Baut den Ort „See“: das Ausflugsschiff „Geduld“ in einer Nacht im August, dazu Pension und Steg.

In der Mitte liegt das Schiff, Bug nach rechts: oben Sonnendeck und Ruderhaus, unten Maschine, Kajüte, Kombüse
und Salon. Ein Rundweg führt über Achterdeck und Vordeck einmal ganz herum. Hinten hängt das Ruderboot, dahinter
die Badeinsel. Das Ufer mit Steg, Garten und Pension fehlt auf der Karte, bis das Schiff dort anlegt
(`verborgen=` im Kapitel). Räume mit „schiff“ in der Kennung bekommen zusammen einen Rumpf (`kulisse_see.dart`).

    python3 tool/ermittlung/orte/see.py
"""
from detektei import ding, person, raum, tuer
from pruefung import bekannte, schreibe_ort

RAEUME = [
    # Pension und Ufer
    raum('fruehstueck', 'Frühstücksraum', 1, 1, 10, 5, 'planks', ['drei Tische', 'Stuhl am Fenster', 'Klavier'],
         'Drei Tische mit gebügelten Decken. Am Fenster steht ein Stuhl, auf den sich keiner setzt. Er wird trotzdem jeden Tag abgestaubt.'),
    raum('pensionskueche', 'Pensionsküche', 12, 1, 6, 5, 'tiles', ['Eierkocher', 'Herd', 'Bord mit Tassen'],
         'Ein Herd, ein Eierkocher und eine Uhr, die nur bis sechs Minuten zählt. Länger dauert hier nichts.'),
    raum('diele', 'Diele', 19, 1, 7, 5, 'carpet', ['Schlüsselbrett', 'Gästebuch', 'Standuhr'],
         'Ein Schlüsselbrett mit vier Haken, ein Gästebuch und ein Teppich, der Gäste schon an der Tür langsamer macht.'),
    raum('zimmer_vier', 'Zimmer vier', 27, 1, 8, 5, 'planks', ['Bett am Fenster', 'Notenblatt', 'Wollsocken'],
         'Das Zimmer mit der Amsel. Unter dem Fenster stehen zwei Paar Hausschuhe und warten auf nichts Besonderes.'),
    raum('garten_see', 'Garten am Ufer', 1, 7, 34, 5, 'grass', ['Apfelbaum', 'Wäscheleine', 'Gartentisch'],
         'Gras bis ans Wasser und ein Apfelbaum, in dem jemand wohnt, der um fünf aufsteht.'),
    raum('steg', 'Steg', 13, 13, 5, 3, 'planks', ['Poller', 'Laterne'],
         'Bohlen, zwei Poller und ein Schild. Auf dem Schild steht, wer hier nicht anlegen darf.'),
    # Schiff
    raum('schiff_achterdeck', 'Achterdeck', 1, 17, 7, 11, 'planks', ['Decken', 'Lautsprecher', 'Angelplatz'],
         'Hinten ist es am ruhigsten. Hier sitzen die Leute, die lieber sehen, wo sie herkommen.'),
    raum('schiff_sonnendeck', 'Sonnendeck', 9, 17, 17, 5, 'planks', ['Liegestühle', 'Lampions', 'Fernrohr'],
         'Zwei Reihen Liegestühle unter Lampions. Tagsüber Sonne, abends Sterne, und beides kostet nichts extra.'),
    raum('schiff_ruderhaus', 'Ruderhaus', 27, 17, 8, 5, 'planks', ['Steuerrad', 'Funkgerät', 'Kartentisch'],
         'Ein Steuerrad, ein Funkgerät und ein Schild: „Nicht mit dem Kapitän sprechen.“ Darunter steht: „Er antwortet sowieso nicht.“'),
    raum('schiff_maschine', 'Maschinenraum', 9, 23, 5, 5, 'concrete', ['Schiffsdiesel', 'Werkbank', 'Ölkannen'],
         'Ein grüner Diesel, so groß wie ein Klavier, und genauso oft gestimmt.'),
    raum('schiff_kajuete', 'Kajüte', 15, 23, 4, 5, 'carpet', ['Koje', 'Bordbücher', 'Bullauge'],
         'Eine Koje, ein Bord mit Büchern und zwei Haken an der Wand. An einem hängt eine Jacke. Der andere ist blank geputzt.'),
    raum('schiff_kombuese', 'Kombüse', 20, 23, 5, 5, 'tiles', ['Kaffeemaschine', 'Kuchen', 'Durchreiche'],
         'So schmal, dass man sich zum Umrühren absprechen muss. Es riecht nach Kaffee und Pflaumenkuchen.'),
    raum('schiff_salon', 'Salon', 26, 23, 9, 5, 'parquet', ['Tische', 'Klavier', 'Fahrplan von früher'],
         'Tische mit kleinen Lampen und ein gerahmter Fahrplan. Eine Haltestelle darauf ist mit dem Lineal durchgestrichen.'),
    raum('schiff_vordeck', 'Vordeck', 36, 17, 6, 11, 'planks', ['Schiffsglocke', 'Ankerwinde', 'Bugbank'],
         'Hier ist das Schiff zu Ende und der See fängt an. Wer hier steht, redet leiser.'),
    # Hinter dem Schiff
    raum('ruderboot', 'Ruderboot', 3, 29, 3, 6, 'planks', ['zwei Riemen', 'frische Farbe'],
         'Grün gestrichen, und zwar vor Kurzem. Man klebt ein wenig fest, wenn man zu lange nachdenkt.'),
    raum('badeinsel', 'Badeinsel', 7, 32, 9, 5, 'planks', ['Leiter', 'Tisch für zwei'],
         'Bohlen auf vier Tonnen, mitten im See. Tagsüber springen Kinder hinunter. Nachts springt niemand.'),
    raum('tretschwan', 'Tretschwan', 17, 33, 3, 3, 'planks', ['zwei Pedale', 'Postsack'],
         'Zwei Pedale, ein Lenkrad und ein sehr langer Hals. Schneller als Gehen ist es nicht.'),
]

TUEREN = [
    tuer('kuechentuer_pension', 'Schwingtür zur Küche', 'fruehstueck', 'pensionskueche', 11, 3, 'Schwingtür'),
    tuer('dielentuer', 'Tür zur Diele', 'pensionskueche', 'diele', 18, 3, 'weiße Holztür'),
    tuer('tuer_vier', 'Tür von Zimmer vier', 'diele', 'zimmer_vier', 26, 3, 'Tür mit einer Messingvier'),
    tuer('terrassentuer', 'Terrassentür', 'fruehstueck', 'garten_see', 5, 6, 'Glastür'),
    tuer('haustuer_pension', 'Haustür der Pension', 'diele', 'garten_see', 22, 6, 'blaue Haustür', quietscht=True),
    tuer('stegpforte', 'Pforte zum Steg', 'garten_see', 'steg', 15, 12, 'kleine Pforte'),
    tuer('gangway', 'Laufplanke', 'steg', 'schiff_sonnendeck', 15, 16, 'Laufplanke mit Geländer'),
    tuer('heckpforte', 'Pforte zum Achterdeck', 'schiff_achterdeck', 'schiff_sonnendeck', 8, 19, 'Pforte in der Reling'),
    tuer('ruderhaustuer', 'Schiebetür zum Ruderhaus', 'schiff_sonnendeck', 'schiff_ruderhaus', 26, 19, 'Schiebetür mit Messinggriff'),
    tuer('brueckentuer', 'Vordere Tür vom Ruderhaus', 'schiff_ruderhaus', 'schiff_vordeck', 35, 19, 'schmale Tür'),
    tuer('maschinentuer', 'Schott zum Maschinenraum', 'schiff_achterdeck', 'schiff_maschine', 8, 25, 'schwere Eisentür', quietscht=True),
    tuer('kajuetentuer', 'Tür zur Kajüte', 'schiff_maschine', 'schiff_kajuete', 14, 25, 'schmale Tür mit einem Haken'),
    tuer('kombuesentuer', 'Tür zur Kombüse', 'schiff_kajuete', 'schiff_kombuese', 19, 25, 'halbe Tür'),
    tuer('salontuer', 'Durchgang zum Salon', 'schiff_kombuese', 'schiff_salon', 25, 25, 'offener Durchgang'),
    tuer('niedergang', 'Niedergang', 'schiff_sonnendeck', 'schiff_kombuese', 22, 22, 'steile Treppe'),
    tuer('salontuer_vorn', 'Schwingtür zum Vordeck', 'schiff_salon', 'schiff_vordeck', 35, 25, 'Schwingtür mit Bullauge'),
    tuer('bootspforte', 'Pforte über dem Ruderboot', 'schiff_achterdeck', 'ruderboot', 4, 28, 'Pforte mit einer Strickleiter'),
    tuer('inselleiter', 'Leiter zur Badeinsel', 'ruderboot', 'badeinsel', 6, 33, 'nasse Leiter'),
    tuer('schwanenbrett', 'Brett zum Tretschwan', 'badeinsel', 'tretschwan', 16, 34, 'schmales Brett'),
]

EINRICHTUNG = [
    # Frühstücksraum
    ding('buffet', 'Anrichte mit dem Frühstück', 'cabinet', 2, 1),
    ding('buffet_2', 'Anrichte mit Marmeladen', 'cabinet', 3, 1),
    ding('stuhl_am_fenster', 'Der Stuhl am Fenster', 'armchair', 1, 5),
    ding('ftisch_1', 'Frühstückstisch', 'table', 3, 3),
    ding('fstuhl_1', 'Stuhl', 'chair', 2, 3),
    ding('fstuhl_2', 'Stuhl', 'chair', 4, 3),
    ding('ftisch_2', 'Frühstückstisch', 'table', 7, 3),
    ding('fstuhl_3', 'Stuhl', 'chair', 6, 3),
    ding('fstuhl_4', 'Stuhl', 'chair', 8, 3),
    ding('pensionsklavier', 'Klavier mit einer Vase', 'piano', 9, 1),
    ding('fruehstueckslampe', 'Lampe mit Fransen', 'lamp', 10, 5),
    ding('fruehstuecksfarn', 'Farn', 'plant', 1, 1),
    # Küche
    ding('eierkocher', 'Tisch mit dem Eierkocher', 'table', 15, 3),
    ding('pensionsherd', 'Herd', 'stove', 13, 1),
    ding('pensionsspuele', 'Spüle', 'sink', 14, 1),
    ding('pensionstassen', 'Bord mit zwanzig Tassen', 'cabinet', 16, 1),
    ding('pensionseis', 'Kühlschrank mit einem Zettel', 'fridge', 17, 1),
    ding('kuechenlampe_pension', 'Küchenlampe', 'lamp', 12, 5),
    # Diele
    ding('schluesselbrett_pension', 'Schlüsselbrett mit vier Haken', 'cabinet', 20, 1),
    ding('gaestebuch', 'Empfang mit dem Gästebuch', 'counter', 22, 1),
    ding('dielenuhr', 'Standuhr', 'clock', 24, 1),
    ding('dielenbank', 'Bank für Stiefel', 'seat', 19, 5),
    ding('dielenlampe', 'Dielenlampe', 'lamp', 25, 5),
    # Zimmer vier
    ding('bett_vier', 'Bett am Fenster', 'bed', 29, 1),
    ding('bett_vier_2', 'Das andere Bett', 'bed', 31, 1),
    ding('schrank_vier', 'Kleiderschrank', 'wardrobe', 34, 1),
    ding('tisch_vier', 'Schreibtisch mit Notenpapier', 'desk', 33, 4),
    ding('sessel_vier', 'Sessel am Fenster zum Garten', 'armchair', 28, 5),
    ding('lampe_vier', 'Nachttischlampe', 'lamp', 27, 1),
    # Garten
    ding('apfelbaum', 'Apfelbaum mit der Amsel', 'tree', 29, 9),
    ding('gartentisch', 'Gartentisch', 'table', 8, 9),
    ding('gartenstuhl_1', 'Gartenstuhl', 'chair', 7, 9),
    ding('gartenstuhl_2', 'Gartenstuhl', 'chair', 9, 9),
    ding('waescheleine', 'Wäscheleine mit vier Laken', 'party_laterne', 25, 8),
    ding('gartenrosen', 'Rosen am Haus', 'bush', 19, 7),
    ding('gartenrosen_2', 'Rosen am Haus', 'bush', 26, 7),
    ding('gartenlaterne', 'Gartenlaterne', 'party_laterne', 12, 8),
    ding('gartenlaterne_2', 'Gartenlaterne', 'party_laterne', 33, 10),
    ding('pensionsrad', 'Fahrrad mit Korb', 'crate', 2, 8),
    ding('pensionsbank', 'Bank mit Blick auf den See', 'party_bank', 20, 10),
    # Steg
    ding('stegpoller_1', 'Hafenpoller, ganz blank', 'crate', 13, 15),
    ding('stegpoller_2', 'Hafenpoller mit einem Nest', 'crate', 17, 15),
    ding('stegschild', 'Laterne mit dem Schild', 'party_laterne', 17, 13),
    # Achterdeck
    ding('deckenkisten', 'Truhe mit den Decken', 'crate', 1, 18),
    ding('deckenkisten_2', 'Truhe mit noch mehr Decken', 'crate', 1, 20),
    ding('lautsprecherpult', 'Lichtpult mit dem Tonbandgerät', 'desk', 6, 22),
    ding('heckring', 'Rettungsring mit dem Namen Geduld', 'cabinet', 7, 17),
    ding('heckbank_1', 'Bank am Heck', 'party_bank', 3, 22),
    ding('heckbank_2', 'Bank am Heck', 'party_bank', 3, 25),
    ding('angelkiste', 'Seekiste der Familie Kraut', 'crate', 1, 27),
    ding('hecklaterne', 'Hecklaterne', 'party_laterne', 7, 27),
    ding('heckpoller', 'Hafenpoller mit einer langen Leine', 'crate', 6, 27),
    # Sonnendeck
    ding('liege_1', 'Liegestuhl', 'sofa', 10, 18),
    ding('liege_2', 'Liegestuhl', 'sofa', 12, 18),
    ding('liege_3', 'Liegestuhl von Frau Doktor Pohl', 'sofa', 18, 18),
    ding('liege_4', 'Liegestuhl', 'sofa', 20, 18),
    ding('liege_5', 'Liegestuhl', 'sofa', 22, 18),
    ding('lampion_1', 'Mast mit Lampions', 'party_laterne', 11, 21),
    ding('lampion_2', 'Mast mit Lampions', 'party_laterne', 17, 21),
    ding('lampion_3', 'Mast mit Lampions', 'party_laterne', 24, 21),
    ding('deckfernrohr', 'Fernrohr an der Reling', 'cabinet', 24, 17),
    ding('kissenkiste', 'Truhe mit Kissen', 'crate', 9, 21),
    ding('sonnenring', 'Rettungsring an der Reling', 'cabinet', 13, 21),
    # Ruderhaus
    ding('steuerrad', 'Steuerrad der Geduld', 'desk', 33, 19),
    ding('zuendung', 'Pult mit dem Schlüssel der Maschine', 'desk', 33, 18),
    ding('bordfunk', 'Tisch mit dem Funkgerät', 'desk', 30, 17),
    ding('seekarte', 'Kartentisch mit dem See', 'table', 29, 20),
    ding('kapitaensstuhl', 'Hocker des Kapitäns', 'seat', 32, 20),
    ding('bordlampe', 'Lampe über dem Kartentisch', 'lamp', 27, 17),
    ding('flaggenschrank', 'Schrank mit Flaggen', 'cabinet', 28, 17),
    # Maschinenraum
    ding('schiffsdiesel', 'Schiffsdiesel, grün', 'crate', 11, 25),
    ding('schiffsdiesel_2', 'Schiffsdiesel, die andere Hälfte', 'crate', 12, 25),
    ding('maschinenwerkbank', 'Werkbank mit Öllappen', 'table', 10, 23),
    ding('werkzeug_maschine', 'Werkzeugschrank', 'cabinet', 12, 23),
    ding('kohlensack', 'Eimer mit Putzwolle', 'crate', 9, 27),
    ding('maschinenlampe', 'Handlampe am Haken', 'lamp', 13, 27),
    # Kajüte
    ding('kapitaenskoje', 'Koje des Kapitäns', 'bed', 17, 23),
    ding('bordbuecher', 'Regal mit den Bordbüchern', 'bookshelf', 15, 23),
    ding('kajuetentisch', 'Klapptisch mit einer Kerze', 'table', 18, 26),
    ding('kajuetenlampe', 'Kajütenlampe', 'lamp', 15, 27),
    # Kombüse
    ding('kombuesenherd', 'Kleiner Herd mit Kanne', 'stove', 20, 23),
    ding('kombuesenspuele', 'Spüle', 'sink', 21, 23),
    ding('kuchentheke', 'Theke mit Pflaumenkuchen', 'counter', 23, 26),
    ding('tassenbord_schiff', 'Bord mit sechzig Tassen', 'cabinet', 24, 23),
    ding('kombuesenlampe', 'Kombüsenlampe', 'lamp', 20, 27),
    # Salon
    ding('salontisch_1', 'Tisch mit der kleinen Lampe', 'table', 28, 26),
    ding('salonstuhl_1', 'Stuhl', 'chair', 27, 26),
    ding('salonstuhl_2', 'Stuhl', 'chair', 29, 26),
    ding('salontisch_2', 'Tisch mit Spielkarten', 'table', 32, 26),
    ding('salonstuhl_3', 'Stuhl', 'chair', 31, 26),
    ding('salonstuhl_4', 'Stuhl', 'chair', 33, 26),
    ding('salonklavier', 'Bordklavier', 'piano', 28, 23),
    ding('alter_fahrplan', 'Schaukasten mit dem alten Fahrplan', 'cabinet', 31, 23),
    ding('musterkoffer', 'Musterkoffer mit Anhängern', 'luggage', 34, 23),
    ding('salonlampe', 'Salonlampe', 'lamp', 34, 27),
    ding('salonlampe_2', 'Salonlampe', 'lamp', 26, 27),
    # Vordeck
    ding('schiffsglocke', 'Schiffsglocke der Geduld', 'cabinet', 40, 18),
    ding('ankerwinde', 'Ankerwinde mit Kabeltrommel', 'crate', 41, 22),
    ding('bugbank_1', 'Bank am Bug', 'party_bank', 39, 24),
    ding('bugbank_2', 'Bank am Bug', 'party_bank', 39, 20),
    ding('buglaterne', 'Buglaterne', 'party_laterne', 41, 27),
    ding('bugkiste', 'Truhe mit Schwimmwesten', 'crate', 36, 27),
    # Ruderboot und Badeinsel
    ding('bootskorb', 'Korb mit Obst', 'crate', 3, 34),
    ding('inseltisch', 'Klapptisch für zwei', 'table', 11, 34),
    ding('inselstuhl_1', 'Klappstuhl', 'chair', 10, 34),
    ding('inselstuhl_2', 'Klappstuhl', 'chair', 12, 34),
    ding('insellaterne', 'Laterne auf der Badeinsel', 'party_laterne', 15, 32),
    ding('inselkiste', 'Truhe mit einer großen Decke', 'crate', 14, 36),
    ding('inselring', 'Rettungsring', 'cabinet', 7, 36),
    ding('schwanenhals', 'Kopf vom Tretschwan', 'statue', 19, 34),
]

ORTE = [
    ('am_buffet_see', 'fruehstueck', 3.5, 2.5, 'am Frühstück'),
    ('am_fensterstuhl', 'fruehstueck', 2.5, 5.5, 'am Stuhl am Fenster'),
    ('am_pensionsklavier', 'fruehstueck', 9.5, 2.5, 'am Klavier mit der Vase'),
    ('mitten_im_fruehstueck', 'fruehstueck', 5.5, 4.5, 'mitten im Frühstücksraum'),
    ('am_eierkocher', 'pensionskueche', 14.5, 4.5, 'am Eierkocher'),
    ('am_pensionsherd', 'pensionskueche', 13.5, 2.5, 'am Herd'),
    ('am_schluesselbrett_see', 'diele', 20.5, 2.5, 'am Schlüsselbrett'),
    ('am_gaestebuch', 'diele', 22.5, 2.5, 'am Gästebuch'),
    ('am_bett_vier', 'zimmer_vier', 30.5, 3.5, 'am Bett'),
    ('am_fenster_vier', 'zimmer_vier', 29.5, 5.5, 'am Fenster zum Garten'),
    ('unter_dem_apfelbaum', 'garten_see', 28.5, 10.5, 'unter dem Apfelbaum'),
    ('am_gartentisch', 'garten_see', 8.5, 10.5, 'am Gartentisch'),
    ('gartenweg_see', 'garten_see', 15.5, 9.5, 'auf dem Weg zum Steg'),
    ('an_der_uferbank', 'garten_see', 21.5, 11.5, 'an der Bank am Ufer'),
    ('an_der_waescheleine', 'garten_see', 24.5, 9.5, 'an der Wäscheleine'),
    ('auf_dem_steg', 'steg', 15.5, 14.5, 'auf dem Steg'),
    ('am_stegschild', 'steg', 16.5, 13.5, 'am Schild'),
    ('an_den_deckentruhen', 'schiff_achterdeck', 2.5, 19.5, 'an den Truhen mit den Decken'),
    ('am_lichtpult_see', 'schiff_achterdeck', 5.5, 23.5, 'am Lichtpult'),
    ('hinter_dem_lichtpult', 'schiff_achterdeck', 6.5, 21.5, 'hinter dem Lichtpult'),
    ('auf_der_heckbank', 'schiff_achterdeck', 3.5, 23.5, 'an der Bank am Heck'),
    ('am_angelplatz', 'schiff_achterdeck', 2.5, 26.5, 'am Angelplatz'),
    ('an_der_heckreling', 'schiff_achterdeck', 1.5, 23.5, 'an der Reling am Heck'),
    ('an_der_heckleine', 'schiff_achterdeck', 5.5, 26.5, 'am Poller mit der langen Leine'),
    ('an_der_bootspforte', 'schiff_achterdeck', 4.5, 27.5, 'an der Strickleiter'),
    ('heckmitte', 'schiff_achterdeck', 4.5, 20.5, 'mitten auf dem Achterdeck'),
    ('am_ersten_liegestuhl', 'schiff_sonnendeck', 11.5, 19.5, 'an den Liegestühlen'),
    ('am_liegestuhl_pohl', 'schiff_sonnendeck', 17.5, 19.5, 'am Liegestuhl von Frau Doktor Pohl'),
    ('sonnendeckmitte', 'schiff_sonnendeck', 14.5, 19.5, 'mitten auf dem Sonnendeck'),
    ('am_deckfernrohr', 'schiff_sonnendeck', 23.5, 18.5, 'am Fernrohr'),
    ('am_niedergang', 'schiff_sonnendeck', 21.5, 20.5, 'am Niedergang'),
    ('an_der_ruderhaustuer', 'schiff_sonnendeck', 25.5, 20.5, 'vor dem Ruderhaus'),
    ('an_der_laufplanke_see', 'schiff_sonnendeck', 15.5, 17.5, 'an der Laufplanke'),
    ('am_steuerrad_see', 'schiff_ruderhaus', 32.5, 19.5, 'am Steuerrad'),
    ('an_der_zuendung', 'schiff_ruderhaus', 32.5, 18.5, 'am Pult mit dem Schlüssel'),
    ('am_bordfunk', 'schiff_ruderhaus', 30.5, 18.5, 'am Funkgerät'),
    ('am_seekartentisch', 'schiff_ruderhaus', 28.5, 20.5, 'am Kartentisch'),
    ('hinter_dem_steuer', 'schiff_ruderhaus', 34.5, 20.5, 'hinter dem Steuerrad'),
    ('am_schiffsdiesel', 'schiff_maschine', 11.5, 26.5, 'am Schiffsdiesel'),
    ('an_der_maschinenwerkbank', 'schiff_maschine', 10.5, 24.5, 'an der Werkbank'),
    ('an_den_bordbuechern', 'schiff_kajuete', 15.5, 24.5, 'an den Bordbüchern'),
    ('an_der_koje_see', 'schiff_kajuete', 16.5, 26.5, 'an der Koje'),
    ('am_kombuesenherd', 'schiff_kombuese', 21.5, 24.5, 'am Herd der Kombüse'),
    ('an_der_kuchentheke', 'schiff_kombuese', 23.5, 27.5, 'am Pflaumenkuchen'),
    ('hinter_der_kuchentheke', 'schiff_kombuese', 23.5, 24.5, 'hinter der Theke'),
    ('am_ersten_salontisch', 'schiff_salon', 28.5, 27.5, 'am Tisch mit der kleinen Lampe'),
    ('am_zweiten_salontisch', 'schiff_salon', 32.5, 27.5, 'am Tisch mit den Spielkarten'),
    ('am_bordklavier', 'schiff_salon', 28.5, 24.5, 'am Bordklavier'),
    ('am_alten_fahrplan', 'schiff_salon', 31.5, 24.5, 'am alten Fahrplan'),
    ('am_musterkoffer', 'schiff_salon', 33.5, 24.5, 'am Musterkoffer'),
    ('an_der_schiffsglocke', 'schiff_vordeck', 39.5, 18.5, 'an der Schiffsglocke'),
    ('ganz_vorn', 'schiff_vordeck', 41.5, 24.5, 'ganz vorn am Bug'),
    ('an_der_bugbank', 'schiff_vordeck', 38.5, 25.5, 'an der Bank am Bug'),
    ('vordeckmitte', 'schiff_vordeck', 37.5, 22.5, 'mitten auf dem Vordeck'),
    ('an_der_bugbank_oben', 'schiff_vordeck', 38.5, 21.5, 'an der oberen Bugbank'),
    ('im_ruderboot', 'ruderboot', 4.5, 31.5, 'im Ruderboot'),
    ('am_bootsheck', 'ruderboot', 4.5, 33.5, 'an der Leiter zur Badeinsel'),
    ('auf_der_badeinsel', 'badeinsel', 9.5, 35.5, 'auf der Badeinsel'),
    ('am_inseltisch', 'badeinsel', 11.5, 35.5, 'am Tisch für zwei'),
    ('im_tretschwan', 'tretschwan', 17.5, 34.5, 'im Tretschwan'),
    ('an_der_inselkiste', 'badeinsel', 13.5, 35.5, 'an der Truhe mit der großen Decke'),
]


def kleidung(outfit, *zubehoer):
    return {'visualSpecs': {'outfit': outfit} | ({'accessories': list(zubehoer)} if zubehoer else {})}


NEUE = [
    person('lorenz', 'Lorenz', 'Lorenz Abt', 71, 'm', 'Kapitän der „Geduld“', 'am_steuerrad_see',
           {'haut': '#dca57e', 'haar': '#e9e6de', 'kopf': 'cap', 'statur': 'tall', 'schnitt': 'suit'}, '#274B63', 'Seeblau',
           'Fährt seit vierundvierzig Jahren im Kreis und ist damit zufrieden. Redet nur, wenn es kürzer nicht geht.')
    | kleidung('Dunkelblaue Jacke mit alten Messingknöpfen, helles Hemd'),
    person('hedwig', 'Frau Sommer', 'Hedwig Sommer', 64, 'w', 'Wirtin der Pension Sommer', 'auf_der_heckbank',
           {'haut': '#f0c8a6', 'haar': '#a9a49b', 'kopf': 'bun', 'statur': 'broad', 'schnitt': 'dress'}, '#B4513A', 'Ziegelrot',
           'Kocht die besten weichen Eier am ganzen See. War seit achtundzwanzig Jahren nicht mehr auf diesem Schiff.')
    | kleidung('Ziegelrotes Sommerkleid, graue Strickjacke', 'Handtasche'),
    person('maike', 'Maike', 'Maike Sommer', 39, 'w', 'Macht das Licht an Bord', 'am_lichtpult_see',
           {'haut': '#f2cdae', 'haar': '#6a4327', 'kopf': 'ponytail', 'statur': 'slim', 'schnitt': 'suit'}, '#D9912E', 'Laternengelb',
           'Beleuchterin. Sorgt dafür, dass man alles sieht, und steht dabei immer im Dunkeln.')
    | kleidung('Schwarze Arbeitshose, gelbes Hemd, Werkzeuggürtel', 'Stirnlampe'),
    person('taube', 'Herr Taube', 'Ewald Taube', 58, 'm', 'Handelsreisender für Schlüsselanhänger', 'am_musterkoffer',
           {'haut': '#ecc3a0', 'haar': '#57504a', 'kopf': 'none', 'statur': 'small', 'schnitt': 'suit', 'glatze': True}, '#7B7F6A', 'Taubengrau',
           'Seit einunddreißig Jahren unterwegs. Sieht gern, wo sein Auto steht.')
    | kleidung('Grauer Reiseanzug, gestreifte Krawatte', 'Brille'),
    person('pohl', 'Frau Doktor Pohl', 'Dr. Irmgard Pohl', 62, 'w', 'Vergibt sonst Sterne', 'am_liegestuhl_pohl',
           {'haut': '#eec4a4', 'haar': '#3f3a3a', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#4A3B78', 'Nachtviolett',
           'Prüft Gasthäuser für ein Reisebuch. Heute zählt sie Sterne, die sie nicht vergeben muss.')
    | kleidung('Violetter Hosenanzug, heller Schal', 'Notizbuch', 'Stoppuhr'),
    person('alma', 'Frau Winter', 'Alma Winter', 78, 'w', 'Zimmer vier, seit neun Jahren', 'am_ersten_liegestuhl',
           {'haut': '#f1cbaa', 'haar': '#f3f0ea', 'kopf': 'bun', 'statur': 'small', 'schnitt': 'dress'}, '#5E8C6A', 'Lindgrün',
           'Pfeift die zweite Stimme. Die erste überlässt sie der Amsel.')
    | kleidung('Lindgrünes Kleid mit weißem Kragen'),
    person('justus', 'Herr Winter', 'Justus Winter', 80, 'm', 'Zimmer vier, seit neun Jahren', 'sonnendeckmitte',
           {'haut': '#e6b894', 'haar': '#d8d4cb', 'kopf': 'beret', 'statur': 'slim', 'schnitt': 'suit'}, '#8A5A3C', 'Nussbraun',
           'Pfeift auch die zweite Stimme. Behauptet seine Frau.')
    | kleidung('Nussbraune Weste, weißes Hemd'),
    person('kraut', 'Herr Kraut', 'Jens Kraut', 41, 'm', 'Hat für alles eine Liste', 'am_kombuesenherd',
           {'haut': '#f0c4a0', 'haar': '#b5652f', 'kopf': 'none', 'statur': 'normal', 'schnitt': 'suit'}, '#C9762B', 'Möhrenorange',
           'Drei Kinder, eine Liste und kein Haken dahinter.')
    | kleidung('Orange Regenjacke, kurze Hose'),
    person('tilda', 'Tilda', 'Tilda Kraut', 10, 'w', 'Angelt mit einem Magneten', 'am_angelplatz',
           {'haut': '#f3cdae', 'haar': '#c4702f', 'kopf': 'ponytail', 'statur': 'child', 'schnitt': 'suit'}, '#2F8F86', 'Flaschengrün',
           'Antwortet genau auf das, was man fragt. Auf mehr nicht.')
    | kleidung('Grüner Kapuzenpulli, Gummistiefel', 'Magnet an einer Schnur'),
    person('ole', 'Ole', 'Ole Kraut', 8, 'm', 'Hält die Schnur', 'an_der_heckleine',
           {'haut': '#f3cdae', 'haar': '#c4702f', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#3C6FB0', 'Schwimmbadblau',
           'Hält die Schnur. Das ist die wichtigste Aufgabe, sagt seine Schwester.')
    | kleidung('Blaues Ringelhemd, Schwimmweste'),
    person('mimi', 'Mimi', 'Mimi Kraut', 5, 'w', 'Ist noch gar nicht müde', 'am_ersten_salontisch',
           {'haut': '#f3cdae', 'haar': '#d98a45', 'kopf': 'bun', 'statur': 'child', 'schnitt': 'dress'}, '#D46A8C', 'Himbeerrosa',
           'Ist noch gar nicht müde. Schon seit halb acht nicht.')
    | kleidung('Rosa Nachthemd, Schwimmweste'),
    person('boettcher', 'Herr Böttcher', 'Friedhelm Böttcher', 66, 'm', 'Erster Vorsitzender vom Liederkranz', 'an_der_bugbank',
           {'haut': '#e8b48e', 'haar': '#8f8a80', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#6D2B3B', 'Weinrot',
           'Singt, wenn er nervös ist. Er ist nicht allein damit, sie sind zu fünft.')
    | kleidung('Dunkelrote Vereinsjacke, weiße Handschuhe'),
]

BEKANNTE = [
    ('fatma', 'detektei', 'Papier und Schnitt', 'an_der_kuchentheke'),
    ('milo', 'haus', 'Hat Ferien', 'an_der_schiffsglocke'),
    ('walter', 'detektei', 'Trägt auch nachts aus', 'am_inseltisch'),
]


def main():
    schreibe_ort(
        'see', raster=(43, 38), raeume=RAEUME, tueren=TUEREN, einrichtung=EINRICHTUNG, orte=ORTE, figuren=NEUE + bekannte(BEKANNTE), start='sonnendeckmitte',
        licht='Lampions und Laternen an Bord',
        welt={'hinweis': 'Ein Ausflugsschiff auf dem See, in einer Nacht im August.', 'kulisse': 'see',
              'aussen': ['garten_see', 'steg', 'schiff_achterdeck', 'schiff_sonnendeck', 'schiff_vordeck', 'ruderboot', 'badeinsel', 'tretschwan']},
        setting={'schauplatz': 'Auf dem See, vor der Pension Sommer', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#070d18', 'floor': '#7a5f43', 'floorAlt': '#6b5239', 'wall': '#e7e0cf', 'wallTop': '#f6f1e4', 'trim': '#c9a25c',
                        'accent': '#f0b95a', 'light': '#ffd99a', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#101c2e'},
            'wetter': 'none', 'blitze': False, 'tagLicht': 0.94, 'nachtLicht': 0.12, 'ratsraum': 'schiff_sonnendeck', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
