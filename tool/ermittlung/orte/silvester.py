#!/usr/bin/env python3
"""Baut den Ort „Silvester“: das Fernsehhaus auf der Tannenhöhe heute, für das Finale der großen Geschichte.

Regie, Studio und Archiv liegen da, wo sie auch im „Sendeschluss“ liegen. Oben von links nach rechts Regie,
Sprecherkabine, Archiv und Heizungsraum, in der Mitte Studio eins, Schreibzimmer und Garderobe neun, unten
Bergstation und Foyer, rechts die Terrasse. Ein Rundweg führt durch das ganze Haus: Foyer, Studio, Regie,
Kabine, Archiv, Heizungsraum, Terrasse, Foyer. Das Schreibzimmer kürzt ihn ab.

    python3 tool/ermittlung/orte/silvester.py
"""
import json

from detektei import WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/silvester'
BREITE, HOEHE = 40, 25

RAEUME = [
    raum('regie', 'Regie', 1, 1, 8, 6, 'carpet', ['Regiepult', 'sechs Telefonleitungen', 'Bänder'],
         'Ein Pult mit hundert Knöpfen, von denen elf noch etwas tun. An der Vermittlung leuchten fünf Leitungen. Die sechste ist frei.'),
    raum('sprecherkabine', 'Sprecherkabine', 10, 1, 6, 6, 'carpet', ['Mikrofon', 'Glas zur Regie', 'Tasse'],
         'Klein, warm und sehr still. Man hört den eigenen Atem und merkt, dass man ihn sonst nie hört.'),
    raum('archiv', 'Archiv', 17, 1, 14, 6, 'linoleum', ['Regale bis zur Decke', 'Überseekoffer', 'Lesetisch'],
         'Einundvierzig Tonnen Papier. Von jedem Blatt liegt hier die Hälfte, die jemandem gefehlt hat.'),
    raum('heizungskeller', 'Heizungsraum', 32, 1, 7, 6, 'stone', ['kalter Ofen', 'Notstrom', 'leere Kohlenkiste'],
         'Ein Ofen, groß genug für ein ganzes Fernsehhaus. In ihm brennt kein Feuer mehr. Hier wird schon lange nichts mehr verbrannt.'),
    raum('studio_eins', 'Studio eins', 1, 8, 15, 7, 'linoleum', ['langer Tisch', 'neun Stühle', 'Scheinwerfer'],
         'Hier wurde einmal ein ganzes Land zum Fürchten gebracht, immer mittwochs. Jetzt steht hier ein langer Tisch. Neun Stühle, neun Blätter, keine Karten mit Namen.'),
    raum('schreibzimmer', 'Schreibzimmer', 17, 8, 7, 7, 'planks', ['sieben Schreibmaschinen', 'drei Schränke', 'Stühle für Stenotypistinnen'],
         'Sieben Tische, sieben Schreibmaschinen, sieben Stühle. Bei sechsen ist die Haube drauf. Man könnte meinen, die Frauen seien nur kurz beim Mittagessen.'),
    raum('garderobe_neun', 'Garderobe neun', 25, 8, 6, 7, 'carpet', ['Spiegel mit Glühbirnen', 'neun Tassen', 'Kleiderstange'],
         'Ein Spiegel, ein Sofa und eine Neun aus Messing an der Tür. Es hat im ganzen Haus nie eine Garderobe acht gegeben. Niemand hat je gefragt.'),
    raum('bergstation', 'Bergstation', 1, 16, 11, 8, 'stone', ['Gondel', 'Frachtrampe', 'Waage'],
         'Kaltes Eisen, Fett und ein Seil, das nach oben kommt und wieder geht. Auf dem Schild steht „Nur Fracht“. Darunter steht, sehr klein: „und Gäste“.'),
    raum('foyer_tannenhoehe', 'Foyer', 13, 16, 18, 8, 'checker', ['hundert Klappstühle', 'Pult mit Mikrofon', 'Vitrine'],
         'Hundert Klappstühle für hundert Zeugen. Einer davon klemmt. Es ist immer der, auf den man sich gerade setzen will.'),
    raum('terrasse_mast', 'Terrasse am Mast', 32, 8, 7, 16, 'snow', ['roter Mast', 'Münzfernrohr', 'Blick auf die Stadt'],
         'Schnee, Wind und das rote Licht vom Mast. Unten liegt die ganze Stadt und zählt schon. Drüben am Hang ist ein einzelnes Fenster hell.'),
]

