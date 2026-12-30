#!/usr/bin/env python3
"""Zeichnet die Küsten für die Karte der Elstern: content/elstern/karte.json.

Quelle sind die gemeinfreien Landflächen von Natural Earth in der Fassung des npm-Pakets world-atlas.
Muss nur laufen, wenn sich Ausschnitt oder Feinheit ändern:

    npm pack world-atlas@2.0.2 && tar xzf world-atlas-2.0.2.tgz
    python3 tool/elstern/karte.py package/land-50m.json
"""
import json
import math
import sys
from pathlib import Path

ZIEL = Path(__file__).resolve().parents[2] / 'content/elstern/karte.json'

# Schnittkegel nach Lambert, wie auf alten Eisenbahnkarten: Winkel stimmen, der Norden wird nicht breit gezogen.
_P1, _P2, _P0, _L0 = (math.radians(x) for x in (41, 58, 49, 11))
_N = math.log(math.cos(_P1) / math.cos(_P2)) / math.log(math.tan(math.pi / 4 + _P2 / 2) / math.tan(math.pi / 4 + _P1 / 2))
_F = math.cos(_P1) * math.tan(math.pi / 4 + _P1 / 2) ** _N / _N


def _roh(lon, lat):
    r = lambda p: _F / math.tan(math.pi / 4 + p / 2) ** _N
    t = _N * (math.radians(lon) - _L0)
    return r(math.radians(lat)) * math.sin(t), r(_P0) - r(math.radians(lat)) * math.cos(t)


# Breite und Höhe der Karte in Einheiten. Tausend Einheiten sind gut dreitausend Kilometer.
BREITE, HOEHE = 1000, 880
_LINKS, _OBEN = -0.283, 0.247
KM = 6371 * 0.545 / BREITE
_MASS = BREITE / 0.545


def ort(lon, lat):
    x, y = _roh(lon, lat)
    return (x - _LINKS) * _MASS, (_OBEN - y) * _MASS


def _schneide(ring, innen, schnitt):
    aus = []
    for i, b in enumerate(ring):
        a = ring[i - 1]
        if innen(b):
            if not innen(a):
                aus.append(schnitt(a, b))
            aus.append(b)
        elif innen(a):
            aus.append(schnitt(a, b))
    return aus


def _rahmen(ring, x0, y0, x1, y1):
    bei_x = lambda x: lambda a, b: (x, a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]))
    bei_y = lambda y: lambda a, b: (a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]), y)
    for innen, schnitt in ((lambda p: p[0] >= x0, bei_x(x0)), (lambda p: p[0] <= x1, bei_x(x1)), (lambda p: p[1] >= y0, bei_y(y0)), (lambda p: p[1] <= y1, bei_y(y1))):
        ring = _schneide(ring, innen, schnitt)
        if not ring:
            break
    return ring


def _duenn(p, eps):
    """Douglas und Peucker, ohne Selbstaufruf."""
    if len(p) < 4:
        return p
    halten, stapel = {0, len(p) - 1}, [(0, len(p) - 1)]
    while stapel:
        a, b = stapel.pop()
        (ax, ay), (bx, by) = p[a], p[b]
        l = math.hypot(bx - ax, by - ay) or 1e-9
        weit, wo = 0, None
        for i in range(a + 1, b):
            d = abs((p[i][0] - ax) * (by - ay) - (p[i][1] - ay) * (bx - ax)) / l if l > 1e-6 else math.hypot(p[i][0] - ax, p[i][1] - ay)
            if d > weit:
                weit, wo = d, i
        if weit > eps:
            halten.add(wo)
            stapel += [(a, wo), (wo, b)]
    return [p[i] for i in sorted(halten)]


def _flaeche(p):
    return abs(sum(p[i - 1][0] * p[i][1] - p[i][0] * p[i - 1][1] for i in range(len(p)))) / 2


def main(quelle):
    t = json.loads(Path(quelle).read_text())
    (sx, sy), (tx, ty) = t['transform']['scale'], t['transform']['translate']
    boegen = []
    for b in t['arcs']:
        x = y = 0
        linie = []
        for dx, dy in b:
            x += dx
            y += dy
            linie.append((x * sx + tx, y * sy + ty))
        boegen.append(linie)
    ringe = []
    for g in t['objects']['land']['geometries']:
        for polygon in g['arcs'] if g['type'] == 'MultiPolygon' else [g['arcs']]:
            for ring in polygon:
                punkte = []
                for i in ring:
                    teil = boegen[i] if i >= 0 else boegen[~i][::-1]
                    punkte += teil[1:] if punkte else teil
                ringe.append(punkte)
    aus = []
    for r in ringe:
        # Erst grob auf der Kugel, sonst zieht der Kegel Asien quer durchs Bild.
        r = _rahmen(r, -40, 26, 60, 74)
        p = _rahmen([ort(*q) for q in r], -30, -30, BREITE + 30, HOEHE + 30) if r else []
        if len(p) < 3 or _flaeche(p) < 9:
            continue
        p = _duenn(p + p[:1], 0.75)[:-1]
        if len(p) > 2:
            aus.append([round(z) for q in p for z in q])
    aus.sort(key=len, reverse=True)
    ZIEL.parent.mkdir(parents=True, exist_ok=True)
    ZIEL.write_text(json.dumps({'breite': BREITE, 'hoehe': HOEHE, 'land': aus}, separators=(',', ':')) + '\n')
    print(len(aus), 'Flächen,', sum(len(a) // 2 for a in aus), 'Punkte,', ZIEL.stat().st_size // 1024, 'KB')


if __name__ == '__main__':
    main(sys.argv[1])
