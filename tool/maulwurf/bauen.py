#!/usr/bin/env python3
"""Prüft die Texte in diesem Ordner und schreibt content/maulwurf/vorrat.json."""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / "content/maulwurf/vorrat.json"
HAEUSER = {"saeulen", "bahnhof", "hafen", "villa", "turm", "kirmes", "fabrik", "glashaus", "uhr", "kuppel"}
ANLAESSE = {"auftakt": 3, "gut": 5, "schlecht": 5, "abgelehnt": 3, "zwang": 2, "fund": 2, "anklage": 1, "jagd": 1, "sieg_laterne": 2, "sieg_maulwurf": 2}
fehler = []


def zeilen(datei):
    for nr, roh in enumerate((HIER / datei).read_text(encoding="utf8").splitlines(), 1):
        z = roh.strip()
        if z and not z.startswith("#"):
            yield f"{datei}, Zeile {nr}", z


def satz(wo, roh):
    teile = [t.strip() for t in roh.split("|")]
    if len(teile) != 2 or not all(teile):
        sys.exit(f"{wo}: deutsch | englisch erwartet, da steht: {roh}")
    for t in teile:
        if re.search(r"[\d–—]", t):
            fehler.append(f"{wo}: Ziffer oder Gedankenstrich in „{t}“")
        for s in re.split(r"(?<=[.!?:])\s+", t):
            if len(s.split()) > 25:
                fehler.append(f"{wo}: Satz mit {len(s.split())} Wörtern: „{s}“")
    return {"de": teile[0], "en": teile[1]}


orte = []
for wo, z in zeilen("orte.txt"):
    if m := re.fullmatch(r"\[(\w+)\] (\w+) (\w+)", z):
        if m[2] not in HAEUSER:
            fehler.append(f"{wo}: Haus „{m[2]}“ gibt es nicht")
        orte.append({"id": m[1], "haus": m[2], "zeichen": m[3]})
    else:
        was, text = z.split(":", 1)
        orte[-1][was] = satz(wo, text)
for o in orte:
    if set(o) != {"id", "haus", "zeichen", "name", "auftrag", "gut", "schlecht"}:
        fehler.append(f"{o['id']}: Es fehlt etwas oder ist zu viel: {sorted(o)}")
if len({o["id"] for o in orte}) != len(orte) or len(orte) < 15:
    fehler.append("Orte doppelt oder zu wenige")

zentrale, anlass = {}, None
for wo, z in zeilen("zentrale.txt"):
    if m := re.fullmatch(r"\[(\w+)\]", z):
        anlass = zentrale.setdefault(m[1], [])
    else:
        anlass.append(satz(wo, z))
for a, n in ANLAESSE.items():
    if len(zentrale.get(a, [])) < n:
        fehler.append(f"zentrale.txt: Für „{a}“ braucht es mindestens {n} Sätze")

nachfragen = [satz(wo, z) for wo, z in zeilen("nachfragen.txt")]
leute = []
for wo, z in zeilen("leute.txt"):
    kennung, de, en, look = [t.strip() for t in z.split("|", 3)]
    leute.append({"id": kennung, "name": {"de": de, "en": en}, "look": json.loads(look)})

if fehler:
    sys.exit("\n".join(fehler))
ZIEL.parent.mkdir(parents=True, exist_ok=True)
ZIEL.write_text(json.dumps({"orte": orte, "zentrale": zentrale, "nachfragen": nachfragen, "leute": leute}, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf8")
print(f"{len(orte)} Orte, {sum(map(len, zentrale.values()))} Sätze der Zentrale, {len(nachfragen)} Nachfragen, {len(leute)} Gesichter")
