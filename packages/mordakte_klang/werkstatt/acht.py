"""„Zartbitter 1908“, Kapitel 9: Acht Leute sagen „Ich.“, und am Ende kommt es von überall her: „Danke!“
Vor Gericht wissen sieben von ihnen sofort, was da gegrunzt hat: „Das ist die Heizung.“

Es sind die Stimmen, mit denen die acht im ganzen Kapitel reden (besetzung.json). Jede sagt es ein paarmal, und aus den
Aufnahmen wird ein ziemlich schiefer Chor. Er tritt an die Stelle der Person `chor` aus kapitelzitate.json.

    acht.py sprechen <arbeit> [--sprache=en]               (Umgebung mit pocket_tts)
    acht.py mischen <arbeit> <ordner> [--sprache=en]       (<ordner>: Arbeitsordner mit der Textliste des Kapitels)
"""
import json
import re
import subprocess
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

import stimme as S
from menge import band

LEUTE = 'valentin rosalie eugenie finchen florentin philippa balduin schutz_klein'.split()
WORTE = {'de': {'ich': 'Ich.', 'danke': 'Danke!', 'heizung': 'Das ist die Heizung.'}, 'en': {'ich': 'Me.', 'danke': 'Thanks!', 'heizung': "That's the heating."}}
SAETZE = {'heizung'}
MAL = 3
# Diese Stimmen sagen etwas anderes, wenn sie das Wort allein sagen sollen (nachgehört mit Whisper).
VERSPROCHEN = {('de', 'ich', 'azelma'): 'Eis'}


def sprechen(arbeit):
    import torch
    from pocket_tts import TTSModel

    torch.set_num_threads(2)
    arbeit.mkdir(exist_ok=True)
    modell = TTSModel.load_model(language=S.SPRACHEN[S.KURZ][1], quantize=True)
    for stimme in sorted({S.BESETZUNG['zartbitter'][w][0] for w in LEUTE}):
        probe = modell.get_state_for_audio_prompt(stimme)
        for was, wort in WORTE[S.KURZ].items():
            for k in range(5):
                if (arbeit / f'{S.KURZ}_{was}_{stimme}_{k}.wav').exists():
                    continue
                torch.manual_seed(1906 + 17 * k)
                sf.write(arbeit / f'{S.KURZ}_{was}_{stimme}_{k}.wav', modell.generate_audio(probe, ' '.join([wort] * (1 if was in SAETZE else MAL))).numpy(), S.RATE)


def teile(x):
    """Die einzelnen Wörter einer Aufnahme, oder nichts, wenn die Pausen dazwischen fehlen."""
    h = S.RATE // 100
    e = np.sqrt(np.convolve(x ** 2, np.ones(3 * h) / (3 * h), 'same'))[::h]
    stuecke = []
    for i in np.flatnonzero(e > e.max() * 0.05):
        if stuecke and i - stuecke[-1][1] <= 11:
            stuecke[-1][1] = i
        else:
            stuecke.append([i, i])
    stuecke = [(a, b) for a, b in stuecke if b - a >= 12]
    # Wer das Wort einmal weniger sagt, hat es immerhin zweimal gesagt.
    return [x[max(0, a - 2) * h:(b + 5) * h] for a, b in stuecke] if len(stuecke) in (MAL, MAL - 1) else []


def ganz(x):
    laut = np.flatnonzero(np.abs(x) > 0.05 * np.abs(x).max())
    return [x[max(0, laut[0] - 400):laut[-1] + 1200]]


def _lage(x, halbtoene, tempo=1.0):
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(S.RATE), '-ac', '1', '-i', '-', '-af', f'rubberband=pitch={2 ** (halbtoene / 12):.4f}:tempo={tempo:.4f}:formant=shifted',
                                         '-f', 'f32le', '-'], input=x.astype('f4').tobytes(), capture_output=True, check=True).stdout, 'f4').astype(float)


def _hall(x, tau, tief, hoch, z, lang=1.2):
    t = np.arange(int(lang * S.RATE)) / S.RATE
    h = band(z.standard_normal(len(t)) * np.exp(-t / tau) * (t > 0.008), tief, hoch)
    n = len(x) + len(h)
    y = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(h, n), n)[:len(x)]
    return y / (np.sqrt(np.mean(y ** 2)) + 1e-9) * np.sqrt(np.mean(x ** 2))


def _aufnahmen(arbeit, was):
    aus = {}
    for w in LEUTE:
        stimme, halb = S.BESETZUNG['zartbitter'][w][:2]
        if (S.KURZ, was, stimme) in VERSPROCHEN:
            continue
        rufe = [y for f in sorted(arbeit.glob(f'{S.KURZ}_{was}_{stimme}_?.wav')) for y in (ganz if was in SAETZE else teile)(sf.read(f)[0])]
        if rufe:
            mitte = np.median([len(y) for y in rufe])
            rufe.sort(key=lambda y: abs(len(y) - mitte))
            aus[w] = [_lage(y / (np.sqrt(np.mean(y ** 2)) + 1e-9) * 0.1, halb) for y in rufe[:4]]
    return aus


