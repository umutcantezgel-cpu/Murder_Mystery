#!/usr/bin/env python3
"""Übersetzungstafeln der Inhalte unter content/sprachen/<sprache>/.

Eine Tafel ordnet jedem deutschen Text einer Akte seine Übersetzung zu. Ändert sich der deutsche Text,
passt die Zeile nicht mehr, und das Spiel zeigt dort wieder Deutsch, bis die Tafel nachzieht.

  python3 tool/sprache.py offen en ravensmoor      Texte ohne Übersetzung, nummeriert
  python3 tool/sprache.py eintragen en ravensmoor liste.txt zeilen.txt
      liste.txt: Ausgabe von offen; zeilen.txt: „Nummer|Übersetzung“ je Zeile
  python3 tool/sprache.py pruefen                  alle Tafeln prüfen (Lücken, veraltete Zeilen, Platzhalter)

Der Name „gemeinsam“ steht für die Texte aller Akten: Oberfläche, Verzeichnis der Akten, Klassenkarten.
„tagesfall“ ist der Fall des Tages, „klassik_ravensmoor“ und so weiter sind die klassischen Fälle aus content/scenarios,
„kammer_schlosskeller“ ist das Kammerspiel zum Ausdrucken aus content/kammerspiel.
"""
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
FELDER = json.loads((WURZEL / 'content/sprachen/felder.json').read_text(encoding='utf-8'))


# Bildaufträge und Quellenverzeichnis: kein Text für Spielende.
OHNE_TEXT = {'bild.json', 'bildprompts.json', 'quellabgleich.json'}


def dateien(akte):
    """Inhaltsdateien, deren Texte in der Tafel von [akte] stehen."""
    if akte == 'gemeinsam':
        return [WURZEL / 'content/party/akten.json', WURZEL / 'content/karten/mordakte.json',
                *sorted((WURZEL / 'content/party/basis-ui').rglob('*.json'))]
    if akte == 'tagesfall':
        return [WURZEL / 'content/tagesfall/faelle.json']
    if akte == 'geschichte':
        return [*sorted((WURZEL / 'content/geschichte').glob('*.json')),
                *(d for d in sorted((WURZEL / 'content/ermittlung/orte').rglob('*.json')) if d.name in ('raeume.json', 'figuren.json'))]
    if akte.startswith('klassik_'):
        return [WURZEL / f'content/scenarios/{akte.removeprefix("klassik_")}.json']
    if akte.startswith('kammer_'):
        return [d for d in sorted((WURZEL / f'content/kammerspiel/{akte.removeprefix("kammer_")}').rglob('*.json')) if d.name != 'textregeln.json']
    ordner = [f'content/party/{akte}', f'content/party/zusatz/{akte}', f'content/welt/{akte}', f'content/erzaehlung/{akte}']
    liste = [d for o in ordner for d in sorted((WURZEL / o).rglob('*.json')) if '_autor' not in d.parts and d.name not in OHNE_TEXT]
    liste.append(WURZEL / f'content/karten/{akte}.json')
    haende = WURZEL / f'content/handgriffe/{akte}.json'
    return liste + ([haende] if haende.exists() else [])


def texte(akte):
    """Alle übersetzbaren Texte in der Reihenfolge ihres Auftretens: Text → erste Fundstelle."""
    gefunden = {}
    for datei in dateien(akte):
        pfad = datei.relative_to(WURZEL).as_posix()
        gesperrt = {f for o, fs in FELDER['ausnahmen'].items() if pfad.startswith(o) for f in fs}
        erlaubt = set(FELDER['felder']) - gesperrt
        # Im Kammerspiel und in der großen Geschichte trägt jedes Feld Text, außer es steht eine Kennung darin.
        alle = pfad.startswith(('content/kammerspiel/', 'content/geschichte/'))

        def gehe(knoten, feld, stelle):
            if isinstance(knoten, str):
                # Kein Text: Kennungen aus Kleinbuchstaben (figur, ort), Farben und Verweise wie „raeume.json#…“.
                # Im Kammerspiel sehen nur drei Beschriftungen wie eine Kennung aus.
                if ((alle or feld in erlaubt) and re.search(r'[^\W\d_]', knoten) and ((alle and knoten in ('alle', 'vorher', 'danach')) or not re.fullmatch(r'[a-z0-9_]+|#[0-9a-fA-F]+|\S+\.json#\S+', knoten))
                        and not (alle and re.fullmatch(r'z\d+|I-\d\.\d+|R-\d+|[A-Z]{1,2}\d+|U4YRK|[a-z]+([A-Z][a-z]+)+|\S+\.json|[a-z]+/\d+|[A-G][#b]?\d(:\d)?', knoten))):
                    gefunden.setdefault(knoten, f'{pfad}#{stelle}')
            elif isinstance(knoten, dict):
                kennung = knoten.get('id') or knoten.get('rolle') or stelle
                for k, v in knoten.items():
                    gehe(v, k, f'{kennung}.{k}')
            elif isinstance(knoten, list):
                for v in knoten:
                    gehe(v, feld, stelle)

        gehe(json.loads(datei.read_text(encoding='utf-8')), '', '')
    return gefunden


def tafel_pfad(sprache, akte):
    return WURZEL / f'content/sprachen/{sprache}/{akte}.json'


