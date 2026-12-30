#!/usr/bin/env python3
"""Prüft die Texte in diesem Ordner und schreibt content/stammrunde/vorrat.json."""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / "content/stammrunde/vorrat.json"
SPIELE = ["alibi", "augenzeuge", "geruecht", "maulwurf", "gesucht", "bunterabend", "kabinett", "hotel", "unruh", "krimi", "vogelfrei", "fuchsjagd", "puppenhaus", "butler", "fremd"]
GLANZ = ["spuernase", "unschuld", "pech", "auge", "zunge", "feder", "geheim", "buehne", "beliebt", "flink", "sauber"]
# Welche Platzhalter ein Abschnitt kennt; {alle} und {wer} stehen für mehrere Namen und vertragen kein Zeitwort in der Einzahl.
PLATZ = {"auftakt": {"alle"}, "sieg": {"wer"}, "ding": {"ding"}, "glanz": {"n"}, "pokal.erst": {"n"}, "pokal.neu": {"n", "alt"}, "pokal.bleibt": {"n"}, "pokal.serie": {"n", "zahl"}, "spiel.fremd": {"spiel"}}
ABSCHNITTE = ["auftakt", *[f"spiel.{s}" for s in SPIELE], "sieg", "gemeinsam.ja", "gemeinsam.nein", "niemand", *[f"glanz.{g}" for g in GLANZ], "pokal.erst", "pokal.neu", "pokal.bleibt", "pokal.serie", "ding", *[f"beifall.{b}" for b in ("null", "eins", "zwei", "drei")], "schluss"]
VORHABEN = re.search(r"enum Vorhaben \{(.*?)\}", (HIER.parent.parent / "lib/stammrunde/stand.dart").read_text(encoding="utf8"), re.S)[1]
SCHILDER = re.search(r"enum Tuerschild \{(.*?);", (HIER.parent.parent / "lib/stammrunde/stand.dart").read_text(encoding="utf8"), re.S)[1]
fehler = []


def zeilen(datei):
    for nr, roh in enumerate((HIER / datei).read_text(encoding="utf8").splitlines(), 1):
        z = roh.strip()
        if z and not z.startswith("#"):
            yield f"{datei}, Zeile {nr}", z


def pruefe(wo, *texte):
    for t in texte:
        if not t:
            fehler.append(f"{wo}: Es fehlt etwas")
        if re.search(r"[\d–—]", t):
            fehler.append(f"{wo}: Ziffer oder Gedankenstrich in „{t}“")
        for s in re.split(r"(?<=[.!?:])\s+", t):
            if len(s.split()) > 25:
                fehler.append(f"{wo}: Satz mit {len(s.split())} Wörtern: „{s}“")


def teile(wo, z, n):
    t = [x.strip() for x in z.split("|")]
    if len(t) != n:
        sys.exit(f"{wo}: {n} Teile erwartet, da steht: {z}")
    return t


def abschnitte(datei):
    faecher, fach = {}, None
    for wo, z in zeilen(datei):
        if m := re.fullmatch(r"\[([\w.]+)\]", z):
            fach = faecher.setdefault(m[1], [])
            name = m[1]
            continue
        de, en = teile(wo, z, 2)
        pruefe(wo, de, en)
        erlaubt = PLATZ.get(name, PLATZ.get(name.split(".")[0], set()))
        for t in (de, en):
            if not set(re.findall(r"\{(\w+)\}", t)) <= erlaubt:
                fehler.append(f"{wo}: Platzhalter, den „{name}“ nicht kennt: {t}")
        fach.append([de, en])
    return faecher


def tafel(datei, felder, kennungen=None):
    reihe = []
    for wo, z in zeilen(datei):
        k, *rest = teile(wo, z, 1 + 2 * len(felder))
        pruefe(wo, *rest)
        reihe.append({"id": k, **{f: rest[2 * i:2 * i + 2] for i, f in enumerate(felder)}})
    if kennungen is not None and sorted(r["id"] for r in reihe) != sorted(kennungen):
        fehler.append(f"{datei}: Kennungen passen nicht zu stand.dart: {set(kennungen) ^ {r['id'] for r in reihe}}")
    return reihe


protokoll = abschnitte("protokoll.txt")
if set(protokoll) != set(ABSCHNITTE):
    fehler.append(f"protokoll.txt: Abschnitte fehlen oder sind zu viel: {set(protokoll) ^ set(ABSCHNITTE)}")
notizen = []
for wo, z in zeilen("randnotizen.txt"):
    ab, de, en = teile(wo, z, 3)
    pruefe(wo, de, en)
    notizen.append({"ab": int(ab) if ab.isdigit() else None, "text": [de, en]})
worte = [teile(wo, z, 2) for wo, z in zeilen("rede.txt")]
if len({w[0] for w in worte}) != len(worte):
    fehler.append("rede.txt: Ein Wort steht doppelt da")
namen = [teile(wo, z, 2) for wo, z in zeilen("namen.txt")]
alles = {
    "namen": namen,
    "protokoll": protokoll,
    "notizen": notizen,
    "dinge": tafel("dinge.txt", ["name"]),
    "schilder": tafel("schilder.txt", ["titel", "wofuer"], re.findall(r"(\w+)\(", SCHILDER)),
    "vorhaben": tafel("vorhaben.txt", ["titel", "wie", "ding"], re.findall(r"\w+", VORHABEN)),
    "zwirn": abschnitte("zwirn.txt"),
    "rede": worte,
}
if fehler:
    sys.exit("\n".join(fehler))
ZIEL.parent.mkdir(parents=True, exist_ok=True)
ZIEL.write_text(json.dumps(alles, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf8")
print(f"{sum(map(len, protokoll.values()))} Sätze im Protokoll, {len(notizen)} Randnotizen, {len(alles['dinge'])} Dinge, {len(alles['vorhaben'])} Vorhaben, {len(worte)} Wörter")
