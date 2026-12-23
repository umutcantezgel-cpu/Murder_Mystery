"""Stimmengewirr für Kapitel, in denen gefeiert oder gegessen wird.

    python gaeste.py <repo>

Es entsteht aus den eigenen, schon aufgenommenen Kapitelstimmen: viele kurze
Stücke übereinander, jede Person an ihrem Platz, Höhen und Raum so, als säße
man ein paar Tische weiter. Verstehen kann man nichts. Dazu klirren Gläser und
Besteck aus dem Klangpaket. Schreibt atmo_fest.ogg (Fest im Gewölbe) und
atmo_tafel.ogg (Abendessen im Herrenhaus) nach assets/klang/musik.
"""
import json, struct, subprocess, sys
from pathlib import Path

import numpy as np

RATE, SEK = 44100, 40
N = RATE * SEK


def lies(roh=None, datei=None):
    quelle = ['-i', 'pipe:0'] if roh is not None else ['-i', str(datei)]
    r = subprocess.run(['ffmpeg', '-v', 'error', *quelle, '-ac', '1', '-ar', str(RATE), '-f', 'f32le', '-'], input=roh, capture_output=True, check=True)
    return np.frombuffer(r.stdout, '<f4')


def zeilen(repo, kapitel):
    """Alle Aufnahmen eines Kapitelbands ab zwei Sekunden."""
    band = (repo / f'assets/klang/stimme/{kapitel}/zeilen.band').read_bytes()
    kopf = struct.unpack('<I', band[:4])[0]
    for ab, laenge, ms, *_ in json.loads(band[4:4 + kopf]).values():
        if ms > 2000:
            yield band[4 + kopf + ab:4 + kopf + ab + laenge]


def ring(ziel, stueck, ab, links, rechts):
    """Mischt so, dass über das Ende hinaus am Anfang weitergeht."""
    wo = (int(ab) + np.arange(len(stueck))) % N
    ziel[0][wo] += stueck * links
    ziel[1][wo] += stueck * rechts


def filtere(x, kurve):
    """Klangfarbe über das Spektrum. Der Ring bleibt nahtlos."""
    f = np.fft.rfftfreq(x.shape[-1], 1 / RATE)
    return np.fft.irfft(np.fft.rfft(x) * kurve(f), x.shape[-1])


def hall(x, t60, z, dumpf):
    n = int(t60 * RATE)
    aus = np.zeros_like(x)
    for k in range(2):
        h = z.standard_normal(n) * 10 ** (-3 * np.arange(n) / n)
        h[:int(0.012 * RATE)] = 0
        h /= np.sqrt((h ** 2).sum())
        lang = np.zeros(N)
        lang[:n] = h
        aus[k] = np.fft.irfft(np.fft.rfft(x[k]) * np.fft.rfft(lang), N)
    return filtere(aus, lambda f: 1 / (1 + (f / dumpf) ** 2))


def misch(repo, name, kapitel, plaetze, samen, *, dichte, dumpf, t60, nass, dinge, bett, pegel):
    z = np.random.default_rng(samen)
    vorrat = list(zeilen(repo, kapitel[0])) + (list(zeilen(repo, kapitel[1])) if len(kapitel) > 1 else [])
    z.shuffle(vorrat)
    vorrat = [lies(roh=v) for v in vorrat[:plaetze * 7]]
    b = np.zeros((2, N))
    for platz in range(plaetze):
        lage, nah = z.uniform(-1, 1), z.uniform(0.35, 1)
        links, rechts = nah * np.cos((lage + 1) * np.pi / 4), nah * np.sin((lage + 1) * np.pi / 4)
        t = z.uniform(0, SEK)
        ende = t + SEK
        tempo = z.uniform(0.94, 1.07)
        while t < ende - 2:
            # Aus der Mitte einer Aufnahme ein Stück von ein bis drei Sekunden, weich aus und ein.
            v = vorrat[z.integers(len(vorrat))]
            n = min(int(z.uniform(0.9, 2.8) * RATE), len(v))
            i = z.integers(0, len(v) - n + 1)
            s = v[i:i + n].astype(float)
            s = np.interp(np.arange(0, n - 1, tempo), np.arange(n), s)
            s /= np.sqrt((s ** 2).mean()) + 1e-6
            r = int(0.12 * RATE)
            s[:r] *= np.linspace(0, 1, r)
            s[-r:] *= np.linspace(1, 0, r)
            ring(b, s * z.uniform(0.6, 1.1), t * RATE, links, rechts)
            t += n / RATE + z.exponential(dichte)
    b = filtere(b, lambda f: 1 / (1 + (f / dumpf) ** 3) * (f / (f + 160)))
    b /= np.sqrt((b ** 2).mean())
    for datei, mal, laut in dinge:
        s = lies(datei=repo / f'assets/klang/{datei}.ogg').astype(float)
        s = s[:N] / (np.abs(s).max() + 1e-6)
        for _ in range(mal):
            lage = z.uniform(-0.9, 0.9)
            ring(b, s * laut * z.uniform(0.4, 1), z.uniform(0, N), np.cos((lage + 1) * np.pi / 4), np.sin((lage + 1) * np.pi / 4))
    b = b * (1 - nass) + hall(b, t60, z, 3000) * nass
    if bett:
        # Der Raum selbst, damit es in den Lücken nicht leer wird.
        r = RATE
        s = np.resize(lies(datei=repo / f'assets/klang/musik/{bett[0]}.ogg').astype(float), N + r)
        s[:r] = s[:r] * np.linspace(0, 1, r) + s[N:] * np.linspace(1, 0, r)
        s = s[:N]
        b += s / np.sqrt((s ** 2).mean()) * bett[1]
    ziel = repo / f'assets/klang/musik/{name}.ogg'
    # Einmal messen, dann einmal gerade ziehen: Ein Regler würde das Gewirr pumpen lassen.
    b *= 10 ** (pegel / 20) / np.sqrt((b ** 2).mean())
    b = np.tanh(b / 0.7) * 0.7
    roh = b.T.astype('<f4').tobytes()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', 'pipe:0', '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '2', str(ziel)], input=roh, check=True)
    print(name, f'{ziel.stat().st_size / 1e3:.0f} KB, Naht {abs(b[0][0] - b[0][-1]):.4f}, Spitze {np.abs(b).max():.2f}')


if __name__ == '__main__':
    repo = Path(sys.argv[1])
    misch(repo, 'atmo_fest', ['schlosskeller_03', 'schlosskeller_05'], 17, 61, dichte=0.5, dumpf=1700, t60=1.7, nass=0.45, pegel=-30,
          dinge=[('musik/szene_glas', 5, 2.2), ('musik/szene_klirren', 3, 1.3), ('musik/szene_klimpern', 2, 1.2)], bett=('atmo_keller', 0.25))
    misch(repo, 'atmo_tafel', ['ravensmoor_01', 'geschichte_02'], 7, 62, dichte=1.4, dumpf=1250, t60=0.9, nass=0.3, pegel=-31,
          dinge=[('musik/szene_klirren', 7, 1.5), ('musik/szene_klimpern', 4, 1.3), ('musik/szene_glas', 2, 1.3)], bett=('atmo_salon', 0.7))
