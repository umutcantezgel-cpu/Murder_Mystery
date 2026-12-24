"""Mischt „Frag mich nicht“: die Kapelle aus dem Paket, darüber die singenden Figuren.

    dart run packages/mordakte_klang/bin/backen.dart lied_kapelle --wav=<ordner>
    python lied.py vorsprechen <arbeit> <de|en> [anzahl]   (Umgebung mit pocket_tts)
    python lied.py waehlen <arbeit> <de|en>                (Umgebung mit pyworld, faster_whisper)
    python lied.py kind <arbeit> <de|en>                   (nach vorsprechen, mit faster_whisper)
    python lied.py mischen <arbeit> <de|en> <ordner>/musik_lied_kapelle.wav <ziel.ogg>
    python lied.py szenen <arbeit> <de|en> <ordner>/musik_lied_kapelle.wav <kapitelordner>
    python lied.py einsetzen <arbeit> <de|en> <ordner>/musik_lied_kapelle.wav <kapitelordner>

`szenen` legt die Stellen, an denen in einem Kapitel jemand singt, als `lied_<name>.wav`
neben die Sprachaufnahmen (`klang: "lied:<name>"` in kapitelklang.json). `einsetzen`
tauscht dort, wo eine Figur die Zeilen aufsagt, das Gesprochene gegen Gesungenes.

Ruth singt 1948 in ein Tonband, Viv 1979 mit Kapelle, dann zählt ein Kind bis
drei, und die zweite Strophe singen Frank und nach ihm alle. Marcy singt nicht mit.
"""
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

import frag_mich_nicht as lied

RATE, STUDIO = 24000, 48000
TEMPO = 96
SCHLAG = 60 / TEMPO
TAKT = lambda t: (t - 1) * 4

# Wer singt: Stimme, Lage in Halbtönen, Verstimmung, Farbe (Formanten), Zittern.
SAENGER = {
    'ruth': ('azelma', -12, 0, 1.0, 0.36),
    'viv': ('eponine', -12, 0, 0.95, 0.4),
    'frank': ('charles', -24, 0, 1.0, 0.2),
    'gus': ('paul', -24, -0.45, 0.95, 0.5),
    'dottie': ('fantine', -12, 0.12, 0.9, 0.45),
    'dale': ('michael', -24, 0.1, 1.0, 0.25),
    'sol': ('jane', -12, -0.05, 1.0, 0.15),
    'toby': ('george', -12, 0.0, 1.08, 0.12),
}
# (Wer, Strophe, Melodie, Schlag, Pegel in dB, Seite, erst ab diesem Schlag)
ABLAUF = [
    ('ruth', 1, 'a', TAKT(5), 0, 0, None), ('ruth', 1, 'b', TAKT(9), 0, 0, None),
    ('viv', 1, 'a', TAKT(13), 0, 0.05, None), ('viv', 1, 'b', TAKT(17), 0, 0.05, None),
    ('frank', 2, 'a', TAKT(23), 0, -0.05, None),
    *[(w, 2, 'a', TAKT(27), p, s, None) for w, p, s in (('frank', -1, -0.1), ('viv', -2, 0.15), ('sol', -6, -0.4), ('toby', -6.5, 0.4), ('gus', -8, -0.6), ('dottie', -5, 0.6), ('dale', -9, 0.3))],
    *[(w, 2, 'a', TAKT(35), p, s, None) for w, p, s in (('ruth', -3, 0), ('frank', -1.5, -0.12), ('viv', -2.5, 0.18), ('sol', -6, -0.4), ('toby', -6, 0.4), ('gus', -7, -0.6), ('dottie', -5, 0.6), ('dale', -7, 0.3))],
    *[(w, 2, 'a', TAKT(39) - 8, p, s, 7.52) for w, p, s in (('frank', -1.5, -0.12), ('viv', -2, 0.18), ('ruth', -3, 0), ('sol', -7, -0.4), ('toby', -7, 0.4), ('gus', -9, -0.6), ('dottie', -6, 0.6), ('dale', -8, 0.3))],
]
# Dale singt eine Zeile zu früh, so gut es ein Lied mit zwei Zeilen zulässt.
ZU_FRUEH = {'dale': -0.5}
KIND = {'de': ('Eins. Zwei.', 'Drei!', 'Und weiter?'), 'en': ('One. Two.', 'Three!', 'And then?')}


