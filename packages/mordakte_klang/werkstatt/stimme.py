"""Erzählerstimme backen: aus den Erzähltexten der Akten werden Aufnahmen.

    pip install pocket-tts==4.0.1 "tokenizers<0.22" faster-whisper==1.2.1 num2words librosa soundfile
    python stimme.py texte    <repo> <arbeit>      Texte sammeln, in Abschnitte teilen
    python stimme.py sprechen <arbeit> [i/n]       Abschnitte sprechen (n Prozesse teilen sich die Arbeit)
    python stimme.py pruefen  <arbeit> [i/n]       zurückschreiben lassen und mit dem Text vergleichen
    python stimme.py packen   <repo> <arbeit>      zusammensetzen, pegeln, nach assets/klang/stimme (nur Neues, mit --neu alles)
    python stimme.py kapitel  <repo> <arbeit> [kennung…]   statt `texte`: die Zeilen der Ermittlungskapitel (content/ermittlung)
    python stimme.py wachen   <repo> <arbeit> [haus…]      ebenso: was die Wachen der Nachteinsätze sagen
    python stimme.py baender  <repo> <arbeit>      statt `packen`: je Kapitel ein Band nach assets/klang/stimme/<kapitel>

`sprechen` und `pruefen` wechseln sich ab, bis `pruefen` nichts mehr verwirft:
Verworfene Abschnitte spricht der nächste Lauf mit neuer Saat. Fertige
Abschnitte bleiben liegen, solange ihr Text gleich ist.

Mit `--sprache=en` am Ende liest die Werkstatt die Übersetzungen aus
content/sprachen/en/ und packt nach assets/klang/stimme/en/. Jede Sprache
braucht ein eigenes Arbeitsverzeichnis.

Die Aussagen der Figuren im Solo-Spiel (texte/gespraeche-*.json) sprechen die
Stimmen aus besetzung.json: je Rolle eine Stimme und Halbtöne dazu. In den
Gesprächen auf der Karte (content/erzaehlung) liest der Erzähler, was zwischen
den Anführungszeichen steht, und die Figur spricht, was darin steht.

Stimmen und Lizenzen stehen in ../HERKUNFT.md.
"""
import difflib
import functools
import hashlib
import itertools
import json
import os
import re
import subprocess
import sys
from pathlib import Path

from reden import ZITAT, leute, sprecher

RATE = 24000

# Je Sprache: Stimme und Sprachmodell. Überall erzählt dieselbe gespendete Stimme.
SPRACHEN = {'de': ('javert', 'german'), 'en': ('javert', 'english')}
KURZ = 'de'
STIMME, SPRACHE = SPRACHEN[KURZ]
BESETZUNG = json.loads((Path(__file__).parent / 'besetzung.json').read_text())

# Wer in den Befragungen in der Ich-Form antwortet, spricht selbst. Beobachtungen stehen in der dritten Person, die liest der Erzähler.
BEFRAGT = {'schlosskeller': ('ahmet', 'fatma', 'olli', 'can')}

# Nachspiele, die eine Figur schreibt: Der Erzähler nennt die Überschrift, dann liest sie selbst (Akte → Täter-Pfad → Stimme).
SCHREIBT = {
    'abendfrieden': {'gisela': 'swantje', 'jutta': 'swantje', 'ruediger': 'tarek'},
    'blue_palm': {'viv': 'marcy', 'sol': 'toby'},
    'nachtexpress': {'singer': 'conductor'},
    'ravensmoor': {'witwe': 'zofe', 'neffe': 'neffe'},
    'sendeschluss': {'voss': 'hedda', 'thea': 'marlies'},
    'siegel': {'konrad': 'pip', 'idris': 'yusuf', 'adelheid': 'adelheid'},
    'zartbitter': {'valentin': 'finchen', 'rosalie': 'florentin', 'kaspar': 'balduin', 'eugenie': 'philippa'},
    'maskenball': {'tazio': 'bettina', 'fiammetta': 'oreste', 'nico': 'eusebio', 'ginevra': 'aurora'},
}

# Aus „Dein Moment“ liest der Erzähler nur diese Texte, und die Rollen der App rufen dazwischen (`bot`). Der Rest steht auf Karten oder verdeckt auf einem Gerät.
EINFLUSS = (r'einfluss\.(wieder|fluestern\.still|(folgen\.start|auspacken|ablenken|ereignis|morgen|tischbonus)\.\w+|(leiste|epilog|bot)\.[\w.]+'
            r'|geruecht\.\w+|preis\.(stern|spuernase|schlossgeist|treue_seele))')

# Das Kammerspiel auf Papier: Was der Erzähler aus seinem Heft vorliest, spricht auf Wunsch die App (Klangpult, lib/klang/klangpult.dart).
def kammertexte(heft):
    v, tippen, klage = heft['vorstellung'], heft['tippRunde'], heft['anklage']
    t = {'ablauf': heft['soLaeuftDerAbend'], 'vorgeschichte': heft['vorgeschichte'], 'vorstellung.start': v['start'], 'vorstellung.schluss': v['abschluss'],
         'tatmoment': heft['tatMoment'], 'auftrag.m': heft['auftrag'], 'auftrag.w': heft['auftrag'], 'tipp': tippen['vorlesen'], 'anklage': klage['vorlesen']}
    t |= {f'lageplan.{i}': x['text'] for i, x in enumerate(heft['lageplanFuehrung']) if x['art'] == 'vorlesen'}
    t |= {f"runde.{r['nr']}.{teil}": r[teil] for r in heft['runden'] for teil in ('start', 'schluss') if r[teil]}
    return {f'kammer.{k}': x for k, x in t.items()}


# „Fall des Tages“: ein Absatz mit der Frage, drei Leute (der Erzähler stellt sie vor, dann sprechen sie selbst), Hinweis und Auflösung.
# So setzt auch lib/klang/tagesfall_stimme.dart die Texte zusammen.
def tagesfaelle(faelle, neu):
    t = {}
    for f in faelle:
        t[f['id']] = [f"{neu(f['titel'])}.", neu(f['text']), neu(f['frage'])]
        t |= {f"{f['id']}.{i}": f"{neu(p['name'])}: {neu(p['beschreibung'])}. {neu(p['behauptung'])}" for i, p in enumerate(f['personen'])}
        t |= {f"{f['id']}.tipp": neu(f['tipp']), f"{f['id']}.loesung": neu(f['erklaerung'])}
    return t


# Wer die Einladung zum Abend spricht (einladung.py); sonst der Erzähler.
LAEDT = {a: x['spricht'] for a, x in json.loads((Path(__file__).parent / 'einladungen.json').read_text()).items() if 'spricht' in x}


# Der Tat-Moment ist ein kleines Hörspiel: Wer die Sätze in Anführungszeichen ruft, der Reihe nach (Stimme, Halbtöne) …
SCHNEIDER = ('paul', -3)
RUFE = [SCHNEIDER, SCHNEIDER, SCHNEIDER, ('charles', 2), SCHNEIDER, SCHNEIDER, ('michael', 1), SCHNEIDER]
# … und welche Geräusche nach welchem Stück (Absatz, Stück) klingen: (Name, Verzögerung, Dezibel) und die Pause der Stimme in Sekunden.
GERAEUSCHE = {
    (1, 0): ([('knall', 0.05, 5)], 2.9),
    (3, 0): ([('scheppern', 0.1, 0)], 3.6),
    (4, 0): ([('licht', 0.0, -4)] + [('turmglocke', 0.5 + 2.1 * i, -9 - i) for i in range(12)], 1.6),
    (5, 0): ([('tuer1', 0.05, -2)], 0.8),
}


def tatmoment(text):
    folge, rufe = [], iter(RUFE)
    for a, absatz in enumerate(text.split('\n\n')):
        stuecke = [(s, next(rufe) if i % 2 else (STIMME, 0)) for i, t in enumerate(re.split(r'[„“]([^“”]*)[“”]', absatz)) if re.search(r'\w', t) for s in ([t.strip()] if i % 2 else abschnitte(t, 1))]
        for i, (s, wer) in enumerate(stuecke):
            folge.append((s if s[-1] in '.!?…' else s.rstrip(',;:') + '.', *wer))
            if (a, i) in GERAEUSCHE:
                folge.append((GERAEUSCHE[a, i], None, 0))
    return folge


# Wer am Drehknopf zu hören ist, steht im Kapitel nur mit Namen.
FUNKRUFER = {'geschichte_23': {'Herr Kubin, Hausmeister': 'kubin_telefon', 'Frau Rademacher, Kasse eins': 'ilse_telefon', 'Enzo, Seilbahn': 'enzo_telefon', 'Der Burgwart': 'burgwart_telefon', 'Räumdienst, Wagen zwei': 'stolze_funk'}}


# Ermittlungskapitel: Wer spricht, steht in jeder Zeile. Der Detektiv (`ich`) bleibt stumm, das ist, wer spielt.
def kapitelzeilen(k):
    """Alles, was in einem Kapitel gesprochen wird, in Spielfolge: (Stelle, Person oder '', Text)."""
    def zeilen(wo, v, wer=''):
        for z in [v] if isinstance(v, str) else v or ():
            yield (wo, wer, z) if isinstance(z, str) else (wo, z.get('wer') or '', z['text'])

    yield from zeilen('vorspann', k.get('vorspann'))
    for e in k.get('ereignisse', ()):
        yield from zeilen('ereignis', e.get('zeilen'))
        for o in (e.get('wahl') or {}).get('optionen', ()):
            yield from zeilen('wahl', o.get('zeilen'))
    for g in k.get('gespraeche', ()):
        yield from zeilen('gruss', g.get('gruss'))
        for t in g.get('themen', ()):
            yield from zeilen('thema', t.get('zeilen'))
        for r in g.get('reaktionen', ()):
            yield from zeilen('zeige', r.get('zeilen'))
        yield from zeilen('nichts', g.get('nichts'))
    for v in k.get('verhoere', ()):
        for r in v['runden']:
            yield from zeilen('verhoer', r.get('auftakt'))
            for b in r['behauptungen']:
                yield from zeilen('satz', b['text'], v['person'])
                yield from zeilen('verhoer', b.get('mehr'))
                yield from zeilen('verhoer', b.get('bruch'))
        for teil in ('falsch', 'abbruch', 'ende'):
            yield from zeilen('verhoer', v.get(teil))
    for x in k.get('stellen', ()):
        yield from zeilen('stelle', x.get('text'))
        for h in x.get('handgriffe', ()):
            yield from zeilen('griff', h.get('zeilen'))
    for r in k.get('raetsel', ()):
        # Belauschte Gespräche: jeder Satz einzeln, dazu die Szene, wenn man erwischt wird.
        yield from zeilen('gang', (r.get('gang') or {}).get('saetze'))
        yield from zeilen('gang', r.get('entdeckt'))
        # Handgriffe zum Hören: ein Tonband mit Schnipseln, ein Anruf und die Stimmen zum Vergleich.
        h = r.get('szene') or {}
        if h.get('handgriff') == 'kuerzen':
            # Was nach dem Streichen übrig bleibt, wird vorgelesen.
            yield from zeilen('band', [x['kurz'] for x in h['saetze']])
        elif h.get('handgriff') not in ('fragestreifen', 'nachtragen', 'doppelsinn'):
            yield from zeilen('band', h.get('saetze'))
        yield from zeilen('band', h.get('schnipsel'))
        yield from zeilen('anruf', [h['anruf']] if h.get('anruf') else ())
        yield from zeilen('probe', [{'wer': x['id'], 'text': x['text']} for x in h.get('personen', ()) if h.get('anruf')])
        yield from zeilen('funkruf', [x | {'wer': x.get('wer') or FUNKRUFER.get(h.get('kapitel'), {}).get(x.get('name'), '')} for x in h.get('sender', ()) if x.get('text')])
        yield from zeilen('wand', h.get('gespraech'))
        # Karten, die selbst reden, wenn man sie antippt (`stimme` nennt das Kapitel, aus dem sie es haben).
        yield from zeilen('karte', r.get('links') if r.get('stimme') else ())
        yield from zeilen('raetsel', r.get('geloest'))
    for x in k.get('schluesse', ()):
        yield from zeilen('schluss', x.get('zeilen'))
    yield from zeilen('abspann', k.get('abspann'))


# So fängt an, was beim Befragen erzählt und nicht gesagt wird. Steht eine Anführung darin, ist es auch erzählt.
ERZAEHLT = re.compile(r'„|(Er|Hedda|Marlies|Du) (?!sagst ja)|Sie (nickt|zuckt|zählt|macht|sieht|reibt|legt|steht auf|greift) |Ihr geht |Im zweiten Stock |Das Handtuch liegt jetzt |Oben knarrt |Draußen legt Ihre Lippen |Eine Münze |Hinter d|Der Wind |In der ersten |Jemand |Über dir |Im Teich |Weit hinten |Ein Papierboot |Drüben |An dieser Stelle |Ole tritt |Im Eimer |Tilda prüft |Maike klebt |Über euch |Hinten auf der Bank ')