TUEREN = [
    tuer('regie_tuer', 'Tür zur Regie', 'regie', 'studio_eins', 4, 7, 'schmale Tür mit Glasfenster'),
    tuer('kabinen_tuer', 'Tür zur Sprecherkabine', 'regie', 'sprecherkabine', 9, 4, 'gepolsterte Tür'),
    tuer('archiv_tuer', 'Tür zum Archiv', 'sprecherkabine', 'archiv', 16, 4, 'graue Metalltür', quietscht=True),
    tuer('heizungs_tuer', 'Tür zum Heizungsraum', 'archiv', 'heizungskeller', 31, 4, 'eiserne Tür'),
    tuer('schreib_tuer', 'Tür zum Schreibzimmer', 'archiv', 'schreibzimmer', 20, 7, 'Tür mit Milchglas'),
    tuer('mast_tuer', 'Tür zum Mast', 'heizungskeller', 'terrasse_mast', 35, 7, 'Stahltür mit Riegel'),
    tuer('studio_tuer', 'Tür zu Studio eins', 'studio_eins', 'foyer_tannenhoehe', 14, 15, 'schwere Tür unter dem Rotlicht'),
    tuer('schreib_tuer_unten', 'Tür „Bitte leise“', 'schreibzimmer', 'foyer_tannenhoehe', 20, 15, 'Tür mit Schild'),
    tuer('neun_tuer', 'Tür mit der Neun', 'garderobe_neun', 'foyer_tannenhoehe', 27, 15, 'Tür mit einer Neun aus Messing'),
    tuer('stations_tuer', 'Tür zur Bergstation', 'bergstation', 'foyer_tannenhoehe', 12, 19, 'Schiebetür aus Blech'),
    tuer('terrassen_tuer', 'Tür zur Terrasse', 'foyer_tannenhoehe', 'terrasse_mast', 31, 19, 'breite Glastür'),
]

ZAHLEN = ['eins', 'zwei', 'drei', 'vier', 'fünf', 'sechs', 'sieben', 'acht', 'neun']


def kennung(i):
    return ZAHLEN[i].replace('ü', 'ue')


