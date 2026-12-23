#!/usr/bin/env python3
"""Baut den Ort „Bahnhof Unterschartental“: Karte und Personen für das Archivkapitel nach dem Nachtexpress.

Vorn liegt der Bahnsteig, dahinter das Haus: Dienstraum, Wartesaal, Güterschuppen, Fundbüro und
Küche. Im Osten liegt die Laderampe zwei. Hinter ihrem Blechtor steckt die alte Seilkammer.

    python3 tool/ermittlung/orte/bahnhof.py
"""
import json

from detektei import AUS_AKTEN, WURZEL, alle, ding, person, raum, tuer

ZIEL = WURZEL / 'content/ermittlung/orte/bahnhof'

RAEUME = [
    raum('fundbuero', 'Fundbüro', 1, 1, 8, 6, 'planks', ['Regale mit Schirmen', 'das Fundbuch', 'ein Schaukelpferd'],
         'Vierzig Schirme, elf einzelne Handschuhe und ein Schaukelpferd. Alles hat einen Zettel, und auf jedem Zettel steht ein Datum.'),
    raum('kueche', 'Bahnhofsküche', 10, 1, 9, 6, 'tiles', ['Herd', 'Durchreiche', 'langer Tisch'],
         'Früher gab es hier Erbsensuppe für ganze Züge. Heute steht noch ein Topf auf dem Herd, und der ist riesig.'),
    raum('seilkammer', 'Seilkammer', 24, 1, 11, 6, 'stone', ['ein mannshohes Rad', 'zwei Seile', 'eine Gondel aus Blech'],
         'Ein Rad, so hoch wie ein Mensch, zwei armdicke Seile und ein Loch in der Nordwand. Dahinter ist nichts als Schnee und Nacht.'),
    raum('dienst', 'Dienstraum', 1, 8, 9, 7, 'linoleum', ['Hebelbank', 'Streckentelefon', 'Bahnhofsuhr'],
         'Acht Hebel, ein Telefon und eine Uhr, nach der sich früher das ganze Tal gerichtet hat. An den Wänden stehen Umzugskisten.'),
    raum('wartesaal', 'Wartesaal', 11, 8, 11, 7, 'planks', ['Eisenofen', 'Wartebänke', 'Streckenplan an der Wand'],
         'Holzbänke, ein bollernder Ofen und ein Streckenplan, der oben sehr gerade aufhört. Es riecht nach nassen Mänteln und Orangen.'),
    raum('schuppen', 'Güterschuppen', 23, 8, 6, 7, 'concrete', ['Waage', 'Stapel leerer Kisten', 'Rolltor'],
         'Eine Waage, groß genug für ein Klavier, und Kisten, in denen schon lange nichts mehr verreist ist.'),
    raum('rampe', 'Laderampe zwei', 30, 8, 5, 7, 'snow', ['Rollenbahn', 'Blechtor ohne Griff', 'Lampe'],
         'Eine Rampe, eine Lampe und eine schiefe Rollenbahn, die an einer Klappe in der Mauer endet. Das Blechtor daneben hat keinen Griff.'),
    raum('bahnsteig', 'Bahnsteig', 1, 16, 34, 5, 'snow', ['Bank unter dem Vordach', 'Anschlagtafel', 'Lautsprecher'],
         'Frischer Schnee, vier Laternen und ein Lautsprecher, aus dem seit Jahren niemand mehr gesprochen hat.'),
]

TUEREN = [
    tuer('fund_tuer', 'Tür zum Fundbüro', 'dienst', 'fundbuero', 4, 7, 'Tür mit Klappe'),
    tuer('kuechen_tuer', 'Schwingtür zur Küche', 'wartesaal', 'kueche', 14, 7, 'Schwingtür', quietscht=True),
    tuer('dienst_tuer', 'Tür zum Dienstraum', 'wartesaal', 'dienst', 10, 11, 'Tür mit der Aufschrift Kein Zutritt'),
    tuer('schuppen_tuer', 'Schiebetür zum Schuppen', 'wartesaal', 'schuppen', 22, 11, 'breite Schiebetür', quietscht=True),
    tuer('rampen_tuer', 'Rolltor zur Laderampe', 'schuppen', 'rampe', 29, 11, 'breites Rolltor'),
    tuer('strom_tuer', 'Tür mit der Aufschrift Strom', 'schuppen', 'seilkammer', 26, 7, 'graue Tür mit Blitz'),
    tuer('blechtor', 'Blechtor ohne Griff', 'rampe', 'seilkammer', 31, 7, 'graues Blechtor'),
    tuer('dienst_bahnsteig', 'Diensttür zum Bahnsteig', 'dienst', 'bahnsteig', 5, 15, 'Tür mit Riegel'),
    tuer('saal_tuer', 'Flügeltür zum Bahnsteig', 'wartesaal', 'bahnsteig', 16, 15, 'hohe Flügeltür'),
    tuer('rampen_gatter', 'Gatter zum Bahnsteig', 'rampe', 'bahnsteig', 32, 15, 'niedriges Gatter'),
]

