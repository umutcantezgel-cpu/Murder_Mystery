"""Zwei Leute reden leise miteinander, und man versteht kein Wort: eine Schleife für jedes Paar.

Aus den Aufnahmen der Krimiabende (dieselben Stimmen wie überall, siehe HERKUNFT.md) werden einzelne Silben geschnitten und zu
neuen Sätzen gelegt: gleiche Stimmen, richtige Satzmelodie, kein einziges Wort. Dazu ein Zimmer, durch dessen Tür es kommt.
Die Schleife hat keine Naht: Sätze, die über das Ende reichen, gehen am Anfang weiter, und der Hall auch.

    gemurmel.py <repo>            schreibt assets/klang/musik/quelle_gemurmel_{paar,frauen,maenner}.ogg
"""
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

RATE = 24000
AKTEN = ('nachtexpress', 'ravensmoor', 'schlosskeller', 'abendfrieden', 'siegel', 'blue_palm')
# Wer zusammensteht: zwei Stimmen, dazu die Länge der Schleife in Sekunden. Die drei Längen gehen nicht ineinander auf.
PAARE = {'paar': ('jane', 'charles', 8.3), 'frauen': ('vera', 'mary', 7.7), 'maenner': ('george', 'paul', 8.9)}


def lies(datei):
    roh = subprocess.run(['ffmpeg', '-v', 'error', '-i', datei, '-f', 'f32le', '-ac', '1', '-ar', str(RATE), '-'], capture_output=True, check=True).stdout
    return np.frombuffer(roh, np.float32).astype(float)


def band(x, tief, hoch):
    f = np.fft.rfftfreq(len(x), 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) / (1 + (tief / np.maximum(f, 1)) ** 4) / (1 + (f / hoch) ** 4), len(x))


