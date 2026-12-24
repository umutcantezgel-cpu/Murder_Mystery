"""Die Folgen des Nachtradios, fertig gemischt mit Kennmelodie, Musik, Anrufern und Geräuschen.

    python sendung.py texte   <arbeit> [--sprache=en]
    python stimme.py sprechen <arbeit> [--sprache=en]
    python stimme.py pruefen  <arbeit> [--sprache=en]
    python sendung.py mischen <arbeit> [--sprache=en] [folge…]
    python sendung.py text    <ziel.txt>

Das Drehbuch steht in nachtradio.txt, sein Aufbau am Anfang der Datei. `mischen`
schreibt assets/klang/stimme/nachtradio_<nr>/sendung.ogg (Englisch unter …/en/)
und nach assets/klang/stimme/nachtradio.json, wann jede Zeile beginnt. `text`
schreibt die Folgen ohne Sprecher und Geräusche, mit den Zeiten, zum Mitlesen.
"""
import json
import re
import subprocess
import sys
from pathlib import Path

import stimme

DREHBUCH = Path(__file__).parent / 'nachtradio.txt'
ZEITEN = Path(__file__).resolve().parents[3] / 'assets/klang/stimme/nachtradio.json'


def lade():
    """Die Folgen als Liste. `folge` enthält ('bild', musik, atmo), ('klang', name, dB, Pause), ('stille', Sekunden) und ('zeile', wer, {de, en})."""
    stimmen, folgen, teil = {}, [], None
    # Vor @stimmen erklärt die Datei sich selbst.
    for z in ('@stimmen' + DREHBUCH.read_text().split('\n@stimmen', 1)[1]).split('\n'):
        z = z.strip()
        if z.startswith('@'):
            teil = z.split()[0]
            if teil == '@folge':
                kopf = z.split()
                folgen.append({'nr': int(kopf[1]), 'folge': [], 'frage': [], **dict(k.split('=') for k in kopf[2:])})
        elif teil == '@stimmen' and z:
            wer, stimme_, lage, *art = z.split()
            stimmen[wer] = [stimme_, float(lage), *art]
        elif teil == '@folge' and z:
            f = folgen[-1]
            paar = lambda t: dict(zip(('de', 'en'), t.split(' | ')))
            if z.startswith('+frage'):
                f['loesung'] = int(z.split('=')[1])
            elif 'loesung' in f:
                f['frage'].append((z[0], paar(z[2:])))
            elif z[0] in '#*':
                f['titel' if z[0] == '#' else 'untertitel'] = paar(z[2:])
            elif z[0] == '^':
                f['folge'].append(('bild', *z.split()[1:]))
            elif z.startswith('~ stille'):
                f['folge'].append(('stille', float(z.split()[2])))
            elif z[0] == '~':
                _, name, *zahlen = z.split()
                f['folge'].append(('klang', name, float(zahlen[0]) if zahlen else 0.0, float(zahlen[1]) if zahlen[1:] else 0.0))
            elif z[0] == '=':
                f['folge'][-1][2]['en'] = z[2:]
            else:
                wer, text = z.split(': ', 1)
                f['folge'].append(('zeile', wer, {'de': text}))
    return stimmen, folgen


def gezeigt(text):
    """Was man liest: ohne das, was herausgeschnitten wird."""
    return re.sub(r'\s*\{.*?\}', '', text)


def kennung(f, i, stimmen):
    return f'zeile|{f["folge"][i][1]}|{i}|{json.dumps(stimmen[f["folge"][i][1]])}'


def texte(arbeit):
    stimmen, folgen = lade()
    alle = {f'kapitel/nachtradio_{f["nr"]:02}': {kennung(f, i, stimmen): re.sub('[{}]', '', z[2][stimme.KURZ]) for i, z in enumerate(f['folge']) if z[0] == 'zeile'} for f in folgen}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a: sum(len(t.split()) for t in x.values()) for a, x in alle.items()}, len(stimme.liste(arbeit)), 'Abschnitte')


