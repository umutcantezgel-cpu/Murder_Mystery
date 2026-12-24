#!/usr/bin/env python3
"""Baut den Ort „Hafen“: Landungsbrücken in Hamburg an einem Morgen im April.

Oben die Stuben hinter der Halle: Begrüßungsstation, Lotsenstube, Speicherboden und Zoll. In der Mitte
Wartehalle, Fischbude, Barkassenbüro und Werkstatt, davor der Kai, darunter der Ponton. An ihm liegt die
Barkasse „Frieda“, die ein eigener Raum ist. Ein Rundweg führt durch das ganze Haus: Kai, Wartehalle,
Begrüßungsstation, Lotsenstube, Fischbude, Kai. Der zweite geht über Werkstatt, Zoll, Speicher und Büro.

    python3 tool/ermittlung/orte/hafen.py
"""
from detektei import ding, person, raum, tuer
from pruefung import bekannte, schreibe_ort

RAEUME = [
    raum('grussstation', 'Begrüßungsstation', 1, 1, 9, 6, 'carpet', ['Mikrofon am Fenster', 'Regal mit Hymnen', 'Fahnenschrank'],
         'Jedes Schiff, das hier vorbeikommt, wird begrüßt, mit seinem Namen und seiner Hymne. Es antwortet nie. Man macht es trotzdem.'),
    raum('lotsenstube', 'Lotsenstube', 11, 1, 8, 6, 'planks', ['drei Kojen', 'Karten vom Fluss', 'Teekanne'],
         'Drei Kojen, eine Kanne und ein Fluss aus Papier, der über den ganzen Tisch reicht. Hier schläft man in Schuhen.'),
    raum('speicherboden', 'Speicherboden', 20, 1, 13, 6, 'planks', ['Teppiche bis unters Dach', 'Teekisten', 'Winde im Giebel'],
         'Teppiche, Tee und Pfeffer. Die Balken riechen nach Ländern, in denen keiner von ihnen je war.'),
    raum('zollstube', 'Zollstube', 34, 1, 5, 6, 'linoleum', ['Stempel', 'Regal mit Beschlagnahmtem', 'Waage'],
         'Neun Stempel, ein Schalter und ein Regal voller Dinge, die niemand abgeholt hat. Ganz oben sitzt ein ausgestopfter Papagei.'),
    raum('wartehalle', 'Wartehalle', 1, 8, 13, 6, 'tiles', ['Anzeigetafel', 'Bänke', 'Schließfächer'],
         'Hohe Fenster, grüne Bänke und eine Tafel, die beim Umblättern klappert. Hier ist man entweder zu früh oder zu spät.'),
    raum('fischbude', 'Fischbude', 15, 8, 7, 6, 'tiles', ['Theke', 'Bratpfanne', 'Hocker'],
         'Offen ab vier Uhr früh, weil dann die hungrigsten Leute kommen. Über der Theke steht: „Fragen Sie nicht. Es ist Hering.“'),
    raum('rundfahrtbuero', 'Barkassenbüro', 23, 8, 7, 6, 'planks', ['Schlüsselbrett', 'Fahrtenbuch', 'Gummistiefel'],
         'Am Schlüsselbrett hängen elf Schlüssel an zwölf Haken. An der Tür steht „Kontor“. Das steht hier an jeder zweiten Tür.'),
    raum('werkstatt_hafen', 'Bootswerkstatt', 31, 8, 8, 6, 'concrete', ['Schiffsschraube', 'Farbtöpfe', 'halbes Ruderboot'],
         'Ein halbes Ruderboot, eine ganze Schiffsschraube und vierzehn Töpfe mit Resten von Blau.'),
    raum('kai', 'Kai', 1, 15, 38, 5, 'stone', ['Poller', 'Laternen', 'Möwen'],
         'Nasses Pflaster, dicke Poller und Möwen, die alles gesehen haben und nichts sagen, solange man etwas isst.'),
    raum('ponton', 'Ponton', 1, 21, 20, 5, 'planks', ['Anlegestellen', 'Rettungsringe', 'Pegeluhr'],
         'Der Boden hebt und senkt sich, zweimal am Tag um fast vier Meter. Man merkt es nur daran, dass die Brücke steiler wird.'),
    raum('barkasse', 'Barkasse Frieda', 22, 21, 13, 5, 'planks', ['Steuerstand', 'Bänke für vierzig', 'Schiffsglocke'],
         'Vierzig Plätze, eine Glocke und ein Steuerrad mit einem Wollknoten an der obersten Speiche. Wo er oben steht, fährt sie geradeaus.'),
]

