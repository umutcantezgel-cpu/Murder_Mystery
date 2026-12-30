"""Schreibt lib/klang/vorrat.dart: welche Geräusche eine Seite oder eine Handarbeit ruft.

Im Browser kommt jedes Geräusch erst durchs Netz. Wer einen Spielteil aufmacht, holt darum gleich
alles, was dort erklingen kann (`Klang.halteBereit`), sonst bliebe das erste Mal stumm.

    python3 packages/mordakte_klang/werkstatt/vorrat.py <repo>
"""
import re
import sys
from pathlib import Path

repo = Path(sys.argv[1])
lib = repo / 'lib'
namen = {n: int(z) for n, z in re.findall(r"^  '([a-z_0-9]+)': (\d+)", (repo / 'packages/mordakte_klang/lib/src/namen.dart').read_text(), re.M)}
schon = set(re.search(r'_bedienung = \[(.*?)\]', (lib / 'klang/klang.dart').read_text(), re.S)[1].replace("'", '').replace(' ', '').split(','))
WORT = re.compile(r"'([a-z_0-9]+)(\$\{?[^']*)?'")


def rufe(text):
    """Alles, was in einem Aufruf eines Geräuschs als Name dasteht oder so beginnt."""
    da = set()
    for m in re.finditer(r'\b(?:spiele|klinge|_klinge|klang|_ton|einmal)\(([^;]{0,260})|\b(?:klang|geraeusch|ton):\s*([^;]{0,60})', text):
        for wort, rest in WORT.findall(m[1] or m[2]):
            treffer = [wort] if wort in namen and not rest else [n for n in namen if n.startswith(wort)] if rest and '_' in wort else []
            da |= set(treffer) if len(treffer) <= 8 else set()
    return da - schon


def tafel(text):
    """In `klaenge.dart` eines Spielteils steht hinter jedem Namen ein Geräusch: alles davon."""
    return {n for wort, rest in WORT.findall(text) for n in namen if n == wort or rest and '_' in wort and n.startswith(wort)} - schon


vorrat = {}
for ordner in sorted(p for p in lib.iterdir() if p.is_dir() and p.name not in ('klang', 'l10n', 'handgriffe')):
    if da := set().union(*((tafel if f.name == 'klaenge.dart' else rufe)(f.read_text()) for f in ordner.rglob('*.dart'))):
        vorrat[ordner.name] = da
szene = (lib / 'handgriffe/handgriff_szene.dart').read_text()
wo = {k: f for f in (lib / 'handgriffe').rglob('*.dart') for k in re.findall(r'^class (\w+)', f.read_text(), re.M)}
for art, klasse in re.findall(r'HandgriffArt\.(\w+)(?: when [^=]+)? => (\w+)\(', szene):
    # Die Regeln liegen nebenan und nennen manchmal selbst, was wo klingt.
    if klasse in wo and (da := rufe(wo[klasse].read_text()) | (rufe(spiel.read_text()) if (spiel := wo[klasse].with_name(wo[klasse].stem + '_spiel.dart')).exists() else set())):
        vorrat[f'handgriff/{art}'] = da
zeilen = [f"  '{k}': {{{', '.join(repr(n) for n in sorted(v))}}}," for k, v in vorrat.items()]
(lib / 'klang/vorrat.dart').write_text('''// Erzeugt mit `python3 packages/mordakte_klang/werkstatt/vorrat.py <repo>`. Nicht von Hand ändern.

/// Was in einem Spielteil (Ordner unter `lib`) oder bei einer Handarbeit (`handgriff/<Art>`) erklingen
/// kann. Nur ein Vorrat: Fehlt hier etwas, kommt es wie bisher beim ersten Ruf.
const Map<String, Set<String>> geraeuschVorrat = {
''' + '\n'.join(zeilen) + '\n};\n')
for k, v in vorrat.items():
    if not k.startswith('handgriff/'):
        print(k, len(v), sum((repo / f'assets/klang/{n}{i + 1 if namen[n] > 1 else ""}.ogg').stat().st_size for n in v for i in range(namen[n]) if (repo / f'assets/klang/{n}{i + 1 if namen[n] > 1 else ""}.ogg').exists()) // 1024, 'KB')
print(sum(k.startswith('handgriff/') for k in vorrat), 'Handarbeiten')
