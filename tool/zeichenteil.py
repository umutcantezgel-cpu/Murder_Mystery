#!/usr/bin/env python3
"""Sichert Flutters Zeichenteil im Browser ab (nach jedem `flutter build web --wasm`).

Aufruf: python3 tool/zeichenteil.py build/web

Skwasm zeichnet in einem eigenen Faden. Lässt dieser Faden als Letzter ein Bild los, schickt die Engine
(flutter/skwasm/surface.cc, ~TextureSourceWrapper) die Nachricht „disposeAssociatedObject“ an ihn selbst. Er kennt sich
aber nicht in seiner eigenen Liste, und statt aufzuräumen bricht er mitten in der Arbeit ab: „Cannot read properties of
undefined (reading 'postMessage')“. Das Bild und alles, was danach freizugeben wäre, bleibt im Speicher, im
schlimmsten Fall kommt das angefangene Bild nie an. Mit dieser Änderung erledigt er die Nachricht gleich selbst.
"""
import pathlib
import re
import sys

ZIELE = ('skwasm.js', 'skwasm_heavy.js', 'wimp.js')
STELLE = re.compile(r'(\w+)\?(\w+)\[\1\]\.postMessage\((\w+),\{transfer:(\w+)\}\):postMessage\(\3,\{transfer:\4\}\)')
NEU = r'\1?\2[\1]?\2[\1].postMessage(\3,{transfer:\4}):dispatchEvent(new MessageEvent("message",{data:\3})):postMessage(\3,{transfer:\4})'


def main() -> int:
    ordner = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'build/web') / 'canvaskit'
    for name in ZIELE:
        datei = ordner / name
        if not datei.exists():
            continue
        alt = datei.read_text(encoding='utf-8')
        if 'dispatchEvent(new MessageEvent("message"' in alt:
            continue
        neu, zahl = STELLE.subn(NEU, alt)
        if zahl != 1:
            print(f'{name}: Stelle {zahl}-mal gefunden, erwartet einmal. Nach einem Flutter-Wechsel prüfen, ob die Engine den Fehler behoben hat.', file=sys.stderr)
            return 1
        datei.write_text(neu, encoding='utf-8')
        print(f'{name}: abgesichert')
    return 0


sys.exit(main())
