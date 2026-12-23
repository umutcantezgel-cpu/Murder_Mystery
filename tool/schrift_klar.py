#!/usr/bin/env python3
"""Baut assets/fonts/KlarHand-Regular.ttf: Inter, so verkleinert, dass eine Zeile gleich breit
läuft wie in der Handschrift Caveat. Mit „Klare Schrift“ steht sie an deren Stelle, ohne dass
sich ein Layout verschiebt. Braucht fonttools (`pip install fonttools`).
"""
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

SCHRIFTEN = Path(__file__).resolve().parent.parent / "assets/fonts"
MASS = 0.74  # Laufweite von Caveat geteilt durch die von Inter, mit etwas Luft nach oben

auswahl = subset.Options(layout_features=["kern", "liga", "calt", "ccmp", "locl", "mark"], name_IDs=[0, 1, 2, 3, 4, 5, 6, 13, 14])
schrift = subset.load_font(str(SCHRIFTEN / "Inter-Regular.ttf"), auswahl)
s = subset.Subsetter(auswahl)
s.populate(unicodes=[*range(0x20, 0x7F), *range(0xA0, 0x180), *range(0x2010, 0x2028), 0x2030, 0x2032, 0x2033, 0x20AC, 0x2116, *range(0x2190, 0x2194), 0x2212, 0x2022, 0x2026])
s.subset(schrift)
handschrift = TTFont(SCHRIFTEN / "Caveat-Variabel.ttf")

# Größeres Geviert bei gleichen Umrissen: Die Buchstaben werden kleiner, die Schriftgröße im Code bleibt.
einheiten = round(schrift["head"].unitsPerEm / MASS)
schrift["head"].unitsPerEm = einheiten
# Zeilenhöhe und Grundlinie der Handschrift übernehmen.
faktor = einheiten / handschrift["head"].unitsPerEm
for tafel, felder in {"hhea": ("ascent", "descent", "lineGap"), "OS/2": ("sTypoAscender", "sTypoDescender", "sTypoLineGap", "usWinAscent", "usWinDescent")}.items():
    for feld in felder:
        setattr(schrift[tafel], feld, round(getattr(handschrift[tafel], feld) * faktor))
for eintrag in schrift["name"].names:
    if eintrag.nameID in (1, 3, 4, 6):
        eintrag.string = {1: "KlarHand", 3: "KlarHand 1.0 (Inter 4.001)", 4: "KlarHand Regular", 6: "KlarHand-Regular"}[eintrag.nameID]
ziel = SCHRIFTEN / "KlarHand-Regular.ttf"
schrift.save(ziel)
print(ziel, ziel.stat().st_size)
