#!/usr/bin/env python3
"""Stellt die eigene Ablage der Stimmen zusammen, die Handys beim Spielen nachladen: build/stimmen/.

    python3 tool/stimmen/ablage.py

Den Inhalt des Ordners auf einen beliebigen Speicher mit öffentlicher Adresse laden (etwa Cloudflare R2, siehe
store/README.md), die Adresse in store/recht/betreiber.json als `stimmenadresse` eintragen, den Anbieter als
`stimmen_hoster`, danach `python3 tool/store/rechtstexte.py`.

Jede Datei trägt ihre Prüfsumme im Namen. Was schon oben liegt, bleibt dort und wird nie gelöscht: Eine ältere App
sucht weiter ihre eigenen Aufnahmen. Hochzuladen ist also immer nur, was dort noch fehlt.
"""
import os
import shutil

from liste import STIMMEN, WURZEL, liste

ZIEL = WURZEL / 'build/stimmen'


def name(datei, summe):
    """Wie `Stimmlager._ablage` in lib/geraet/stimmlager.dart."""
    stamm, endung = os.path.splitext(datei)
    return f'{stamm}.{summe:x}{endung}'


def main():
    if ZIEL.exists():
        shutil.rmtree(ZIEL)
    anzahl = bytes_ = 0
    for im_web in (True, False):
        for ordner, dateien in liste(im_web=im_web).items():
            (ZIEL / ordner).mkdir(parents=True, exist_ok=True)
            for datei, (groesse, summe) in dateien.items():
                quelle, ziel = WURZEL / STIMMEN / ordner / datei, ZIEL / ordner / name(datei, summe)
                try:
                    os.link(quelle, ziel)
                except OSError:
                    shutil.copyfile(quelle, ziel)
                anzahl += 1
                bytes_ += groesse
    print(f'{ZIEL.relative_to(WURZEL)}: {anzahl} Dateien, {bytes_ / 1e6:.0f} MB')


if __name__ == '__main__':
    main()
