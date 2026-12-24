#!/usr/bin/env python3
"""Schauplatz „Das Haus am Hang am Martinstag“ für das zweite Buch der großen Geschichte.

Derselbe Grundriss wie im Winter davor (hanghaus.py), nur acht Kacheln weiter rechts. Links neben Hedda ist
Marcys Zimmer dazugekommen, und unter dem Flur, hinter dem Keller, liegt der alte Rohrgang: der Raum, in dem
alle Messingrohre zusammenlaufen. In jedem Zimmer hängt jetzt wieder eine Station der Rohrpost an der Wand.

    python3 tool/ermittlung/orte/hanghaus_martin.py
"""
from detektei import ding, raum, tuer
from hanghaus import EINRICHTUNG, ORTE, RAEUME, TUEREN
from pruefung import bekannte, schreibe_ort

RECHTS = 8

# Kennung -> Merkmale und Beschreibung am elften November
BESCHREIBUNG = {
    'zimmer_hedda': (['Sessel am Fenster', 'zwei Kontobücher', 'kleine Rohrpoststation'], 'Ein Bett, ein Sessel, ein Fenster. Im Regal stehen nur noch zwei Bücher, der Rest ist Staub und Tonband. Draußen blinkt der Mast, und zum ersten Mal in diesem Jahr blinkt er durch Schnee.'),
    'schwesternzimmer': (['Schreibtisch', 'Pritsche', 'Kinderzeichnungen'], 'Neonlicht, das niemand mag, und eine kleine Lampe, die alle mögen. In der Ecke steht eine Pritsche, die älter ist als alle Schichtpläne.'),
    'tagesraum': (['Klavier', 'Aquarium', 'langer Tisch'], 'Hier ist immer Tag, sagt das Schild. Heute riecht der Tag nach Hefeteig. Alle Stühle stehen so, dass man die Tür sieht.'),
    'wintergarten': (['Laternen', 'Fernrohr', 'Zitronenbaum'], 'Glas auf drei Seiten, und dahinter fällt der erste Schnee. Zwischen Palme und Zitronenbaum hängen Laternen, jede mit einer Zahl.'),
    'flur': (['Dienstplan', 'Rufanlage', 'Bank im Flur'], 'Ein langer Flur mit einem Handlauf aus Holz. Unter dem Putz laufen vier Rohre mit. Wer still steht, hört sie knacken.'),
    'keller': (['Wäscherei', 'Alte Rohrpost', 'Heizkessel'], 'Warm, feucht und voller Laken. An der Wand steht die alte Rohrpost, frisch poliert, als hätte sie morgen Geburtstag. Sie hat morgen etwas anderes.'),
    'teekueche': (['Bord mit Tassen', 'Kühlschrank mit Zetteln', 'Ein ganzer Kuchen'], 'Vierzig Tassen, vierzig Namen. Mitten auf dem Tisch steht ein Kuchen unter einer Haube. Auf dem Zettel steht: „Für niemanden.“'),
    'eingang': (['Pforte aus dunklem Holz', 'Gästebuch', 'Halber Martinsmantel'], 'Eine Pforte, ein Gästebuch und ein Kleiderständer mit einem Mantel, der auf halber Höhe aufhört. An der Wand hängt ein Aushang der Stadt, mit sehr viel Klebestreifen.'),
    'terrasse': (['Laternen', 'Bank', 'Blick über die Stadt'], 'Vor einer Stunde war das noch Rasen. Der Schnee fällt so dicht, dass die Stadt unten nur noch ein heller Fleck ist. Der Mast blinkt trotzdem.'),
}
NEUE_RAEUME = [
    raum('zimmer_marcy', 'Marcys Zimmer', 1, 1, 7, 6, 'carpet', ['Pult mit dem Mikrofon', 'Regal mit Hörerpost', 'Kisten, die noch zu sind'],
         'Zwei Kisten sind ausgepackt, sieben nicht. Ein Mikrofon steht schon. Wer umzieht, packt zuerst aus, was er heute Nacht braucht.'),
    raum('rohrkeller', 'Alter Rohrgang', 1, 12, 7, 8, 'stone', ['Weichentafel', 'Messingrohre', 'Wenks Tisch'],
         'Ein Raum aus Messing. Alle Rohre des Hauses kommen hier an, biegen ab und verschwinden wieder in der Wand. Es zieht ganz leise, als atmete jemand sehr höflich.'),
]

