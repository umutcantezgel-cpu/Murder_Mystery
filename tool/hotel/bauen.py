#!/usr/bin/env python3
"""Prüft die Zimmer (`stock_*.txt`) und Nachtkapitel (`nacht.txt`) und schreibt content/hotel/zimmer.json.

Die Schreibweise der Zimmer steht in docs/HOTEL.md.
"""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / "content/hotel/zimmer.json"
STOCKWERKE, JE_STOCK = 4, 12
HOECHSTENS = 25

fehler = []


def paar(text, wo):
    teile = [t.strip() for t in text.split("|")]
    if len(teile) != 2 or not all(teile):
        fehler.append(f"{wo}: deutsch | englisch erwartet, da steht: {text}")
        return {"de": text, "en": text}
    return {"de": teile[0], "en": teile[1]}


def mit_antwort(text, wo):
    """`Text // Antwort | text // reply`, die Antwort darf fehlen."""
    p = paar(text, wo)
    erst, dann = {}, {}
    for s, t in p.items():
        a, _, b = t.partition("//")
        erst[s] = a.strip()
        if b.strip():
            dann[s] = b.strip()
    if len(dann) == 1:
        fehler.append(f"{wo}: die Antwort gibt es nur in einer Sprache")
    return erst, dann or None


def lies(datei):
    zimmer = []
    for nr, roh in enumerate(datei.read_text().splitlines(), 1):
        z, wo = roh.strip(), f"{datei.name}:{nr}"
        if not z or z.startswith("#"):
            continue
        if z.startswith("==="):
            zimmer.append({"titel": paar(z[3:], wo), "wo": wo, "raetsel": [], "loesung": [],
                           "funde": [], "winke": [], "themen": [], "falsch": []})
            continue
        r = zimmer[-1]
        art, rest = z[0], z[1:].strip()
        if art == "?":
            r["raetsel"].append(rest)
        elif art == "!":
            r["loesung"].append(rest)
        elif art == "*":
            r["funde"].append(paar(rest, wo))
        elif art == "~":
            r["winke"].append(paar(rest, wo))
        elif art == "@":
            r["themen"].append({"name": paar(rest, wo), "fragen": []})
        elif art == "+":
            if "richtig" in r:
                fehler.append(f"{wo}: zwei richtige Erklärungen")
            r["richtig"] = paar(rest, wo)
        elif art == "-":
            text, antwort = mit_antwort(rest, wo)
            if antwort is None:
                fehler.append(f"{wo}: Herr Leise sagt nichts zur falschen Erklärung")
            r["falsch"].append({"text": text, "antwort": antwort})
        elif m := re.fullmatch(r"([jne])(\d)?(?:>([\d,]+))? (.+)", z):
            frage, dazu = mit_antwort(m[4], wo)
            f = {"a": m[1], "text": frage}
            if dazu:
                f["dazu"] = dazu
            if m[2]:
                f["fund"] = int(m[2]) - 1
            if m[3]:
                f["nach"] = [int(x) - 1 for x in m[3].split(",")]
            r["themen"][-1]["fragen"].append(f)
        else:
            fehler.append(f"{wo}: unbekannte Zeile {z}")
    return zimmer


def pruefe_text(text, wo):
    if re.search(r"[\d–—]", text):
        fehler.append(f"{wo}: Ziffer oder Gedankenstrich in „{text}“")
    if '"' in text:
        fehler.append(f"{wo}: gerade Anführungszeichen in „{text}“")
    for satz in re.split(r"(?<=[.!?:])\s+", text):
        if len(satz.split()) > HOECHSTENS:
            fehler.append(f"{wo}: Satz mit {len(satz.split())} Wörtern: {satz}")


def alle_texte(x):
    if isinstance(x, str):
        yield x
    elif isinstance(x, dict):
        for k, v in x.items():
            if k not in ("wo", "a"):
                yield from alle_texte(v)
    elif isinstance(x, list):
        for v in x:
            yield from alle_texte(v)