EINRICHTUNG = [
    # Fundbüro
    ding('schirmregal', 'Regal mit vierzig Schirmen', 'bookshelf', 1, 1),
    ding('handschuhregal', 'Regal mit einzelnen Handschuhen', 'bookshelf', 2, 1),
    ding('hutregal', 'Regal mit vergessenen Hüten', 'bookshelf', 3, 1),
    ding('koffer_fund', 'Schrankkoffer ohne Besitzer', 'luggage', 5, 1),
    ding('ueberseekoffer', 'Überseekoffer mit Aufklebern', 'luggage', 6, 1),
    ding('fundtruhe', 'Truhe mit Kleinkram', 'party_truhe', 8, 1),
    ding('fundtheke', 'Theke mit dem Fundbuch', 'counter', 6, 4),
    ding('fundtheke_2', 'Theke mit der Klingel', 'counter', 7, 4),
    ding('schaukelpferd', 'Schaukelpferd unter einem Tuch', 'crate', 1, 4),
    ding('fundlampe', 'Lampe mit grünem Schirm', 'lamp', 8, 6),
    ding('postsack', 'Sack mit alter Post', 'crate', 1, 6),
    # Küche
    ding('kuechenherd', 'Großer Kohleherd', 'stove', 10, 1),
    ding('spuele', 'Spülstein', 'sink', 11, 1),
    ding('vorrat', 'Regal mit Einmachgläsern', 'bookshelf', 13, 1),
    ding('eisschrank', 'Alter Eisschrank', 'fridge', 15, 1),
    ding('kuechentisch', 'Langer Küchentisch', 'table', 13, 4),
    ding('kuechentisch_2', 'Langer Küchentisch', 'table', 14, 4),
    ding('kuechenstuhl_1', 'Küchenstuhl', 'chair', 12, 4),
    ding('kuechenstuhl_2', 'Küchenstuhl', 'chair', 15, 4),
    ding('kasten', 'Großer Instrumentenkasten', 'luggage', 18, 1),
    ding('kohlen', 'Eimer mit Kohlen', 'crate', 10, 3),
    ding('kuechenlampe', 'Küchenlampe', 'lamp', 18, 6),
    # Seilkammer
    ding('seilrad', 'Seilrad', 'cabinet', 28, 1),
    ding('gondel', 'Gondel aus Blech', 'crate', 29, 3),
    ding('steuerpult', 'Schaltpult mit der Bremse', 'desk', 25, 1),
    ding('seilwerkbank', 'Werkbank mit Ölkanne', 'table', 31, 1),
    ding('frachtregal', 'Regal mit Frachtbüchern', 'bookshelf', 33, 1),
    ding('kabeltrommel', 'Kabeltrommel mit Ersatzseil', 'crate', 24, 5),
    ding('enzos_sessel', 'Sessel mit Flickendecke', 'armchair', 33, 4),
    ding('seillampe', 'Lampe über dem Rad', 'lamp', 34, 2),
    ding('kiste_leer', 'Leere Kisten mit Zettel', 'crate', 34, 6),
    # Dienstraum
    ding('hebelbank', 'Hebelbank mit acht Hebeln', 'counter', 2, 8),
    ding('hebelbank_2', 'Hebelbank mit acht Hebeln', 'counter', 3, 8),
    ding('streckentelefon', 'Tisch mit dem Telefon', 'desk', 6, 8),
    ding('ansage', 'Pult mit dem Mikrofon', 'desk', 8, 8),
    ding('bahnhofsuhr', 'Bahnhofsuhr', 'clock', 1, 9),
    ding('schreibtisch', 'Schreibtisch der Fahrdienstleiterin', 'desk', 3, 12),
    ding('dienststuhl', 'Dienststuhl', 'chair', 4, 12),
    ding('umzug_1', 'Umzugskiste mit Fahrplänen', 'crate', 8, 14),
    ding('umzug_2', 'Umzugskiste mit Tassen', 'crate', 7, 14),
    ding('umzug_3', 'Umzugskiste mit Pokalen', 'crate', 9, 14),
    ding('spind', 'Schrank mit Uniform', 'wardrobe', 1, 14),
    ding('dienstlampe', 'Dienstlampe', 'lamp', 1, 12),
    ding('gummibaum', 'Gummibaum mit Schaffnermütze', 'plant', 9, 8),
    # Wartesaal
    ding('eisenofen', 'Eisenofen', 'fireplace', 11, 8),
    ding('streckenplan', 'Schaukasten mit dem Streckenplan', 'cabinet', 17, 8),
    ding('fahrkarten', 'Schalter für Fahrkarten', 'counter', 19, 8),
    ding('fahrkarten_2', 'Schalter für Fahrkarten', 'counter', 20, 8),
    ding('wartebank_1', 'Wartebank am Ofen', 'sofa', 12, 10),
    ding('wartebank_2', 'Lange Wartebank', 'sofa', 15, 11),
    ding('wartebank_3', 'Lange Wartebank', 'sofa', 16, 11),
    ding('wartetisch', 'Tisch mit Brettspiel', 'table', 19, 12),
    ding('wartestuhl_1', 'Stuhl', 'chair', 18, 12),
    ding('wartestuhl_2', 'Stuhl', 'chair', 20, 12),
    ding('automat', 'Automat mit Schokolade', 'vending', 21, 8),
    ding('saallampe_1', 'Lampe am Schalter', 'lamp', 21, 14),
    ding('saallampe_2', 'Lampe am Ofen', 'lamp', 11, 14),
    ding('christbaum', 'Tannenbaum mit Fahrkarten', 'tree', 13, 14),
    # Güterschuppen
    ding('waage', 'Große Waage', 'table', 25, 9),
    ding('leerkiste_1', 'Stapel leerer Kisten', 'crate', 23, 8),
    ding('leerkiste_2', 'Leere Obstkiste', 'crate', 23, 14),
    ding('leerkiste_3', 'Kiste mit Glocken', 'crate', 24, 14),
    ding('sackkarre', 'Schubkarre für Koffer', 'crate', 27, 14),
    ding('stroh', 'Ballen Packstroh', 'crate', 28, 8),
    ding('frachtpult', 'Stehpult mit den Frachtscheinen', 'desk', 27, 8),
    ding('schuppenlampe', 'Schuppenlampe', 'lamp', 28, 14),
    # Laderampe zwei
    ding('rollenbahn', 'Rollenbahn', 'crate', 32, 8),
    ding('rollenbahn_2', 'Rollenbahn', 'crate', 32, 9),
    ding('rampenlampe', 'Lampe über der Rampe', 'party_laterne', 34, 8),
    ding('streusand', 'Kiste mit Streusand', 'crate', 30, 14),
    ding('prellbock', 'Prellbock', 'crate', 34, 14),
    # Bahnsteig
    ding('laterne_1', 'Bahnsteiglaterne', 'party_laterne', 3, 17),
    ding('laterne_2', 'Bahnsteiglaterne', 'party_laterne', 12, 17),
    ding('laterne_3', 'Bahnsteiglaterne', 'party_laterne', 21, 17),
    ding('laterne_4', 'Bahnsteiglaterne', 'party_laterne', 29, 17),
    ding('bahnsteigbank', 'Bank unter dem Vordach', 'party_bank', 18, 16),
    ding('bahnsteigbank_2', 'Bank unter dem Vordach', 'party_bank', 8, 16),
    ding('anschlag', 'Schaukasten mit dem Fahrplan', 'cabinet', 13, 16),
    ding('gepaeckwagen', 'Gepäckwagen', 'crate', 24, 16),
    ding('briefkasten', 'Gelber Briefkasten', 'cabinet', 10, 16),
    ding('schneeschaufel', 'Ständer mit Geräten für den Schnee', 'cabinet', 26, 16),
]

