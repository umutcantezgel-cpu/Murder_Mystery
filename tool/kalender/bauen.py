#!/usr/bin/env python3
"""Prüft die Texte des Abreißkalenders und schreibt content/kalender/blaetter.json.

    python3 tool/kalender/bauen.py            schreibt
    python3 tool/kalender/bauen.py --pruefen  meldet nur, ob die Datei noch passt
"""
import json
import pathlib
import re
import sys

HIER = pathlib.Path(__file__).parent
WURZEL = HIER.parent.parent
ZIEL = WURZEL / "content/kalender/blaetter.json"
WOERTER = 27

fehler = []
leute = {p["id"] for p in json.loads((WURZEL / "content/altstadt/stadt.json").read_text())["leute"]}
bilder = set(re.findall(r"^  '([\wäöüß]+)': ", "\n".join(p.read_text() for p in (WURZEL / "lib/handgriffe/bild").glob("fundstuecke*.dart")), re.M))


def paar(text, wo):
    teile = [t.strip() for t in text.split("|")]
    if len(teile) != 2 or not all(teile):
        fehler.append(f"{wo}: deutsch | englisch erwartet, da steht: {text}")
        return {"de": text, "en": text}
    for satz in (s for t in teile for s in re.split(r"(?<=[.!?:])\s", t)):
        if len(satz.split()) > WOERTER:
            fehler.append(f"{wo}: Satz mit {len(satz.split())} Wörtern: {satz}")
    return {"de": teile[0], "en": teile[1]}


def funde():
    alle = []
    for nr, roh in enumerate((HIER / "funde.txt").read_text().splitlines(), 1):
        z, wo = roh.strip(), f"funde.txt:{nr}"
        if not z or z.startswith("#"):
            continue
        if z.startswith("==="):
            alle.append({"titel": paar(z[3:], wo), "leute": [], "wo": wo})
            continue
        f, rest = alle[-1], z[1:].strip()
        if z[0] == "[":
            f["bild"] = z.strip("[]")
            if f["bild"] not in bilder:
                fehler.append(f"{wo}: Das Bild „{f['bild']}“ gibt es nicht.")
        elif z[0] == "*":
            f["text"] = paar(rest, wo)
        elif z[0] in "+-":
            wer, _, satz = rest.partition(":")
            if wer not in leute:
                fehler.append(f"{wo}: „{wer}“ wohnt nicht in der Altstadt.")
            if z[0] == "+":
                f["richtig"] = len(f["leute"])
            f["leute"].append({"wer": wer, **paar(satz, wo)})
        elif z[0] == "!":
            f["warum"] = paar(rest, wo)
        else:
            fehler.append(f"{wo}: nicht zu verstehen: {z}")
    for f in alle:
        wo = f.pop("wo")
        if len(f["leute"]) != 3 or len({p["wer"] for p in f["leute"]}) != 3 or "richtig" not in f:
            fehler.append(f"{wo}: Es müssen drei verschiedene Leute sein, eine Person davon mit +.")
        for was in ("bild", "text", "warum"):
            if was not in f:
                fehler.append(f"{wo}: Es fehlt „{was}“.")
    return alle


def tage():
    """Feiertage und Kolbs eigene Tage. Wann genau, rechnet `Kalenderblaetter.besonders` aus."""
    alle = []
    for nr, z in enumerate((HIER / "tage.txt").read_text().splitlines(), 1):
        if not z.strip() or z.startswith("#"):
            continue
        t, wo = [x.strip() for x in z.split("|")], f"tage.txt:{nr}"
        if len(t) != 5 or not re.fullmatch(r"(0\d|1[0-2])-[0-3]\d|ostern([+-]\d+)?|sommerzeit|winterzeit", t[0]):
            fehler.append(f"{wo}: Wann | Name | Name englisch | Spruch | Spruch englisch erwartet, da steht: {z}")
            continue
        alle.append({"wann": t[0], "name": paar(f"{t[1]} | {t[2]}", wo), "spruch": paar(f"{t[3]} | {t[4]}", wo)})
    return alle


def main():
    d = {"format": 1, "funde": funde(), "tage": tage(), "sprueche": [paar(z, f"sprueche.txt:{n}") for n, z in enumerate((HIER / "sprueche.txt").read_text().splitlines(), 1) if z.strip() and not z.startswith("#")]}
    if fehler:
        print("\n".join(fehler))
        sys.exit(1)
    text = json.dumps(d, ensure_ascii=False, indent=1) + "\n"
    if "--pruefen" in sys.argv:
        if not ZIEL.exists() or ZIEL.read_text() != text:
            print("Kalender: bitte python3 tool/kalender/bauen.py laufen lassen")
            sys.exit(1)
        return
    ZIEL.parent.mkdir(exist_ok=True)
    ZIEL.write_text(text)
    print(f"Kalender: {len(d['funde'])} Fundstücke, {len(d['sprueche'])} Sprüche, {len(d['tage'])} besondere Tage")


main()
