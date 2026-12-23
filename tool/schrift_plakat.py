"""Plakatschrift: Big Shoulders Display, in der Kleinbuchstaben auf die Großbuchstaben zeigen.

So steht jeder Titel in Versalien, der Text selbst bleibt für Bildschirmleser und Tests normal geschrieben.
Aufruf: schrift_plakat.py <BigShouldersDisplay[wght].ttf> <Ziel.ttf>, danach mit pyftsubset verkleinern.

Für PDFs, die nur feste Schnitte kennen: fonttools varLib.instancer Plakat.ttf wght=700 -o Plakat-Druck.ttf,
danach schrift_plakat.py --druck Plakat-Druck.ttf Plakat-Druck.ttf. Das gibt jedem Zeichen eine eigene Glyphe:
Das Paket `pdf` (3.13) verwechselt sonst die Buchstaben, sobald ein Titel „M“ und „m“ enthält, oder bricht ab.
"""
import copy
import sys

from fontTools.ttLib import TTFont

if sys.argv[1] == '--druck':
    f = TTFont(sys.argv[2])
    glyf, hmtx = f['glyf'], f['hmtx']
    tafeln = [t for t in f['cmap'].tables if t.isUnicode()]
    vergeben, kopie = set(), {}
    for cp, name in sorted(f.getBestCmap().items()):
        if name in vergeben:
            neu = f'{name}.zeichen{cp:04X}'
            glyf[neu] = copy.deepcopy(glyf[name])
            hmtx[neu] = hmtx[name]
            kopie[cp] = neu
        vergeben.add(name)
    for t in tafeln:
        for cp, neu in kopie.items():
            if cp in t.cmap:
                t.cmap[cp] = neu
    f.save(sys.argv[3])
    sys.exit()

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
