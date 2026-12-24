#!/usr/bin/env python3
"""Baut den Ort „Schule“: die Schule am Lindenwall an einem Dienstag im September.

Links der Schulhof, daneben die Eingangshalle, an der fast alles hängt: oben Direktorat, Lehrerzimmer und
Physiksaal, rechts das Klassenzimmer der sieben b mit achtundzwanzig Tischen, unten Mensa, Werkstatt und
Turnhalle. Ganz rechts liegen der Kartenraum und, über der Luke im Physiksaal, die alte Sternwarte. Die fehlt
auf der Karte, bis jemand die Luke aufbekommt.

    python3 tool/ermittlung/orte/schule.py
"""
from detektei import ding, person, raum, tuer
from hafen import kleidung
from pruefung import bekannte, schreibe_ort

RAEUME = [
    raum('schulhof', 'Schulhof', 1, 1, 11, 17, 'asphalt', ['Linde', 'Tischtennisplatte', 'Fahrradständer'],
         'Eine Linde, eine Tischtennisplatte und ein aufgemaltes Hüpfspiel, das bei neun aufhört. Bei zehn war die Farbe alle.'),
    raum('direktorat', 'Direktorat', 13, 1, 6, 8, 'carpet', ['Schreibtisch', 'Stuhl für Besuch', 'Zimmerpflanze'],
         'Vor dem Schreibtisch steht ein Stuhl, auf dem jeder sofort wieder zwölf ist.'),
    raum('lehrerzimmer', 'Lehrerzimmer', 20, 1, 11, 8, 'linoleum', ['Postfächer', 'Kopierer', 'ein Stuhl je Meinung'],
         'Hier riecht es nach Pfefferminztee, Kreide und Montag. Es ist Dienstag.'),
    raum('physiksaal', 'Physiksaal', 32, 1, 11, 8, 'planks', ['Versuchstisch', 'Skelett aus Bio', 'Luke in der Decke'],
         'Steile Bänke, ein langer Versuchstisch und eine Luke in der Decke. Darunter klebt ein Schild: Undicht.'),
    raum('sternwarte', 'Sternwarte', 44, 1, 8, 8, 'planks', ['Fernrohr', 'Kuppel', 'Sternkarte an der Wand'],
         'Acht Meter über dem Schulhof, unter einer Kuppel aus Blech. Hier oben ist es achtunddreißig Jahre lang derselbe Abend geblieben.'),
    raum('halle', 'Eingangshalle', 13, 10, 14, 8, 'checker', ['Schwarzes Brett', 'Pokale', 'Treppe mit gelben Stufen'],
         'Schachbrettfliesen, ein Schwarzes Brett und ein Gong, der immer drei Minuten zu spät kommt.'),
    raum('klasse', 'Klasse sieben b', 28, 10, 15, 8, 'planks', ['Tafel', 'achtundzwanzig Tische', 'Tür zum Kartenraum'],
         'Achtundzwanzig Tische, achtundzwanzig Stühle und eine Tafel, die so sauber ist, dass es auffällt.'),
    raum('kartenraum', 'Kartenraum', 44, 10, 8, 8, 'planks', ['Landkarten', 'Globus', 'Klassenfotos'],
         'Aufgerollte Länder, die es zum Teil nicht mehr gibt, und Klassenfotos bis unter die Decke.'),
    raum('mensa', 'Mensa', 1, 19, 14, 9, 'tiles', ['Essensausgabe', 'lange Tische', 'Tafel mit Fragezeichen'],
         'Auf der Tafel steht, was es gibt. Heute steht da nur ein Fragezeichen. Es ist nicht das erste.'),
    raum('werkstatt', 'Werkstatt', 16, 19, 8, 9, 'stone', ['Werkbank', 'gelbe Farbe', 'Reparaturzettel'],
         'Hier kommt alles an, was in der Schule kaputtgeht, und geht wieder weg, wenn es heil ist. Dazwischen brennt immer Licht.'),
    raum('turnhalle', 'Turnhalle', 25, 19, 18, 9, 'parquet', ['Sprungkasten', 'Sprossenwand', 'Matten'],
         'Es quietscht bei jedem Schritt. Wer hier ein Geheimnis hat, zieht die Schuhe aus.'),
]

