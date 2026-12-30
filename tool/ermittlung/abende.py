#!/usr/bin/env python3
"""Spielt Abende allein mit Bots, je Akte ein eigener Lauf und mehrere zugleich (alle neun: rund sechs Minuten).

  python3 tool/ermittlung/abende.py                      alle zehn Akten
  python3 tool/ermittlung/abende.py ravensmoor,siegel    nur diese

MAL=4 spielt jeden Abend viermal anders. ZUGLEICH=2 schont kleine Rechner. Alles andere (SPRACHE, GROESSE, SAAT, BILD, REIHUM, OHNE_NETZ) steht in abend_test.dart.
"""
import os
import re
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
AKTEN = ["schlosskeller", "gewoelbe", "ravensmoor", "nachtexpress", "blue_palm", "sendeschluss", "abendfrieden", "siegel", "zartbitter", "maskenball"]


def main() -> int:
    akten = sys.argv[1].split(",") if len(sys.argv) > 1 else AKTEN
    mal = int(os.environ.get("MAL", "1"))
    ordner = WURZEL / "build/abende"
    ordner.mkdir(parents=True, exist_ok=True)
    for alt in ordner.glob("*_test.dart"):
        alt.unlink()
    for a in akten:
        for n in range(mal):
            saat = f", saat: {n + 1}" if mal > 1 else ""
            (ordner / f"{a}_{n + 1}_test.dart").write_text(f"import '../../tool/ermittlung/abend_test.dart';\n\nvoid main() => abende(['{a}']{saat});\n")
    lauf = subprocess.Popen(
        ["flutter", "test", "--no-pub", f"--concurrency={os.environ.get('ZUGLEICH', '4')}", *sorted(str(d.relative_to(WURZEL)) for d in ordner.glob("*_test.dart"))],
        cwd=WURZEL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
    )
    geschafft = funde = 0
    with (ordner / "protokoll.txt").open("w") as protokoll:
        for zeile in lauf.stdout:
            protokoll.write(zeile)
            protokoll.flush()
            if treffer := re.search(r"(FUND .*|.*geschafft, .*|.*ohne Netz gefragt: .*|.* \[E\].*)", zeile):
                print(treffer[1], flush=True)
                funde += "FUND" in treffer[1] or "[E]" in treffer[1]
                geschafft += ": geschafft" in treffer[1]
    lauf.wait()
    print(f"{geschafft} von {len(akten) * mal} Abenden geschafft, {funde} Funde, Protokoll: {ordner / 'protokoll.txt'}")
    return 1 if funde or geschafft < len(akten) * mal or lauf.returncode else 0


if __name__ == "__main__":
    sys.exit(main())
