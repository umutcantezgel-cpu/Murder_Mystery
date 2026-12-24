"""Was jede neue Karte braucht: nachsehen, ob man überall hinkommt, und die vier Dateien schreiben."""
import json

from detektei import WURZEL, alle

ORTE = WURZEL / 'content/ermittlung/orte'


def pruefe(raeume, tueren, einrichtung, orte, start):
    """Kein Möbel in einer Wand oder auf einem anderen, jeder Ort frei und von [start] zu Fuß erreichbar."""
    felder = {}
    for r in raeume:
        q = r['rechteck']
        for x in range(q['x'], q['x'] + q['b']):
            for y in range(q['y'], q['y'] + q['l']):
                if (x, y) in felder:
                    raise SystemExit(f"{r['id']} und {felder[x, y]} liegen übereinander")
                felder[x, y] = r['id']
    belegt = {}
    for e in einrichtung:
        platz = (e['x'], e['y'])
        if platz not in felder:
            raise SystemExit(f"{e['id']} steht in der Wand")
        if e['blockiert'] and belegt.setdefault(platz, e['id']) != e['id']:
            raise SystemExit(f"{e['id']} und {belegt[platz]} stehen aufeinander")
    tuerfelder = {tuple(k) for t in tueren for k in t['kacheln']}
    if falsch := tuerfelder & set(felder):
        raise SystemExit(f'Türen liegen nicht in der Wand: {falsch}')
    for t in tueren:
        for x, y in t['kacheln']:
            neben = {felder.get(p) for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))}
            if not {t['von'], t['nach']} <= neben:
                raise SystemExit(f"{t['id']} verbindet nicht {t['von']} und {t['nach']}, sondern {neben - {None}}")
    frei = (set(felder) - set(belegt)) | tuerfelder
    erreicht, offen = set(), [start]
    while offen:
        x, y = offen.pop()
        if (x, y) in frei and (x, y) not in erreicht:
            erreicht.add((x, y))
            offen += [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
    for id_, r, x, y, _ in orte:
        if felder.get((int(x), int(y))) != r or (int(x), int(y)) not in erreicht:
            raise SystemExit(f'Ort {id_} liegt falsch ({belegt.get((int(x), int(y)))})')
    for e in einrichtung:
        if not any((e['x'] + dx, e['y'] + dy) in erreicht for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            raise SystemExit(f"An {e['id']} kommt niemand heran")
    if len({o[0] for o in orte}) != len(orte) or len({e['id'] for e in einrichtung}) != len(einrichtung):
        raise SystemExit('Eine Kennung kommt zweimal vor')
    if rest := frei - erreicht:
        raise SystemExit(f'Nicht erreichbar: {sorted(rest)}')


def bekannte(liste):
    """Leute von anderen Karten, so wie sie dort aussehen: (Kennung, Karte, Rolle, Platz)."""
    figuren = []
    for id_, ort, rolle, platz in liste:
        j = json.loads((ORTE / ort / 'figuren.json').read_text(encoding='utf-8'))
        f = next(f for f in alle(j) if f['id'] == id_ and 'look' in f)
        # Der Satz über die Person gehört zu ihrer alten Karte und bleibt dort.
        figuren.append({k: v for k, v in f.items() if k != 'motiveAndConflict'} | {'roleTitle': rolle, 'ermittlungsOrt': platz})
    return figuren


def schreibe_ort(id_, *, raster, raeume, tueren, einrichtung, orte, figuren, start, welt, setting, licht):
    """[start] ist die Kennung des Orts, an dem der Detektiv beginnt."""
    plaetze = [f['ermittlungsOrt'] for f in figuren]
    if len(set(plaetze)) != len(plaetze) or set(plaetze) - {o[0] for o in orte}:
        raise SystemExit('Zwei Personen auf einem Platz oder Platz unbekannt')
    beginn = next(o for o in orte if o[0] == start)
    pruefe(raeume, tueren, einrichtung, orte, (int(beginn[2]), int(beginn[3])))
    detektiv = json.loads((ORTE / 'detektei/figuren.json').read_text(encoding='utf-8'))['detektiv']
    detektiv |= {'startRoom': beginn[1], 'ermittlungsOrt': start, 'coordinates': {'x': beginn[2], 'y': beginn[3]}}
    ziel = ORTE / id_
    ziel.mkdir(parents=True, exist_ok=True)
    for name, j in {
        'raeume.json': {
            'settingId': id_, 'massstab': '1 Kachel = 1 Meter; x nach Osten, y nach Süden.', 'raster': {'breite': raster[0], 'hoehe': raster[1]},
            'rooms': raeume, 'tueren': tueren, 'einrichtung': einrichtung,
            'orte': [{'id': i, 'raum': r, 'x': x, 'y': y, 'name': n} for i, r, x, y, n in orte],
            'lichtquellen': [{'id': f'licht_{id_}', 'art': 'elektrisch', 'name': licht, 'raeume': [r['id'] for r in raeume], 'an': [['00:00', '23:59:59']]}],
            'luftzug': [],
            'geraeusch': {'regel': 'Durch offene Türen hört man sich.', 'nachbarn': [[t['von'], t['nach']] for t in tueren], 'geschlossen': []},
        },
        'figuren.json': {'settingId': id_, 'detektiv': detektiv, 'figuren': figuren},
        'welt.json': {'format': 'welt/1', 'akte': id_, **welt},
        'setting.json': {'settingId': id_, **setting},
    }.items():
        (ziel / name).write_text(json.dumps(j, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print(f'{len(raeume)} Räume, {len(einrichtung)} Möbel, {len(orte)} Orte, {len(figuren)} Personen')