def griffzeilen(k):
    """Was in den Handgriffen eines Kapitels vorgelesen oder gesagt wird, wie `kapitelzeilen`: Funde, Schlusssätze, was daneben
    war, und die geführten Gespräche. `lib/handgriffe/vorleser.dart` spricht davon, was im Band liegt. Dazu, was in den Möbeln
    steckt und an verschlossenen Türen steht; das liest die Karte vor."""
    for x in k.get('dinge', ()):
        for z in [*x.get('zeilen', ()), *x.get('fehlt', ())]:
            yield ('ding', '', z) if isinstance(z, str) else ('ding', z.get('wer') or '', z['text'])
    for r in k.get('raetsel', ()):
        h = r.get('szene') or {}
        for x in [*h.get('funde', ()), *h.get('dinge', ()), *h.get('stellen', ()), *h.get('ziele', ()), *h.get('abdruecke', ()), *([h['versteck']] if isinstance(h.get('versteck'), dict) else ())]:
            if isinstance(x, dict) and x.get('text'):
                yield 'fund', '', x['text']
        for x in [
                  *h.get('blicke', ()),
                  *h.get('paare', ()),
                  *h.get('zaehler', ()),
                  *({'text': x.get('raus')} for x in h.get('zaehler', ())),
                  *h.get('buechsen', ()),
                  {'text': h.get('ausgerollt')},
                  {'text': h.get('wechsel')},
                  {'text': h.get('kurbel')},
                  *({'text': h.get(w)} for w in ('hoert', 'pfeift', 'nochmal', 'verschuettet') if not isinstance(h.get(w), list)),
                  *h.get('tassen', ()),
                  *((*h.get('zeichen', ()), *({'text': z} for z in h.get('funde', ()))) if h.get('handgriff') == 'bilderschrift' else ()),
                  *({'text': t} for w in ('brenzlig', 'kleiner', 'rutscht', 'knall') if isinstance(h.get(w), list) for t in h[w]),
                  *h.get('weg', ()),
                  *h.get('verbraucher', ()),
                  *h.get('uhren', ()),
                  *h.get('rollen', ()),
                  *h.get('bilder', ()),
                  *([*({'text': x.get(w)} for x in h.get('saetze', ()) for w in ('text', 'danach')), *({'text': f.get(w)} for f in h.get('figuren', ()) for w in ('kopf', 'kippen', 'licht', 'rufen', 'streichen', 'bahn', 'hut')), *({'text': h.get(w)} for w in ('anfang', 'ganz'))] if h.get('handgriff') == 'kastanien' else ()),
                  *([*({'text': x.get('text'), 'sagt': h.get('wer')} for x in h.get('tuecher', ())), *({'text': h.get(w), 'sagt': h.get('wer')} for w in ('anfang', 'ganz'))] if h.get('handgriff') == 'tuchprobe' else ()),
                  *([*({'text': x.get('text'), 'sagt': h.get('wer')} for x in h.get('schilder', ())), *({'text': h.get(w)} for w in ('anfang', 'ganz'))] if h.get('handgriff') == 'kleiderstange' else ()),
                  *([*({'text': x.get('text')} for x in h.get('dinge', ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'handyfoto' else ()),
                  *([*({'text': x.get('text')} for x in h.get('regeln', ())), *({'text': t, 'sagt': h.get('wer')} for x in h.get('regeln', ()) for t in (x.get('gut'), x.get('nein'), *x.get('fragen', ()))), *({'text': t, 'sagt': h.get('wer')} for w in ('falschding', 'falschzeichen', 'stimmtnicht') for t in h.get(w, ())), *({'text': t} for t in (h.get('sehen') or {}).values()), {'text': h.get('anfang')}] if h.get('handgriff') == 'hausordnung' else ()),
                  *([*({'text': x.get('text')} for x in h.get('wege', ())), {'text': h.get('fehlt')}, {'text': h.get('anfang')}] if h.get('handgriff') == 'laufweg' else ()),
                  *([*({'text': x.get('gut')} for x in h.get('zettel', ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'schreibprobe' else ()),
                  *([*({'text': x.get('falsch')} for x in h.get('funde', ())), {'text': h.get('anfang')}, {'text': h.get('stern')}] if h.get('handgriff') == 'wochenplan' else ()),
                  *([*({'text': x.get(k), 'sagt': h.get('wer')} for x in h.get('leute', ()) for k in ('text', 'falsch')), {'text': h.get('anfang')}, *({'text': h.get(k), 'sagt': h.get('wer')} for k in ('helltext', 'farbtext', 'frage'))] if h.get('handgriff') == 'zwilling' else ()),
                  *([{'text': h.get('anfang')}, *({'text': h.get(k), 'sagt': h.get('wer')} for k in ('dann', 'frage', 'falsch')), *({'text': z.get('text'), 'sagt': h.get('wer')} for z in h.get('ziele', ()))] if h.get('handgriff') == 'mitschrift' else ()),
                  *([*({'text': x.get(k), 'sagt': None if x.get('stuhl') else x.get('wer')} for x in h.get('leute', ()) for k in ('vor', 'dank', 'nein')), *({'text': x.get('name')} for x in h.get('dinge', ())), *({'text': h.get(k)} for k in ('anfang', 'frage', 'falsch', 'rest'))] if h.get('handgriff') == 'verteilen' else ()),
                  *([*({'text': x.get(k)} for x in (*h.get('schloesser', ()), *h.get('schluessel', ())) for k in ('text', 'auf')), *({'text': h.get(k)} for k in ('anfang', 'ganz'))] if h.get('handgriff') == 'schluesselbund' else ()),
                  *([*({'text': x.get(k), 'sagt': x.get('wer') if k == 'leicht' or w == 'wackelt' else None} for w in ('lasten', 'gegen', 'wackelt') for x in h.get(w, ()) for k in ('text', 'leicht', 'falsch')), {'text': h.get('anfang')}] if h.get('handgriff') == 'entlasten' else ()),
                  *([*(y for x in h.get('regeln', ()) for y in x.get('texte', ())), *({'text': x.get('text')} for x in h.get('zeichen', ()) if x.get('text')), *h.get('stumm', ())] if h.get('handgriff') == 'zauberwand' else ()),
                  *([{'text': h.get('verboten'), 'sagt': h.get('wer')}, *({'text': x.get('text'), 'sagt': h.get('wer')} for x in h.get('nein', ())), *(y for x in h.get('sachen', ()) for y in ({'text': x.get('sagt'), 'sagt': h.get('wer')}, {'text': x.get('gut')}))] if h.get('handgriff') == 'schlupfloch' else ()),
                  *([y for x in h.get('patienten', ()) for y in ({'text': x.get('sagt'), 'sagt': x.get('wer')}, *({'text': b.get('text')} for b in x.get('befunde', ())))] if h.get('handgriff') == 'sprechstunde' else ()),
                  *([*({'text': m.get('text'), 'sagt': m.get('wer')} for m in h.get('mittel', ()) if m.get('art') == 'rufen'), *({'text': x.get('lausch')} for x in h.get('tueren', ())), *({'text': x.get(w), 'sagt': x.get('wer')} for x in h.get('tueren', ()) for w in ('kommt', 'nein'))] if h.get('handgriff') == 'herauslocken' else ()),
                  *([*({'text': x.get('gut')} for x in h.get('fragen', ())), *({'text': h.get(w), 'sagt': h.get('wer')} for w in ('falsch', 'ertappt', 'schnell'))] if h.get('handgriff') == 'dirigieren' else ()),
                  *({'text': x.get(w), 'sagt': x.get('wer')} for x in h.get('gestaendnisse', ()) for w in ('sagt', 'leise', 'laut', 'ende')),
                  *(({'text': x.get(w), 'sagt': h.get('wer')} for f, ww in (('tueren', ('klingelt', 'danach')), ('stempel', ('falsch',)), ('frage', ('text', 'nein'))) for x in ([h[f]] if isinstance(h.get(f), dict) else h.get(f, ())) for w in ww) if h.get('handgriff') == 'zustellen' else ()),
                  *(({'text': x.get('danach')} for x in h.get('kerzen', ())) if h.get('handgriff') == 'kerzen' else ()),
                  *(({'text': x.get(w)} for x in h.get('stuecke', ()) for w in ('stunde', 'name', 'danach')) if h.get('handgriff') == 'stricken' else ()),
                  *([{'text': h.get('anfang')}, *({'text': x.get('text'), **({'sagt': h['stimme']} if h.get('stimme') else {})} for x in h.get('saetze', ())), *({'text': x.get('folge')} for x in h.get('saetze', ()))] if h.get('handgriff') == 'doppelsinn' else ()),
                  *([{'text': h.get('anfang')}, *({'text': x.get(w)} for x in h.get('gaeste', ()) for w in ('text', 'falsch')), *({'text': x.get('text')} for x in h.get('paare', ())), *({'text': x} for x in h.get('daneben', ()))] if h.get('handgriff') == 'zuzweit' else ()),
                  *([{'text': h.get('anfang')}, *({'text': x.get(w)} for x in h.get('faelle', ()) for w in ('text', 'gut')), *({'text': y} for x in h.get('faelle', ()) for y in (x.get('falsch') or {}).values()), *({'text': x.get(w)} for x in h.get('dinge', ()) for w in ('text', 'falsch'))] if h.get('handgriff') == 'ausprobieren' else ()),
                  *([{'text': h.get('anfang')}, *({'text': x.get(w)} for x in h.get('tueren', ()) for w in ('hoert', 'sieht', 'gut', 'falsch')), *({'text': x.get('text')} for x in h.get('dinge', ()))] if h.get('handgriff') == 'treppenhaus' else ()),
                  *([*({'text': x.get(w)} for x in h.get('zeichen', ()) for w in ('text', 'gut')), *({'text': x['text'], 'sagt': h.get('stimme')} for x in h.get('zeilen', ())), *({'text': x} for x in (h.get('falsch') or {}).values())] if h.get('handgriff') == 'regiebuch' else ()),
                  *([*({'text': x.get(w)} for x in h.get('blaetter', ()) for w in ('oben', 'unten', 'gut')), *({'text': h.get(w)} for w in ('anfang', 'falsch'))] if h.get('handgriff') == 'tischrunde' else ()),
                  *([*({'text': x.get(w)} for o in ('orte', 'schilder') for x in h.get(o, ()) for w in ('text', 'hoert', 'gut')), *({'text': h.get(w)} for w in ('anfang', 'falsch'))] if h.get('handgriff') == 'anschrauben' else ()),
                  *([*({'text': x.get(w)} for x in h.get('stimmen', ()) for w in ('satz', 'text', 'gut')), *({'text': h.get(w)} for w in ('anfang', 'falsch'))] if h.get('handgriff') == 'papagei' else ()),
                  *([*({'text': x.get('text')} for w in ('zeug', 'flecken') for x in h.get(w, ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'fleckenprobe' else ()),
                  *([*({'text': x.get('text')} for x in h.get('laute', ())), *({'text': x.get('ruf'), 'sagt': x.get('wer')} for x in h.get('laute', ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'gegenton' else ()),
                  *([*({'text': x.get('text'), 'sagt': x.get('wer')} for x in h.get('plaene', ())), *({'text': x.get('klappert')} for x in h.get('rohre', ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'planrolle' else ()),
                  *([*({'text': x.get('text'), 'sagt': x.get('wer')} for w in ('figuren', 'irrt') for x in h.get(w, ())), {'text': h.get('anfang')}] if h.get('handgriff') == 'klappbuch' else ()),
                  *([*({'text': x.get('text')} for w in ('raeume', 'runde') for x in h.get(w, ())), *({'text': h.get(k)} for k in ('anfang', 'dann'))] if h.get('handgriff') == 'tastenplan' else ()),
                  *([*({'text': x.get(k), 'sagt': x.get('wer')} for w in ('teile', 'flecken', 'wackelt') for x in h.get(w, ()) for k in ('text', 'falsch')), {'text': h.get('anfang')}, {'text': h.get('strom'), 'sagt': h.get('stromwer')}] if h.get('handgriff') == 'radiobau' else ()),
                  *([*({'text': x.get(k), 'sagt': x.get('wer') if k == 'dazu' else None} for x in h.get('regler', ()) for k in ('text', 'dazu')), *({'text': h.get(k)} for k in ('anfang', 'ganz'))] if h.get('handgriff') == 'kopfhoerer' else ()),
                  *([*({'text': x.get(k)} for x in h.get('leitungen', ()) for k in ('zettel', 'aus')), *({'text': h.get(k)} for k in ('anfang', 'frage', 'falsch', 'ganz'))] if h.get('handgriff') == 'hausstrom' else ()),
                  *([*({'text': x.get(k)} for x in h.get('zeichen', ()) for k in ('text', 'da')), *({'text': h.get(k)} for k in ('anfang', 'danach', 'ganz')), *({'text': f} for f in h.get('falsch', ()))] if h.get('handgriff') == 'zeichensprache' else ()),
                  *([*({'text': x.get(k), 'sagt': {'sagt': x.get('von', x.get('wer')), 'nein': x.get('wer')}.get(k)} for x in h.get('plaetze', ()) for k in ('text', 'hoert', 'sagt', 'nein', 'da')), *({'text': h.get(k)} for k in ('anfang', 'falsch', 'ganz'))] if h.get('handgriff') == 'querschnitt' else ()),
                  *([*({'text': x.get(k), 'sagt': None if k == 'rest' else x.get('wer')} for x in h.get('saetze', ()) for k in ('halb', 'rest', 'dazu')), *({'text': x.get('text')} for x in h.get('uebrig', ())), *({'text': h.get(k)} for k in ('anfang', 'sauber', 'falsch', 'ganz'))] if h.get('handgriff') == 'nachtragen' else ()),
                  *([*({'text': k.get('text')} for k in h.get('kanten', ())), *({'text': x} for x in h.get('nochmal', ())), *({'text': h.get(w)} for w in ('anfang', 'nochwie', 'ganz'))] if h.get('handgriff') == 'kantenprobe' else ()),
                  *([*({'text': x} for l in h.get('laute', ()) for x in (l.get('zettel'), l.get('text'))), *({'text': h.get(w)} for w in ('anfang', 'frage', 'ganz'))] if h.get('handgriff') == 'laermstreifen' else ()),
                  *([{'text': h.get('bricht')}, *({'text': z} for z in h.get('zeilen', ()))] if h.get('handgriff') == 'streifen' else ()),
                  {'text': h.get('allein')},
                  *([*h.get('stationen', ()), *({'text': h.get(w)} for w in ('acht', 'fort'))] if h.get('handgriff') == 'dunkelgang' else ()),
                  *([*({'text': x.get(w), 'wer': h.get('wer') if w == 'text' else None} for x in h.get('karten', ()) for w in ('text', 'tut', 'falsch')), {'text': h.get('psst')}] if h.get('handgriff') == 'souffleur' else ()),
                  *([*({'text': x.get(w)} for x in h.get('bilder', ()) for w in ('gut', 'frueh')), {'text': h.get('quietscht')}] if h.get('handgriff') == 'comic' else ()),
                  *([*({'text': x.get(w), 'wer': h.get('wer')} for x in h.get('saetze', ()) for w in ('gut', 'frueh')), *({'text': h.get(w), 'wer': h.get('wer')} for w in ('rand', 'klemmt', 'trocken', 'zart'))] if h.get('handgriff') == 'protokoll' else ()),
                  *([*({'text': x.get(w), 'wer': h.get('wer')} for x in h.get('zettel', ()) for w in ('gut', 'falsch')), *({'text': h.get(w), 'wer': h.get('wer')} for w in ('tanz', 'haengt'))] if h.get('handgriff') == 'magnettafel' else ()),
                  *([*({'text': x.get('text')} for x in h.get('figuren', ())), *({'text': x.get('gut'), 'wer': h.get('wer')} for x in h.get('figuren', ())), *({'text': x.get('frueh'), 'wer': h.get('amt')} for x in h.get('figuren', ())), *({'text': h.get(w), 'wer': h.get('amt')} for w in ('ordnung', 'stimmt'))] if h.get('handgriff') == 'drahtschatten' else ()),
                  *([*({'text': x.get('kurz')} for x in h.get('saetze', ())), *({'text': x.get(w), 'wer': None if h.get('stumm') else h.get('wer')} for x in h.get('saetze', ()) for w in ('gut', 'frueh')), *({'text': t, 'wer': None if h.get('stumm') else h.get('wer')} for t in (h.get('zulang'), h.get('wieder'), *h.get('fehlt', ()))), {'text': h.get('weg')}] if h.get('handgriff') == 'kuerzen' else ()),
                  *({'text': x.get('nachher')} for x in (h.get('schritte', ()) if h.get('handgriff') == 'zeitraffer' else ())),
                  *([*({'text': x.get('text'), 'wer': h.get('wer')} for x in h.get('sagt', ())), {'text': h.get('stimmt')}] if h.get('handgriff') == 'fragestreifen' else ()),
                  *([*({'text': x.get(w)} for x in h.get('schatten', ()) for w in ('text', 'wieder')), *({'text': x.get('sagt')} for x in h.get('worte', ())), *({'text': h.get(w)} for w in ('anfang', 'falsch', 'allein', 'damals', 'heute', 'stimmt'))] if h.get('handgriff') == 'milchglas' else ()),
                  *([*({'text': x.get('text')} for x in h.get('geraete', ())), *({'text': h.get(w)} for w in ('anfang', 'hell', 'zuviel', 'wieder', 'knall'))] if h.get('handgriff') == 'steckdosen' else ()),
                  *([*({'text': x.get('text')} for x in h.get('krapfen', ())), *({'text': h.get(w)} for w in ('anfang', 'pech', 'neu', 'uebrig'))] if h.get('handgriff') == 'krapfen' else ()),
                  *([*({'text': x.get(w)} for x in h.get('sichtungen', ()) for w in ('text', 'gut')), *({'text': h.get(w)} for w in ('anfang', 'falsch', 'seite', 'zugleich', 'doppelt', 'welche', 'nein', 'zwei'))] if h.get('handgriff') == 'zweimonde' else ()),
                  *([*({'text': x.get('text')} for x in h.get('fenster', ())), *({'text': h.get(w)} for w in ('anfang', 'zuwenig', 'mitte', 'hocker', 'stimmt', 'loeffel', 'servietten', 'gedeckt'))] if h.get('handgriff') == 'tischdecken' else ()),
                  *([*({'text': x.get(w)} for x in h.get('werke', ()) for w in ('text', 'nein')), *({'text': h.get(w)} for w in ('anfang', 'gleich', 'frage', 'ja', 'nein', 'selbst'))] if h.get('handgriff') == 'stoppuhr' else ()),
                  *([*({'text': x.get(w)} for x in h.get('zeichen', ()) for w in ('text', 'da')), *({'text': h.get(w)} for w in ('anfang', 'falsch', 'nirgends', 'rest', 'fetzen', 'fertig'))] if h.get('handgriff') == 'landkarte' else ()),
                  *([{'text': h.get(w)} for w in ('anfang', 'loch', 'schere', 'abgesetzt', 'glatt', 'kerben')] if h.get('handgriff') == 'scherenschnitt' else ()),
                  *([{'text': h.get(w)} for w in ('anfang', 'faecher', 'ganz', 'zuerst', 'zuletzt')] + [{'text': s.get(w)} for s in h.get('stuecke', ()) for w in ('sagt', 'dazu')] if h.get('handgriff') == 'kerbzettel' else ()),
                  *([{'text': h.get(w)} for w in ('anfang', 'falsch', 'ganz')] + [{'text': p.get('rechts')} for p in h.get('paare', ())] if h.get('handgriff') == 'haelften' else ()),
                  *([{'text': h.get(w)} for w in ('anfang', 'voll', 'ganz')] if h.get('handgriff') == 'packen' else ()),
                  *([*({'text': h.get(w)} for w in ('anfang', 'ganz')), *({'text': m.get('text')} for m in h.get('leute', ()))] if h.get('handgriff') == 'stofflupe' else ()),
                  *([*({'text': h.get(w)} for w in ('anfang', 'klemmt', 'gefunden', 'ganz')), *({'text': ' '.join([f'„{b["titel"]}“', *([b['text']] if b.get('text') else [])])} for f in h.get('faecher', ()) for b in f['baende'])] if h.get('handgriff') == 'buecherwand' else ()),
                  *({'text': h.get(w)} for w in (('anfang', 'stimmt', 'fehlt', 'ganz') if h.get('handgriff') == 'kurbelrechner' else ())),
                  *([*({'text': x.get(w)} for x in h.get('spuren', ()) for w in ('text', 'lupe', 'halt')), *({'text': h.get(w)} for w in ('anfang', 'suchen', 'leer', 'frage', 'da', 'nein', 'falsch', 'gereiht'))] if h.get('handgriff') == 'faehrte' else ()),
                  *([*({'text': x.get(w)} for x in h.get('stuecke', ()) for w in ('text', 'gut')), *({'text': x.get('frueh'), 'wer': h.get('wer')} for x in h.get('stuecke', ())), *({'text': h.get(w), 'wer': h.get('wer')} for w in ('strich', 'verkehrt', 'zart', 'daneben', 'reiben'))] if h.get('handgriff') == 'klebelade' else ()),
                  *([*({'text': x.get(w), 'wer': h.get('wer')} for x in h.get('figuren', ()) for w in ('text', 'gut', 'nochmal')), {'text': f"{h.get('anfang')} {h['figuren'][0]['text']}", 'wer': h.get('wer')}] if h.get('handgriff') == 'tanz' else ()), *([*({'text': x.get('text'), 'wer': x.get('sagt')} for x in h.get('spiegel', ())), {'text': h.get('anfang'), 'wer': h.get('wer')}] if h.get('handgriff') == 'spiegellicht' else ()), *([*({'text': x.get(w), 'wer': h.get('wer')} for x in h.get('puppen', ()) for w in ('text', 'gut')), *({'text': h.get(w), 'wer': h.get('wer')} for w in ('schief', 'tief', 'sinkt'))] if h.get('handgriff') == 'schwimmprobe' else ()), *([*({'text': x.get(w), 'wer': x.get('id')} for x in h.get('statuen', ()) for w in ('gut', 'irrtum')), {'text': h.get('anfang'), 'wer': h.get('wer')}] if h.get('handgriff') == 'statuen' else ()), *([*({'text': x.get('antwort'), 'wer': h.get('drueben')} for x in h.get('rufe', ())), *({'text': w.get('echo'), 'wer': h.get('drueben')} for x in h.get('rufe', ()) for w in x['worte'] if w.get('echo')), {'text': h.get('verweht'), 'wer': h.get('drueben')}] if h.get('handgriff') == 'zuruf' else ()), *([*({'text': x.get('gut'), 'wer': h.get('wer')} for x in h.get('paare', ())), {'text': (h.get('stelle') or {}).get('gut'), 'wer': h.get('wer')}, *({'text': t, 'wer': h.get('wer')} for w in ('gewoehnlich', 'falsch') for t in h.get(w, ()))] if h.get('handgriff') == 'doppellupe' else ()),
                  *([*({'text': x.get(w), 'wer': h.get('wer')} for x in h.get('saetze', ()) for w in ('hoert', 'gut', 'frueh')), *({'text': t, 'wer': h.get('wer')} for t in (h.get('schnell'), h.get('halb'), h.get('offen'), *h.get('falsch', ())))] if h.get('handgriff') == 'diktat' else ()),
                  *([*({'text': x.get(w)} for x in h.get('zeilen', ()) for w in ('text', 'gut', 'frueh', 'nie')), {'text': h.get('klirrt')}] if h.get('handgriff') == 'dienst' else ()),
                  *([*({'text': x.get(w)} for x in h.get('blaetter', ()) for w in ('text', 'gut', 'frueh')), *({'text': f.get('sagt')} for x in h.get('blaetter', ()) for f in x.get('falsch', ())), *h.get('fremde', ()), {'text': h.get('reisst')}, {'text': h.get('gegen')}] if h.get('handgriff') == 'knuell' else ()),
                  *([*({'text': x.get(w)} for x in h.get('gaenge', ()) for w in ('ruf', 'text')), {'text': h.get('suppe')}, {'text': h.get('nochmal')}] if h.get('handgriff') == 'blitz' else ()),
                  *({'text': x.get(w)} for x in (h.get('leute', ()) if h.get('handgriff') == 'kette' else ()) for w in ('wunsch', 'text', 'falsch')),
                  *(({'text': x.get(w)} for k, w in (('runden', 'text'), ('runden', 'gut'), ('karten', 'falsch')) for x in h.get(k, ())) if h.get('handgriff') == 'pantomime' else ()),
                  *([*({'text': x.get(w)} for x in h.get('haufen', ()) for w in ('text', 'fund', 'gut')), *h.get('gaenger', ()), {'text': h.get('gang')}, {'text': h.get('klebt')}] if h.get('handgriff') == 'kasse' else ()),
                  *([*({'text': x.get('falsch')} for x in h.get('dinge', ())), *({'text': h.get(w)} for w in ('danach', 'reisst', 'kampf', 'entgleitet', 'kippt', 'haelt'))] if h.get('handgriff') == 'faust' else ()),
                  *([{'text': h.get('ruf')}, *({'text': f} for f in h.get('falsch', ()))] if h.get('handgriff') in ('waage', 'bilderreihe', 'hoerfolge', 'streifen', 'pantomime', 'kasse', 'kette', 'blitz', 'souffleur') else ()),
                  *({'text': x.get('vor')} for x in h.get('uhren', ())),
                  {'text': h.get('hastig')},
                  {'text': h.get('anfang')},
                  *(x for x in h.get('schritte', ()) if h.get('handgriff') not in ('befragen', 'klopfen', 'sterne', 'blinken')),
                  *({'text': x.get(w)} for x in h.get('schritte', ()) for w in ('gut', 'frueh')),
                  *h.get('rufe', ()),
                  *h.get('tipps', ()),
                  *({'text': t} for t in (h.get('zufrueh') or {}).values()),
                  *({'text': x.get('gut')} for x in h.get('merkmale', ())),
                  *({'text': f} for f in (h.get('falsch', ()) if h.get('handgriff') == 'kurve' else ())),
                  *h.get('zwerge', ()),
                  *({'text': z.get('gut')} for z in h.get('zwerge', ())),
                  *({'text': f} for f in (h.get('falsch', ()) if h.get('handgriff') == 'zwerge' else ())),
                  *h.get('einstellungen', ()),
                  *({'text': e.get('gut')} for e in h.get('einstellungen', ())),
                  *({'text': z} for z in (h.get('schnitt') if isinstance(h.get('schnitt'), list) else ())),
                  *({'text': z} for z in (h.get('falsch') if isinstance(h.get('falsch'), list) else ())),
                  *({'text': x.get(w)} for x in h.get('leitungen', ()) for w in ('ruf', 'gut')), *({'text': x.get('falsch')} for x in h.get('anschluesse', ()))]:
            if isinstance(x, dict) and x.get('text'):
                yield ('rede', x['sagt'], x['text']) if x.get('sagt') else ('fund', '', x['text'])
        # In einer Hörfolge ruft jemand selbst, und zwar jedes Mal, wenn man das Geräusch antippt.
        for x in h.get('bilder', ()):
            if isinstance(x, dict) and x.get('ruf'):
                yield 'rede', x.get('wer', ''), x['ruf']
        for x in h.get('kinder', ()):
            if isinstance(x, dict) and x.get('antwort'):
                yield 'fund', '', x['antwort']
        # Der Auktionator ruft die Gebote aus, und wer gar nicht geboten hat, wehrt sich selbst.
        for x in h.get('gebote', ()):
            if x.get('text'):
                yield 'rede', h.get('ruft', 'konstantin'), x['text']
        for x in h.get('proteste', ()):
            yield 'rede', x['wer'] if x['wer'] != 'bild' else '', x['text']
        for x in [*h.get('dinge', ()), *h.get('schnipsel', ()), *h.get('personen', ()), *h.get('antworten', ())]:
            if isinstance(x, dict) and x.get('warum'):
                yield 'warum', '', x['warum']
        if h.get('handgriff') == 'befragen':
            wer = h['person']

            def rede(text, sicher=False):
                # An einem Krimiabend steht alles Gesagte in Anführung, drum herum wird erzählt.
                if h.get('abend'):
                    return 'rede', '', text
                # „Doch. „Apfel.“ So heißen sie jetzt alle.“ ist gesagt, obwohl eine Anführung darin steht.
                return ('rede', wer if sicher or not ERZAEHLT.match(text) and ('„' not in text or text.startswith('Doch. ')) else '', text)

            for x in h['schritte']:
                if x.get('text'):
                    yield rede(x['text'], True)
                yield from (rede(y['antwort']) for y in x.get('antworten', ()))
                yield from (rede(y['text'], True) for y in x.get('saetze', ()))
                # Was währenddessen im Raum geschieht, bleibt still: Es soll ja ein Schweigen sein.
                yield from (z for z in map(rede, x.get('zeilen', ())) if z[1])
                if x.get('antwort'):
                    yield rede(x['antwort'])
                if x.get('satz'):
                    yield rede(x['satz'], '“, sagt' not in x['satz'])
            if h.get('satz'):
                yield rede(h['satz'])
        elif h.get('handgriff') == 'blindekuh':
            for x in h['gaeste']:
                yield from (('tasten', '', z) for z in x['zeilen'])
                yield from (('rede', x['id'], x[f]) for f in ('pech', 'antwort') if x.get(f))
        elif h.get('handgriff') in ('klopfen', 'sterne', 'blinken'):
            for x in h['schritte']:
                yield from (('klopft', '', y['text']) for y in [x, *x.get('worte', ())] if y.get('text'))
                if x.get('warum'):
                    yield 'warum', '', x['warum']
        elif h.get('handgriff') == 'knoten':
            # Wer den Merkspruch aufsagt, steht in der Aufgabe; was daneben war, sagt er auch.
            yield from (('rede', h.get('sagt', 'milo'), x) for x in h.get('spruch', ()))
            yield from (('fehler', '', x['text']) for x in h.get('fehler', ()))
        if h.get('ende'):
            yield 'geschafft', '', h['ende']


def mit_umfeld(k, lesen=kapitelzeilen):
    """Wie `kapitelzeilen`, dazu wer zuletzt geredet hat und was in derselben Szene davor stand: (…, Partner, davor)."""
    szenen = [(x.get('person'), {art: [x]}) for art in ('gespraeche', 'verhoere') for x in k.get(art, ())]
    szenen += [(None, {'ereignisse': [x]}) for x in k.get('ereignisse', ())]
    szenen += [(None, {a: v}) for a, v in k.items() if a in ('vorspann', 'stellen', 'raetsel', 'schluesse', 'abspann')]
    if lesen is griffzeilen:
        szenen = [((r.get('szene') or {}).get('person'), {'raetsel': [r]}) for r in k.get('raetsel', ())] + [(None, {'dinge': [x]}) for x in k.get('dinge', ())]
    for partner, szene in szenen:
        davor = []
        for wo, wer, text in lesen(szene):
            yield wo, wer, text, partner, davor[-6:]
            davor.append((wer, text))


def besetzt(kapitel, akte, wer):
    """Stimme einer Person im Kapitel: erst das Kapitel selbst, dann seine Reihe, dann die Akte, auf deren Karte es spielt, dann das Team von heute. Spielt es an einem eigenen Schauplatz wie dem Gefängnis, bleibt die Besetzung der Reihe."""
    reihe = kapitel.rsplit('_', 1)[0]
    # Am Abend klingt jemand wie in seinen Aussagen an demselben Abend.
    if kapitel.startswith('griff_') and wer in BESETZUNG.get(akte, {}):
        return BESETZUNG[akte][wer]
    for liste in (BESETZUNG['kapitel'].get(kapitel, {}), BESETZUNG['kapitel'].get(reihe, {}), BESETZUNG['kapitel'].get(akte, {}), BESETZUNG.get(akte, {}), BESETZUNG.get(reihe, {}), BESETZUNG['kapitel']['*']):
        if wer in liste:
            return liste[wer]
    return None


# Geräusche in den Kapiteln: Nach dem Satz mit diesen Worten hält die Stimme `halt` Millisekunden inne, und `klang` ertönt.
KAPITELKLANG = json.loads((Path(__file__).parent / 'kapitelklang.json').read_text())


def klangstellen(plan, text):
    """Teilt [text] hinter jedem Satz, in dem etwas zu hören ist: (Stück, Geräusch oder None)."""
    schnitte = []
    for g in plan:
        # `en` ist leer, solange die Übersetzung noch fehlt.
        if g[KURZ] and (a := text.find(g[KURZ])) >= 0:
            ende = re.search(r'[.!?…]+[“”"]?(?=\s|$)', text[a + len(g[KURZ]) - 1:])
            # `klang_en`: Dort klingt es anders, etwa weil ein getippter Satz mehr Anschläge hat.
            schnitte.append((a + len(g[KURZ]) - 1 + ende.end() if ende else len(text), {**g, 'klang': g.get(f'klang_{KURZ}', g['klang'])}))
    von = 0
    for bis, g in sorted(schnitte, key=lambda x: x[0]):
        yield text[von:bis].strip(), g
        von = bis
    if text[von:].strip():
        yield text[von:].strip(), None


# Woraus eine Zeile kommt, wenn man sie in einem Handgriff hört.
TECHNIK = {'band': 'band', 'anruf': 'telefon', 'probe': 'telefon', 'funkruf': 'funk', 'wand': 'wand'}
# Dieses Wort haben die Bearbeiter aus einer anderen Aufnahme geholt. Man hört es: Drum herum ist ein anderes Zimmer.
FREMDES_WORT = {'de': 'Donnerstag', 'en': 'Thursdays'}


def rollen_der_reden(k, text, wer, partner, davor):
    """Je Anführung im Erzähltext die Rolle, die sie spricht, oder `None` für den Erzähler. Ein Eintrag mit `wer` in kapitelzitate.json geht vor: eine Person oder `null`, mit `im` nur dort, wo auch das im Text steht."""
    personen = sprecher(text, wer, partner, davor)
    for i, rede in enumerate(ZITAT.findall(text)):
        for z in KAPITELZITATE.get(k['id'], ()):
            if 'wer' in z and z['de'] in rede and z.get('im', '') in text:
                personen[i] = z['wer']
    return [besetzt(k['id'], k['akte'], p) if p else None for p in personen]


def griffe(repo, arbeit, *nur):
    """Textliste nur für die Handgriffe; `baender` legt sie zu dem, was im Band schon steht."""
    kapitel(repo, arbeit, *nur, lesen=griffzeilen)


def ermittlungen(repo):
    """Die langen Kapitel: (Kapitel, Reihe, Sprachtafel)."""
    for f in sorted((repo / 'content/ermittlung').glob('*/*.json')):
        yield json.loads(f.read_text()), f.parent.name, f'ermittlung_{f.parent.name}'


def abendfunde(repo, akte):
    """Was nach einer Entscheidung oder einem Abstecher auf der Fundkarte steht, in jedem Verlauf, jeder Satz einmal."""
    def lies(name, feld=None):
        j = json.loads((repo / f'content/party/{name}.json').read_text())
        return j[feld] if feld and isinstance(j, dict) else j
    e = lies(f'{akte}/entscheidungen')
    fakten = {f['id']: f['quelle'] for f in e['fakten']}
    gesehen = {x['id']: x for x in lies(f'{akte}/beobachtungen', 'beobachtungen')}
    spuren = {s['id']: s for g in lies(f'{akte}/gegenstaende', 'gegenstaende') for s in g.get('spuren', ())}
    texte = []
    for q in (fakten[f] for x in e['entscheidungen'] for o in x['optionen'] for f in o.get('fakten', ())):
        texte += [gesehen[q['beobachtung']]['text']] if 'beobachtung' in q else [spuren[q['spur']].get(w) for w in ('zeigt', 'harmlos')]
    texte += [x[w] for x in lies(f'zusatz/{akte}/abstecher', 'abstecher') for w in ('erfolg', 'teilerfolg', 'pech')]
    return dict.fromkeys(filter(None, texte))


def abende(repo):
    """Was man an einem Krimiabend selbst absucht und fragt (content/handgriffe), je Akte wie ein Kapitel `griff_<akte>`.
    Dazu, was jemand sofort erwidert, bevor die Aussage kommt."""
    for f in sorted((repo / 'content/handgriffe').glob('*.json')):
        d = json.loads(f.read_text())
        if not d.get('stellen'):
            continue
        szenen = [(o, s) for o, ss in d['stellen'].items() for s in ss]
        szenen += [(o, {'handgriff': 'befragen', 'person': o.split('_')[1], 'schritte': [{'antworten': [{'antwort': x['text']} for x in xs]}]}) for o, xs in d.get('nachfragen', {}).items()]
        yield {'id': f'griff_{f.stem}', 'akte': f.stem, 'raetsel': [{'id': o, 'szene': {**s, 'abend': True}} for o, s in szenen], 'dinge': [{'zeilen': [z]} for z in abendfunde(repo, f.stem)]}, f.stem, f.stem


def abendgriffe(repo, arbeit, *nur):
    """Textliste für [abende]: `lib/klang/abendstimmen.dart` leiht sie den Handgriffen eines Abends."""
    kapitel(repo, arbeit, *(f'griff_{x}' for x in nur), lesen=griffzeilen, quelle=abende)


def kapitel(repo, arbeit, *nur, lesen=kapitelzeilen, quelle=ermittlungen):
    alle, fehlt, personen = {}, {}, leute(repo)
    for k, reihe, tafelname in quelle(repo):
        if nur and k['id'] not in nur:
            continue
        tafel = json.loads((repo / f'content/sprachen/{KURZ}/{tafelname}.json').read_text())['texte'] if KURZ != 'de' else {}
        # `butler@v_gestaendnis` besetzt eine Person nur in diesem Verhör, Ereignis, Gespräch, Rätsel oder an dieser Stelle anders, `marlies@r_band16:anruf` nur in dieser Art von Zeile.
        besonders = {(wer, text): rolle for name, rolle in BESETZUNG['kapitel'].get(k['id'], {}).items() if '@' in name for art in ('verhoere', 'ereignisse', 'stellen', 'gespraeche', 'raetsel') for x in k.get(art, ()) if x.get('id') == name.split('@')[1].split(':')[0]
                     for wo, wer, text in lesen({art: [x]}) if wer == name.split('@')[0] and wo in (name.partition(':')[2] or wo)}
        t = {}
        for wo, wer, text, partner, davor in mit_umfeld(k, lesen):
            if wer == 'ich' or not re.search(r'\w', text):
                continue
            reden = rollen_der_reden(k, text, personen.get(reihe, {}), partner, davor) if not wer else []
            if wo == 'rede' and reden:
                # Beim Befragen redet nur einer.
                reden = [r or besetzt(k['id'], k['akte'], partner) for r in reden]
            eigens = besonders.get((wer, text))
            rolle = eigens or besetzt(k['id'], k['akte'], wer) if wer else [STIMME, 0]
            if not rolle:
                fehlt.setdefault(k['id'], set()).add(wer)
                continue
            if wo in TECHNIK and not eigens:
                rolle = [*rolle[:2], TECHNIK[wo], *(['geklebt'] if wo == 'anruf' and 'geklebt' in rolle else [])]
            text = tafel.get(text) if tafel else text
            if text:
                # Die Übersetzung teilt eine Rede manchmal anders auf. Redet nur einer, ist das gleich.
                if any(reden) and all(r == reden[0] for r in reden):
                    reden = reden[:1] * len(ZITAT.findall(text))
                if any(reden) and len(ZITAT.findall(text)) != len(reden):
                    print('Zahl der Reden weicht ab:', k['id'], text)
                    reden = []
                # Kennung: Stelle, Person, Nummer und die Rolle, damit `teile` sie nicht noch einmal suchen muss. Dahinter, falls im Erzähltext jemand redet, je Anführung die Rolle.
                t['|'.join([wo, wer or '', str(len(t)), json.dumps(rolle), *(map(json.dumps, reden) if any(reden) else ())])] = text
        if t:
            alle[f"kapitel/{k['id']}"] = t
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    for k, wen in fehlt.items():
        print('ohne Stimme in', k, *sorted(wen))
    print({a.split('/')[1]: f"{len(t)} Zeilen, {sum(len(x.split()) for x in t.values())} Wörter" for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def luecken(repo, arbeit, *nur):
    """Textliste mit allem, was in den Bändern noch fehlt: neue und geänderte Zeilen, Handgriffe mit. Danach wie immer
    `sprechen`, `pruefen` und `baender`, die gültigen Zeilen bleiben im Band."""
    alle = {}
    for lesen, quelle in ((kapitelzeilen, ermittlungen), (griffzeilen, ermittlungen), (griffzeilen, abende)):
        kapitel(repo, arbeit, *nur, lesen=lesen, quelle=quelle)
        for platz, t in lade(arbeit).items():
            da = bandinhalt(repo / 'assets/klang/stimme' / ('' if KURZ == 'de' else KURZ) / platz.split('/')[1] / 'zeilen.band')
            for k, x in t.items():
                wo, wer, nr, *rest = k.split('|')
                if str(pruefsumme(f'{wer}: {x}')) not in da:
                    alle.setdefault(platz, {})['|'.join([wo, wer, f"{'g' if lesen is griffzeilen else ''}{nr}", *rest])] = x
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('Es fehlen:', {a.split('/')[1]: len(t) for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def wachen(repo, arbeit, *nur):
    """Die Wachen der Nachteinsätze (assets/klang/wachrufe.json), je Haus ein Band `wachen_<haus>` wie bei den Kapiteln.
    Vor sich hin brummt man leiser als man ruft. `wie` heißt: dieselbe Person wie jene, nur in einer anderen Nacht."""
    alle = {}
    for haus, leute in json.loads((repo / 'assets/klang/wachrufe.json').read_text()).items():
        if nur and haus not in nur:
            continue
        t = alle[f'kapitel/wachen_{haus}'] = {}
        for wer, arten in leute.items():
            wer = arten.get('wie', wer)
            for art, saetze in arten.items():
                for satz in saetze if art != 'wie' else ():
                    rolle = [*BESETZUNG['wachen'][haus][wer], 'brummt' if art in ('runde', 'schlaf', 'nichts') else 'ruft']
                    t['|'.join([art, wer, str(len(t)), json.dumps(rolle)])] = satz[KURZ]
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a.split('/')[1]: len(t) for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def ohrzeilen(repo):
    """Was Poldi zu seinen Tonbändern sagt, und was Ida schreibt und sagt (`brief`, `@ida`): aus den Kisten und aus dem Würfel für die losen Bänder."""
    paare = []
    for f in sorted((repo / 'content/ohrenzeuge').glob('*.txt')):
        for z in f.read_text().splitlines():
            if m := re.match(r'(brief|vor|tipp|nach|schluss) (.+?) \| (.+)', z):
                paare.append(m.groups())
    wuerfel = (repo / 'lib/ohrenzeuge/wuerfel.dart').read_text()
    for wo, block in re.findall(r'const _(vor|tipp|nach) = \[(.*?)\n  \];', wuerfel, re.S):
        paare += [(wo, *m) for m in re.findall(r"Satz\('((?:[^'\\]|\\.)*)', '((?:[^'\\]|\\.)*)'\)", block)]
    paare += [('tipp', *m) for m in re.findall(r"tipp: .*?Satz\('((?:[^'\\]|\\.)*)', '((?:[^'\\]|\\.)*)'\)", wuerfel)]
    zeilen = [(wo, (de if KURZ == 'de' else en).replace("\\'", "'").strip()) for wo, de, en in paare]
    return [(wo, 'ida' if wo == 'brief' or t.startswith('@ida ') else 'poldi', t.removeprefix('@ida ')) for wo, t in zeilen]


def ohrenzeuge(repo, arbeit):
    """Poldi erzählt zu seinen Bändern, ein Band `ohrenzeuge` wie bei den Kapiteln."""
    t = {f"{wo}|{wer}|{i}|{json.dumps(BESETZUNG['ohrenzeuge'][wer])}": text for i, (wo, wer, text) in enumerate(ohrzeilen(repo))}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps({'kapitel/ohrenzeuge': t}, ensure_ascii=False, indent=1))
    print(len(t), 'Zeilen,', sum(len(x.split()) for x in t.values()), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


def sendezeilen(repo):
    """Was in den Hörspielen aus dem Funkhaus gesagt wird (content/auf_sendung): Band → [(wer, Text, Rolle)]."""
    ordner = repo / 'content/auf_sendung'
    zeilen = lambda name: [z for z in (ordner / name).read_text().splitlines() if z.strip() and not z.startswith('//')]
    leute, aus = {}, {'sendung_stegreif': []}

    def satz(z):
        wer, text = z.split(':', 1)
        return wer.strip(), text.split(' | ')[KURZ != 'de'].strip()

    rolle = lambda stimme, um=0, *zusatz: [stimme, um, *zusatz]
    for z in zeilen('besetzung.txt'):
        w = z.split(' | ')[0].split()
        if w[0] == 'stimme':
            leute[w[1]] = rolle(w[2], float(w[3]), *w[4:])
    studio = dict(leute)
    leute |= {'nebel': [*leute['wessely'][:2], 'sender'], 'fips': [*leute['horn'][:2], 'sender']}
    for z in zeilen('besetzung.txt'):
        if not z.startswith('stimme'):
            wer, text = satz(z.split(' ', 2)[2])
            aus['sendung_stegreif'].append((wer, text, leute[wer]))
    aus['sendung_uebung'] = []
    for z in zeilen('uebung.txt'):
        wer, text = ('ferdl', z.split(' | ', 1)[1].split(' | ')[KURZ != 'de'].strip()) if z.startswith('ruf ') else satz(re.sub(r'^(?:lob \d+|daneben|aus) ', '', z))
        aus['sendung_uebung'].append((wer, text, leute[wer]))
    aus['sendung_kurz'], rollen = [], {**studio, 'nebel': leute['nebel'], 'fips': leute['fips'], 'ansage': [*studio['lamprecht'][:2], 'sender']}
    for z in zeilen('kurz.txt'):
        w = z.split(' ')
        if w[0] == 'wer':
            rollen[w[1]] = [studio[w[2]][0], studio[w[2]][1] + float(w[3]), 'sender']
        elif w[0] not in ('tat', 'wetter', 'rot'):
            wer, text = satz(re.sub(r'^[^:]* (?=\S+:)', '', z))
            aus['sendung_kurz'].append((wer, text, rollen[wer]))
    for f in sorted(ordner.glob('[0-9][0-9].txt')):
        rollen, liste_ = dict(studio), []
        for z in zeilen(f.name):
            if m := re.match(r'rolle (\S+) (\S+)(?: (\S+))? \|', z):
                rollen[m[1]] = [studio[m[2]][0], studio[m[2]][1] + float(m[3] or 0), 'sender']
            elif m := re.match(r'  \S+ (\S+:.*)', z):
                wer, text = satz(m[1])
                liste_.append((wer, text, rollen[wer]))
            elif (m := re.match(r'(\S+): ', z)) and m[1] in rollen:
                wer, text = satz(z)
                liste_.append((wer, text, rollen[wer]))
        aus[f'sendung_{f.stem}'] = liste_
    return aus


def sendung(repo, arbeit):
    """Die Hörspiele und die Sätze aus dem Stegreif, je ein Band wie bei den Kapiteln."""
    alle = {f'kapitel/{band}': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)} for band, z in sendezeilen(repo).items()}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({b.split('/')[1]: len(t) for b, t in alle.items()}, sum(len(x.split()) for t in alle.values() for x in t.values()), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


def peilzeilen(repo):
    """Der Peilwagen (content/peilwagen): Band → [(wer, Text, Rolle)]. `peilwagen` sind die Gespräche im Wagen und an den Türen,
    `peilfunk` die Sendungen selbst. Die mischt erst `peil.py`; dort steht statt der laufenden Nummer Sender und Zeile."""
    ordner, leute, aus = repo / 'content/peilwagen', {}, {'peilwagen': [], 'peilfunk': []}
    zeilen = lambda name: [z.rstrip() for z in (ordner / name).read_text().splitlines() if z.strip() and not z.startswith('//')]
    for z in zeilen('besetzung.txt') + zeilen('kurz.txt') + zeilen('jagd.txt'):
        if z.startswith('stimme '):
            w = z.split(' | ')[0].split()
            leute[w[1]] = [w[2], float(w[3]), *w[4:]]
    for name in [f.name for f in sorted(ordner.glob('[0-9][0-9].txt'))] + ['immer.txt', 'kurz.txt', 'jagd.txt']:
        sender, szene, freund = None, None, None
        for z in zeilen(name):
            if z.startswith('> '):
                sender, szene = None, z[2:]
            elif z.startswith('sender '):
                sender, szene, nr = z.split()[1], None, -1
            elif z.startswith('freund '):
                freund = z.split()[1]
            elif z.startswith('jagd '):
                sender, szene = None, None
            elif z.startswith('  ') or szene:
                nr = nr + 1 if sender else 0
                m = re.match(r'\s*([a-z0-9]+)(?: [a-z0-9]+)?: (.+)', z)
                if not m:
                    continue
                wer, text = m[1], m[2].split(' | ')[KURZ != 'de'].strip()
                # In der letzten Nacht hört man alle nur über Funk, außer wer im Wagen und in der Küche sitzt.
                fern = name == '16.txt' and wer not in ('vrba', 'sperl', 'poldi')
                # Was ein Freund durchgibt, sagt er einmal und nicht im Kreis: Das liegt bei den Gesprächen.
                funk = sender and not freund
                aus['peilfunk' if funk else 'peilwagen'].append((wer, text, [*leute[wer][:2], 'sender'] if fern else leute[wer], f'{sender}.{nr}' if funk else None))
                freund = None
    return aus


def peilwagen(repo, arbeit, band='peilwagen'):
    """Was im Peilwagen gesagt wird. [band] `peilfunk`: was die Sender senden."""
    z = peilzeilen(repo)[band]
    alle = {f'kapitel/{band}': {f'rede|{wer}|{wo or i}|{json.dumps(r)}': t for i, (wer, t, r, wo) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print(band, len(z), 'Zeilen,', sum(len(t.split()) for _, t, *_ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Das Theater Nadelöhr. Wer an einem Abend zusammen verdächtigt wird, klingt nie wie ein anderer.
ENSEMBLE = {
    'philomena': ['fantine', -1.5], 'lambert': ['charles', -1.5],
    'pankraz': ['michael', -3], 'hyazinth': ['charles', 1], 'zinnober': ['george', -3], 'halbton': ['paul', -2], 'purzel': ['paul', 2.5],
    'melusine': ['azelma', 0], 'ludmilla': ['jane', 0], 'mirabelle': ['eve', 1], 'kassandra': ['vera', 0], 'adelgunde': ['mary', -2],
}


def buntzeilen(repo):
    """Der bunte Abend (content/bunterabend): Philomena sagt die Nummern an, kommentiert die Tafel und liest die Fragen vor.
    „Hinter dem Vorhang“ reden auch alle anderen aus dem Theater, jede Person als eigene Rolle.
    Wo ein Name eingesetzt wird (`{wer}`), bleibt sie stumm."""
    v = json.loads((repo / 'content/bunterabend/vorrat.json').read_text())
    alle = [t for teil in ('ansagen', 'tafel') for liste in v[teil].values() for t in liste] + v['fragen']
    folgen = json.loads((repo / 'content/bunterabend/staffel.json').read_text())['folgen']
    hinten = [z for f in folgen for z in [*(('philomena', t) for t in f['vorspiel']), *((x['wer'], x['sagt']) for x in f['leute']), *((x['wer'], x['text']) for x in f['loesung'])]]
    # Kassandra sitzt auch an der Abendkasse (lib/kasse). Ihre Sprüche dort stehen bei den Texten der Oberfläche.
    kasse = [('kassandra', {KURZ: t}) for k, t in json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text()).items() if k.startswith('kasse_spruch_')]
    # „Die Generalprobe“ sagt sie auch an, vor den Mäusen (lib/generalprobe).
    probe = [('philomena', {KURZ: t}) for k, t in json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text()).items() if k in ('probe_gruss', 'probe_wieder', 'probe_schon') or k.startswith('probe_ende_')]
    # Dieselbe Person sagt denselben Satz nur einmal.
    return list({(wer, t[KURZ]): (wer, t[KURZ], ENSEMBLE[wer]) for wer, t in [*(('philomena', t) for t in alle if '{wer}' not in t[KURZ]), *hinten, *kasse, *probe]}.values())


def bunterabend(repo, arbeit):
    """Was Philomena Samt vor dem Vorhang sagt und die anderen dahinter."""
    z = buntzeilen(repo)
    alle = {'kapitel/bunterabend': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('bunterabend', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


UNRUH = {'anselm': ['george', -2], 'wilhelmine': ['mary', -2], 'papagei': ['eve', 4, 'papagei']}


def unruhzeilen(repo):
    """Das Haus Unruh (content/unruh): Anselm und Wilhelmine lesen ihre halben Briefe, der Papagei plappert seine Wörter."""
    v = json.loads((repo / 'content/unruh/vorrat.json').read_text())
    briefe = [(wer, x[wer][KURZ]) for x in v['schraenke'] for wer in ('anselm', 'wilhelmine')] + [(wer, t[KURZ]) for wer, t in zip(('anselm', 'wilhelmine'), v['stimmen']['auftrag'])]
    return [(wer, t, UNRUH[wer]) for wer, t in briefe + [('papagei', w) for w in v['papagei'][KURZ]]]


def unruh(repo, arbeit):
    """Was im Haus Unruh zu hören ist."""
    z = unruhzeilen(repo)
    alle = {'kapitel/unruh': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('unruh', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Die Mondschein-Lichtspiele, Wien 1928. Poldi ist hier dreißig Jahre jünger als im Funkhaus.
LICHTSPIELE = {
    'erzaehler': [STIMME, 0], 'poldi': ['michael', 1], 'leni': ['jane', 0.5], 'kratochwil': ['george', -2], 'kment': ['mary', -1],
    'novotny': ['paul', -2], 'melzer': ['paul', 1.5], 'kalmus': ['charles', 1.5], 'vilma': ['eponine', 0],
}


def kinozeilen(repo, welche='*'):
    """Kurbel und Klavier (content/stummfilm): Was vor, nach und zwischen den Filmen geredet wird. Der Film selbst ist stumm.
    Beim Dreh (dreh*.txt) sagt Vilma etwas zu jeder Klappe, und unter „wer“ steht, was gegen wen spricht."""
    aus, sp = [], 2 if KURZ == 'de' else 3
    for f in sorted((repo / 'content/stummfilm').glob(f'{welche}[0-9][0-9].txt')):
        was = ''
        for z in f.read_text().splitlines():
            if z.startswith('=='):
                was = z.split()[1]
            elif was in ('davor', 'danach', 'schluss') and (m := re.match(r'(\w+): (.+?) // (.+)', z)):
                wer = '' if m[1] == 'erzaehler' else m[1]
                aus.append((wer, m[sp].strip(), LICHTSPIELE[m[1]]))
            elif was == 'szene' and (m := re.match(r'(sagt) (.+?) // (.+)', z)):
                aus.append(('vilma', m[sp].strip(), LICHTSPIELE['vilma']))
            elif was == 'wer' and (m := re.match(r'(\w+) (.+?) // (.+)', z)):
                aus.append(('', m[sp].strip(), LICHTSPIELE['erzaehler']))
    return list({(wer, t): (wer, t, r) for wer, t, r in aus}.values())


def stummfilm(repo, arbeit):
    """Die Gespräche in den Mondschein-Lichtspielen, ein Band `stummfilm`. Mit NUR=dreh nur Vilmas Film."""
    z = kinozeilen(repo, os.environ.get('NUR', '*'))
    alle = {'kapitel/stummfilm': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('stummfilm', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Emmerich Leise, Nachtportier. Er spricht so, dass im ersten Stock niemand aufwacht.
LEISE = ['charles', 0.5, 'leise']


def hotelzeilen(repo):
    """Hotel Sonderbar (content/hotel): alles, was der Nachtportier sagt. Die Fragen stellt, wer spielt."""
    v = json.loads((repo / 'content/hotel/zimmer.json').read_text())
    t = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    alle = [t[f'hotel_{k}'] for k in ('gruss', 'wieder', 'alle', 'nun', 'letzter_zu', *(f'glocke_{i}' for i in range(1, 5)))] + [t[f'hotel_{k}'] + '.' for k in ('ja', 'nein', 'egal')]
    for z in v['zimmer']:
        alle += [z['raetsel'][KURZ], z['loesung'][KURZ], *(w[KURZ] for w in z['winke']), *(f['antwort'][KURZ] for f in z['falsch'])]
        alle += [f['dazu'][KURZ] for th in z['themen'] for f in th['fragen'] if 'dazu' in f]
    alle += [a for n in v['nacht'] for a in n['text'][KURZ]]
    return [('leise', x, LEISE) for x in dict.fromkeys(alle)]


def hotel(repo, arbeit):
    """Was Emmerich Leise nachts um drei erzählt."""
    z = hotelzeilen(repo)
    alle = {'kapitel/hotel': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('hotel', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Thora Mewes, Kapitänin der Kormoran: trocken, warm, nie laut. Sie muss über keinen Sturm hinwegrufen, der Sturm wartet.
MEWES = ['vera', -1.5, 'nah']

# Wer bei ihr am Tisch sitzt (tool/passagiere/leute.txt, Zeile `s`): Meist teilen sich zwei eine Stimme, und die sitzen selten beisammen.
PASSAGIERSTIMMEN = {
    'azelma+': ['azelma', 1], 'azelma-': ['azelma', -1.5], 'eponine+': ['eponine', 0.5], 'eponine-': ['eponine', -1.5], 'eve+': ['eve', 0.5], 'eve-': ['eve', -2.5, 'alt'],
    'fantine+': ['fantine', 0.5, 'leise'], 'fantine-': ['fantine', -1.5], 'fluestert': ['fantine', 0, 'fluestert'], 'jane+': ['jane', 0.5], 'jane-': ['jane', -2, 'alt'], 'anna+': ['anna', 1], 'anna-': ['anna', -1.5],
    'charles': ['charles', 0], 'charles-': ['charles', -2, 'langsam'], 'charles+': ['charles', 2], 'george': ['george', 0], 'george-': ['george', -2.5], 'george+': ['george', 1.5],
    'michael': ['michael', 0], 'michael-': ['michael', -2.5, 'alt'], 'michael+': ['michael', 1.5], 'paul': ['paul', 0], 'paul-': ['paul', -2], 'paul+': ['paul', 2],
}


def passagierzeilen(repo):
    """Blinde Passagiere (content/passagiere): was die Kapitänin sagt und in ihr Logbuch schreibt, dazu Ausreden, Geständnisse und Postkarten der Gäste. Was sie am Tisch übereinander sagen, liest man selbst: Da stehen Namen darin."""
    v = json.loads((repo / 'content/passagiere/vorrat.json').read_text())
    t = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    knoepfe = ('willkommen', 'wieder_da', 'neue_seite', 'kombuese_text', 'schaelen_danach', 'schlafen_danach', 'suppe_danach', 'anfang', 'weiter_tippen', 'zu_dunkel', 'rat_mehr', 'rat_nichts', 'geschuetzt', 'ende_gut')
    alle = [t[f'pass_{k}'] for k in knoepfe] + [x[KURZ] for liste in v['kapitaenin'].values() for x in liste] + [a[KURZ] for s in v['logbuch'] for a in s['absaetze']]
    zeilen = [('kapitaenin', x, MEWES) for x in dict.fromkeys(alle)]
    for wer in dict.fromkeys(p['stimme'] for p in v['leute']):
        eigene = [p[k][KURZ] for p in v['leute'] if p['stimme'] == wer for k in ('grund', 'karte')]
        zeilen += [(wer, x, PASSAGIERSTIMMEN[wer]) for x in [*(x[KURZ] for k in ('empoert', 'ertappt') for x in v[k]), *eigene]]
    return zeilen


def passagiere(repo, arbeit):
    """Was am Kapitänstisch gesagt wird."""
    z = passagierzeilen(repo)
    alle = {'kapitel/passagiere': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('passagiere', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Notburga Zapf in der Nachtzentrale: eine ältere Dame am Telefon, die strickt, zuhört und mitzählt.
# Willibald Zwirn, Schriftführer der Stammrunde: älter, höflich, trocken. Er freut sich und lässt es sich nicht anmerken.
ZWIRN = ['charles', 1, 'alt']


def stammrundenzeilen(repo):
    """Die Stammrunde (content/stammrunde): was der Schriftführer sagt, wenn man hereinkommt, und was er an den Rand geschrieben hat."""
    v = json.loads((repo / 'content/stammrunde/vorrat.json').read_text())
    i = 0 if KURZ == 'de' else 1
    return [('zwirn', x, ZWIRN) for x in dict.fromkeys([*(x[i] for liste in v['zwirn'].values() for x in liste), *(n['text'][i] for n in v['notizen'])])]


def stammrunde(repo, arbeit):
    """Was Willibald Zwirn sagt und schreibt."""
    z = stammrundenzeilen(repo)
    alle = {'kapitel/stammrunde': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('stammrunde', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# Wer an den drei Spieltischen mitredet: der Protokollführer beim Verhör (Das falsche Alibi), der Schaffner, der erst durch
# den Bahnhofslautsprecher sucht und dann das Bild daneben hält (Der Augenzeuge), und die Fahndung im Radio (Gesucht!).
PROTOKOLL, SCHAFFNER, FAHNDUNG = ['charles', -1.5, 'nah'], ['george', -0.5, 'nah'], ['eponine', -0.5, 'funk']


def tischzeilen(repo):
    """Was an den drei Spieltischen laut gesagt wird. Rollen, Orte und Begriffe bleiben stumm, die darf nicht jeder wissen."""
    def liste(was):
        return [x[KURZ] for x in was]

    alibi, zeuge, gesucht = (json.loads((repo / f'content/{d}/vorrat.json').read_text()) for d in ('alibi', 'augenzeuge', 'gesucht'))
    t = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    z = [('protokoll', x, PROTOKOLL) for art in alibi['fragen'].values() for x in liste(art)]
    z += [('protokoll', x, PROTOKOLL) for art in alibi['protokoll'].values() for x in liste(art) if '{' not in x]
    z += [('schaffner', f"{t['zeuge_gesucht']}: {x}", [*SCHAFFNER[:2], 'funk']) for x in liste(zeuge['gesucht'])]
    z += [('schaffner', x, SCHAFFNER) for x in liste(zeuge['vorgaben'])] + [('schaffner', x, SCHAFFNER) for art in zeuge['urteil'].values() for x in liste(art)]
    z += [('fahndung', x, FAHNDUNG) for x in liste(gesucht['auftraege'])]
    z += [('fahndung', t['gesucht_zuletzt'].replace('{wo}', x) + '.', FAHNDUNG) for x in liste(gesucht['zuletzt'])]
    z += [('fahndung', f"{t['gesucht_belohnung']}: {x}.", FAHNDUNG) for x in liste(gesucht['belohnung'])]
    return [(wer, x, r) for (wer, x), r in {(wer, x): r for wer, x, r in z}.items()]


def tisch(repo, arbeit):
    """Die Stimmen der drei Spieltische."""
    z = tischzeilen(repo)
    alle = {'kapitel/tisch': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('tisch', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


# „Die Elstern“: Adele Weichsel telefoniert nicht, sie sitzt im Zimmer und bleibt trocken. Wen man in einer Stadt fragt, der antwortet als
# `zeugin` oder `zeuge`. Die Bande teilt sich acht Stimmen (`elster0` bis `elster3` Frauen, `elster4` bis `elster7` Männer, reihum nach der Nummer).
ELSTERN = {
    'weichsel': ['eponine', -2, 'alt'], '': [None, 0], 'zeugin': ['anna', -0.5], 'zeuge': ['michael', 0], 'reisende': ['eve', -0.5], 'reisender': ['george', -1.5],
    'elster0': ['azelma', 0.5], 'elster1': ['fantine', -1], 'elster2': ['jane', 0.5], 'elster3': ['vera', 0], 'elster4': ['charles', 0], 'elster5': ['george', 1.5], 'elster6': ['paul', 0], 'elster7': ['michael', 2.5],
    'henriette': ['mary', -1.5, 'alt'], 'schaffnerin': ['jane', -1], 'drucker': ['charles', -2, 'alt'], 'kind': ['eve', 4],
}
# Wer in den Blättern der Geschichte die Anführungen spricht, der Reihe nach, je Blatt.
ELSTERNREDEN = ['weichsel weichsel', 'weichsel weichsel', '', 'weichsel weichsel', 'weichsel weichsel', '- schaffnerin schaffnerin', 'weichsel', 'weichsel drucker', 'henriette henriette henriette', 'weichsel weichsel', 'henriette kind']


def elsternzeilen(repo):
    """Die Elstern (content/elstern): `elstern` ist alles, was erzählt und im Dienstzimmer gesagt wird, `elstern_zeugen`, was man in den Städten hört.
    Sätze mit Gleis und Uhrzeit und das fremde Wort für Danke bleiben stumm, die liest man selbst."""
    v, i = json.loads((repo / 'content/elstern/vorrat.json').read_text()), 0 if KURZ == 'de' else 1
    t = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    rolle = {k: [r[0] or STIMME, *r[1:]] for k, r in ELSTERN.items()}
    reden = {k: [x[i] for x in liste] for k, liste in v['reden'].items() if liste and isinstance(liste[0], list)}

    def sagt(wer, *texte):
        return [(wer, x, rolle[wer], []) for x in texte]

    haupt = sagt('weichsel', *(t[f'els_{k}'] for k in ('gruss_neu', 'gruss_ende', 'verpasst_text', 'halt_wartet', 'halt_kommt', 'halt_bremst')), *(t['els_gruss'].replace('{satz}', t[f'els_gruss_{n}']) for n in range(4)))
    haupt += sagt('weichsel', *reden['telegramm ja'], *reden['telegramm nein'], *reden['zentrale schlecht'])
    for s in v['staedte'].values():
        haupt += sagt('weichsel', *(x.replace('{beute}', s['beute']['name'][i]).replace('{stadt}', s['name'][i]) for a in ('zentrale start', 'zentrale gut') for x in reden[a]))
    for blatt, wer in zip(v['geschichte'], ELSTERNREDEN, strict=True):
        wer = wer.split()
        for a in blatt['absaetze']:
            n = len(ZITAT.findall(a[i]))
            hier, wer = wer[:n], wer[n:]
            haupt.append(('', a[i], rolle[''], [rolle.get(w) for w in hier]))
        assert not wer, blatt['titel']
    haupt.append(('', t['els_halt_vorbei'], rolle[''], [rolle['henriette']] * 2))
    haupt += sagt('', t['els_halt_steht'], *(x for a, liste in reden.items() if a.startswith(('anklopfen ', 'fund ')) or a == 'zu' for x in liste))
    for b in v['abteil']:
        haupt += sagt('', b['text'][i], *(w['text'][i] for w in b['wahl']))
    for n, e in enumerate(v['bande']):
        haupt += sagt(f"elster{n % 4 + (0 if e['w'] else 4)}", e['gestaendnis'][i])
    for n in range(8):
        haupt += sagt(f'elster{n}', *reden['erwischt'])
    for wer in ('reisende', 'reisender'):
        haupt += sagt(wer, *reden['daneben'])

    zeugen = []
    for wer in ('zeugin', 'zeuge'):
        zeugen += sagt(wer, *(z['gruss'][i] for a, liste in v['reden'].items() if a.startswith('leute ') for z in liste))
        for a in ('wohin', 'niemand', 'eben', 'schiff', 'ertappt', *(a for a in reden if a.split()[0] in ('haar', 'kopf', 'merkmal', 'gepaeck', 'marotte', 'proviant'))):
            zeugen += sagt(wer, *reden[a])
        zeugen += sagt(wer, *(f['satz'][i] for s in v['staedte'].values() for f in s['fakten']))
        himmel = [t[f'els_{r}'] for r in ('nord', 'nordost', 'ost', 'suedost', 'sued', 'suedwest', 'west', 'nordwest')]
        zeugen += sagt(wer, *(x.replace('{richtung}', r) for r in himmel for x in reden['richtung']))
        stunden = [f'{n} Std.' if KURZ == 'de' else '1 hr' if n == 1 else f'{n} hrs' for n in range(1, 31)]
        zeugen += sagt(wer, *(x.replace('{stunden}', n) for n in stunden for x in reden['vorsprung']))
    return {'elstern': haupt, 'elstern_zeugen': zeugen}


def elstern(repo, arbeit):
    """Die Stimmen der Elstern: Dienstzimmer, Geschichte, Abteil und Zeugen."""
    bandtexte(arbeit, elsternzeilen(repo))


def kalenderzeilen(repo):
    """Der Abreißkalender (content/kalender): Bruno Kolb liest vor, was er zu einem Fundstück notiert hat, und sagt am Ende, wem es gehört. Dazwischen reden die drei, die so etwas vermissen."""
    rolle = BESETZUNG['kapitel']['altstadt']
    z = []
    for f in json.loads((repo / 'content/kalender/blaetter.json').read_text())['funde']:
        z += [('kolb', f['text'][KURZ]), *((p['wer'], p[KURZ]) for p in f['leute']), ('kolb', f['warum'][KURZ])]
    return {'kalender': [(wer, x, rolle[wer], []) for wer, x in z]}


def kalender(repo, arbeit):
    """Die Stimmen des Abreißkalenders."""
    bandtexte(arbeit, kalenderzeilen(repo))


# „Vogelfrei“: Frau Federlein hat ihre Stimme aus den Elstern mitgebracht, das darf man merken. Emil Blatt ruft die Zeitung aus.
VOGELFREI = {
    '': [None, 0], 'federlein': ['mary', -1.5, 'alt'], 'emil': ['charles', 2.5], 'kasimir': ['paul', 0.5], 'ottilie': ['anna', -1], 'luise': ['fantine', 0], 'vorsteher': ['michael', -2, 'alt'],
}
# Wer an den zwölf Abenden und am Morgen danach die Anführungen spricht, der Reihe nach: davor, gewonnen, verloren.
VOGELREDEN = [
    ('emil', '', ''), ('federlein', 'federlein', 'federlein'), ('', 'federlein', 'federlein'), ('ottilie federlein', '', ''), ('luise', '', 'luise'), ('kasimir kasimir', '', 'kasimir kasimir'),
    ('federlein', 'federlein federlein', 'federlein'), ('federlein federlein', '', 'federlein'), ('vorsteher', '', ''), ('ottilie federlein', '', ''), ('kasimir federlein', '', ''), ('federlein federlein', 'federlein', 'federlein'),
]


def vogelzeilen(repo):
    """Vogelfrei (content/vogelfrei): die Abende im Wartesaal und die ganze Morgenzeitung. Was man unterwegs erfragt, bleibt Text, darin steckt überall eine andere Stadt."""
    v, i = json.loads((repo / 'content/vogelfrei/vorrat.json').read_text()), 0 if KURZ == 'de' else 1
    staedte = json.loads((repo / 'content/elstern/vorrat.json').read_text())['staedte'].values()
    t = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    rolle = {k: [r[0] or STIMME, *r[1:]] for k, r in VOGELFREI.items()}

    def erzaehlt(text, reden):
        reden = reden.split()
        assert len(reden) == len(ZITAT.findall(text)), text
        return ('', text, rolle[''], [rolle[w] for w in reden])

    z = [erzaehlt(a[k][i], r) for a, wer in zip(v['abende'], VOGELREDEN, strict=True) for k, r in zip(('vor', 'gut', 'schlecht'), wer)]
    z += [erzaehlt(x[i], r) for x, r in zip(v['morgen']['text'], ('federlein', 'kasimir'), strict=True)]
    z += [erzaehlt(x[i], 'federlein' * len(ZITAT.findall(x[i]))) for x in v['saetze']['fast']]
    blatt = [x[i] for a in ('zeitung ruhig', 'zeitung dieb', 'zeitung sprung') for x in v['saetze'][a]]
    blatt += [t['vog_fehlt'].replace('{stadt}', s['name'][i]).replace('{was}', s['beute']['name'][i]) for s in staedte]
    blatt += [t[f'vog_s_{x}'] for x in ('nebel', 'bahn', 'schiff', 'nachtzug', 'nirgends', 'sprung')]
    blatt += [t['vog_s_richtung'].replace('{richtung}', t[f'els_{r}']) for r in ('nord', 'nordost', 'ost', 'suedost', 'sued', 'suedwest', 'west', 'nordwest')]
    blatt += [t['vog_vorhersage'].replace('{was}', t[f'vog_w_{x}_text']) for x in ('sturm', 'schnee', 'nebel', 'mond')]
    return {'vogelfrei': z + [('emil', x, rolle['emil'], []) for x in dict.fromkeys(blatt)]}


def vogelfrei(repo, arbeit):
    """Die Stimmen von Vogelfrei."""
    bandtexte(arbeit, vogelzeilen(repo))


# „Der Butler war’s!“: Madame Contenance ruft durchs Haus, wer hinter der Tür redet, weiß nicht, dass jemand zuhört.
BUTLER = {
    '': [None, 0], 'contenance': ['vera', -1], 'zeigefinger': ['paul', -1, 'alt'], 'anselm': ['george', -0.5, 'nah'], 'graefin': ['jane', -2, 'alt'], 'oberst': ['michael', -2.5, 'alt'],
    'klarblick': ['anna', 0], 'funke': ['charles', 1.5], 'tuer': ['azelma', 0, 'wand'],
}
# Wer die Anführungen spricht, je Abend der Reihe nach: davor, gelungen, danebengegangen. Dann der Schluss, Absatz für Absatz.
BUTLERREDEN = [
    ('contenance contenance', 'zeigefinger', 'graefin'), ('', 'zeigefinger', 'oberst'), ('', '', ''), ('funke', '', 'funke'), ('', 'anselm', ''), ('klarblick', 'klarblick klarblick', ''),
    ('', '', ''), ('', '', ''), ('anselm anselm', '', ''), ('zeigefinger', 'zeigefinger', 'zeigefinger'), ('', '', 'contenance'), ('', '', ''),
]
BUTLERSCHLUSS = ('', 'zeigefinger zeigefinger', '', 'du du anselm du du', 'zeigefinger')


def butlerzeilen(repo):
    """„Der Butler war’s!“ (content/butler): die zwölf Abende und das Ende, die gerufenen Befehle, und was man hinter der Tür erlauscht."""
    v, i = json.loads((repo / 'content/butler/vorrat.json').read_text()), 0 if KURZ == 'de' else 1
    rolle = {k: [r[0] or STIMME, *r[1:]] for k, r in BUTLER.items()}

    def erzaehlt(text, reden):
        # Was man selbst sagt, liest der Erzähler.
        reden = [w.replace('du', '') for w in reden.split()]
        assert len(reden) == len(ZITAT.findall(text)), text
        return ('', text, rolle[''], [rolle[w] for w in reden])

    z = [erzaehlt(a[k][i], r) for a, wer in zip(v['abende'], BUTLERREDEN, strict=True) for k, r in zip(('vor', 'gut', 'schlecht'), wer)]
    z += [erzaehlt(t[i], r) for t, r in zip(v['schluss']['text'], BUTLERSCHLUSS, strict=True)]
    z += [('contenance', a['befehl'][i], rolle['contenance'], []) for a in v['aufgaben'].values()]
    return {'butler': z + [('tuer', t[i], rolle['tuer'], []) for t in v['worte']['lauschen']]}


def butler(repo, arbeit):
    """Die Stimmen von „Der Butler war’s!“."""
    bandtexte(arbeit, butlerzeilen(repo))


ZAPF = ['mary', -2, 'telefon', 'alt']


# Friedel Dietrich, bald achtzig, war eine sehr höfliche Einbrecherin: warm, trocken, nie in Eile. In der Küche ganz nah, nachts am Funkgerät.
FRIEDEL = ['azelma', -3, 'alt', 'nah']
# Bei wem sie eingebrochen ist, in der Reihenfolge der Nächte.
WIRTE = [['paul', -2.5], ['george', 0.5], ['eve', -1.5], ['jane', 0.5], ['charles', -1], ['michael', 1], ['george', -2.5], ['mary', 0], ['fantine', 1], ['michael', -2, 'alt'], ['charles', 1], ['paul', -1, 'alt']]


def rueckwaertszeilen(repo):
    """Einbruch rückwärts (content/rueckwaerts): `rueckwaerts` ist Oma, in der Küche und am Funkgerät, und wer die Zeitung vorliest.
    `rueckwaerts_haus` sind die Leute, die nachts wach werden oder ans Telefon gehen. Was man selbst antwortet, liest man selbst."""
    v, i = json.loads((repo / 'content/rueckwaerts/vorrat.json').read_text()), 0 if KURZ == 'de' else 1
    funk, r = [*FRIEDEL[:3], 'funk'], v['rahmen']

    def oma(*texte, rolle=FRIEDEL):
        return [('oma', x, rolle, []) for x in texte]

    haupt = []
    for n, nacht in enumerate(v['naechte']):
        haupt += oma(*(x[i] for x in nacht['vor']), *(s['text'][i] for s in nacht['stationen']), nacht['da'][i], *(x[i] for x in nacht['warum']), nacht['foto'][i], r['mann'][n][i])
        haupt += [('bote', x[i], ['eponine', -2], []) for x in nacht['morgen']]
    haupt += oma(*(x[i] for k in ('tag_vor', 'tag_da', 'frei_vor', 'probe_vor') for x in r[k]), r['wo_uebung'][0][i].split('. ')[-1], *(a['text'][i] for a in v['auftraege']), *(o['text'][i] for orte in v['orte'].values() for o in orte))
    haupt += [('bote', x[i], ['eponine', -2], []) for x in r['tag_morgen']]
    # Beim Foto füllt sie Platz, Ding und Muster selbst ein: jeder Satz mit allem, was es gibt.
    werte = {k: [x[i] for x in v[k].values()] for k in ('platz', 'ding', 'muster')}
    for saetze in v['oma'].values():
        for s in saetze:
            alle = [s[i]]
            for k, liste in werte.items():
                alle = [a.replace('{' + k + '}', w) for a in alle for w in (liste if '{' + k + '}' in a else ['']) if '{muster}' not in s[i] or w != v['ding']['leer'][i]]
            haupt += oma(*(a[0].upper() + a[1:] for a in alle), rolle=funk)
    haupt += oma(*(x[i] for x in r['ruhe']), rolle=funk)
    # Spielt sie die andere Hälfte, ruft sie auch die kurzen Worte, sagt die Frage aus dem Hörer durch und liest vor, was an der Wand hängt.
    haupt += oma(*(x[i] for k, x in v['rufe'].items() if not k.endswith('_lesen')), *(x[i] + '?' for x in v['platz'].values()), rolle=funk)
    haupt += oma(*(x[i] for g in v['gespraeche'].values() for x in (*(f['frage'] for f in g['fragen']), *(d['text'] for d in g['dinge']))), rolle=funk)

    haus = [(f'wirt{n}', x[i], [*rolle, 'leise'], []) for n, rolle in enumerate(WIRTE) for w in v['wach'] for x in (w['frage'], *(a['dann'] for a in w['antworten']))]
    for n, nacht in enumerate(v['naechte']):
        if g := nacht.get('gespraech'):
            haus += [(f"wirt{nacht['gesicht']}", f['frage'][i], [*WIRTE[nacht['gesicht']], 'telefon'], []) for f in v['gespraeche'][g]['fragen']]
    return {'rueckwaerts': haupt, 'rueckwaerts_haus': haus}


def rueckwaerts(repo, arbeit):
    """Die Stimmen zu Einbruch rückwärts."""
    bandtexte(arbeit, rueckwaertszeilen(repo))


def maulwurfzeilen(repo):
    """Maulwurf im Haus (content/maulwurf): was die Nachtzentrale durchs Telefon sagt. Alles andere liest und redet der Tisch."""
    v = json.loads((repo / 'content/maulwurf/vorrat.json').read_text())
    return [('zapf', x, ZAPF) for x in dict.fromkeys(x[KURZ] for liste in v['zentrale'].values() for x in liste)]


def maulwurf(repo, arbeit):
    """Was Notburga Zapf in der Nacht durchgibt."""
    z = maulwurfzeilen(repo)
    alle = {'kapitel/maulwurf': {f'rede|{wer}|{i}|{json.dumps(r)}': t for i, (wer, t, r) in enumerate(z)}}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print('maulwurf', len(z), 'Zeilen,', sum(len(t.split()) for _, t, _ in z), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


def buerostimme(wer):
    """Wer ins Büro kommt, klingt wie zuletzt in der langen Geschichte, nur nie durchs Telefon."""
    k = BESETZUNG['kapitel']
    folge = [k['buero'], k['*'], *(k.get(f'geschichte_{n:02}', {}) for n in range(24, 0, -1))]
    return next(([x for x in liste[wer] if x not in ('telefon', 'atem')] for liste in folge if wer in liste), None)


def buerozeilen(repo):
    """„Dein Büro“ (content/buero/besuche.json), je Band (wer oder '', Text, Rolle, Rollen der Anführungen): `buero`, was die Hausleute zwischendurch
    sagen und sich wünschen, und `buero_besuch`, wer klopft. Die eigenen Antworten liest man selbst."""
    b, n = json.loads((repo / 'content/buero/besuche.json').read_text()), 1 if KURZ == 'de' else 2

    def zeilen(kennung, saetze):
        for z in saetze or ():
            if z[0] == 'du':
                continue
            reden = []
            if not z[0]:
                reden = [next((buerostimme(q['wer']) for q in KAPITELZITATE.get(kennung, ()) if q['de'] in rede), None) for rede in ZITAT.findall(z[1])]
            yield z[0] or '', z[n], buerostimme(z[0]) if z[0] else [STIMME, 0], reden if any(reden) and len(reden) == len(ZITAT.findall(z[n])) else []

    alltag = [z for p in b['leute'].values() for a in p.get('alltag', ()) for z in zeilen('buero', a['saetze'])]
    wunsch = [(w['wer'], w[x][n - 1], buerostimme(w['wer']), []) for w in b['wuensche'] for x in ('bitte', 'dank')]
    besuch = [z for v in b['besuche'] for liste in (v['saetze'], *(a['saetze'] for a in v['antworten'])) for z in zeilen('buero_besuch', liste)]
    return {'buero': alltag + wunsch, 'buero_besuch': besuch}


def buero(repo, arbeit):
    """Alles, was in deinem Büro gesagt wird."""
    bandtexte(arbeit, buerozeilen(repo))


def stadtzeilen(repo):
    """Die freie Altstadt und die Beschattungen, je Band (wer oder '', Text, Rolle, Rollen der Anführungen). Dieselben Leute
    klingen in beiden gleich (Besetzung `altstadt`). Zeilen, in die das Spiel erst etwas einsetzt (`{wo}`), und Geständnisse der
    kleinen Fälle, die jede Person treffen können, bleiben Text."""
    ordner = '' if KURZ == 'de' else 'en/'
    stadt, auftraege = (json.loads((repo / f'content/{w}/{ordner}{d}.json').read_text()) for w, d in (('altstadt', 'stadt'), ('beschattung', 'auftraege')))
    rolle = BESETZUNG['kapitel']['altstadt']
    knoepfe = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())

    def geh(x, leute, klient=(), fragt=None):
        if isinstance(x, list) and len(x) in (2, 3) and all(isinstance(t, str) or t is None for t in x) and x[0] in leute and x[1] not in leute:
            for wer in klient if x[0] == 'klient' else [x[0]]:
                if '{' not in x[1]:
                    reden = [] if wer else [next((rolle[q['wer']] if isinstance(q['wer'], str) else q['wer'] for q in KAPITELZITATE['altstadt'] if q[KURZ] in rede), None) for rede in ZITAT.findall(x[1])]
                    yield wer, x[1], rolle[wer] if wer else [STIMME, 0], reden if any(reden) else []
        elif isinstance(x, dict):
            klient, fragt = x.get('klient', klient), x.get('wer', fragt)
            for k, v in x.items():
                if k == 'frage' and isinstance(v, str) and 'antworten' in x and 'art' in x:
                    n = len(ZITAT.findall(v))
                    yield '', v, [STIMME, 0], [rolle.get(fragt)] * n if n and fragt in rolle else []
                elif k == 'orte' and isinstance(v, dict) and 'art' in x:
                    yield from (('', t, [STIMME, 0], []) for t in v.values() if isinstance(t, str))
                elif k == 'sagt' and isinstance(v, str) and x.get('_wer') in rolle:
                    yield x['_wer'], v, rolle[x['_wer']], []
                else:
                    yield from geh(v, leute, klient, fragt)
        elif isinstance(x, list):
            for v in x:
                yield from geh(v, leute, klient, fragt)

    def murmeln(x, wer=None):
        """Wer unterwegs etwas vor sich hin sagt, steht erst eine Ebene höher."""
        if isinstance(x, dict):
            wer = x['id'] if 'look' in x else wer
            if 'sagt' in x:
                x['_wer'] = wer
            for v in x.values():
                murmeln(v, wer)
        elif isinstance(x, list):
            for v in x:
                murmeln(v, wer)

    murmeln(auftraege)
    zeugen = [(wer, t, rolle[wer], []) for wer, b in stadt['steckbriefe'].items() for art in ('zeuge', 'nein', 'ja') for t in b[art] if '{' not in t]
    falsch = [(wer, t, rolle[wer], []) for f in stadt['fundsachen'] for wer, t in f.get('falsch', {}).items()]
    # Was man sich ansieht, liest der Erzähler. Wer nur vorbeigeht, hat eine von vier Stimmen.
    gesehen = [('', t if isinstance(t, str) else t['text'], [STIMME, 0], []) for k in ('dinge', 'tiere') for x in stadt[k] for t in x['texte']]
    gesehen += [('', t, [STIMME, 0], []) for t in (*(f['text'] for f in stadt['fundsachen']), *(k['satz'] for k in stadt['kalender']), *(knoepfe[f'altstadt_{k}'] for k in ('willkommen', 'es_daemmert', 'es_wird_nacht')))]
    vorbei = [(wer, t, rolle[wer], []) for t in stadt['passanten'] for wer in rolle if wer.startswith('passant_')]
    menschen = {'', 'klient', *(p['id'] for p in stadt['leute'])}

    def dazu(datei):
        weg = repo / f'content/altstadt/{ordner}{datei}.json'
        return json.loads(weg.read_text()) if weg.exists() else None

    brett, kanal = [], []
    if schach := dazu('schach'):
        # `>` fragt man selbst, `#` sieht man.
        for g in schach['gegner']:
            for t in (t for v in g.values() if isinstance(v, list) for satz in v for t in ([satz] if isinstance(satz, str) else satz)):
                if not t.startswith('>'):
                    brett.append(('', t[2:]) if t.startswith('# ') else (g['id'], t))
        brett += [('timo', t) for t in schach['lehre'].values()]
        h = schach['heft']
        brett += [(h['wer'], t) for k in ('start', 'richtig', 'falsch') for t in h[k]] + [(h['wer'], h[k]) for k in ('vierzehn', 'fertig')]
    if boule := dazu('boule'):
        # Emils zwölf Würfe liest er selbst vor, auch was auf der Rückseite steht.
        for g in boule['gegner']:
            for s in (s for v in g.values() if isinstance(v, list) for satz in v for s in ([satz] if isinstance(satz, str) else satz)):
                if not s.startswith('>'):
                    brett.append(('', s[2:]) if s.startswith('# ') else (g['id'], s))
        brett += [('emil', k[x]) for k in boule['kunst'] for x in ('text', 'rueck')]
        brett += [('', t) for t in (boule['kiste'], boule['platz'], boule['karten'], *boule['brief'].split('\n\n'), *(s['text'] for s in boule['sets']), *(knoepfe['boule_kugeln_neu'].replace('{name}', s['name']) for s in boule['sets']))]
    if k := dazu('kanal'):
        kanal = [*(k[x] for x in ('schild', 'wieder', 'leer', 'fertig')), *(f['text'] for g in k['sammlungen'] for f in g['funde']), *(t for x in k['schrott'] for t in x['texte'])]
        kanal += [*(x['text'] for w in ('laterne', 'verein') for x in k[w]), k['kassette']['text'], *k['kassette']['blatt'], k['kassette']['ende'], k['kleid']['text']]
    neues = [(wer, t, rolle[wer] if wer else [STIMME, 0], []) for wer, t in brett] + [('', t, [STIMME, 0], []) for t in kanal]
    return {
        'altstadt': [*geh([stadt[k] for k in ('leute', 'fundsachen', 'gefallen', 'vorfaelle')], menschen), *zeugen, *falsch, *gesehen, *vorbei, *neues],
        'beschattung': list(geh(auftraege['auftraege'], {'', *(p['id'] for a in auftraege['auftraege'] for p in a['leute'])})),
    }


def stadt(repo, arbeit):
    """Alles, was in der freien Altstadt und bei den Beschattungen gesagt wird."""
    bandtexte(arbeit, stadtzeilen(repo))


def einsatzzeilen(repo):
    """Die Nachteinsätze liest der Erzähler: den Auftrag, was man findet, was daraus wird und wie es ausgeht."""
    ordner = '' if KURZ == 'de' else 'en/'
    alle = []
    for f in sorted((repo / 'content/einsaetze').glob('*.json')):
        if f.name == 'index.json':
            continue
        for e in json.loads((repo / f'content/einsaetze/{ordner}{f.name}').read_text())['einsaetze']:
            alle += e['auftrag'] if isinstance(e['auftrag'], list) else [e['auftrag']]
            alle += [s['text'] for s in e.get('verschlossen', {}).values() if s.get('text')]
            for a in e['aufgaben']:
                alle += [a['text'], *(o['folge'] for o in a.get('wahl', {}).get('optionen', []))]
            alle += [x['text'] for x in e.get('funde', [])]
            for ende in ('gut', 'gesehen'):
                alle += e['ende'][ende] if isinstance(e['ende'][ende], list) else [e['ende'][ende]]
    alle.append(json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())['einsatz_gewarnt'])
    return {'einsaetze': [('', t, [STIMME, 0], []) for t in alle]}


def romanzeilen(repo, name='roman'):
    """Der Fortsetzungsroman [name] in jeder Fassung, die er haben kann. Die Leser lesen ihre Briefe selbst vor, die Autorin sagt, was
    sie davon hält. Vor einer Lücke hört der Erzähler auf (Text bis zur Lücke mit `…`), bis ein Wort eingesetzt ist."""
    r, rolle = json.loads((repo / f'content/zeitung/{name}.json').read_text()), BESETZUNG['kapitel']['zeitung']
    stelle, loch = re.compile(r'\{(\w+)(?:\.(\d))?\}'), re.compile(r'\[(\w+)\]')
    formen = {w: x[KURZ] for w, x in r['worte'].items()}

    def fassungen(text):
        namen = sorted({m[0] for m in stelle.findall(text)})
        for wahl in itertools.product(range(3), repeat=len(namen)):
            w = dict(zip(namen, wahl))

            def setze(m):
                f = formen[m[1]][w[m[1]]]
                wort = f[int(m[2] or 1) - 1]
                return wort[0].upper() + wort[1:] if re.search(r'(^|[.!?:]\s+)[„“]?$', text[:m.start()]) else wort
            yield stelle.sub(setze, text)

    erzaehlt, gesagt = [], [('redaktion', r['vorwort'][KURZ])]
    for t in r['teile']:
        erzaehlt.append(t['titel'][KURZ])
        gesagt += [('autorin', x[KURZ]) for x in t.get('notiz', {}).values()]
        gesagt += [(k, x[KURZ]) for k, x in t.get('brief', {}).items()]
        for a in t['absaetze']:
            for x in fassungen(a[KURZ]):
                if m := loch.search(x):
                    erzaehlt += [x[:m.start()].rstrip() + ' …', *(x[:m.start()] + f[0] + x[m.end():] for f in formen[m[1]])]
                else:
                    erzaehlt.append(x)
    for art in ('dank', 'vergessen'):
        gesagt += [(k, x[KURZ]) for k, liste_ in r[art].items() for x in liste_]
    return {f'zeitung_{name}': [('', t, [STIMME, 0], []) for t in erzaehlt] + [(k, t, rolle[k], []) for k, t in gesagt]}


def krimizeilen(repo, zeige=False):
    """Die Wochenkrimis aus Kleinwinkel. Der Erzähler liest, und wer etwas sagt, sagt es selbst: Frau Kiebitz, Wachtmeister Sturm,
    der Bürgermeister und die Verdächtigen (Stimme nach dem Foto). Wer dran ist, steht im deutschen Text hinter der Rede
    („…“, sagte Frau Kiebitz); die englische Fassung hat dieselben Reden in derselben Reihenfolge."""
    faelle, fest, alle = json.loads((repo / 'content/zeitung/krimi.json').read_text()), BESETZUNG['kapitel']['krimi'], []
    de, en = re.compile('„[^“]*“'), re.compile('“[^”]*”')
    for f in faelle:
        leute = {'Frau Kiebitz': ('w', fest['kiebitz']), 'Wachtmeister Sturm': ('m', fest['sturm']), 'er Wachtmeister': ('m', fest['sturm']), 'er Bürgermeister': ('m', fest['buergermeister'])}
        zahl = {'m': 0, 'w': 0}
        for w in f['wer']:
            look, name = w['look'], w['de'][0]
            g = look['gender']
            stimme, ton = fest[g][zahl[g] % len(fest[g])]
            zahl[g] += 1
            grau = look['hair'].lower() in ('#8d8a88', '#cfcac2', '#b9b5ae')
            rolle = [fest['kind'], 3] if look.get('build') == 'child' else [stimme, ton - (1.5 if grau else 0), *(['alt'] if grau else [])]
            for k in (name, name.split()[-1]):
                leute.setdefault(k, (g, rolle))
        for t in f['teile']:
            text, reden, zuletzt, ende = t['de'], [], None, 0
            for m in de.finditer(text):
                davor, danach = text[:m.start()], text[m.end():m.end() + 60]
                wer = None
                if a := re.match(r',?\s*(?:und )?[a-zäöüß]+ (?:nur |dann |leise |laut )?(er|sie|(?:der |die |das )?[A-ZÄÖÜ]\w+(?: [A-ZÄÖÜ]\w+)?)\b', danach):
                    n, verb = a[1], re.match(r',?\s*(?:und )?([a-zäöüß]+)', danach)[1]
                    if verb in ('wurde', 'hieß', 'stand') or verb.endswith('en'):
                        pass
                    elif n in ('er', 'sie'):
                        g = 'm' if n == 'er' else 'w'
                        letzte = max(((davor.rfind(k), k) for k, (h, _) in leute.items() if h == g), default=(-1, None))
                        # „Der Dirigent nahm einen Kochlöffel“: jemand ohne Namen.
                        fremd = re.findall(r'(?:Der|Ein) [A-ZÄÖÜ]\w+|(?:Die|Eine) [A-ZÄÖÜ]\w+in\b', re.split(r'(?<=[.!?“]) ', davor.strip())[-1])
                        ist = leute[letzte[1]][1] if letzte[0] >= 0 else None
                        wer = fest['fremd'][g] if fremd and not any(k in fremd[-1] for k in leute) else ist or (fest['kiebitz'] if g == 'w' else fest['fremd']['m'])
                    else:
                        treffer = [k for k in leute if k in n or n in k]
                        wer = leute[treffer[0]][1] if treffer else fest['fremd']['w' if n.startswith('die ') or n.endswith('in') else 'm'] if n[:3] in ('der', 'die', 'das') else None
                elif a := re.search(r'([A-ZÄÖÜ]\w+ [A-ZÄÖÜ]\w+) [a-z]+: $', davor):
                    wer = leute.get(a[1], (0, None))[1]
                elif zuletzt and re.fullmatch(r'[^„“:]{0,48}[.,]\s*', text[ende:m.start()]):
                    wer = zuletzt
                zuletzt, ende = wer, m.end()
                reden.append(wer)
                if zeige:
                    print(f"{(wer or ['-'])[0]:8} …{davor[-46:]}{m[0][:44]}|{danach[:34]}")
            passt = len(en.findall(t['en'])) == len(reden)
            alle.append(('', t[KURZ], [STIMME, 0], reden if any(reden) and (KURZ == 'de' or passt) else []))
    return {'zeitung_krimi': alle}


def vorlesen(repo, arbeit):
    """Was sich im Spiel vorlesen lässt: die Nachteinsätze, der Fortsetzungsroman und die Wochenkrimis der Zeitung."""
    bandtexte(arbeit, einsatzzeilen(repo) | romanzeilen(repo) | krimizeilen(repo))


def roman(repo, arbeit, name='roman2'):
    """Ein einzelner Fortsetzungsroman der Zeitung."""
    bandtexte(arbeit, romanzeilen(repo, name))


# Wo man lieber etwas tut, als zu fragen („Du setzt dich dazu.“), liest es der Erzähler.
TUT_ES = re.compile(r'Du (legst|ziehst die Schuhe|wartest|nickst|stellst|setzt|schiebst|siehst|bleibst|nimmst|gibst|hockst|sagst nichts|bist auch still|stehst da|trinkst|greifst|zeigst|schlägst|gießt)\b')


# Die eigene Stimme: So klingt, wen man selbst spielt. Zur Wahl stehen die Namen in der Besetzung unter `ich`.
def eigene_zeilen(repo):
    """Was man selbst sagt, je Band der Stelle, an der man es sagt: Kapitel (auch die Fragen in den Gesprächen), Altstadt,
    Beschattungen und Gericht. Dazu, ob es stattdessen der Erzähler liest. Zeilen, in die das Spiel erst etwas einsetzt, bleiben Text."""
    baender = {}

    def dazu(band, text, erzaehlt=False):
        if text and '{' not in text and re.search(r'\w', text):
            baender.setdefault(band, {}).setdefault(text, erzaehlt)

    def geh(band, x, n=1):
        if isinstance(x, list):
            if len(x) > 1 and x[0] in ('ich', 'du') and isinstance(x[1], str):
                dazu(band, x[n if n < len(x) else 1])
            for y in x:
                geh(band, y, n)
        elif isinstance(x, dict):
            for y in x.values():
                geh(band, y, n)

    for k, _, tafelname in ermittlungen(repo):
        tafel = json.loads((repo / f'content/sprachen/{KURZ}/{tafelname}.json').read_text())['texte'] if KURZ != 'de' else {}
        for _, wer, text in (*kapitelzeilen(k), *griffzeilen(k)):
            if wer == 'ich':
                dazu(k['id'], tafel.get(text, None if tafel else text))
        for g in k.get('gespraeche', ()):
            for t in g.get('themen', ()):
                erste = next(iter(t.get('zeilen') or ()), None)
                if t.get('frage') and not (isinstance(erste, dict) and erste.get('wer') == 'ich'):
                    dazu(k['id'], tafel.get(t['frage'], None if tafel else t['frage']), k['akte'] in ('blue_palm', 'sendeschluss') and bool(TUT_ES.match(t['frage'])))
    # Beim Befragen, in den Kapiteln und an den Krimiabenden, sucht man den richtigen Ton.
    for k, _, tafelname in (*ermittlungen(repo), *abende(repo)):
        tafel = json.loads((repo / f'content/sprachen/{KURZ}/{tafelname}.json').read_text())['texte'] if KURZ != 'de' else {}
        for r in k.get('raetsel', ()):
            if (h := r.get('szene') or {}).get('handgriff') == 'befragen':
                for a in (a for s in h.get('schritte', ()) for a in s.get('antworten', ()) if a.get('text')):
                    dazu(k['id'], tafel.get(a['text'], None if tafel else a['text']))
    ordner = '' if KURZ == 'de' else 'en/'
    for band, datei in (('altstadt', 'altstadt/{}stadt'), ('altstadt', 'altstadt/{}schach'), ('altstadt', 'altstadt/{}boule'), ('beschattung', 'beschattung/{}auftraege')):
        d = json.loads((repo / f'content/{datei.format(ordner)}.json').read_text())
        geh(band, d)
        for g in d.get('gegner', ()):
            # `>` fragt man beim Schach und beim Boule selbst.
            for s in (s for v in g.values() if isinstance(v, list) for satz in v for s in ([satz] if isinstance(satz, str) else satz)):
                if isinstance(s, str) and s.startswith('>'):
                    dazu(band, s[1:].strip())
    knoepfe = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())
    dazu('altstadt', knoepfe['altstadt_gehoert_ihnen'])
    # Damit stellt sich die Stimme im Profil vor.
    dazu('probe', knoepfe['stimme_probe'])
    # Zwischenrufe (`Eigenrufe`), durch | getrennt.
    for ruf in (s for k, v in knoepfe.items() if k.startswith('rufe_') for s in v.split('|')):
        dazu('rufe', ruf)
    # Im Büro und vor Gericht stehen beide Sprachen nebeneinander.
    geh('buero', json.loads((repo / 'content/buero/besuche.json').read_text()), 1 if KURZ == 'de' else 2)
    for f in sorted((repo / 'content/verhandlung').glob('*.json')):
        if f.stem != 'index':
            geh(f'gericht_{f.stem}', json.loads(f.read_text()), 1 if KURZ == 'de' else 2)
    return baender


def eigene(repo, arbeit, stimme, *nur):
    """Die eigene Stimme `hell` oder `dunkel`. Im Band fehlt nichts: Was schon gesprochen ist, steht nicht in der Liste."""
    rolle, alle = BESETZUNG['ich'][stimme], {}
    for band, texte in eigene_zeilen(repo).items():
        name = f'ich_{stimme}.{band}'
        da = bandinhalt(bandort(repo, name))
        fehlt = [x for x in texte if str(pruefsumme(f'ich: {x}')) not in da]
        if fehlt and (not nur or band in nur):
            alle[f'kapitel/{name}'] = {'|'.join(['rede', 'ich', str(i), json.dumps([STIMME, 0] if texte[x] else rolle)]): x for i, x in enumerate(fehlt)}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print(len(alle), 'Bänder,', sum(map(len, alle.values())), 'Zeilen,', sum(len(x.split()) for t in alle.values() for x in t.values()), 'Wörter,', len(liste(arbeit)), 'Abschnitte')


def bandtexte(arbeit, baender):
    """Schreibt die Liste für Bänder aus (wer, Text, Rolle, Rollen der Anführungen)."""
    alle = {}
    for band, z in baender.items():
        t, schon = alle.setdefault(f'kapitel/{band}', {}), set()
        for wer, text, rolle, reden in z:
            if not rolle:
                print('ohne Stimme:', wer)
            elif (wer, text) not in schon:
                schon.add((wer, text))
                t['|'.join(['rede', wer, str(len(t)), json.dumps(rolle), *map(json.dumps, reden)])] = text
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a.split('/')[1]: f"{len(t)} Zeilen, {sum(len(x.split()) for x in t.values())} Wörter" for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def gerichtszeilen(repo, akte):
    """„Vor Gericht“ (content/verhandlung/<akte>.json): (Stelle, Person oder '', Text, Rolle, Rollen der Anführungen). Die eigenen Worte sagt niemand,
    die liest man selbst. Wer aus den Kapiteln kommt, klingt wie dort, Gericht und Anklage stehen in der Besetzung unter `gericht_<akte>`."""
    v, kennung = json.loads((repo / f'content/verhandlung/{akte}.json').read_text()), f'gericht_{akte}'
    aus = {wer: x.get('aus') for wer, x in v['leute'].items()}
    rolle = lambda wer: besetzt(kennung, akte, wer) or (besetzt(aus[wer][0], akte, aus[wer][1]) if aus.get(wer) else None)
    namen, n = leute(repo)[akte], 0 if KURZ == 'de' else 1
    texte = json.loads((repo / f'lib/l10n/app_{KURZ}.arb').read_text())

    def redner(text, davor):
        """Wer die Anführungen im Erzähltext spricht: Steht jemand von der Bank auf, seine Stimme, sonst wie in den Kapiteln."""
        sitz = next((x for x in v['stuehle'] if x['name'][0] in text), None)
        wer = sprecher(text, namen, None, davor) if not sitz else [f"bank_{sitz['look'].get('gender', 'm')}"] * len(ZITAT.findall(text))
        for i, rede in enumerate(ZITAT.findall(text)):
            for z in KAPITELZITATE.get(kennung, ()):
                if 'wer' in z and z['de'] in rede and z.get('im', '') in text:
                    wer[i] = z['wer']
                    break
        return wer

    def anders(text):
        """Eine einzelne Zeile, die jemand anders sagt als sonst, etwa ohne Zahnweh (`zeile` in kapitelzitate.json)."""
        return next((z['zeile'] for z in KAPITELZITATE.get(kennung, ()) if 'zeile' in z and z['de'] in text), None)

    def zeilen(wo, liste):
        davor = []
        for wer, *t in liste or ():
            if wer != 'ich':
                reden = [rolle(p) if p else None for p in redner(t[0], davor[-6:])] if not wer else []
                yield wo, wer or '', t[n], [STIMME, 0] if not wer else anders(t[0]) or rolle(wer), reden if any(reden) and len(ZITAT.findall(t[n])) == len(reden) else []
            davor.append((wer or '', t[0]))

    for szene in v['szenen'].values():
        yield from zeilen('szene', szene)
    yield from zeilen('szene', [(None, texte[f'gericht_{x}'], texte[f'gericht_{x}']) for x in ('verteilt', 'weitergeht')])
    for h in v['halbe']:
        yield from zeilen('punkt', [*h['auftakt'], ('anklage', *h['satz']), ('anklage', *h['falsch'])])
        for a in h['antworten']:
            yield from zeilen('punkt', a['zeilen'])
    for z in v['zeugen']:
        yield from zeilen('zeuge', z['auftakt'])
        for f in z['fragen']:
            yield from zeilen('zeuge', f['zeilen'])
    for x in v['saetze'] + v['urteile']:
        yield from zeilen('schluss', x['zeilen'])


def gericht(repo, arbeit, *nur):
    """Die Verhandlungen, je Akte ein Band `gericht_<akte>`."""
    alle = {}
    for akte in nur or [f.stem for f in sorted((repo / 'content/verhandlung').glob('*.json')) if f.stem != 'index']:
        t = alle.setdefault(f'kapitel/gericht_{akte}', {})
        for wo, wer, text, rolle, reden in gerichtszeilen(repo, akte):
            if not rolle:
                print('ohne Stimme in', akte, wer)
            elif text not in {x for k, x in t.items() if k.split('|')[1] == wer}:
                t['|'.join([wo, wer, str(len(t)), json.dumps(rolle), *map(json.dumps, reden)])] = text
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a.split('/')[1]: f"{len(t)} Zeilen, {sum(len(x.split()) for x in t.values())} Wörter" for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def am_stueck(zeilen):
    """Die Zeilen eines Blatts als ein Text, wie `Poststimme.amStueck` in der App: Nur wo ein neuer Satz beginnt, kommt ein Punkt dazwischen."""
    text = zeilen[0]
    for z in zeilen[1:]:
        text += ('. ' if re.search(r'\w$', text) and z[0].isupper() else ' ') + z
    return text


def post(repo, arbeit, *nur):
    """Die Zustellungen (content/geschichte/zustellungen.json), je Akte ein Band `post_<akte>`: Der Erzähler liest den Zettel mit der Hälfte,
    das ganze Blatt spricht, wer es geschrieben hat, und die Antwort, wer sie schickt (Besetzung unter `post`)."""
    tafel = json.loads((repo / f'content/sprachen/{KURZ}/geschichte.json').read_text())['texte'] if KURZ != 'de' else {}
    alle, personen, k = {}, leute(repo)['geschichte'], {'id': 'post', 'akte': 'geschichte'}
    for nummer, f in enumerate(json.loads((repo / 'content/geschichte/zustellungen.json').read_text())['faelle']):
        if nur and f['nach'] not in nur:
            continue
        t = alle.setdefault(f"kapitel/post_{f['nach']}", {})
        ganz, antwort = BESETZUNG['post'][f['id']]
        stuecke = [('zettel', [STIMME, 0], z) for z in f['zeilen']] + [('halb', [STIMME, 0], [x['text'] for x in f['halb']]), ('ganz', ganz, [x['text'] for x in f['ganz']])]
        for art, rolle, text in stuecke + [('antwort', antwort, z) for z in f['antwort']['zeilen']]:
            reden = rollen_der_reden(k, text, personen, None, []) if art == 'zettel' else []
            # Was auf der Rückseite steht, hat jemand geschrieben, den man nie sieht: jedes Mal eine andere Stimme, dicht am Ohr.
            for i, rede in enumerate(ZITAT.findall(text) if reden else ()):
                if 'Aufgabe ' in rede:
                    reden[i] = BESETZUNG['post']['aufgabe'][nummer % len(BESETZUNG['post']['aufgabe'])]
            text = am_stueck([tafel.get(z, z) for z in ([text] if isinstance(text, str) else text)])
            if any(reden) and len(ZITAT.findall(text)) != len(reden):
                print('Zahl der Reden weicht ab:', f['id'], text)
                reden = []
            t['|'.join([art, f"{f['id']}.{art}", str(len(t)), json.dumps(rolle), *(map(json.dumps, reden) if any(reden) else ())])] = text
        # Ein Tonband oder ein Funkgerät unter den Aufgaben bringt sein eigenes Band mit.
        for szene in (s['daten'].get('szene') or {} for s in f['schritte'] if 'daten' in s):
            for wo, wer, text in kapitelzeilen({'raetsel': [{'szene': szene}]}):
                if not wer:  # Morsezeichen
                    continue
                rolle = [*BESETZUNG['kapitel'][szene['kapitel']][wer][:2], TECHNIK[wo]]
                band = alle.setdefault(f"kapitel/{szene['kapitel']}", {})
                band['|'.join([wo, wer, str(len(band)), json.dumps(rolle)])] = tafel.get(text, text)
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a.split('/')[1]: f"{len(t)} Zeilen, {sum(len(x.split()) for x in t.values())} Wörter" for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


# Aussprache: So liest die Stimme Namen, die sie sonst verschluckt.
AUSSPRACHE = {
    # Kurbel und Klavier, Wien 1928.
    'Sárkány': 'Scharkahnj', 'Vilma': 'Wilma', 'Vilmas': 'Wilmas', 'Sá': 'Schah', 'Sár': 'Schahr', 'Sárk': 'Schark', 'Sárká': 'Scharka',
    'Can': 'Dschan', 'Cans': 'Dschans', 'Zeynep': 'Sejnep', 'Zeyneps': 'Sejneps', 'Rojda': 'Roschda', 'Rojdas': 'Roschdas',
    'Wojtek': 'Woitek', 'Wojteks': 'Woiteks', 'Kaan': 'Kahn', 'Kaans': 'Kahns', 'Tugba': 'Tuhba', 'Tugbas': 'Tuhbas', 'Diyar': 'Dijar', 'Diyars': 'Dijars',
    'Lejla': 'Leila', 'Tomasz': 'Tomasch', 'Zofia': 'Sofia', 'Clique': 'Klicke', 'Track': 'Träck', 'Trenchcoat': 'Trentschkoht', 'Tattoo': 'Tattu',
    # Blue Palm, Florida: Die Namen sind amerikanisch.
    'Viv': 'Wiff', 'Vivs': 'Wiffs', 'Lucky': 'Lacki', 'Luckys': 'Lackis', 'Dale': 'Dejl', 'Key': 'Kie', 'Honey': 'Hanni', 'Cop': 'Kopp', 'Evelyn': 'Ewelin', 'Dales': 'Dejls', 'Gus': 'Gass', 'Marcy': 'Marsi', 'Dottie': 'Dotti',
    'Lucero': 'Lussero', 'Blue': 'Bluh', 'Palm': 'Pahm', 'Houston': 'Juhsten', 'Police': 'Polihs', 'Nashville': 'Näschwill', 'Miami': 'Maiämi',
    'Lounge': 'Laundsch', 'Hotellounge': 'Hotellaundsch', 'Jukebox': 'Dschuhkbox',
    # Ravensmoor, Nachtexpress, Sendeschluss, Das rote Siegel.
    'Crane': 'Krejn', 'Patience': 'Passiangs', 'Aires': 'Eires', 'Ruby': 'Ruhbi', 'Rubys': 'Ruhbis', 'Lindqvist': 'Lindkwist', 'Lindqvists': 'Lindkwists',
    'Curie': 'Küri', 'Miroir': 'Miroar', 'Monsieur': 'Mössjö', 'Odile': 'Odihl', 'Marseille': 'Marsej', 'Cincinnati': 'Sinsinnati', 'G': 'Geh', 'L': 'Ell', 'T': 'Teh', 'W': 'Weh', 'F': 'Eff', 'Mademoiselle': 'Madmoasell', 'Claudine': 'Klodine', 'Jazz': 'Dschäss', 'Doc': 'Dock',
    # Letzter Tanz 1764, Venedig.
    'Ginevra': 'Dschinnewra', 'Ginevras': 'Dschinnewras', 'Leone': 'Le-one', 'Leones': 'Le-ones', 'Signor': 'Sinjor', 'Signora': 'Sinjora', 'Cembalo': 'Tschembalo', 'Cembalos': 'Tschembalos', 'Chioggia': 'Kiodscha',
    'Szabó': 'Sabo', 'Lafleur': 'Laflör', 'Chicago': 'Schikago', 'Vera': 'Wera', 'Veras': 'Weras', 'Voss': 'Foss', 'Ashcombe': 'Äschkomm', 'Harriet': 'Härriet',
}
# Dasselbe für englische Texte: deutsche und türkische Namen in englischer Lautung.
AUSSPRACHE_EN = {
    'Sárkány': 'Sharkanny', 'Sá': 'Shah', 'Sár': 'Shar', 'Sárk': 'Shark', 'Sárká': 'Sharka', 'Kment': 'Kaymment', 'Kratochwil': 'Kratokvill', 'Leni': 'Laynie',
    'Eusebio': 'Yoosebbio', 'Oreste': 'Orestay', 'Serafin': 'Serafeen', 'Leone': 'Layohnay', 'Signor': 'Seenyor', 'Signora': 'Seenyora', 'Beppe': 'Beppay', 'Tazio': 'Tatsio', 'Chioggia': 'Kyodja',
    'Cem': 'Jem', 'Zeynep': 'Zaynep', 'Rojda': 'Rozhda', 'Lejla': 'Layla', 'Rüdiger': 'Roodiger', 'Brändli': 'Brendly', 'Jutta': 'Yutta', 'Swantje': 'Svantya', 'Wojtek': 'Voytek',
    'Pawel': 'Pavel', 'Tomasz': 'Tomash', 'Harz': 'Harts', 'Merle': 'Merla', 'Szabó': 'Sabbo', 'Olli': 'Olly', 'Glück': 'Glook', 'Doktor': 'Doctor', 'Siegfried': 'Seegfreed', 'Kaan': 'Kahn', 'Nachtweih': 'Nahktvye', 'Winterfeld': 'Vinterfeld',
}

EINER = 'null ein zwei drei vier fünf sechs sieben acht neun zehn elf zwölf dreizehn vierzehn fünfzehn sechzehn siebzehn achtzehn neunzehn'.split()
ZEHNER = 'zwanzig dreißig vierzig fünfzig sechzig siebzig achtzig neunzig'.split()


def zahl(n):
    """Zahlwort bis 1999, Jahre als neunzehnhundert…; Ziffern allein liest die Stimme unsicher."""
    if n >= 100:
        return (zahl(n // 100) if n > 199 else 'ein') + 'hundert' + (zahl(n % 100) if n % 100 else '')
    if n == 1:
        return 'eins'
    if n < 20:
        return EINER[n]
    return (EINER[n % 10] + 'und' if n % 10 else '') + ZEHNER[n // 10 - 2]


def gesprochen(text):
    """Der Text, wie ihn die Stimme bekommt."""
    t = re.sub(r'[„“‚‘"]', '', text).replace(ATEM, ' ').replace(' – ', ', ').replace('–', ', ').replace('…', '.').replace(' €', ' Euro')
    if KURZ == 'de':
        t = re.sub(r'\b(\d\d?):(\d\d)\b', lambda m: zahl(int(m[1])) + ' Uhr' + (' ' + zahl(int(m[2])) if int(m[2]) else ''), t)
        t = re.sub(r'\b(\d+) Std\.', lambda m: 'eine Stunde' if m[1] == '1' else m[1] + ' Stunden', t)
        t = re.sub(r'\b\d{1,4}\b', lambda m: zahl(int(m[0])), t)
    else:
        t = re.sub(r'\b(\d+) hrs?\b', lambda m: 'one hour' if m[1] == '1' else m[1] + ' hours', t)
    # Wer in Großbuchstaben ruft, wird sonst buchstabiert.
    if len(re.findall(r'\b[A-ZÄÖÜ]{2,}\b', t)) >= 2 and not re.search('[a-zäöüß]', t):
        t = re.sub(r'(^|[.!?]\s+)(\w)', lambda m: m[1] + m[2].upper(), t.lower())
    namen = AUSSPRACHE if KURZ == 'de' else AUSSPRACHE_EN
    return re.sub(r'\w+', lambda m: namen.get(m[0], m[0]), t)


def abschnitte(text, laenge=190):
    """Ganze Sätze, zusammengefasst zu höchstens [laenge] Zeichen."""
    saetze = re.findall(r'.+?(?:[.!?…]+[“‘"]?(?=\s|$)|$)', text.strip(), re.S)
    teile = []
    for s in (s.strip() for s in saetze):
        if not s:
            continue
        if teile and len(teile[-1]) + len(s) < laenge:
            teile[-1] += ' ' + s
        else:
            teile.append(s)
    return teile


# Stimmen im Erzähltext: Ein Band läuft, ein Telefon klingelt, und man hört, wer da spricht.
KAPITELZITATE = json.loads((Path(__file__).parent / 'kapitelzitate.json').read_text())


def zitate(kapitel, text, rolle, reden=()):
    """Teilt [text] an den Anführungszeichen, wenn eine der Reden darin eine eigene Stimme hat: (Satz, Rolle). [reden] sind die Rollen, die `reden.py` je Anführung gefunden hat."""
    stuecke = ZITAT.split(text)
    eigene = [next((z['rolle'] for z in KAPITELZITATE.get(kapitel, ()) if 'rolle' in z and z[KURZ] and z[KURZ] in rede), reden[i] if i < len(reden) else None) for i, rede in enumerate(stuecke[1::2])]
    if not any(eigene):
        yield text, rolle
        return
    for i, t in enumerate(stuecke):
        if re.search(r'\w', t):
            # Ohne die Satzzeichen des anderen, wie in den Gesprächen auf der Karte.
            t = t.strip(' ,')
            yield (t if t[-1] in '.!?…' else t.rstrip(',;:') + '.'), (eigene[i // 2] if i % 2 else None) or rolle


def pruefsumme(text):
    """Dieselbe Prüfsumme wie `Aufnahmen.pruefsumme` in lib/klang/aufnahmen.dart."""
    h = 7
    for i in range(0, len(b := text.encode('utf-16-le')), 2):
        h = (h * 31 + b[i] + 256 * b[i + 1]) % 4294967291
    return h


# Wer mit dem Zusatz `atem` spricht, holt vor dem Wort nach einem „…“ mitten im Satz Luft. Gesprochen wird der Satz am Stück,
# die Pause mit dem Atemzug setzt [atem] erst danach hinein: So klingt das letzte Wort, als gehörte es dazu.
ATEM = '¦'

# Wer schreibt, statt zu reden: Man liest es auf dem Schirm und hört dazu den Bleistift.
STIFT = 'stift'

# Manches kann man nicht vorlesen: Hier schnarcht wirklich jemand.
SCHNARCHT = re.compile(r'(\b(?:Chrrr|Zzz+)\.)')


def teile(akte, kennung, text):
    """Ein Text als Folge von (Abschnitt, Stimme, Halbtöne)."""
    erzaehler = (STIMME, 0)
    if kennung == 'kammer.tatmoment':
        return tatmoment(text)
    if akte.startswith('kapitel/'):
        stimme, *lage = json.loads(kennung.split('|')[3])
        if 'geklebt' in lage:
            # Aus alten Aufnahmen zusammengesetzt: jedes Stück für sich gesprochen, das fremde Wort noch einmal extra.
            stuecke = re.split(rf'(?<=[.!?]) |(?={FREMDES_WORT[KURZ]})', text)
            return [(s.strip(), stimme, (*lage, 'teppich') if s.startswith(FREMDES_WORT[KURZ]) else (*lage,)) for s in stuecke]
        reden = [json.loads(r) for r in kennung.split('|')[4:]]
        folge = []
        for stueck, klang in klangstellen(KAPITELKLANG.get(akte.split('/')[1], ()), text):
            hier, reden = reden[:(n := len(ZITAT.findall(stueck)))], reden[n:]
            for satz, (wer, *wie) in zitate(akte.split('/')[1], stueck, [stimme, *lage], hier):
                if wer == STIFT:
                    # So lange, wie man zum Mitlesen braucht.
                    folge += [({'klang': f'stift:{min(9, max(1.4, 0.06 * len(satz))):.2f}', 'laut': 1, 'halt': 0}, None, 0)]
                    continue
                if 'atem' in wie:
                    satz = re.sub(r'\s*…\s+(?=\w)', ATEM, satz)
                for stueck in SCHNARCHT.split(satz):
                    if SCHNARCHT.fullmatch(stueck):
                        folge += [({'klang': 'szene_chrrr', 'laut': 0.9, 'halt': 1700}, None, 0)]
                    elif re.search(r'\w', stueck):
                        folge += [(s, wer, wie[0] if len(wie) == 1 else tuple(wie)) for s in abschnitte(stueck)]
            folge += [(klang, None, 0)] if klang else []
        return folge
    if kennung == 'einladung':
        gast = LAEDT.get(akte)
        brief, schluss = text.split('\n\n')
        folge = [(brief, tuple(BESETZUNG[akte][gast]) if gast else erzaehler), (schluss, erzaehler)]
    elif akte == 'tagesfall' and (m := re.fullmatch(r'(.+)\.(\d)', kennung)):
        wer, aussage = text.split('. ', 1)
        folge = [(wer + '.', erzaehler), (aussage, tuple(BESETZUNG[akte][m[1]][int(m[2])]))]
    elif m := re.fullmatch(r'g_(.+)_\d+_\d+', kennung):
        folge = [(text, tuple(BESETZUNG[akte][m[1]]))]
    elif m := re.match(r'einfluss\.bot\.([^.]+)\.', kennung):
        folge = [(text, tuple(BESETZUNG[akte][m[1]]))]
    elif (m := re.fullmatch(r'bf_(.+)_\d+', kennung)) and m[1] in BEFRAGT.get(akte, ()):
        folge = [(text, tuple(BESETZUNG[akte][m[1]]))]
    elif (m := re.fullmatch(r'nachspiel_(.+)', kennung)) and m[1] in SCHREIBT.get(akte, ()):
        kopf, brief = re.split(r'(?<=[.!?]) ', text, maxsplit=1)
        folge = [(kopf, erzaehler), (brief, tuple(BESETZUNG[akte][SCHREIBT[akte][m[1]]]))]
    elif m := re.match(r'gespraech\.([^.]+)\.|kammer\.auftrag', kennung):
        figur = tuple(BESETZUNG[akte][m[1]]) if m[1] else SCHNEIDER
        # „In meinem Häuschen“, sagt er knapp: Figur, Erzähler, je ohne die Satzzeichen des anderen.
        # Ein nur erwähntes Wort („Verzeihung“ kam vor) liest der Erzähler selbst.
        lesbar = re.sub(r'(?<=\w )[„“](\w+)[“”](?= [a-zäöüß]+\.)', r'\1', text)
        folge = [(t.strip(' ,“”') if i % 2 == 0 else t, figur if i % 2 else erzaehler) for i, t in enumerate(re.split(r'[„“]([^“”]*)[“”]', lesbar))]
    else:
        folge = [(text, erzaehler)]
    # Eine Rolle darf einen Zusatz haben (`alt`, `leise`), dann stehen Halbtöne und Zusatz zusammen, wie in den Kapiteln.
    return [(s, wer[0], wer[1] if len(wer) == 2 else tuple(wer[1:])) for t, wer in folge if re.search(r'\w', t) for s in abschnitte(t if len(folge) == 1 or t[-1] in '.!?…' else t.rstrip(',;:') + '.')]


def kennzahl(s, stimme=None):
    return hashlib.sha1(f'{stimme or STIMME}|{SPRACHE}|{gesprochen(s)}{ATEM if ATEM in s else ""}'.encode()).hexdigest()[:16]


def lade(arbeit):
    return json.loads((arbeit / 'texte.json').read_text())


def liste(arbeit):
    """Alle Abschnitte ohne Dopplung, in fester Reihenfolge."""
    return {k: s for k, (s, _) in _liste(arbeit).items()}


def _liste(arbeit):
    return {kennzahl(s, v): (s, v) for akte, texte in lade(arbeit).items() for k, t in texte.items() for s, v, _ in teile(akte, k, t) if v}


def stand(arbeit):
    alle = {}
    for f in sorted(arbeit.glob('stand*.json')):
        for k, e in json.loads(f.read_text()).items():
            if e['versuche'] >= alle.get(k, {'versuche': -1})['versuche']:
                alle[k] = e
    return alle


def texte(repo, arbeit):
    alle = {}
    for index in sorted((repo / 'content/party').glob('*/texte')):
        t = {}
        for f in sorted(index.glob('erzaehler-*.json')):
            for e in json.loads(f.read_text())['eintraege']:
                t[e['id']] = e['text']
        for f in sorted(index.glob('gespraeche-*.json')) if index.parent.name in BESETZUNG else ():
            for e in json.loads(f.read_text())['eintraege']:
                if e.get('text'):
                    t[e['id']] = e['text']
        # Antworten der Befragungen, zusammengesetzt aus den Kurzfassungen ihrer Preisgaben wie in befragungsAntwort (mordakte_core).
        kurz = index / 'befragung-kurz.json'
        kurz = {e['quelle']: e['antwort'] for e in json.loads(kurz.read_text())['eintraege']} if kurz.exists() else {}
        for f in sorted(index.glob('befragungen-*.json')) if kurz else ():
            for e in json.loads(f.read_text())['eintraege']:
                if e['preisgabe']:
                    t[e['id']] = [z for q in e['preisgabe'] for z in kurz[q]]
        welt = repo / f'content/erzaehlung/{index.parent.name}/gespraeche.json'
        for g in json.loads(welt.read_text())['gespraeche'] if welt.exists() else ():
            for knoten, k in g['knoten'].items():
                t[f"gespraech.{g['figur']}.{g['id']}.{knoten}"] = k['text']
        # Nachspiele: ein Blatt je Täter, Überschrift, Absätze und Schlusssatz am Stück (wie `Nachspiel.vorlesetext` in der App).
        nach = repo / f'content/party/zusatz/{index.parent.name}/nachspiel.json'
        for w in json.loads(nach.read_text())['wahrheiten'] if nach.exists() else ():
            t[f"nachspiel_{w['pfad']}"] = [w['titel'], *w['zeilen'], w['satz']]
        # Geflüsterte Hinweise nach der Gruppenwahl.
        bonus = index.parent / 'bonus.json'
        for h in json.loads(bonus.read_text())['hinweise'] if bonus.exists() else ():
            t[f"hinweis.{h['id']}"] = h['text']
        # „Dein Moment“: was der Erzähler davon liest (`einflussFolgen` und `einflussAufloesung` in mordakte_core). `@figur` wird mit jedem Namen gesprochen.
        moment = index / 'einfluss.json'
        namen = {f['id']: f['name'] for f in json.loads((index.parent / 'figuren.json').read_text())['figuren']} if moment.exists() else {}
        for e in json.loads(moment.read_text())['eintraege'] if moment.exists() else ():
            if re.fullmatch(EINFLUSS, e['id']):
                t |= {f"{e['id']}@{f}": e['text'] for f in namen} if '@figur' in e['text'] else {e['id']: e['text']}
        # Vorspiel und Morgen des langen Abends, je Station ein Text, am Ende einer je Ausgang.
        gang = repo / f'content/welt/{index.parent.name}/vorspiel_morgen.json'
        for teil in json.loads(gang.read_text()).values() if gang.exists() else ():
            for o in teil['stationen'] if isinstance(teil, dict) else ():
                t |= {f"rundgang.{o['id']}": o['text']['vorlesen']} if 'text' in o else {f"rundgang.{o['id']}.{n}": x['vorlesen'] for n, x in o['jeEnde'].items()}
        heft = repo / f'content/kammerspiel/{index.parent.name}/erzaehlerheft.json'
        t |= kammertexte(json.loads(heft.read_text())) if heft.exists() else {}
        if KURZ != 'de':
            tafeln = [repo / f'content/sprachen/{KURZ}/{art}{index.parent.name}.json' for art in ('kammer_', '')]
            neu = {k: x for f in tafeln if f.exists() for k, x in json.loads(f.read_text())['texte'].items()}
            t = {k: [neu[z] for z in x] if isinstance(x, list) else neu[x] for k, x in t.items() if all(z in neu for z in (x if isinstance(x, list) else [x]))}
            namen = {f: neu.get(n, n) for f, n in namen.items()}
        t = {k: re.sub(r'\{detektiv:([^|}]*)\|([^}]*)\}', r'\1' if k.endswith('.m') else r'\2', x) if k.startswith('kammer.') else x for k, x in t.items()}
        t = {k: x.replace('@figur', namen[k.split('@')[1]]) if '@' in k else x for k, x in t.items()}
        for k, x in t.items():
            if k.startswith('nachspiel_') and x[0][-1] not in '.!?…':
                x[0] += '.'
        t = {k: ' '.join(x) if isinstance(x, list) else x for k, x in t.items()}
        if t:
            alle[index.parent.name] = t
    kurz = repo / 'content/tagesfall/faelle.json'
    if kurz.exists():
        tafel = json.loads((repo / f'content/sprachen/{KURZ}/tagesfall.json').read_text())['texte'] if KURZ != 'de' else {}
        t = tagesfaelle(json.loads(kurz.read_text())['faelle'], lambda x: tafel[x] if tafel else x)
        alle['tagesfall'] = {k: ' '.join(x) if isinstance(x, list) else x for k, x in t.items()}
    arbeit.mkdir(parents=True, exist_ok=True)
    (arbeit / 'texte.json').write_text(json.dumps(alle, ensure_ascii=False, indent=1))
    print({a: len(t) for a, t in alle.items()}, len(liste(arbeit)), 'Abschnitte')


def sprechen(arbeit, teil='0/1'):
    import soundfile as sf
    import torch
    from pocket_tts import TTSModel

    i, n = map(int, teil.split('/'))
    # Vier Prozesse mit je einem Faden schaffen mehr als zwei mit je zweien.
    torch.set_num_threads(1)
    # Mit acht Bit rechnet das Sprachmodell anderthalbmal so schnell, der Klang misst sich gleich.
    modell = TTSModel.load_model(language=SPRACHE, quantize=True)
    stimmen = functools.cache(modell.get_state_for_audio_prompt)
    fertig = stand(arbeit)
    (arbeit / 'roh').mkdir(exist_ok=True)
    offen = []
    for k, (s, stimme) in list(_liste(arbeit).items())[i::n]:
        versuch = fertig.get(k, {}).get('versuche', 0)
        ziel = arbeit / 'roh' / f'{k}_{versuch}.wav'
        if not fertig.get(k, {}).get('gut') and versuch < 6 and not ziel.exists():
            offen.append((s, stimme, versuch, ziel))
    print(teil, len(offen), 'offen', flush=True)
    for j, (s, stimme, versuch, ziel) in enumerate(offen):
        torch.manual_seed(1961 + 97 * versuch)
        ton = modell.generate_audio(stimmen(stimme), gesprochen(s))
        sf.write(ziel.with_suffix('.tmp'), ton.numpy(), RATE, format='WAV')
        ziel.with_suffix('.tmp').rename(ziel)
        if j % 20 == 0:
            print(teil, j, len(offen), flush=True)


KUERZEL = {'de': {'Dr': 'Doktor'}, 'en': {'Dr': 'Doctor', 'Mr': 'Mister', 'Mrs': 'Missus', 'St': 'Saint'}}


def _glatt(t):
    from num2words import num2words
    for kurz, lang in KUERZEL[KURZ].items():
        t = re.sub(rf'\b{kurz}(\.|\b)', lang, t)
    t = re.sub(r'\b1[1-9]\d\d\b', lambda m: num2words(int(m[0]), lang=KURZ, to='year'), t)
    t = re.sub(r'\d+', lambda m: num2words(int(m[0]), lang=KURZ), t.replace('%', ' prozent' if KURZ == 'de' else ' percent'))
    return re.sub(r'[^a-zäöü]', '', t.lower().replace('ß', 'ss'))


def _verschluckt(s, hoert):
    return max(difflib.SequenceMatcher(None, _glatt(x)[:4], _glatt(hoert)[:4], autojunk=False).ratio() for x in (s, gesprochen(s))) < 0.6


def _abzug(s, hoert, sekunden):
    """Zu lang heißt: Die Stimme hat gestockt oder etwas dazuerfunden. Ein
    verschluckter Anfang („Beklagst“ statt „Du klagst“) fällt sofort auf."""
    langsamste = 8.5 if len(s) > 40 else 5  # In kurzen Sätzen wiegen die Pausen mehr.
    return 0.1 * (not langsamste < len(s) / sekunden < 22) + 0.06 * _verschluckt(s, hoert)


def _hoere(ohr, probe, **mehr):
    teile, _ = ohr.transcribe(probe, language=KURZ, beam_size=1, condition_on_previous_text=False, without_timestamps=True, **mehr)
    return ''.join(t.text for t in teile).strip()


def _gemeinsam(ohr, paket):
    """Hört mehrere Abschnitte (Text, Ton) in einem Fenster und teilt das
    Gehörte auf. Was zwischen zwei Abschnitten dazukam, zählt bei beiden."""
    import numpy as np

    # Nur ein Versuch je Fenster: Was unklar bleibt, hört das Ohr ohnehin noch einmal einzeln.
    hoert = _glatt(_hoere(ohr, np.concatenate([y for _, x in paket for y in (x, np.zeros(9600, 'f4'))]), temperature=0))
    soll = [_glatt(gesprochen(s)) for s, _ in paket]
    gleich = [b for b in difflib.SequenceMatcher(None, ''.join(soll), hoert, autojunk=False).get_matching_blocks() if b.size]
    ab = 0
    for (s, x), w in zip(paket, soll):
        bis = ab + len(w)
        von = max((b.b + min(b.size, ab - b.a) for b in gleich if b.a < ab), default=0)
        ende = min((b.b + max(0, bis - b.a) for b in gleich if b.a + b.size > bis), default=len(hoert))
        ab = bis
        h = hoert[von:ende]
        yield difflib.SequenceMatcher(None, w, h, autojunk=False).ratio() - _abzug(s, h, len(x) / 16000), h


def pruefen(arbeit, teil='0/1', grenze=0.94):
    import librosa
    import soundfile as sf
    from faster_whisper import WhisperModel

    i, n = map(int, teil.split('/'))
    # Jede Standdatei enthält alles bisher Geprüfte: So geht nichts verloren, wenn ein Prozess stirbt.
    alle = liste(arbeit)
    fertig, neu = {k: e for k, e in stand(arbeit).items() if k in alle}, 0
    ziel = arbeit / f'stand{i}.json'

    def notiere(k, wert, hoert, sekunden):
        nonlocal neu
        e = fertig[k]
        if wert > e['wert']:
            e.update(bester=e['versuche'], wert=round(wert, 3), hoert=hoert, tempo=round(len(alle[k]) / sekunden, 1))
        e['gut'] = e['wert'] >= grenze
        e['versuche'] += 1
        neu += 1
        if neu % 20 == 0:
            ziel.write_text(json.dumps(fertig, ensure_ascii=False, indent=0))
            print(teil, neu, flush=True)

    offen = {}
    for k in list(alle)[i::n]:
        e = fertig.setdefault(k, {'versuche': 0, 'bester': None, 'wert': 0.0, 'gut': False})
        f = arbeit / 'roh' / f'{k}_{e["versuche"]}.wav'
        if not e['gut'] and f.exists():
            offen[k] = f, sf.info(f).duration

    def lies(k):
        return librosa.resample(sf.read(offen[k][0], dtype='float32')[0], orig_sr=RATE, target_sr=16000)

    # Das Ohr hört immer 30 Sekunden am Stück, also teilen sich mehrere Abschnitte ein Fenster.
    # Wer dort zweifelsfrei zu verstehen ist, ist fertig; alle anderen hört es danach einzeln.
    ohr, paket, laenge = WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=1), [], 0
    for k in [*sorted(offen, key=lambda k: offen[k][1]), None]:
        if k is None or paket and laenge + offen[k][1] + 0.6 > 29:
            toene = [(alle[p], lies(p)) for p in paket]
            for p, (_, x), (wert, hoert) in zip(paket, toene, _gemeinsam(ohr, toene)):
                if wert >= 0.955:
                    notiere(p, wert, hoert, len(x) / 16000)
                    del offen[p]
            paket, laenge = [], 0
        if k:
            paket.append(k)
            laenge += offen[k][1] + 0.6
    print(teil, 'einzeln', len(offen), flush=True)

    # Das große Modell hört nur, wo das kleine zweifelt.
    ohren = [ohr] + ([WhisperModel('large-v3-turbo', device='cpu', compute_type='int8', cpu_threads=1)] if offen else [])
    for k in offen:
        s, probe, bestes = alle[k], lies(k), (-1.0, '')
        for ohr in ohren:
            text = _hoere(ohr, probe)
            bestes = max(bestes, (difflib.SequenceMatcher(None, _glatt(gesprochen(s)), _glatt(text), autojunk=False).ratio(), text))
            if bestes[0] >= 0.955:
                break
        sekunden = len(probe) / 16000
        notiere(k, bestes[0] - _abzug(s, bestes[1], sekunden), bestes[1], sekunden)
    ziel.write_text(json.dumps(fertig, ensure_ascii=False, indent=0))
    print(teil, 'gut', sum(e['gut'] for e in fertig.values()), 'von', len(alle))


HERKUNFT = {
    'funk': 'highpass=f=260,lowpass=f=3700,equalizer=f=1500:t=q:w=0.8:g=4,acompressor=threshold=-26dB:ratio=5:attack=4:release=90:makeup=3,asoftclip=type=tanh',
    'telefon': 'highpass=f=330,lowpass=f=3300,equalizer=f=1900:t=q:w=1:g=3,acompressor=threshold=-24dB:ratio=4:attack=4:release=90:makeup=2,asoftclip=type=tanh',
    'band': 'highpass=f=150,lowpass=f=5600,equalizer=f=900:t=q:w=1:g=2,acompressor=threshold=-22dB:ratio=3:attack=6:release=120:makeup=2,asoftclip=type=tanh',
    'sender': 'highpass=f=60,equalizer=f=150:t=q:w=1:g=3,equalizer=f=4800:t=q:w=1:g=2,acompressor=threshold=-24dB:ratio=3:attack=5:release=140:makeup=2',
    'fluestert': 'highpass=f=260,equalizer=f=2400:t=q:w=1:g=1.5,highshelf=f=6500:g=-4',
    'nah': 'highpass=f=60,equalizer=f=170:t=q:w=1:g=2.5,equalizer=f=5200:t=q:w=1:g=1.5',
    'wand': 'highpass=f=130,lowpass=f=1250:p=1,lowpass=f=2100,equalizer=f=430:t=q:w=1.1:g=4,aecho=0.8:0.7:19|31|47:0.24|0.17|0.1',
    # Eine Wache nachts im Haus: Die Rufe werfen die Wände zurück, das Brummen bleibt bei ihr.
    'ruft': 'highpass=f=110,equalizer=f=2300:t=q:w=1:g=3,acompressor=threshold=-20dB:ratio=3:attack=4:release=90:makeup=2,aecho=0.85:0.75:29|47|83|131:0.2|0.15|0.1|0.06',
    'brummt': 'highpass=f=80,highshelf=f=3000:g=-4,aecho=0.9:0.6:23|41|67:0.14|0.1|0.06',
    # Zahnweh: Der Mund geht nur halb auf, und eine Backe ist dicker als die andere.
    'backe': 'highpass=f=100,lowpass=f=2300:p=1,equalizer=f=380:t=q:w=1:g=6,equalizer=f=1500:t=q:w=1.1:g=-6,lowpass=f=4200,aecho=0.9:0.6:13|23|37:0.10|0.07|0.05',
    'leise': 'highpass=f=60,equalizer=f=170:t=q:w=1:g=3,highshelf=f=2600:g=-5',
    # Ein Lautsprecher über dem Wasser: Die Speicher drüben sagen es noch einmal, und dann der Strom.
    'hafen': 'highpass=f=300,lowpass=f=3500,equalizer=f=1250:t=q:w=0.9:g=4,acompressor=threshold=-26dB:ratio=4:attack=4:release=110:makeup=3,asoftclip=type=tanh,aecho=0.85:0.8:190|410|730:0.26|0.15|0.07',
    # Durch einen Spalt im Fels: dahinter ein Gang, der alles noch einmal sagt.
    'fels': 'highpass=f=95,lowpass=f=2900:p=1,equalizer=f=320:t=q:w=1:g=3,equalizer=f=2100:t=q:w=1:g=2,aecho=0.85:0.72:43|97|171|293:0.26|0.2|0.13|0.07',
    # Dauerschnupfen: Die Nase ist zu, das Helle fehlt, der Rest sitzt in der Stirn.
    'schnupfen': 'highpass=f=110,equalizer=f=320:t=q:w=1:g=5,equalizer=f=1050:t=q:w=1:g=-8,equalizer=f=2300:t=q:w=1.4:g=2,lowpass=f=3600:p=2',
    # Ein Papagei, der jemanden nachmacht: Man erkennt, wen, und man erkennt, dass er es nicht ist.
    'papagei': 'tremolo=f=34:d=0.4,highpass=f=480,equalizer=f=1900:t=q:w=1:g=7,equalizer=f=3500:t=q:w=1.4:g=6,acompressor=threshold=-24dB:ratio=5:attack=3:release=70:makeup=3,asoftclip=type=tanh',
}


def klangbild(x, halbtoene=None):
    """Ein Abschnitt, beschnitten und auf gleiche Lautheit gebracht: der Erzähler
    ohne [halbtoene], eine Figur mit ihrer eigenen Tonlage. Dahinter kann stehen,
    woher sie kommt: `(Halbtöne, 'funk')` aus dem Radio, 'telefon', 'band' (altes
    Tonband), 'wand' (nebenan, mit einem Glas belauscht), 'sender' (dicht am Mikrofon im Studio), 'ruft' und 'brummt' (eine Wache nachts im Haus), 'hafen' (aus dem Lautsprecher über dem ganzen Kai), 'fels' (durch einen Spalt im Berg), 'papagei' (nachgemacht), 'fluestert' (ohne Stimme, nur mit Luft), 'nah' (steht leise direkt
    neben einem), 'leise' (gefasst, langsam und so leise, dass man sich vorbeugt). 'langsam' lässt sich Zeit, 'alt' spricht langsamer und mit einem leichten Zittern. 'geklebt' ist ein
    Satz aus Stücken: zu langsam, und niemand holt Luft; 'teppich' ist das Stück aus dem kleineren Zimmer."""
    import numpy as np

    halbtoene, *art = halbtoene if isinstance(halbtoene, tuple) else (halbtoene,)

    # Was geklebt ist, beginnt erst mit dem Wort: Der Atem davor bleibt weg.
    laut = np.where(np.abs(x) > (0.06 if 'geklebt' in art else 0.012) * np.abs(x).max())[0]
    x = x[max(0, laut[0] - 480):laut[-1] + 1900].copy()
    x[:240] *= np.linspace(0, 1, 240)
    x[-1200:] *= np.linspace(1, 0, 1200)
    if 'fluestert' in art:
        x = fluestern(x)
    gleichlaut(x)
    if halbtoene is None:
        # Trittschall weg, etwas Wärme und Klarheit.
        kette = 'highpass=f=65,equalizer=f=160:t=q:w=1:g=1.5,equalizer=f=3200:t=q:w=1:g=1.5'
    else:
        # Die Figur sitzt mit im Raum: eigene Tonlage, etwas Abstand, weniger Wärme als der Erzähler.
        kette = 'highpass=f=90,equalizer=f=2800:t=q:w=1:g=1.5,aecho=0.9:0.6:13|23|37:0.10|0.07|0.05'
        kette = next((HERKUNFT[a] for a in art if a in HERKUNFT), kette)
        langsam = {'alt', 'leise', 'langsam', 'geklebt'} & {*art}
        if halbtoene or langsam or 'flink' in art:
            kette = f'rubberband=pitch={2 ** (halbtoene / 12):.4f}:tempo={0.93 if langsam else 1.14 if 'flink' in art else 1}:formant=shifted,' + kette
        if 'teppich' in art:
            kette = 'lowpass=f=1900,aecho=0.8:0.9:5|9|14|21:0.42|0.34|0.26|0.18,' + kette
        # Beides vor der Tonlage: Hinter rubberband läuft vibrato aus dem Ruder.
        if 'band' in art:
            kette = 'vibrato=f=0.8:d=0.04,' + kette
        if 'alt' in art and 'fluestert' not in art:
            kette = 'vibrato=f=5.2:d=0.05,tremolo=f=5.2:d=0.08,' + kette
    roh = ['-f', 'f32le', '-ar', str(RATE), '-ac', '1']
    fertig = gleichlaut(np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', *roh, '-i', '-', '-af', kette, *roh, '-'], input=x.astype('f4').tobytes(), capture_output=True, check=True).stdout, 'f4').copy())
    return fertig * (0.8 if 'nah' in art else 0.7 if {'leise', 'fluestert'} & {*art} else 1)


def fluestern(x):
    """Dieselben Worte ohne Stimmlippen: WORLD lässt die Tonhöhe weg, nur Luft und Mund bleiben. Unten fehlt dann fast alles, und die Resonanzen rutschen etwas hinauf."""
    import numpy as np
    import pyworld

    x = np.ascontiguousarray(x, dtype='f8')
    f0, t = pyworld.dio(x, RATE)
    f0 = pyworld.stonemask(x, f0, t, RATE)
    farbe = pyworld.cheaptrick(x, f0, t, RATE)
    f = np.linspace(0, RATE / 2, farbe.shape[1])
    neigung = np.clip((f / 900) ** 1.1, 0.004, 3.2) ** 2
    for i in np.where(f0 > 50)[0]:
        farbe[i] = np.interp(f / 1.06, f, farbe[i]) * neigung
    return pyworld.synthesize(np.zeros_like(f0), farbe, np.ones_like(farbe), RATE)[:len(x)]


def bleistift(dauer, samen=0):
    """Jemand schreibt auf einen Block: Wörter aus Strichen, dazwischen kleine Lücken, am Ende ein Punkt."""
    import numpy as np

    wurf, n = np.random.default_rng(1900 + samen), int(dauer * RATE)
    f = np.fft.rfftfreq(n, 1 / RATE)
    farbe = np.exp(-((f - 3500) / 1500) ** 2) + 0.55 * np.exp(-((f - 1300) / 500) ** 2) + 0.5 * np.exp(-((f - 420) / 160) ** 2)
    x, huelle, t = np.fft.irfft(np.fft.rfft(wurf.standard_normal(n)) * farbe, n), np.zeros(n), 0.02
    while t < dauer - 0.35:
        for _ in range(wurf.integers(3, 9)):
            a, l = int(t * RATE), int(wurf.uniform(0.045, 0.12) * RATE)
            b = min(n, a + l)
            huelle[a:b] = wurf.uniform(0.45, 1) * np.sin(np.pi * np.arange(b - a) / l) ** 0.7
            t += l / RATE + 0.012
            if t > dauer - 0.35:
                break
        t += wurf.uniform(0.07, 0.17)
    a, l = int((dauer - 0.2) * RATE), int(0.016 * RATE)
    huelle[a:a + l] = 2.4 * np.linspace(1, 0, l) ** 2
    x *= huelle
    return x * 0.045 / np.sqrt(np.mean(x[huelle > 0.2] ** 2))


def gleichlaut(x):
    """Bringt alle Stimmen auf dieselbe Lautheit, gemessen nur dort, wo gesprochen wird."""
    import numpy as np

    huelle = np.sqrt(np.mean(x[:len(x) // 600 * 600].reshape(-1, 600) ** 2, 1))
    x *= 0.1 / np.sqrt(np.mean(huelle[huelle > 0.1 * huelle.max()] ** 2))
    return x


# Sanft verdichtet, gleiche Lautheit für alle Stimmen.
FEIN = 'acompressor=threshold=-22dB:ratio=2.5:attack=8:release=160:makeup=2,loudnorm=I=-18:TP=-2:LRA=9'
# Für einzelne Zeilen: loudnorm braucht mehr als drei Sekunden, um sich einzupegeln.
FEIN_ZEILE = 'acompressor=threshold=-22dB:ratio=2.5:attack=8:release=160:makeup=2,volume=2.2dB,alimiter=limit=0.8:level=0'


def aufnahme(arbeit, fertig, folge, ziel, knapp=False, stellen=None):
    """Setzt die Abschnitte eines Textes zu einer Datei zusammen, mit den
    Geräuschen dazwischen, falls es welche gibt. Gibt ihre Dauer in Sekunden
    zurück, oder None, wenn ein Abschnitt noch fehlt. [knapp] lässt am Ende
    weniger Stille stehen: In einem Gespräch folgt gleich die nächste Zeile.
    Geräusche, die erst die App spielt ([KAPITELKLANG]), kommen in [stellen]."""
    import numpy as np
    import soundfile as sf

    beste = [fertig.get(kennzahl(s, stimme), {}) if stimme else None for s, stimme, _ in folge]
    if any(e is not None and (e.get('bester') is None or e['wert'] < 0.85) for e in beste):
        return None
    ton, zuvor, effekte, gesungen = [np.zeros(int(0.12 * RATE))], None, [], False
    for (s, stimme, halbtoene), e in zip(folge, beste):
        if isinstance(s, dict) and s['klang'].startswith('lied:'):
            # Ein Stück Lied, in dieser Sprache gesungen (`lied.py szenen`): Es gehört in die Aufnahme, nicht zu den Geräuschen.
            x, _ = sf.read(arbeit / 'roh' / f"{s['klang'].replace(':', '_')}.wav")
            ton += [np.zeros(int(0.35 * RATE)), x * s['laut'], np.zeros(int(0.45 * RATE))]
            zuvor, gesungen = None, True
            continue
        if isinstance(s, dict) and s['klang'].startswith('stift:'):
            ton += [np.zeros(int(0.3 * RATE)), bleistift(float(s['klang'].split(':')[1]), len(ton)), np.zeros(int(0.35 * RATE))]
            zuvor = None
            continue
        if isinstance(s, dict):
            stellen.append([round(1000 * (sum(map(len, ton)) / RATE + 0.12)), s['klang'], s['laut'], s['halt'], s.get('mal', 1)])
            ton.append(np.zeros(int(0.3 * RATE)))
            continue
        if not stimme:
            effekte += [(sum(map(len, ton)) / RATE + ab, name, pegel) for name, ab, pegel in s[0]]
            ton.append(np.zeros(int(s[1] * RATE)))
            zuvor = None
            continue
        x, _ = sf.read(arbeit / 'roh' / f'{kennzahl(s, stimme)}_{e["bester"]}.wav')
        if zuvor:
            geklebt = isinstance(halbtoene, tuple) and 'geklebt' in halbtoene
            ton.append(np.zeros(int((0.02 if 'teppich' in halbtoene else 0.13) * RATE)) if geklebt else np.zeros(int((0.42 if zuvor == stimme else 0.24) * RATE)))
        gesungen |= e.get('gesungen', False)
        ton.append(x if e.get('gesungen') else klangbild(x, None if stimme == STIMME else halbtoene))
        zuvor = stimme
    ton = np.concatenate([*ton, np.zeros(int((0.12 if knapp else 0.42) * RATE))])
    if effekte:
        return hoerspiel(ton, effekte, ziel)
    # Opus braucht für Sprache kaum halb so viel Platz wie das Vorbis der Musik. 16 kbit/s haben
    # dieselbe Bandbreite wie die 20 der ersten Aufnahmen und halten die App unter 180 MB. Ein Lied braucht mehr.
    guete = ['-b:a', '44k', '-application', 'audio'] if gesungen else ['-b:a', '16k', '-application', 'voip']
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-af', FEIN_ZEILE if knapp else FEIN,
                    '-ar', str(RATE), '-ac', '1', '-map_metadata', '-1', '-c:a', 'libopus', *guete, ziel], input=ton.astype('f4').tobytes(), check=True)
    return len(ton) / RATE


def hoerspiel(ton, effekte, ziel):
    """Mischt Geräusche aus assets/klang unter die Stimmen, in Stereo und mit mehr Bandbreite."""
    import numpy as np

    def lies(*quelle, **mehr):
        roh = subprocess.run(['ffmpeg', '-v', 'error', *quelle, '-ar', '48000', '-ac', '2', '-f', 'f32le', '-'], capture_output=True, check=True, **mehr).stdout
        return np.frombuffer(roh, 'f4').reshape(-1, 2).astype('f8')

    aus = lies('-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-af', FEIN, input=ton.astype('f4').tobytes())
    aus = np.concatenate([aus, np.zeros((48000, 2))])
    for ab, name, pegel in effekte:
        x = lies('-i', Path(__file__).resolve().parents[3] / f'assets/klang/{name}.ogg', stdin=subprocess.DEVNULL) * 10 ** (pegel / 20)
        a = int(ab * 48000)
        aus[a:a + len(x)] += x[:len(aus) - a]
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', '48000', '-ac', '2', '-i', '-', '-af', 'alimiter=limit=0.89:level=0',
                    '-map_metadata', '-1', '-c:a', 'libopus', '-b:a', '48k', ziel], input=aus.astype('f4').tobytes(), check=True)
    return len(aus) / 48000


def atemzug(dauer=0.4, samen=3):
    """Jemand holt Luft: durch den Mund, erst langsam, dann entschlossen."""
    import numpy as np

    n, wurf = int(dauer * RATE), np.random.default_rng(samen)
    f = np.fft.rfftfreq(n, 1 / RATE)
    farbe = np.exp(-((f - 950) / 420) ** 2) + 0.75 * np.exp(-((f - 1900) / 600) ** 2) + 0.4 * np.exp(-((f - 3700) / 1300) ** 2)
    x, u = np.fft.irfft(np.fft.rfft(wurf.standard_normal(n)) * farbe, n), np.linspace(0, 1, n)
    x *= np.sin(np.pi * u ** 1.5) ** 1.3
    return x / np.sqrt(np.mean(x ** 2))


def atem(arbeit):
    """Setzt in alle Sätze mit [ATEM] die Pause samt Atemzug, nach `pruefen` und vor dem Packen. Wo das letzte Wort beginnt, hört das Ohr."""
    import librosa
    import numpy as np
    import soundfile as sf
    from faster_whisper import WhisperModel

    fertig, ohr, neu = stand(arbeit), None, {}
    for k, s in liste(arbeit).items():
        if ATEM not in s:
            continue
        roh, e = arbeit / 'roh', fertig.get(k, {})
        beste = [t for t in range(98) if (roh / f'{k}_{t}.wav').exists()] if e.get('bester') in (None, 98) else [e['bester']]
        if not beste:
            print('fehlt noch:', s)
            continue
        ohr = ohr or WhisperModel('small', device='cpu', compute_type='int8', cpu_threads=2)
        x, _ = sf.read(roh / f'{k}_{beste[-1]}.wav')
        worte = [w for a in ohr.transcribe(librosa.resample(x.astype('f4'), orig_sr=RATE, target_sr=16000), language=KURZ, word_timestamps=True, condition_on_previous_text=False)[0] for w in a.words]
        ab = worte[-len(s.split(ATEM)[-1].split())].start
        # Der leiseste Augenblick in der Nähe: Dort schneidet es, ohne dass es knackt.
        fenster = [(np.mean(x[i - 120:i + 120] ** 2), i) for i in range(max(240, int((ab - 0.11) * RATE)), min(len(x) - 240, int((ab + 0.07) * RATE)), 60)]
        i = min(fenster)[1]
        vorn, hinten = x[:i].copy(), x[i:].copy()
        vorn[-480:] *= np.linspace(1, 0, 480)
        hinten[:180] *= np.linspace(0, 1, 180)
        laut = np.sqrt(np.mean(x[np.abs(x) > 0.05 * np.abs(x).max()] ** 2))
        luft = atemzug(samen=len(neu)) * 0.2 * laut
        sf.write(roh / f'{k}_98.wav', np.concatenate([vorn, np.zeros(int(0.09 * RATE)), luft, np.zeros(int(0.07 * RATE)), hinten]), RATE)
        neu[k] = {'versuche': 999, 'bester': 98, 'wert': 1.0, 'gut': True}
        print(f'{i / RATE:.2f} s', s, '|', ' '.join(f'{w.word.strip()}@{w.start:.2f}' for w in worte[-4:]))
    (arbeit / 'stand_atem.json').write_text(json.dumps(neu, ensure_ascii=False, indent=0))


def packen(repo, arbeit):
    """Packt nur, was neu ist oder einen neuen Text hat; mit `--neu` alles, etwa nach besseren Aufnahmen."""
    from concurrent.futures import ThreadPoolExecutor

    fertig = stand(arbeit)
    ziel = repo / 'assets/klang/stimme'
    ziel.mkdir(parents=True, exist_ok=True)
    verzeichnis = ziel / 'index.json'
    alle = json.loads(verzeichnis.read_text()) if verzeichnis.exists() else {}
    for fall, t in lade(arbeit).items():
        akte = fall if KURZ == 'de' else f'{KURZ}/{fall}'
        ordner = ziel / akte
        ordner.mkdir(parents=True, exist_ok=True)
        datei = {k: ordner / f'{re.sub("[.@]", "-", k)}.ogg' for k in t}
        gepackt = {k: s for k, s in alle.get(akte, {}).items() if '--neu' not in sys.argv and k in t and s == pruefsumme(t[k]) and datei[k].exists()}
        offen = [k for k in t if k not in gepackt]
        with ThreadPoolExecutor(4) as werkbank:
            dauern = dict(zip(offen, werkbank.map(lambda k: aufnahme(arbeit, fertig, teile(fall, k, t[k]), datei[k]), offen)))
        alle[akte] = gepackt | {k: pruefsumme(t[k]) for k, d in dauern.items() if d}
        print('ohne Aufnahme:', *(k for k, d in dauern.items() if not d))
        for f in ordner.glob('*.ogg'):
            if f not in {datei[k] for k in alle[akte]}:
                f.unlink()
        print(akte, len(alle[akte]), 'von', len(t), 'Aufnahmen, neu', len(dauern), 'mit', round(sum(d or 0 for d in dauern.values()) / 60, 1), 'Minuten')
    verzeichnis.write_text(json.dumps(alle, ensure_ascii=False, indent=0, sort_keys=True) + '\n')


def bandort(repo, name):
    """Die Datei des Bands: `<name>/zeilen.band`, bei der eigenen Stimme `ich_hell.ravensmoor_01` ist es `ich_hell/ravensmoor_01.band`."""
    ordner, _, kapitel = name.partition('.')
    return repo / 'assets/klang/stimme' / ('' if KURZ == 'de' else KURZ) / ordner / (f'{kapitel}.band' if kapitel else 'zeilen.band')


def bandinhalt(datei):
    """Was in einem Band schon liegt: Prüfsumme → (Eintrag, Aufnahme)."""
    if not datei.exists():
        return {}
    roh = datei.read_bytes()
    ab = 4 + int.from_bytes(roh[:4], 'little')
    return {p: (e, roh[ab + e[0]:ab + e[0] + e[1]]) for p, e in json.loads(roh[4:ab]).items()}


def gueltig(repo, kennung):
    """Prüfsummen aller Zeilen, die das Kapitel heute hat, in der Sprache dieses Laufs."""
    if kennung.startswith('ich_'):
        return {str(pruefsumme(f'ich: {x}')) for x in eigene_zeilen(repo).get(kennung.partition('.')[2], ())}
    if kennung == 'ohrenzeuge':
        return {str(pruefsumme(f'{wer}: {t}')) for _, wer, t in ohrzeilen(repo)}
    if kennung == 'bunterabend':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in buntzeilen(repo)}
    if kennung in ('buero', 'buero_besuch'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in buerozeilen(repo)[kennung]}
    if kennung in ('altstadt', 'beschattung'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in stadtzeilen(repo)[kennung]}
    if kennung.startswith('zeitung_roman'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in romanzeilen(repo, kennung.split('_')[1])[kennung]}
    if kennung in ('einsaetze', 'zeitung_krimi'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in {'einsaetze': einsatzzeilen, 'zeitung_krimi': krimizeilen}[kennung](repo)[kennung]}
    if kennung == 'hotel':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in hotelzeilen(repo)}
    if kennung == 'passagiere':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in passagierzeilen(repo)}
    if kennung == 'maulwurf':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in maulwurfzeilen(repo)}
    if kennung == 'tisch':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in tischzeilen(repo)}
    if kennung == 'kalender':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in kalenderzeilen(repo)[kennung]}
    if kennung in ('elstern', 'elstern_zeugen'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in elsternzeilen(repo)[kennung]}
    if kennung == 'vogelfrei':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in vogelzeilen(repo)[kennung]}
    if kennung in ('rueckwaerts', 'rueckwaerts_haus'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in rueckwaertszeilen(repo)[kennung]}
    if kennung == 'butler':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in butlerzeilen(repo)[kennung]}
    if kennung == 'stammrunde':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in stammrundenzeilen(repo)}
    if kennung == 'stummfilm':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in kinozeilen(repo)}
    if kennung == 'unruh':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in unruhzeilen(repo)}
    if kennung.startswith('gericht_'):
        return {str(pruefsumme(f'{wer}: {x}')) for _, wer, x, *_ in gerichtszeilen(repo, kennung.split('_', 1)[1])}
    if kennung == 'peilwagen':
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, *_ in peilzeilen(repo)[kennung]}
    if kennung.startswith('sendung_'):
        return {str(pruefsumme(f'{wer}: {x}')) for wer, x, _ in sendezeilen(repo)[kennung]}
    if kennung.startswith('wachen_') or kennung == 'menge':
        return set()  # Die Menge (`menge.py`) und die Wachen eines Hauses kommen immer alle auf einmal.
    if kennung.startswith('griff_'):
        k, _, name = next(x for x in abende(repo) if x[0]['id'] == kennung)
        tafel = json.loads((repo / f'content/sprachen/{KURZ}/{name}.json').read_text())['texte'] if KURZ != 'de' else {}
        return {str(pruefsumme(f'{wer}: {tafel.get(t, t)}')) for _, wer, t in griffzeilen(k)}
    reihe, nr = kennung.rsplit('_', 1)
    k = json.loads((repo / f'content/ermittlung/{reihe}/{nr}.json').read_text())
    tafel = json.loads((repo / f'content/sprachen/{KURZ}/ermittlung_{reihe}.json').read_text())['texte'] if KURZ != 'de' else {}
    return {str(pruefsumme(f'{wer}: {tafel.get(t, t)}')) for lesen in (kapitelzeilen, griffzeilen) for _, wer, t in lesen(k)}


def baender(repo, arbeit):
    """Je Kapitel und Sprache eine Datei `<kapitel>/zeilen.band` mit allen Zeilen: vier Byte Länge des Verzeichnisses,
    das Verzeichnis `{Prüfsumme von "person: text": [Anfang, Länge, ms, Geräusche]}` und dahinter die Aufnahmen.
    Was schon im Band liegt, noch gilt und in [arbeit] nicht vorkommt, bleibt darin."""
    import tempfile
    from concurrent.futures import ThreadPoolExecutor

    fertig = stand(arbeit)
    for platz, t in lade(arbeit).items():
        ziel = bandort(repo, platz.split('/')[1])
        ziel.parent.mkdir(parents=True, exist_ok=True)
        zeilen = {pruefsumme(f"{k.split('|')[1]}: {x}"): (k, x) for k, x in t.items()}
        stellen = {p: [] for p in zeilen}
        with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(4) as werkbank:
            dauern = dict(zip(zeilen, werkbank.map(lambda p: aufnahme(arbeit, fertig, teile(platz, *zeilen[p]), Path(tmp) / f'{p}.ogg', knapp=True, stellen=stellen[p]), zeilen)))
            verzeichnis, blob = {}, b''
            alt, noch = bandinhalt(ziel), gueltig(repo, platz.split('/')[1])
            for p, d in dauern.items():
                if d:
                    roh = (Path(tmp) / f'{p}.ogg').read_bytes()
                    verzeichnis[str(p)] = [len(blob), len(roh), round(d * 1000), *([stellen[p]] if stellen[p] else [])]
                    blob += roh
            neu = len(verzeichnis)
            for p, (e, roh) in alt.items():
                if p in noch and p not in verzeichnis:
                    verzeichnis[p] = [len(blob), *e[1:]]
                    blob += roh
        kopf = json.dumps(verzeichnis, separators=(',', ':')).encode()
        ziel.write_bytes(len(kopf).to_bytes(4, 'little') + kopf + blob)
        print(platz, KURZ, neu, 'von', len(zeilen), 'Zeilen,', *([len(verzeichnis) - neu, 'behalten,'] if len(verzeichnis) > neu else ()), round(sum(d or 0 for d in dauern.values()) / 60, 1), 'Minuten,', round(len(blob) / 1e6, 2), 'MB; ohne Aufnahme:', *(repr(zeilen[p][1][:40]) for p, d in dauern.items() if not d))


# Mittlere Stimmlage der Sprecherinnen und Sprecher in Hertz, gemessen an ihren Aufnahmen.
STIMMLAGE = {'charles': 74, 'michael': 93, 'paul': 111, 'george': 116, 'eponine': 161, 'eve': 175, 'vera': 180, 'mary': 188, 'anna': 201, 'fantine': 204, 'jane': 207, 'azelma': 219, 'estelle': 238}


def hoehen(repo):
    """Schreibt lib/klang/stimmlage.dart: wie hoch jede Figur spricht, für gezeichnete Stimmbilder."""
    def hz(rollen):
        return ', '.join(f"'{wer}': {round(STIMMLAGE[r[0]] * 2 ** (r[1] / 12))}" for wer, r in sorted(rollen.items()) if '@' not in wer and isinstance(r, list) and isinstance(r[0], str) and r[0] in STIMMLAGE)

    kapitel, akten = BESETZUNG['kapitel'], {a: r for a, r in BESETZUNG.items() if a not in ('ich', 'kapitel', 'tagesfall', 'wachen', 'ohrenzeuge', 'post')}
    zeilen = [f"  '{a}': {{{hz({**akten.get(a, {}), **kapitel.get(a, {})})}}}," for a in [*akten, *(k for k in kapitel if k not in akten)]]
    (repo / 'lib/klang/stimmlage.dart').write_text('''// Erzeugt mit `werkstatt/stimme.py hoehen <repo>` aus der Besetzung. Nicht von Hand ändern.

/// Mittlere Stimmlage je Akte und Figur in Hertz; `*` gilt überall.
const Map<String, Map<String, int>> stimmlagen = {
''' + '\n'.join(zeilen) + '''
};

/// Wie hoch [wer] im Kapitel [kapitel] (`ravensmoor_03`) spricht, oder `null`.
int? stimmlage(String kapitel, String? wer) => stimmlagen[kapitel]?[wer] ?? stimmlagen[kapitel.split('_').take(kapitel.split('_').length - 1).join('_')]?[wer] ?? stimmlagen['*']?[wer];
''')


if __name__ == '__main__':
    befehl, *rest = (a for a in sys.argv[1:] if a != '--neu')
    if rest and rest[-1].startswith('--sprache='):
        KURZ = rest.pop().split('=')[1]
        STIMME, SPRACHE = SPRACHEN[KURZ]
    {f.__name__: f for f in (texte, kapitel, eigene, griffe, abendgriffe, luecken, wachen, ohrenzeuge, sendung, peilwagen, bunterabend, unruh, stummfilm, hotel, passagiere, maulwurf, stammrunde, rueckwaerts, tisch, elstern, vogelfrei, butler, kalender, buero, stadt, vorlesen, roman, gericht, post, sprechen, pruefen, atem, packen, baender, hoehen)}[befehl](*[Path(r) if '/' in r and not re.fullmatch(r'\d+/\d+', r) else r for r in rest])
