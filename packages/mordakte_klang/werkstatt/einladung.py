"""Gesprochene Einladungen: eine Hörnachricht je Akte, die der Gastgeber vor
dem Abend verschickt. Texte, Stimmen und Geräusche stehen in einladungen.json.

    python einladung.py texte <arbeit> [--sprache=en]
    python stimme.py sprechen <arbeit> [--sprache=en]
    python stimme.py pruefen <arbeit> [--sprache=en]
    python einladung.py mischen <arbeit> [--sprache=en]

Das Ergebnis liegt in assets/klang/einladung/ (Deutsch) und …/en/ als MP3,
denn jedes Telefon und jeder Messenger spielt es ab. Mit dabei ist die
Tonprobe für „Stimme probieren“ (assets/klang/stimme/tonprobe_<sprache>.ogg),
nur Stimme, denn die Musik spielt die App selbst.
"""
import json
import sys
import tempfile
from pathlib import Path

import stimme
from hoerspiel import KLANG, mische

TEXTE = json.loads((Path(__file__).parent / 'einladungen.json').read_text())
AKTEN = [a for a in TEXTE if a not in ('schluss', 'tonprobe')]


def texte(arbeit):
    arbeit.mkdir(parents=True, exist_ok=True)
    alle = {a: {'einladung': f"{TEXTE[a][stimme.KURZ]}\n\n{TEXTE['schluss'][stimme.KURZ]}"} for a in AKTEN}
    alle['tonprobe'] = {'tonprobe': TEXTE['tonprobe'][stimme.KURZ]}
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print(len(stimme.liste(arbeit)), 'Abschnitte')


def mischen(arbeit):
    ordner = KLANG / 'einladung' / ('' if stimme.KURZ == 'de' else stimme.KURZ)
    ordner.mkdir(parents=True, exist_ok=True)
    fertig = stimme.stand(arbeit)
    with tempfile.TemporaryDirectory() as t:
        for akte, x in stimme.lade(arbeit).items():
            if akte == 'tonprobe':
                stimme.aufnahme(arbeit, fertig, stimme.teile(akte, 'tonprobe', x['tonprobe']), KLANG / f'stimme/tonprobe_{stimme.KURZ}.ogg')
                continue
            rede = Path(t) / f'{akte}.ogg'
            if stimme.aufnahme(arbeit, fertig, stimme.teile(akte, 'einladung', x['einladung']), rede) is None:
                print('ohne Aufnahme:', akte)
                continue
            mische(akte, ordner / f'{akte}.mp3', [*TEXTE[akte]['klang'], rede], rate='64k')


if __name__ == '__main__':
    befehl, arbeit, *rest = sys.argv[1:]
    if rest:
        stimme.KURZ = rest[0].split('=')[1]
        stimme.STIMME, stimme.SPRACHE = stimme.SPRACHEN[stimme.KURZ]
    {'texte': texte, 'mischen': mischen}[befehl](Path(arbeit))
