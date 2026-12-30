"""Titelschriften der zehn Akten: auf den nötigen Zeichensatz verkleinert und umbenannt.

Die Originale (OFL, Yellowtail Apache 2.0) tragen teils geschützte Schriftnamen, eine verkleinerte
Fassung darf nicht so heißen. Aufruf: schrift_titel.py <Ordner mit Originalen> <Zielordner>
"""
import os
import sys

from fontTools import subset
from fontTools.ttLib import TTFont

SCHRIFTEN = {
    'schlosskeller': 'GrenzeGotisch', 'gewoelbe': 'NewRocker', 'ravensmoor': 'Unifraktur', 'nachtexpress': 'Limelight',
    'blue_palm': 'Yellowtail', 'sendeschluss': 'Righteous', 'abendfrieden': 'Chango', 'siegel': 'CinzelDecorative',
    'zartbitter': 'BerkshireSwash', 'maskenball': 'ElsieSwashCaps',
}
ZEICHEN = [*range(0x20, 0x7F), *map(ord, 'ÄÖÜäöüß–‘’“„')]

quelle, ziel = sys.argv[1:]
os.makedirs(ziel, exist_ok=True)
for akte, name in SCHRIFTEN.items():
    f = TTFont(f'{quelle}/{name}.ttf')
    o = subset.Options(layout_features=['kern', 'liga', 'mark', 'ccmp'], drop_tables=['FFTM', 'DSIG'], name_IDs=['*'])
    s = subset.Subsetter(o)
    s.populate(unicodes=ZEICHEN)
    s.subset(f)
    for n in f['name'].names:
        if n.nameID in (1, 3, 4, 6, 16, 25):
            n.string = f'MordakteTitel{akte.replace("_", "")}'
    f.save(f'{ziel}/{akte}.ttf')
