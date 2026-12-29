"""Ziffern in voller Höhe: In Alegreya und Alegreya Sans stehen von Haus aus Mediävalziffern, darin sieht die Null wie ein
kleines „o“ aus und die Eins wie ein kleines „ı“. „0 von 48 Leuten“ liest sich dann falsch.

Die Schriften bringen beide Fassungen mit. Dieses Werkzeug lässt die Zeichen 0 bis 9 auf die hohen zeigen, so gilt es überall:
in Texten, gemalten Bildern, Ausdrucken und auf der Webseite. `FontFeature.oldstyleFigures()` holt die alten zurück.

Aufruf: python3 tool/schrift_ziffern.py (ohne Angaben: alle Alegreya-Dateien in assets/fonts). Beliebig oft wiederholbar.
"""
import glob
import sys

from fontTools.ttLib import TTFont

for pfad in sys.argv[1:] or sorted(glob.glob('assets/fonts/Alegreya*.ttf')):
    f = TTFont(pfad)
    gsub, hoch = f['GSUB'].table, {}
    for eintrag in gsub.FeatureList.FeatureRecord:
        if eintrag.FeatureTag == 'lnum':
            for nr in eintrag.Feature.LookupListIndex:
                for teil in gsub.LookupList.Lookup[nr].SubTable:
                    hoch.update(getattr(getattr(teil, 'ExtSubTable', teil), 'mapping', {}))
    neu = 0
    for tafel in f['cmap'].tables:
        if tafel.isUnicode():
            for cp in range(ord('0'), ord('9') + 1):
                if tafel.cmap.get(cp) in hoch:
                    tafel.cmap[cp] = hoch[tafel.cmap[cp]]
                    neu += 1
    if neu:
        f.save(pfad)
    print(pfad, neu, 'Ziffern umgestellt')
