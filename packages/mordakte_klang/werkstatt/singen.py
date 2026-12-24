"""Lässt eine gesprochene Zeile singen.

Die Sprachstimmen können nicht singen. Darum wird die gesprochene Zeile mit dem
Vocoder WORLD (pyworld, MIT) in Tonhöhe, Klangfarbe und Hauch zerlegt, Silbe für
Silbe auf die Noten gelegt und wieder zusammengesetzt: Der Vokal liegt auf dem
Schlag und wird gehalten, die Konsonanten behalten ihr Tempo und stehen davor,
wie es Sänger machen.

    singe(ton, silben, noten, tempo)   -> gesungene Zeile, 24 kHz

[silben] sind Wörter mit Trennstrichen („wo-her ich kom-me“), [noten] je Silbe
(Schlag, Dauer, MIDI-Ton) oder, wenn eine Silbe über mehrere Töne gezogen wird,
(Schlag, Dauer, MIDI-Ton, [(Schlag, MIDI-Ton), …]).
"""
import difflib
import functools
import re

import numpy as np

RATE = 24000
RAHMEN = 0.005


@functools.cache
def _ohr():
    from faster_whisper import WhisperModel
    return WhisperModel('small', compute_type='int8', cpu_threads=2)


def zerlegt(x):
    return _zerlegt(np.ascontiguousarray(x, dtype='f8').tobytes())


@functools.lru_cache(16)
def _zerlegt(roh):
    import pyworld as w
    x = np.frombuffer(roh, 'f8')
    f0, t = w.harvest(x, RATE, f0_floor=60, f0_ceil=520, frame_period=1000 * RAHMEN)
    f0 = w.stonemask(x, f0, t, RATE)
    return f0, w.cheaptrick(x, f0, t, RATE), w.d4c(x, f0, t, RATE)