TUEREN = [
    tuer('stations_tuer', 'Treppe zur Begrüßungsstation', 'wartehalle', 'grussstation', 6, 7, 'schmale Tür mit Glasscheibe'),
    tuer('lotsen_tuer', 'Tür zur Lotsenstube', 'grussstation', 'lotsenstube', 10, 4, 'Tür mit einem Anker'),
    tuer('koje_tuer', 'Hintertür der Fischbude', 'fischbude', 'lotsenstube', 17, 7, 'Schwingtür', quietscht=True),
    tuer('speicher_tuer', 'Stiege zum Speicher', 'rundfahrtbuero', 'speicherboden', 27, 7, 'Klapptür'),
    tuer('zoll_tuer', 'Gittertür zum Zoll', 'speicherboden', 'zollstube', 33, 4, 'Gittertür', quietscht=True),
    tuer('werkstatt_zoll', 'Tür mit der Aufschrift Zoll', 'werkstatt_hafen', 'zollstube', 36, 7, 'graue Tür'),
    tuer('buden_tuer', 'Durchgang zur Fischbude', 'wartehalle', 'fischbude', 14, 11, 'offener Durchgang'),
    tuer('hallen_tor', 'Hallentür zum Kai', 'wartehalle', 'kai', 7, 14, 'hohe Flügeltür'),
    tuer('klappe', 'Tür zum Kai', 'fischbude', 'kai', 18, 14, 'halbe Tür'),
    tuer('buero_tuer', 'Bürotür mit der Aufschrift Kontor', 'rundfahrtbuero', 'kai', 26, 14, 'grüne Tür'),
    tuer('werkstatt_tor', 'Werkstatttor', 'werkstatt_hafen', 'kai', 35, 14, 'breites Schiebetor', quietscht=True),
    tuer('bruecke', 'Brücke zum Ponton', 'kai', 'ponton', 9, 20, 'bewegliche Brücke'),
    tuer('laufplanke', 'Laufplanke zur Frieda', 'ponton', 'barkasse', 21, 23, 'Laufplanke mit Geländer'),
]