EINRICHTUNG = [
    # Regie
    ding('tonbandmaschine', 'Tonbandmaschine', 'cabinet', 1, 1),
    ding('monitor_studio', 'Bildschirm zum Studio', 'tv', 3, 1),
    ding('monitor_aus', 'Bildschirm ohne Bild', 'tv', 5, 1),
    ding('baender_regie', 'Regal mit Tonbändern', 'bookshelf', 6, 1),
    ding('uhr_regie', 'Studiouhr, fünf Sekunden nach', 'clock', 7, 1),
    ding('regiepult_links', 'Regiepult', 'desk', 3, 3),
    ding('regiepult_rechts', 'Regiepult mit der Stoppuhr', 'desk', 4, 3),
    ding('regiestuhl', 'Drehstuhl', 'chair', 3, 4),
    ding('vermittlung_sechs', 'Vermittlung mit sechs Leitungen', 'counter', 6, 3),
    ding('stuhl_leitungen', 'Stuhl an den Leitungen', 'chair', 6, 4),
    ding('regielampe', 'Lampe in der Regie', 'lamp', 1, 4),
    # Sprecherkabine
    ding('mikrofonpult', 'Pult mit dem Mikrofon', 'desk', 12, 3),
    ding('marcys_stuhl', 'Marcys Stuhl', 'chair', 12, 4),
    ding('kommode_kabine', 'Kommode mit dem Radio', 'cabinet', 10, 1),
    ding('tassentisch', 'Tischchen mit einer Tasse', 'table', 13, 3),
    ding('kabinenlampe', 'Lampe in der Kabine', 'lamp', 14, 1),
    ding('briefkorb', 'Korb mit Hörerpost', 'crate', 12, 1),
    ding('teppich_kabine', 'Teppich', 'rug', 12, 5, False),
    # Archiv
    ding('regal_briefe', 'Regal mit halben Briefen', 'bookshelf', 17, 1),
    ding('regal_briefe_zwei', 'Regal mit halben Liebesbriefen', 'bookshelf', 18, 1),
    ding('regal_zeugnisse', 'Regal mit halben Zeugnissen', 'bookshelf', 19, 1),
    ding('regal_urteile', 'Regal mit halben Urteilen', 'bookshelf', 20, 1),
    ding('regal_rezepte', 'Regal mit halben Rezepten', 'bookshelf', 21, 1),
    ding('regal_testamente', 'Regal mit halben Testamenten', 'bookshelf', 22, 1),
    ding('regal_telegramme', 'Regal mit halben Telegrammen', 'bookshelf', 23, 1),
    ding('regal_zettel', 'Regal mit halben Einkaufszetteln', 'bookshelf', 24, 1),
    ding('regal_ausreden', 'Regal mit halben Entschuldigungen', 'bookshelf', 25, 1),
    ding('regal_leer', 'Leeres Regal', 'bookshelf', 26, 1),
    ding('insel_1', 'Regal aus Cranes Zeit', 'bookshelf', 22, 3),
    ding('insel_2', 'Regal aus Gretas Zeit', 'bookshelf', 23, 3),
    ding('insel_3', 'Regal aus Heddas Zeit', 'bookshelf', 24, 3),
    ding('ueberseekoffer_greta', 'Greta Lindqvists Überseekoffer', 'luggage', 28, 3),
    ding('lesetisch_archiv', 'Lesetisch', 'table', 26, 4),
    ding('lesestuhl', 'Stuhl am Lesetisch', 'chair', 26, 5),
    ding('leselampe_archiv', 'Leselampe', 'lamp', 27, 4),
    ding('buendel_1', 'Bündel Altpapier', 'crate', 18, 3),
    ding('buendel_2', 'Bündel Altpapier, verschnürt', 'crate', 19, 3),
    ding('buendel_3', 'Bündel Altpapier von heute', 'crate', 20, 4),
    ding('scherenbrett', 'Vitrine mit alten Scheren', 'cabinet', 28, 1),
    # Heizungsraum
    ding('kalter_ofen', 'Großer kalter Ofen', 'party_kamin', 34, 1),
    ding('sicherungskasten_notstrom', 'Schrank mit dem Notstrom', 'cabinet', 36, 1),
    ding('stromaggregat', 'Stromaggregat', 'crate', 37, 1),
    ding('kohlenkiste', 'Leere Kohlenkiste', 'crate', 32, 1),
    ding('werkbank_heizung', 'Werkbank', 'table', 34, 5),
    ding('eimer_asche', 'Eimer mit kalter Asche', 'barrel', 32, 3),
    ding('notlicht', 'Notlicht', 'lamp', 32, 6),
    # Studio eins
    *(ding(f'tafel_{i + 1}', 'Langer Tisch mit der Glocke' if i == 4 else 'Langer Tisch mit neun Blättern', 'party_tafel', 4 + i, 11) for i in range(9)),
    ding('stuhl_eins', 'Stuhl eins', 'chair', 3, 11),
    *(ding(f'stuhl_{kennung(1 + i)}', f'Stuhl {ZAHLEN[1 + i]}', 'chair', 5 + 2 * i, 10) for i in range(4)),
    # Unten geht es von rechts nach links weiter: Die neun Stühle bilden einen Kreis, der neunte steht wieder neben dem ersten.
    *(ding(f'stuhl_{kennung(8 - i)}', f'Stuhl {ZAHLEN[8 - i]}', 'chair', 6 + 2 * i, 12) for i in range(4)),
    ding('kamin_pappe', 'Kamin aus Pappe', 'fireplace', 8, 8),
    ding('ohrensessel_dover', 'Ohrensessel aus Dover', 'armchair', 10, 8),
    ding('kamera_1', 'Kamera 1', 'tv', 2, 13),
    ding('kamera_2', 'Kamera 2', 'tv', 14, 9),
    ding('scheinwerfer_1', 'Scheinwerfer', 'lamp', 1, 9),
    ding('scheinwerfer_2', 'Scheinwerfer ohne Glühlampe', 'lamp', 12, 8),
    ding('geraeuschetisch', 'Geräuschetisch', 'counter', 6, 8),
    ding('kabeltrommel', 'Kabeltrommel', 'crate', 14, 12),
    ding('klavier', 'Klavier aus Dover', 'piano', 1, 8),
    ding('pinnwand_studio', 'Pinnwand mit schwarzen Bildern', 'cabinet', 1, 11),
    # Schreibzimmer
    ding('schrank_eins', 'Schrank eins', 'wardrobe', 17, 8),
    ding('schrank_zwei', 'Schrank zwei', 'wardrobe', 18, 8),
    ding('schrank_drei', 'Schrank drei', 'wardrobe', 22, 8),
    *(ding(f'maschine_{kennung(i)}', f'Tisch mit Schreibmaschine {ZAHLEN[i]}', 'desk', x, y)
      for i, (x, y) in enumerate([(17, 10), (19, 10), (21, 10), (17, 13), (23, 10), (19, 13), (23, 13)])),
    *(ding(f'maschinenstuhl_{kennung(i)}', 'Stenostuhl', 'chair', x, y)
      for i, (x, y) in enumerate([(17, 11), (19, 11), (21, 11), (17, 14), (23, 11), (19, 14), (23, 14)])),
    # Garderobe neun
    ding('schminktisch_neun', 'Schminktisch mit Glühbirnen', 'desk', 26, 8),
    ding('frisierstuhl_neun', 'Frisierstuhl', 'armchair', 26, 10),
    ding('kleiderstange_neun', 'Kleiderstange mit neun Mänteln', 'wardrobe', 28, 8),
    ding('tassen_neun', 'Bord mit neun Tassen', 'counter', 29, 8),
    ding('sofa_neun', 'Grünes Sofa', 'sofa', 25, 12),
    ding('standspiegel_neun', 'Standspiegel', 'cabinet', 25, 10),
    ding('lampe_neun', 'Stehlampe', 'lamp', 25, 14),
    ding('farn_neun', 'Farn aus Papier', 'plant', 30, 13),
    # Bergstation
    ding('seilrad', 'Seilrad', 'cabinet', 2, 16),
    ding('gondel', 'Gondel aus Blech', 'crate', 4, 17),
    ding('hebelbank_seilbahn', 'Hebelbank der Seilbahn', 'counter', 6, 16),
    ding('frachtscheine', 'Schaukasten mit Frachtscheinen', 'cabinet', 8, 16),
    ding('stationsuhr', 'Stationsuhr, fünf Sekunden nach', 'clock', 10, 16),
    ding('rollenbahn_1', 'Rollenbahn', 'crate', 5, 19),
    ding('rollenbahn_2', 'Rollenbahn', 'crate', 6, 19),
    ding('rollenbahn_3', 'Rollenbahn mit einer Kiste', 'crate', 7, 19),
    ding('frachtwaage', 'Große Waage', 'table', 9, 19),
    ding('frachtkiste_1', 'Kiste nach unten', 'crate', 1, 19),
    ding('frachtkiste_2', 'Kiste mit der Aufschrift „Zeugen“', 'crate', 1, 20),
    ding('deckentruhe', 'Truhe mit Decken', 'party_truhe', 3, 21),
    ding('stationslampe', 'Lampe in der Bergstation', 'lamp', 1, 22),
    ding('stationsbank', 'Bank für Fracht', 'party_bank', 6, 22),
    ding('teetisch_station', 'Tischchen mit einer Thermoskanne', 'table', 7, 22),
    ding('schneeschaufeln', 'Ständer mit Geräten für den Schnee', 'cabinet', 10, 22),
    # Foyer
    *(ding(f'klappstuhl_{r * 9 + i + 1}', 'Klappstuhl', 'chair', x, 19 + 2 * r)
      for r in range(3) for i, x in enumerate([15, 16, 17, 18, 21, 22, 23, 24, 25])),
    ding('stapel_1', 'Gestapelte Stühle', 'cabinet', 28, 21),
    ding('stapel_2', 'Gestapelte Stühle', 'cabinet', 29, 21),
    ding('stapel_3', 'Gestapelte Stühle', 'cabinet', 28, 22),
    ding('stapel_4', 'Gestapelte Stühle, einer klemmt', 'cabinet', 29, 22),
    ding('foyerpult', 'Pult mit dem Mikrofon für alle', 'desk', 22, 17),
    ding('empfang_foyer', 'Empfang', 'counter', 17, 16),
    ding('empfang_foyer_zwei', 'Empfang mit der Gästeliste', 'counter', 18, 16),
    ding('vitrine_foyer', 'Vitrine mit alten Eintrittskarten', 'cabinet', 23, 16),
    ding('foyeruhr', 'Foyeruhr, fünf Sekunden nach', 'clock', 25, 16),
    ding('fernseher_foyer', 'Großes altes Fernsehgerät', 'tv', 24, 16),
    ding('mantelstange', 'Kleiderstange mit hundert Bügeln', 'wardrobe', 29, 16),
    ding('gummibaum_foyer', 'Gummibaum', 'plant', 13, 16),
    ding('gummibaum_foyer_zwei', 'Zweiter Gummibaum', 'plant', 13, 22),
    ding('foyerlampe', 'Messinglampe', 'lamp', 19, 16),
    ding('kuchen_foyer', 'Tisch mit Kuchen', 'table', 15, 17),
    ding('kannen_foyer', 'Tischchen mit großen Kannen', 'table', 16, 17),
    # Terrasse
    ding('mastkasten', 'Sicherungskasten am Mast', 'cabinet', 33, 8),
    ding('kamera_1_muenzfernrohr', 'Münzfernrohr', 'tv', 36, 16),
    ding('mastbank', 'Bank mit Blick auf die Stadt', 'party_bank', 36, 13),
    ding('laterne_mast', 'Laterne am Mast', 'party_laterne', 37, 9),
    ding('laterne_glastuer', 'Laterne an der Glastür', 'party_laterne', 32, 17),
    ding('wegweiser_mast', 'Wegweiser nach Hause', 'party_laterne', 33, 21),
    ding('feuerwerk', 'Kiste mit Feuerwerk', 'crate', 33, 13),
    ding('streukiste_mast', 'Kiste mit Streusand', 'crate', 32, 11),
    ding('tanne_mast', 'Verschneite Tanne', 'tree', 38, 21),
    ding('tanne_mast_zwei', 'Kleine Tanne', 'tree', 32, 23),
    ding('hecke_mast', 'Verschneite Hecke', 'bush', 36, 23),
    ding('hecke_mast_zwei', 'Verschneite Hecke', 'bush', 37, 23),
]