ORTE = [
    ('am_fundbuch', 'fundbuero', 6.5, 5.5, 'am Fundbuch'),
    ('hinter_der_fundtheke', 'fundbuero', 6.5, 3.5, 'hinter der Theke'),
    ('an_den_schirmen', 'fundbuero', 2.5, 2.5, 'an den Schirmen'),
    ('am_pferd', 'fundbuero', 2.5, 4.5, 'am Schaukelpferd'),
    ('am_herd', 'kueche', 10.5, 2.5, 'am Herd'),
    ('am_kuechentisch', 'kueche', 13.5, 5.5, 'am langen Tisch'),
    ('am_kasten', 'kueche', 17.5, 2.5, 'am Instrumentenkasten'),
    ('kuechenmitte', 'kueche', 16.5, 5.5, 'in der Bahnhofsküche'),
    ('am_rad', 'seilkammer', 27.5, 3.5, 'vor dem großen Rad'),
    ('am_steuerpult', 'seilkammer', 25.5, 2.5, 'am Schaltpult'),
    ('an_der_gondel', 'seilkammer', 30.5, 3.5, 'an der Gondel'),
    ('an_den_frachtbuechern', 'seilkammer', 32.5, 2.5, 'an den Frachtbüchern'),
    ('kammermitte', 'seilkammer', 30.5, 5.5, 'mitten in der Seilkammer'),
    ('am_kammertor', 'seilkammer', 31.5, 6.5, 'hinter dem Blechtor'),
    ('an_der_hebelbank', 'dienst', 2.5, 9.5, 'an der Hebelbank'),
    ('am_telefon', 'dienst', 6.5, 9.5, 'am Telefon'),
    ('am_mikrofon', 'dienst', 8.5, 9.5, 'am Mikrofon'),
    ('am_dienstpult', 'dienst', 3.5, 13.5, 'am Schreibtisch'),
    ('dienstmitte', 'dienst', 6.5, 11.5, 'mitten im Dienstraum'),
    ('am_ofen', 'wartesaal', 12.5, 9.5, 'am Eisenofen'),
    ('am_streckenplan', 'wartesaal', 17.5, 9.5, 'am Streckenplan'),
    ('am_schalter', 'wartesaal', 19.5, 9.5, 'am Schalter'),
    ('auf_der_bank', 'wartesaal', 14.5, 12.5, 'an der langen Bank'),
    ('saalmitte', 'wartesaal', 17.5, 13.5, 'mitten im Wartesaal'),
    ('am_brettspiel', 'wartesaal', 19.5, 13.5, 'am Brettspiel'),
    ('am_christbaum', 'wartesaal', 14.5, 13.5, 'am Tannenbaum'),
    ('an_der_waage', 'schuppen', 25.5, 10.5, 'an der Waage'),
    ('am_frachtpult', 'schuppen', 27.5, 9.5, 'am Frachtpult'),
    ('am_rolltor', 'schuppen', 28.5, 11.5, 'am Rolltor'),
    ('schuppenmitte', 'schuppen', 26.5, 12.5, 'mitten im Güterschuppen'),
    ('an_der_rollenbahn', 'rampe', 32.5, 10.5, 'an der Rollenbahn'),
    ('am_blechtor', 'rampe', 31.5, 8.5, 'vor dem Blechtor'),
    ('rampenmitte', 'rampe', 31.5, 12.5, 'auf der Laderampe zwei'),
    ('am_gleis', 'bahnsteig', 16.5, 19.5, 'am Gleis'),
    ('unter_dem_vordach', 'bahnsteig', 16.5, 17.5, 'unter dem Vordach'),
    ('am_fahrplan', 'bahnsteig', 13.5, 17.5, 'am Fahrplan'),
    ('am_bahnsteigende', 'bahnsteig', 33.5, 18.5, 'am Ende des Bahnsteigs'),
    ('am_bahnsteiganfang', 'bahnsteig', 2.5, 19.5, 'am Anfang des Bahnsteigs'),
]

