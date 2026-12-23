"""Hörprobe aus einem Kapitel: Stimmen, Geräusche, Ort und Musik, wie sie im Spiel zusammenkommen.

    python kapitelprobe.py <repo> <content> <ziel.mp3> <kapitel> <zeilen> [--ort=atmo_…] [--musik=…] [--sprache=en]

<zeilen> sind Nummern in der Reihenfolge von `kapitelzeilen`, etwa `0,3,15-19`.
Ohne Nummern druckt es die Zeilen des Kapitels mit ihren Nummern.
"""
import json, struct, subprocess, sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).parent))
import stimme

RATE = 44100


def lies(repo, name, kanaele=2):
    """Ein Klang aus assets/klang, gleich in welchem Ordner und in welcher Fassung."""
    for d in (f'musik/{name}', f'nacht/{name}', name, f'{name}1', f'musik/{name}1'):
        p = repo / f'assets/klang/{d}.ogg'
        if p.exists():
            return dekodiere(['-i', str(p)], kanaele)
    raise FileNotFoundError(name)


def dekodiere(quelle, kanaele, roh=None):
    r = subprocess.run(['ffmpeg', *([] if roh else ['-nostdin']), '-v', 'error', *quelle, '-ac', str(kanaele), '-ar', str(RATE), '-f', 'f32le', '-'], input=roh, capture_output=True, check=True)
    return np.frombuffer(r.stdout, '<f4').reshape(-1, kanaele).astype(float)


def probe(repo, content, ziel, kapitel, zeilen='', ort='', musik='', sprache='de'):
    akte, nr = kapitel.rsplit('_', 1)
    kap = json.loads((content / f'ermittlung/{akte}/{nr}.json').read_text())
    alle = list(stimme.kapitelzeilen(kap))
    if not zeilen:
        for i, z in enumerate(alle):
            print(i, *z[1:], sep=' | ')
        return
    tafel = {}
    if sprache != 'de':
        tafel = json.loads((content / f'sprachen/{sprache}/ermittlung_{akte}.json').read_text())['texte']
    band = (repo / f'assets/klang/stimme/{"" if sprache == "de" else sprache + "/"}{kapitel}/zeilen.band').read_bytes()
    kopf = struct.unpack('<I', band[:4])[0]
    plan = json.loads(band[4:4 + kopf])
    wahl = [i for t in zeilen.split(',') for i in range(int(t.split('-')[0]), int(t.split('-')[-1]) + 1)]
    stimmen, klaenge, t = [], [], 3.2
    for i in wahl:
        _, wer, text = alle[i]
        text = tafel.get(text, text)
        eintrag = plan.get(str(stimme.pruefsumme(f'{wer}: {text}')))
        if eintrag is None:
            print('ohne Aufnahme:', i, wer, text)
            continue
        ab, laenge, _, *rest = eintrag
        x = dekodiere(['-i', 'pipe:0'], 1, band[4 + kopf + ab:4 + kopf + ab + laenge])[:, 0]
        von = 0
        for ms, klang, laut, halt, *_ in rest[0] if rest else ():
            bis = int(ms * RATE / 1000)
            stimmen.append((t, x[von:bis]))
            t += (bis - von) / RATE
            if klang != 'stille':
                klaenge.append((t, lies(repo, klang) * laut))
            t += halt / 1000
            von = bis
        stimmen.append((t, x[von:]))
        t += (len(x) - von) / RATE + 0.55
    n = int((t + 4) * RATE)
    b, spricht = np.zeros((n, 2)), np.zeros(n)
    for ab, x in stimmen:
        i = int(ab * RATE)
        b[i:i + len(x)] += x[:, None]
        spricht[max(0, i - RATE // 5):i + len(x)] = 1
    for ab, x in klaenge:
        i = int(ab * RATE)
        x = x[:n - i]
        b[i:i + len(x)] += x * 0.8
    # Solange jemand spricht, treten Musik und Ort zurück.
    k = RATE // 2
    weich = np.convolve(spricht[::64], np.hanning(k // 64) / np.hanning(k // 64).sum(), 'same')
    weich = np.interp(np.arange(n), np.arange(len(weich)) * 64, weich)
    for name, laut, unter in ((musik and f'musik_{musik}', 0.62, 0.42), (ort, 0.9, 0.62)):
        if name:
            x = np.resize(lies(repo, name), (n, 2))
            b += x * (laut * (1 - (1 - unter) * weich))[:, None]
    b[:RATE] *= np.linspace(0, 1, RATE)[:, None]
    b[-3 * RATE:] *= np.linspace(1, 0, 3 * RATE)[:, None] ** 2
    b *= 0.9 / np.abs(b).max()
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', 'pipe:0', '-map_metadata', '-1', '-b:a', '128k', str(ziel)], input=b.astype('<f4').tobytes(), check=True)
    print(ziel.name, f'{n / RATE:.0f} s')


if __name__ == '__main__':
    fest = [a for a in sys.argv[1:] if not a.startswith('--')]
    frei = dict(a[2:].split('=', 1) for a in sys.argv[1:] if a.startswith('--'))
    probe(Path(fest[0]), Path(fest[1]), Path(fest[2]), *fest[3:], **frei)