def vorsprechen(arbeit, k, anzahl=14):
    import soundfile as sf
    import torch
    import stimme
    from pocket_tts import TTSModel
    torch.set_num_threads(2)
    modell = TTSModel.load_model(language=stimme.SPRACHEN[k][1], quantize=True)
    (arbeit / 'roh').mkdir(parents=True, exist_ok=True)

    def sprich(name, text, stimmprobe, i):
        ziel = arbeit / 'roh' / f'{name}_{i}.wav'
        if not ziel.exists():
            torch.manual_seed(1948 + 31 * i)
            sf.write(ziel, modell.generate_audio(stimmprobe, text).numpy(), RATE)
    for st in {v[0] for v in SAENGER.values()}:
        probe = modell.get_state_for_audio_prompt(st)
        for wort, text in zip(('eins', 'zwei'), lied.GESPROCHEN[k]):
            for i in range(int(anzahl)):
                sprich(f'{k}_{wort}_{st}', text, probe, i)
    probe = modell.get_state_for_audio_prompt('fantine')
    for j, text in enumerate(KIND[k]):
        for i in range(8):
            sprich(f'{k}_kindprobe{j}', text, probe, i)


def kind(arbeit, k):
    """Sucht zu jedem Satz des Kindes das Vorsprechen, das man am besten versteht, und macht die Stimme klein."""
    import difflib
    import re
    import soundfile as sf
    from faster_whisper import WhisperModel
    ohr = WhisperModel('large-v3-turbo', device='cpu', compute_type='int8', cpu_threads=2)
    zahlen = {'1': 'eins one', '2': 'zwei two', '3': 'drei three'}

    def glatt(t):
        return re.sub(r'[^a-zäöüß ]', '', t.lower()).split()
    for j, satz in enumerate(KIND[k]):
        beste = (-1, None)
        for roh in sorted((arbeit / 'roh').glob(f'{k}_kindprobe{j}_*.wav')):
            klein = roh.with_name(f'{k}_kind{j}.probe.wav')
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-nostdin', '-i', roh, '-af', 'rubberband=pitch=1.32:tempo=0.97:formant=shifted', '-ar', str(RATE), '-ac', '1', klein], check=True)
            x, _ = sf.read(klein)
            text = ' '.join(t.text for t in ohr.transcribe(_ff(np.pad(x, 6000), 'aresample=16000', rate=16000).astype('f4'), language=k, beam_size=5)[0])
            gehoert = [zahlen.get(w, '').split()[('de', 'en').index(k)] if w in zahlen else w for w in re.sub(r'[^\w ]', ' ', text.lower()).split()]
            wert = difflib.SequenceMatcher(None, glatt(satz), gehoert).ratio() - 0.02 * len(x) / RATE
            if wert > beste[0]:
                beste = (wert, text)
                sf.write(arbeit / 'roh' / f'{k}_kind{j}.wav', x, RATE)
            klein.unlink()
        print(satz, beste, flush=True)


def waehlen(arbeit, k):
    """Singt jede Strophe aus jedem Vorsprechen und behält je Sänger die, die man versteht und die stimmt."""
    import soundfile as sf
    import singen
    ziel = arbeit / f'wahl_{k}.json'
    wahl = json.loads(ziel.read_text()) if ziel.exists() else {}
    for wer, (st, lage, _, farbe, zittern) in SAENGER.items():
        for strophe, melodie in ((1, 'a'), (1, 'b'), (2, 'a')):
            name = f'{wer}_{strophe}{melodie}'
            if name in wahl or strophe == 1 and wer not in ('ruth', 'viv', 'frank'):
                continue
            silben, noten = lied.zeile(strophe, k, melodie, lage, strophe - 1)
            beste = (-9, None)
            for roh in sorted((arbeit / 'roh').glob(f'{k}_{("eins", "zwei")[strophe - 1]}_{st}_*.wav')):
                x, _ = sf.read(roh)
                try:
                    y = singen.singe(x, silben, noten, TEMPO, k, farbe=farbe, zittern=zittern)
                except Exception as f:
                    print('  ', roh.name, f)
                    continue
                daneben, text, versteht = singen.pruefe(y, noten, TEMPO, silben, k)
                schief = np.mean([min(2, abs(d)) if d is not None else 0.5 for d in daneben])
                wert = versteht - 0.25 * schief
                if wert > beste[0]:
                    beste = (wert, dict(roh=roh.name, wert=round(float(wert), 3), text=text, schief=round(float(schief), 3)))
                if wert > 0.965:
                    break
            wahl[name] = beste[1]
            ziel.write_text(json.dumps(wahl, ensure_ascii=False, indent=1))
            print(name, beste[1], flush=True)


