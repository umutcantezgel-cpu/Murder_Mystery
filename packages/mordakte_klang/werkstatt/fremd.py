"""Ein Satz in einer Sprache, die weder Deutsch noch Englisch ist: Das Radio in „Nachtexpress“ 3 empfängt Mailand.

Gesprochen wird mit dem Modell der Sprache, von einer der erlaubten Stimmen (HERKUNFT.md). Die Rolle steht in kapitelzitate.json,
die Aufnahme tritt an die Stelle der gewöhnlichen und geht danach denselben Weg.

    fremd.py <arbeit> [--sprache=en]       (Umgebung mit pocket_tts, <arbeit>: Ordner mit der Textliste)
"""
import json
import sys
from pathlib import Path

import soundfile as sf

import stimme as S

SAETZE = {'Buonasera': ('italian', 4)}


def sprechen(arbeit):
    import torch
    from pocket_tts import TTSModel

    torch.set_num_threads(2)
    (arbeit / 'roh').mkdir(exist_ok=True)
    stand = arbeit / 'stand_lied.json'
    sofort = json.loads(stand.read_text()) if stand.exists() else {}
    for zeile, (s, stimme) in S._liste(arbeit).items():
        fund = next((v for k, v in SAETZE.items() if k in s), None)
        if fund:
            sprache, wahl = fund
            modell = TTSModel.load_model(language=sprache, quantize=True)
            probe = modell.get_state_for_audio_prompt(stimme)
            for k in range(6):
                torch.manual_seed(1958 + k)
                sf.write(arbeit / f'fremd_{sprache}_{k}.wav', modell.generate_audio(probe, s.strip('„“”" ')).numpy(), S.RATE)
            x = sf.read(arbeit / f'fremd_{sprache}_{wahl}.wav')[0]
            sf.write(arbeit / 'roh' / f'{zeile}_99.wav', x, S.RATE)
            sofort[zeile] = {'versuche': 1000, 'bester': 99, 'wert': 1.0, 'gut': True, 'gesungen': True}
            print(sprache, stimme, zeile, f'{len(x) / S.RATE:.1f} s')
    stand.write_text(json.dumps(sofort, ensure_ascii=False, indent=0))


if __name__ == '__main__':
    sprechen(Path(next(a for a in sys.argv[1:] if not a.startswith('--'))))
