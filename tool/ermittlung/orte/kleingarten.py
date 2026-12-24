#!/usr/bin/env python3
"""Schauplatz „Kleingarten im Mai“ für das zweite Buch der großen Geschichte.

Derselbe Grundriss wie im Sommer (content/party/abendfrieden), nur zehn Kacheln weiter unten: Oben, hinter dem
Geräteschuppen, liegt jetzt zum ersten Mal Parzelle dreizehn. Ein schmaler Weg führt am Schuppen vorbei dorthin.

    python3 tool/ermittlung/orte/kleingarten.py
"""
import json

from detektei import WURZEL, ding, raum, tuer

SOMMER = WURZEL / 'content/party/abendfrieden'
ZIEL = WURZEL / 'content/ermittlung/orte/kleingarten'
RUNTER = 10

# Kennung -> Merkmale und Beschreibung im Mai
RAEUME = {
    'vereinsheim': (['Pokalschrank', 'Schreibtisch am Fenster', 'Telefon neben der Kaffeemaschine'], 'Es riecht nach Kaffee und Bohnerwachs. An der Wand hängt die Satzung. Jemand hat einen neuen Paragrafen darunter geklebt.'),
    'waschhaus': (['Zwei Waschbecken', 'Eine Dusche mit Namensschild', 'Kernseife an einer Schnur'], 'Seit März läuft das Wasser wieder. Die Seife ist neu, die Schnur ist es nicht.'),
    'schuppen': (['Regal für Zwerge', 'Werkzeugschrank', 'Kiste mit der Aufschrift „Belege“'], 'Alles hat seinen Haken, und jeder Haken hat einen Namen. Nur die Haken für die Spaten sind heute leer.'),
    'torplatz': (['Eisernes Vereinstor', 'Briefkästen', 'Ein altes Auto'], 'Vierzehn Briefkästen in einer Reihe. Am Tor hängt ein Schild: „Samstag Arbeitseinsatz. Sonntag Heinz.“'),
    'hauptweg': (['Schaukasten', 'Laternen', 'Frisch geharkter Kies'], 'Der Kies ist geharkt, so gerade wie mit dem Lineal. Zwei Spuren führen quer darüber. Eine davon ist sehr klein.'),
    'rosengarten': (['Rosen mit dicken Knospen', 'Ein blühender Birnbaum', 'Rosenbank'], 'Die Rosen haben Knospen, und jede hat einen Namen. Zwischen den Beeten wachsen Erdbeeren in einer schnurgeraden Reihe.'),
    'festwiese': (['Kasimir auf seinem Sockel', 'Tisch mit Suppentöpfen', 'Lichterketten'], 'Das Gras ist zum ersten Mal gemäht. Mittendrin steht ein Zwerg mit roter Mütze und sieht zu.'),
    'gewaechshaus': (['Kleine Tomaten', 'Pflanztisch', 'Halms Korbsessel'], 'Hier warten alle Tomaten auf die kalte Sophie. Vorher darf keine hinaus, da ist man streng.'),
    'nebenweg': (['Laternen', 'Niedrige Gartentore', 'Walters Klappstuhl'], 'Aus jedem Garten riecht es anders. Man könnte hier mit geschlossenen Augen gehen und wüsste immer, wo man ist.'),
    'heckengarten': (['Eine Hecke wie mit dem Lineal', 'Ein alter gelber Briefkasten', 'Gartentisch'], 'Die Hecke ist überall gleich hoch. In der Mitte ist eine Stelle, die Walter umschneidet. Dort brütet ein Rotkehlchen.'),
    'kraeutergarten': (['Kräuterbeete', 'Lehmofen', 'Regal mit Einmachgläsern'], 'Minze, Thymian, Koriander. Der Lehmofen ist warm. Er ist eigentlich immer warm.'),
    'liegewiese': (['Ein blaues Becken', 'Ein leerer Liegestuhl'], 'Juttas Garten. Der Liegestuhl steht gerade, das Wasser ist sauber. Jemand gießt hier, und es steht nicht dabei, wer.'),
    'laube': (['Schmales Bett', 'Kleiderschrank', 'Eine dichte Tür'], 'An der Tür hängt eine Hausnummer: vier. Auf dem Tisch steht ein Kasten mit Angelfliegen, nach Farben sortiert.'),
    'teichgarten': (['Ein neuer Teich', 'Bienenkästen', 'Hängematte'], 'Wo im Winter eine Grube war, ist jetzt Wasser. Es ist noch niemand darin. Am Rand steht ein Schild: „Reserviert.“'),
}
NEUE_RAEUME = [
    raum('parzelle13', 'Parzelle dreizehn', 13, 2, 16, 9, 'grass', ['Brennnesseln', 'Flieder', 'Bänkchen'],
         'Links stehen Brennnesseln, so hoch wie du. Rechts auch, aber da sieht man schon Erde. In der Mitte ist ein Bänkchen, und hinten blüht ein Flieder, den niemand gegossen hat.'),
    raum('gartenweg13', 'Weg am Schuppen vorbei', 22, 12, 1, 5, 'gravel', ['Trittsteine'],
         'Ein Weg, so breit wie ein Mensch mit einem Eimer. Kommt einem hier jemand entgegen, muss einer von beiden sehr freundlich sein.'),
]