TUEREN = [
    tuer('schultor', 'Eingang vom Schulhof', 'schulhof', 'halle', 12, 13, 'gläserne Schwingtür'),
    tuer('direktor_tuer', 'Tür zum Direktorat', 'halle', 'direktorat', 15, 9, 'gepolsterte Tür'),
    tuer('lehrer_tuer', 'Tür zum Lehrerzimmer', 'halle', 'lehrerzimmer', 23, 9, 'Tür mit einem Schild: Bitte klopfen'),
    tuer('durchgang', 'Tür für den kurzen Weg', 'direktorat', 'lehrerzimmer', 19, 5, 'schmale Tür'),
    tuer('physik_tuer', 'Tür zum Physiksaal', 'lehrerzimmer', 'physiksaal', 31, 5, 'Doppeltür'),
    tuer('klassen_tuer', 'Tür der sieben b', 'halle', 'klasse', 27, 13, 'blaue Klassentür'),
    tuer('hintertuer', 'Hintertür zum Physiksaal', 'physiksaal', 'klasse', 40, 9, 'Tür mit Treppe'),
    tuer('luke', 'Luke zur Sternwarte', 'physiksaal', 'sternwarte', 43, 4, 'Luke mit Leiter', quietscht=True),
    tuer('karten_tuer', 'Tür zum Kartenraum', 'klasse', 'kartenraum', 43, 13, 'schmale Holztür', quietscht=True),
    tuer('mensa_tuer', 'Tür zur Mensa', 'halle', 'mensa', 14, 18, 'Pendeltür'),
    tuer('hof_mensa', 'Hoftür der Mensa', 'schulhof', 'mensa', 5, 18, 'Tür mit einem Keil'),
    tuer('werkstatt_tuer', 'Tür zur Werkstatt', 'halle', 'werkstatt', 19, 18, 'Stahltür'),
    tuer('hallen_tuer', 'Tür zur Turnhalle', 'halle', 'turnhalle', 26, 18, 'Schwingtür'),
    tuer('geraete_tuer', 'Tor zum Geräteraum', 'werkstatt', 'turnhalle', 24, 24, 'Rolltor'),
]

# Achtundzwanzig Tische in drei Reihen. Einige gehören jemandem, den man kennt.
NAMEN = {(29, 12): 'Schultisch von Jette', (30, 12): 'Schultisch von Milo', (35, 12): 'Schultisch von Nuri', (38, 14): 'Schultisch von Carla', (41, 16): 'Schultisch von Bo'}
TISCHE = [(x, y) for y in (12, 14, 16) for x in (29, 30, 32, 33, 35, 36, 38, 39)] + [(41, 14), (42, 14), (41, 16), (42, 16)]