ORTE = [
    ('am_regiepult', 'regie', 3.5, 5.5, 'am Regiepult'),
    ('an_den_leitungen', 'regie', 6.5, 5.5, 'an den Leitungen'),
    ('an_den_baendern', 'regie', 5.5, 2.5, 'an den Tonbändern'),
    ('an_der_tonbandmaschine', 'regie', 1.5, 2.5, 'an der Tonbandmaschine'),
    ('am_glas', 'regie', 8.5, 2.5, 'am Glas zur Kabine'),
    ('regiemitte', 'regie', 4.5, 5.5, 'in der Regie'),
    ('am_mikrofon', 'sprecherkabine', 12.5, 5.5, 'am Mikrofon'),
    ('hinter_dem_mikrofon', 'sprecherkabine', 13.5, 4.5, 'neben Marcys Stuhl'),
    ('am_glas_innen', 'sprecherkabine', 10.5, 3.5, 'hinter dem Glas'),
    ('an_der_hoererpost', 'sprecherkabine', 12.5, 2.5, 'an der Hörerpost'),
    ('vor_den_regalen', 'archiv', 20.5, 2.5, 'vor den Regalen'),
    ('am_ende_der_regale', 'archiv', 26.5, 2.5, 'am leeren Regal'),
    ('am_koffer', 'archiv', 28.5, 4.5, 'am Überseekoffer'),
    ('am_lesetisch_archiv', 'archiv', 25.5, 4.5, 'am Lesetisch'),
    ('an_den_buendeln', 'archiv', 18.5, 4.5, 'an den Papierbündeln'),
    ('an_den_scheren', 'archiv', 28.5, 2.5, 'an der Vitrine mit den Scheren'),
    ('archivmitte', 'archiv', 23.5, 4.5, 'zwischen den Regalen'),
    ('am_ofen', 'heizungskeller', 34.5, 2.5, 'am kalten Ofen'),
    ('am_notstrom', 'heizungskeller', 36.5, 2.5, 'am Notstrom'),
    ('an_der_werkbank_heizung', 'heizungskeller', 34.5, 4.5, 'an der Werkbank'),
    ('heizungsmitte', 'heizungskeller', 35.5, 5.5, 'im Heizungsraum'),
    ('am_tischende', 'studio_eins', 2.5, 11.5, 'am Kopf des Tisches'),
    ('am_langen_tisch', 'studio_eins', 8.5, 10.5, 'am langen Tisch'),
    ('hinter_stuhl_neun', 'studio_eins', 6.5, 13.5, 'hinter Stuhl neun'),
    ('hinter_stuhl_sechs', 'studio_eins', 12.5, 13.5, 'hinter Stuhl sechs'),
    ('hinter_stuhl_sieben', 'studio_eins', 10.5, 13.5, 'hinter Stuhl sieben'),
    ('hinter_stuhl_acht', 'studio_eins', 8.5, 13.5, 'hinter Stuhl acht'),
    ('hinter_stuhl_zwei', 'studio_eins', 5.5, 9.5, 'hinter Stuhl zwei'),
    ('hinter_stuhl_drei', 'studio_eins', 7.5, 9.5, 'hinter Stuhl drei'),
    ('hinter_stuhl_vier', 'studio_eins', 9.5, 9.5, 'hinter Stuhl vier'),
    ('hinter_stuhl_fuenf', 'studio_eins', 11.5, 9.5, 'hinter Stuhl fünf'),
    ('am_pappkamin', 'studio_eins', 8.5, 9.5, 'am Kamin aus Pappe'),
    ('an_den_schwarzen_bildern', 'studio_eins', 1.5, 12.5, 'an den schwarzen Bildern'),
    ('studiotuer', 'studio_eins', 14.5, 14.5, 'an der Studiotür'),
    ('am_klavier_studio', 'studio_eins', 2.5, 8.5, 'am Klavier'),
    ('an_maschine_fuenf', 'schreibzimmer', 22.5, 11.5, 'an Maschine fünf'),
    ('an_maschine_drei', 'schreibzimmer', 20.5, 10.5, 'an Maschine drei'),
    ('an_maschine_sechs', 'schreibzimmer', 20.5, 13.5, 'an Maschine sechs'),
    ('an_schrank_drei', 'schreibzimmer', 22.5, 9.5, 'an Schrank drei'),
    ('an_schrank_eins', 'schreibzimmer', 17.5, 9.5, 'an Schrank eins'),
    ('schreibmitte', 'schreibzimmer', 20.5, 12.5, 'zwischen den Schreibmaschinen'),
    ('am_spiegel_neun', 'garderobe_neun', 27.5, 9.5, 'am Spiegel'),
    ('an_den_neun_tassen', 'garderobe_neun', 29.5, 9.5, 'an den neun Tassen'),
    ('am_sofa_neun', 'garderobe_neun', 26.5, 12.5, 'am grünen Sofa'),
    ('garderobenmitte_neun', 'garderobe_neun', 28.5, 11.5, 'in Garderobe neun'),
    ('an_der_gondel', 'bergstation', 4.5, 18.5, 'an der Gondel'),
    ('an_der_hebelbank', 'bergstation', 6.5, 17.5, 'an der Hebelbank'),
    ('an_der_waage', 'bergstation', 9.5, 20.5, 'an der Waage'),
    ('an_den_frachtscheinen', 'bergstation', 8.5, 17.5, 'an den Frachtscheinen'),
    ('auf_der_rampe', 'bergstation', 5.5, 20.5, 'auf der Frachtrampe'),
    ('an_der_deckentruhe', 'bergstation', 3.5, 20.5, 'an der Truhe mit den Decken'),
    ('an_der_stationsbank', 'bergstation', 5.5, 21.5, 'an der Bank'),
    ('stationsmitte', 'bergstation', 10.5, 18.5, 'in der Bergstation'),
    ('am_foyerpult', 'foyer_tannenhoehe', 22.5, 18.5, 'am Rednerpult'),
    ('hinter_dem_foyerpult', 'foyer_tannenhoehe', 22.5, 16.5, 'hinter dem Rednerpult'),
    ('am_empfang_foyer', 'foyer_tannenhoehe', 18.5, 17.5, 'am Empfang'),
    ('am_kuchen_foyer', 'foyer_tannenhoehe', 15.5, 18.5, 'am Kuchen'),
    ('im_gang', 'foyer_tannenhoehe', 19.5, 20.5, 'im Mittelgang'),
    ('in_reihe_eins', 'foyer_tannenhoehe', 23.5, 20.5, 'hinter der ersten Reihe'),
    ('in_reihe_zwei_foyer', 'foyer_tannenhoehe', 16.5, 20.5, 'vor der zweiten Reihe'),
    ('ganz_hinten', 'foyer_tannenhoehe', 21.5, 22.5, 'ganz hinten'),
    ('an_den_stapeln', 'foyer_tannenhoehe', 27.5, 21.5, 'an den gestapelten Stühlen'),
    ('an_der_foyeruhr', 'foyer_tannenhoehe', 25.5, 17.5, 'an der Foyeruhr'),
    ('an_den_buegeln', 'foyer_tannenhoehe', 28.5, 17.5, 'an der Kleiderstange'),
    ('foyermitte_oben', 'foyer_tannenhoehe', 27.5, 19.5, 'im Foyer'),
    ('an_der_vitrine_foyer', 'foyer_tannenhoehe', 23.5, 17.5, 'an der Vitrine'),
    ('vor_dem_gummibaum', 'foyer_tannenhoehe', 13.5, 21.5, 'am zweiten Gummibaum'),
    ('hinten_links', 'foyer_tannenhoehe', 17.5, 22.5, 'hinter der letzten Reihe'),
    ('an_der_terrassentuer', 'foyer_tannenhoehe', 30.5, 19.5, 'an der Glastür zur Terrasse'),
    ('unter_dem_mast', 'terrasse_mast', 34.5, 9.5, 'unter dem Mast'),
    ('am_mastkasten', 'terrasse_mast', 33.5, 9.5, 'am Sicherungskasten'),
    ('am_muenzfernrohr', 'terrasse_mast', 36.5, 17.5, 'am Münzfernrohr'),
    ('an_der_mastbank', 'terrasse_mast', 36.5, 14.5, 'an der Bank mit Aussicht'),
    ('am_feuerwerk', 'terrasse_mast', 34.5, 13.5, 'an der Kiste mit dem Feuerwerk'),
    ('vor_der_glastuer', 'terrasse_mast', 32.5, 19.5, 'vor der Glastür'),
    ('am_gelaender', 'terrasse_mast', 38.5, 15.5, 'am Rand der Terrasse'),
    ('terrassenmitte_mast', 'terrasse_mast', 34.5, 16.5, 'mitten auf der Terrasse'),
]