def hoehe(x):
    """Grundton einer Silbe oder 0, wenn sie keinen hat."""
    x = x[len(x) // 4:len(x) * 3 // 4]
    if len(x) < 900:
        return 0
    x = x - x.mean()
    a = np.fft.irfft(np.abs(np.fft.rfft(x, 2 * len(x))) ** 2)[:len(x)]
    von, bis = RATE // 330, min(RATE // 70, len(a) - 1)
    k = von + int(np.argmax(a[von:bis]))
    return RATE / k if a[k] > 0.35 * a[0] else 0


def silben(x):
    """Schneidet dort, wo die Stimme leiser wird. Dazu, ob danach eine Pause kommt."""
    h = RATE // 100
    e = np.sqrt(np.convolve(x ** 2, np.ones(3 * h) / (3 * h), 'same'))[::h]
    e = np.convolve(e, [0.25, 0.5, 0.25], 'same')
    laut = e > e.max() * 0.05
    schnitt = [i for i in range(2, len(e) - 2) if e[i] <= e[i - 1] and e[i] < e[i + 1] and e[i] < 0.72 * max(e[max(0, i - 12):i + 13].max(), 1e-9)]
    raus = []
    for a, b in zip(schnitt, schnitt[1:]):
        if not 9 <= b - a <= 34 or laut[a:b].mean() < 0.85:
            continue
        s = x[a * h:b * h]
        f = hoehe(s)
        if f:
            raus.append((s / (np.sqrt(np.mean(s ** 2)) + 1e-9), f, not laut[b:b + 14].all() and laut[b:b + 14].mean() < 0.35))
    return raus


def satz(vorrat, mitte, z, laenge):
    """Eine Reihe Silben: beginnt etwas höher, sinkt, und hört mit einer Silbe auf, die schon einmal am Ende stand."""
    fragt = z.uniform() < 0.25
    aus, zuletzt = np.zeros(0), None
    for k in range(laenge):
        u = k / max(laenge - 1, 1)
        ziel = mitte * (1.13 - 0.25 * u + (0.3 * max(0, u - 0.7) / 0.3 if fragt else 0)) * 2 ** (z.normal(0, 0.9) / 12)
        ende = k == laenge - 1
        wahl = [i for i, s in enumerate(vorrat) if s[2] == ende and i != zuletzt] or list(range(len(vorrat)))
        wahl = z.choice(wahl, min(len(wahl), 14), replace=False)
        zuletzt = min(wahl, key=lambda i: abs(np.log(vorrat[i][1] / ziel)))
        s = vorrat[zuletzt][0]
        tempo = z.uniform(1.0, 1.12)
        s = np.interp(np.arange(0, len(s) - 1, tempo), np.arange(len(s)), s) * (1 - 0.35 * u) * z.uniform(0.75, 1.1) * (1.25 if k % 3 == 1 else 1)
        ueber = min(len(aus), len(s), int(0.022 * RATE))
        w = np.sin(np.linspace(0, np.pi / 2, max(ueber, 1))) ** 2
        neu = np.zeros(len(aus) + len(s) - ueber)
        neu[:len(aus)] = aus
        if ueber:
            neu[len(aus) - ueber:len(aus)] *= 1 - w
            s = s.copy()
            s[:ueber] *= w
        neu[len(neu) - len(s):] += s
        aus = neu
    rand = int(0.03 * RATE)
    aus[:rand] *= np.linspace(0, 1, rand)
    aus[-rand:] *= np.linspace(1, 0, rand)
    return aus


def gespraech(leute, sekunden, z):
    n = int(sekunden * RATE)
    ton, t, wer = np.zeros(n), 0.0, 0
    while t < sekunden - 0.5:
        vorrat = leute[wer]
        mitte = float(np.median([s[1] for s in vorrat]))
        s = satz(vorrat, mitte, z, 2 if z.uniform() < 0.22 else int(z.integers(5, 12)))
        s = s[:int((sekunden - 0.3) * RATE)]
        np.add.at(ton, (int(t * RATE) + np.arange(len(s))) % n, s * (1, 0.86)[wer])
        t += len(s) / RATE + z.uniform(0.02, 0.42)
        wer = 1 - wer if z.uniform() < 0.8 else wer
    return ton


def zimmer(ton, z):
    """Durch die Tür: der Klang wird dunkel, ein kleines Zimmer antwortet, und von den Zischlauten bleibt ein Hauch."""
    n = len(ton)
    dunkel = band(ton, 130, 950) + 0.10 * band(ton, 1100, 3200)
    t = np.arange(n) / RATE
    hall = z.standard_normal(n) * np.exp(-t / 0.16) * (t > 0.006)
    echo = np.fft.irfft(np.fft.rfft(dunkel) * np.fft.rfft(band(hall, 180, 1500)), n)
    ton = dunkel / np.sqrt(np.mean(dunkel ** 2)) + 0.55 * echo / np.sqrt(np.mean(echo ** 2))
    # Leise reden heißt gleichmäßig reden.
    fenster = RATE // 12
    kern = np.exp(-0.5 * (np.minimum(np.arange(n), n - np.arange(n)) / fenster) ** 2)
    huelle = np.sqrt(np.maximum(np.fft.irfft(np.fft.rfft(ton ** 2) * np.fft.rfft(kern / kern.sum()), n), 1e-9))
    return ton / (huelle + 0.35 * np.median(huelle)) ** 0.45


def main(repo):
    besetzung = json.loads((repo / 'packages/mordakte_klang/werkstatt/besetzung.json').read_text())
    for name, (eins, zwei, sekunden) in PAARE.items():
        z = np.random.default_rng(1930 + len(name))
        leute = []
        for stimme in (eins, zwei):
            vorrat = []
            for akte in AKTEN:
                for rolle, wie in besetzung[akte].items():
                    if wie[0] == stimme:
                        for f in sorted((repo / f'assets/klang/stimme/{akte}').glob(f'g_{rolle}_*.ogg')):
                            vorrat += silben(lies(f))
            print(name, stimme, len(vorrat), 'Silben, davon am Ende', sum(s[2] for s in vorrat), 'Mitte', round(float(np.median([s[1] for s in vorrat]))), 'Hz')
            leute.append(vorrat)
        ton = zimmer(gespraech(leute, sekunden, z), z)
        ton *= 0.11 / np.sqrt(np.mean(ton ** 2))
        ton = np.tanh(ton * 1.15) / 1.15
        # Auf 44,1 kHz im Kreis umgerechnet, damit auch dabei keine Naht entsteht.
        n2 = round(len(ton) * 44100 / RATE)
        spektrum = np.zeros(n2 // 2 + 1, complex)
        alt = np.fft.rfft(ton)
        spektrum[:len(alt)] = alt
        ton = np.fft.irfft(spektrum, n2) * n2 / len(ton)
        ziel = repo / f'assets/klang/musik/quelle_gemurmel_{name}.ogg'
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', '44100', '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '1.5', str(ziel)], input=ton.astype(np.float32).tobytes(), check=True)
        print(ziel.name, f'{n2 / 44100:.2f} s, Spitze {np.abs(ton).max():.2f}, {ziel.stat().st_size // 1024} KB')


if __name__ == '__main__':
    main(Path(sys.argv[1]))