EINRICHTUNG = [
    # Schulhof
    ding('linde', 'Alte Linde', 'tree', 5, 5),
    ding('lindenbank', 'Bank um die Linde', 'party_bank', 6, 6),
    ding('platte', 'Tischtennisplatte aus Beton', 'table', 8, 9),
    ding('raeder_a', 'Fahrrad mit Korb', 'crate', 2, 1),
    ding('raeder_b', 'Fahrrad, sehr klein', 'crate', 3, 1),
    ding('raeder_c', 'Fahrrad ohne Sattel', 'crate', 4, 1),
    ding('raeder_d', 'Fahrrad, frisch geputzt', 'crate', 5, 1),
    ding('hofkorb', 'Basketballkorb', 'statue', 9, 3),
    ding('hofbank', 'Bank mit Schnitzereien', 'party_bank', 2, 9),
    ding('hofbank_2', 'Bank für die Großen', 'party_bank', 2, 13),
    ding('hofmuell', 'Mülltonne voller Apfelkerne', 'barrel', 1, 16),
    ding('hoflaterne', 'Laterne am Tor', 'party_laterne', 10, 15),
    ding('hofhecke_1', 'Buchsbaum', 'bush', 8, 17),
    ding('hofhecke_2', 'Buchsbaum', 'bush', 9, 17),
    ding('hofhecke_3', 'Buchsbaum', 'bush', 10, 17),
    ding('papiertonne', 'Tonne für Altpapier', 'barrel', 1, 5),
    # Direktorat
    ding('direktorpult', 'Schreibtisch der Direktorin', 'desk', 16, 3),
    ding('direktorstuhl', 'Drehstuhl', 'chair', 16, 2),
    ding('suenderstuhl', 'Stuhl für Besuch', 'chair', 16, 5),
    ding('schuelerkartei', 'Karteischrank mit Fotos', 'cabinet', 13, 1),
    ding('direktorregal', 'Regal mit Jahrbüchern', 'bookshelf', 14, 1),
    ding('direktorpflanze', 'Gummibaum mit Namensschild', 'plant', 18, 1),
    ding('direktorlampe', 'Stehlampe', 'lamp', 13, 7),
    # Lehrerzimmer
    ding('lehrertisch_1', 'Langer Tisch im Lehrerzimmer', 'table', 24, 4),
    ding('lehrertisch_2', 'Langer Tisch mit Heftstapeln', 'table', 25, 4),
    ding('lehrertisch_3', 'Langer Tisch mit Tassen', 'table', 26, 4),
    ding('lehrerstuhl_1', 'Stuhl von Herrn Prange', 'chair', 24, 6),
    ding('lehrerstuhl_2', 'Stuhl von Herrn Kessler', 'chair', 26, 6),
    ding('lehrerstuhl_3', 'Stuhl für Referendare', 'chair', 25, 2),
    ding('postfaecher', 'Postfächer der Lehrer', 'cabinet', 21, 1),
    ding('postfaecher_2', 'Postfächer von K bis Z', 'cabinet', 22, 1),
    ding('kopierer', 'Kopierer', 'cabinet', 28, 1),
    ding('loesungsschrank', 'Schrank mit den Arbeiten', 'cabinet', 30, 1),
    ding('teetisch', 'Teetisch', 'table', 29, 7),
    ding('garderobe', 'Garderobe mit einem Mantel', 'party_jackenstaender', 20, 7),
    ding('lehrerlampe', 'Stehlampe im Lehrerzimmer', 'lamp', 30, 8),
    ding('lehrersofa', 'Sofa, durchgesessen', 'sofa', 24, 8),
    # Physiksaal
    ding('versuch_1', 'Versuchstisch mit Pendel', 'counter', 35, 3),
    ding('versuch_2', 'Versuchstisch mit Magneten', 'counter', 36, 3),
    ding('versuch_3', 'Versuchstisch mit Waage', 'counter', 37, 3),
    ding('physikbank_1', 'Physikbank', 'party_bank', 34, 6),
    ding('physikbank_2', 'Physikbank', 'party_bank', 36, 6),
    ding('physikbank_3', 'Physikbank', 'party_bank', 38, 6),
    ding('skelett', 'Skelett mit einem Turnbeutel', 'statue', 32, 1),
    ding('physikschrank', 'Vitrine mit Linsen', 'cabinet', 33, 1),
    ding('physikschrank_2', 'Schrank mit Kabeln', 'cabinet', 39, 1),
    ding('luftpumpe', 'Schrank mit der Brille vom Augenarzt', 'cabinet', 41, 1),
    ding('physiklampe', 'Stehlampe im Physiksaal', 'lamp', 32, 8),
    # Sternwarte
    ding('teleskop', 'Großes Fernrohr auf einem Sockel', 'statue', 47, 4),
    ding('sternkarte', 'Sternkarte aus Farbe', 'cabinet', 46, 1),
    ding('sternkarte_2', 'Sternkarte mit achtundzwanzig Namen', 'cabinet', 47, 1),
    ding('kurbel', 'Kurbel der Kuppel', 'crate', 50, 2),
    ding('sternkiste', 'Kiste mit Decken', 'crate', 51, 7),
    ding('sternhocker', 'Hocker', 'seat', 45, 6),
    ding('sternlampe', 'Lampe mit rotem Schirm', 'lamp', 44, 8),
    # Eingangshalle
    ding('brett', 'Schwarzes Brett', 'cabinet', 17, 10),
    ding('brett_2', 'Schwarzes Brett mit dem Stundenplan', 'cabinet', 18, 10),
    ding('pokale', 'Vitrine mit Pokalen', 'cabinet', 20, 10),
    ding('gong', 'Pausengong', 'cabinet', 25, 10),
    ding('hallenbank_1', 'Bank mit Turnbeuteln', 'party_bank', 16, 15),
    ding('hallenbank_2', 'Bank mit einer Jacke', 'party_bank', 23, 15),
    ding('halleuhr', 'Große Schuluhr', 'clock', 21, 10),
    ding('hallenpalme', 'Palme aus der Verlosung', 'plant', 13, 17),
    ding('stufen', 'Treppe mit gelben Stufen', 'crate', 24, 17),
    ding('haustelefon', 'Tisch mit dem Haustelefon', 'table', 13, 10),
    ding('hallenlampe', 'Stehlampe in der Halle', 'lamp', 26, 10),
    # Klasse sieben b
    ding('tafel_1', 'Tafel, linker Flügel', 'cabinet', 34, 10),
    ding('tafel_2', 'Tafel', 'cabinet', 35, 10),
    ding('tafel_3', 'Tafel, rechter Flügel', 'cabinet', 36, 10),
    ding('lehrerpult', 'Lehrerpult', 'desk', 32, 10),
    ding('klassenschrank', 'Klassenschrank', 'wardrobe', 28, 10),
    ding('papierkorb', 'Papierkorb', 'crate', 38, 10),
    ding('klassenlandkarte', 'Landkarte von Hamburg', 'cabinet', 42, 10),
    ding('klassenpflanze', 'Klassenpflanze, sie heißt Gisela', 'plant', 28, 17),
    *[ding(f'tisch_{x}_{y}', NAMEN.get((x, y), 'Schultisch'), 'desk', x, y) for x, y in TISCHE],
    # Kartenraum
    ding('kartenstaender', 'Ständer mit Landkarten', 'cabinet', 44, 10),
    ding('landkarte', 'Landkarte von einem Land, das es nicht mehr gibt', 'cabinet', 46, 10),
    ding('fotowand', 'Wand mit Klassenfotos', 'cabinet', 48, 10),
    ding('fotowand_2', 'Wand mit alten Klassenfotos', 'cabinet', 49, 10),
    ding('globus', 'Globus auf einem Hocker', 'crate', 51, 12),
    ding('kartentisch_s', 'Tisch voller Rollen', 'table', 47, 14),
    ding('jahrbuecher', 'Regal mit Klassenbüchern', 'bookshelf', 51, 10),
    ding('kartenlampe', 'Lampe im Kartenraum', 'lamp', 44, 17),
    # Mensa
    ding('ausgabe_1', 'Essensausgabe', 'counter', 4, 21),
    ding('ausgabe_2', 'Essensausgabe mit Suppe', 'counter', 5, 21),
    ding('ausgabe_3', 'Essensausgabe mit Nachtisch', 'counter', 6, 21),
    ding('mensaherd', 'Herd mit einem sehr großen Topf', 'stove', 3, 19),
    ding('mensakuehl', 'Kühlschrank der Mensa', 'fridge', 1, 19),
    ding('mensaregal', 'Regal mit Gewürzen', 'bookshelf', 7, 19),
    ding('menuetafel', 'Menütafel mit einem Fragezeichen', 'cabinet', 10, 19),
    ding('mensatisch_1', 'Mensatisch', 'table', 4, 24),
    ding('mensatisch_2', 'Mensatisch', 'table', 5, 24),
    ding('mensatisch_3', 'Mensatisch am Fenster', 'table', 9, 24),
    ding('mensatisch_4', 'Mensatisch am Fenster', 'table', 10, 24),
    ding('mensastuhl_1', 'Klappstuhl', 'chair', 4, 26),
    ding('mensastuhl_2', 'Klappstuhl', 'chair', 10, 26),
    ding('mensalampe', 'Stehlampe in der Mensa', 'lamp', 13, 27),
    # Werkstatt
    ding('werkbank_1', 'Werkbank', 'table', 18, 19),
    ding('werkbank_2', 'Werkbank mit einem halben Stuhl', 'table', 19, 19),
    ding('werkzeug', 'Werkzeugschrank', 'cabinet', 21, 19),
    ding('schluesselbrett_s', 'Schlüsselbrett', 'cabinet', 23, 19),
    ding('farbtoepfe', 'Kiste mit gelber Farbe', 'crate', 16, 23),
    ding('zettelwand', 'Pinnwand mit Reparaturzetteln', 'cabinet', 16, 19),
    ding('hausmeisterstuhl', 'Sessel aus drei anderen Sesseln', 'armchair', 22, 23),
    ding('hausmeistertisch', 'Tisch mit Vorleseheften', 'table', 21, 25),
    ding('werkstattlampe', 'Lampe, die nie ausgeht', 'lamp', 23, 27),
    # Turnhalle
    ding('kasten_1', 'Sprungkasten', 'crate', 31, 23),
    ding('kasten_2', 'Kleiner Sprungkasten', 'crate', 34, 25),
    ding('sprossen_1', 'Sprossenwand', 'cabinet', 29, 19),
    ding('sprossen_2', 'Sprossenwand', 'cabinet', 30, 19),
    ding('sprossen_3', 'Sprossenwand', 'cabinet', 32, 19),
    ding('sprossen_4', 'Sprossenwand', 'cabinet', 33, 19),
    ding('matten_1', 'Mattenwagen', 'crate', 38, 20),
    ding('matten_2', 'Mattenwagen mit einer Delle', 'crate', 39, 22),
    ding('hallenkorb', 'Basketballkorb', 'statue', 42, 23),
    ding('turnbank', 'Turnbank', 'party_bank', 28, 26),
    ding('ballwagen', 'Wagen mit Bällen', 'crate', 26, 20),
    ding('turnlampe', 'Stehlampe in der Turnhalle', 'lamp', 42, 27),
]

