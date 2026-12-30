#!/usr/bin/env python3
"""Spielt Krimiabende, bei denen jeder am eigenen Gerät sitzt: ein Gastgeber und drei Gäste, nur mit den Tasten des Controllers.

  python3 tool/ermittlung/online_spielen.py                    alle zehn Akten nacheinander
  python3 tool/ermittlung/online_spielen.py ravensmoor,siegel  nur diese

Jedes Gerät ist ein eigener Lauf von abend_test.dart. Der Vermittler dazwischen ist die Attrappe aus mordakte_netz, der echte
Server bleibt außen vor. GAESTE=5 für mehr Gäste, sonst dieselben Schalter wie dort (SPRACHE, GROESSE, SAAT, SPUR, BILD, LANG_FASSUNG).
NEUSTART=1 schließt an jedem Gerät mitten im Abend die App und kehrt über die Startseite zurück, GERAETE=1 gibt den Gästen
Handys und ein Tablet. ZEIGER=gemischt spielt ohne Tasten, der Gastgeber mit der Maus, die Gäste mit dem Finger. WILD=1 drückt an
jedem Gerät dazwischen blind herum.
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
AKTEN = ["schlosskeller", "gewoelbe", "ravensmoor", "nachtexpress", "blue_palm", "sendeschluss", "abendfrieden", "siegel", "zartbitter", "maskenball"]
GAESTE = int(os.environ.get("GAESTE", "3"))
PORT = int(os.environ.get("PORT", "4477"))


def spiele(akte: str) -> list[str]:
    ordner = WURZEL / f"build/online/{akte}"
    shutil.rmtree(ordner, ignore_errors=True)
    ordner.mkdir(parents=True)
    # Jedes Gerät bekommt seine eigene Datei und damit seinen eigenen Lauf.
    for platz in range(GAESTE + 1):
        (ordner / f"geraet_{platz}_test.dart").write_text(
            "import '../../../tool/ermittlung/abend_test.dart';\n\n" f"void main() => onlineAbend('{akte}', {platz}, gaeste: {GAESTE}, ordner: 'build/online/{akte}');\n"
        )
    lauf = subprocess.Popen(
        ["flutter", "test", "--no-pub", f"--concurrency={GAESTE + 1}", f"--dart-define=MORDAKTE_RELAY_URL=http://127.0.0.1:{PORT}", *sorted(str(d.relative_to(WURZEL)) for d in ordner.glob("*_test.dart"))],
        cwd=WURZEL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    )
    funde, geschafft = [], 0
    with (ordner / "protokoll.txt").open("w") as protokoll:
        for zeile in lauf.stdout:
            protokoll.write(zeile)
            protokoll.flush()
            if treffer := re.search(r"(FUND .*|\w+ (?:Gastgeber|Gast \d): .*)", zeile):
                print(treffer[1], flush=True)
                geschafft += ": geschafft" in zeile
                if treffer[1].startswith("FUND"):
                    funde.append(treffer[1])
    lauf.wait()
    print(f"{akte}: {geschafft} von {GAESTE + 1} Geräten bei der Belohnung, {len(funde)} Funde, Protokoll: {ordner / 'protokoll.txt'}", flush=True)
    return funde if geschafft == GAESTE + 1 else [*funde, f"{akte}: nicht alle bei der Belohnung"]


def main() -> int:
    akten = sys.argv[1].split(",") if len(sys.argv) > 1 else AKTEN
    vermittler = subprocess.Popen(["dart", "run", "tool/e2e/attrappe.dart", str(PORT)], cwd=WURZEL, stdout=subprocess.PIPE, text=True)
    try:
        # Die zweite Zeile kommt, wenn er Verbindungen annimmt.
        vermittler.stdout.readline()
        funde = [f for akte in akten for f in spiele(akte)]
    finally:
        vermittler.terminate()
    return 1 if funde else 0


if __name__ == "__main__":
    sys.exit(main())