def kleidung(outfit, *zubehoer):
    return {'visualSpecs': {'outfit': outfit} | ({'accessories': list(zubehoer)} if zubehoer else {})}


NEUE = [
    # Marcy sieht aus wie sie selbst, vierzig Jahre nach dem Blue Palm. Solange sie nur Umriss und Stimme sein soll,
    # bleibt sie im Kapitel von der Karte (`@personen marcy=-`) und man zeigt ihren Schattenriss.
    person('marcy', 'Marcy', 'Marcy Ellison', 69, 'w', 'Die Stimme im Nachtradio', 'hinter_dem_mikrofon',
           {'haut': '#f1c9a5', 'haar': '#cfc6ba', 'kopf': 'none', 'statur': 'normal', 'schnitt': 'suit'}, '#A8483A', 'Korallenrot, verblasst',
           'Kennt jede Nachteule beim Namen. Trägt Handschuhe, auch am Mikrofon, und lügt nie.')
    | kleidung('Korallenrote Strickjacke über dunklem Rollkragen, dunkle Hose, Kopfhörer um den Hals, Handschuhe'),
    person('rosi', 'Rosi Sacht', 'Rosi Sacht', 88, 'w', 'Maschine sechs', 'an_maschine_sechs',
           {'haut': '#efcfb6', 'haar': '#eeeae3', 'kopf': 'none', 'statur': 'small', 'schnitt': 'dress'}, '#B0607A', 'Altrosa',
           'Hat hier getippt, bis man sie vor allen Leuten nach Hause schickte. Ist seitdem nie wieder heraufgekommen. Bis heute.')
    | kleidung('Altrosa Strickjacke über hellem Kleid', 'Brille'),
]
# Alle anderen sehen aus wie dort, wo man sie zuletzt gesehen hat: Kennung, Karte, Rolle, Platz.
BEKANNTE = [
    ('marlies', 'theater', 'Hat das letzte Wort', 'hinter_stuhl_drei'),
    ('hedda', 'hanghaus', 'Kommt noch einmal herauf', 'am_regiepult'),
    ('brenner', 'hanghaus', 'Hat heute Nacht frei', 'am_kuchen_foyer'),
    ('nothnagel', 'hanghaus', 'War Landvermesserin', 'an_der_terrassentuer'),
    ('habicht', 'hanghaus', 'War Klavierstimmer', 'am_klavier_studio'),
    ('wenk', 'hanghaus', 'War bei der Rohrpost', 'heizungsmitte'),
    ('wachsmuth', 'hanghaus', 'Nachtpförtner, heute Gast', 'am_empfang_foyer'),
    ('milo', 'haus', 'Nachteule Nummer viertausendzwölf', 'an_den_leitungen'),
    ('petersen', 'haus', 'Erster Stock links', 'in_reihe_eins'),
    ('kubin', 'haus', 'Hausmeister', 'an_der_foyeruhr'),
    ('sommerfeld', 'haus', 'Klavierlehrerin', 'in_reihe_zwei_foyer'),
    ('yilmaz', 'haus', 'Ärztin', 'an_der_waage'),
    ('schneider', 'detektei', 'Schlossverwalter', 'an_der_deckentruhe'),
    ('burgwart', 'detektei', 'Redet nicht viel', 'am_ofen'),
    ('swantje', 'detektei', 'Die Schriftführerin', 'am_spiegel_neun'),
    ('fatma', 'theater', 'Papier und Schnitt', 'an_den_buendeln'),
    ('can', 'theater', 'Nimmt alles auf', 'am_foyerpult'),
    ('merle', 'theater', 'Alte Akten', 'am_koffer'),
    ('walter', 'theater', 'Der Zusteller', 'an_den_stapeln'),
    ('enzo', 'theater', 'Macht das Licht', 'am_notstrom'),
]


