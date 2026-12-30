#!/usr/bin/env python3
"""Trägt jeden Ordner mit Aufnahmen der langen Geschichte in pubspec.yaml ein und schreibt danach die Liste für Handys.

    python3 tool/stimmen/einordnen.py

Handys laden diese Ordner beim Spielen von der Web-Fassung (liste.py). Die englischen Stimmen der Kapitel
(rund 370 MB) und die eigene Stimme auf Englisch liegen vorerst nur in den Fassungen für den PC: Ob das Hosting der Web-Fassung über ein
Gigabyte trägt, ist nicht erprobt. Sollen sie überall hin, [ENGLISCH_NUR_PC] auf False stellen und das
Skript noch einmal laufen lassen.
"""
import re
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
STIMMEN = 'assets/klang/stimme/'
KOPF = '    # Stimmen der langen Geschichte: Handys laden sie je Kapitel nach.\n'
ENGLISCH_NUR_PC = True

UEBERALL = 'web, windows, linux, macos'
NUR_PC = 'windows, linux, macos'
KAPITEL = re.compile(r'en/((?!wachen_|post_|nachtradio_|sendung_).+_\d\d|ich_\w+)/')


def plattformen(ordner):
    return NUR_PC if ENGLISCH_NUR_PC and KAPITEL.fullmatch(ordner) else UEBERALL


def main():
    datei = WURZEL / 'pubspec.yaml'
    text = datei.read_text('utf-8')
    ab = text.index(KOPF) + len(KOPF)
    alt = re.compile(r'(?:    - path: ' + STIMMEN + r'\S+\n      platforms: \[[a-z, ]+\]\n)+').match(text, ab)
    vorher = re.findall(STIMMEN + r'(\S+)', alt[0])
    da = sorted({f'{d.parent.relative_to(WURZEL / STIMMEN)}/' for name in ('zeilen.band', 'sendung.ogg', 'probe.band') for d in (WURZEL / STIMMEN).rglob(name)}, key=lambda o: (o.startswith('en/'), o))
    neu = ''.join(f'    - path: {STIMMEN}{o}\n      platforms: [{plattformen(o)}]\n' for o in da)
    datei.write_text(text[:ab] + neu + text[alt.end():], 'utf-8')
    print('neu:', [o for o in da if o not in vorher], 'weg:', [o for o in vorher if o not in da])
    subprocess.run([sys.executable, WURZEL / 'tool/stimmen/liste.py'], check=True, stdout=subprocess.DEVNULL)


if __name__ == '__main__':
    main()