WEG = {f'lampion_{i}' for i in range(1, 5)} | {f'festtafel_{i}' for i in range(1, 4)} | {f'gurkenreihe_{i}' for i in range(1, 5)} | {
    'buffettisch', 'buffettisch_2', 'klappstuhl_neu', 'festbank', 'messgeraet', 'blaue_plane', 'zwergenplatz', 'teichbeet_1', 'teichbeet_2', 'imkerstuhl', 'suppentopf', 'stuhlstapel', 'birnbaum'}
VERSETZT = {'belegkiste': (20, 12), 'schuppenlampe': (20, 16)}
UMBENANNT = {'belegkiste': 'Kiste mit der Aufschrift „Belege“', 'kleiderschrank': 'Rüdigers Kleiderschrank', 'dusche': 'Dusche mit Namensschild', 'laubenplatte': 'Rüdigers Kochplatte', 'pflanztisch': 'Pflanztisch voller Töpfchen'}
# Hier zählen die Kacheln schon von oben, also mit Parzelle dreizehn.
NEU = [
    ding('kasimir_sockel', 'Kasimir auf seinem Sockel', 'statue', 14, 23),
    ding('imbisstisch', 'Imbiss von Hannes', 'table', 17, 23), ding('imbisstopf', 'Kochplatte mit Suppentöpfen', 'party_herd', 18, 23), ding('imbissbank', 'Bank am Imbiss', 'party_bank', 17, 25),
    *[ding(f'lichterkette_{i}', 'Mast mit Lichterkette', 'party_laterne', x, y) for i, (x, y) in enumerate([(10, 21), (19, 21), (10, 26), (19, 26)], 1)],
    ding('birnbaum', 'Blühender Birnbaum', 'tree', 6, 23), ding('erdbeerreihe', 'Reihe mit Erdbeeren', 'party_beet', 8, 24),
    ding('heimtelefon', 'Tisch mit dem Telefon', 'table', 7, 12),
    *[ding(f'becken_{x}_{y}', 'Löschwasserteich', 'puddle', x, y, False) for x in (17, 18) for y in (33, 34)],
    ding('teich', 'Rüdigers neuer Gartenteich', 'crate', 27, 35), ding('teichschild', 'Schild am Teich', 'crate', 25, 36),
    # Parzelle dreizehn
    ding('flieder', 'Flieder', 'bush', 26, 3), ding('flieder_2', 'Flieder', 'bush', 27, 3), ding('baenkchen', 'Frisch gestrichenes Bänkchen', 'party_bank', 21, 6),
    ding('kirsche', 'Blühender Kirschbaum', 'tree', 19, 3), ding('pumpe', 'Gusseiserne Pumpe', 'barrel', 28, 8), ding('kompost', 'Kompostkiste', 'crate', 13, 10),
    *[ding(f'beet13_{i}', 'Umgegrabenes Beet', 'party_beet', x, y) for i, (x, y) in enumerate([(24, 7), (25, 7), (24, 9), (25, 9)], 1)],
    *[ding(f'nessel_{i}', 'Brennnesseln', 'bush', x, y) for i, (x, y) in enumerate([
        (13, 2), (14, 2), (15, 2), (16, 2), (17, 2), (13, 3), (14, 3), (16, 3), (13, 4), (14, 4), (16, 4), (13, 5), (17, 5), (13, 6), (14, 6), (16, 6), (17, 6), (13, 7), (14, 7), (16, 8), (13, 8), (14, 8), (17, 8), (14, 10), (15, 10), (16, 10),
        (22, 2), (23, 2), (28, 2), (28, 3), (28, 5)], 1)],
]
ORTE_WEG = {'am_messgeraet', 'am_klappstuhl', 'am_buffettisch', 'bei_den_gurken', 'am_teichbeet', 'an_der_festtafel', 'am_suppentopf'}
ORTE_NAME = {'an_der_plane': 'am Löschwasserteich', 'am_zwergenregal': 'am Zwergenregal'}
ORTE_NEU = [
    ('hinter_dem_imbiss', 'festwiese', 17.5, 22.5, 'hinter dem Imbiss'), ('an_der_bank_imbiss', 'festwiese', 16.5, 24.5, 'an der Bank vor dem Imbiss'), ('bei_kasimir', 'festwiese', 13.5, 24.5, 'bei Kasimir'),
    ('am_heimtelefon', 'vereinsheim', 7.5, 13.5, 'am Telefon'), ('am_heimsofa', 'vereinsheim', 3.5, 15.5, 'am Sofa'), ('am_ordnerregal', 'vereinsheim', 3.5, 13.5, 'am Ordnerregal'),
    ('an_den_erdbeeren', 'rosengarten', 8.5, 23.5, 'an den Erdbeeren'), ('am_teich', 'teichgarten', 26.5, 36.5, 'am Teich'), ('auf_dem_gartenweg', 'gartenweg13', 22.5, 14.5, 'auf dem Weg am Schuppen'),
    ('am_bank_13', 'parzelle13', 21.5, 7.5, 'am Bänkchen'), ('am_flieder', 'parzelle13', 25.5, 4.5, 'am Flieder'), ('am_beet_13', 'parzelle13', 23.5, 8.5, 'am Beet'), ('am_gartentor_13', 'parzelle13', 22.5, 9.5, 'am Gartentor'),
    ('an_den_nesseln', 'parzelle13', 18.5, 7.5, 'an den Brennnesseln'), ('in_den_nesseln', 'parzelle13', 15.5, 5.5, 'mitten in den Brennnesseln'), ('an_der_pumpe', 'parzelle13', 27.5, 8.5, 'an der Pumpe'), ('am_kompost', 'parzelle13', 13.5, 9.5, 'am Kompost'),
    ('unter_der_kirsche', 'parzelle13', 19.5, 4.5, 'unter dem Kirschbaum'),
]
# Kennung -> Rolle, Platz
LEUTE = {
    'swantje': ('Vorsitzende, nicht mehr vorläufig', 'am_schaukasten'), 'hannes': ('Der Koch mit dem Imbiss', 'hinter_dem_imbiss'), 'ruediger': ('Der Platzwart', 'am_teich'), 'gisela': ('Die Rosenkönigin', 'auf_der_rosenbank'),
    'hilde': ('Das älteste Mitglied', 'auf_der_wegbank'), 'tarek': ('Der Imker', 'an_den_bienenkaesten'), 'walter': ('Briefträger, wieder im Dienst', 'an_den_briefkaesten'),
}