def _ff(x, kette, rate=STUDIO, kanaele=1, von=RATE):
    roh = lambda r, c: ['-f', 'f32le', '-ar', str(r), '-ac', str(c)]
    aus = subprocess.run(['ffmpeg', '-v', 'error', *roh(von, 1 if x.ndim == 1 else 2), '-i', '-', '-af', kette, *roh(rate, kanaele), '-'], input=x.astype('f4').tobytes(), capture_output=True, check=True).stdout
    aus = np.frombuffer(aus, 'f4').astype('f8')
    return aus if kanaele == 1 else aus.reshape(-1, 2)


def _kapelle(datei):
    """Die Kapelle rechnet das Paket mit seiner eigenen Abtastrate, gemischt wird im Studio."""
    import soundfile as sf
    band, rate = sf.read(datei)
    return _ff(band, 'aresample=resampler=soxr' if rate != STUDIO else 'anull', kanaele=2, von=rate)


def _raum(n, t60, dumpf, samen):
    """Ein Saal aus Rauschen: zwei Ohren, oben klingt er kürzer."""
    z = np.random.default_rng(samen)
    t = np.arange(int(n * STUDIO)) / STUDIO
    aus = np.zeros((len(t), 2))
    for f, kurz in ((900, 1.0), (2500, 0.75), (6000, 0.45)):
        b = z.standard_normal((len(t), 2)) * np.exp(-6.9 * t / (t60 * kurz))[:, None]
        a = np.exp(-2 * np.pi * f / STUDIO)
        from scipy.signal import lfilter
        aus += lfilter([1 - a], [1, -a], b, axis=0) * (1 if f < 1000 else dumpf)
    aus[:int(0.018 * STUDIO)] = 0
    return aus / np.sqrt((aus ** 2).sum(0)).max()


TONBAND = 'highpass=f=170,lowpass=f=4600,equalizer=f=1100:t=q:w=1:g=3,acompressor=threshold=-22dB:ratio=3:attack=6:release=120:makeup=2,vibrato=f=0.7:d=0.03,asoftclip=type=tanh'
BUEHNE = 'highpass=f=95,equalizer=f=230:t=q:w=1:g=-1.5,equalizer=f=3300:t=q:w=1:g=2,acompressor=threshold=-24dB:ratio=2.6:attack=9:release=140:makeup=2'


