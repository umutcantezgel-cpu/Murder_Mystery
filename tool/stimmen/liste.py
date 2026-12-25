#!/usr/bin/env python3
"""Schreibt, welche Stimmen Handys erst beim Spielen laden (lib/geraet/stimmlager.dart).

    python3 tool/stimmen/liste.py             schreibt assets/klang/stimme/nachladen.json und ablage.json
    python3 tool/stimmen/liste.py --pruefen   endet mit Fehler, wenn die Listen nicht zu den Dateien passen

Handys laden von der Web-Fassung oder von der eigenen Ablage (ablage.py). In nachladen.json steht, was in
pubspec.yaml mit `web`, aber ohne `android` und `ios` steht (eintragen: einordnen.py). In ablage.json steht, was
auch der Web-Fassung fehlt: Das gibt es auf Handys nur mit der eigenen Ablage.

    - path: assets/klang/stimme/siegel_02/
      platforms: [web, windows, linux, macos]
"""
import json
import re
import sys
import zlib
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
STIMMEN = 'assets/klang/stimme/'
HANDYS = {'android', 'ios'}
ARTEN = {'.ogg', '.band'}  # .band: alle Zeilen eines Kapitels in einer Datei


def ordner(pubspec, im_web=True):
    """Ordner unter assets/klang/stimme/, die auf Handys fehlen und in der Web-Fassung liegen ([im_web]) oder auch dort
    fehlen, in der Reihenfolge von pubspec.yaml."""
    muster = re.compile(r'^\s*- path:\s*' + re.escape(STIMMEN) + r'(\S+?)/\s*\n\s*platforms:\s*\[([^\]]*)\]', re.M)
    wo = [(m[1], {p.strip() for p in m[2].split(',')}) for m in muster.finditer(pubspec)]
    return [name for name, p in wo if ('web' in p) == im_web and not HANDYS & p]


def liste(wurzel=WURZEL, im_web=True):
    ergebnis = {}
    for name in ordner((wurzel / 'pubspec.yaml').read_text('utf-8'), im_web):
        dateien = sorted(d for d in (wurzel / STIMMEN / name).glob('*') if d.suffix in ARTEN)
        if not dateien:
            sys.exit(f'{STIMMEN}{name}/ steht in pubspec.yaml, enthält aber keine Aufnahme.')
        ergebnis[name] = {d.name: [d.stat().st_size, zlib.crc32(d.read_bytes())] for d in dateien}
    return ergebnis


def als_text(daten):
    # Eine Zeile je Ordner: klein, und ein geändertes Kapitel ändert nur seine Zeile.
    zeilen = [f'{json.dumps(o)}:{json.dumps(d, separators=(",", ":"))}' for o, d in daten.items()]
    return '{\n' + ',\n'.join(zeilen) + '\n}\n' if zeilen else '{}\n'


def main():
    for datei, im_web in (('nachladen.json', True), ('ablage.json', False)):
        ziel = WURZEL / STIMMEN / datei
        daten = liste(im_web=im_web)
        text = als_text(daten)
        if '--pruefen' in sys.argv[1:]:
            if (ziel.read_text('utf-8') if ziel.exists() else '{}\n') != text:
                sys.exit(f'{datei} passt nicht zu den Aufnahmen: python3 tool/stimmen/liste.py')
            continue
        ziel.write_text(text, 'utf-8')
        for name, dateien in daten.items():
            print(f'{name}: {len(dateien)} Aufnahmen, {sum(b for b, _ in dateien.values()) / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