EINRICHTUNG = [
    # Begrüßungsstation
    ding('grusspult', 'Pult mit dem Mikrofon', 'desk', 4, 1),
    ding('grussstuhl', 'Drehstuhl am Fenster', 'chair', 4, 2),
    ding('hymnen_1', 'Regal mit Konzertplatten und Hymnen', 'bookshelf', 1, 1),
    ding('hymnen_2', 'Regal mit Konzertplatten und Hymnen', 'bookshelf', 2, 1),
    ding('grammophon_gruss', 'Grammophon mit Trichter', 'cabinet', 6, 1),
    ding('bandgeraet', 'Tisch mit dem Tonbandgerät', 'desk', 7, 1),
    ding('fahnenschrank', 'Schrank mit hundertfünfzig Fahnen', 'wardrobe', 9, 1),
    ding('schiffsbuch', 'Schreibtisch mit dem Schiffsbuch', 'desk', 1, 5),
    ding('gruss_sessel', 'Sessel mit Kapitänsmütze', 'armchair', 1, 4),
    ding('gruss_lampe', 'Lampe mit grünem Schirm', 'lamp', 9, 6),
    ding('blinker', 'Scheinwerfer für Lichtsignale', 'lamp', 3, 1),
    # Lotsenstube
    ding('koje_1', 'Koje oben links', 'bed', 11, 1),
    ding('koje_2', 'Koje in der Mitte', 'bed', 13, 1),
    ding('koje_3', 'Koje am Fenster', 'bed', 15, 1),
    ding('flusskarte', 'Kartentisch mit dem Fluss', 'table', 14, 4),
    ding('lotsenstuhl_1', 'Stuhl', 'chair', 13, 4),
    ding('lotsenstuhl_2', 'Stuhl', 'chair', 15, 4),
    ding('kartenrohre', 'Ständer mit Kartenröhren', 'cabinet', 18, 1),
    ding('lotsenofen', 'Kleiner Eisenofen', 'fireplace', 18, 3),
    ding('oelzeug', 'Kleiderstange mit Ölzeug', 'wardrobe', 11, 6),
    ding('lotsenfunk', 'Tisch mit dem Funkgerät', 'desk', 17, 1),
    ding('lotsenlampe', 'Petroleumlampe', 'lamp', 18, 6),
    # Speicherboden
    ding('teppich_1', 'Gerollter Teppich aus Buchara', 'crate', 20, 1),
    ding('teppich_2', 'Gerollter Teppich mit Vögeln', 'crate', 21, 1),
    ding('teppich_3', 'Gerollter Teppich mit Etikett', 'crate', 20, 3),
    ding('teppich_4', 'Teppichstapel, sehr alt', 'crate', 20, 5),
    ding('teekiste_1', 'Teekiste aus Assam', 'crate', 23, 1),
    ding('teekiste_2', 'Teekiste ohne Deckel', 'crate', 24, 1),
    ding('teekiste_3', 'Teekiste mit rotem Siegel', 'crate', 25, 1),
    ding('pfeffer', 'Säcke mit Pfeffer', 'crate', 32, 1),
    ding('pfeffer_2', 'Säcke mit Kakao', 'crate', 31, 1),
    ding('winde', 'Seilwinde mit Kabeltrommel', 'crate', 28, 1),
    ding('luke', 'Große Klappe im Giebel', 'cabinet', 29, 1),
    ding('teppichtisch', 'Langer Tisch für Teppiche', 'table', 24, 4),
    ding('teppichtisch_2', 'Langer Tisch für Teppiche', 'table', 25, 4),
    ding('speicherwaage', 'Große Waage', 'table', 30, 5),
    ding('speicherlampe', 'Speicherlampe', 'lamp', 32, 6),
    ding('speicherlampe_2', 'Speicherlampe', 'lamp', 22, 1),
    # Zollstube
    ding('zolltheke', 'Schalter mit neun Stempeln', 'counter', 35, 3),
    ding('zolltheke_2', 'Schalter mit Formularen', 'counter', 36, 3),
    ding('beschlagnahmt', 'Regal mit Beschlagnahmtem', 'bookshelf', 34, 1),
    ding('beschlagnahmt_2', 'Regal mit Vergessenem', 'bookshelf', 35, 1),
    ding('zolltresor', 'Alter Geldschrank', 'cabinet', 38, 1),
    ding('zollstuhl', 'Stuhl für Wartende', 'chair', 38, 5),
    ding('zolllampe', 'Zolllampe', 'lamp', 34, 6),
    # Wartehalle
    ding('anzeige', 'Schaukasten mit der Anzeigetafel', 'cabinet', 9, 8),
    ding('schliess_1', 'Schließfächer eins bis zwanzig', 'cabinet', 1, 8),
    ding('schliess_2', 'Schließfächer einundzwanzig bis vierzig', 'cabinet', 2, 8),
    ding('fahrschein', 'Schalter für Hafenrundfahrten', 'counter', 11, 8),
    ding('fahrschein_2', 'Schalter für Hafenrundfahrten', 'counter', 12, 8),
    ding('hallenuhr', 'Hallenuhr', 'clock', 4, 8),
    ding('hallenbank_1', 'Grüne Wartebank', 'sofa', 3, 11),
    ding('hallenbank_2', 'Grüne Wartebank', 'sofa', 4, 11),
    ding('hallenbank_3', 'Grüne Wartebank am Fenster', 'sofa', 10, 11),
    ding('hallenbank_4', 'Grüne Wartebank am Fenster', 'sofa', 11, 11),
    ding('hallentelefon', 'Telefonzelle', 'cabinet', 13, 8),
    ding('hallengummibaum', 'Palme, etwas müde', 'plant', 1, 13),
    ding('hallenkoffer', 'Schrankkoffer, seit gestern hier', 'luggage', 1, 11),
    ding('hallenlampe', 'Hallenlampe', 'lamp', 13, 13),
    # Fischbude
    ding('budentheke_1', 'Theke mit Brötchen', 'counter', 16, 10),
    ding('budentheke_2', 'Theke mit Heringen', 'counter', 17, 10),
    ding('budentheke_3', 'Theke mit der Kasse', 'counter', 18, 10),
    ding('pfanne', 'Herd mit der großen Pfanne', 'stove', 15, 8),
    ding('budenspuele', 'Spüle', 'sink', 16, 8),
    ding('budeneis', 'Kühlschrank mit vielen Zetteln', 'fridge', 19, 8),
    ding('budentassen', 'Bord mit vierzig Tassen', 'cabinet', 20, 8),
    ding('hocker_1', 'Hocker', 'seat', 16, 12),
    ding('hocker_2', 'Hocker', 'seat', 18, 12),
    ding('stehtisch', 'Stehtisch am Fenster', 'table', 21, 12),
    ding('budenlampe', 'Lampe über der Theke', 'lamp', 21, 8),
    # Barkassenbüro
    ding('schluesselbrett', 'Schlüsselbrett mit zwölf Haken', 'cabinet', 24, 8),
    ding('fahrtenbuch', 'Schreibtisch mit dem Fahrtenbuch', 'desk', 25, 10),
    ding('buerostuhl', 'Bürostuhl', 'chair', 26, 10),
    ding('stiefelregal', 'Regal mit Gummistiefeln', 'bookshelf', 23, 8),
    ding('buerofunk', 'Tisch mit dem kleinen Funkgerät', 'desk', 29, 10),
    ding('aktenschrank_buero', 'Aktenschrank', 'cabinet', 29, 8),
    ding('seekiste_buero', 'Seekiste mit Namen', 'crate', 23, 12),
    ding('buerolampe', 'Bürolampe', 'lamp', 29, 13),
    # Bootswerkstatt
    ding('ruderboot', 'Halbes Ruderboot unter einer Plane', 'crate', 34, 11),
    ding('ruderboot_2', 'Das andere Ende vom Ruderboot', 'crate', 35, 11),
    ding('schraube', 'Schiffsschraube auf einem Bock', 'statue', 38, 8),
    ding('werkbank_boot', 'Werkbank mit Schraubstock', 'table', 32, 8),
    ding('werkbank_boot_2', 'Werkbank mit Pinseln', 'table', 33, 8),
    ding('farbregal', 'Regal mit vierzehn Töpfen Blau', 'bookshelf', 31, 8),
    ding('boot_generator', 'Stromaggregat', 'crate', 38, 12),
    ding('taue', 'Kabeltrommel mit Tau', 'crate', 31, 13),
    ding('werklampe', 'Werkstattlampe', 'lamp', 31, 11),
    # Kai
    ding('poller_1', 'Poller mit Tau', 'crate', 3, 19),
    ding('poller_2', 'Poller mit Möwe', 'crate', 14, 19),
    ding('poller_3', 'Eisenpoller', 'crate', 23, 19),
    ding('poller_4', 'Poller mit abgewetzter Kante', 'crate', 32, 19),
    ding('kailaterne_1', 'Kailaterne', 'party_laterne', 2, 16),
    ding('kailaterne_2', 'Kailaterne', 'party_laterne', 13, 16),
    ding('kailaterne_3', 'Kailaterne', 'party_laterne', 23, 16),
    ding('kailaterne_4', 'Kailaterne', 'party_laterne', 33, 16),
    ding('kaibank_1', 'Bank mit Blick aufs Wasser', 'party_bank', 6, 17),
    ding('kaibank_2', 'Bank mit Blick aufs Wasser', 'party_bank', 29, 17),
    ding('kaiwegweiser', 'Wegweiser nach überall', 'party_laterne', 16, 17),
    ding('fischkisten', 'Stapel Fischkisten', 'crate', 20, 15),
    ding('fischkisten_2', 'Stapel Fischkisten', 'crate', 21, 15),
    ding('kaisaecke', 'Säcke mit Streusalz', 'crate', 31, 15),
    ding('postkarten', 'Ständer mit Postkarten', 'cabinet', 11, 15),
    ding('kaibriefkasten', 'Gelber Briefkasten', 'cabinet', 5, 15),
    ding('kaimuell', 'Mülltonne', 'barrel', 38, 15),
    ding('kailieferwagen', 'Lieferwagen vom Fischmarkt', 'car', 37, 18),
    # Ponton
    ding('pontonlaterne_1', 'Pontonlaterne', 'party_laterne', 1, 21),
    ding('pontonlaterne_2', 'Pontonlaterne', 'party_laterne', 20, 21),
    ding('pegeluhr', 'Pegeluhr', 'clock', 12, 21),
    ding('rettungsring_1', 'Rettungsring mit langer Leine', 'cabinet', 6, 21),
    ding('rettungsring_2', 'Rettungsring mit langer Leine', 'cabinet', 16, 21),
    ding('poller_5', 'Poller mit losem Tau', 'crate', 4, 25),
    ding('poller_6', 'Poller mit losem Tau', 'crate', 10, 25),
    ding('poller_7', 'Hafenpoller der Frieda', 'crate', 19, 25),
    ding('pontonbank', 'Bank für Frühaufsteher', 'party_bank', 14, 24),
    ding('pontonkiste', 'Seekiste mit Schwimmwesten', 'crate', 2, 24),
    ding('korb_brot', 'Korb mit Netzen', 'crate', 8, 21),
    # Barkasse
    ding('steuerrad', 'Steuerstand mit dem Rad', 'desk', 33, 23),
    ding('maschinenklappe', 'Klappe zur Maschine', 'crate', 30, 25),
    ding('schiffsglocke', 'Schiffsglocke', 'cabinet', 34, 21),
    ding('deckbank_1', 'Bank für zehn', 'sofa', 25, 21),
    ding('deckbank_2', 'Bank für zehn', 'sofa', 26, 21),
    ding('deckbank_3', 'Bank für zehn', 'sofa', 25, 25),
    ding('deckbank_4', 'Bank für zehn', 'sofa', 26, 25),
    ding('deckbank_5', 'Bank für zehn', 'sofa', 29, 21),
    ding('fruehstueck', 'Klapptisch mit dem Frühstück', 'table', 27, 23),
    ding('kombuese', 'Kleiner Herd mit Kanne', 'stove', 31, 21),
    ding('deckkiste', 'Truhe mit Decken', 'crate', 23, 21),
    ding('decklampe', 'Positionslampe, grün', 'lamp', 34, 25),
    ding('decklampe_2', 'Positionslampe, rot', 'lamp', 22, 25),
]