WEG = {'christbaum_haus', 'pfuetze'}
UMBENANNT = {
    'kontobuecher': 'Regal mit zwei Kontobüchern', 'langer_tisch': 'Langer Tisch mit Hefeteig', 'kuchentisch': 'Tisch mit dem Kuchen für niemanden', 'teewagen': 'Teewagen mit dem Abendtee',
    'liegestuhl_1': 'Liegestuhl unter Schnee', 'liegestuhl_2': 'Zweiter Liegestuhl unter Schnee', 'kuehlschrank': 'Kühlschrank mit alten Zetteln',
}
# Hier zählen die Kacheln schon mit Marcys Zimmer, also acht weiter rechts als im Winter.
NEU = [
    # Marcys Zimmer
    ding('bett_marcy', 'Bett mit Patchworkdecke', 'bed', 1, 1), ding('hoererpost_marcy', 'Regal mit Hörerpost', 'bookshelf', 3, 1), ding('mikrofon_marcy', 'Pult mit dem Mikrofon', 'desk', 6, 1), ding('stuhl_marcy', 'Drehstuhl am Mikrofon', 'chair', 6, 2),
    ding('fragenwand', 'Pinnwand mit hundert Fragen', 'cabinet', 4, 1), ding('sessel_marcy', 'Sessel mit Armlehnen', 'armchair', 3, 4), ding('tassentisch_marcy', 'Tischchen mit einer Tasse', 'table', 4, 4),
    ding('kiste_marcy_1', 'Umzugskiste', 'crate', 1, 4), ding('kiste_marcy_2', 'Zweite Umzugskiste', 'crate', 1, 5), ding('kiste_marcy_3', 'Umzugskiste mit Kabeln', 'crate', 1, 6), ding('lampe_marcy', 'Stehlampe mit gelbem Schirm', 'lamp', 7, 4), ding('teppich_marcy', 'Runder Teppich', 'rug', 4, 5, False),
    # Stationen der Rohrpost
    ding('station_hedda', 'Rohrpoststation in Heddas Zimmer', 'cabinet', 13, 1), ding('station_schwestern', 'Rohrpoststation im Schwesternzimmer', 'cabinet', 25, 1), ding('station_winter', 'Rohrpoststation im Wintergarten', 'cabinet', 45, 1),
    ding('station_kueche', 'Rohrpoststation in der Teeküche', 'cabinet', 25, 12), ding('station_pforte', 'Rohrpoststation an der Pforte', 'cabinet', 28, 12),
    # Flur
    ding('feldbett_milo', 'Feldbett mit zwei Decken', 'bed', 2, 8), ding('deckenschrank', 'Schrank mit Decken', 'wardrobe', 1, 8), ding('kiste_flur', 'Umzugskiste mit Schallplatten', 'crate', 7, 8),
    # Rohrgang
    ding('weichentafel', 'Weichentafel der Rohrpost', 'cabinet', 3, 12), ding('rohre_1', 'Bündel Messingrohre', 'cabinet', 1, 12), ding('rohre_2', 'Bündel Messingrohre', 'cabinet', 5, 12), ding('rohre_3', 'Bündel Messingrohre', 'cabinet', 7, 12),
    ding('wenks_tisch', 'Tisch mit dem Fahrtenbuch', 'desk', 2, 15), ding('wenks_stuhl', 'Wenks Stuhl', 'chair', 2, 16), ding('buechsenregal', 'Regal mit alten Büchsen', 'bookshelf', 1, 17),
    ding('dichtungskiste', 'Kiste mit Filzringen', 'crate', 4, 19), ding('ganglampe', 'Lampe im Rohrgang', 'lamp', 6, 14), ding('ofenrohre', 'Kiste mit Rohrstücken', 'crate', 7, 18),
    # Wintergarten
    ding('laternentisch', 'Tisch mit Laternen', 'table', 44, 5), ding('laternenstange_1', 'Stange mit Lampions, alte Jahrgänge', 'party_laterne', 39, 2), ding('laternenstange_2', 'Stange mit Lampions, neue Jahrgänge', 'party_laterne', 42, 1),
    # Eingang
    ding('halber_mantel', 'Halber Martinsmantel', 'jackenstaender', 34, 17), ding('aushang_stadt', 'Pinnwand mit dem Aushang der Stadt', 'cabinet', 31, 12), ding('werkzeug_stadt', 'Kiste mit Werkzeug für morgen', 'crate', 35, 18),
    # Terrasse
    ding('schneehaufen_1', 'Schneehaufen', 'crate', 40, 11), ding('schneeschaufel', 'Schneehaufen mit Schaufel', 'crate', 43, 19),
]
ORTE_NAME = {'am_christbaum': 'beim Werkzeug der Stadt', 'an_den_karten': 'am Tisch mit den Spielkarten', 'am_kuchen': 'am Kuchen für niemanden'}
ORTE_NEU = [
    ('am_mikrofon_marcy', 'zimmer_marcy', 5.5, 2.5, 'an Marcys Mikrofon'), ('an_der_fragenwand', 'zimmer_marcy', 4.5, 2.5, 'vor den hundert Fragen'), ('am_sessel_marcy', 'zimmer_marcy', 3.5, 5.5, 'an Marcys Sessel'), ('marcy_mitte', 'zimmer_marcy', 5.5, 5.5, 'mitten in Marcys Zimmer'),
    ('an_station_hedda', 'zimmer_hedda', 13.5, 2.5, 'an Heddas Rohrpoststation'), ('an_station_schwestern', 'schwesternzimmer', 24.5, 2.5, 'an der Station im Schwesternzimmer'), ('an_station_kueche', 'teekueche', 25.5, 13.5, 'an der Station in der Teeküche'), ('an_station_winter', 'wintergarten', 45.5, 2.5, 'an der Station im Wintergarten'),
    ('vor_marcys_tuer', 'flur', 5.5, 9.5, 'vor Marcys Tür'), ('am_feldbett', 'flur', 2.5, 9.5, 'an deinem Feldbett'), ('flur_links', 'flur', 8.5, 9.5, 'im Flur vor den Zimmern'),
    ('an_der_weichentafel', 'rohrkeller', 3.5, 13.5, 'an der Weichentafel'), ('an_wenks_tisch', 'rohrkeller', 3.5, 15.5, 'an Wenks Tisch'), ('am_buechsenregal', 'rohrkeller', 2.5, 17.5, 'am Regal mit den Büchsen'), ('rohrgang_mitte', 'rohrkeller', 5.5, 16.5, 'mitten im Rohrgang'), ('an_der_gangtuer', 'rohrkeller', 7.5, 15.5, 'an der Tür zum Keller'), ('an_den_rohren', 'rohrkeller', 5.5, 13.5, 'an den Rohren'),
    ('am_laternentisch', 'wintergarten', 44.5, 6.5, 'am Laternentisch'), ('an_den_laternen', 'wintergarten', 40.5, 2.5, 'unter den Laternen'),
    ('am_mantel', 'eingang', 33.5, 17.5, 'am halben Mantel'), ('am_aushang', 'eingang', 31.5, 13.5, 'am Aushang der Stadt'),
    ('auf_dem_stuhl_1', 'tagesraum', 30.5, 5.5, 'am langen Tisch, links'), ('auf_dem_stuhl_2', 'tagesraum', 35.5, 5.5, 'am langen Tisch, rechts'), ('hinter_dem_tisch', 'tagesraum', 33.5, 3.5, 'hinter dem langen Tisch'), ('neben_dem_klavier', 'tagesraum', 27.5, 5.5, 'neben dem Klavier'),
    ('am_waschbecken', 'schwesternzimmer', 20.5, 3.5, 'am Waschbecken'), ('am_schneehaufen', 'terrasse', 41.5, 11.5, 'am Schneehaufen'),
]
BEKANNTE = [
    ('hedda', 'silvester', 'Hundert Jahre, Station drei', 'am_sessel'), ('marcy', 'silvester', 'Wohnt jetzt nebenan', 'an_der_fragenwand'), ('brenner', 'silvester', 'Die Nachtschwester', 'am_schwestertisch'),
    ('wachsmuth', 'silvester', 'Der Nachtpförtner', 'hinter_der_pforte'), ('habicht', 'silvester', 'War Klavierstimmer', 'am_klavier'), ('nothnagel', 'silvester', 'War Landvermesserin', 'am_fernrohr'), ('wenk', 'silvester', 'War bei der Rohrpost', 'an_der_rohrpost'),
    ('milo', 'hafen', 'Wird bald dreizehn', 'eingang_mitte'), ('marlies', 'detektei', 'Kommt jeden Donnerstag her', 'am_gaestebuch'), ('stolze', 'freibad', 'Stadträtin für Bäder, Parkplätze und Laub', 'am_aushang'), ('walter', 'freibad', 'Bringt die Post', 'am_tor'),
]


