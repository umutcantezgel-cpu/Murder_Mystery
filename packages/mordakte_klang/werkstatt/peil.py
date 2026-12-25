"""Die Sendungen im Peilwagen: Stimmen, Musik und Geräusche, gemischt wie aus einem Wohnzimmer gefunkt.

    dart run packages/mordakte_klang/bin/backen.dart funk --wav=<klänge>     (einmal, Repo-Wurzel)
    python stimme.py peilwagen <repo> <arbeit> peilfunk [--sprache=en]
    python stimme.py sprechen  <arbeit> [--sprache=en]
    python stimme.py pruefen   <arbeit> [--sprache=en]
    python peil.py <klänge> <arbeit> [--sprache=en] [sender…]

Was gesendet wird, steht in content/peilwagen/<nacht>.txt und kurz.txt unter `sender`. Jede Sendung wird
eine Schleife `assets/klang/stimme/peilwagen/funk_<sender>.ogg` (Englisch unter …/en/peilwagen/). Wann darin
welche Zeile beginnt, steht danach in `assets/klang/stimme/peilwagen.json`. Rauschen, Pfeifen und Schwund
sind nicht dabei: Die macht das Spiel, je nachdem, wie der Rahmen steht.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

import numpy as np

import stimme

RATE = 48000
REPO = Path(__file__).resolve().parents[3]
KLANG = REPO / 'assets/klang'
ZEITEN = KLANG / 'stimme/peilwagen.json'

# Was unter einer Sendung läuft. Das meiste backt `backen.dart funk`, der Rest liegt dem Spiel schon bei.
MUSIK = {'peil_platte': 'quelle_grammophon', 'peil_diesel': 'quelle_barkasse', 'peil_getriebe': 'quelle_seilrad'}

# Lautheit der Musik für sich und unter der Stimme (dB), dann so viele Sekunden Musik zum Schluss.
PEGEL = {
    'peil_walzer': (-3, -13, 7), 'peil_harmonium': (-4, -14, 5.5), 'peil_heiligabend': (-2, -14, 34), 'peil_reklame': (-3, -12, 2.4),
    'peil_summen': (-17, -21, 1), 'peil_traeger': (-3, -9, 2), 'peil_platte': (0, -9, 12), 'peil_diesel': (-4, -9, 3), 'peil_getriebe': (-2, -7, 3),
}

# Vor dieser Zeile spielt die Musik erst eine Weile allein; davor ist sie noch gar nicht da.
AB_HIER = {'bertl': (7, 4.5), 'edith': (99, 0)}

# Geräusch in der Textdatei → [(Klang, Sekunde, Länge oder None, dB)].
KLAENGE = {
    'stiege': [('tuer1', 0, None, 0)],
    'glocke_hoch': [('turmglocke', 0, 4.6, 0)],
    'mehlsack': [('peil_mehlsack', 0, None, 2)],
    'ofentuer': [('szene_ofen', 0, None, 0)],
    'gashahn': [('peil_gashahn', 0, None, 2)],
    'rinder': [('peil_rinder', 0, None, 0)],
    'schiffshorn': [('peil_schiffshorn', 0, 5, 0)],
    'lift': [('szene_fahrstuhl', 0, 5.2, 0), ('gitter1', 4.6, None, -3)],
    'stoepsel': [('szene_stoepsel', 0, 3.6, 0)],
    'rettung': [('peil_rettung', 0, 8, 0)],
    'korken': [('ding_korken', 0, None, 0), ('szene_einschenken', 0.9, 2.4, -4)],
    'motor': [('szene_motor', 0, None, 0)],
    'papier': [('szene_papierrutscht', 0, 2.2, 0), ('stempel1', 2.1, None, 0)],
    'haeferl_neu': [('ding_tasse2', 0, None, 3)],
    'schachfigur': [('figur1', 0.3, None, 2), ('figur2', 1.0, None, -8)],
    'karten': [(f'karte{1 + i % 3}', 0.11 * i, None, -2 - 3 * (i % 2)) for i in range(9)] + [('karte2', 1.5 + 0.34 * i, None, 0) for i in range(4)],
    'topf': [('peil_topf', 0, 6, 0)],
    'schnarchen': [('quelle_schnarchen', 0, 6.4, 4)],
    'papagei': [('peil_papagei', 0, None, 0)],
    'summen': [('peil_schlaflied', 0, None, 0)],
}

# Drei Uhr früh. Zwei Häferl, ein Löffel, und dort, wo sie gelacht hat, vier Sekunden nur die Uhr.
_KURZ = [('ding_tasse1', 0.4, None, 0), ('ding_tasse2', 1.9, None, 0), ('regung_stuhl1', 3.4, None, 2)]
_DANACH = [('ding_tasse1', 0, None, -5), ('szene_loeffelhalt', 0.9, 2.6, -4)]
_LANG = [(f'gang_schlappen{1 + i % 4}', 0.3 + 0.62 * i, None, -2 + i * 0.5) for i in range(6)] + [('szene_kessel', 4.3, None, -5), ('ding_tasse1', 8.6, None, 0), ('ding_tasse2', 10.1, None, 0), ('szene_loeffelhalt', 11.4, 2.4, -3), ('regung_stuhl1', 14.4, None, 2)]
_FORT = [('ding_tasse1', 0, None, -5), ('szene_loeffelhalt', 0.9, 2.6, -4), ('regung_stuhl2', 5.2, None, 1), ('szene_abfluss', 6.6, 3, -8)] + [(f'gang_schlappen{1 + i % 4}', 9.8 + 0.66 * i, None, -1 - 1.6 * i) for i in range(6)]
KUECHE = {'kueche_kurz': _KURZ + [(n, t + 9.2, d, g) for n, t, d, g in _DANACH], 'kueche': _LANG + [(n, t + 20.2, d, g) for n, t, d, g in _FORT]}
KUECHE_LANG = {'kueche_kurz': 13.5, 'kueche': 35}


def db(x):
    return 10 ** (x / 20)


def lies(datei):
    roh = subprocess.run(['ffmpeg', '-v', 'error', '-i', datei, '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-'], capture_output=True, check=True).stdout
    return np.frombuffer(roh, 'f4').astype('f8')


def sendungen():
    """[(sender, musik, zeilen, gleichlauf)]; eine Zeile ist ('rede', nr) oder ('klang', name, sekunden) oder ('andere', wer)."""
    aus = []
    ordner = REPO / 'content/peilwagen'
    for name in [*sorted(ordner.glob('[0-9][0-9].txt')), ordner / 'kurz.txt', ordner / 'jagd.txt']:
        gleich, sender = False, None
        for z in name.read_text().splitlines():
            if z.startswith('gleichlauf'):
                gleich = True
            elif z.startswith('sender '):
                kopf = z.split(' | ')[0].split()
                sender = (kopf[1], next((w[6:] for w in kopf if w.startswith('musik=')), ''), [], gleich)
                aus.append(sender)
            elif not z.startswith('  '):
                sender = None
            elif sender:
                z = z.strip().split(' | ')[0]
                if z.startswith('@'):
                    sender[2].append(('andere', z[1:]))
                elif z.startswith('~ '):
                    w = z[2:].split()
                    sender[2].append(('klang', w[0], float(w[1]) if w[1:] else None))
                else:
                    sender[2].append(('rede', len(sender[2])))
    return aus


class Werkstatt:
    def __init__(self, klaenge, arbeit):
        self.klaenge, self.arbeit, self._klang = klaenge, arbeit, {}
        self.fertig = stimme.stand(arbeit)
        self.texte = {}
        for k, t in stimme.lade(arbeit)['kapitel/peilfunk'].items():
            self.texte[k.split('|')[2]] = (k, t)

    def klang(self, name):
        name = MUSIK.get(name, name)
        if name not in self._klang:
            orte = [self.klaenge / f'{name}.wav', *(KLANG / o / f'{name}.ogg' for o in ('.', 'stimme/schauplatz', 'musik'))]
            self._klang[name] = lies(next(p for p in orte if p.exists()))
        return self._klang[name]

    def geraeusch(self, liste):
        teile = []
        for name, ab, lang, g in liste:
            x = self.klang(name).copy() * db(g)
            if lang and len(x) > lang * RATE:
                x = x[:int(lang * RATE)]
                x[-RATE // 3:] *= np.linspace(1, 0, RATE // 3)
            teile.append((int(ab * RATE), x))
        aus = np.zeros(max(a + len(x) for a, x in teile))
        for a, x in teile:
            aus[a:a + len(x)] += x
        return aus * 0.8

    def rede(self, sender, nr):
        kennung, text = self.texte[f'{sender}.{nr}']
        stuecke = []
        for s, wer, lage in stimme.teile('kapitel/peilfunk', kennung, text):
            k = stimme.kennzahl(s, wer)
            e = self.fertig.get(k, {})
            if e.get('bester') is None:
                sys.exit(f'{sender}, ohne Aufnahme: {s}')
            if stuecke:
                stuecke.append(np.zeros(int(0.32 * stimme.RATE)))
            import soundfile as sf
            stuecke.append(stimme.klangbild(sf.read(self.arbeit / 'roh' / f'{k}_{e["bester"]}.wav')[0], lage))
        roh = np.concatenate(stuecke).astype('f4').tobytes()
        return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(stimme.RATE), '-ac', '1', '-i', '-', '-ar', str(RATE), '-f', 'f32le', '-'], input=roh, capture_output=True, check=True).stdout, 'f4').astype('f8')

    def kueche(self, name, dauer=None):
        """Die Uhr tickt durch, auch dort, wo sonst nichts ist: Es ist kein Loch in der Sendung, es ist eine Pause im Gespräch."""
        eins = KUECHE_LANG[name]
        n = max(1, round((dauer or eins) / eins))
        laenge = dauer or eins
        x = np.zeros(int(laenge * RATE))
        for i in range(n):
            g = self.geraeusch(KUECHE[name])[:int(eins * RATE)]
            a = int(i * laenge / n * RATE)
            g = g[:len(x) - a]
            x[a:a + len(g)] += g
        for i in range(round(laenge)):
            t = self.klang(f'ticken{1 + i % 2}') * db(-17)
            a = int(i * laenge / round(laenge) * RATE)
            t = t[:len(x) - a]
            x[a:a + len(t)] += t
        return x

    def mische(self, sender, musik, zeilen, takt=None, dauer=None):
        """[takt]: Länge jeder Zeile, wenn zwei einander zuhören. Gibt (Ton, Beginn jeder Zeile) zurück."""
        if zeilen[0][0] == 'klang' and zeilen[0][1] in KUECHE:
            return self.kueche(zeilen[0][1], dauer), [0.0]
        allein, unter, schluss = PEGEL.get(musik, (0, 0, 2.2))
        erste, vorweg = AB_HIER.get(sender, (0, 0))
        zeit, ab, stuecke, reden = 3.6 if musik == 'peil_traeger' else 0.5, [], [], []
        musik_ab = 0.0 if not erste else None
        for i, (art, *z) in enumerate(zeilen):
            if erste and i == erste:
                musik_ab, zeit = zeit, zeit + vorweg
            ab.append(round(zeit, 2))
            if art == 'rede':
                x = self.rede(sender, i)
                stuecke.append((zeit, x))
                reden.append((zeit, zeit + len(x) / RATE))
                lang = len(x) / RATE + 0.5
            elif art == 'andere' or z[0] in ('stille', 'versinkt'):
                lang = 0 if art == 'andere' else z[1]
            else:
                x = self.geraeusch(KLAENGE[z[0]])
                stuecke.append((zeit + 0.1, x))
                lang = len(x) / RATE + 0.35
            zeit += takt[i] if takt else lang
        if musik and musik_ab is None:
            musik_ab = zeit
        ab[0] = 0.0
        ende = dauer or round(zeit + schluss, 2)
        ton = np.zeros(int(ende * RATE))
        for t, x in stuecke:
            a = int(t * RATE)
            x = x[:len(ton) - a]
            ton[a:a + len(x)] += x
        if musik:
            uhr = np.arange(len(ton)) / RATE
            spricht = np.zeros(len(ton))
            for a, b in reden:
                spricht = np.maximum(spricht, np.clip((uhr - a + 0.35) / 0.35, 0, 1) * np.clip((b + 0.6 - uhr) / 0.6, 0, 1))
            huelle = np.clip((uhr - musik_ab) / 0.6, 0, 1) * np.clip((ende - uhr) / (3 if schluss > 6 else 0.8), 0, 1)
            x = self.klang(musik)
            n = len(ton) - int(musik_ab * RATE)
            if musik == 'peil_traeger':
                # Das Signal kommt einmal, danach steht nur noch der Träger.
                x = np.concatenate([x, np.tile(x[8 * RATE:], n // (8 * RATE) + 1)])
            bett = np.zeros(len(ton))
            bett[-n:] = np.tile(x, n // len(x) + 1)[:n]
            ton += bett * huelle * db(allein + (unter - allein) * spricht)
        return ton, ab


# Jeder sendet aus einem Wohnzimmer: wenig Tiefen, wenig Höhen, und der Pegel kommt vom Netzteil.
FUNK = 'highpass=f=170,lowpass=f=4300,equalizer=f=1500:t=q:w=0.8:g=3,acompressor=threshold=-24dB:ratio=3.5:attack=6:release=160:makeup=2,asoftclip=type=tanh'


def schreibe(ton, ziel, laut):
    ziel.parent.mkdir(parents=True, exist_ok=True)
    roh = ['-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-']
    daten = ton.astype('f4').tobytes()
    maß = json.loads(re.search(r'\{[^{}]*\}\s*$', subprocess.run(['ffmpeg', '-hide_banner', *roh, '-af', f'{FUNK},loudnorm=I={laut}:TP=-1.5:LRA=14:print_format=json', '-f', 'null', '-'], input=daten, capture_output=True).stderr.decode())[0])
    filter_ = f'{FUNK},loudnorm=I={laut}:TP=-1.5:LRA=20:linear=true:measured_I={maß["input_i"]}:measured_TP={maß["input_tp"]}:measured_LRA={maß["input_lra"]}:measured_thresh={maß["input_thresh"]}:offset={maß["target_offset"]}'
    fertig = subprocess.run(['ffmpeg', '-v', 'error', *roh, '-af', filter_, '-ar', '24000', '-f', 'f32le', '-'], input=daten, capture_output=True, check=True).stdout
    # Genau so lang wie gemischt: Zwei Sender auf derselben Welle dürfen nicht auseinanderlaufen.
    x = np.frombuffer(fertig, 'f4')
    n = round(len(ton) / RATE * 24000)
    x = np.pad(x[:n], (0, max(0, n - len(x)))).astype('f4').copy()
    x[:240] *= np.linspace(0, 1, 240)
    x[-240:] *= np.linspace(1, 0, 240)
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', '24000', '-ac', '1', '-i', '-', '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-c:a', 'libvorbis', '-q:a', '1.5', ziel], input=x.tobytes(), check=True)


def main():
    rest = sys.argv[1:]
    for a in [a for a in rest if a.startswith('--sprache=')]:
        rest.remove(a)
        stimme.KURZ = a.split('=')[1]
        stimme.STIMME, stimme.SPRACHE = stimme.SPRACHEN[stimme.KURZ]
    w = Werkstatt(Path(rest[0]), Path(rest[1]))
    nur = rest[2:]
    ordner = KLANG / 'stimme' / ('' if stimme.KURZ == 'de' else stimme.KURZ) / 'peilwagen'
    alle = json.loads(ZEITEN.read_text()) if ZEITEN.exists() else {}
    nach = {}
    for s in sendungen():
        nach.setdefault(s[0] if len(s[2]) > 1 or s[2][0][0] == 'rede' else s[2][0][1], s)
    for name, (sender, musik, zeilen, gleich) in nach.items():
        if nur and name not in nur:
            continue
        takt, dauer = None, None
        if any(z[0] == 'andere' for z in zeilen):
            # Sie reden abwechselnd auf derselben Welle: Jede Zeile dauert so lang wie das, was in ihr gesagt wird.
            anderer = next(s for s in nach.values() if s[0] == next(z[1] for z in zeilen if z[0] == 'andere'))
            wer = [(sender if z[0] == 'rede' else anderer[0]) for z in zeilen]
            takt = [len(w.rede(x, i)) / RATE + 0.35 for i, x in enumerate(wer)]
            dauer = round(0.5 + sum(takt) + 2.2, 2)
        elif name == 'kueche_kurz':
            dauer = alle['pokorny'][stimme.KURZ]['dauer']
        ton, ab = w.mische(sender, musik, zeilen, takt, dauer)
        # Die Küche ist leiser als alle anderen. Sie weiß nicht, dass jemand zuhört.
        ziel = ordner / f'funk_{name}.ogg'
        schreibe(ton, ziel, -25 if name.startswith('kueche') else -18)
        alle.setdefault(name, {})[stimme.KURZ] = {'dauer': round(len(ton) / RATE, 2), 'zeiten': ab}
        print(f'{name}: {len(ton) / RATE:.1f} s, {ziel.stat().st_size / 1024:.0f} KB, {len(ab)} Zeilen', flush=True)
        ZEITEN.write_text('{\n' + ',\n'.join(f'{json.dumps(n)}:{json.dumps(x, separators=(",", ":"))}' for n, x in sorted(alle.items())) + '\n}\n')


if __name__ == '__main__':
    main()
