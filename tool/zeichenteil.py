#!/usr/bin/env python3
"""Sichert Flutters Zeichenteil im Browser ab (nach jedem `flutter build web --wasm`).

Aufruf: python3 tool/zeichenteil.py build/web

Skwasm zeichnet in einem eigenen Faden. Dabei gehen im Auslieferungsstand zwei Dinge schief:

1. Bilder freigeben (skwasm.js). Lässt der Zeichenfaden als Letzter ein Bild los, schickt die Engine
   (flutter/skwasm/surface.cc, ~TextureSourceWrapper) die Nachricht „disposeAssociatedObject“ an ihn selbst. Er kennt
   sich aber nicht in seiner eigenen Liste, und statt aufzuräumen bricht er mitten in der Arbeit ab: „Cannot read
   properties of undefined (reading 'postMessage')“. Das Bild und alles, was danach freizugeben wäre, bleibt im
   Speicher, im schlimmsten Fall kommt das angefangene Bild nie an. Mit dieser Änderung erledigt er die Nachricht
   gleich selbst.

2. Sperren (skwasm.wasm). Skia schützt Schriften, Buchstabenbilder und Zwischenspeicher mit SkMutex, und der wartet
   über `sem_wait`. Ohne pthreads tut diese Funktion in Emscripten nichts: Ist die Sperre belegt, geht der zweite
   Faden trotzdem weiter. Setzt das Spiel gerade Text, während der Zeichenfaden Buchstaben malt, benutzen beide
   dieselbe Schrift. Dann fehlen einzelne Buchstaben, Wörter brechen mittendrin um, oder das Zeichnen stürzt ab.
   Hier bekommt `SkSemaphore::wait` einen Rumpf, der wirklich wartet: Er versucht es so lange, bis der Zähler über null
   steht. Der Hauptfaden darf im Browser nicht schlafen, und jede dieser Sperren ist nach Bruchteilen einer
   Millisekunde wieder frei. Weil der Zähler nie unter null fällt, braucht `signal` keine Änderung.
"""
import hashlib
import pathlib
import re
import sys

ZIELE = ('skwasm', 'skwasm_heavy', 'wimp')
STELLE = re.compile(r'(\w+)\?(\w+)\[\1\]\.postMessage\((\w+),\{transfer:(\w+)\}\):postMessage\(\3,\{transfer:\4\}\)')
NEU = r'\1?\2[\1]?\2[\1].postMessage(\3,{transfer:\4}):dispatchEvent(new MessageEvent("message",{data:\3})):postMessage(\3,{transfer:\4})'

SPERRE = 'SkSemaphore::wait\\28\\29'
# loop { n = laden(zaehler); if (n > 0 && tauschen(zaehler, n, n - 1) == n) return; }
RUMPF = bytes.fromhex(
    '01 01 7f'                       # eine Hilfsvariable n
    '03 40'                          # loop
    '20 00 fe 10 02 00 22 01'        # n = i32.atomic.load(zaehler)
    '41 00 4a 04 40'                 # if (n > 0)
    '20 00 20 01 20 01 41 01 6b'     # zaehler, n, n - 1
    'fe 48 02 00 20 01 46'           # i32.atomic.rmw.cmpxchg == n
    '04 40 0f 0b'                    # if: return
    '0b 0c 00 0b 0b'                 # sonst von vorn
)
# So beginnt der alte Rumpf: zaehler.fetch_sub(1), danach nur noch die wirkungslose Warteschlange.
ALT = bytes.fromhex('20 00 41 01 fe 25 02 00 41 00 4a')


class Unerwartet(Exception):
    pass


def lies(b: bytes, i: int) -> tuple[int, int]:
    """Eine Zahl in LEB128 ab [i]: Wert und die Stelle dahinter."""
    wert = schub = 0
    while True:
        wert |= (b[i] & 0x7F) << schub
        schub += 7
        i += 1
        if not b[i - 1] & 0x80:
            return wert, i


def schreibe(zahl: int) -> bytes:
    raus = bytearray()
    while True:
        zahl, rest = zahl >> 7, zahl & 0x7F
        raus.append(rest | (0x80 if zahl else 0))
        if not zahl:
            return bytes(raus)


