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
auf einmal neu: Beim Gang durch die Altstadt stand das Bild deshalb immer wieder bis zu zwei Sekunden. In voller Schärfe
braucht sie auf einem großen Bildschirm rund 600 MB. Nach [bildspeicher] steht die Grenze an einer festen Stelle im
gemeinsamen Speicher, und [SPEICHER_NEU] schreibt sie dorthin: 768 MB nur, wo der Rechner mindestens 8 GB hat. Von selbst
räumt Skia nämlich erst an der Grenze auf und behielte sonst auch die Bilder aller Orte, die man schon verlassen hat. Das
Spiel senkt sie deshalb kurz ab, bevor ein neuer Ort entsteht (`lib/game/scene/bildspeicher.dart`). Flutters eigener Weg
(„Skia.setResourceCacheMaxBytes“) taugt hier nicht: Er greift aus dem Hauptfaden in den Speicher des Zeichenfadens und
stürzt bei jeder neuen Zeichenfläche ab.
"""
import pathlib
import re
import sys
from collections.abc import Callable

ZIELE = ('skwasm.js', 'skwasm_heavy.js', 'wimp.js')
STELLE = re.compile(r'(\w+)\?(\w+)\[\1\]\.postMessage\((\w+),\{transfer:(\w+)\}\):postMessage\(\3,\{transfer:\4\}\)')
NEU = r'\1?\2[\1]?\2[\1].postMessage(\3,{transfer:\4}):dispatchEvent(new MessageEvent("message",{data:\3})):postMessage(\3,{transfer:\4})'

# Hier entsteht der gemeinsame Speicher, und zwar nur im Hauptfaden: Der Zeichenfaden bekommt ihn fertig.
SPEICHER = 'new WebAssembly.Memory({initial:256,maximum:32768,shared:!0})'
# Unterhalb von 1024 liegt in Emscriptens Speicher nichts. Wort 8 ist die Stelle [_PLATZ].
SPEICHER_NEU = (
    '((m)=>{const z=new Int32Array(m.buffer),g=navigator.deviceMemory||0,'
    'v=matchMedia("(pointer:coarse)").matches?384:g>=8?768:g&&g<4?256:512,'
    's=(b)=>Atomics.store(z,8,Math.round(b*1048576));let t=0;s(v);'
    # Weniger, bis die nächsten Bilder gezeichnet sind. Skia wirft dabei zuerst weg, was am längsten niemand sah.
    'globalThis.mordakteBilderRaeumen=(teil)=>{s(v*teil);clearTimeout(t);t=setTimeout(()=>s(v),2000);return v};'
    'return m})(' + SPEICHER + ')'
)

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


def _umbauen(wasm: bytes, umbau: Callable[[bytes], bytes]) -> bytes:
    """Schickt jeden Funktionskörper durch [umbau]."""
    i, aus = 8, [wasm[:8]]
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
            koerper = umbau(wasm[i:i + groesse])
            i += groesse
            teile += [_leb(len(koerper)), koerper]
        inhalt = b''.join(teile)
        aus += [bytes([10]), _leb(len(inhalt)), inhalt]
    return b''.join(aus)


def sperren(wasm: bytes) -> tuple[bytes, dict[str, int]]:
    """Tauscht die beiden Funktionen aus. Dazu, wie oft jede gefunden wurde (−1: schon ausgetauscht)."""
    gefunden = dict.fromkeys(SPERREN, 0)

    def umbau(koerper: bytes) -> bytes:
        for name, (alt, neu) in SPERREN.items():
            if alt.fullmatch(koerper):
                gefunden[name] += 1
                return neu
            if name == 'SkSemaphore::wait' and koerper == neu:
                gefunden.update(dict.fromkeys(SPERREN, -1))
        return koerper

    return _umbauen(wasm, umbau), gefunden


# GrResourceCache fragt an sechs Stellen „fBudgetedBytes > fMaxBytes“: viermal in purgeAsNeeded(), zweimal, wenn niemand ein
# Bild mehr braucht. Zwei weitere Fragen stecken in flushSurfaces(): purgeToMakeHeadroom() räumt vor jedem Zeichnen Platz
# frei. Stünde nur dort noch die alte Grenze, flöge alles darüber sofort wieder hinaus. Gelesen wird statt fMaxBytes die
# Zahl an [_PLATZ], und solange dort nichts steht, gilt die alte Grenze:
# load(32) | (load(32) == 0) << 28
_PLATZ = bytes.fromhex('4120' '280200')
_FRAGE = re.compile(rb'(\x28\x02\x54\x6a?)\x20[\x00-\x7f]\x28\x02\x48([\x4b\x4d])', re.DOTALL)
_PLATZFRAGEN = (
    # Hier steht der Zeiger noch auf dem Stapel (local.tee): Er kommt nur in seine Variable.
    (re.compile(rb'\x22([\x00-\x7f])\x28\x02\x48(\x22([\x00-\x7f])\x4b\x0d.\x20\1\x28\x02\x54\x22.\x20.\x6a\x20\3\x4d)', re.DOTALL), lambda m: b'\x21' + m[1] + _GRENZE + m[2]),
    (re.compile(rb'\x20[\x00-\x7f]\x28\x02\x48(\x20[\x00-\x7f]\x20[\x00-\x7f]\x6a\x49)', re.DOTALL), lambda m: _GRENZE + m[1]),
)
_GRENZE = _PLATZ + _PLATZ + bytes.fromhex('45' '411c' '74' '72')


def bildspeicher(wasm: bytes) -> tuple[bytes, int]:
    """Holt die Grenze aus dem gemeinsamen Speicher. Dazu, an wie vielen Stellen (−1: schon geändert)."""
    if _GRENZE in wasm:
        return wasm, -1
    zahl = 0

    def umbau(koerper: bytes) -> bytes:
        nonlocal zahl
        neu, n = _FRAGE.subn(lambda m: m[1] + _GRENZE + m[2], koerper)
        zahl += n
        for frage, antwort in _PLATZFRAGEN:
            neu, n = frage.subn(antwort, neu)
            zahl += n
        return neu

    return _umbauen(wasm, umbau), zahl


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
        if name.startswith('skwasm'):
            if neu.count(SPEICHER) != 1:
                print(f'{name}: gemeinsamer Speicher {neu.count(SPEICHER)}-mal gefunden, erwartet einmal. Nach einem Flutter-Wechsel neu suchen.', file=sys.stderr)
                return 1
            neu = neu.replace(SPEICHER, SPEICHER_NEU)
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
        if zahl == 8:
            datei.write_bytes(neu)
            print(f'{name}: Grenze für fertige Bilder steht im gemeinsamen Speicher')
        elif zahl != -1:
            print(f'{name}: Grenze für Bilder {zahl}-mal gefunden, erwartet achtmal. Nach einem Flutter-Wechsel neu suchen (GrResourceCache::purgeAsNeeded und purgeToMakeHeadroom).', file=sys.stderr)
            return 1
    return 0


sys.exit(main())
