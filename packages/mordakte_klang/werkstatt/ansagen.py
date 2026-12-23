"""Kurze Sätze des Erzählers, die zu keiner Akte gehören: die Tonprobe beim
Einrichten und die Zeitansagen der Rundenuhr. Texte in ansagen.json.

    python ansagen.py texte <arbeit> [--sprache=en]
    python stimme.py sprechen <arbeit> [--sprache=en]
    python stimme.py pruefen <arbeit> [--sprache=en]
    python ansagen.py packen <arbeit> [--sprache=en]

Das Ergebnis liegt in assets/klang/stimme/<name>_<sprache>.ogg.
"""
import json
import sys
from pathlib import Path

import stimme
from hoerspiel import KLANG

TEXTE = json.loads((Path(__file__).parent / 'ansagen.json').read_text())


def texte(arbeit):
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps({'ansagen': {n: t[stimme.KURZ] for n, t in TEXTE.items()}}, ensure_ascii=False, indent=1))
    print(len(stimme.liste(arbeit)), 'Abschnitte')


def packen(arbeit):
    fertig = stimme.stand(arbeit)
    for name, text in stimme.lade(arbeit)['ansagen'].items():
        if stimme.aufnahme(arbeit, fertig, stimme.teile('ansagen', name, text), KLANG / f'stimme/{name}_{stimme.KURZ}.ogg') is None:
            print('ohne Aufnahme:', name)


if __name__ == '__main__':
    befehl, arbeit, *rest = sys.argv[1:]
    if rest:
        stimme.KURZ = rest[0].split('=')[1]
        stimme.STIMME, stimme.SPRACHE = stimme.SPRACHEN[stimme.KURZ]
    {'texte': texte, 'packen': packen}[befehl](Path(arbeit))
