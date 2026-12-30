#!/usr/bin/env python3
"""Sichert Flutters Zeichenteil im Browser ab (nach jedem `flutter build web --wasm`).

Aufruf: python3 tool/zeichenteil.py build/web

Skwasm zeichnet in einem eigenen Faden. Lässt dieser Faden als Letzter ein Bild los, schickt die Engine
(flutter/skwasm/surface.cc, ~TextureSourceWrapper) die Nachricht „disposeAssociatedObject“ an ihn selbst. Er kennt sich
aber nicht in seiner eigenen Liste, und statt aufzuräumen bricht er mitten in der Arbeit ab: „Cannot read properties of
undefined (reading 'postMessage')“. Das Bild und alles, was danach freizugeben wäre, bleibt im Speicher, im
schlimmsten Fall kommt das angefangene Bild nie an. Mit dieser Änderung erledigt er die Nachricht gleich selbst.

Der zweite Fehler steckt in den .wasm-Dateien. Hauptfaden und Zeichenfaden teilen sich Schriften und fertige Buchstaben,
bewacht von Skias Sperren (SkMutex, darunter SkSemaphore). Ist eine Sperre besetzt, ruft Skia `sem_wait`. In Flutters
Bau mit „Wasm Workers“ ist das eine leere Attrappe: Der zweite Faden wartet nicht, sondern geht einfach mit hinein. Dann
fehlen auf dem Bildschirm einzelne Buchstaben oder sie sind zerfranst („BEARB ITEN“), und die Listen im Speicher können
kaputtgehen. [sperren] ersetzt SkSemaphore::wait und SkSemaphore::signal durch eine Fassung, die wirklich wartet.

Drittens hebt Skia fertige Bilder nur bis 256 MB auf. Was darüber hinausgeht, wirft es weg und malt es beim nächsten Blick
auf einmal neu: Beim Gang durch die Altstadt stand das Bild deshalb immer wieder bis zu zwei Sekunden. [bildspeicher] hebt
die Grenze auf 768 MB: In voller Schärfe braucht die Altstadt auf einem großen Bildschirm rund 600. Belegt wird nur, was ein Ort braucht. Flutters eigener Weg dahin („Skia.setResourceCacheMaxBytes“)
taugt hier nicht: Er greift aus dem Hauptfaden in den Speicher des Zeichenfadens und stürzt bei jeder neuen Zeichenfläche ab.
"""
import pathlib
import re
import sys

ZIELE = ('skwasm.js', 'skwasm_heavy.js', 'wimp.js')
STELLE = re.compile(r'(\w+)\?(\w+)\[\1\]\.postMessage\((\w+),\{transfer:(\w+)\}\):postMessage\(\3,\{transfer:\4\}\)')
NEU = r'\1?\2[\1]?\2[\1].postMessage(\3,{transfer:\4}):dispatchEvent(new MessageEvent("message",{data:\3})):postMessage(\3,{transfer:\4})'

WASM = ('skwasm.wasm', 'skwasm_heavy.wasm', 'wimp.wasm')


def _muster(anfang: str) -> re.Pattern[bytes]:
    """Der Funktionskörper, wie Flutter ihn ausliefert. Nur die Nummer von `malloc` darf sich ändern."""
    vorn = bytes.fromhex(anfang + '0d00024002402000fe1200040e03000102010b200041004101fe4a0004450d020b03402000fe1200044102470d000b0b0f0b2000411010')
    return re.compile(re.escape(vorn) + rb'[\x80-\xff]{0,4}[\x00-\x7f]' + re.escape(bytes.fromhex('36020820004102fe1900040b')), re.DOTALL)


SPERREN = {
    # Zähler um eins senken, sobald er über null liegt, und bis dahin nachsehen:
    # do { n = load(p); } while (!(n > 0) || cmpxchg(p, n, n - 1) != n);
    'SkSemaphore::wait': (_muster('000240024020004101fe25020041004a'), bytes.fromhex('01017f0340' '2000fe10020022014100' '4a450d00' '200020012001' '41016b' 'fe48020020014' '70d00' '0b0b')),
    # add(p, n);
    'SkSemaphore::signal': (_muster('000240024020002001fe1e020041004e'), bytes.fromhex('00' '20002001fe1e02001a' '0b')),
}


