#!/usr/bin/env python3
"""Prüft die Texte von „Blinde Passagiere“ und schreibt content/passagiere/vorrat.json.

Die Schreibweise steht oben in jeder Datei und in docs/PASSAGIERE.md.
"""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
ZIEL = HIER.parent.parent / "content/passagiere/vorrat.json"
BERUFE = "pianist buchhalter gouvernante sterndeuter zoellner lotse schneider taenzer fotograf feinschmecker dolmetscher detektiv anwalt landvermesser dichter uhrmacher schachmeister standesbeamter philosoph hellseher postbote rechenkuenstler oberin lehrer".split()
TRICKS = "schwindler nachahmer fluesterer treuherz zwilling baron diva".split()
WETTER = "klar sturm nebel dunkel masken".split()
HILFEN = "tasche nachreden gleich dreier ehrlicher verwirrt luegenzahl schutz trinkgeld geduld".split()
STATIONEN = "kiosk begegnung kombuese insel kaffee post".split()
ROUTEN = {"donau": 3, "mittelmeer": 5, "atlantik": 7, "welt": 12}
HAARE = {"s": "#17131A", "b": "#5A3B1E", "r": "#A8431E", "d": "#D8B45A", "g": "#8E8E94", "w": "#ECE8E0"}
HAEUTE = ["#F0CDB4", "#E8C2A4", "#D8A882", "#B98563", "#8E5E40", "#6E4630"]
FARBEN = {"rot": "#A32A2A", "blau": "#2F5F8A", "gruen": "#2F6B46", "gelb": "#C89A2C", "braun": "#6A4426", "grau": "#55555F", "lila": "#6B3B78", "hell": "#D9D2C4"}
FRISUREN = {"k": "kurzer Haarschnitt", "s": "gescheitelt", "l": "Locken", "L": "lange Haare", "z": "Zopf", "h": "nach hinten gebunden", "g": "Glatze"}
KLEIDER = {"mantel": "Mantel", "frack": "Frack", "rolli": "Rollkragenpullover", "strick": "Strickjacke über Hemd", "latz": "Latzhose", "uniform": "Uniform", "weste": "Weste über Hemd", "kapuze": "Kapuzenpulli", "karo": "kariertes Hemd", "schuerze": "Schürze über Hemd"}
fehler = []


def pruefe(t, wo):
    if re.search(r"\d", t):
        fehler.append(f"{wo}: Ziffer in {t!r}")
    if re.search(r"[–—]| - ", t):
        fehler.append(f"{wo}: Gedankenstrich in {t!r}")
    for satz in re.split(r"(?<=[.!?:])\s", t):
        if len(satz.split()) > 25:
            fehler.append(f"{wo}: {len(satz.split())} Wörter in {satz!r}")


def paar(text, wo, satz=True):
    teile = [t.strip() for t in text.split("|")]
    if len(teile) != 2 or not all(teile):
        fehler.append(f"{wo}: deutsch | englisch erwartet: {text}")
        return {"de": text, "en": text}
    if satz:
        for t in teile:
            pruefe(t.replace("//", ". "), wo)
    return {"de": teile[0], "en": teile[1]}


def geteilt(text, wo, n):
    """`a // b | a // b` als Liste von Paaren."""
    p = paar(text, wo)
    de, en = ([x.strip() for x in p[s].split("//")] for s in ("de", "en"))
    if len(de) != n or len(en) != n:
        fehler.append(f"{wo}: {n} Teile erwartet")
        return [{"de": "", "en": ""}] * n
    return [{"de": a, "en": b} for a, b in zip(de, en)]


def zeilen(name):
    for nr, roh in enumerate((HIER / name).read_text().splitlines(), 1):
        z = roh.strip()
        if z and not z.startswith("# ") and z != "#":
            yield f"{name}:{nr}", z


def leute():
    alle = []
    for wo, z in zeilen("leute.txt"):
        if z[0] == "@":
            name, geschlecht, kann, aussehen = [x.strip() for x in z[1:].split("|")]
            haut, haar, frisur, hut, brille, bart, kleid, farbe = aussehen.split()
            if kann not in HILFEN:
                fehler.append(f"{wo}: unbekanntes Können {kann}")
            w = geschlecht == "w"
            merkmale = [m for m, da in (("hut", hut != "-"), ("brille", brille == "B"), ("bart", not w and bart in "sv" and bart != "-"), ("rot", farbe == "rot"), ("grau", haar in "gw" and frisur != "g")) if da]
            zier = {"s": "Schnurrbart", "v": "Vollbart", "b": "Brosche", "m": "Medaillon"}.get(bart, "glatt rasiert")
            alle.append({
                "name": name, "w": w, "kann": kann, "merkmale": merkmale,
                "look": {"skin": HAEUTE[int(haut)], "hair": HAARE[haar], "coat": FARBEN[farbe], "gender": geschlecht,
                         "hat": "bun" if frisur == "h" and hut == "-" and w else {"-": "none", "stroh": "none", "tropen": "none"}.get(hut, hut),
                         "clothing": KLEIDER[kleid],
                         "feature": ", ".join([FRISUREN[frisur], *({"stroh": ["Strohhut"], "tropen": ["Tropenhelm"]}.get(hut, [])), "runde Brille" if brille == "B" else "ohne Brille", zier])}})
        elif z[0] == "s":
            alle[-1]["stimme"] = z[1:].strip()
        else:
            alle[-1][{"w": "wer", "g": "grund", "k": "karte"}[z[0]]] = paar(z[1:].strip(), wo)
    namen = [p["name"].split()[0] for p in alle]
    if len(set(namen)) != len(namen):
        fehler.append("leute.txt: ein Vorname kommt zweimal vor")
    for p in alle:
        if not {"wer", "grund", "karte", "stimme"} <= p.keys():
            fehler.append(f"leute.txt: {p['name']} ist nicht fertig")
    return alle