ORTE = [
    ('am_grusspult', 'grussstation', 5.5, 2.5, 'am Pult mit dem Mikrofon'),
    ('an_den_hymnen', 'grussstation', 2.5, 2.5, 'am Regal mit den Hymnen'),
    ('am_fahnenschrank', 'grussstation', 8.5, 2.5, 'am Fahnenschrank'),
    ('am_schiffsbuch', 'grussstation', 2.5, 5.5, 'am Schiffsbuch'),
    ('am_blinker', 'grussstation', 3.5, 3.5, 'am Scheinwerfer'),
    ('stationsmitte_hafen', 'grussstation', 6.5, 4.5, 'mitten in der Begrüßungsstation'),
    ('an_der_flusskarte', 'lotsenstube', 14.5, 5.5, 'am Kartentisch'),
    ('an_den_kojen', 'lotsenstube', 13.5, 2.5, 'an den Kojen'),
    ('am_lotsenfunk', 'lotsenstube', 17.5, 2.5, 'am Funkgerät der Lotsen'),
    ('am_oelzeug', 'lotsenstube', 12.5, 5.5, 'am Ölzeug'),
    ('am_lotsenofen', 'lotsenstube', 17.5, 4.5, 'am Ofen der Lotsen'),
    ('an_den_teppichen', 'speicherboden', 21.5, 3.5, 'zwischen den Teppichen'),
    ('an_den_teekisten', 'speicherboden', 24.5, 2.5, 'an den Teekisten'),
    ('an_der_winde', 'speicherboden', 28.5, 2.5, 'an der Winde'),
    ('am_teppichtisch', 'speicherboden', 25.5, 5.5, 'am langen Teppichtisch'),
    ('an_der_speicherwaage', 'speicherboden', 29.5, 4.5, 'an der großen Waage'),
    ('am_zollschalter', 'zollstube', 36.5, 4.5, 'am Zollschalter'),
    ('hinter_dem_zoll', 'zollstube', 36.5, 2.5, 'hinter dem Zollschalter'),
    ('am_beschlagnahmten', 'zollstube', 34.5, 2.5, 'am Regal mit Beschlagnahmtem'),
    ('an_der_anzeige', 'wartehalle', 9.5, 9.5, 'unter der Anzeigetafel'),
    ('an_den_schliessfaechern', 'wartehalle', 2.5, 9.5, 'an den Schließfächern'),
    ('am_fahrschein', 'wartehalle', 11.5, 9.5, 'am Schalter für Rundfahrten'),
    ('unter_der_hallenuhr', 'wartehalle', 4.5, 9.5, 'unter der Hallenuhr'),
    ('auf_der_gruenen_bank', 'wartehalle', 4.5, 12.5, 'an der grünen Bank'),
    ('am_fenster_halle', 'wartehalle', 10.5, 12.5, 'am Fenster zum Kai'),
    ('hallenmitte', 'wartehalle', 7.5, 11.5, 'mitten in der Wartehalle'),
    ('an_der_telefonzelle', 'wartehalle', 12.5, 10.5, 'an der Telefonzelle'),
    ('an_der_theke_bude', 'fischbude', 17.5, 11.5, 'an der Theke'),
    ('hinter_der_theke', 'fischbude', 17.5, 9.5, 'hinter der Theke'),
    ('am_stehtisch', 'fischbude', 20.5, 12.5, 'am Stehtisch'),
    ('am_zettelschrank', 'fischbude', 19.5, 9.5, 'am Kühlschrank mit den Zetteln'),
    ('am_schluesselbrett', 'rundfahrtbuero', 24.5, 9.5, 'am Schlüsselbrett'),
    ('am_fahrtenbuch', 'rundfahrtbuero', 25.5, 11.5, 'am Fahrtenbuch'),
    ('am_buerofunk', 'rundfahrtbuero', 28.5, 10.5, 'am kleinen Funkgerät'),
    ('an_der_seekiste', 'rundfahrtbuero', 24.5, 12.5, 'an der Seekiste'),
    ('an_der_werkbank_hafen', 'werkstatt_hafen', 33.5, 9.5, 'an der Werkbank'),
    ('am_ruderboot', 'werkstatt_hafen', 34.5, 12.5, 'am halben Ruderboot'),
    ('an_der_schraube', 'werkstatt_hafen', 37.5, 9.5, 'an der Schiffsschraube'),
    ('am_farbregal', 'werkstatt_hafen', 31.5, 9.5, 'am Regal mit dem Blau'),
    ('kai_west', 'kai', 3.5, 17.5, 'am westlichen Kai'),
    ('kaimitte', 'kai', 11.5, 17.5, 'mitten auf dem Kai'),
    ('am_wegweiser', 'kai', 17.5, 17.5, 'am Wegweiser'),
    ('an_den_fischkisten', 'kai', 20.5, 16.5, 'an den Fischkisten'),
    ('kai_ost', 'kai', 27.5, 17.5, 'am östlichen Kai'),
    ('an_der_kaibank', 'kai', 29.5, 18.5, 'an der Bank mit Blick aufs Wasser'),
    ('am_lieferwagen_hafen', 'kai', 35.5, 17.5, 'am Lieferwagen'),
    ('an_den_postkarten', 'kai', 11.5, 16.5, 'am Ständer mit den Postkarten'),
    ('am_kaibriefkasten', 'kai', 5.5, 16.5, 'am gelben Briefkasten'),
    ('an_der_kaikante', 'kai', 26.5, 19.5, 'an der Kaikante'),
    ('auf_der_bruecke_hafen', 'ponton', 9.5, 21.5, 'unten an der Brücke'),
    ('an_der_pegeluhr', 'ponton', 12.5, 22.5, 'an der Pegeluhr'),
    ('am_losen_tau', 'ponton', 10.5, 24.5, 'am losen Tau'),
    ('an_der_fruehbank', 'ponton', 14.5, 23.5, 'an der Bank für Frühaufsteher'),
    ('an_den_schwimmwesten', 'ponton', 3.5, 24.5, 'an der Kiste mit den Schwimmwesten'),
    ('an_der_laufplanke', 'ponton', 19.5, 23.5, 'vor der Laufplanke'),
    ('am_steuerrad', 'barkasse', 32.5, 23.5, 'am Steuerrad'),
    ('am_fruehstueckstisch', 'barkasse', 27.5, 24.5, 'am Frühstückstisch'),
    ('an_der_maschine', 'barkasse', 30.5, 24.5, 'an der Klappe zur Maschine'),
    ('am_bug', 'barkasse', 33.5, 22.5, 'an der Schiffsglocke'),
    ('am_heck', 'barkasse', 23.5, 23.5, 'am Heck'),
    ('an_den_decken', 'barkasse', 23.5, 22.5, 'an der Truhe mit den Decken'),
    ('an_der_reling', 'barkasse', 28.5, 22.5, 'an der Reling'),
]


