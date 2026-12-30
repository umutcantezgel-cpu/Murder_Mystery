"""Eine ganze Stadt zählt mit: der Countdown vor Kapitel 12 der großen Geschichte.

Zwölf Stimmen (dieselben wie überall, siehe HERKUNFT.md) rufen je zweimal „Zwölf! Elf! Zehn!“. Jede Aufnahme wird geteilt,
und aus vielen leicht verschobenen Abzügen wird eine Menge, die von „Zwölf“ bis „Zehn“ näher kommt. Das Ergebnis sind drei
Zeilen der Person `menge` im Band `menge`.

    menge.py sprechen <arbeit> [--sprache=en]     (Umgebung mit pocket_tts)
    menge.py mischen <repo> <arbeit> [--sprache=en]
"""
import json
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

import stimme as S

STIMMEN = 'anna azelma charles eponine eve fantine george jane mary michael paul vera'.split()
RUFE = {'de': ['Zwölf!', 'Elf!', 'Zehn!'], 'en': ['Twelve!', 'Eleven!', 'Ten!']}

# Hier hat jemand etwas anderes gerufen (nachgehört mit Whisper).
VERSPROCHEN = {'de_azelma_1', 'de_eve_1', 'de_vera_0', 'de_vera_1'}


def sprechen(arbeit):
    import torch
    from pocket_tts import TTSModel

    torch.set_num_threads(1)
    modell = TTSModel.load_model(language=S.SPRACHEN[S.KURZ][1], quantize=True)
    for wer in STIMMEN:
        stimme = modell.get_state_for_audio_prompt(wer)
        for k in range(2):
            torch.manual_seed(100 + k)
            sf.write(arbeit / f'{S.KURZ}_{wer}_{k}.wav', modell.generate_audio(stimme, ' '.join(RUFE[S.KURZ])).numpy(), S.RATE)


def teile(x):
    """Die drei Rufe einer Aufnahme, oder nichts, wenn die Pausen dazwischen fehlen."""
    h = S.RATE // 100
    e = np.sqrt(np.convolve(x ** 2, np.ones(3 * h) / (3 * h), 'same'))[::h]
    stuecke = []
    for i in np.flatnonzero(e > e.max() * 0.06):
        if stuecke and i - stuecke[-1][1] <= 9:
            stuecke[-1][1] = i
        else:
            stuecke.append([i, i])
    stuecke = [(a, b) for a, b in stuecke if b - a >= 12]
    return [x[max(0, a - 2) * h:(b + 6) * h] for a, b in stuecke] if len(stuecke) == 3 else []


def band(x, tief, hoch):
    f = np.fft.rfftfreq(len(x), 1 / S.RATE)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (tief / np.maximum(f, 1)) ** 4) / (1 + (f / hoch) ** 4), len(x))


def menge(rufe, naehe, zufall):
    """Aus einzelnen Rufen eine Menge. [naehe] 0 bis 1: wie nah und wie viele."""
    lang = int(2.1 * S.RATE)
    trocken, fern = np.zeros(lang), np.zeros(lang)
    for k in range(int(40 + 50 * naehe)):
        x = rufe[zufall.integers(len(rufe))]
        # Rufen heißt höher und kürzer reden, mit mehr Druck in der Mitte.
        hoch = zufall.uniform(0.94, 1.24)
        x = np.interp(np.arange(0, len(x) - 1, hoch), np.arange(len(x)), x)
        x = x / (np.sqrt(np.mean(x ** 2)) + 1e-9) * 0.2
        x = np.tanh(2.2 * (x + 0.8 * band(x, 900, 3200)))
        weit = zufall.uniform(0, 1) ** (0.5 + 1.5 * naehe)
        ab = int((0.02 + 0.05 * k / 90 + zufall.gamma(1.4, 0.035) + 0.12 * weit) * S.RATE)
        n = min(len(x), lang - ab)
        ziel = fern if weit > 0.5 else trocken
        ziel[ab:ab + n] += x[:n] * (1 - 0.7 * weit) * zufall.uniform(0.5, 1)
    ton = band(trocken, 260, 2600 + 2400 * naehe) * (0.35 + 0.65 * naehe) + band(fern, 220, 1700) * 0.8
    # Der Hang wirft es zurück, und dazwischen liegen lauter Dächer.
    t = np.arange(int(1.3 * S.RATE)) / S.RATE
    hall = zufall.standard_normal(len(t)) * np.exp(-t / 0.34) * (t > 0.012)
    echo = np.fft.irfft(np.fft.rfft(ton, 2 * lang) * np.fft.rfft(band(hall, 200, 1900), 2 * lang), 2 * lang)[:lang]
    ton = ton / np.sqrt(np.mean(ton ** 2)) + (1.05 - 0.5 * naehe) * echo / np.sqrt(np.mean(echo ** 2))
    ton[-S.RATE // 3:] *= np.linspace(1, 0, S.RATE // 3) ** 1.5
    return ton / np.abs(ton).max() * (0.5 + 0.35 * naehe)


def mischen(repo, arbeit):
    zufall = np.random.default_rng(1112)
    alle = [t for f in sorted(arbeit.glob(f'{S.KURZ}_*_?.wav')) if f.stem not in VERSPROCHEN and (t := teile(sf.read(f)[0]))]
    datei = repo / 'assets/klang/stimme' / ('' if S.KURZ == 'de' else S.KURZ) / 'menge/zeilen.band'
    datei.parent.mkdir(exist_ok=True)
    verzeichnis, blob = {}, b''
    for i, (wort, naehe) in enumerate(zip(RUFE[S.KURZ], (0.1, 0.5, 1.0))):
        ton = menge([t[i] for t in alle], naehe, zufall)
        sf.write(arbeit / f'menge_{S.KURZ}_{i}.wav', ton, S.RATE)
        roh = subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(S.RATE), '-ac', '1', '-i', '-', '-map_metadata', '-1', '-c:a', 'libopus', '-b:a', '40k',
                              '-application', 'audio', '-f', 'ogg', '-'], input=ton.astype('f4').tobytes(), capture_output=True, check=True).stdout
        verzeichnis[str(S.pruefsumme(f'menge: {wort}'))] = [len(blob), len(roh), round(1000 * len(ton) / S.RATE)]
        blob += roh
    kopf = json.dumps(verzeichnis, separators=(',', ':')).encode()
    datei.write_bytes(len(kopf).to_bytes(4, 'little') + kopf + blob)
    print(datei.relative_to(repo), len(alle), 'Aufnahmen,', len(verzeichnis), 'Zeilen')


if __name__ == '__main__':
    befehl, *rest = sys.argv[1:]
    if rest[-1].startswith('--sprache='):
        S.KURZ = rest.pop().split('=')[1]
        S.STIMME, S.SPRACHE = S.SPRACHEN[S.KURZ]
    {'sprechen': sprechen, 'mischen': mischen}[befehl](*map(Path, rest))
