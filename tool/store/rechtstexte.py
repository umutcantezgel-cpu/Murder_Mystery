#!/usr/bin/env python3
"""Setzt die Rechtstexte aus store/recht/ für Webseite und App.

Quelle:  store/recht/{datenschutz,impressum}.{de,en}.md und store/recht/betreiber.json
Ergebnis: web/datenschutz.html, web/privacy.html, web/impressum.html, web/legal.html
          assets/recht/*.md (Seite „Datenschutz und Impressum“ in der App)
          store/metadata/ios/*/{privacy,support,marketing}_url.txt, sobald `webadresse` in betreiber.json steht
          lib/netz/web_adresse.dart (dieselbe Adresse für Einladungen aus der App)

  python3 tool/store/rechtstexte.py                 schreibt alle Dateien neu
  python3 tool/store/rechtstexte.py --pruefen       Fehler, wenn sie nicht zum Quelltext passen
  python3 tool/store/rechtstexte.py --vollstaendig  Fehler, wenn Angaben des Betreibers fehlen
"""
import html
import json
from pathlib import Path
import re
import sys

WURZEL = Path(__file__).resolve().parents[2]
QUELLE = WURZEL / "store" / "recht"
PFLICHT = ("name", "strasse", "ort", "land", "email", "webseite_hoster")
SEITEN = {
    ("datenschutz", "de"): "datenschutz.html",
    ("datenschutz", "en"): "privacy.html",
    ("impressum", "de"): "impressum.html",
    ("impressum", "en"): "legal.html",
}
MONATE = {"Januar": "January", "Februar": "February", "März": "March", "Mai": "May", "Juni": "June", "Juli": "July",
          "Oktober": "October", "Dezember": "December"}
OFFEN = {"de": "[wird vor der Veröffentlichung ergänzt]", "en": "[to be added before release]"}


def fehlende(betreiber):
    pflicht = PFLICHT + (("stimmen_hoster",) if betreiber.get("stimmenadresse") else ())
    return [feld for feld in pflicht if not str(betreiber.get(feld, "")).strip()]


def fuellen(text, betreiber, sprache):
    def wert(feld):
        return str(betreiber.get(feld, "")).strip() or OFFEN[sprache]
    if fehlende({**betreiber, "email": "x", "webseite_hoster": "x", "stimmen_hoster": "x"}):
        anschrift = OFFEN[sprache]
    else:
        anschrift = "  \n".join(wert(f) for f in ("name", "strasse", "ort", "land"))
    stand = wert("stand")
    if sprache == "en":
        stand = re.sub(r"^(\d+)\. (\w+) ", lambda m: f"{m[1]} {MONATE.get(m[2], m[2])} ", stand)
    ersatz = {"stand": stand, "anschrift": anschrift, "email": wert("email"), "hoster": wert("webseite_hoster"),
              "stimmenhoster": wert("stimmen_hoster" if betreiber.get("stimmenadresse") else "webseite_hoster")}
    return re.sub(r"\{\{(\w+)\}\}", lambda m: ersatz[m.group(1)], text)


def zeile_html(text):
    text = html.escape(text, quote=False)
    text = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", text)
    return re.sub(r"([\w.+-]+@[\w-]+\.[\w.-]*\w)", r'<a href="mailto:\1">\1</a>', text)