def main():
    r = json.loads((SOMMER / 'raeume.json').read_text(encoding='utf-8'))
    r['settingId'] = ZIEL.name
    r['raster'] = {'breite': r['raster']['breite'], 'hoehe': r['raster']['hoehe'] + RUNTER}
    for x in r['rooms']:
        x['features'], x['beschreibung'] = RAEUME[x['id']]
        x['rechteck']['y'] += RUNTER
        if x['id'] == 'schuppen':
            # Rechts am Schuppen vorbei geht es zu Parzelle dreizehn.
            x['rechteck']['b'], x['widthMeters'] = 4, 4
    r['rooms'] += NEUE_RAEUME
    for t in r['tueren']:
        t['kacheln'] = [[x, y + RUNTER] for x, y in t['kacheln']]
    r['tueren'] += [
        tuer('gartenweg_luecke', 'Lücke in der Hecke', 'gartenweg13', 'hauptweg', 22, 17, 'schmale Lücke in der Hecke'),
        tuer('tor_13', 'Gartentor Nummer dreizehn', 'parzelle13', 'gartenweg13', 22, 11, 'schiefes Gartentor', quietscht=True),
    ]
    r['einrichtung'] = [{**e, 'name': UMBENANNT.get(e['id'], e['name']), 'x': VERSETZT.get(e['id'], (e['x'],))[0], 'y': VERSETZT[e['id']][1] if e['id'] in VERSETZT else e['y'] + RUNTER} for e in r['einrichtung'] if e['id'] not in WEG] + NEU
    r['orte'] = [{**o, 'y': o['y'] + RUNTER, 'name': ORTE_NAME.get(o['id'], o['name']), 'x': 20.5 if o['id'] == 'an_der_belegkiste' else o['x']} for o in r['orte'] if o['id'] not in ORTE_WEG] + [
        {'id': i, 'raum': z, 'x': x, 'y': y, 'name': n} for i, z, x, y, n in ORTE_NEU]
    r['lichtquellen'] = [{**r['lichtquellen'][0], 'name': 'Laternen und Lichterketten in der ganzen Anlage', 'an': [['00:00', '23:59:59']]}]
    r['geraeusch']['nachbarn'] += [['gartenweg13', 'hauptweg'], ['gartenweg13', 'parzelle13']]
    pruefe(r)

    f = json.loads((SOMMER / 'figuren.json').read_text(encoding='utf-8'))
    behalten = ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look')
    leute = {x['id']: {k: x[k] for k in behalten if k in x} for x in f['figuren']}
    figuren = [{**leute[i], 'roleTitle': rolle, 'ermittlungsOrt': platz, 'isPotentialKiller': False} for i, (rolle, platz) in LEUTE.items()]
    haus = json.loads((ZIEL.parent / 'haus/figuren.json').read_text(encoding='utf-8'))
    figuren.append({**next(x for x in haus['figuren'] if x['id'] == 'milo'), 'roleTitle': 'Zwölf Jahre alt, mit gelber Schaufel', 'ermittlungsOrt': 'am_vereinstor'})
    detektiv = {**f['detektiv'], 'startRoom': 'torplatz', 'ermittlungsOrt': 'am_vereinstor', 'coordinates': {'x': 26.5, 'y': 14.5}}
    s = json.loads((SOMMER / 'setting.json').read_text(encoding='utf-8'))['darstellung']
    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': r,
        'figuren.json': {'settingId': ZIEL.name, 'detektiv': detektiv, 'figuren': figuren},
        'setting.json': {'settingId': ZIEL.name, 'schauplatz': 'Kleingartenanlage Abendfrieden im Mai', 'datum': 'heute', 'darstellung': {**s, 'wetter': 'none', 'blitze': False, 'tagLicht': 0.96, 'nachtLicht': 0.12, 'ratsraum': 'festwiese'}},
        'welt.json': {'format': 'welt/1', 'akte': ZIEL.name, 'hinweis': 'Die Kleingartenanlage im Mai, samt Parzelle dreizehn.', 'aussen': [x['id'] for x in r['rooms'] if x['boden'] in ('grass', 'gravel')], 'kulisse': 'kleingarten'},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(ZIEL.name, 'geschrieben,', len(r['einrichtung']), 'Dinge')


