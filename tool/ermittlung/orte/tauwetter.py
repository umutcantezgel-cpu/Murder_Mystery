#!/usr/bin/env python3
"""Baut den Ort „Tauwetter“ für das letzte Kapitel von „Sendeschluss“.

Oben liegen das Ausschnittbüro Falk und die Detektei, in der Mitte die Straße, unten das
Untersuchungsgefängnis und die Konditorei mit dem Hinterhof.

    python3 tool/ermittlung/orte/tauwetter.py
"""
import json

from detektei import WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/tauwetter'

RAEUME = [
    raum('bureau_falk', 'Ausschnittbüro Falk', 1, 1, 7, 5, 'planks', ['Tresen', 'Umzugskisten', 'Überseekoffer'],
         'Ein Laden, der gerade aufhört, einer zu sein. Die Schubladen stehen offen und sind leer. Nur der Tresen wird noch abgewischt.'),
    raum('schneideraum', 'Schneideraum', 9, 1, 7, 5, 'planks', ['langer Tisch', 'leere Regale', 'Korb mit Schnipseln'],
         'Ein langer Tisch unter einem Fenster zum Hof. Auf dem Holz sieht man dreißig Jahre gerade Schnitte.'),
    raum('detektei_vorn', 'Detektei', 17, 1, 7, 5, 'parquet', ['Empfang', 'Wartebank', 'Briefe auf dem Boden'],
         'Eine Tür mit Milchglas und einem Namen darauf. Dahinter liegt die Post von vier Monaten. Sie liegt sehr geduldig.'),
    raum('detektei_buero', 'Büro der Detektei', 25, 1, 5, 5, 'parquet', ['Schreibtisch', 'Aktenschrank', 'Fenster zur Straße'],
         'Ein Schreibtisch, ein Ofen und ein Fenster, von dem aus man die ganze Straße sieht. Das ist vermutlich der Sinn.'),
    raum('strasse_tau', 'Brückenstraße', 1, 7, 29, 4, 'stone', ['Pfützen', 'Dachrinnen', 'Bank'],
         'Eine schmale Straße im März. Der Schnee ist grau geworden und geht. Aus jeder Dachrinne tropft es, jede in einem anderen Takt.'),
    raum('pforte_haft', 'Pforte', 1, 12, 5, 5, 'stone', ['Pult', 'Wartebank', 'Säcke mit Post'],
         'Ein Pult, eine Bank und vier Säcke mit Briefen. Drei davon sind für dieselbe Person.'),
    raum('besuch_haft', 'Besuchszimmer', 7, 12, 6, 5, 'planks', ['Tisch', 'zwei Stühle', 'Vorhang'],
         'Ein Tisch, zwei Stühle und eine sehr helle Lampe. Vor dem Fenster hängt ein Vorhang, den noch nie jemand gebraucht hat.'),
    raum('zelle_haft', 'Zelle vier', 14, 12, 4, 5, 'stone', ['Pritsche', 'kleiner Tisch', 'Briefe'],
         'Eine Pritsche, ein Tisch und sehr viele Briefe. Sie sind nach Städten sortiert.'),
    raum('konditorei', 'Konditorei', 22, 12, 8, 5, 'checker', ['Theke mit Kuchen', 'runde Tische', 'Fernsehgerät'],
         'Sechs Sorten Kuchen und ein Fernsehgerät, das auf einem Regal thront. Seit dem Winter ist hier mittwochs kein Platz mehr frei.'),
    raum('hinterhof_tau', 'Hinterhof', 22, 18, 8, 4, 'gravel', ['Regentonne', 'Dachrinne', 'Kastanie'],
         'Ein kleiner Hof hinter der Konditorei. Hier tropft es am schönsten. Das sagt jedenfalls Poldi.'),
]

