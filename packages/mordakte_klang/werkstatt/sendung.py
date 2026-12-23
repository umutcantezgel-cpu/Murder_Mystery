"""Sendungen des Nachtradios und andere Szenen der großen Geschichte, fertig gemischt mit Kennmelodie, Musik und Geräuschen.

    python sendung.py texte  <arbeit> <sendungen.json> [--sprache=en]
    python stimme.py sprechen <arbeit> [--sprache=en]
    python stimme.py pruefen <arbeit> [--sprache=en]
    python sendung.py mischen <arbeit> <sendungen.json> <ordner> [--sprache=en]

Die Datei nennt je Sendung ihre Folge. Ein Eintrag ist ein Geräusch oder ein
Einsatz aus assets/klang ("stich_radio3"), eine Pause in Sekunden (1.5) oder eine
Zeile {"wer": "nachtradio", "de": "…", "en": "…"}; ohne `wer` liest der Erzähler.
Wer mit welcher Stimme spricht, steht in besetzung.json unter `kapitel`.

    {"probe": {"musik": "nachtradio", "atmo": "buero", "folge": ["stich_radio", {"wer": "nachtradio", "de": "Guten Abend."}]}}
"""
import json
import sys
import tempfile
from pathlib import Path

import stimme
from hoerspiel import mische


def texte(arbeit, quelle):
    alle = {}
    for name, x in json.loads(quelle.read_text()).items():
        zeilen = {}
        for i, z in enumerate(x['folge']):
            if isinstance(z, dict):
                wer = z.get('wer', '')
                rolle = stimme.besetzt('geschichte_00', x.get('akte'), wer) if wer else [stimme.STIMME, 0]
                zeilen[f'zeile|{wer}|{i}|{json.dumps(rolle)}'] = z[stimme.KURZ]
        alle[f'kapitel/{name}'] = zeilen
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print(len(stimme.liste(arbeit)), 'Abschnitte')


def mischen(arbeit, quelle, ordner):
    ordner.mkdir(parents=True, exist_ok=True)
    fertig, alle = stimme.stand(arbeit), stimme.lade(arbeit)
    for name, x in json.loads(quelle.read_text()).items():
        with tempfile.TemporaryDirectory() as t:
            folge = []
            zeilen = {int(k.split('|')[2]): (k, text) for k, text in alle[f'kapitel/{name}'].items()}
            for i, z in enumerate(x['folge']):
                if i not in zeilen:
                    folge.append(str(z))
                    continue
                rede = Path(t) / f'{i}.ogg'
                if stimme.aufnahme(arbeit, fertig, stimme.teile(f'kapitel/{name}', *zeilen[i]), rede, knapp=True) is None:
                    sys.exit(f'{name}: ohne Aufnahme: {zeilen[i][1]}')
                folge += [rede, '0.45']
            mische(x.get('akte'), ordner / f'{name}.mp3', folge, rate='96k', musik=x['musik'], atmo=x.get('atmo'))


if __name__ == '__main__':
    befehl, *rest = sys.argv[1:]
    if rest[-1].startswith('--sprache='):
        stimme.KURZ = rest.pop().split('=')[1]
        stimme.STIMME, stimme.SPRACHE = stimme.SPRACHEN[stimme.KURZ]
    {'texte': texte, 'mischen': mischen}[befehl](*map(Path, rest))