def ich(leute, z):
    """Fast gleichzeitig. Nur der kleine Schutzmann hat noch einen Augenblick überlegt."""
    x = np.zeros(int(2.0 * S.RATE))
    for k, (w, rufe) in enumerate(leute.items()):
        spaet = w == 'schutz_klein'
        y, ab = rufe[k % len(rufe)], int((0.74 if spaet else 0.05 + 0.022 * ((k * 5) % 8)) * S.RATE)
        y = y[:len(x) - ab]
        x[ab:ab + len(y)] += y * (0.8 if spaet else z.uniform(0.75, 1.1))
    return x + 0.28 * _hall(x, 0.28, 200, 3200, z)


def heizung(leute, z):
    """Sieben Leute gleichzeitig, sehr sicher."""
    def huelle(y):
        n = S.RATE // 25
        e = np.convolve(np.abs(y), np.ones(n) / n, 'same')
        return e - e.mean()

    x = np.zeros(int(3.0 * S.RATE))
    lang = float(np.median([len(r[0]) for r in leute.values()]))
    rand = S.RATE // 8
    for k, (w, rufe) in enumerate((w, r) for w, r in leute.items() if w != 'schutz_klein'):
        y = min(rufe, key=lambda y: abs(len(y) - lang))
        # Alle gleich lang, dann so weit schieben, bis die Silben aufeinanderliegen.
        y = _lage(y, 0, len(y) / lang)
        ab = rand
        if k:
            e, g = huelle(x), huelle(y)
            ab = max(range(0, 2 * rand, 60), key=lambda a: float(np.dot(e[a:a + len(g)], g[:len(e) - a])))
        ab = max(0, ab + int(z.uniform(-0.012, 0.018) * S.RATE))
        y = y[:len(x) - ab]
        x[ab:ab + len(y)] += y * z.uniform(0.8, 1.05)
    return x + 0.2 * _hall(x, 0.3, 180, 3000, z)


def danke(leute, z):
    """Aus dem Gießsaal, aus der Küche, durch das Sprachrohr und vom Tor."""
    x = np.zeros(int(4.0 * S.RATE))
    alle = list(leute.items())
    orte = [(0.05, 1.0, 180, 5000, 0.35, 0.3), (0.62, 0.8, 200, 3000, 0.6, 0.45), (1.2, 0.75, 520, 1900, 0.25, 0.1), (1.75, 0.5, 260, 1500, 0.8, 0.6), (2.2, 0.32, 260, 1100, 1.0, 0.7)]
    for nr, (ab, g, tief, hoch, nass, tau) in enumerate(orte):
        ort = np.zeros_like(x)
        for k in range(3 if nr < 4 else 8):
            w, rufe = alle[(nr * 2 + k * (3 if nr < 4 else 1)) % len(alle)]
            y, a = rufe[(nr + k) % len(rufe)], int((ab + 0.09 * k * z.uniform(0.5, 1.4)) * S.RATE)
            y = y[:len(x) - a]
            ort[a:a + len(y)] += y * z.uniform(0.7, 1)
        ort = band(ort, tief, hoch)
        x += g * (ort + nass * _hall(ort, tau, tief, hoch, z))
    return x


def mischen(arbeit, ordner):
    z = np.random.default_rng(1908)
    (ordner / 'roh').mkdir(exist_ok=True)
    stand = ordner / 'stand_lied.json'
    sofort = json.loads(stand.read_text()) if stand.exists() else {}
    for zeile, (s, st) in S._liste(ordner).items():
        was = next((w for w, wort in WORTE[S.KURZ].items() if s.strip('„“”" ').rstrip('.!,') == wort.rstrip('.!')), None)
        if was and st == S.BESETZUNG['zartbitter']['chor'][0]:
            leute = _aufnahmen(arbeit, was)
            x = {'ich': ich, 'danke': danke, 'heizung': heizung}[was](leute, z)
            ende = np.flatnonzero(np.abs(x) > 0.004 * np.abs(x).max())[-1]
            x = x[:ende + 1]
            x[-S.RATE // 5:] *= np.linspace(1, 0, S.RATE // 5)
            sf.write(ordner / 'roh' / f'{zeile}_99.wav', x / np.abs(x).max() * 0.6, S.RATE)
            sofort[zeile] = {'versuche': 1000, 'bester': 99, 'wert': 1.0, 'gut': True, 'gesungen': True}
            print(S.KURZ, was, zeile, f'{len(x) / S.RATE:.1f} s', {w: len(r) for w, r in leute.items()})
    stand.write_text(json.dumps(sofort, ensure_ascii=False, indent=0))


if __name__ == '__main__':
    befehl, *rest = sys.argv[1:]
    if rest[-1].startswith('--sprache='):
        S.KURZ = rest.pop().split('=')[1]
        S.STIMME, S.SPRACHE = S.SPRACHEN[S.KURZ]
    {'sprechen': sprechen, 'mischen': mischen}[befehl](*map(Path, rest))