ORTE = [
    ('unter_der_linde', 'schulhof', 5.5, 7.5, 'unter der Linde'),
    ('an_der_platte', 'schulhof', 7.5, 10.5, 'an der Tischtennisplatte'),
    ('an_den_raedern', 'schulhof', 3.5, 2.5, 'am Fahrradständer'),
    ('am_schultor', 'schulhof', 10.5, 13.5, 'am Eingang'),
    ('an_der_papiertonne', 'schulhof', 2.5, 5.5, 'an der Tonne für Altpapier'),
    ('auf_dem_huepfspiel', 'schulhof', 6.5, 14.5, 'auf dem Hüpfspiel'),
    ('am_hofkorb', 'schulhof', 9.5, 4.5, 'unter dem Basketballkorb'),
    ('vor_dem_direktorpult', 'direktorat', 15.5, 5.5, 'vor dem Schreibtisch der Direktorin'),
    ('hinter_dem_direktorpult', 'direktorat', 15.5, 2.5, 'hinter dem Schreibtisch der Direktorin'),
    ('an_der_kartei', 'direktorat', 13.5, 2.5, 'am Karteischrank'),
    ('am_lehrertisch', 'lehrerzimmer', 25.5, 5.5, 'am langen Tisch im Lehrerzimmer'),
    ('an_den_postfaechern', 'lehrerzimmer', 21.5, 2.5, 'an den Postfächern'),
    ('am_kopierer', 'lehrerzimmer', 28.5, 2.5, 'am Kopierer'),
    ('am_loesungsschrank', 'lehrerzimmer', 30.5, 2.5, 'am Schrank mit den Arbeiten'),
    ('am_teetisch', 'lehrerzimmer', 28.5, 7.5, 'am Teetisch'),
    ('an_der_garderobe', 'lehrerzimmer', 21.5, 7.5, 'an der Garderobe'),
    ('am_versuchstisch', 'physiksaal', 36.5, 2.5, 'hinter dem Versuchstisch'),
    ('an_der_physikbank', 'physiksaal', 36.5, 5.5, 'an den Physikbänken'),
    ('am_skelett', 'physiksaal', 32.5, 2.5, 'beim Skelett'),
    ('unter_der_luke', 'physiksaal', 41.5, 4.5, 'unter der Luke'),
    ('am_brillenschrank', 'physiksaal', 41.5, 2.5, 'am Schrank mit der Brille'),
    ('am_teleskop', 'sternwarte', 46.5, 5.5, 'am großen Fernrohr'),
    ('an_der_sternkarte', 'sternwarte', 46.5, 2.5, 'an der Sternkarte'),
    ('an_der_kurbel', 'sternwarte', 49.5, 2.5, 'an der Kurbel'),
    ('auf_der_deckenkiste', 'sternwarte', 50.5, 6.5, 'bei der Kiste mit den Decken'),
    ('mitte_der_halle', 'halle', 19.5, 14.5, 'mitten in der Eingangshalle'),
    ('am_schwarzen_brett', 'halle', 17.5, 11.5, 'am Schwarzen Brett'),
    ('am_pokalschrank', 'halle', 20.5, 11.5, 'an den Pokalen'),
    ('am_gong', 'halle', 25.5, 11.5, 'am Gong'),
    ('an_den_stufen', 'halle', 24.5, 16.5, 'an der gelben Treppe'),
    ('am_haustelefon', 'halle', 13.5, 11.5, 'am Haustelefon'),
    ('an_der_tafel', 'klasse', 35.5, 11.5, 'an der Tafel'),
    ('am_lehrerpult', 'klasse', 32.5, 11.5, 'am Lehrerpult'),
    ('an_milos_platz', 'klasse', 30.5, 13.5, 'an Milos Platz'),
    ('an_jettes_platz', 'klasse', 29.5, 13.5, 'an Jettes Platz'),
    ('an_nuris_platz', 'klasse', 35.5, 13.5, 'an Nuris Platz'),
    ('an_carlas_platz', 'klasse', 38.5, 15.5, 'an Carlas Platz'),
    ('an_bos_platz', 'klasse', 41.5, 17.5, 'an Bos Platz'),
    ('am_papierkorb', 'klasse', 38.5, 11.5, 'am Papierkorb'),
    ('am_klassenschrank', 'klasse', 28.5, 11.5, 'am Klassenschrank'),
    ('an_der_landkarte', 'klasse', 41.5, 11.5, 'an der Karte von Hamburg'),
    ('hinten_in_der_klasse', 'klasse', 34.5, 17.5, 'ganz hinten in der Klasse'),
    ('an_der_fotowand', 'kartenraum', 48.5, 11.5, 'an den Klassenfotos'),
    ('am_rollentisch', 'kartenraum', 47.5, 15.5, 'am Tisch voller Rollen'),
    ('am_globus', 'kartenraum', 50.5, 13.5, 'am Globus'),
    ('an_der_ausgabe', 'mensa', 5.5, 22.5, 'an der Essensausgabe'),
    ('hinter_der_ausgabe', 'mensa', 5.5, 20.5, 'hinter der Essensausgabe'),
    ('am_mensatisch', 'mensa', 9.5, 25.5, 'am Mensatisch'),
    ('an_der_menuetafel', 'mensa', 10.5, 20.5, 'an der Tafel mit dem Fragezeichen'),
    ('an_der_werkbank_s', 'werkstatt', 18.5, 20.5, 'an der Werkbank'),
    ('an_der_zettelwand', 'werkstatt', 16.5, 20.5, 'an den Reparaturzetteln'),
    ('am_leseheft', 'werkstatt', 20.5, 25.5, 'am Tisch mit den Heften'),
    ('an_den_farbtoepfen', 'werkstatt', 17.5, 23.5, 'an der gelben Farbe'),
    ('hinter_dem_kasten', 'turnhalle', 31.5, 25.5, 'hinter dem Sprungkasten'),
    ('mitte_der_turnhalle', 'turnhalle', 35.5, 22.5, 'mitten in der Turnhalle'),
    ('an_der_sprossenwand', 'turnhalle', 31.5, 20.5, 'an der Sprossenwand'),
    ('an_den_matten', 'turnhalle', 40.5, 21.5, 'an den Matten'),
    ('auf_der_turnbank', 'turnhalle', 28.5, 25.5, 'an der Turnbank'),
]

