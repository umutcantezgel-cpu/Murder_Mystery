"""Vorgelesene Szenen als Hörspiel: sucht in den Aufnahmen die Stellen, an denen ein Geräusch fällt.

Was wo erklingt, steht in einsaetze.json: je Akte und Baustein ein Stück des
Textes auf Deutsch und Englisch, das Geräusch und wie lange der Erzähler dafür
schweigt (`halt`, Millisekunden). Eine Spracherkennung findet das letzte Wort
in der fertigen Aufnahme, das Geräusch fällt in die Pause dahinter. Ergebnis:
assets/klang/stimme/einsaetze.json mit der Prüfsumme des Textes; ist sie
veraltet, liest die App ohne Geräusche weiter.

Aufruf: python einsaetze.py <Repo> [Akte …] [--alle]    (braucht faster-whisper und ffmpeg)
Schon gemessene Aufnahmen lässt es aus, `--alle` misst sie neu (nötig, wenn sich nur `laut` oder `halt` ändert).
"""
import difflib
import json
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HIER = Path(__file__).parent


def glatt(t):
    return re.sub(r'[^a-zäöü0-9]', '', t.lower().replace('ß', 'ss'))


def hoere(datei):
    import numpy as np
    roh = subprocess.run(['ffmpeg', '-v', 'error', '-i', datei, '-ar', '16000', '-ac', '1', '-f', 'f32le', '-'], capture_output=True, check=True, stdin=subprocess.DEVNULL).stdout
    return np.frombuffer(roh, 'f4')


def stelle(worte, stueck):
    """Ende des Wortes, mit dem [stueck] endet, und wie gut es passt."""
    ziel, zahl, best = glatt(stueck), len(stueck.split()), (0, 0.0)
    for i in range(len(worte)):
        for n in range(max(1, zahl - 2), zahl + 3):
            teil = worte[i:i + n]
            if len(teil) == n:
                g = difflib.SequenceMatcher(None, ziel, glatt(''.join(w.word for w in teil)), autojunk=False).ratio()
                best = max(best, (g, teil[-1].end))
    return best


def pause(ton, t):
    """Kurz nach dem Anfang der längsten Pause rund um [t]; ohne Pause die leiseste Stelle hinter dem Wort.
    Die kurzen Lücken vor einem k, p oder t mitten im Wort zählen so nicht. Dazu, ob es
    eine Pause ist: Nur dort darf der Erzähler für das Geräusch innehalten."""
    import numpy as np
    pegel = np.sqrt(np.mean(ton[:len(ton) // 160 * 160].reshape(-1, 160) ** 2, 1))
    still = pegel < 0.09 * np.percentile(pegel, 98)
    a, b = max(0, int((t - 0.12) * 100)), min(len(pegel), int((t + 0.55) * 100))
    luecken, i = [], a
    while i < b:
        if still[i]:
            k = i
            while k < len(still) and still[k]:
                k += 1
            luecken.append((min(k - i, 30), i, k))
            i = k
        i += 1
    if luecken and (beste := max(luecken, key=lambda x: (x[0], -x[1])))[0] >= 5:
        return (beste[1] + min(5, beste[0] // 2)) / 100, True
    c = max(a, int((t - 0.03) * 100))
    return (c + int(pegel[c:c + 25].argmin())) / 100, False


def main(repo, *nur, neu=False):
    from faster_whisper import WhisperModel
    ordner = repo / 'assets/klang/stimme'
    plan, index = json.loads((HIER / 'einsaetze.json').read_text()), json.loads((ordner / 'index.json').read_text())
    ziel = ordner / 'einsaetze.json'
    alle = json.loads(ziel.read_text()) if ziel.exists() else {}
    ohr = WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=1, num_workers=4)

    def sichern():
        ziel.write_text(json.dumps(alle, ensure_ascii=False, sort_keys=True, separators=(',', ':')) + '\n')

    def eine(auftrag):
        akte, kennung, sprache, stellen = auftrag
        platz = akte if sprache == 'de' else f'{sprache}/{akte}'
        ton = hoere(ordner / platz / f'{re.sub("[.@]", "-", kennung)}.ogg')
        worte = [w for s in ohr.transcribe(ton, language=sprache, beam_size=1, word_timestamps=True, condition_on_previous_text=False)[0] for w in s.words]
        folge = []
        for e in stellen:
            g, t = stelle(worte, e[sprache])
            ab, still = pause(ton, t)
            print(f'{platz:20s} {kennung:38s} {e["klang"]:18s} {g:.2f} {t:6.2f} → {ab:6.2f} s', ('' if g > 0.75 else '  UNSICHER') + ('' if still else '  ohne Pause, leiser unter der Stimme'), flush=True)
            laut, halt = e.get('laut', 1), e.get('halt', 0)
            folge.append([round(ab * 1000), e['klang'], laut if still else round(laut * 0.6, 2), halt if still else 0, e.get('mal', 1)])
        return platz, kennung, {'p': index[platz][kennung], 'e': sorted(folge)}

    auftraege = []
    for akte, texte in plan.items():
        for sprache in ('de', 'en') if not nur or akte in nur else ():
            platz = akte if sprache == 'de' else f'{sprache}/{akte}'
            for muster, stellen in texte.items():
                # `…@*` steht für denselben Text mit jeder Figur.
                for kennung in [k for k in index.get(platz, {}) if k.startswith(muster[:-1])] if muster.endswith('@*') else [muster]:
                    if kennung not in index.get(platz, {}):
                        continue
                    alt = alle.get(platz, {}).get(kennung)
                    # Schon gemessen, und Aufnahme und Geräusche sind noch dieselben.
                    if not neu and alt and alt['p'] == index[platz][kennung] and sorted(e[1] for e in alt['e']) == sorted(e['klang'] for e in stellen):
                        continue
                    auftraege.append((akte, kennung, sprache, stellen))
    with ThreadPoolExecutor(4) as werkbank:
        for n, (platz, kennung, e) in enumerate(werkbank.map(eine, auftraege)):
            alle.setdefault(platz, {})[kennung] = e
            # Zwischendurch sichern: Der Durchgang dauert über alle Akten eine halbe Stunde.
            if n % 25 == 24:
                sichern()
    sichern()
    print(len(auftraege), 'Aufnahmen,', ziel.stat().st_size, 'Bytes')


if __name__ == '__main__':
    main(Path(sys.argv[1]), *(a for a in sys.argv[2:] if a != '--alle'), neu='--alle' in sys.argv)
