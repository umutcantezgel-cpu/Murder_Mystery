"""Soundtrack-Album: aus den Schleifen des Spiels werden Stücke zum Durchhören.

    pip install numpy soundfile pyloudnorm
    dart run packages/mordakte_klang/bin/backen.dart --wav=<wav>    # Stücke und Atmosphären
    python album.py <wav> <ziel> [titelbild.jpg]

Ein Stück läuft zweimal: erst ruhig, beim zweiten Mal kommt die Spannungsspur
dazu, wie im Lauf eines Abends. Die ruhigen Fassungen laufen einmal. Am Anfang und am Ende hört man den Ort der Akte.
Heraus kommen MP3 (für Steam Pflicht) und FLAC, mit Tags und Titelbild.
"""
import subprocess
import sys
from pathlib import Path

import numpy as np
import pyloudnorm
import soundfile as sf

ALBUM, INTERPRET, JAHR = 'Mordakte. Musik zum Spiel', 'Mordakte', '2027'

# Stück, Titel, Atmosphäre.
LISTE = [
    ('detektei', 'Nach Mitternacht', 'atmo_buero'),
    ('schlosskeller', 'Geisterwalzer', 'atmo_keller'),
    ('gewoelbe', 'Passacaglia auf Schartenfels', 'atmo_wind'),
    ('ravensmoor', 'Die Standuhr', 'atmo_salon'),
    ('nachtexpress', 'Schlafwagen-Swing', 'atmo_zug'),
    ('blue_palm', 'Zimmer 7', 'atmo_neon'),
    ('sendeschluss', 'Bitte warten', 'atmo_studio'),
    ('abendfrieden', 'Ruheprobe', 'atmo_garten'),
    ('siegel', 'Tal des Mondes', 'atmo_wueste'),
    ('anklage', 'Anklage', None),
    ('finale', 'Finale', None),
    ('aufloesung', 'Der Regen lässt nach', 'atmo_regen'),
    ('aufloesung_dunkel', 'Zu spät', 'atmo_regen'),
    ('trailer', 'Der Fall beginnt', None),
    ('schlosskeller_ruhig', 'Spieluhr im Dunkeln', 'atmo_keller'),
    ('gewoelbe_ruhig', 'Am erloschenen Kamin', 'atmo_wind'),
    ('ravensmoor_ruhig', 'Das Haus schläft', 'atmo_salon'),
    ('nachtexpress_ruhig', 'Barwagen, drei Uhr', 'atmo_zug'),
    ('blue_palm_ruhig', 'Stromausfall', 'atmo_neon'),
    ('sendeschluss_ruhig', 'Leeres Studio', 'atmo_studio'),
    ('abendfrieden_ruhig', 'Letzte Lampions', 'atmo_garten'),
    ('siegel_ruhig', 'Glut', 'atmo_wueste'),
]
AUFTAKT, AUSKLANG = 5.0, 14.0


def lies(ordner, name):
    x, rate = sf.read(ordner / f'{name}.wav', dtype='float32', always_2d=True)
    return (np.repeat(x, 2, 1) if x.shape[1] == 1 else x), rate


def blende(n, von, bis):
    """Weiche Blende über [n] Werte."""
    return (von + (bis - von) * (0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n, dtype='float32'))))[:, None]


def stueck(ordner, name, atmo):
    x, rate = lies(ordner, f'musik_{name}')
    if name == 'trailer':
        return x, rate
    n, aus = len(x), int(AUSKLANG * rate)
    musik = np.concatenate([*[x] * (1 if name.endswith('_ruhig') else 2), x[:aus] * blende(aus, 1, 0)])
    datei = ordner / f'musik_{name}_spannung.wav'
    if datei.exists():
        s, _ = lies(ordner, f'musik_{name}_spannung')
        # Ab der Mitte des ersten Durchgangs leise dabei, im zweiten ganz da.
        huelle = np.concatenate([np.zeros((n // 2, 1), 'float32'), blende(n - n // 2, 0, 0.35), blende(n // 2, 0.35, 0.95), np.full((n - n // 2, 1), 0.95, 'float32')])
        musik[:2 * n] += np.concatenate([s, s]) * huelle
        musik[2 * n:] += s[:aus] * 0.95 * blende(aus, 1, 0)
    if atmo is None:
        return musik, rate
    a, _ = lies(ordner, atmo)
    vor = int(AUFTAKT * rate)
    ganz = np.zeros((vor + len(musik) + 2 * rate, 2), 'float32')
    ganz[vor:vor + len(musik)] = musik
    ort = np.tile(a, (len(ganz) // len(a) + 1, 1))[:len(ganz)]
    # Der Ort allein, unter der Musik fast weg, am Ende wieder da.
    h = np.full((len(ganz), 1), 0.35, 'float32')
    h[:vor] = 0.9 * blende(vor, 0, 1)
    h[vor:vor + 4 * rate] = blende(4 * rate, 0.9, 0.35)
    h[-aus:-aus // 2] = blende(len(h[-aus:-aus // 2]), 0.35, 0.9)
    h[-aus // 2:] = blende(len(h[-aus // 2:]), 0.9, 0)
    return ganz + ort * h, rate


def album(ordner, ziel, bild=None):
    for art in ('mp3', 'flac'):
        (ziel / art).mkdir(parents=True, exist_ok=True)
    for nr, (name, titel, atmo) in enumerate(LISTE, 1):
        x, rate = stueck(ordner, name, atmo)
        laut = pyloudnorm.Meter(rate).integrated_loudness(x)
        x *= 10 ** ((-16 - laut) / 20)
        roh = ziel / 'roh.wav'
        sf.write(roh, x, rate, subtype='FLOAT')
        tags = {'title': titel, 'artist': INTERPRET, 'album_artist': INTERPRET, 'album': ALBUM, 'track': f'{nr}/{len(LISTE)}', 'date': JAHR, 'genre': 'Soundtrack',
                'comment': 'Mit KI-Unterstützung komponiert und per Code erzeugt'}
        marken = [t for k, v in tags.items() for t in ('-metadata', f'{k}={v}')]
        datei = f'{nr:02d} {titel}'
        for art, wie in (('mp3', ['-c:a', 'libmp3lame', '-b:a', '256k', '-id3v2_version', '3']), ('flac', ['-c:a', 'flac', '-sample_fmt', 's16'])):
            mit = ['-i', bild, '-map', '0:a', '-map', '1:v', '-c:v', 'copy', '-disposition:v', 'attached_pic'] if bild else []
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', roh, *mit, '-af', 'alimiter=limit=0.89:attack=4:release=120:level=false',
                            '-map_metadata', '-1', *marken, *wie, ziel / art / f'{datei}.{art}'], check=True)
        print(f'{datei}: {len(x) / rate // 60:.0f}:{len(x) / rate % 60:02.0f}, {laut:.1f} LUFS vorher')
        roh.unlink()


if __name__ == '__main__':
    album(*map(Path, sys.argv[1:4]))