def eingefuehrt(b: bytes, i: int) -> int:
    """Wie viele Funktionen der Abschnitt `import` ab [i] mitbringt. Sie zählen vor den eigenen."""
    anzahl, i = lies(b, i)
    funktionen = 0
    for _ in range(anzahl):
        for _ in range(2):
            lang, i = lies(b, i)
            i += lang
        art = b[i]
        i += 1
        if art == 0:  # Funktion
            funktionen += 1
            _, i = lies(b, i)
        elif art in (1, 2):  # Tabelle, Speicher
            i += art == 1
            grenzen, i = lies(b, i)
            _, i = lies(b, i)
            if grenzen & 1:
                _, i = lies(b, i)
        elif art == 3:  # Wert
            i += 2
        elif art == 4:  # Ausnahme
            _, i = lies(b, i + 1)
        else:
            raise Unerwartet(f'Einfuhr der Art {art}')
    return funktionen


def mit_sperre(b: bytes, nummer: int) -> bytes:
    """Gibt das Modul mit dem neuen Rumpf für die Funktion [nummer] zurück."""
    if b[:8] != b'\0asm\1\0\0\0':
        raise Unerwartet('kein WebAssembly')
    i, vorher = 8, 0
    while i < len(b):
        art, start = b[i], i
        lang, i = lies(b, i + 1)
        ende = i + lang
        if art == 2:
            vorher = eingefuehrt(b, i)
        if art == 10:
            _, j = lies(b, i)
            for _ in range(nummer - vorher):
                groesse, j = lies(b, j)
                j += groesse
            groesse, k = lies(b, j)
            rumpf = b[k:k + groesse]
            if rumpf == RUMPF:
                return b
            if ALT not in rumpf[:24] or groesse > 200:
                raise Unerwartet('der alte Rumpf sieht anders aus')
            inhalt = b[i:j] + schreibe(len(RUMPF)) + RUMPF + b[k + groesse:ende]
            return b[:start] + b'\x0a' + schreibe(len(inhalt)) + inhalt + b[ende:]
        i = ende
    raise Unerwartet('kein Abschnitt mit Code')


def bilder(ordner: pathlib.Path, name: str) -> None:
    datei = ordner / f'{name}.js'
    alt = datei.read_text(encoding='utf-8')
    if 'dispatchEvent(new MessageEvent("message"' in alt:
        return
    neu, zahl = STELLE.subn(NEU, alt)
    if zahl != 1:
        raise Unerwartet(f'Stelle {zahl}-mal gefunden, erwartet einmal')
    datei.write_text(neu, encoding='utf-8')
    print(f'{name}.js: Bilder abgesichert')


def sperren(ordner: pathlib.Path, name: str) -> None:
    datei = ordner / f'{name}.wasm'
    namen = (ordner / f'{name}.js.symbols').read_text(encoding='utf-8').splitlines()
    nummern = [int(z.split(':', 1)[0]) for z in namen if z.split(':', 1)[1] == SPERRE]
    if len(nummern) != 1:
        raise Unerwartet(f'{SPERRE} {len(nummern)}-mal gefunden, erwartet einmal')
    alt = datei.read_bytes()
    neu = mit_sperre(alt, nummern[0])
    if neu == alt:
        return
    datei.write_bytes(neu)
    # Der Startteil nennt die Prüfsumme jedes Moduls, sie muss zum neuen Inhalt passen.
    for start in ordner.parent.glob('*'):
        if start.name in ('flutter_bootstrap.js', 'index.html'):
            text = start.read_text(encoding='utf-8')
            start.write_text(text.replace(hashlib.sha256(alt).hexdigest(), hashlib.sha256(neu).hexdigest()), encoding='utf-8')
    print(f'{name}.wasm: Sperren abgesichert')


def main() -> int:
    ordner = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else 'build/web') / 'canvaskit'
    for name in ZIELE:
        for schritt, endung in ((bilder, 'js'), (sperren, 'wasm')):
            if not (ordner / f'{name}.{endung}').exists():
                continue
            try:
                schritt(ordner, name)
            except Unerwartet as e:
                print(f'{name}.{endung}: {e}. Nach einem Flutter-Wechsel prüfen, ob die Engine den Fehler behoben hat.', file=sys.stderr)
                return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