def tafel(sprache, akte):
    p = tafel_pfad(sprache, akte)
    return json.loads(p.read_text(encoding='utf-8'))['texte'] if p.exists() else {}


def bekannt(sprache, akte):
    return {**(tafel(sprache, 'gemeinsam') if akte != 'gemeinsam' else {}), **tafel(sprache, akte)}


def offen(sprache, akte):
    da = bekannt(sprache, akte)
    return [(t, s) for t, s in texte(akte).items() if t not in da]


def schreibe(sprache, akte, zeilen):
    p = tafel_pfad(sprache, akte)
    p.parent.mkdir(parents=True, exist_ok=True)
    ordnung = [t for t in texte(akte) if t in zeilen]
    p.write_text(json.dumps({'format': 'sprachtafel/1', 'sprache': sprache, 'akte': akte, 'texte': {t: zeilen[t] for t in ordnung}},
                            ensure_ascii=False, indent=1) + '\n', encoding='utf-8')


# Von „{wenn:marek|Text|sonst}“ zählt nur der Kopf, der Text dahinter wird übersetzt.
PLATZHALTER = re.compile(r'\{detektiv:|\{[^{}|]*|\}|@\w+')
EIGENNAMEN = re.compile('|'.join(map(re.escape, FELDER['eigennamen'])))


def ohne_feld():
    """Sätze in Dateien, die das Spiel anzeigt, deren Feld felder.json nicht kennt: Sie blieben still deutsch."""
    # Nur für Regeln und Werkzeuge: Art und Zustand der Türen, Notizen.
    kennt = set(FELDER['felder']) | {'hinweis', 'art', 'zustand'}
    dateien = [*(WURZEL / 'content/welt').glob('*/*.json'), *(WURZEL / 'content/party').glob('*/erzaehlerakte.json'), *(WURZEL / 'content/party/zusatz').glob('*/*.json')]
    gefunden = {}

    def gehe(knoten, feld, datei):
        if isinstance(knoten, str):
            if feld not in kennt and ' ' in knoten and re.search('[a-zäöüß]{3}', knoten):
                gefunden.setdefault((datei, feld), knoten)
        elif isinstance(knoten, dict):
            for k, v in knoten.items():
                gehe(v, k, datei)
        elif isinstance(knoten, list):
            for v in knoten:
                gehe(v, feld, datei)

    for d in sorted(dateien):
        gehe(json.loads(d.read_text(encoding='utf-8')), '', d.relative_to(WURZEL).as_posix())
    return [f'{d}: Feld „{f}“ fehlt in felder.json: {t[:60]}' for (d, f), t in gefunden.items()]


def pruefe():
    fremd = ohne_feld()
    for m in fremd:
        print(m)
    befunde = len(fremd)
    for p in sorted((WURZEL / 'content/sprachen').glob('*/*.json')):
        sprache, akte = p.parent.name, p.stem
        if akte.startswith('ermittlung_'):
            continue  # entsteht aus dem Drehbuch und wird dort geprüft (tool/ermittlung/bauen.py)
        quelle, da = texte(akte), tafel(sprache, akte)
        luecken = offen(sprache, akte)
        meldungen = [f'fehlt: {s}: {t[:60]}' for t, s in luecken] + [f'veraltet: {t[:60]}' for t in da if t not in quelle]
        for t, u in da.items():
            if sorted(PLATZHALTER.findall(t)) != sorted(PLATZHALTER.findall(u)):
                meldungen.append(f'Platzhalter: {quelle.get(t)}: {t[:50]} → {u[:50]}')
            if re.search('[äöüßÄÖÜ„]', EIGENNAMEN.sub('', u)) or not u.strip():
                meldungen.append(f'Zeichen: {quelle.get(t)}: {u[:60]}')
        print(f'{sprache}/{akte}: {len(da)} von {len(quelle)} Texten, {len(meldungen)} Befunde')
        for m in meldungen[:40]:
            print('  ' + m)
        befunde += len(meldungen)
        if akte not in FELDER['tafeln'].get(sprache, []):
            print(f'  felder.json nennt die Tafel nicht unter tafeln.{sprache}')
            befunde += 1
    return befunde


def main():
    befehl = sys.argv[1] if len(sys.argv) > 1 else ''
    if befehl == 'offen':
        for i, (t, s) in enumerate(offen(sys.argv[2], sys.argv[3])):
            print(f'{i}|{t}'.replace('\n', '\\n') + (f'   ‹{s.split("/", 2)[-1]}›' if '--stellen' in sys.argv else ''))
    elif befehl == 'eintragen':
        sprache, akte, liste_datei, datei = sys.argv[2:6]
        liste = dict(z.split('|', 1) for z in Path(liste_datei).read_text(encoding='utf-8').splitlines() if '|' in z)
        zeilen = dict(tafel(sprache, akte))
        for z in Path(datei).read_text(encoding='utf-8').splitlines():
            if not z.strip():
                continue
            nr, _, text = z.partition('|')
            zeilen[liste[nr.strip()].replace('\\n', '\n')] = text.replace('\\n', '\n')
        schreibe(sprache, akte, zeilen)
        print(f'{sprache}/{akte}: {len(zeilen)} Texte, offen {len(offen(sprache, akte))}')
    elif befehl == 'pruefen':
        sys.exit(1 if pruefe() else 0)
    else:
        print(__doc__)


if __name__ == '__main__':
    main()