def berufe():
    alle, gedichte, dort = {}, [], False
    for wo, z in zeilen("berufe.txt"):
        if z.startswith("==="):
            dort = True
        elif dort:
            gedichte.append(paar(z, wo))
        elif z[0] == "@":
            kennung, de, en = [x.strip() for x in z[1:].split("|")]
            alle[kennung] = b = {"name": {s: dict(zip("wm", [x.strip() for x in t.split("/")] * 2)) for s, t in (("de", de), ("en", en))}, "saetze": {}}
        else:
            art, rest = z.split(None, 1)
            if art == "r":
                b["regel"] = paar(rest, wo)
            else:
                b["saetze"].setdefault(art, []).append(paar(rest, wo))
    if list(alle) != BERUFE:
        fehler.append(f"berufe.txt: erwartet {BERUFE}, da ist {list(alle)}")
    return alle, gedichte


def bord():
    teile, art = {}, None
    for wo, z in zeilen("bord.txt"):
        if z.startswith("==="):
            art = z[3:].strip()
            teile[art] = [] if art in ("wind", "empoert", "ertappt", "logbuch", "momme") else {}
        elif art == "logbuch":
            if z[0] == "+":
                teile[art].append({"titel": paar(z[1:], wo), "absaetze": []})
            else:
                teile[art][-1]["absaetze"].append(paar(z, wo))
        elif art == "wind":
            name, regel = geteilt(z, wo, 2)
            teile[art].append({"name": name, "regel": regel})
        elif isinstance(teile[art], list):
            teile[art].append(paar(z, wo))
        else:
            kennung, rest = [x.strip() for x in z.split("=", 1)]
            if art == "kapitaenin":
                teile[art].setdefault(kennung, []).append(paar(rest, wo))
            elif art == "haefen":
                p = paar(rest, wo)
                de, en = ([x.strip() for x in p[s].split(",")] for s in ("de", "en"))
                if len(de) != ROUTEN[kennung] + 1 or len(en) != len(de):
                    fehler.append(f"{wo}: {ROUTEN[kennung] + 1} Häfen erwartet")
                teile[art][kennung] = [{"de": a, "en": b} for a, b in zip(de, en)]
            else:
                felder = {"tricks": ("name", "regel", "viele"), "hilfen": ("name", "regel", "sache")}.get(art, ("name", "regel"))
                teile[art][kennung] = dict(zip(felder, geteilt(rest.replace("// -", "// ~"), wo, len(felder))))
    for art, soll in (("tricks", TRICKS), ("wetter", WETTER), ("hilfen", HILFEN), ("stationen", STATIONEN), ("routen", list(ROUTEN)), ("haefen", list(ROUTEN))):
        if list(teile[art]) != soll:
            fehler.append(f"bord.txt, {art}: erwartet {soll}, da ist {list(teile[art])}")
    if len(teile["wind"]) != 12 or len(teile["logbuch"]) != 12:
        fehler.append("bord.txt: Es braucht zwölf Windstärken und zwölf Logbuchseiten")
    return teile


def begegnungen():
    alle = []
    for wo, z in zeilen("begegnungen.txt"):
        rest = z[1:].strip()
        if z[0] == "+":
            alle.append({"titel": paar(rest, wo), "text": None, "wahl": []})
        elif z[0] == "?":
            alle[-1]["text"] = paar(rest, wo)
        else:
            de, en = [x.strip() for x in rest.split("|")]
            text, folge, wirkung = [x.strip() for x in de.split("//")]
            text_en, folge_en = [x.strip() for x in en.split("//")]
            for t in (text, folge, text_en, folge_en):
                pruefe(t, wo)
            w = {}
            for x in wirkung.split(","):
                if m := re.fullmatch(r"([tg])([+-]\d+)", x):
                    w[m[1]] = int(m[2])
                elif x[:2] == "i:" and x[2:] in HILFEN:
                    w["i"] = x[2:]
                else:
                    fehler.append(f"{wo}: unbekannte Wirkung {x}")
            alle[-1]["wahl"].append({"text": {"de": text, "en": text_en}, "folge": {"de": folge, "en": folge_en}, **w})
    for b in alle:
        if not b["text"] or len(b["wahl"]) < 2:
            fehler.append(f"begegnungen.txt: {b['titel']['de']} ist nicht fertig")
    return alle


alle_berufe, gedichte = berufe()
ergebnis = {"leute": leute(), "berufe": alle_berufe, "gedichte": gedichte, **bord(), "begegnungen": begegnungen()}
if fehler:
    sys.exit("\n".join(fehler))
ZIEL.write_text(json.dumps(ergebnis, ensure_ascii=False, separators=(",", ":")) + "\n")
print(f"{len(ergebnis['leute'])} Leute, {len(alle_berufe)} Berufe, {len(ergebnis['begegnungen'])} Begegnungen, {ZIEL.stat().st_size // 1024} KB")
from collections import Counter
print(Counter(m for p in ergebnis["leute"] for m in p["merkmale"]), Counter(p["kann"] for p in ergebnis["leute"]))