TUEREN = [
    tuer('tuer_falk', 'Ladentür mit Glocke', 'strasse_tau', 'bureau_falk', 4, 6, 'Glastür mit einer kleinen Glocke'),
    tuer('tuer_schneideraum', 'Tür hinter dem Tresen', 'bureau_falk', 'schneideraum', 8, 3, 'schmale Tür mit Vorhang'),
    tuer('tuer_detektei', 'Tür mit Milchglas', 'strasse_tau', 'detektei_vorn', 20, 6, 'Tür mit Milchglas', quietscht=True),
    tuer('tuer_buero_tau', 'Tür zum Büro', 'detektei_vorn', 'detektei_buero', 24, 3, 'Tür mit Milchglas'),
    tuer('tuer_haft', 'Kleine Tür im Gefängnistor', 'strasse_tau', 'pforte_haft', 3, 11, 'schwere Tür mit Klappe', quietscht=True),
    tuer('tuer_besuch_haft', 'Tür zum Besuchszimmer', 'pforte_haft', 'besuch_haft', 6, 14, 'Eichentür'),
    tuer('tuer_zelle_haft', 'Tür von Zelle vier', 'besuch_haft', 'zelle_haft', 13, 14, 'Eisentür', quietscht=True),
    tuer('tuer_konditorei', 'Tür zur Konditorei', 'strasse_tau', 'konditorei', 25, 11, 'Glastür mit beschlagener Scheibe'),
    tuer('tuer_hinterhof', 'Hintertür', 'konditorei', 'hinterhof_tau', 27, 17, 'Holztür'),
]

