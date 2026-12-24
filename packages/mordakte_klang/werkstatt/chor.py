"""Hundert Leute auf einem Berg: Sie singen beim Ziehen, rufen einen Namen und zählen das Jahr herunter.

    python chor.py vorsprechen <arbeit> <de|en> [anzahl]          (Umgebung mit pocket_tts)
    python chor.py schneiden <arbeit> <de|en>                      (Umgebung mit pyworld, faster_whisper)
    python chor.py ziehen <arbeit> <de|en> <liedordner> <kapitelordner>
    python chor.py rufe <arbeit> <de|en> <kapitelordner>…

Zwölf Stimmen sprechen vor. Aus jedem Vorsprechen macht der Vocoder WORLD viele
Rufer: höher, länger, heller, denn wer ruft, hebt die Stimme, zieht den Vokal und
drückt. Jeder steht woanders und ist ein wenig zu früh oder zu spät. `ziehen` und
`rufe` legen `lied_<name>.wav` neben die Sprachaufnahmen eines Kapitels
(`klang: "lied:<name>"` in kapitelklang.json) und tauschen gegen den Chor, was im
Text alle gemeinsam rufen (Person `chor` in kapitelzitate.json).

`<liedordner>` ist der Arbeitsordner von lied.py: Die Sängerinnen und Sänger sind
dieselben, nur stehen sie diesmal im Schnee und haben kein Klavier.
"""
import json
import re
import sys
from pathlib import Path

import numpy as np

import frag_mich_nicht as lied
from lied import BUEHNE, RATE, SAENGER, STUDIO, Studio, _ff, _gesungen

STIMMEN = {'anna': 'w', 'azelma': 'w', 'eponine': 'w', 'eve': 'w', 'fantine': 'w', 'jane': 'w', 'mary': 'w', 'vera': 'w', 'charles': 'm', 'george': 'm', 'michael': 'm', 'paul': 'm'}
ZAHLEN = {'de': ('Zehn', 'Neun', 'Acht', 'Sieben', 'Sechs', 'Fünf', 'Vier', 'Drei', 'Zwei', 'Eins'),
          'en': ('Ten', 'Nine', 'Eight', 'Seven', 'Six', 'Five', 'Four', 'Three', 'Two', 'One')}
VORSPRECHEN = {k: {'zahlen': [f'{w}!' for w in z], 'marcy': ['Marcy!'] * 4} for k, z in ZAHLEN.items()}
ZUGTEMPO = 76


def vorsprechen(arbeit, k, anzahl=3):
    import soundfile as sf
    import torch
    import stimme
    from pocket_tts import TTSModel
    torch.set_num_threads(1)
    modell = TTSModel.load_model(language=stimme.SPRACHEN[k][1], quantize=True)
    (arbeit / 'ruf').mkdir(parents=True, exist_ok=True)
    for st in STIMMEN:
        probe = modell.get_state_for_audio_prompt(st)
        for was, worte in VORSPRECHEN[k].items():
            for i in range(int(anzahl)):
                ziel = arbeit / 'ruf' / f'{k}_{was}_{st}_{i}.wav'
                if not ziel.exists():
                    torch.manual_seed(1979 + 31 * i)
                    sf.write(ziel, modell.generate_audio(probe, ' '.join(worte)).numpy(), RATE)