def pruefe(r):
    """Nichts steht aufeinander, jeder Ort liegt frei in seinem Raum, und man kommt überall hin."""
    felder = {(x, y): z['id'] for z in r['rooms'] for x in range(z['rechteck']['x'], z['rechteck']['x'] + z['rechteck']['b']) for y in range(z['rechteck']['y'], z['rechteck']['y'] + z['rechteck']['l'])}
    belegt = {}
    for e in r['einrichtung']:
        k = (e['x'], e['y'])
        if k in belegt or k not in felder:
            raise SystemExit(f"{e['id']} steht auf {belegt.get(k, 'der Mauer')}")
        belegt[k] = e['id']
    fest = {(e['x'], e['y']) for e in r['einrichtung'] if e['blockiert']}
    frei = {k for k in felder if k not in fest} | {tuple(k) for t in r['tueren'] for k in t['kacheln']}
    erreicht, rand = {(26, 13)}, [(26, 13)]
    while rand:
        x, y = rand.pop()
        for k in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if k in frei and k not in erreicht:
                erreicht.add(k)
                rand.append(k)
    for o in r['orte']:
        k = (int(o['x']), int(o['y']))
        if felder.get(k) != o['raum'] or k not in erreicht:
            raise SystemExit(f"Ort {o['id']} liegt falsch")
    for e in r['einrichtung']:
        if not any((e['x'] + dx, e['y'] + dy) in erreicht for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))) and not e['id'].startswith(('nessel', 'hecke')):
            raise SystemExit(f"An {e['id']} kommt niemand heran")
    if frei - erreicht:
        print('Hier kommt niemand hin:', sorted(frei - erreicht))


if __name__ == '__main__':
    main()