def kleidung(outfit, *zubehoer):
    return {'visualSpecs': {'outfit': outfit} | ({'accessories': list(zubehoer)} if zubehoer else {})}


NEUE = [
    person('arne', 'Arne', 'Arne Harms', 44, 'm', 'Fährt die Frieda', 'an_der_laufplanke',
           {'haut': '#e8b98f', 'haar': '#5b3a22', 'kopf': 'none', 'statur': 'tall', 'schnitt': 'suit'}, '#2F5D7C', 'Hafenblau',
           'Kommt nie zu spät zu einem Schiff. Zu allem anderen schon.')
    | kleidung('Dunkelblauer Pullover, Ölzeugjacke'),
    person('wiebke', 'Wiebke', 'Wiebke Tams', 58, 'w', 'Macht um vier auf', 'hinter_der_theke',
           {'haut': '#f1c9a5', 'haar': '#c98b3a', 'kopf': 'bun', 'statur': 'broad', 'schnitt': 'dress'}, '#C2572B', 'Bratfischorange',
           'Weiß von jedem, was er isst. Den Rest denkt sie sich, und meistens stimmt es.')
    | kleidung('Gestreifte Bluse, lange Schürze'),
    person('tjark', 'Tjark', 'Tjark Ohlsen', 17, 'm', 'Lernt noch', 'am_losen_tau',
           {'haut': '#f0c8a8', 'haar': '#d9b36a', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit'}, '#E0B341', 'Ölzeuggelb',
           'Kann elf Knoten. Den zwölften hat er sich selbst ausgedacht.')
    | kleidung('Gelbe Regenjacke über Kapuzenpulli'),
    person('ohlsen', 'Frau Ohlsen', 'Gesche Ohlsen', 61, 'w', 'Hafenaufsicht', 'an_der_pegeluhr',
           {'haut': '#eec3a0', 'haar': '#8d8a84', 'kopf': 'cap', 'statur': 'normal', 'schnitt': 'suit'}, '#3E4C59', 'Schiefergrau',
           'Schreibt alles auf, was schwimmt. Und seit Neuestem auch, was nicht mehr da ist.')
    | kleidung('Graue Uniformjacke, Schirmmütze', 'Klemmbrett'),
    person('hein', 'Hein', 'Heinrich Kröger', 88, 'm', 'War vierzig Jahre Lotse', 'am_lotsenofen',
           {'haut': '#d9a27c', 'haar': '#f2efe8', 'kopf': 'beret', 'statur': 'small', 'schnitt': 'suit'}, '#6B4F3A', 'Teerbraun',
           'Schläft seit zwanzig Jahren in der mittleren Koje. Niemand hat ihm gesagt, dass er in Rente ist.')
    | kleidung('Alter Rollkragenpullover, Hosenträger'),
    person('rahimi', 'Herr Rahimi', 'Dariusch Rahimi', 52, 'm', 'Teppiche und Tee', 'am_teppichtisch',
           {'haut': '#c98f63', 'haar': '#2b2320', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#8E2F3C', 'Granatrot',
           'Verkauft keinen Teppich, bevor er nicht weiß, wer darauf stehen wird.')
    | kleidung('Granatrote Weste, weißes Hemd, aufgekrempelte Ärmel'),
    person('kapitaenin', 'Frau Adomako', 'Efua Adomako', 49, 'w', 'Begrüßt die Schiffe', 'am_grusspult',
           {'haut': '#6b4329', 'haar': '#1f1713', 'kopf': 'none', 'statur': 'normal', 'schnitt': 'suit'}, '#2E7D6B', 'Flaggengrün',
           'Kennt hundertfünfzig Hymnen auswendig und summt sie im Bus. Dreiundzwanzig Jahre lang hat nie ein Schiff geantwortet.')
    | kleidung('Flaggengrüner Blazer, helles Tuch', 'Kopfhörer'),
    person('zoellner', 'Herr Pfennigsdorf', 'Bernd Pfennigsdorf', 55, 'm', 'Zoll', 'hinter_dem_zoll',
           {'haut': '#efc4a2', 'haar': '#6f6a63', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit', 'glatze': True}, '#4B6B3C', 'Zollgrün',
           'Stempelt gern. Hat einen Papagei beschlagnahmt, der seitdem so tut, als wäre er ausgestopft.')
    | kleidung('Grüne Uniformjacke, schmale Krawatte', 'Brille'),
]

BEKANNTE = [
    ('marlies', 'theater', 'Fünfundsechzig Jahre zu spät', 'auf_der_gruenen_bank'),
    ('enzo', 'theater', 'Fünfundsechzig Jahre zu früh', 'unter_der_hallenuhr'),
    ('milo', 'haus', 'Hat Ferien', 'an_der_anzeige'),
]


def mit_muetze(figuren):
    """Milo trägt am Hafen die alte Mütze, in der „Frieda“ steht."""
    for f in figuren:
        if f['id'] == 'milo':
            f['look'] = f['look'] | {'kopf' if 'kopf' in f['look'] else 'hat': 'cap'}
    return figuren


def main():
    schreibe_ort(
        'hafen', raster=(40, 27), raeume=RAEUME, tueren=TUEREN, einrichtung=EINRICHTUNG, orte=ORTE, figuren=NEUE + mit_muetze(bekannte(BEKANNTE)), start='hallenmitte',
        licht='Lampen am ganzen Hafen',
        welt={'hinweis': 'Landungsbrücken in Hamburg, an einem Morgen im April.', 'aussen': ['kai', 'ponton', 'barkasse'], 'kulisse': 'hafen'},
        setting={'schauplatz': 'Die Landungsbrücken in Hamburg', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#0a1016', 'floor': '#6a5a48', 'floorAlt': '#5d4f40', 'wall': '#33474f', 'wallTop': '#4d646d', 'trim': '#b98f5a',
                        'accent': '#e0a44c', 'light': '#ffdcab', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#16212a'},
            'wetter': 'rain', 'blitze': False, 'tagLicht': 0.82, 'nachtLicht': 0.12, 'ratsraum': 'wartehalle', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