def schnittstelle(x, davor):
    """Sekunde in [x], in der das erste Wort nach den [davor] ersten Wörtern beginnt."""
    import librosa
    from faster_whisper import WhisperModel

    ohr = WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=2)
    worte = [w for s in ohr.transcribe(librosa.resample(x.astype('f4'), orig_sr=stimme.RATE, target_sr=16000), language=stimme.KURZ, beam_size=1, word_timestamps=True, condition_on_previous_text=False)[0] for w in s.words]
    print('  Schnitt nach', [w.word for w in worte[max(0, davor - 3):davor]], 'vor', [w.word for w in worte[davor:davor + 2]])
    # Die Zeiten sind auf eine Zehntelsekunde ungenau: Geschnitten wird dort, wo es rundherum am leisesten ist.
    von = int((worte[davor - 1].end - 0.05) * stimme.RATE)
    fenster = x[von:int((max(worte[davor].start, worte[davor - 1].end) + 0.06) * stimme.RATE)]
    b = stimme.RATE // 100
    return (von + b * min(range(len(fenster) // b), key=lambda n: (fenster[n * b:(n + 1) * b] ** 2).sum()) + b / 2) / stimme.RATE


def rede(arbeit, fertig, f, i, stimmen):
    """Eine Zeile als Ton mit 48 kHz, mono."""
    import numpy as np
    import soundfile as sf

    text, stuecke = f['folge'][i][2][stimme.KURZ], []
    for s, wer, lage in stimme.teile(f'kapitel/nachtradio_{f["nr"]:02}', kennung(f, i, stimmen), re.sub('[{}]', '', text)):
        k = stimme.kennzahl(s, wer)
        e = fertig.get(k, {})
        if e.get('bester') is None or e['wert'] < 0.85:
            sys.exit(f'Folge {f["nr"]}, ohne Aufnahme: {s}')
        x, _ = sf.read(arbeit / 'roh' / f'{k}_{e["bester"]}.wav')
        if '{' in text and s.endswith(weg := re.search(r'\{(.*)\}', text)[1]):
            x = x[:int(schnittstelle(x, len(s[:-len(weg)].split())) * stimme.RATE)]
        if stuecke:
            stuecke.append(np.zeros(int(0.4 * stimme.RATE)))
        stuecke.append(stimme.klangbild(x, lage))
    roh = np.concatenate(stuecke).astype('f4').tobytes()
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-f', 'f32le', '-ar', str(stimme.RATE), '-ac', '1', '-i', '-', '-ar', '48000', '-f', 'f32le', '-'], input=roh, capture_output=True, check=True).stdout, 'f4').astype('f8')


def mischen(arbeit, *nur):
    import numpy as np
    from hoerspiel import KLANG, RATE, db, lies, schleife, weich

    stimmen, folgen = lade()
    fertig = stimme.stand(arbeit)
    alle = json.loads(ZEITEN.read_text()) if ZEITEN.exists() else {}
    klang = lambda name: lies(next(p for o in ('musik', '.', 'nacht', 'stimme/schauplatz') if (p := KLANG / o / f'{name}.ogg').exists()))
    for f in folgen:
        if nur and str(f['nr']) not in nur:
            continue
        zeit, zuvor, reden, klaenge, bilder, still, zeiten, schnitte = 0.3, None, [], [], [], [], [], []
        for i, (art, *z) in enumerate(f['folge']):
            if art == 'zeile':
                x = rede(arbeit, fertig, f, i, stimmen)
                if zuvor:
                    zeit += 0.45 if zuvor == z[0] else 0.35
                zeiten.append(round(zeit, 1))
                reden.append((zeit, x))
                zeit += len(x) / RATE
                zuvor = z[0]
                if '{' in z[1][stimme.KURZ]:
                    schnitte.append(zeit)
            elif art == 'bild':
                # Die neue Musik darf einen Moment allein stehen.
                bilder.append((zeit, *z))
                zeit, zuvor = zeit + 2.6, None
            elif art == 'stille':
                still.append((zeit + 0.2, zeit + z[0] - 0.2))
                zeit, zuvor = zeit + z[0], None
            elif z[0].startswith('stich_'):
                x = klang(z[0])
                zeit += 0.8 if reden else 0
                klaenge.append((zeit, x * db(-3 + z[1])))
                zeit, zuvor = zeit + len(x) / RATE * (0.72 if not reden else 1), None
            else:
                # Ein Klick mitten im Satz sitzt genau auf dem Schnitt.
                schnitt = z[2] <= 0.1
                zeit += 0 if schnitt else 0.25
                klaenge.append((zeit, klang(z[0]) * db(-6 + z[1])))
                zeit, zuvor = zeit + max(z[2], 0.12), None
        laenge = int((zeit + 1.5) * RATE)
        ton, spricht, ruhe = np.zeros((laenge, 2)), np.zeros(laenge), np.zeros(laenge)
        for t, x in reden:
            a = int(t * RATE)
            ton[a:a + len(x)] += x[:, None] * db(1.5)
            spricht[a:a + len(x)] = 1
        for t, x in klaenge:
            a = int(t * RATE)
            x = x[:laenge - a]
            ton[a:a + len(x)] += x
        # Die Uhr im Studio, ganz leise: Man hört sie nur, wenn niemand spricht. Wo geschnitten wurde, stolpert sie.
        takt, schlag = 0.5, 0
        while takt < zeit - 1:
            x = klang(f'ticken{1 + schlag % 2}')[:laenge - int(takt * RATE)] * db(-31)
            ton[int(takt * RATE):int(takt * RATE) + len(x)] += x
            sprung = 0.43 if any(takt <= c < takt + 1 for c in schnitte) else 0
            takt, schlag = takt + 1 - sprung, schlag + 1
        for a, b in still:
            ruhe[int(a * RATE):int(b * RATE)] = 1
        frei = 1 - 0.995 * weich(ruhe, 0.5)
        decke = db(-4 - 13 * weich(spricht, 1.1)) * frei
        luft = db(-6 - 7 * weich(spricht, 1.1)) * frei
        ende = zeit - 1.2
        for n, (t, musik, atmo) in enumerate(bilder):
            bis = bilder[n + 1][0] if bilder[n + 1:] else ende
            uhr = np.arange(laenge) / RATE
            huelle = np.clip((uhr - t + 0.4) / 1.4, 0, 1) * np.clip((bis + 1.2 - uhr) / 2.0, 0, 1)
            a, b = max(0, int((t - 0.4) * RATE)), min(laenge, int((bis + 1.2) * RATE))
            ton[a:b] += schleife(klang(f'musik_{musik}'), b - a) * (decke * huelle)[a:b, None]
            ton[a:b] += schleife(klang(f'atmo_{atmo}'), b - a) * (luft * huelle)[a:b, None]
        ordner = ZEITEN.parent / ('' if stimme.KURZ == 'de' else stimme.KURZ) / f'nachtradio_{f["nr"]:02}'
        ordner.mkdir(parents=True, exist_ok=True)
        roh = ['ffmpeg', '-hide_banner', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '2', '-i', '-']
        daten = ton.astype('f4').tobytes()
        # Zweimal: erst messen, dann gleichmäßig anheben. In einem Durchgang würde die Stille lauter.
        maß = json.loads(re.search(r'\{[^{}]*\}\s*$', subprocess.run([*roh, '-af', 'loudnorm=I=-17:TP=-1.5:LRA=14:print_format=json', '-f', 'null', '-'], input=daten, capture_output=True, check=True).stderr.decode())[0])
        filter_ = f'loudnorm=I=-17:TP=-1.5:LRA=14:linear=true:measured_I={maß["input_i"]}:measured_TP={maß["input_tp"]}:measured_LRA={maß["input_lra"]}:measured_thresh={maß["input_thresh"]}:offset={maß["target_offset"]}'
        subprocess.run([*roh[:1], '-v', 'error', *roh[2:], '-af', filter_, '-ar', '48000', '-map_metadata', '-1', '-c:a', 'libopus', '-b:a', '48k', ordner / 'sendung.ogg'], input=daten, check=True)
        alle.setdefault(f'{f["nr"]:02}', {})[stimme.KURZ] = {'dauer': round(laenge / RATE, 1), 'zeiten': zeiten}
        print(ordner.relative_to(ZEITEN.parent), f'{laenge / RATE:.0f} s', f'{(ordner / "sendung.ogg").stat().st_size / 1e6:.2f} MB', len(zeiten), 'Zeilen', flush=True)
        ZEITEN.write_text('{\n' + ',\n'.join(f'{json.dumps(n)}:{json.dumps(x, separators=(",", ":"))}' for n, x in sorted(alle.items())) + '\n}\n')


def text(ziel):
    """Zum Mitlesen: je Zeile Deutsch und darunter Englisch, davor die Anfangszeiten."""
    zeiten = json.loads(ZEITEN.read_text()) if ZEITEN.exists() else {}
    aus = []
    for f in lade()[1]:
        beide = lambda zeichen, t: [f'{zeichen} {t["de"]}', f'= {t["en"]}']
        aus += [f'@folge {f["nr"]} nach={f["nach"]}', *beide('#', f['titel']), *beide('*', f['untertitel'])]
        z = zeiten.get(f'{f["nr"]:02}', {})
        aus += [f'$ zeiten{"" if s == "de" else "_" + s}: {json.dumps(z[s]["zeiten"])}' for s in ('de', 'en') if s in z]
        aus += [t for art, *x in f['folge'] if art == 'zeile' for t in (gezeigt(x[1]['de']), f'= {gezeigt(x[1]["en"])}')]
        aus += [f'+frage loesung={f["loesung"]}', *(t for zeichen, x in f['frage'] for t in beide(zeichen, x)), '']
    ziel.write_text('\n'.join(aus))
    print(ziel, len(aus), 'Zeilen')


if __name__ == '__main__':
    befehl, ziel, *rest = sys.argv[1:]
    for wort in [w for w in rest if w.startswith('--sprache=')]:
        rest.remove(wort)
        stimme.KURZ = wort.split('=')[1]
        stimme.STIMME, stimme.SPRACHE = stimme.SPRACHEN[stimme.KURZ]
    {'texte': texte, 'mischen': mischen, 'text': text}[befehl](Path(ziel), *rest)
