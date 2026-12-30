#!/usr/bin/env python3
"""Drückt auf allen Seiten des Spiels wild herum (affe_test.dart), vier Läufe zugleich, und nennt die Funde.

  python3 tool/ermittlung/affe.py

TEILE=2 für weniger Läufe. MAL=4 mit NUR=/altstadt geht dieselben Seiten viermal, jedes Mal anders. Sonst dieselben Schalter wie dort (NUR, SCHRITTE, SAAT, SPRACHE, GROESSE, SCHRIFT). Der Vermittler
für Runden ist die Attrappe aus mordakte_netz, der echte Server bleibt außen vor.
"""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
TEILE = int(os.environ.get("TEILE", "4"))
PORT = int(os.environ.get("PORT", "4478"))
MAL = int(os.environ.get("MAL", "0"))
SAAT = int(os.environ.get("SAAT", "1"))
# NETZ=1: statt zu drücken jede Seite ohne Netz öffnen (ohne_netz_test.dart).
NETZ = os.environ.get("NETZ") == "1"


def main() -> int:
    ordner = WURZEL / "build/affe"
    shutil.rmtree(ordner, ignore_errors=True)
    ordner.mkdir(parents=True)
    for teil in range(MAL or TEILE):
        was = f"saat: {SAAT + teil}" if MAL else f"teil: {teil}, von: {TEILE}"
        ruf = ("ohne_netz_test", f"ohneNetz(teil: {teil}, von: {TEILE})") if NETZ else ("affe_test", f"affe({was}, attrappe: false)")
        (ordner / f"teil_{teil}_test.dart").write_text(f"import '../../tool/ermittlung/{ruf[0]}.dart';\n\nvoid main() => {ruf[1]};\n")
    vermittler = subprocess.Popen(["dart", "run", "tool/e2e/attrappe.dart", str(PORT)], cwd=WURZEL, stdout=subprocess.PIPE, text=True)
    funde = 0
    try:
        # Die zweite Zeile kommt, wenn er Verbindungen annimmt.
        vermittler.stdout.readline()
        lauf = subprocess.Popen(
            ["flutter", "test", "--no-pub", f"--concurrency={TEILE}", f"--dart-define=MORDAKTE_RELAY_URL=http://127.0.0.1:{PORT}", *sorted(str(d.relative_to(WURZEL)) for d in ordner.glob("*_test.dart"))],
            cwd=WURZEL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
        )
        with (ordner / "protokoll.txt").open("w") as protokoll:
            for zeile in lauf.stdout:
                protokoll.write(zeile)
                protokoll.flush()
                if treffer := re.search(r"(FUND .*|FINGER .*|ABBRUCH .*|  zuletzt: .*|\S+: \d+ verschiedene Knöpfe.*)", zeile):
                    print(treffer[1], flush=True)
                    funde += treffer[1].startswith(("FUND", "ABBRUCH"))
        lauf.wait()
    finally:
        vermittler.terminate()
    print(f"{funde} Funde, Protokoll: {ordner / 'protokoll.txt'}, Bilder: build/bild/affe", flush=True)
    return 1 if funde or lauf.returncode else 0


if __name__ == "__main__":
    sys.exit(main())