EINRICHTUNG = [
    # Ausschnittbüro
    ding('tresen_falk', 'Tresen', 'counter', 3, 2), ding('tresen_falk_b', 'Tresen mit Klingel', 'counter', 4, 2),
    ding('schubladen_falk', 'Ausgeräumter Aktenschrank', 'cabinet', 1, 1), ding('schubladen_falk_b', 'Ausgeräumter Aktenschrank', 'cabinet', 6, 1),
    ding('koffer_falk', 'Überseekoffer mit Schild', 'party_truhe', 6, 4), ding('umzugskiste_a', 'Umzugskiste', 'crate', 1, 4), ding('umzugskiste_b', 'Umzugskiste', 'crate', 1, 5),
    ding('sessel_falk', 'Sessel am Fenster', 'armchair', 7, 5), ding('stehlampe_falk', 'Stehlampe', 'lamp', 7, 1),
    # Schneideraum
    ding('linealtisch_falk_a', 'Langer Tisch mit Linealen', 'desk', 11, 3), ding('linealtisch_falk_b', 'Langer Tisch mit Linealen', 'desk', 12, 3), ding('linealtisch_falk_c', 'Langer Tisch mit Linealen', 'desk', 13, 3),
    ding('hocker_falk', 'Hocker', 'chair', 12, 2), ding('scherenbrett_falk', 'Pinnwand mit Haken', 'cabinet', 11, 1), ding('schnipselkorb_falk', 'Korb mit Schnipseln', 'barrel', 15, 5), ding('zeitungen_falk', 'Stapel Zeitungen', 'crate', 9, 5), ding('regal_falk', 'Regal mit Telefonbüchern', 'bookshelf', 14, 1),
    # Detektei
    ding('empfang_tau', 'Empfang', 'desk', 19, 2), ding('wartebank_tau', 'Wartebank', 'party_bank', 22, 5), ding('garderobe_tau', 'Garderobe', 'jackenstaender', 23, 1, darstellung='wardrobe'), ding('palme_tau', 'Vertrocknete Palme', 'plant', 17, 5), ding('uhr_tau', 'Wanduhr', 'clock', 17, 1), ding('vitrine_tau', 'Vitrine mit drei Papierstreifen', 'cabinet', 21, 1),
    ding('schreibtisch_tau', 'Schreibtisch', 'desk', 27, 3), ding('stuhl_tau', 'Stuhl', 'chair', 27, 2), ding('stuhl_tau_gast', 'Stuhl für Gäste', 'chair', 27, 4), ding('aktenschrank_tau', 'Aktenschrank', 'cabinet', 25, 1), ding('dienstbuecher_tau', 'Regal mit Dienstbüchern', 'bookshelf', 28, 1), ding('ofen_tau', 'Ofen', 'fireplace', 29, 5), ding('kaffeetisch_tau', 'Anrichte mit Kaffeekanne', 'cabinet', 25, 5),
    # Straße
    ding('laterne_tau_a', 'Straßenlaterne', 'party_laterne', 9, 7), ding('laterne_tau_b', 'Straßenlaterne', 'party_laterne', 28, 10), ding('bank_tau', 'Bank vor der Detektei', 'party_bank', 22, 7), ding('zeitungen_tau', 'Stapel Zeitungen', 'crate', 12, 7), ding('telefonzelle_tau', 'Telefonzelle', 'cabinet', 16, 7), ding('baum_tau', 'Alte Eibe', 'tree', 8, 10), ding('baum_tau_b', 'Alte Eibe', 'tree', 15, 10),
    ding('pfuetze_tau_a', 'Pfütze', 'puddle', 11, 9), ding('pfuetze_tau_b', 'Pfütze', 'puddle', 23, 9),
    # Gefängnis
    ding('pult_haft', 'Pult', 'desk', 3, 13), ding('schluessel_haft', 'Aktenschrank mit den Schlüsseln', 'cabinet', 1, 12), ding('postsaecke', 'Säcke mit Briefen', 'crate', 1, 14), ding('postsaecke_b', 'Säcke mit Briefen', 'crate', 1, 15), ding('bank_haft', 'Wartebank', 'party_bank', 5, 16), ding('hausordnung_haft', 'Pinnwand mit der Hausordnung', 'bookshelf', 5, 12),
    ding('tisch_haft', 'Tisch', 'table', 10, 14), ding('stuhl_vera', 'Stuhl', 'chair', 10, 13), ding('stuhl_lenz', 'Stuhl', 'chair', 10, 15), ding('lampe_haft', 'Sehr helle Lampe', 'lamp', 7, 12), ding('vorhang_haft', 'Alter Bühnenvorhang', 'wardrobe', 9, 12),
    ding('pritsche_vier', 'Pritsche', 'bed', 17, 12), ding('tisch_vier', 'Tisch mit Briefen', 'table', 15, 12), ding('schuessel_vier', 'Waschschüssel', 'sink', 14, 16),
    # Konditorei
    ding('theke_tau_a', 'Theke mit Kuchen', 'counter', 23, 12), ding('theke_tau_b', 'Theke', 'counter', 24, 12), ding('fernseher_tau', 'Fernsehgerät', 'tv', 29, 12), ding('kuchentisch_a', 'Runder Tisch', 'table', 27, 14), ding('kuchenstuhl_a', 'Stuhl', 'chair', 28, 14), ding('kuchenstuhl_b', 'Stuhl', 'chair', 27, 15), ding('kuchentisch_b', 'Tisch am Fenster', 'table', 23, 15), ding('kuchenstuhl_c', 'Stuhl', 'chair', 22, 15),
    # Hinterhof
    ding('regentonne', 'Regentonne', 'barrel', 23, 18), ding('kastanie_tau', 'Alte Eibe', 'tree', 28, 20), ding('tassenbank', 'Bank mit Tassen', 'party_bank', 25, 18), ding('hofkiste_tau', 'Leere Obstkiste', 'crate', 22, 21),
]

