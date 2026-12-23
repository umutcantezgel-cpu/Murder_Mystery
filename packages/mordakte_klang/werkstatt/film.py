"""Ton für den Trailer: Musik mit Dynamik und Sprecher als zwei WAV-Dateien.

    dart run bin/backen.dart trailer --wav=<arbeit>        Musik rendern (musik_trailer.wav)
    python film.py sprechen <arbeit>                       drei Fassungen je Zeile (pocket-tts wie in stimme.py)
    python film.py mischen  <arbeit> <ziel>                trailer_musik.wav und trailer_stimme.wav, 48 kHz, 59 s

Mit --sprache=en spricht er Englisch, die Sprecherspur heißt dann trailer_stimme_en.wav.
"""
import subprocess
import sys
from pathlib import Path

LAENGE, RATE = 59.0, 48000

# Kurze Rufe klingen allein gesprochen abgehackt, darum Gruppen: je Zeile der Einsatz im Film.
GRUPPEN = {
    'de': {
        'haus': ('Ein Gewitter. Ein Herrenhaus. Ein Toter.', [0.55, 2.95, 5.6]),
        'regeln': ('Finde die Lüge. Such mit eigenen Händen. Zieh die Fäden zusammen.', [8.5, 14.5, 20.0]),
        'orte': ('Ein Nachtzug im Schnee. Ein Motel im Neonlicht. Ein Fernsehstudio, nach Sendeschluss.', [24.35, 28.35, 32.35]),
        'runde': ('Allein, reihum, oder online. Und wer war es?', [36.45, 41.6]),
        'titel': ('Acht Akten. Eine große Geschichte. Mordakte. Der Krimi-Abend, für ein bis zwanzig Leute.', [46.45, 48.1, 52.0, 53.5]),
    },
    'en': {
        'haus': ('A thunderstorm. A manor house. A dead man.', [0.55, 2.95, 5.6]),
        'regeln': ('Find the lie. Search with your own hands. Pull the threads together.', [8.5, 14.5, 20.0]),
        'orte': ('A night train in the snow. A motel in neon light. A television studio, after sign-off.', [24.35, 28.35, 32.35]),
        'runde': ('Alone, in turns, or online. So who did it?', [36.45, 41.6]),
        'titel': ('Eight cases. One long story. Mordakte. The crime evening, for one to twenty people.', [46.45, 48.1, 52.0, 53.5]),
    },
}
WAHL = {
    'de': {'haus': 0, 'regeln': 2, 'orte': 2, 'runde': 1, 'titel': 1},
    'en': {'haus': 0, 'regeln': 0, 'orte': 0, 'runde': 0, 'titel': 0},
}
SPRACHE = 'en' if '--sprache=en' in sys.argv else 'de'
ANHANG = '' if SPRACHE == 'de' else f'_{SPRACHE}'

# Verlauf der Musik in dB: leise beginnen, beim Titel am lautesten.
VERLAUF = [(0, -6), (5.3, -5), (5.5, -3), (7.9, -2), (8, -4.5), (14, -3), (19, -1.5), (23.9, -0.5), (24, -1), (36, 0), (39.9, 2), (40.4, -5), (45.9, -2), (46, -4.5), (50, -3), (50.9, 0), (51, 3.5), (55, 1.5), (59, 0)]


def sprechen(arbeit):
    import soundfile as sf
    import torch
    from pocket_tts import TTSModel

    modell = TTSModel.load_model(language={'de': 'german', 'en': 'english'}[SPRACHE])
    stimme = modell.get_state_for_audio_prompt('javert')
    for name, (text, _) in GRUPPEN[SPRACHE].items():
        for i in range(3):
            torch.manual_seed(11 + 31 * i)
            sf.write(arbeit / f'{name}{ANHANG}_{i}.wav', modell.generate_audio(stimme, text).numpy(), 24000)


def teile(x, sr, zahl):
    """Schneidet [x] an den [zahl]-1 längsten Pausen."""
    import numpy as np

    e = np.sqrt(np.convolve(x**2, np.ones(sr // 25) / (sr // 25), 'same'))
    laut = np.where(e > 0.03 * e.max())[0]
    luecken = np.where(np.diff(laut) > 0.12 * sr)[0]
    grenzen = sorted(sorted(luecken, key=lambda i: laut[i] - laut[i + 1])[:zahl - 1])
    ab = [laut[0]] + [laut[i + 1] for i in grenzen]
    bis = [laut[i] for i in grenzen] + [laut[-1]]
    for a, b in zip(ab, bis):
        y = x[max(0, a - sr // 40):b + sr // 12].copy()
        y[:sr // 200] *= np.linspace(0, 1, sr // 200)
        y[-sr // 20:] *= np.linspace(1, 0, sr // 20)
        yield y


def mischen(arbeit, ziel):
    import numpy as np
    import soundfile as sf

    ziel.mkdir(parents=True, exist_ok=True)
    x, sr = sf.read(arbeit / 'musik_trailer.wav')
    zeit = np.arange(len(x)) / sr
    x = x * (10 ** (np.interp(zeit, *zip(*VERLAUF)) / 20))[:, None]
    ende = np.clip((LAENGE - zeit) / 1.2, 0, 1)[:, None]
    sf.write(arbeit / 'verlauf.wav', x * ende, sr, subtype='FLOAT')
    spur = np.zeros(int(LAENGE * 24000))
    for name, (_, zeiten) in GRUPPEN[SPRACHE].items():
        y, r = sf.read(arbeit / f'{name}{ANHANG}_{WAHL[SPRACHE][name]}.wav')
        stuecke = list(teile(y, r, len(zeiten)))
        if name == 'titel' and SPRACHE != 'de':
            # Den Namen des Spiels spricht er auch auf Englisch deutsch aus.
            stuecke[2] = list(teile(sf.read(arbeit / f"titel_{WAHL['de']['titel']}.wav")[0], r, len(zeiten)))[2]
        for t, stueck in zip(zeiten, stuecke):
            stueck = stueck * 0.12 / np.sqrt((stueck**2).mean())
            spur[int(t * r):int(t * r) + len(stueck)] += stueck
            print(f'{name} {t:.2f}–{t + len(stueck) / r:.2f} s')
    sf.write(arbeit / 'stimme_roh.wav', spur, 24000, subtype='FLOAT')
    wege = [
        ('verlauf.wav', 'trailer_musik.wav', 'volume=4dB,alimiter=limit=0.84:level=0'),
        ('stimme_roh.wav', f'trailer_stimme{ANHANG}.wav', 'highpass=f=65,equalizer=f=150:t=q:w=1:g=2.5,equalizer=f=3200:t=q:w=1:g=2,acompressor=threshold=-22dB:ratio=3:attack=6:release=140:makeup=2,'
                                                  'aecho=0.9:0.25:38|61:0.10|0.06,volume=16dB,alimiter=limit=0.84:level=0'),
    ]
    for ein, aus, kette in wege:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', arbeit / ein, '-af', f'{kette},apad,atrim=0:{LAENGE}', '-ar', str(RATE), '-ac', '2', '-c:a', 'pcm_s16le', ziel / aus], check=True)


if __name__ == '__main__':
    {'sprechen': sprechen, 'mischen': mischen}[sys.argv[1]](*(Path(x) for x in sys.argv[2:] if not x.startswith('--')))