def als_html(text, sprache, titel, gegenstueck):
    teile = []
    for block in re.split(r"\n\s*\n", text.strip()):
        zeilen = block.split("\n")
        if zeilen[0].startswith("#"):
            ebene = len(zeilen[0]) - len(zeilen[0].lstrip("#"))
            teile.append(f"<h{ebene}>{zeile_html(zeilen[0][ebene:].strip())}</h{ebene}>")
            zeilen = zeilen[1:]
        punkte = [z[2:] for z in zeilen if z.startswith("- ")]
        if punkte:
            teile.append("<ul>" + "".join(f"<li>{zeile_html(p)}</li>" for p in punkte) + "</ul>")
        elif zeilen:
            teile.append("<p>" + "<br>".join(zeile_html(z.rstrip()) for z in zeilen) + "</p>")
    andere = {"de": "English", "en": "Deutsch"}[sprache]
    return f"""<!DOCTYPE html>
<html lang="{sprache}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{titel} · Mordakte</title>
<link rel="icon" href="favicon.png">
<!-- Erzeugt von tool/store/rechtstexte.py aus store/recht, nicht von Hand ändern. -->
<style>
@font-face {{ font-family: Plakat; src: url("assets/assets/fonts/Plakat.ttf"); font-weight: 100 900; font-display: swap; }}
@font-face {{ font-family: Alegreya; src: url("assets/assets/fonts/Alegreya.ttf"); font-weight: 400 700; font-display: swap; }}
body {{ margin: 0; background: #140806; color: #E6D9CC; font: 18px/1.6 Alegreya, Georgia, serif; }}
main {{ max-width: 44rem; margin: 2rem auto; padding: 0 1.1rem 2.5rem; }}
header, footer {{ max-width: 44rem; margin: 1.5rem auto; padding: 0 1.1rem; color: #B9A698; font-size: 16px; }}
header a {{ text-decoration: none; }}
header strong {{ font: 800 30px Plakat, "Arial Narrow", sans-serif; color: #FFF; }}
header strong::before {{ content: ""; display: inline-block; width: 8px; height: 19px; margin-right: 8px; background: #D94A12; transform: skewX(-14deg); }}
a {{ color: #FFB36B; }}
footer a {{ margin-right: 1.2em; }}
h1, h2 {{ font-family: Plakat, "Arial Narrow", sans-serif; font-weight: 800; line-height: 1.05; text-transform: uppercase; color: #FFF; overflow-wrap: break-word; }}
h1 {{ font-size: 3rem; }}
h2 {{ font-size: 1.7rem; margin-top: 2.2rem; }}
li {{ margin: .35rem 0; }}
</style>
</head>
<body>
<header><a href="{'spiel.html' if sprache == 'de' else 'game.html'}"><strong>MORDAKTE</strong></a></header>
<main>
{chr(10).join(teile)}
</main>
<footer><a href="{gegenstueck}">{andere}</a>{"".join(f'<a href="{SEITEN[(art, sprache)]}">{name}</a>' for art, name in (("datenschutz", {"de": "Datenschutz", "en": "Privacy"}[sprache]), ("impressum", {"de": "Impressum", "en": "Legal notice"}[sprache])))}</footer>
</body>
</html>
"""


def ergebnisse():
    betreiber = json.loads((QUELLE / "betreiber.json").read_text(encoding="utf-8"))
    dateien = {}
    for (art, sprache), seite in SEITEN.items():
        text = fuellen((QUELLE / f"{art}.{sprache}.md").read_text(encoding="utf-8"), betreiber, sprache)
        titel = text.split("\n", 1)[0].lstrip("# ").strip()
        gegenstueck = SEITEN[(art, "en" if sprache == "de" else "de")]
        dateien[WURZEL / "web" / seite] = als_html(text, sprache, titel, gegenstueck)
        endung = "" if sprache == "de" else f".{sprache}"
        dateien[WURZEL / "assets" / "recht" / f"{art}{endung}.md"] = text
    adresse, stimmen = (str(betreiber.get(feld, "")).strip().rstrip("/") for feld in ("webadresse", "stimmenadresse"))
    dateien[WURZEL / "lib" / "netz" / "web_adresse.dart"] = f"""/// Adresse der Web-Fassung ohne Schrägstrich am Ende, leer ohne Webseite. Gäste
/// öffnen sie über den QR-Code und brauchen dafür keine installierte App.
/// Erzeugt von tool/store/rechtstexte.py aus store/recht/betreiber.json.
const webAdresse = '{adresse}';

/// Eigene Ablage für die Stimmen, die Handys nachladen (tool/stimmen/ablage.py), ohne Schrägstrich am Ende.
/// Leer: Sie kommen von der Web-Fassung.
const stimmenAdresse = '{stimmen}';
"""
    if adresse:
        for ordner, spiel, datenschutz in (("de-DE", "spiel.html", "datenschutz.html"), ("en-US", "game.html", "privacy.html")):
            ziel = WURZEL / "store" / "metadata" / "ios" / ordner
            dateien[ziel / "marketing_url.txt"] = f"{adresse}/{spiel}\n"
            dateien[ziel / "support_url.txt"] = f"{adresse}/{spiel}#hilfe\n"
            dateien[ziel / "privacy_url.txt"] = f"{adresse}/{datenschutz}\n"
    return betreiber, dateien


def main(args):
    betreiber, dateien = ergebnisse()
    if args == ["--vollstaendig"]:
        offen = fehlende(betreiber)
        if offen:
            print(f"store/recht/betreiber.json: Es fehlen {', '.join(offen)}.", file=sys.stderr)
            return 1
        return 0
    if args == ["--pruefen"]:
        alt = [p for p, t in dateien.items() if not p.is_file() or p.read_text(encoding="utf-8") != t]
        for p in alt:
            print(f"Veraltet: {p.relative_to(WURZEL)} (python3 tool/store/rechtstexte.py)", file=sys.stderr)
        return 1 if alt else 0
    if args:
        print(__doc__, file=sys.stderr)
        return 2
    for pfad, text in dateien.items():
        pfad.parent.mkdir(parents=True, exist_ok=True)
        pfad.write_text(text, encoding="utf-8")
        print(pfad.relative_to(WURZEL))
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
