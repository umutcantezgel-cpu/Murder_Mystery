#!/usr/bin/env python3
"""Schreibt, welche Stimmen Handys erst beim Spielen laden (lib/geraet/stimmlager.dart).

    python3 tool/stimmen/liste.py             schreibt assets/klang/stimme/nachladen.json
    python3 tool/stimmen/liste.py --pruefen   endet mit Fehler, wenn die Liste nicht zu den Dateien passt

Nachgeladen wird, was in pubspec.yaml ohne `android` und `ios` steht:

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


def ordner(pubspec):
    """Ordner unter assets/klang/stimme/, die auf Handys fehlen, in der Reihenfolge von pubspec.yaml."""
    muster = re.compile(r'^\s*- path:\s*' + re.escape(STIMMEN) + r'(\S+?)/\s*\n\s*platforms:\s*\[([^\]]*)\]', re.M)
    return [m[1] for m in muster.finditer(pubspec) if not HANDYS & {p.strip() for p in m[2].split(',')}]


def liste(wurzel=WURZEL):
    ergebnis = {}
    for name in ordner((wurzel / 'pubspec.yaml').read_text('utf-8')):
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
    ziel = WURZEL / STIMMEN / 'nachladen.json'
    daten = liste()
    text = als_text(daten)
    if '--pruefen' in sys.argv[1:]:
        if (ziel.read_text('utf-8') if ziel.exists() else '{}\n') != text:
            sys.exit('nachladen.json passt nicht zu den Aufnahmen: python3 tool/stimmen/liste.py')
        return
    if not daten and not ziel.exists():
        print('Alle Stimmen liegen in der App, keine Liste nötig.')
        return
    ziel.write_text(text, 'utf-8')
    for name, dateien in daten.items():
        print(f'{name}: {len(dateien)} Aufnahmen, {sum(b for b, _ in dateien.values()) / 1e6:.1f} MB')


if __name__ == '__main__':
    main()
