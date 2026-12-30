#!/usr/bin/env python3
"""Prüft die Begriffe für „Gesucht!“ und schreibt content/gesucht/vorrat.json.

  python3 tool/gesucht/bauen.py

Format siehe docs/GESUCHT.md.
"""
import json
import re
import sys
from pathlib import Path

HIER = Path(__file__).resolve().parent
ZIEL = HIER.parents[1] / "content/gesucht/vorrat.json"
ARTEN = {"e", "v", "g", "m"}
JE_FACH = 60
# Länger passt ein Begriff auf kleinen Handys nicht mehr groß genug auf den Schirm.
LAENGE = 46


def paar(zeile: str, wo: str, fehler: list[str]) -> dict[str, str]:
    teile = [t.strip() for t in zeile.split("|")]
    if len(teile) != 2 or not all(teile):
        fehler.append(f"{wo}: braucht genau „Deutsch | Englisch“: {zeile}")
        return {"de": zeile, "en": zeile}
    for t in teile:
        if re.search(r"[0-9–—]", t):
            fehler.append(f"{wo}: keine Ziffern und keine Gedankenstriche: {t}")
    return {"de": teile[0], "en": teile[1]}


def main() -> int:
    fehler: list[str] = []
    faecher: list[dict] = []
    for datei in sorted(HIER.glob("begriffe_*.txt")):
        for nr, roh in enumerate(datei.read_text("utf-8").splitlines(), 1):
            zeile, wo = roh.strip(), f"{datei.name}:{nr}"
            if not zeile or zeile.startswith("#"):
                continue
            if m := re.fullmatch(r"=== (\w+) (\w) \| (.+)", zeile):
                if m[2] not in ARTEN:
                    fehler.append(f"{wo}: unbekannte Art {m[2]}")
                faecher.append({"id": m[1], "art": m[2], "name": paar(m[3], wo, fehler), "text": None, "begriffe": []})
            elif zeile.startswith("? "):
                faecher[-1]["text"] = paar(zeile[2:], wo, fehler)
            else:
                p = paar(zeile, wo, fehler)
                fehler += [f"{wo}: zu lang ({len(t)}): {t}" for t in p.values() if len(t) > LAENGE]
                faecher[-1]["begriffe"].append(p)
    for f in faecher:
        if len(f["begriffe"]) != JE_FACH:
            fehler.append(f"{f['id']}: {len(f['begriffe'])} statt {JE_FACH} Begriffe")
        if not f["text"]:
            fehler.append(f"{f['id']}: Beschreibung fehlt")
        for s in ("de", "en"):
            alle = [b[s].lower() for b in f["begriffe"]]
            fehler += [f"{f['id']}: {t} steht zweimal da ({s})" for t in sorted({t for t in alle if alle.count(t) > 1})]
    if len({f["id"] for f in faecher}) != len(faecher):
        fehler.append("Zwei Fächer heißen gleich")
    auftraege = [paar(z.strip(), "auftraege.txt", fehler) for z in (HIER / "auftraege.txt").read_text("utf-8").splitlines() if z.strip() and not z.startswith("#")]
    anstoesse = [paar(z.strip(), "anstoesse.txt", fehler) for z in (HIER / "anstoesse.txt").read_text("utf-8").splitlines() if z.strip() and not z.startswith("#")]
    vorschriften = [paar(z.strip(), "vorschriften.txt", fehler) for z in (HIER / "vorschriften.txt").read_text("utf-8").splitlines() if z.strip() and not z.startswith("#")]
    if len(vorschriften) < 16:
        fehler.append("vorschriften.txt: braucht wenigstens sechzehn, sonst bekommen zwei Leute dieselbe")
    steckbrief: dict[str, list[dict[str, str]]] = {}
    for nr, roh in enumerate((HIER / "steckbrief.txt").read_text("utf-8").splitlines(), 1):
        zeile = roh.strip()
        if m := re.fullmatch(r"=== (\w+)", zeile):
            steckbrief[m[1]] = liste = []
        elif zeile and not zeile.startswith("#"):
            liste.append(paar(zeile, f"steckbrief.txt:{nr}", fehler))
    if set(steckbrief) != {"zuletzt", "belohnung"}:
        fehler.append(f"steckbrief.txt: braucht „zuletzt“ und „belohnung“, hat {sorted(steckbrief)}")
    if fehler:
        print(*fehler, sep="\n")
        return 1
    # Je Sprache eine Liste: So bleibt die Datei klein, und ein Begriff behält seine Nummer.
    for f in faecher:
        f["begriffe"] = {s: [b[s] for b in f["begriffe"]] for s in ("de", "en")}
    ZIEL.parent.mkdir(parents=True, exist_ok=True)
    ZIEL.write_text(json.dumps({"faecher": faecher, "auftraege": auftraege, "anstoesse": anstoesse, "vorschriften": vorschriften, **steckbrief}, ensure_ascii=False, separators=(",", ":")) + "\n", "utf-8")
    print(f"{len(faecher)} Fächer, {sum(len(f['begriffe']['de']) for f in faecher)} Begriffe, {len(auftraege)} Sonderaufträge, {len(anstoesse)} Anstöße, {len(vorschriften)} Vorschriften, {ZIEL.stat().st_size // 1024} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