def pruefe():
    """Kein Möbel in einer Wand oder auf einem anderen, jeder Ort frei und zu Fuß erreichbar."""
    felder = {(x, y): r['id'] for r in RAEUME for x in range(r['rechteck']['x'], r['rechteck']['x'] + r['rechteck']['b'])
              for y in range(r['rechteck']['y'], r['rechteck']['y'] + r['rechteck']['l'])}
    belegt = {}
    for e in EINRICHTUNG:
        platz = (e['x'], e['y'])
        if platz not in felder:
            raise SystemExit(f"{e['id']} steht in der Wand")
        if e['blockiert'] and belegt.setdefault(platz, e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[platz]} stehen aufeinander")
    tuerfelder = {tuple(k) for t in TUEREN for k in t['kacheln']}
    if falsch := tuerfelder & set(felder):
        raise SystemExit(f'Türen liegen nicht in der Wand: {falsch}')
    frei = (set(felder) - set(belegt)) | tuerfelder
    erreicht, offen = set(), [(10, 18)]
    while offen:
        x, y = offen.pop()
        if (x, y) in frei and (x, y) not in erreicht:
            erreicht.add((x, y))
            offen += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for id_, r, x, y, _ in ORTE:
        if felder.get((int(x), int(y))) != r or (int(x), int(y)) not in erreicht:
            raise SystemExit(f'Ort {id_} liegt falsch ({belegt.get((int(x), int(y)))})')
    for e in EINRICHTUNG:
        if not any((e['x'] + dx, e['y'] + dy) in erreicht for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            raise SystemExit(f"An {e['id']} kommt niemand heran")
    if len({o[0] for o in ORTE}) != len(ORTE) or len({e['id'] for e in EINRICHTUNG}) != len(EINRICHTUNG):
        raise SystemExit('Eine Kennung kommt zweimal vor')
    if rest := frei - erreicht:
        raise SystemExit(f'Nicht erreichbar: {sorted(rest)}')


def main():
    pruefe()

    def aus(pfad, id_):
        return next(f for f in alle(json.loads((WURZEL / pfad).read_text(encoding='utf-8'))) if f['id'] == id_ and 'look' in f)
    figuren = list(NEUE)
    for id_, ort, rolle, platz in BEKANNTE:
        # Der Satz über die Person gehört zu ihrer alten Karte („sitzt jeden Donnerstag hier“) und bleibt dort.
        figuren.append({k: v for k, v in aus(f'content/ermittlung/orte/{ort}/figuren.json', id_).items() if k != 'motiveAndConflict'} | {'roleTitle': rolle, 'ermittlungsOrt': platz})
    # Seinen Namen verrät er nur, wem er will. Hier oben heißt er für alle, wie er sich vorstellt.
    next(f for f in figuren if f['id'] == 'burgwart')['name'] = 'Der Burgwart'
    # Frank kennt man nur aus dem Sommer 1986. Seitdem sind vierzig Jahre vergangen.
    frank = aus('content/party/blue_palm/figuren.json', 'frank')
    figuren.append({k: frank[k] for k in ('id', 'name', 'vollerName', 'geschlecht', 'colorCode', 'farbname') if k in frank}
                   | {'age': 85, 'look': frank['look'] | {'haar': '#e6e2da'}, 'roleTitle': 'Von weit her', 'isPotentialKiller': False, 'ermittlungsOrt': 'im_gang'}
                   | kleidung('Beige Windjacke über Hemd, Cowboystiefel'))
    plaetze = [f['ermittlungsOrt'] for f in figuren]
    if len(set(plaetze)) != len(plaetze) or set(plaetze) - {o[0] for o in ORTE}:
        raise SystemExit('Zwei Personen auf einem Platz oder Platz unbekannt')
    detektiv = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))['detektiv']
    detektiv |= {'startRoom': 'bergstation', 'ermittlungsOrt': 'an_der_gondel', 'coordinates': {'x': 4.5, 'y': 18.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'silvester', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': BREITE, 'hoehe': HOEHE},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_silvester', 'art': 'elektrisch', 'name': 'Lampen im Fernsehhaus', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'silvester', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'silvester', 'hinweis': 'Das alte Fernsehhaus, fast stillgelegt.', 'aussen': ['terrasse_mast'], 'kulisse': 'tannenhoehe'},
        'setting.json': {'settingId': 'silvester', 'schauplatz': 'Das Fernsehhaus auf der Tannenhöhe', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#07090f', 'floor': '#4f5358', 'floorAlt': '#45494e', 'wall': '#2f3a4a', 'wallTop': '#475468', 'trim': '#b79a63',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#0f131b'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.68, 'nachtLicht': 0.10, 'ratsraum': 'foyer_tannenhoehe', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
