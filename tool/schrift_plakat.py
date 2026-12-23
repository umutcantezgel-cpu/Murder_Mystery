"""Plakatschrift: Big Shoulders Display, in der Kleinbuchstaben auf die Großbuchstaben zeigen.

So steht jeder Titel in Versalien, der Text selbst bleibt für Bildschirmleser und Tests normal geschrieben.
Aufruf: schrift_plakat.py <BigShouldersDisplay[wght].ttf> <Ziel.ttf>, danach mit pyftsubset verkleinern.

Für PDFs, die nur feste Schnitte kennen: fonttools varLib.instancer Plakat.ttf wght=700 -o Plakat-Druck.ttf
"""
import sys

from fontTools.ttLib import TTFont

f = TTFont(sys.argv[1])
best = f.getBestCmap()
for t in f['cmap'].tables:
    if not t.isUnicode():
        continue
    for cp in list(t.cmap):
        gross = 'ẞ' if chr(cp) == 'ß' else chr(cp).upper()
        if len(gross) == 1 and ord(gross) in best:
            t.cmap[cp] = best[ord(gross)]
for n in f['name'].names:
    if n.nameID in (1, 3, 4, 6, 16, 25):
        n.string = 'MordaktePlakat'
f.save(sys.argv[2])
