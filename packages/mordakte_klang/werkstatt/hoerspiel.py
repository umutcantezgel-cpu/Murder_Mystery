"""Kleines Hörspiel aus den fertigen Aufnahmen einer Akte, etwa für Hörprobe und Netzauftritt.

    python hoerspiel.py ravensmoor probe.mp3 [--sprache=en] donner1 intro.start tuer1 gespraech.gaertner.silas_erstes.a

Jedes Wort ist ein Geräusch (assets/klang/<name>.ogg) oder ein gesprochener
Text (assets/klang/stimme/<akte>/<kennung>.ogg, Englisch unter stimme/en/). Sie folgen aufeinander, die
Musik der Akte und ihre Atmosphäre laufen darunter und machen der Stimme Platz.
Eine Zahl ist eine Pause in Sekunden, Musik allein.
"""
import subprocess
import sys
from pathlib import Path

import numpy as np

RATE = 48000
KLANG = Path(__file__).resolve().parents[3] / 'assets/klang'
ATMO = {'schlosskeller': 'keller', 'gewoelbe': 'wind', 'ravensmoor': 'regen', 'nachtexpress': 'zug', 'blue_palm': 'neon', 'sendeschluss': 'studio', 'abendfrieden': 'garten', 'siegel': 'wueste', 'zartbitter': 'schokolade', 'maskenball': 'palazzo'}
AUFTAKT, AUSKLANG = 3.0, 5.0


def lies(datei):
    roh = subprocess.run(['ffmpeg', '-v', 'error', '-i', datei, '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(roh, 'f4').reshape(-1, 2).astype('f8')


def db(x):
    return 10 ** (x / 20)


def weich(kurve, dauer):
    """Gleitender Mittelwert über [dauer] Sekunden, für sanfte Übergänge."""
    n = int(dauer * RATE)
    summe = np.cumsum(np.concatenate([np.full(n, kurve[0]), kurve, np.full(n, kurve[-1])]))
    return ((summe[n:] - summe[:-n]) / n)[n // 2:n // 2 + len(kurve)]


def schleife(x, laenge):
    return np.tile(x, (laenge // len(x) + 1, 1))[:laenge]


def mische(akte, ziel, folge, rate='160k', sprache='de', musik=None, atmo=None):
    """[folge]: Wörter wie in der Befehlszeile oder Pfade zu fertigen Aufnahmen. Ohne eigene [musik] und
    [atmo] klingt die Akte. Vor einem Einsatz (`stich_…`) schweigt die Musik, bis er vorbei ist."""
    zeit, stimmen, effekte, einsaetze = AUFTAKT, [], [], []
    for wort in folge:
        if isinstance(wort, Path):
            x = lies(wort)
            stimmen.append((zeit, x))
            zeit += len(x) / RATE
        elif wort.replace('.', '', 1).isdigit():
            zeit += float(wort)
        elif wort.startswith('stich_'):
            x = lies(KLANG / f'musik/{wort}.ogg')
            zeit = zeit if stimmen or einsaetze else 0.2
            einsaetze.append((zeit, x))
            zeit += len(x) / RATE * 0.7
        elif (KLANG / f'{wort}.ogg').exists():
            effekte.append((zeit, lies(KLANG / f'{wort}.ogg')))
            zeit += 0.7
        else:
            x = lies(KLANG / f'stimme/{akte if sprache == "de" else f"{sprache}/{akte}"}/{wort.replace(".", "-")}.ogg')
            stimmen.append((zeit, x))
            zeit += len(x) / RATE + 0.45
    laenge = int((zeit + AUSKLANG) * RATE)
    spricht = np.zeros(laenge)
    ton = np.zeros((laenge, 2))
    for t, x in stimmen:
        a = int(t * RATE)
        ton[a:a + len(x)] += x * db(1.5)
        spricht[a:a + len(x)] = 1
    for t, x in effekte:
        a = int(t * RATE)
        x = x[:laenge - a]
        ton[a:a + len(x)] += x * db(-7)
    schweigt = np.zeros(laenge)
    for t, x in einsaetze:
        a = int(t * RATE)
        x = x[:laenge - a]
        ton[a:a + len(x)] += x * db(-4)
        schweigt[a:a + int(len(x) * 0.7)] = 1
    # Musik und Atmosphäre: unter der Stimme zurück, davor und danach voll da.
    pegel = db(-3 - 10 * weich(spricht, 0.9)) * (1 - weich(schweigt, 0.6))
    rand = np.clip(np.arange(laenge) / RATE / 0.8, 0, 1) * np.clip((laenge - np.arange(laenge)) / RATE / (AUSKLANG - 1), 0, 1)
    ton += schleife(lies(KLANG / f'musik/musik_{musik or akte}.ogg'), laenge) * (pegel * rand)[:, None]
    ton += schleife(lies(KLANG / f'musik/atmo_{atmo or ATMO[akte]}.ogg'), laenge) * (db(-4 - 5 * weich(spricht, 0.9)) * rand)[:, None]
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', '-', '-af', 'loudnorm=I=-16:TP=-1.5:LRA=11', '-ar', str(RATE), '-b:a', rate, ziel],
                   input=ton.astype('f4').tobytes(), check=True)
    print(ziel, f'{laenge / RATE:.0f} s')


if __name__ == '__main__':
    akte, ziel, *folge = sys.argv[1:]
    sprache = folge.pop(0).split('=')[1] if folge[0].startswith('--sprache=') else 'de'
    mische(akte, Path(ziel), folge, sprache=sprache)