def main():
    raeume = [{**r, 'features': BESCHREIBUNG[r['id']][0], 'beschreibung': BESCHREIBUNG[r['id']][1], 'rechteck': {**r['rechteck'], 'x': r['rechteck']['x'] + RECHTS}} for r in RAEUME]
    flur = next(r for r in raeume if r['id'] == 'flur')['rechteck']
    flur['b'] += flur['x'] - 1
    flur['x'] = 1
    tueren = [{**t, 'kacheln': [[x + RECHTS, y] for x, y in t['kacheln']]} for t in TUEREN] + [
        tuer('marcy_tuer', 'Tür mit zwei Namensschildern', 'zimmer_marcy', 'flur', 5, 7, 'breite Tür, frisch gestrichen'),
        tuer('rohrgang_tuer', 'Tür zum Rohrgang', 'keller', 'rohrkeller', 8, 15, 'niedrige Eisentür', quietscht=True),
    ]
    einrichtung = [{**e, 'name': UMBENANNT.get(e['id'], e['name']), 'x': e['x'] + RECHTS} for e in EINRICHTUNG if e['id'] not in WEG] + NEU
    orte = [(i, r, x + RECHTS, y, ORTE_NAME.get(i, n)) for i, r, x, y, n in ORTE] + ORTE_NEU
    figuren = bekannte(BEKANNTE)
    next(f for f in figuren if f['id'] == 'hedda')['age'] = 100
    schreibe_ort(
        'hanghaus_martin', raster=(48, 21), raeume=raeume + NEUE_RAEUME, tueren=tueren, einrichtung=einrichtung, orte=orte, figuren=figuren, start='an_der_haustuer', licht='Nachtbeleuchtung',
        welt={'hinweis': 'Das Haus am Hang am Martinstag, im ersten Schnee.', 'aussen': ['terrasse'], 'kulisse': 'tannenhoehe'},
        setting={'schauplatz': 'Das Haus am Hang am Martinstag', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#090b12', 'floor': '#645443', 'floorAlt': '#58493a', 'wall': '#3f4a52', 'wallTop': '#5a6871', 'trim': '#c79a44',
                        'accent': '#e0803c', 'light': '#ffd6a0', 'danger': '#b4342f', 'text': '#f3ecdf', 'fog': '#111620'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.70, 'nachtLicht': 0.13, 'ratsraum': 'eingang', 'vorlage': 'content/scenarios/ravensmoor.json'}})


if __name__ == '__main__':
    main()
