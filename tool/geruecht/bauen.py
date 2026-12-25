#!/usr/bin/env python3
"""Prüft `saetze.txt` und schreibt content/geruecht/vorrat.json."""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / "content/geruecht/vorrat.json"
FAMILIE = 6


def lies():
    walzen = {"wer": [], "tut": [], "wo": []}
    unter, wo = [], None
    for nr, roh in enumerate((HIER / "saetze.txt").read_text().splitlines(), 1):
        z = roh.strip()
        if not z or z.startswith("#"):
            continue
        if m := re.fullmatch(r"\[(\w+)\]", z):
            wo = m[1]
            continue
        if z.startswith("=="):
            walzen[wo].append([])
            continue
        teile = [t.strip() for t in z.split("|")]
        if len(teile) != 2 or not all(teile):
            sys.exit(f"Zeile {nr}: deutsch | englisch erwartet, da steht: {z}")
        eintrag = {"de": teile[0], "en": teile[1]}
        if wo == "unter":
            unter.append(eintrag)
        else:
            if wo == "tut" and eintrag["de"].count("*") != 1:
                sys.exit(f"Zeile {nr}: genau ein * für den Ort")
            walzen[wo][-1].append(eintrag)
    return walzen, unter


def pruefe(walzen, unter):
    fehler = []
    for name, familien in walzen.items():
        for f in familien:
            if len(f) != FAMILIE:
                fehler.append(f"{name}: Familie ab „{f[0]['de']}“ hat {len(f)} statt {FAMILIE}")
        for s in ("de", "en"):
            alle = [e[s] for f in familien for e in f]
            for doppelt in {x for x in alle if alle.count(x) > 1}:
                fehler.append(f"{name}: „{doppelt}“ steht zweimal da")
            for x in alle:
                if len(x) > 30:
                    fehler.append(f"{name}: „{x}“ ist zu lang für einen Knopf")
                if re.search(r"[\d–—]", x):
                    fehler.append(f"{name}: „{x}“ hat eine Ziffer oder einen Gedankenstrich")
    if len(unter) < 6:
        fehler.append("Zu wenige Zeilen unter der Schlagzeile")
    if fehler:
        sys.exit("\n".join(fehler))


walzen, unter = lies()
pruefe(walzen, unter)
ZIEL.parent.mkdir(parents=True, exist_ok=True)
ZIEL.write_text(json.dumps({**walzen, "unter": unter}, ensure_ascii=False, indent=1) + "\n")
zahlen = [sum(len(f) for f in walzen[w]) for w in walzen]
print(f"{zahlen[0]} mal {zahlen[1]} mal {zahlen[2]} macht {zahlen[0] * zahlen[1] * zahlen[2]} Gerüchte, dazu {len(unter)} Zeilen für die Zeitung")