def _glatt(v, breit):
    k = np.hanning(max(3, int(breit / RAHMEN) | 1))
    return np.convolve(np.pad(v, len(k) // 2, mode='edge'), k / k.sum(), 'valid')


def klang(sp, f0):
    """Wie sehr ein Augenblick klingt, in dB: stimmhaft, zwischen 250 und 3000 Hz."""
    f = np.linspace(0, RATE / 2, sp.shape[1])
    e = 10 * np.log10(sp[:, (f > 250) & (f < 3000)].sum(1) + 1e-12)
    return _glatt(e - np.where(f0 > 0, 0, 14), 0.045)


def woerter(x, text, sprache):
    """Anfang und Ende jedes Worts, vom Ohr geschätzt. Fehlt eines, wird es zwischen die Nachbarn gelegt."""
    import librosa
    seg, _ = _ohr().transcribe(librosa.resample(x.astype('f4'), orig_sr=RATE, target_sr=16000), language=sprache, word_timestamps=True, beam_size=5, initial_prompt=text)
    glatt = lambda s: re.sub(r'[^\w]', '', s.lower().replace('’', '').replace("'", ''))
    gehoert = [(glatt(w.word), w.start, w.end) for s in seg for w in s.words]
    soll = [glatt(w) for w in text.split()]
    aus = [None] * len(soll)
    for a, b, n in difflib.SequenceMatcher(None, soll, [g[0] for g in gehoert], autojunk=False).get_matching_blocks():
        for i in range(n):
            aus[a + i] = gehoert[b + i][1:]
    treffer = sum(a is not None for a in aus)
    for i, a in enumerate(aus):
        if a is None:
            links = next((aus[j][1] for j in range(i - 1, -1, -1) if aus[j]), 0)
            j = next((j for j in range(i + 1, len(aus)) if aus[j]), None)
            rechts = aus[j][0] if j is not None else len(x) / RATE
            n = (j if j is not None else len(aus)) - i
            aus[i] = (links, links + (rechts - links) / n)
    return aus, treffer / len(soll)


@functools.lru_cache(64)
def _woerter(roh, text, sprache):
    return woerter(np.frombuffer(roh, 'f4').astype('f8'), text, sprache)


def silbenkerne(k, f0, worte, anzahl):
    """Der lauteste Augenblick jeder Silbe. [anzahl] Silben je Wort."""
    kand = [i for i in range(2, len(k) - 2) if k[i] >= k[i - 1] and k[i] > k[i + 1] and k[i] > k.max() - 32]
    # Auch Schultern zulassen: Zwei Vokale stoßen manchmal ohne Tal aneinander.
    kand = sorted({*kand, *range(4, len(k) - 4, 6)})
    kand = [i for i in kand if k[i] > k.max() - 26]
    spitze = np.array([k[i] - max(k[max(0, i - 14):i + 15].max(), k[i]) for i in kand])
    wort = [j for j, n in enumerate(anzahl) for _ in range(n)]
    platz = []
    for j, n in enumerate(anzahl):
        a, b = worte[j]
        platz += [a + (b - a) * (i + 0.55) / n for i in range(n)]
    N, M = len(wort), len(kand)
    wert, vor = np.full((N, M), -1e9), np.zeros((N, M), int)
    zeit = np.array(kand) * RAHMEN
    for s in range(N):
        a, b = worte[wort[s]]
        eigen = 0.25 * (k[kand] - k.max()) + 1.2 * spitze - 60 * np.clip(a + 0.02 - zeit, 0, None) - 60 * np.clip(zeit - b, 0, None) - 9 * np.abs(zeit - platz[s])
        if s == 0:
            wert[0] = eigen
            continue
        for m in range(M):
            darf = np.where(zeit[:m] <= zeit[m] - 0.085)[0]
            if not len(darf):
                continue
            # Zwischen zwei Silben liegt ein Tal: je tiefer, desto besser.
            tal = np.array([min(k[kand[q]], k[kand[m]]) - k[kand[q]:kand[m] + 1].min() for q in darf])
            v = wert[s - 1][darf] + 0.35 * np.minimum(tal, 12)
            q = int(v.argmax())
            wert[s, m], vor[s, m] = v[q] + eigen[m], darf[q]
    m = int(wert[-1].argmax())
    weg = [m]
    for s in range(N - 1, 0, -1):
        m = vor[s, m]
        weg.append(m)
    return [kand[m] for m in reversed(weg)], float(wert[-1].max())


def grenzen(k, f0, kerne):
    """Je Silbe der Vokal als (Anfang, Ende) in Rahmen."""
    aus = []
    for i, c in enumerate(kerne):
        links = 0 if i == 0 else kerne[i - 1] + int(k[kerne[i - 1]:c + 1].argmin())
        rechts = len(k) - 1 if i == len(kerne) - 1 else c + int(k[c:kerne[i + 1] + 1].argmin())
        a = b = c
        while a > links and k[a - 1] > k[c] - 6 and f0[a - 1] > 0:
            a -= 1
        while b < rechts and k[b + 1] > k[c] - 7 and f0[b + 1] > 0:
            b += 1
        aus.append((a, max(b, a + 6)))
    for i in range(1, len(aus)):
        if aus[i][0] <= aus[i - 1][1]:
            m = (aus[i][0] + aus[i - 1][1]) // 2
            aus[i - 1], aus[i] = (aus[i - 1][0], m), (m + 1, max(aus[i][1], m + 5))
    return aus


def singe(x, silben, noten, tempo, sprache='de', samen=1, zittern=0.32, weich=0.07, hauch=0.0, vorlauf=0.35, ausklang=0.5, farbe=1.0, bericht=False):
    """[farbe] über eins hebt die Formanten (kleinerer Mensch), [hauch] mischt Luft dazu.
    [zittern] ist die Hälfte der Bebung in Halbtönen."""
    import pyworld as w
    zufall = np.random.default_rng(samen)
    text = silben.replace('-', '')
    anzahl = [len(s.split('-')) for s in silben.split()]
    assert sum(anzahl) == len(noten), (sum(anzahl), len(noten))
    f0, sp, ap = zerlegt(x)
    k = klang(sp, f0)
    worte, treffer = _woerter(x.astype('f4').tobytes(), text, sprache)
    boegen, noten = [n[3] if len(n) > 3 else [] for n in noten], [n[:3] for n in noten]
    kerne, wert = silbenkerne(k, f0, worte, anzahl)
    vokale = grenzen(k, f0, kerne)
    schlag = 60 / tempo
    beginn = np.array([vorlauf + s * schlag + 0.008 * zufall.standard_normal() for s, _, _ in noten])
    ende = np.array([vorlauf + (s + d) * schlag for s, d, _ in noten])
    laenge = int((ende.max() + ausklang) / RAHMEN)
    # Die Uhr: Welcher Augenblick der gesprochenen Zeile klingt wann?
    ziel, quelle = [0.0], []
    anlauf = min(vokale[0][0], int((beginn[0] - 0.02) / RAHMEN))
    quelle.append(vokale[0][0] - anlauf)
    ziel[0] = beginn[0] / RAHMEN - anlauf
    marken = []
    for i, (a, b) in enumerate(vokale):
        t0 = beginn[i] / RAHMEN
        lang = b - a
        if i + 1 < len(vokale):
            rest = vokale[i + 1][0] - b
            naechster = beginn[i + 1] / RAHMEN
            frei = naechster - ende[i] / RAHMEN
            platz = naechster - t0
            # Ein Atem zwischen zwei Zeilen darf bleiben, sonst sind die Konsonanten höchstens die halbe Note lang.
            mit = min(rest, 0.5 * platz + max(0, frei))
            t1 = naechster - mit
            if rest > mit and rest > 26:
                # Eine gesprochene Pause: nur ihre Ränder zählen.
                rand = mit / 2
                marken += [(t0, a)] + _vokal(t0, t1, a, b, lang) + [(t1 + rand, b + rand), (t1 + rand + 0.01, vokale[i + 1][0] - rand)]
                continue
        else:
            # Was nach dem letzten Vokal noch klingt („sing“), gehört in die Note hinein.
            stimme = b
            while stimme < len(k) - 1 and f0[stimme + 1] > 0 and k[stimme + 1] > k[b] - 22:
                stimme += 1
            t1 = ende[i] / RAHMEN - min(1.6 * (stimme - b), 0.42 * (ende[i] - beginn[i]) / RAHMEN)
            if stimme > b + 4:
                marken += [(t0, a)] + _vokal(t0, t1, a, b, lang) + [(ende[i] / RAHMEN, stimme)]
                continue
        marken += [(t0, a)] + _vokal(t0, t1, a, b, lang)
    marken.append((marken[-1][0] + min(len(k) - 1 - marken[-1][1], ausklang / RAHMEN * 0.8), min(len(k) - 1, marken[-1][1] + ausklang / RAHMEN * 0.8)))
    zz, qq = np.array([(ziel[0], quelle[0])] + marken).T
    ordnung = np.argsort(zz, kind='stable')
    t = np.arange(laenge)
    q = np.interp(t, zz[ordnung], qq[ordnung])
    # Ein gehaltener Vokal steht nie ganz still.
    q = np.clip(q + 0.8 * _glatt(zufall.standard_normal(laenge), 0.12) * 3, 0, len(k) - 1.001)
    i0 = q.astype(int)
    r = (q - i0)[:, None]
    neu_sp = np.exp((1 - r) * np.log(sp[i0] + 1e-16) + r * np.log(sp[i0 + 1] + 1e-16))
    neu_ap = (1 - r) * ap[i0] + r * ap[i0 + 1]
    stimmhaft = _glatt((f0 > 0).astype(float), 0.02)[i0] > 0.5
    # Tonhöhe: Die Stimme gleitet kurz vor dem Schlag hinüber und bebt, sobald sie Zeit hat.
    midi = np.zeros(laenge)
    for i, (s, d, m) in enumerate(noten):
        midi[t >= (beginn[i] - 0.03) / RAHMEN] = m
        for s2, m2 in boegen[i]:
            midi[t >= (vorlauf + s2 * schlag - 0.03) / RAHMEN] = m2
    midi[t < (beginn[0] - 0.03) / RAHMEN] = noten[0][2] - 1.2
    midi = _glatt(midi, 2 * weich)
    beben, sek = np.zeros(laenge), t * RAHMEN
    for i, (s, d, m) in enumerate(noten):
        dauer = ende[i] - beginn[i]
        if dauer < 0.3:
            continue
        in_note = (sek >= beginn[i]) & (sek < ende[i] + 0.05)
        u = sek[in_note] - beginn[i]
        beben[in_note] = np.clip((u - 0.18) / 0.3, 0, 1) * np.clip((dauer + 0.05 - u) / 0.1, 0, 1) * np.sin(2 * np.pi * ((5.1 + 0.25 * zufall.standard_normal()) * u + 0.12 * u * u))
    midi += zittern * beben + 0.05 * _glatt(zufall.standard_normal(laenge), 0.09) * 3
    neu_f0 = np.where(stimmhaft, 440 * 2 ** ((midi - 69) / 12), 0)
    # Lautheit: jede Silbe gleich kräftig, die langen schwellen leicht an, das Ende verklingt.
    huelle = np.zeros(laenge)
    kern = np.array([k[a:b + 1].max() for a, b in vokale])
    mitte = np.median(kern)
    huelle += np.interp(sek, beginn + 0.06, np.clip(mitte - kern, -5, 7))
    huelle += 1.2 * np.clip(beben, -1, 1) * 0.5
    for i in range(len(noten)):
        dauer = ende[i] - beginn[i]
        if dauer > 0.6:
            in_note = (sek >= beginn[i]) & (sek < ende[i])
            u = (sek[in_note] - beginn[i]) / dauer
            huelle[in_note] += 1.8 * np.sin(np.pi * u) - 1.5 * u * u
    huelle -= 60 * np.clip((sek - ende[-1]) / 0.35, 0, 2) ** 1.5
    neu_sp *= 10 ** (huelle[:, None] / 10)
    if farbe != 1:
        f = np.arange(sp.shape[1])
        neu_sp = np.stack([np.interp(f / farbe, f, z) for z in neu_sp])
    if hauch:
        f = np.linspace(0, 1, sp.shape[1])
        neu_ap = np.clip(neu_ap + hauch * np.clip(f * 2.5, 0, 1), 1e-6, 1 - 1e-6)
    aus = w.synthesize(neu_f0, np.ascontiguousarray(neu_sp), np.ascontiguousarray(neu_ap), RATE, 1000 * RAHMEN)
    aus *= 0.12 / (np.sqrt(np.mean(aus[np.abs(aus) > 0.05 * np.abs(aus).max()] ** 2)) + 1e-9)
    if bericht:
        return aus, dict(treffer=treffer, wert=wert, vokale=[(round(a * RAHMEN, 3), round(b * RAHMEN, 3)) for a, b in vokale], worte=worte, beginn=beginn, midi=midi, f0=neu_f0)
    return aus


def _vokal(t0, t1, a, b, lang):
    """Der Vokal: anfangs und am Ende im eigenen Tempo, dazwischen gehalten."""
    platz = t1 - t0
    if platz <= lang * 1.1:
        return [(t1, b)]
    vorn, hinten = 0.32 * lang, 0.42 * lang
    return [(t0 + vorn, a + vorn), (t1 - hinten, b - hinten), (t1, b)]


def pruefe(aus, noten, tempo, silben, sprache='de', vorlauf=0.35):
    """Zweite Meinung: Trifft die Stimme die Töne, und versteht man die Wörter?"""
    import librosa
    import pyworld as w
    f0, t = w.harvest(np.ascontiguousarray(aus, dtype='f8'), RATE, f0_floor=55, f0_ceil=1100, frame_period=5)
    daneben = []
    for s, d, m, *bogen in noten:
        d = bogen[0][0][0] - s if bogen else d
        a, b = vorlauf + s * 60 / tempo + 0.08, vorlauf + (s + d) * 60 / tempo - 0.06
        v = f0[(t > a) & (t < b) & (f0 > 0)]
        daneben.append(round(float(np.median(69 + 12 * np.log2(v / 440)) - m), 2) if len(v) else None)
    seg, _ = _ohr().transcribe(librosa.resample(aus.astype('f4'), orig_sr=RATE, target_sr=16000), language=sprache, beam_size=5)
    text = ' '.join(s.text.strip() for s in seg)
    glatt = lambda s: re.sub(r'[^\w ]', '', s.lower().replace('-', '').replace('’', '').replace("'", ''))
    return daneben, text, round(difflib.SequenceMatcher(None, glatt(silben), glatt(text), autojunk=False).ratio(), 3)