def mischen(arbeit, k, kapelle, ziel):
    import pyloudnorm
    import soundfile as sf
    from scipy.ndimage import uniform_filter1d
    from scipy.signal import fftconvolve
    import singen
    wahl = json.loads((arbeit / f'wahl_{k}.json').read_text())
    band = _kapelle(kapelle)
    n = len(band)
    trocken, hall = np.zeros((n, 2)), np.zeros((n, 2))
    alt = np.zeros(n)
    messer = pyloudnorm.Meter(STUDIO)
    z = np.random.default_rng(1948)

    def lege(x, schlag, pegel, seite, vorlauf, tonband=False, nass=0.22):
        x = x * 10 ** ((-17 - messer.integrated_loudness(np.concatenate([x, x[:max(0, STUDIO // 2 - len(x))]]))) / 20 + pegel / 20)
        i = round((schlag * SCHLAG - vorlauf) * STUDIO)
        x = x[:n - i]
        if tonband:
            alt[i:i + len(x)] += x
            return
        w = (seite + 1) * np.pi / 4
        zwei = np.stack([x * np.cos(w), x * np.sin(w)], 1) * np.sqrt(2)
        trocken[i:i + len(x)] += zwei
        hall[i:i + len(x)] += zwei * nass

    gesungen = {}
    for nr, (wer, strophe, melodie, schlag, pegel, seite, ab) in enumerate(ABLAUF):
        st, lage, schief, farbe, zittern = SAENGER[wer]
        silben, noten = lied.zeile(strophe, k, melodie, lage, strophe - 1)
        noten = [(s, d, m + schief, *([[(s2, m2 + schief) for s2, m2 in b[0]]] if b else [])) for s, d, m, *b in noten]
        x, _ = sf.read(arbeit / 'roh' / wahl[f'{wer}_{strophe}{melodie}']['roh'])
        y = singen.singe(x, silben, noten, TEMPO, k, samen=nr + 1, farbe=farbe, zittern=zittern, ausklang=0.7)
        vorlauf = 0.35 + (strophe - 1) * SCHLAG
        if ab is not None:
            weg = int((vorlauf + (ab - 0) * SCHLAG) * RATE)
            y[:weg] = 0
            y[weg:weg + 240] *= np.linspace(0, 1, 240)
        mit_band = wer == 'ruth' and strophe == 1
        gesungen[(wer, schlag)] = y
        lege(_ff(y, TONBAND if wer == 'ruth' else BUEHNE), schlag + (ZU_FRUEH.get(wer, 0) if ab is None else 0), pegel, seite, vorlauf, mit_band, 0.3 if len(silben) and pegel < -1 else 0.2)
    kind = arbeit / 'roh' / f'{k}_kind'
    for i, (schlag, p) in enumerate(((TAKT(21) + 2.0, -1), (TAKT(22) + 1.0, 0), (TAKT(46) + 0.6, -6))):
        x, _ = sf.read(f'{kind}{i}.wav')
        laut = np.where(np.abs(x) > 0.05 * np.abs(x).max())[0]
        lege(_ff(x[laut[0]:laut[-1] + 1500], TONBAND), schlag, p, 0, 0, i == 2, 0.1)
    # Das Tonband: Klavier und Ruth durch denselben kleinen Lautsprecher, bis die Kapelle einsetzt.
    auf = TAKT(13) * SCHLAG * STUDIO
    t = np.arange(n)
    offen = np.clip((t - auf + 0.12 * STUDIO) / (0.12 * STUDIO), 0, 1)
    zu = np.clip((t - (TAKT(46) - 0.5) * SCHLAG * STUDIO) / (2 * SCHLAG * STUDIO), 0, 1)
    offen = np.minimum(offen, 1 - zu)
    klein = _ff(band.mean(1) * 0.8, TONBAND, von=STUDIO)[:n]
    klein = np.pad(klein, (0, n - len(klein)))
    rauschen = _ff(z.standard_normal(n) * 0.012, 'highpass=f=900,lowpass=f=5200', von=STUDIO)[:n]
    rauschen = np.pad(rauschen, (0, n - len(rauschen)))
    knistern = np.zeros(n)
    for i in z.integers(0, n - 200, int(n / STUDIO * 5)):
        knistern[i:i + 60] += (0.02 + 0.05 * z.random() ** 3) * z.standard_normal(60) * np.exp(-np.arange(60) / 9)
    alt_ganz = (klein * 10 ** (-3 / 20) + rauschen + knistern) * (1 - offen) + alt
    # Wo jemand singt, macht die Kapelle ein wenig Platz.
    huelle = np.sqrt(np.maximum(uniform_filter1d(trocken.mean(1) ** 2, 4800), 0))
    huelle = uniform_filter1d(uniform_filter1d(huelle, 6000), 6000)
    ducken = 10 ** (-2.2 * np.clip(huelle / (np.percentile(huelle[huelle > 0], 80) + 1e-9), 0, 1) / 20)
    ir = _raum(2.2, 1.7, 0.5, 5)
    nass = np.stack([fftconvolve(hall[:, c], ir[:, c])[:n] for c in (0, 1)], 1)
    aus = band * offen[:, None] * ducken[:, None] + trocken + nass * 1.6 + alt_ganz[:, None]
    assert np.isfinite(aus).all()
    aus *= 10 ** ((-16 - messer.integrated_loudness(aus)) / 20)
    ende = np.clip((n - t) / (1.2 * STUDIO), 0, 1)[:, None]
    fertig = _ff(aus * ende, 'acompressor=threshold=-16dB:ratio=1.8:attack=20:release=220:makeup=1.2,alimiter=limit=0.89:level=0', kanaele=2, von=STUDIO)
    if str(ziel).endswith('.wav'):
        sf.write(ziel, fertig, STUDIO)
    else:
        subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(STUDIO), '-ac', '2', '-i', '-', '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '3', ziel], input=fertig.astype('f4').tobytes(), check=True)
    print(ziel, f'{n / STUDIO:.1f} s, {messer.integrated_loudness(fertig):.1f} LUFS')


MUSIKBOX = 'highpass=f=105,lowpass=f=5200,equalizer=f=170:t=q:w=0.9:g=5,equalizer=f=900:t=q:w=1:g=2,acompressor=threshold=-22dB:ratio=3:attack=8:release=130:makeup=2'


def _gesungen(arbeit, k, wer, was, samen=1, tempo=TEMPO, hoeher=0, **mehr):
    """Eine Strophe von einer Figur, dazu der Vorlauf in Sekunden bis zum ersten vollen Takt."""
    import soundfile as sf
    import singen
    strophe, melodie = int(was[0]), was[1]
    st, lage, schief, farbe, zittern = SAENGER[wer]
    silben, noten = lied.zeile(strophe, k, melodie, lage, strophe - 1)
    noten = [(s, d, m + schief + hoeher, *([[(s2, m2 + schief + hoeher) for s2, m2 in b[0]]] if b else [])) for s, d, m, *b in noten]
    x, _ = sf.read(arbeit / 'roh' / json.loads((arbeit / f'wahl_{k}.json').read_text())[f'{wer}_{was}']['roh'])
    return singen.singe(x, silben, noten, tempo, k, samen=samen, **(dict(farbe=farbe, zittern=zittern, ausklang=0.7) | mehr)), 0.35 + (strophe - 1) * 60 / tempo


class Studio:
    """Die Kapelle und die Handgriffe, die jede Stelle braucht."""

    def __init__(self, arbeit, k, kapelle):
        import pyloudnorm
        import soundfile as sf
        self.arbeit, self.k = arbeit, k
        self.band = _kapelle(kapelle).mean(1)
        self.messer = pyloudnorm.Meter(STUDIO, block_size=0.2)

    def pegel(self, x, db):
        return x * 10 ** ((db - self.messer.integrated_loudness(np.pad(x, (0, max(0, STUDIO - len(x)))))) / 20)

    def raum(self, x, t60, dumpf, nass, nach=0.8):
        from scipy.signal import fftconvolve
        x = np.pad(x, (0, int(nach * STUDIO)))
        return x + nass * fftconvolve(x, _raum(t60 * 1.3, t60, dumpf, 3).mean(1) * 1.4)[:len(x)]

    def mische(self, wer, was, takt, lauter=0.0, kette=BUEHNE, **mehr):
        """Jemand singt, und die Kapelle spielt ihre Takte ab [takt] dazu. Dahinter der Vorlauf bis zum ersten vollen Takt."""
        y, vor = _gesungen(self.arbeit, self.k, wer, was, **mehr)
        y = self.pegel(_ff(y, kette), -17)
        a = round((TAKT(takt) * SCHLAG - vor) * STUDIO)
        x = np.zeros(round((vor + 16 * SCHLAG + 0.5) * STUDIO))
        x[:len(y)] += y[:len(x)]
        return x + self.pegel(self.band[a:a + len(x)], -21 + lauter), vor

    def fertig(self, x, db=-19, auf=0.02, zu=0.5):
        x = self.pegel(x, db)
        x[:int(auf * STUDIO)] *= np.linspace(0, 1, int(auf * STUDIO))
        x[-int(zu * STUDIO):] *= np.linspace(1, 0, int(zu * STUDIO)) ** 1.5
        return _ff(x, 'alimiter=limit=0.7:level=0', rate=RATE, von=STUDIO)


def szenen(arbeit, k, kapelle, ordner):
    import soundfile as sf
    studio = Studio(arbeit, k, kapelle)
    band, pegel, raum, mische = studio.band, studio.pegel, studio.raum, lambda *a, **m: studio.mische(*a, **m)[0]

    def fertig(name, x, **mehr):
        x = studio.fertig(x, **mehr)
        sf.write(Path(ordner) / 'roh' / f'lied_{name}.wav', x, RATE)
        print(name, k, f'{len(x) / RATE:.1f} s')

    # Freitag, neun Uhr: Viv auf der kleinen Bühne. Beim zweiten Mal singt sie die andere Melodie.
    fertig('buehne', raum(mische('viv', '1b', 17), 1.1, 0.5, 0.5), zu=0.9)
    # Die Schallplatte in der Jukebox, mit Knistern. Beim zweiten Mal zieht Sol den Stecker.
    z = np.random.default_rng(1979)
    platte = mische('viv', '1b', 17, lauter=1.5)
    for i in z.integers(0, len(platte) - 90, int(len(platte) / STUDIO * 9)):
        platte[i:i + 80] += (0.01 + 0.05 * z.random() ** 3) * z.standard_normal(80) * np.exp(-np.arange(80) / 11)
    platte = _ff(platte, MUSIKBOX, von=STUDIO)
    halb = int(8.35 * SCHLAG * STUDIO)
    fertig('jukebox', raum(platte[:halb], 0.5, 0.5, 0.35, 0.4), db=-20, zu=0.6)
    rest = platte[int(0.35 * STUDIO):]
    t = np.arange(int(3.1 * STUDIO)) / STUDIO
    schnell = np.where(t < 1.45, 1, np.clip(1 - (t - 1.45) / 1.35, 0, 1) ** 1.4)
    aus = np.interp(np.cumsum(schnell), np.arange(len(rest)), rest) * np.clip(schnell * 1.6, 0, 1)
    fertig('stecker', raum(aus, 0.5, 0.5, 0.35, 0.3), db=-20)
    # Zwei Uhr nachts: Viv probiert, ob die Stimme noch da ist. Leise, ohne Kapelle.
    y, _ = _gesungen(arbeit, k, 'viv', '1a', samen=5, tempo=84, hoeher=-2, hauch=0.35, zittern=0.22)
    fertig('leise', raum(_ff(y, BUEHNE + ',highshelf=f=3500:g=-3'), 0.7, 0.4, 0.45), db=-24)
    # Und draußen, unter dem Vordach, singt einer vier Wörter weiter.
    y, vor = _gesungen(arbeit, k, 'frank', '2a', samen=6, tempo=84, hoeher=-2, zittern=0.15)
    ab, bis = ((2, 8), (4, 8))[k == 'en']
    y = _ff(y, 'highpass=f=130,lowpass=f=2300,equalizer=f=420:t=q:w=1:g=3')
    a, b = (int((vor + s * 60 / 84) * STUDIO) for s in (ab - 0.12, bis - 0.1))
    fertig('vierwoerter', raum(y[a:b], 0.9, 0.3, 0.9), db=-26, auf=0.05, zu=0.6)
    # Nach dem Geständnis singt Frank die zweite Strophe, mit dem Rücken zum Raum.
    fertig('frank', raum(mische('frank', '2a', 23, lauter=-1), 0.9, 0.4, 0.5), zu=0.9)
    # Der Chor am Samstagmorgen.
    n = round((0.35 + SCHLAG + 16.9 * SCHLAG) * STUDIO)
    chor = np.zeros(n)
    for nr, (wer, p) in enumerate((('frank', 0), ('viv', -1), ('sol', -5), ('toby', -5.5), ('gus', -7), ('dottie', -4), ('dale', -6))):
        y, vor = _gesungen(arbeit, k, wer, '2a', samen=20 + nr)
        y = pegel(_ff(y, BUEHNE), -20 + p)
        # Dale ist eine Zeile voraus, soweit das in vier Takten geht.
        v = int(1.0 * SCHLAG * STUDIO) if wer == 'dale' else int(z.integers(0, 700))
        y = y[v:] if wer == 'dale' else np.pad(y, (v, 0))
        chor[:min(n, len(y))] += y[:n]
    a = round((TAKT(27) * SCHLAG - vor) * STUDIO)
    fertig('alle', raum(chor + pegel(band[a:a + n], -20), 0.8, 0.5, 0.5), db=-17.5, zu=0.9)
    # Der Wagen fährt über die Brücke, und jemand darin singt, beide Strophen, bis man ihn nicht mehr hört.
    teile = [_gesungen(arbeit, k, 'frank', was, samen=40 + i, tempo=112, zittern=0.2) for i, was in enumerate(('1a', '2a'))]
    takt = 60 / 112
    x = np.zeros(int((33 * takt + 1.5) * STUDIO))
    for i, (y, vor) in enumerate(teile):
        y, a = _ff(y, BUEHNE), int((0.4 + 16 * i * takt + i * takt - vor) * STUDIO)
        y, a = y[max(0, -a):], max(0, a)
        x[a:a + len(y)] += y[:len(x) - a]
    nah = _ff(x, 'highpass=f=140,lowpass=f=2600', von=STUDIO)[:len(x)]
    fern = _ff(raum(x, 1.8, 0.25, 1.4, 0), 'highpass=f=260,lowpass=f=1100', von=STUDIO)[:len(x)]
    m = min(len(nah), len(fern))
    weg = np.linspace(0, 1, m) ** 0.8
    fertig('bruecke', (nah[:m] * (1 - weg) ** 1.3 + fern[:m] * 0.8) * 10 ** (-17 * weg / 20), db=-24, zu=2.2)


# Was gesprochen dasteht, und was davon gesungen wird: Strophe, Schläge von bis.
AUFGESAGT = {
    'de': (('frag mich nicht woher ich komme frag mich wo ich morgen sing', '1a', 0, 16.4), ('frag mich nicht woher ich komme', '1a', 0, 8), ('frag mich wo ich morgen sing', '1a', 8, 16.4),
           ('und nennt mich einer bei meinem namen dann dreh ich mich um und bleib', '2a', -1, 16.4), ('und nennt mich einer bei meinem namen', '2a', -1, 8)),
    'en': (('dont you ask me where i come from ask me where ill sing tonight', '1a', 0, 16.4), ('dont you ask me where i come from', '1a', 0, 8), ('ask me where ill sing tonight', '1a', 8, 16.4),
           ('and if somebody calls me by my real name ill turn right round and stay', '2a', -1, 16.4), ('and if somebody calls me by my real name', '2a', -1, 8)),
}


def einsetzen(arbeit, k, kapelle, ordner):
    import re
    import soundfile as sf
    import stimme
    if k != 'de':
        stimme.KURZ, (stimme.STIMME, stimme.SPRACHE) = k, stimme.SPRACHEN[k]
    studio, ordner, sofort = Studio(arbeit, k, kapelle), Path(ordner), {}
    motel = 'blue_palm' in ''.join(stimme.lade(ordner))
    for zeile, (s, st) in stimme._liste(ordner).items():
        glatt = re.sub(r"[^a-zäöüß ]", '', s.lower())
        treffer = next((x for x in AUFGESAGT[k] if x[0] == glatt), None)
        if not treffer or st not in ('azelma', 'eponine'):
            continue
        _, was, von, bis = treffer
        if st == 'eponine':
            # Viv singt es im ganzen Abendkleid.
            x, vor = studio.mische('viv', was, 13)
            x = studio.raum(x, 1.1, 0.5, 0.5)
        elif motel:
            # Ruth, 1948, auf Tonband: das Klavier neben ihr und das Band darunter.
            x, vor = studio.mische('ruth', was, 5 if was == '1a' else 23, lauter=-2)
            x = _ff(x + np.random.default_rng(48).standard_normal(len(x)) * 0.006, TONBAND, von=STUDIO)
        else:
            y, vor = _gesungen(arbeit, k, 'ruth', was, samen=9)
            x = studio.raum(_ff(y, BUEHNE), 0.6, 0.4, 0.4)
        a, b = (int(max(0, vor + t * SCHLAG) * STUDIO) for t in (von - 0.2, bis + (0.4 if bis < 16 else 2)))
        sf.write(ordner / 'roh' / f'{zeile}_99.wav', studio.fertig(x[a:b].copy(), zu=0.3 if bis < 16 else 0.8), RATE)
        sofort[zeile] = {'versuche': 1000, 'bester': 99, 'wert': 1.0, 'gut': True, 'gesungen': True}
        print('gesungen', st, s)
    (ordner / 'stand_lied.json').write_text(json.dumps(sofort, ensure_ascii=False, indent=0))


if __name__ == '__main__':
    was, arbeit, *rest = sys.argv[1:]
    globals()[was](Path(arbeit), *rest)