def pruefe(r, letztes):
    wo = f"{r['wo']} „{r['titel']['de']}“"
    themen, funde = (4, 4) if letztes else (3, 3)
    soll = {"raetsel": 2, "loesung": 2, "funde": funde, "winke": 2, "themen": themen, "falsch": 3}
    for k, n in soll.items():
        if len(r[k]) != n:
            fehler.append(f"{wo}: {k} hat {len(r[k])} statt {n}")
    if "richtig" not in r:
        fehler.append(f"{wo}: keine richtige Erklärung")
    fragen = [f for t in r["themen"] for f in t["fragen"]]
    for t in r["themen"]:
        if len(t["fragen"]) != 4:
            fehler.append(f"{wo}: „{t['name']['de']}“ hat {len(t['fragen'])} statt 4 Fragen")
        if not any("nach" not in f for f in t["fragen"]):
            fehler.append(f"{wo}: „{t['name']['de']}“ ist am Anfang leer")
    # Jeder Fund steckt in genau einer Frage, und alle sind nacheinander zu erreichen.
    bringt = sorted(f["fund"] for f in fragen if "fund" in f)
    if bringt != list(range(funde)):
        fehler.append(f"{wo}: Funde {[b + 1 for b in bringt]}")
    for f in fragen:
        if "fund" in f and f["a"] != "j":
            fehler.append(f"{wo}: ein Fund braucht ein Ja: {f['text']['de']}")
    da = set()
    while neu := {f["fund"] for f in fragen if "fund" in f and set(f.get("nach", [])) <= da} - da:
        da |= neu
    if len(da) != funde:
        fehler.append(f"{wo}: Fund {[x + 1 for x in range(funde) if x not in da]} ist nicht zu erreichen")
    if not {"j", "n"} <= {f["a"] for f in fragen}:
        fehler.append(f"{wo}: nur eine Sorte Antwort")
    for t in alle_texte(r):
        pruefe_text(t, wo)


def nacht():
    zeilen = [z for z in (HIER / "nacht.txt").read_text().splitlines() if z.strip() and not z.startswith("#")]
    kapitel = []
    for titel, text in zip(zeilen[::2], zeilen[1::2]):
        t = paar(text, "nacht.txt")
        absaetze = {s: [a.strip() for a in t[s].split("//")] for s in t}
        if len(absaetze["de"]) != len(absaetze["en"]):
            fehler.append(f"nacht.txt „{titel}“: verschieden viele Absätze")
        kapitel.append({"titel": paar(titel, "nacht.txt"), "text": absaetze})
    if len(kapitel) != STOCKWERKE:
        fehler.append(f"nacht.txt: {len(kapitel)} statt {STOCKWERKE} Kapitel")
    for t in alle_texte(kapitel):
        pruefe_text(t, "nacht.txt")
    return kapitel


zimmer = [r for i in range(1, STOCKWERKE + 1) for r in lies(HIER / f"stock_{i}.txt")]
if len(zimmer) != STOCKWERKE * JE_STOCK + 1:
    fehler.append(f"{len(zimmer)} statt {STOCKWERKE * JE_STOCK + 1} Zimmer")
for i, r in enumerate(zimmer):
    pruefe(r, i == STOCKWERKE * JE_STOCK)
kapitel = nacht()
if fehler:
    sys.exit("\n".join(fehler))
for r in zimmer:
    del r["wo"]
    for k in ("raetsel", "loesung"):
        r[k] = {"de": r[k][0], "en": r[k][1]}
ZIEL.parent.mkdir(parents=True, exist_ok=True)
ZIEL.write_text(json.dumps({"nacht": kapitel, "zimmer": zimmer}, ensure_ascii=False, separators=(",", ":")) + "\n")
print(f"{len(zimmer)} Zimmer, {sum(len(t['fragen']) for r in zimmer for t in r['themen'])} Fragen, {ZIEL.stat().st_size // 1024} KB")