NEUE = [
    person('achleitner', 'Frau Achleitner', 'Resi Achleitner', 58, 'w', 'Die Fahrdienstleiterin', 'dienstmitte',
           {'haut': '#eac3a6', 'haar': '#8a4a2f', 'kopf': 'cap', 'statur': 'normal', 'schnitt': 'suit'}, '#8C2F39', 'Mützenrot',
           'Leitet den Bahnhof seit fünfunddreißig Jahren. In all der Zeit ist kein Zug ihretwegen zu spät gekommen.'),
    person('enzo', 'Enzo', 'Enzo Rinaldi', 89, 'm', 'Der Mann am Ofen', 'am_ofen',
           {'haut': '#cf9a6c', 'haar': '#ece8e1', 'kopf': 'none', 'statur': 'slim', 'schnitt': 'suit'}, '#2F6DA3', 'Arbeitsblau',
           'Sitzt jeden Donnerstag hier und wartet. Worauf, hat ihn noch keiner gefragt.'),
    person('zirngibl', 'Herr Zirngibl', 'Alois Zirngibl', 47, 'm', 'Der Fahrgast mit dem großen Kasten', 'auf_der_bank',
           {'haut': '#f0cfb4', 'haar': '#c08a4a', 'kopf': 'none', 'statur': 'broad', 'schnitt': 'suit'}, '#5E7F4E', 'Moosgrün',
           'Reist mit einem Kontrabass, spielt ihn aber nicht. Darauf legt er großen Wert.'),
]
ROLLEN = {'marlies': ('Die Stimme am Telefon', 'am_mikrofon'), 'fatma': ('Papier und Schnitt', 'saalmitte'), 'can': ('Friert mit Begeisterung', 'unter_dem_vordach'), 'merle': ('Alte Akten', 'am_streckenplan')}