def schneiden(arbeit, k):
    """Sucht in jedem Vorsprechen die einzelnen Wörter. Das Ohr sagt ungefähr wo, die leiseste Stelle dazwischen genau."""
    import librosa
    import soundfile as sf
    import singen
    ziffern = {str(10 - i): w.lower() for i, w in enumerate(ZAHLEN[k])}
    offen = [(d, sf.read(d)[0]) for d in sorted((arbeit / 'ruf').glob(f'{k}_*.wav')) if not d.with_suffix('.json').exists()]
    while offen:
        # Das Ohr hört immer eine halbe Minute am Stück. Also bekommt es so viele auf einmal, wie hineinpassen.
        gruppe, band, laenge = [], [], 0
        while offen and laenge + len(offen[0][1]) < 28 * RATE:
            datei, x = offen.pop(0)
            gruppe.append((datei, x, laenge / RATE))
            band += [x, np.zeros(RATE // 2)]
            laenge += len(x) + RATE // 2
        ton = librosa.resample(np.concatenate(band).astype('f4'), orig_sr=RATE, target_sr=16000)
        seg, _ = singen._ohr().transcribe(ton, language=k, word_timestamps=True, beam_size=1)
        gehoert = [(re.sub(r'\W', '', w.word.lower()), w.start, w.end) for s in seg for w in s.words]
        for datei, x, ab in gruppe:
            worte = [(ziffern.get(w, w), a - ab, b - ab) for w, a, b in gehoert if ab - 0.2 < (a + b) / 2 < ab + len(x) / RATE + 0.2]
            if '_zahlen_' in datei.name and [w for w, _, _ in worte] != list(ziffern.values()) or len(worte) < 2:
                datei.with_suffix('.json').write_text('[]')
                continue
            rahmen = int(0.01 * RATE)
            e = np.convolve([np.mean(x[j:j + rahmen] ** 2) for j in range(0, len(x) - rahmen, rahmen)], np.ones(3) / 3, 'same')
            grenzen = [0.0]
            for (_, _, b), (_, c, _) in zip(worte, worte[1:]):
                von, bis = max(0, int((min(b, c) - 0.09) * 100)), int((max(b, c) + 0.07) * 100)
                grenzen.append((von + int(e[von:bis].argmin())) / 100)
            grenzen.append(len(x) / RATE)
            datei.with_suffix('.json').write_text(json.dumps([[round(a, 2), round(b, 2)] for a, b in zip(grenzen, grenzen[1:])]))


def _rufer(arbeit, k, was, stelle=None):
    """Alle, die dieses Wort vorgesprochen haben: (Geschlecht, zerlegter Klang)."""
    import soundfile as sf
    import singen
    aus = []
    for datei in sorted((arbeit / 'ruf').glob(f'{k}_{was}_*.wav')):
        schnitt = json.loads(datei.with_suffix('.json').read_text())
        x, _ = sf.read(datei)
        for a, b in schnitt if stelle is None else schnitt[stelle:stelle + 1]:
            y = x[int(a * RATE):int(b * RATE)]
            laut = np.flatnonzero(np.abs(y) > 0.04 * np.abs(y).max())
            y = y[max(0, laut[0] - 700):laut[-1] + 900]
            if 0.15 < len(y) / RATE < 1.1:
                aus.append((STIMMEN[datei.stem.split('_')[2]], singen.zerlegt(y / np.abs(y).max())))
    return aus


def _ruf(mensch, z, heben=6.0, dehnen=1.7, druck=7.0):
    """Aus Gesprochenem wird Gerufenes."""
    import pyworld as w
    art, (f0, sp, ap) = mensch
    farbe = z.uniform(0.94, 1.12)
    heben = heben + z.normal(0, 1.3)
    klingt = f0 > 0
    if klingt.sum() < 5:
        return np.zeros(1)
    a, b = np.flatnonzero(klingt)[[0, -1]]
    # Gezogen wird nur, was klingt, und die Mitte am meisten.
    tempo = np.ones(len(f0))
    u = np.linspace(0, 1, b - a + 1)
    tempo[a:b + 1] = 1 / (1 + (dehnen * z.uniform(0.85, 1.2) - 1) * 1.5 * np.sin(np.pi * u) ** 0.7)
    zeit = np.concatenate([[0], np.cumsum(1 / tempo)])[:-1]
    n = int(zeit[-1])
    q = np.interp(np.arange(n), zeit, np.arange(len(f0)))
    i = np.clip(q.round().astype(int), 0, len(f0) - 1)
    mitte = np.median(np.log2(f0[klingt]))
    linie = np.interp(np.arange(len(f0)), np.flatnonzero(klingt), np.log2(f0[klingt]))
    u = np.clip((np.arange(n) - np.interp(a, np.arange(len(f0)), zeit)) / max(1, np.interp(b, np.arange(len(f0)), zeit) - np.interp(a, np.arange(len(f0)), zeit)), 0, 1)
    # Ein Ruf springt hinauf, bleibt oben und fällt am Ende.
    bogen = heben / 12 + 0.16 * np.sin(np.pi * u ** 0.7) - 0.28 * u ** 3
    f = 2 ** (mitte + 0.55 * (linie[i] - mitte) + bogen) * (1 + 0.006 * np.convolve(z.standard_normal(n), np.ones(5) / 5, 'same'))
    f = np.where(klingt[i], f, 0)
    hz = np.arange(sp.shape[1])
    s = np.stack([np.interp(hz / farbe, hz, r) for r in sp[i]])
    oktave = np.log2(np.linspace(0, RATE / 2, sp.shape[1]).clip(300, 5000) / 900)
    s = s * 10 ** (druck * np.clip(oktave, -1.6, 1.7) / 10)
    return w.synthesize(f, np.ascontiguousarray(s), np.ascontiguousarray(np.clip(ap[i] * 0.8, 1e-6, 1)), RATE, 5.0)


def _menge(rufer, anzahl, samen, streuung=0.07, weit=(0.2, 1.0), vorne=0.3, dauer=3.0, **wie):
    """Viele rufen dasselbe. Wer weit weg steht, klingt leiser und dumpfer und kommt später an."""
    z = np.random.default_rng(samen)
    x = np.zeros(int(dauer * STUDIO))
    nah, fern = x.copy(), x.copy()
    for nr in range(anzahl):
        y = _ruf(rufer[z.integers(len(rufer))], z, **wie)
        y = y / (np.sqrt(np.mean(y ** 2)) + 1e-9)
        y = np.interp(np.arange(len(y) * 2) / 2, np.arange(len(y)), y)
        ab = z.uniform(*weit)
        a = int(max(0, vorne + z.normal(0, streuung) + 0.06 * ab) * STUDIO)
        y = y[:len(x) - a] * (1 - 0.75 * ab) * 10 ** (z.normal(0, 2) / 20)
        (nah if ab < 0.55 else fern)[a:a + len(y)] += y
    return nah + _ff(fern, 'lowpass=f=2600:p=1,highpass=f=200', von=STUDIO)[:len(x)]


class Freien(Studio):
    """Ein Studio ohne Kapelle. Es steht auf einem Berg."""

    def __init__(self):
        import pyloudnorm
        self.messer = pyloudnorm.Meter(STUDIO, block_size=0.2)

    def berg(self, x, nach=2.6):
        """Drüben steht noch ein Berg. Er antwortet nach einer guten Sekunde, dumpfer und nur halb überzeugt."""
        x = np.pad(x, (0, int(nach * STUDIO)))
        dumpf = _ff(x, 'highpass=f=260,lowpass=f=1500', von=STUDIO)[:len(x)]
        dumpf = np.pad(dumpf, (0, max(0, len(x) - len(dumpf))))
        for t, db in ((1.12, -13), (1.31, -17), (2.05, -21)):
            a = int(t * STUDIO)
            x[a:] += dumpf[:-a] * 10 ** (db / 20)
        return x

    def stadt(self, x, nach=1.6):
        """Tief unten, über Dächer und Schnee."""
        return self.raum(_ff(x, 'highpass=f=240,lowpass=f=1250:p=1,lowpass=f=2200', von=STUDIO)[:len(x)], 2.2, 0.2, 1.5, nach)


def _fertig(studio, x, ordner, name, db, **mehr):
    import soundfile as sf
    x = studio.fertig(x, db=db, **mehr)
    sf.write(Path(ordner) / 'roh' / f'{name}.wav', x, RATE)
    print(Path(ordner).name, name, f'{len(x) / RATE:.1f} s', flush=True)


def _tausche(studio, k, ordner, texte):
    """Legt für jede Zeile in [texte] den Chor an die Stelle der gesprochenen Aufnahme."""
    import stimme
    if k != 'de':
        stimme.KURZ, (stimme.STIMME, stimme.SPRACHE) = k, stimme.SPRACHEN[k]
    ordner = Path(ordner)
    (ordner / 'roh').mkdir(exist_ok=True)
    stand = ordner / 'stand_lied.json'
    sofort = json.loads(stand.read_text()) if stand.exists() else {}
    for zeile, (s, st) in stimme._liste(ordner).items():
        if macht := texte.get((re.sub(r'[^a-zäöüß ]', '', s.lower()).strip(), st)):
            x, wie = macht()
            _fertig(studio, x, ordner, f'{zeile}_99', **wie)
            sofort[zeile] = {'versuche': 1000, 'bester': 99, 'wert': 1.0, 'gut': True, 'gesungen': True}
    stand.write_text(json.dumps(sofort, ensure_ascii=False, indent=0))


def rufe(arbeit, k, *ordner):
    studio = Freien()
    namen = [z.lower() for z in ZAHLEN[k]]
    zahl = {n: _rufer(arbeit, k, 'zahlen', 10 - n) for n in range(1, 11)}
    marcy = _rufer(arbeit, k, 'marcy')
    print({n: len(r) for n, r in zahl.items()}, 'Marcy', len(marcy), flush=True)

    def alle(n, samen, haus=60, weit=70):
        """Das Haus, der Berg und die Stadt."""
        h = _menge(zahl[n], haus, samen, 0.055, vorne=0.25, dauer=2.2)
        s = _menge(zahl[n], weit, samen + 1, 0.16, vorne=0.42, dauer=2.2)
        h, s = studio.berg(studio.raum(studio.pegel(h, -20), 0.9, 0.4, 0.5)), studio.stadt(studio.pegel(s, -27))
        m = min(len(h), len(s))
        return h[:m] + s[:m]

    def marcyruf():
        return studio.berg(studio.raum(studio.pegel(_menge(marcy, 100, 11, 0.075, dehnen=2.1, heben=6.5, dauer=2.4), -20), 0.6, 0.2, 0.25)), dict(db=-15, zu=1.4)

    def foyer(n):
        return studio.raum(_menge(zahl[n], 70, 90 + n, 0.06, vorne=0.12, dauer=1.4), 1.0, 0.5, 0.55, 0.7), dict(db=-16, zu=0.6)

    def drunten(n):
        return studio.stadt(_menge(zahl[n], 90, 80 + n, 0.17, vorne=0.3, dauer=1.8, dehnen=1.9), 1.2), dict(db=-23, zu=1.0)

    texte = {('marcy', 'michael'): marcyruf, (namen[0], 'michael'): lambda: (alle(10, 10), dict(db=-15, zu=1.6)),
             (namen[1], 'michael'): lambda: foyer(9), (namen[2], 'michael'): lambda: drunten(8)}
    for o in ordner:
        _tausche(studio, k, o, texte)
        if '12' not in Path(o).name:
            continue
        # „Station drei ist schon bei sechs.“ Man hört es: Vorn im Foyer sind sie bei sieben.
        x = np.zeros(int(4.6 * STUDIO))
        for y, t, db in ((foyer(7)[0], 0.2, -21), (drunten(7)[0], 0.75, -29), (foyer(6)[0], 1.75, -21), (drunten(6)[0], 2.3, -29)):
            y, a = studio.pegel(y, db), int(t * STUDIO)
            x[a:a + len(y)] += y[:len(x) - a]
        alt = np.random.default_rng(3)
        for n, t in ((5, 0.45), (4, 1.25), (3, 2.15)):
            y = studio.raum(_menge(zahl[n], 9, 40 + n, 0.12, weit=(0, 0.35), vorne=0.1, dauer=1.3, heben=1.5 + alt.random(), dehnen=1.9, druck=2.5), 1.0, 0.5, 0.35, 0.5)
            a = int(t * STUDIO)
            x[a:a + len(y)] += studio.pegel(y, -22)[:len(x) - a]
        _fertig(studio, x, o, 'lied_neunacht', -18, zu=0.8)
        # Drei, zwei, eins: jedes Mal ein paar mehr.
        x = np.zeros(int(7.2 * STUDIO))
        for n, t, db in ((3, 0, -20), (2, 1.15, -18.5), (1, 2.3, -17)):
            y, a = studio.pegel(alle(n, 200 + n, 50 + 15 * (3 - n), 60 + 25 * (3 - n)), db), int(t * STUDIO)
            x[a:a + len(y)] += y[:len(x) - a]
        _fertig(studio, x[:int(5.4 * STUDIO)], o, 'lied_dreizwei', -14.5, zu=1.2)


def ziehen(arbeit, k, liedordner, ordner):
    """Frank fängt an, Station drei summt, dann singen alle die zweite Strophe, die nach oben geht. Bei den langen Tönen gibt das Seil nach."""
    studio, liedordner, z = Freien(), Path(liedordner), np.random.default_rng(1979)
    schlag = 60 / ZUGTEMPO

    def singt(wer, was, samen, schief=0.0, farbe=1.0, **mehr):
        return _gesungen(liedordner, k, wer, was, samen=samen, tempo=ZUGTEMPO, hoeher=schief, **(dict(farbe=SAENGER[wer][3] * farbe, ausklang=0.6) | mehr))[0]

    lang = int((0.35 + 33.4 * schlag + 2.4) * STUDIO)
    x = np.zeros(lang)

    def lege(y, takt, db, versatz=0.0):
        a = max(0, int((takt * 4 * schlag + versatz) * STUDIO))
        y = studio.pegel(y, db)[:lang - a]
        x[a:a + len(y)] += y

    lege(_ff(singt('frank', '1a', 5, zittern=0.16), BUEHNE), 0, -20)
    # Acht alte Leute in Decken: Sie kennen die Melodie, der Text fällt ihnen gleich wieder ein.
    for nr in range(9):
        y = singt(('frank', 'viv', 'ruth')[nr % 3], '1a', 30 + nr, schief=z.normal(0, 0.14), farbe=z.uniform(0.92, 1.04), zittern=0.5)
        y = _ff(y, 'lowpass=f=420,lowpass=f=700,highpass=f=110,equalizer=f=260:t=q:w=1:g=4')
        halb = int(8 * schlag * STUDIO)
        y[:halb] *= np.linspace(0, 1, halb) ** 3
        lege(y, 0, -29 + z.normal(0, 1.2), z.uniform(-0.02, 0.09))
    # Alle, die einen mit Text und die anderen mit Überzeugung.
    chor = np.zeros(lang)
    for nr in range(44):
        wer = list(SAENGER)[nr % len(SAENGER)]
        ueberzeugt = nr % 7 == 6
        y = singt(wer, '2a', 100 + nr, schief=z.normal(0, 0.45 if ueberzeugt else 0.12), farbe=z.uniform(0.9, 1.1), zittern=z.uniform(0.1, 0.45), weich=z.uniform(0.05, 0.11))
        ab = z.random()
        y = _ff(y, BUEHNE + f',lowpass=f={int(7000 - 4600 * ab)},highshelf=f=2500:g=3')
        a = max(0, int((15 * schlag + z.normal(0, 0.045) + 0.05 * ab + (0.12 if ueberzeugt else 0)) * STUDIO))
        y = studio.pegel(y, -26 - 9 * ab + (3 if ueberzeugt else 0))[:lang - a]
        chor[a:a + len(y)] += y
    x += studio.pegel(chor, -16.5)
    x = studio.raum(x, 0.7, 0.2, 0.22, 0)
    # Auf eins und drei stemmen sich alle in den Schnee. Bei den langen Tönen ächzt das Kabel.
    t = np.arange(int(0.42 * STUDIO)) / STUDIO
    for s in range(0, 33, 2):
        viele = 1 if s < 16 else 1.5
        for _ in range(int(16 * viele)):
            tritt = z.standard_normal(len(t)) * np.exp(-t / z.uniform(0.03, 0.09)) * (z.random(len(t)) < 0.35)
            tritt = np.convolve(tritt, np.ones(int(z.integers(6, 22))) / 8, 'same')
            a = int((0.35 + s * schlag + abs(z.normal(0, 0.05))) * STUDIO)
            x[a:a + len(tritt)] += 0.007 * z.uniform(0.3, 1) * tritt[:lang - a]
        if s in (6, 14, 22, 26, 28, 30):
            u = np.arange(int(0.9 * schlag * STUDIO)) / STUDIO
            f = 118 + 46 * np.sin(np.pi * u / u[-1]) + 6 * np.cumsum(z.standard_normal(len(u))) / np.sqrt(len(u))
            ph = np.cumsum(f) / STUDIO
            ruck = np.exp(-((ph % 1) / 0.12)) * (0.6 + 0.4 * z.random())
            aechz = _ff(ruck - ruck.mean(), 'equalizer=f=640:t=q:w=2.5:g=14,equalizer=f=1500:t=q:w=3:g=11,highpass=f=300,lowpass=f=3400', von=STUDIO)[:len(u)]
            aechz *= np.sin(np.pi * np.arange(len(aechz)) / len(aechz)) ** 1.5
            a = int((0.42 + s * schlag) * STUDIO)
            x[a:a + len(aechz)] += studio.pegel(aechz, -31)[:lang - a]
    _fertig(studio, x, ordner, 'lied_zieht', -17, zu=1.6)

    # Dann hält es an, und Frank singt allein weiter. Eine halbe Zeile. Den Rest überlässt er den anderen.
    halb = re.sub(r'[^a-zäöüß ]', '', lied.GESPROCHEN[k][1].lower().split(' dann ')[0].split(' ill ')[0].split(" i'll ")[0]).strip()

    def frank():
        y, vor = _gesungen(liedordner, k, 'frank', '2a', samen=77, tempo=80, zittern=0.14)
        a, b = (int((vor + s * 60 / 80) * STUDIO) for s in (-1.25, 8.05))
        y = _ff(y, BUEHNE)[max(0, a):b]
        return studio.berg(studio.raum(studio.pegel(y, -20), 0.6, 0.2, 0.1), 1.6), dict(db=-20, zu=1.2)
    _tausche(studio, k, ordner, {(halb, 'charles'): frank})


if __name__ == '__main__':
    was, arbeit, *rest = sys.argv[1:]
    globals()[was](Path(arbeit), *rest)