def _zahl(b: bytes, i: int) -> tuple[int, int]:
    """Liest eine LEB128-Zahl: Wert und Stelle dahinter."""
    wert = schub = 0
    while True:
        wert |= (b[i] & 127) << schub
        schub += 7
        i += 1
        if b[i - 1] < 128:
            return wert, i


def _leb(n: int) -> bytes:
    aus = bytearray()
    while n > 127:
        aus.append(n & 127 | 128)
        n >>= 7
    return bytes(aus + bytes([n]))


def sperren(wasm: bytes) -> tuple[bytes, dict[str, int]]:
    """Tauscht die beiden Funktionen aus. Dazu, wie oft jede gefunden wurde (−1: schon ausgetauscht)."""
    i, aus, gefunden = 8, [wasm[:8]], dict.fromkeys(SPERREN, 0)
    while i < len(wasm):
        art, anfang = wasm[i], i
        laenge, i = _zahl(wasm, i + 1)
        ende = i + laenge
        if art != 10:  # nur der Abschnitt mit den Funktionskörpern
            aus.append(wasm[anfang:ende])
            i = ende
            continue
        anzahl, i = _zahl(wasm, i)
        teile = [_leb(anzahl)]
        for _ in range(anzahl):
            groesse, i = _zahl(wasm, i)
            koerper = wasm[i:i + groesse]
            i += groesse
            for name, (alt, neu) in SPERREN.items():
                if alt.fullmatch(koerper):
                    koerper = neu
                    gefunden[name] += 1
                elif name == 'SkSemaphore::wait' and koerper == neu:
                    gefunden = dict.fromkeys(SPERREN, -1)
            teile += [_leb(len(koerper)), koerper]
        inhalt = b''.join(teile)
        aus += [bytes([10]), _leb(len(inhalt)), inhalt]
    return b''.join(aus), gefunden


# In GrDirectContext::init(): fBudgetedBytes = 0, dann fMaxBytes = 256 MB.
_GRENZE = bytes.fromhex('420037024c' '2001' '41808080')
_GRENZE_ALT, _GRENZE_NEU = _GRENZE + bytes.fromhex('8001' '360248'), _GRENZE + bytes.fromhex('8003' '360248')


def bildspeicher(wasm: bytes) -> tuple[bytes, int]:
    """Verdreifacht die Grenze. Dazu, wie oft die Stelle gefunden wurde (−1: schon geändert)."""
    if _GRENZE_NEU in wasm:
        return wasm, -1
    return wasm.replace(_GRENZE_ALT, _GRENZE_NEU), wasm.count(_GRENZE_ALT)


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
    for name in WASM:
        datei = ordner / name
        if not datei.exists():
            continue
        neu, gefunden = sperren(datei.read_bytes())
        if set(gefunden.values()) == {-1}:
            pass
        elif set(gefunden.values()) != {1}:
            print(f'{name}: Sperren gefunden: {gefunden}, erwartet je einmal. Nach einem Flutter-Wechsel prüfen, ob die Engine den Fehler behoben hat.', file=sys.stderr)
            return 1
        else:
            datei.write_bytes(neu)
            print(f'{name}: Sperren warten jetzt wirklich')
        if name.startswith('wimp'):  # zeichnet mit Impeller, dort gibt es diese Grenze nicht
            continue
        neu, zahl = bildspeicher(neu)
        if zahl == 1:
            datei.write_bytes(neu)
            print(f'{name}: 768 MB für fertige Bilder')
        elif zahl != -1:
            print(f'{name}: Grenze für Bilder {zahl}-mal gefunden, erwartet einmal. Nach einem Flutter-Wechsel neu suchen (GrDirectContext::init).', file=sys.stderr)
            return 1
    return 0


sys.exit(main())