NEUE = [
    person('kessler', 'Herr Kessler', 'Ambros Kessler', 64, 'm', 'Mathe und Physik', 'am_lehrerpult',
           {'haut': '#e4b997', 'haar': '#cfcac0', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#4A5F86', 'Tintenblau',
           'Seit neununddreißig Jahren an dieser Schule. Fragt nie eine Klasse, was sie will. Sieht einen beim Reden nicht an, sondern knapp daneben.')
    | kleidung('Graue Strickjacke, blaues Hemd, Kreide am Ärmel', 'Brille'),
    person('sandig', 'Frau Doktor Sandig', 'Dr. Margarethe Sandig', 56, 'w', 'Direktorin', 'hinter_dem_direktorpult',
           {'haut': '#efc8a9', 'haar': '#6b4a35', 'kopf': 'bun', 'statur': 'slim', 'schnitt': 'dress'}, '#7C3F58', 'Schulrot',
           'Leitet siebenhundertvierzig Kinder und sagt zu allen „mein Lieber“. Zu den Mädchen auch.')
    | kleidung('Weinrotes Kostüm, Lesebrille im Haar', 'Brille'),
    person('yildiz', 'Frau Yildiz', 'Aylin Yildiz', 27, 'w', 'Lernt gerade Lehrerin', 'am_lehrertisch',
           {'haut': '#cf9a74', 'haar': '#241a18', 'kopf': 'none', 'statur': 'small', 'schnitt': 'dress'}, '#2F8A7A', 'Heftgrün',
           'Hat die Arbeiten korrigiert und es gemeldet. Wünscht sich seitdem, sie hätte vorher gefragt.')
    | kleidung('Grüner Pullover, Stofftasche mit Heften, Lageplan in der Hand'),
    person('prange', 'Herr Prange', 'Volker Prange', 48, 'm', 'Latein und Sport', 'am_teetisch',
           {'haut': '#e9bb97', 'haar': '#8a5a33', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#A8452F', 'Aschenbahnrot',
           'Kennt für alles eine Regel und für die meisten Regeln das lateinische Wort.')
    | kleidung('Trainingsjacke über Hemd und Krawatte, Trillerpfeife'),
    person('holger', 'Herr Matuschek', 'Holger Matuschek', 50, 'm', 'Hausmeister', 'an_der_werkbank_s',
           {'haut': '#dba783', 'haar': '#7d6a55', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#C79A2B', 'Stufengelb',
           'Repariert alles. Wenn man ihn etwas fragt, repariert er schneller.')
    | kleidung('Blaue Latzhose, graues Hemd, gelbe Farbe an den Händen', 'Schraubenzieher'),
    person('olejnik', 'Frau Olejnik', 'Teresa Olejnik', 59, 'w', 'Kocht für alle', 'hinter_der_ausgabe',
           {'haut': '#f0c6a6', 'haar': '#b7682f', 'kopf': 'bun', 'statur': 'broad', 'schnitt': 'dress'}, '#D77B3A', 'Möhrenorange',
           'Lässt die Kinder raten, was es gibt. Das ist sehr beliebt und hat einen Grund.')
    | kleidung('Weiße Schürze, Haarnetz, ein Kochlöffel als Zeigestock'),
    person('nuri', 'Nuri', 'Nuri Haddad', 13, 'm', 'Klassensprecher und Protokoll', 'an_nuris_platz',
           {'haut': '#b67c55', 'haar': '#17110f', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#3D6FB4', 'Montagsblau',
           'Schreibt alles mit. Auch das, was keiner gesagt hat.')
    | kleidung('Blaues Hemd, jeden Tag dasselbe Blau, dickes Heft unter dem Arm', 'Protokollheft'),
    person('carla', 'Carla', 'Carla Wintermantel', 12, 'w', 'Lacht, wenn es ernst wird', 'an_carlas_platz',
           {'haut': '#f4d3b8', 'haar': '#d9a63f', 'kopf': 'none', 'statur': 'child', 'schnitt': 'dress'}, '#D2482F', 'Signalrot',
           'Muss lachen, wenn sie etwas nicht sagen darf. Heute lacht sie seit halb acht.')
    | kleidung('Roter Pullover, jeden Tag derselbe, zwei Zöpfe'),
    person('bo', 'Bo', 'Bo Lindqvist', 12, 'm', 'Antwortet nur mit Fragen', 'an_bos_platz',
           {'haut': '#f1cdb2', 'haar': '#efe3c2', 'kopf': 'cap', 'statur': 'child', 'schnitt': 'suit'}, '#3C9A5F', 'Ampelgrün',
           'Hat herausgefunden, dass eine Frage keine Lüge sein kann.')
    | kleidung('Grüne Mütze, grüne Jacke, grüne Schuhe'),
    person('fritzi', 'Fritzi', 'Friederike Baum', 12, 'w', 'Kann gut nichts sagen', 'an_der_platte',
           {'haut': '#eec4a2', 'haar': '#7a3f22', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#B07A2E', 'Senfgelb',
           'Sagt nichts. Das aber sehr freundlich.')
    | kleidung('Gelbe Latzhose, Pflaster am Knie'),
    person('kasimir', 'Kasimir', 'Kasimir Wrobel', 13, 'm', 'Hat Schluckauf', 'am_hofkorb',
           {'haut': '#f2ceb0', 'haar': '#3b2a20', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#6B5AA8', 'Lila',
           'Bekommt Schluckauf, sobald ihn jemand etwas fragt. Seit Donnerstag hat er durchgehend welchen.')
    | kleidung('Lila Pullover, zu lange Ärmel'),
    person('mailin', 'Mai-Lin', 'Mai-Lin Tran', 12, 'w', 'Sieht aus dem Fenster', 'hinten_in_der_klasse',
           {'haut': '#eac39c', 'haar': '#141010', 'kopf': 'none', 'statur': 'child', 'schnitt': 'dress'}, '#D987A5', 'Rosa',
           'Zählt Wolken. Wenn jemand fragt, ist sie gerade bei einer wichtigen.')
    | kleidung('Rosa Kleid, Turnschuhe'),
    person('oskar', 'Oskar', 'Oskar Pohlmann', 12, 'm', 'Isst, damit er nicht reden muss', 'am_mensatisch',
           {'haut': '#f3cfb4', 'haar': '#c0562b', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#E08A3C', 'Orange',
           'Hat drei Pausenbrote dabei. Mit vollem Mund spricht man nicht.')
    | kleidung('Orangefarbenes Hemd, Brotdose'),
    # Sie sieht aus wie im Freibad, nur trocken.
    person('jette', 'Jette', 'Jette Tietjen', 12, 'w', 'Hat ihre Brille vergessen', 'an_jettes_platz',
           {'haut': '#efc8a8', 'haar': '#4a3626', 'kopf': 'none', 'statur': 'child', 'schnitt': 'suit'}, '#C2572B', 'Rostrot',
           'Vergisst jeden Tag ihre Brille. Sie sitzt auf ihrer Nase.')
    | kleidung('Orangefarbene Regenjacke, Brille', 'Brille'),
]

BEKANNTE = [
    ('walter', 'haus', 'Bringt die Post', 'am_schultor'),
    ('milo', 'haus', 'Seit vier Wochen in der sieben b', 'an_milos_platz'),
]


def main():
    schreibe_ort(
        'schule', raster=(53, 29), raeume=RAEUME, tueren=TUEREN, einrichtung=EINRICHTUNG, orte=ORTE, figuren=NEUE + bekannte(BEKANNTE), start='am_schultor',
        licht='Deckenlampen in allen Klassen',
        welt={'hinweis': 'Die Schule am Lindenwall, an einem Dienstag im September.',
              'aussen': ['schulhof'], 'kulisse': 'altstadt'},
        setting={'schauplatz': 'Die Schule am Lindenwall', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#12161a', 'floor': '#b48a5e', 'floorAlt': '#a87f55', 'wall': '#8a7f5a', 'wallTop': '#c9bd8d', 'trim': '#efe3bf',
                        'accent': '#e9b23a', 'light': '#fff1cc', 'danger': '#c4462f', 'text': '#f8f3e4', 'fog': '#2a3138'},
            'wetter': 'none', 'blitze': False, 'tagLicht': 0.96, 'nachtLicht': 0.14, 'ratsraum': 'halle', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
