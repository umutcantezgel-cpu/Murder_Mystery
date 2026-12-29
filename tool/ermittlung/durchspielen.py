#!/usr/bin/env python3
"""Lässt viele Kapitel über die echten Knöpfe durchspielen, mehrere zugleich.

  python3 tool/ermittlung/durchspielen.py                alle Kapitel, Gerät und Sprache wechseln reihum
  python3 tool/ermittlung/durchspielen.py 3              dieselben mit anderer Zuteilung
  python3 tool/ermittlung/durchspielen.py 0 siegel       nur eine Akte (oder ein Kapitel, mehrere mit Komma)

Nennt am Ende jeden Fund einmal. Bilder dazu liegen in build/bild/durchspiel/. ZUGLEICH=2 schont kleine Rechner.
TASTEN=1 spielt nur mit den Tasten, die auch der Controller hat, am großen Bild. NEUSTART=1 beendet die App mitten in Szenen.
WILD=1 drückt dazwischen blind herum und geht auch einmal hinaus, danach muss es trotzdem weitergehen.
OHNE_NETZ=1 lässt ab der Titelseite jede Datei ausfallen.
ABGEBEN=1 löst nichts selbst, sondern gibt jede Aufgabe nach fünf Tipps ab.
"""
import json
import os
import re
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
REIHUM = [("handy", "de"), ("quer", "en"), ("klein", "de"), ("laptop", "en"), ("klein", "en"), ("quer", "de"), ("handy", "en"), ("pc", "de")]
AM_PC = [("laptop", "de"), ("pc", "en"), ("laptop", "en"), ("pc", "de")]


def main() -> int:
    runde = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    nur = sys.argv[2].split(",") if len(sys.argv) > 2 else [""]
    kapitel = json.loads((WURZEL / "content/ermittlung/index.json").read_text())["kapitel"]
    ordner = WURZEL / "build/durchspiel"
    ordner.mkdir(parents=True, exist_ok=True)
    for alt in ordner.glob("*_test.dart"):
        alt.unlink()
    # Jedes Kapitel bekommt seine eigene Datei und damit seinen eigenen Lauf.
    for i, k in enumerate(kapitel):
        if not any(k == n or k.startswith(n.rstrip("_") + "_") or not n for n in nur):
            continue
        reihe = AM_PC if "TASTEN" in os.environ else REIHUM
        geraet, sprache = reihe[(i + runde) % len(reihe)]
        (ordner / f"{k}_test.dart").write_text(
            "import '../../tool/ermittlung/durchspiel_test.dart';\n\n" f"void main() => durchspiele('{k}', '{geraet}', '{sprache}');\n"
        )
    lauf = subprocess.Popen(
        ["flutter", "test", "--no-pub", f"--concurrency={os.environ.get('ZUGLEICH', '3')}", *sorted(str(d.relative_to(WURZEL)) for d in ordner.glob("*_test.dart"))],
        cwd=WURZEL, env={**os.environ, "BILD": "1"}, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    )
    funde = []
    protokoll = (ordner / "protokoll.txt").open("w")
    for zeile in lauf.stdout:
        protokoll.write(zeile)
        protokoll.flush()
        if fund := re.match(r"(?:Shell: )?(\[\w+ (?:handy|klein|quer|laptop|pc) \w\w\] .*)", zeile):
            funde.append(fund[1])
            print(fund[1], flush=True)
        # Ein Absturz außerhalb des Spielers nennt keinen Fund.
        elif (tot := re.search(r": (\w+ (?:handy|klein|quer|laptop|pc) \w\w) \[E\]", zeile)) and not any(f.startswith(f"[{tot[1]}]") for f in funde):
            funde.append(f"[{tot[1]}] bricht ab, siehe Protokoll")
            print(funde[-1], flush=True)
    lauf.wait()
    print(f"{len(funde)} Funde, Protokoll: {ordner / 'protokoll.txt'}")
    return 1 if funde or lauf.returncode else 0


if __name__ == "__main__":
    sys.exit(main())