ORTE = [
    ('hinter_dem_tresen_falk', 'bureau_falk', 4.5, 1.5, 'hinter dem Tresen'), ('am_tresen_falk', 'bureau_falk', 3.5, 3.5, 'am Tresen'), ('am_ueberseekoffer', 'bureau_falk', 5.5, 4.5, 'am Überseekoffer'),
    ('am_schneidetisch_falk', 'schneideraum', 12.5, 4.5, 'am langen Tisch'), ('am_schnipselkorb_falk', 'schneideraum', 14.5, 5.5, 'am Korb mit den Schnipseln'),
    ('am_empfang_tau', 'detektei_vorn', 19.5, 3.5, 'am Empfang'), ('vor_der_vitrine', 'detektei_vorn', 21.5, 2.5, 'vor der Vitrine'), ('an_der_wartebank_tau', 'detektei_vorn', 22.5, 4.5, 'an der Wartebank'),
    ('am_schreibtisch_tau', 'detektei_buero', 28.5, 3.5, 'am Schreibtisch'), ('auf_dem_gaestestuhl', 'detektei_buero', 26.5, 4.5, 'vor dem Schreibtisch'), ('vor_den_dienstbuechern', 'detektei_buero', 28.5, 2.5, 'vor den Dienstbüchern'),
    ('vor_dem_gefaengnis_tau', 'strasse_tau', 3.5, 9.5, 'vor dem Gefängnistor'), ('vor_dem_ausschnittbuero', 'strasse_tau', 4.5, 7.5, 'vor dem Ausschnittbüro'), ('strassenmitte_tau', 'strasse_tau', 13.5, 8.5, 'mitten auf der Straße'), ('vor_der_detektei', 'strasse_tau', 20.5, 7.5, 'vor der Detektei'), ('an_der_bank_tau', 'strasse_tau', 22.5, 8.5, 'an der Bank'), ('an_der_telefonzelle', 'strasse_tau', 17.5, 8.5, 'an der Telefonzelle'), ('vor_der_konditorei', 'strasse_tau', 26.5, 9.5, 'vor der Konditorei'),
    ('am_pult_haft', 'pforte_haft', 3.5, 14.5, 'am Pult'), ('hinter_dem_pult_haft', 'pforte_haft', 3.5, 12.5, 'hinter dem Pult'), ('an_den_postsaecken', 'pforte_haft', 2.5, 15.5, 'bei den Säcken mit der Post'),
    ('veras_platz', 'besuch_haft', 11.5, 13.5, 'auf der einen Seite des Tisches'), ('lenz_platz', 'besuch_haft', 11.5, 15.5, 'auf der anderen Seite des Tisches'), ('am_vorhang_haft', 'besuch_haft', 9.5, 13.5, 'am Vorhang'),
    ('in_zelle_vier', 'zelle_haft', 15.5, 14.5, 'in Zelle vier'),
    ('an_der_kuchentheke', 'konditorei', 24.5, 13.5, 'an der Theke'), ('am_kuchentisch', 'konditorei', 26.5, 14.5, 'am runden Tisch'), ('am_fenstertisch_tau', 'konditorei', 24.5, 15.5, 'am Tisch am Fenster'), ('am_fernseher_tau', 'konditorei', 28.5, 12.5, 'vor dem Fernsehgerät'), ('am_stuhl_tau', 'konditorei', 28.5, 15.5, 'hinten am runden Tisch'),
    ('an_der_dachrinne', 'hinterhof_tau', 25.5, 19.5, 'unter der Dachrinne'), ('an_der_kastanie', 'hinterhof_tau', 27.5, 20.5, 'an der Kastanie'),
]