def main():
    belegt = {}
    for e in EINRICHTUNG:
        if e['blockiert'] and belegt.setdefault((e['x'], e['y']), e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[(e['x'], e['y'])]} stehen aufeinander")
    rechteck = {r['id']: r['rechteck'] for r in RAEUME}
    for id_, r, x, y, _ in ORTE:
        q = rechteck[r]
        if not (q['x'] <= x < q['x'] + q['b'] and q['y'] <= y < q['y'] + q['l']) or (int(x), int(y)) in belegt:
            raise SystemExit(f'Ort {id_} liegt falsch')

    detektei = json.loads((ZIEL.parent / 'detektei/figuren.json').read_text(encoding='utf-8'))
    figuren = list(NEUE)
    marlies = next(f for f in detektei['figuren'] if f['id'] == 'marlies')
    figuren.append(marlies | {'roleTitle': ROLLEN['marlies'][0], 'ermittlungsOrt': ROLLEN['marlies'][1]})
    for akte, id_, _, _ in AUS_AKTEN:
        if id_ in ROLLEN:
            j = json.loads((WURZEL / f'content/party/{akte}/figuren.json').read_text(encoding='utf-8'))
            f = next(x for x in alle(j) if x['id'] == id_)
            rolle, platz = ROLLEN[id_]
            figuren.append({k: f[k] for k in ('id', 'name', 'vollerName', 'aussprache', 'age', 'geschlecht', 'colorCode', 'farbname', 'look') if k in f}
                           | {'roleTitle': rolle, 'isPotentialKiller': False, 'ermittlungsOrt': platz})
    detektiv = detektei['detektiv'] | {'startRoom': 'bahnsteig', 'ermittlungsOrt': 'unter_dem_vordach', 'coordinates': {'x': 16.5, 'y': 17.5}}

    ZIEL.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': 'bahnhof', 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': 36, 'hoehe': 22},
            'rooms': RAEUME, 'tueren': TUEREN, 'einrichtung': EINRICHTUNG,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in ORTE],
            'lichtquellen': [{'id': 'licht_bahnhof', 'art': 'elektrisch', 'name': 'Lampen im ganzen Bahnhof', 'raeume': [r['id'] for r in RAEUME], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in TUEREN], 'geschlossen': []},
        },
        'figuren.json': {'settingId': 'bahnhof', 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': 'bahnhof', 'hinweis': 'Kleiner Bahnhof unter der Tannenhöhe.', 'aussen': ['rampe', 'bahnsteig'], 'kulisse': 'bergbahnhof'},
        'setting.json': {'settingId': 'bahnhof', 'schauplatz': 'Bahnhof Unterschartental im Schnee', 'datum': 'heute', 'darstellung': {
            'palette': {'background': '#070a11', 'floor': '#6a4d36', 'floorAlt': '#5c422e', 'wall': '#2c3f3a', 'wallTop': '#48605a', 'trim': '#b3915a',
                        'accent': '#d8a24a', 'light': '#ffd9a0', 'danger': '#b3263a', 'text': '#f3ecdf', 'fog': '#121a26'},
            'wetter': 'snow', 'blitze': False, 'tagLicht': 0.74, 'nachtLicht': 0.12, 'ratsraum': 'wartesaal', 'vorlage': 'content/scenarios/ravensmoor.json'}},
    }.items():
        (ZIEL / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(RAEUME)} Räume, {len(EINRICHTUNG)} Möbel, {len(ORTE)} Orte, {len(figuren)} Personen')


if __name__ == '__main__':
    main()