NEUE = [
    person('falk', 'Frau Falk', 'Greta Falk', 68, 'w', 'Ausschnittbüro, noch bis heute Abend', 'hinter_dem_tresen_falk',
           {'haut': '#ead0bd', 'haar': '#d9d6d0', 'kopf': 'cloche', 'statur': 'small', 'schnitt': 'dress'}, '#5B6470', 'Schiefergrau',
           'Sehr feine Schuhe, sehr gerade Haltung. Beantwortet jede Frage, wenn man sie nur stellt.'),
    person('oschmann', 'Frau Oschmann', 'Irmgard Oschmann', 53, 'w', 'Hat an der Pforte Dienst', 'hinter_dem_pult_haft',
           {'haut': '#eac2a6', 'haar': '#77736e', 'kopf': 'cap', 'statur': 'broad', 'schnitt': 'suit'}, '#3E5C4A', 'Dienstgrün',
           'Kennt die Hausordnung auswendig und jede Folge von „Nebel über Dover“ noch besser.'),
    person('karl', 'Karl', 'Karl Kessel', 40, 'm', 'Brunos Bruder. Hat jetzt eine Rolle', 'am_stuhl_tau',
           {'haut': '#e0b999', 'haar': '#6b5a48', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#2F4A6B', 'Postblau',
           'Vierzig, breit und leise. Kauft jeden Morgen Brötchen, auch wenn noch welche da sind.'),
]
ROLLEN = {
    'vera': ('Zelle vier', 'in_zelle_vier'), 'thea': ('Bringt Creme und Trost', 'vor_dem_gefaengnis_tau'), 'marlies': ('Wartet auf nichts Bestimmtes', 'an_der_bank_tau'),
    'hedda': ('Telefoniert', 'an_der_telefonzelle'), 'voss': ('Schreibt', 'am_fenstertisch_tau'), 'bruno': ('Isst Kuchen', 'am_kuchentisch'),
    'enzo': ('Holt noch Sahne', 'an_der_kuchentheke'), 'poldi': ('Hört Dachrinnen zu', 'an_der_dachrinne'),
}


def main():
    belegt = {}
    rechteck = {r['id']: r['rechteck'] for r in RAEUME}

    def drin(q, x, y):
        return q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l']
    for e in EINRICHTUNG:
        if not any(drin(q, e['x'], e['y']) for q in rechteck.values()):
            raise SystemExit(f"{e['id']} steht in keinem Raum")
        if e['blockiert'] and belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    for id_, r, x, y, _ in ORTE:
        if not drin(rechteck[r], x, y) or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch ({belegt.get((int(x), int(y)))})')
    # Kommt man überall hin?
    frei = {(x, y) for q in rechteck.values() for x in range(q['x'], q['x'] + q['b']) for y in range(q['y'], q['y'] + q['l'])} | {tuple(k) for t in TUEREN for k in t['kacheln']}
    frei -= set(belegt)
    weg, offen = {(13, 8)}, [(13, 8)]
    while offen:
        x, y = offen.pop()
        for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if n in frei and n not in weg:
                weg.add(n)
                offen.append(n)
    if fehlt := [o[0] for o in ORTE if (int(o[2]), int(o[3])) not in weg]:
        raise SystemExit(f'Nicht zu erreichen: {fehlt}')

    j = json.loads((WURZEL / 'content/party/sendeschluss/figuren.json').read_text(encoding='utf-8'))
    figuren = list(NEUE)
    for id_, (rolle, platz) in ROLLEN.items():
        f = next(x for x in alle(j) if x['id'] == id_)
        figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                       | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
        if id_ == 'vera':  # Untersuchungshaft: Grau statt Abendkleid.
            figuren[-1] |= {'colorCode': '#7C8288', 'farbname': 'Grau'}
    detektiv = {k: v for k, v in j['detektiv'].items() if k not in ('auftrag', 'tatnacht')} | {'startRoom': 'strasse_tau', 'ermittlungsOrt': 'strassenmitte_tau', 'coordinates': {'x': 13.5, 'y': 8.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, inhalt in {
        'raeume.json': {
            'settingId': 'tauwetter', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 31, 'hoehe': 23},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_tau', 'art': 'elektrisch', 'name': 'Lampen und Laternen', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'tauwetter', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'tauwetter', 'hinweis': 'Eine schmale Straße im März. Es taut.', 'aussen': ['strasse_tau', 'hinterhof_tau'], 'kulisse': 'altstadt'},
        'setting.json': {'settingId': 'tauwetter', 'schauplatz': 'Brückenstraße', 'datum': 'Montag, 6. März 1961', 'darstellung': {
            'palette': {'background': '#0b0f12', 'floor': '#6a6f70', 'floorAlt': '#5e6364', 'wall': '#3d4a4e', 'wallTop': '#647379', 'trim': '#c8bfa2',
                        'accent': '#e0a64a', 'light': '#ffeec4', 'danger': '#b3263a', 'text': '#f3efe2', 'fog': '#19222a'},
            'wetter': 'rain', 'blitze': False, 'tagLicht': 0.78, 'nachtLicht': 0.12, 'ratsraum': 'konditorei', 'vorlage': 'content/scenarios/nachtexpress.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(inhalt, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
