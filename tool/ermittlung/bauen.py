#!/usr/bin/env python3
"""Baut die Ermittlungskapitel aus ihren Drehbüchern.

Drehbuch: tool/ermittlung/<akte>/<nr>.txt (Deutsch und Englisch nebeneinander, Format in
tool/ermittlung/FORMAT.md). Ergebnis: content/ermittlung/<akte>/<nr>.json, die englische
Tafel content/sprachen/en/ermittlung_<akte>.json, content/ermittlung/index.json und
content/ermittlung/raetsel.json (alle Rätsel für das Rätselkabinett).

    python3 tool/ermittlung/bauen.py            alles bauen und prüfen
    python3 tool/ermittlung/bauen.py --pruefen  nichts schreiben, nur melden, welche Datei nicht zu ihrem Drehbuch passt
    python3 tool/ermittlung/bauen.py siegel_02  nur dieses Kapitel ausführlich prüfen (gebaut wird alles)
"""
import itertools
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parents[2]
QUELLEN = WURZEL / 'tool/ermittlung'
ZIEL = WURZEL / 'content/ermittlung'
TAFELN = WURZEL / 'content/sprachen/en'
RAETSEL = {'schloss', 'reihe', 'zuordnen', 'scheibe', 'gitter', 'auswahl', 'handgriff', 'schleichen'}


# Was eine Szene zeichnen kann, steht in der Anleitung; was dort fehlt, bliebe unsichtbar.
BILDER = set(re.findall(r'`([^`]+)`', next(z for z in (WURZEL / 'docs/HANDGRIFFE.md').read_text(encoding='utf-8').splitlines() if z.startswith('`was` ist eins von')))) - {'was'}

FALKENPLAETZE = set(re.findall(r"^    '(\w+)': \(ort:", (WURZEL / 'lib/handgriffe/bild/zehner.dart').read_text(encoding='utf-8'), re.M))
# Wer beim Danebensehen einen Namen hat (lib/handgriffe/bild/klasse.dart)
KLASSENKINDER = {'nuri', 'carla', 'bo', 'jette', 'milo', 'fritzi', 'kasimir', 'mailin', 'oskar'}
GERAEUSCHE = {'kokosnuss', 'donnerblech', 'erbsensieb', 'windmaschine', 'zellophan', 'handschuh', 'staerkebeutel', 'tuerchen', 'kieskiste', 'lineal', 'wasserschuessel'}


class Fehler(Exception):
    pass


def liste(v):
    return [x for x in (v or '').split(',') if x]


class Block:
    def __init__(self, kopf, nr):
        teile = kopf.split()
        self.typ, self.nr = teile[0], nr
        self.worte = [t for t in teile[1:] if '=' not in t]
        self.werte = dict(t.split('=', 1) for t in teile[1:] if '=' in t)
        self.texte = []  # (zeichen, wer, deutsch)
        self.kinder = []

    @property
    def id(self):
        if not self.worte:
            raise Fehler(f'Zeile {self.nr}: {self.typ} braucht eine Kennung')
        return self.worte[0]

    def nimm(self, ziel, *namen):
        for n in namen:
            if n in self.werte:
                ziel[n] = liste(self.werte[n])
        return ziel

    def zeilen(self, zeichen=''):
        return [t if wer is None else {'wer': wer, 'text': t} for z, wer, t in self.texte if z == zeichen]

    def folge(self, zeichen):
        """Wie `zeilen`, dazu die Zeilen ohne Zeichen, die darauf folgen: Erzähltes zwischen zwei Sätzen."""
        aus, dabei = [], False
        for z, wer, t in self.texte:
            dabei = z == zeichen or dabei and z == ''
            if dabei:
                aus.append(t if wer is None else {'wer': wer, 'text': t})
        return aus

    def worte_text(self, zeichen):
        return [t for z, _, t in self.texte if z == zeichen]


class Drehbuch:
    """Liest ein Drehbuch in Blöcke: `@block`, darin `+teil`, darin `++unterteil`."""

    def __init__(self, pfad):
        self.pfad = pfad
        self.en = {}
        self.bloecke = []
        stapel = []
        letzte = None
        for nr, roh in enumerate(pfad.read_text(encoding='utf-8').splitlines(), 1):
            z = roh.strip()
            if not z or z.startswith('//'):
                continue
            if z[0] == '@' or z[0] == '+':
                tiefe = 0 if z[0] == '@' else len(z) - len(z.lstrip('+'))
                b = Block(z.lstrip('@+'), nr)
                del stapel[tiefe:]
                if tiefe and len(stapel) < tiefe:
                    raise Fehler(f'{pfad.name}:{nr}: „{z}“ hängt in der Luft')
                (stapel[-1].kinder if stapel else self.bloecke).append(b)
                stapel.append(b)
                letzte = None
                continue
            if z.startswith('= '):
                if letzte is None:
                    raise Fehler(f'{pfad.name}:{nr}: englische Zeile ohne deutsche')
                if self.en.get(letzte, z[2:]) != z[2:]:
                    raise Fehler(f'{pfad.name}:{nr}: zwei Übersetzungen für „{letzte}“')
                self.en[letzte] = z[2:]
                letzte = None
                continue
            if letzte is not None:
                raise Fehler(f'{pfad.name}:{nr - 1}: ohne Englisch: „{letzte[:60]}“')
            zeichen, wer = '', None
            if z[0] in '#?!>-*$' and z[1:2] == ' ':
                zeichen, z = z[0], z[2:]
            if m := re.match(r'([a-z][a-z0-9_]*): (.+)', z):
                wer, z = m[1], m[2]
            if zeichen == '$':  # Wert eines Rätsels, ohne Übersetzung
                stapel[-1].texte.append(('$', wer, z))
                continue
            self._ziel(stapel, zeichen, wer).texte.append((zeichen, wer, z))
            letzte = z
        if letzte is not None:
            raise Fehler(f'{pfad.name}: ohne Englisch: „{letzte[:60]}“')

    @staticmethod
    def _ziel(stapel, zeichen, wer):
        """Hilfen und der Schluss eines Rätsels dürfen auch hinter dem letzten Teil stehen: Sie gehören trotzdem zum Rätsel."""
        teil = stapel[-1]
        b = stapel[-2] if len(stapel) > 1 else teil
        if b is teil or b.typ not in ('raetsel', 'bericht') or zeichen not in ('?', '!'):
            return teil
        if zeichen == '!' and teil.typ == 'karte' and any(w == 'handgriff' and 'wenden' in t for _, w, t in b.texte):
            return teil  # die Rückseite einer Karte, auch mehrere Zeilen
        if zeichen == '!' and teil.typ == 'haufen' and any(w == 'handgriff' and 'kasse' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn das Häufchen gezählt ist
        if zeichen == '!' and teil.typ == 'ding' and any(w == 'handgriff' and 'faust' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn er das falsche noch einmal bekommt
        if zeichen in '!?' and teil.typ == 'person' and any(w == 'handgriff' and ('verteilen' in t or 'waescheleine' in t) for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn er das Falsche bekommt, und was er von sich erzählt
        if zeichen in '!?' and teil.typ == 'platz' and any(w == 'handgriff' and 'querschnitt' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn er im falschen Zimmer steht, und was dasteht, wenn er im richtigen ist
        if zeichen == '?' and teil.typ == 'schloss' and any(w == 'handgriff' and 'schluesselbund' in t for _, w, t in b.texte):
            return teil  # was dasteht, wenn man das Schloss antippt
        if zeichen in '!?' and teil.typ == 'figur' and any(w == 'handgriff' and t.strip(' "') == 'tanz' for _, w, t in b.texte):
            return teil  # was gesagt wird, wenn die Figur sitzt, und was, wenn man sie noch einmal tanzt
        if zeichen == '!' and teil.typ in ('echt', 'band') and any(w == 'handgriff' and 'gegenton' in t for _, w, t in b.texte):
            return teil  # was jemand ruft
        if zeichen == '!' and teil.typ == 'figur' and any(w == 'handgriff' and 'klappbuch' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn die Figur beisammen ist
        if zeichen == '!' and teil.typ in ('last', 'dagegen') and any(w == 'handgriff' and 'entlasten' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn der Verdacht weg ist, und was dasteht, wenn etwas nichts wiegt
        if zeichen == '!' and teil.typ == 'teil' and any(w == 'handgriff' and 'radiobau' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn das Teil am falschen Platz liegt
        if zeichen == '!' and teil.typ == 'regler' and any(w == 'handgriff' and 'kopfhoerer' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn das Schild am Regler klebt
        if zeichen == '?' and teil.typ == 'leitung' and any(w == 'handgriff' and 'hausstrom' in t for _, w, t in b.texte):
            return teil  # was auf dem Zettel neben der Sicherung steht
        if zeichen == '!' and teil.typ == 'zeichen' and any(w == 'handgriff' and 'zeichensprache' in t for _, w, t in b.texte):
            return teil  # was dasteht, wenn man das Wort später selbst sagt
        if zeichen in '!?' and teil.typ == 'satz' and any(w == 'handgriff' and 'nachtragen' in t for _, w, t in b.texte):
            return teil  # was fälschlich dasteht, und was gesagt wird, wenn der Satz ganz ist
        if zeichen in '!?' and teil.typ == 'steht' and any(w == 'handgriff' and 'kette' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn er falsch steht oder schon zugepackt hat
        if zeichen == '!' and teil.typ == 'bild' and any(w == 'handgriff' and 'comic' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn das Bild noch nicht dran ist
        if zeichen == '?' and teil.typ == 'regel' and any(w == 'handgriff' and 'hausordnung' in t for _, w, t in b.texte):
            return teil  # was der Wachdienst zu jeder Bedingung fragt
        if zeichen == '!' and teil.typ == 'karte' and any(w == 'handgriff' and 'souffleur' in t for _, w, t in b.texte):
            return teil  # was dasteht, wenn man diese Karte an der falschen Stelle flüstert
        if zeichen in '!?' and teil.typ == 'zeile' and any(w == 'handgriff' and 'dienst' in t for _, w, t in b.texte):
            return teil  # was dasteht, wenn die Zeile noch nicht dran ist oder man nach dem Falschen greift
        if zeichen == '!' and teil.typ == 'stueck' and any(w == 'handgriff' and 'klebelade' in t for _, w, t in b.texte):
            return teil  # was gesagt wird, wenn das Stück noch nicht dran war
        if zeichen == '!' and teil.typ == 'schritt' and any(w == 'handgriff' and 'zeitraffer' in t for _, w, t in b.texte):
            return teil  # was gesagt wird, wenn die Hand noch nicht dran war
        if zeichen == '!' and teil.typ == 'satz' and any(w == 'handgriff' and 'kuerzen' in t for _, w, t in b.texte):
            return teil  # was gesagt wird, wenn der Satz noch nicht dran ist
        if zeichen == '!' and teil.typ == 'figur' and any(w == 'handgriff' and 'drahtschatten' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn diese Zeile zu weit oben steht
        if zeichen == '!' and teil.typ == 'zettel' and any(w == 'handgriff' and 'magnettafel' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn dieser Zettel am falschen Platz hängt
        if zeichen == '!' and teil.typ == 'satz' and any(w == 'handgriff' and 'protokoll' in t for _, w, t in b.texte):
            return teil  # was gesagt wird, wenn der Satz noch nicht dran ist
        if zeichen in '!?' and teil.typ == 'satz' and any(w == 'handgriff' and 'diktat' in t for _, w, t in b.texte):
            return teil  # was gefragt wird, wenn der Satz noch nicht dran ist, und was davon ankommt
        if zeichen in '!?' and teil.typ == 'blatt' and any(w == 'handgriff' and 'zurueckblaettern' in t for _, w, t in b.texte):
            return teil  # was man damals notiert hat, und was man nicht gesehen hat
        if zeichen == '!' and teil.typ == 'blatt' and any(w == 'handgriff' and 'knuell' in t for _, w, t in b.texte):
            return teil  # was jemand sagt, wenn der Satz im Brief zu früh kommt
        if zeichen == '!' and teil.typ == 'gang' and any(w == 'handgriff' and 'blitz' in t for _, w, t in b.texte):
            return teil  # was gerufen wird, bevor jemand losgeht
        if zeichen == '!' and teil.typ == 'runde' and any(w == 'handgriff' and 'pantomime' in t for _, w, t in b.texte):
            return teil  # was geschieht, wenn richtig geraten ist
        if zeichen == '!' and not teil.worte_text('!') and (
                teil.typ in ('schnipsel', 'person', 'antwort', 'schweigen', 'gast', 'zaehler', 'leitung', 'einstellung', 'zwerg', 'merkmal', 'schritt', 'zutat', 'ton') or teil.typ == 'moment' and wer
                or teil.typ == 'ding' and any(w == 'handgriff' and 'geraeusche' in t for _, w, t in b.texte)):
            return teil
        return teil if teil.typ == 'moment' and wer else b

    def alle(self, typ):
        return [b for b in self.bloecke if b.typ == typ]

    def eins(self, typ):
        b = self.alle(typ)
        if len(b) > 1:
            raise Fehler(f'{self.pfad.name}: @{typ} steht mehrfach da')
        return b[0] if b else None


def platz(v):
    if v == '-':
        return None
    m = re.fullmatch(r'([\d.]+)/([\d.]+)', v)
    return [float(m[1]), float(m[2])] if m else v


def zusammen(d, texte):
    """Mehrere Zeilen als ein Text, auch auf Englisch."""
    t = ' '.join(texte)
    d.en.setdefault(t, ' '.join(d.en[x] for x in texte))
    return t


def titel(b):
    t = b.worte_text('#')
    if len(t) != 1:
        raise Fehler(f'Zeile {b.nr}: @{b.typ} braucht genau einen Titel („# “)')
    return t[0]


def wert(v):
    """Wert aus einer Kopfzeile: Zahl, ja/nein oder Wort."""
    return {'ja': True, 'nein': False}[v] if v in ('ja', 'nein') else float(v) if re.fullmatch(r'-?\d*\.\d+', v) else int(v) if re.fullmatch(r'-?\d+', v) else v


# Was jemand bei `gebote` mit den Händen machen kann, siehe `lib/handgriffe/gebote_spiel.dart`.
GESTEN = ('karte', 'nase', 'winken', 'faecher', 'buch', 'strecken', 'niesen', 'finger')

# Wer in `lib/handgriffe/bild/hochzeitsbild.dart` am Tisch sitzt.
HOCHZEITSGAESTE = ('vater', 'edda', 'vetter', 'oma', 'renate', 'gisbert', 'schorsch', 'kind', 'tante')

# Was `lib/handgriffe/sterne_spiel.dart` am Himmel kennt.
STERNBILDER = ('wagen', 'kassiopeia', 'schwan', 'leier', 'kepheus', 'kleiner_wagen')

# Szenen zum Hören: `+satz greta schnitt=ja` + `# Name` + Text, `! ` sagt, warum es das nicht ist.
HOEREN = {'satz': 'saetze', 'schnipsel': 'schnipsel', 'person': 'personen', 'anruf': 'anruf', 'versteck': 'versteck', 'sender': 'sender', 'rede': 'gespraech'}


def gespraechsschritt(d, t):
    """Ein Schritt von `befragen`: `+ton`, `+gesicht` oder `+schweigen`, siehe docs/HANDGRIFFE.md."""
    s = {'art': t.typ} | {k: wert(v) for k, v in t.werte.items()}
    if text := t.worte_text(''):
        s['text'] = text[0]
    if t.typ == 'ton':
        s['antworten'] = [{k: wert(v) for k, v in a.werte.items()} | {'text': titel(a), 'antwort': a.worte_text('')[0]} for a in t.kinder]
        if not any(a['gut'] == 2 for a in s['antworten']):
            raise Fehler(f'Zeile {t.nr}: eine `++antwort` braucht gut=2')
    elif t.typ == 'gesicht':
        s['saetze'] = [{k: wert(v) for k, v in a.werte.items()} | {'text': a.worte_text('')[0]} for a in t.kinder]
        s['antwort'] = (t.worte_text('!') or t.kinder[-1].worte_text('!'))[0]
        if sum('verrat' in a for a in s['saetze']) != 1:
            raise Fehler(f'Zeile {t.nr}: genau ein `++satz` braucht verrat=')
    else:
        s |= {'zeilen': t.worte_text('-'), 'antwort': t.worte_text('!')[0], 'satz': t.worte_text('>')[0]}
    return s


def sitzordnung(szene):
    """Alle Sitzordnungen, die jede Regel erfüllen (höchstens zwei), siehe lib/handgriffe/tischordnung_spiel.dart."""
    oben, unten, links, rechts = (int(szene.get(k, v)) for k, v in (('oben', 4), ('unten', 4), ('links', 0), ('rechts', 0)))
    n, gaeste, marken = oben + rechts + unten + links, [g['id'] for g in szene['gaeste']], {m['id']: m['bei'] for m in szene.get('marken', [])}

    def neben(a, b):
        k, g = sorted((a, b))
        return g == k + 1 and (rechts or k != oben - 1) or bool(links) and k == 0 and g == n - 1

    def gegen(s):
        if rechts and s == oben:
            return n - 1 if links else None
        if links and s == n - 1:
            return oben if rechts else None
        return n - 1 - links - s if oben == unten else None

    def stimmt(r, sitz):
        wer = [w for w in r['wer'] if w not in marken]
        if not all(w in sitz for w in wer):
            return True
        p = [sitz[w] for w in wer]
        return {'neben': lambda: neben(*p), 'nicht': lambda: not neben(*p), 'gegenueber': lambda: gegen(p[0]) == p[1],
                'zwischen': lambda: neben(p[0], p[1]) and neben(p[0], p[2]), 'bei': lambda: p[0] in marken[r['wer'][1]],
                'nichtbei': lambda: p[0] not in marken[r['wer'][1]]}[r['art']]()

    gefunden = []

    def setze(i, sitz):
        if len(gefunden) > 1:
            return
        if i == len(gaeste):
            return gefunden.append(dict(sitz))
        for s in set(range(n)) - set(sitz.values()):
            neu = sitz | {gaeste[i]: s}
            if all(stimmt(r, neu) for r in szene['regeln'] if gaeste[i] in r['wer']):
                setze(i + 1, neu)

    setze(0, {})
    return gefunden


def rohrpost(szene):
    """Alle Stellungen der Weichen, bei denen jede Büchse ankommt (jede stößt die Weichen um, durch die sie fährt; wer klemmt, bleibt)."""
    weichen = {w['id']: w for w in szene['weichen']}
    ziele = {s['id'] for s in szene['stationen']}
    for w in weichen.values():
        for seite in ('links', 'rechts'):
            if w[seite] not in weichen.keys() | ziele:
                raise Fehler(f'Rohrpost: „{w["id"]}“ führt {seite} zu „{w[seite]}“, das gibt es nicht')
    fest = {k: w.get('steht', 'links') for k, w in weichen.items() if w.get('klemmt')}
    frei = [k for k in weichen if k not in fest]
    gut = []
    for wahl in itertools.product(('links', 'rechts'), repeat=len(frei)):
        stand = fest | dict(zip(frei, wahl))
        gestellt = dict(stand)
        for b in szene['buechsen']:
            wo = next(iter(weichen))
            while wo in weichen:
                seite = stand[wo]
                if wo not in fest:
                    stand[wo] = 'links' if seite == 'rechts' else 'rechts'
                wo = weichen[wo][seite]
            if wo != b['nach']:
                break
        else:
            gut.append(gestellt)
    return gut


def lupenzeichen(text, fehler):
    """Wie `Lupenblatt` im Spiel: jeder Buchstabe mit dem, was an ihm nicht stimmt."""
    fehler, n, aus = {f[0]: f[2:] for f in fehler.split(',') if f}, {}, set()
    for z in text.replace('\n', ' '):
        f = fehler.get(z, '')
        if f[-1:].isdigit():
            n[z] = n.get(z, 0) + 1
            f = '' if n[z] % int(f[-1]) else f[:-1]
        aus.add((z, f))
    return aus


def pruefe_doppellupe(d, b, szene):
    """Jedes Paar muss es in beiden Sprachen geben, und die verräterische Zeile muss auf dem Blatt stehen."""
    if len(szene.get('blaetter', [])) != 2 or not szene.get('paare'):
        raise Fehler(f'Zeile {b.nr}: doppellupe braucht `+blatt links`, `+blatt rechts` und wenigstens ein `+paar`')
    for uebersetzt in (lambda t: t, lambda t: d.en[t]):
        seiten = [lupenzeichen(uebersetzt(x['text']), x['fehler']) for x in szene['blaetter']]
        for p in szene['paare']:
            if not any(z == y == p['zeichen'] and (f or g) and (f == g) == p['gleich'] for z, f in seiten[0] for y, g in seiten[1]):
                raise Fehler(f'Zeile {b.nr}: das Paar „{p["zeichen"]}“ gibt es auf den Blättern nicht (auch auf Englisch nachsehen)')
        if s := szene.get('stelle'):
            if uebersetzt(s['zeile']) not in uebersetzt(szene['blaetter'][s['blatt'] == 'rechts']['text']).split('\n'):
                raise Fehler(f'Zeile {b.nr}: die Zeile „{s["zeile"]}“ steht nicht auf dem Blatt')


def handgriff(d, b, felder, kapitel):
    """Szene für lib/handgriffe/ aus einem Rätsel `art=handgriff`: ($-Angaben, +Teile) → (szene, Fund → Fakten)."""
    listen = {'fund': 'funde', 'ding': 'dinge', 'zier': 'zier', 'stelle': 'stellen', 'abdruck': 'abdruecke', 'karte': 'kartei', 'platz': 'plaetze', 'inhalt': 'inhalt'}
    szene = {'titel': titel(b), 'auftrag': ' '.join(b.worte_text('')), **felder}
    funde = {}
    if szene['auftrag'] not in d.en:
        d.en[szene['auftrag']] = ' '.join(d.en[t] for t in b.worte_text(''))
    for t in b.kinder:
        zeilen = t.worte_text('')
        if t.typ in ('aussagen', 'notizen'):
            szene[t.typ] = t.worte_text('-')
            continue
        if t.typ == 'karte' and szene['handgriff'] == 'wenden':
            # `+karte farbe=` mit `# Wem sie gehört`, Vorderseite, `! ` Rückseite, `> ` Bemerkung
            karte = {k: wert(v) for k, v in t.werte.items()} | {'name': titel(t)}
            for feld, zeichen in (('vorn', ''), ('hinten', '!'), ('dazu', '>')):
                if z := t.worte_text(zeichen):
                    karte[feld] = '\n'.join(z)
                    d.en[karte[feld]] = '\n'.join(d.en[x] for x in z)
            szene.setdefault('karten', []).append(karte)
            continue
        if t.typ == 'gast' and szene['handgriff'] == 'blindekuh':
            # `+gast baran klang=regung_summen`, `# Bumm, tss` (was man hört), drei `- `-Zeilen (Horchen, Hand, Ärmel), `! ` falsch geraten, `> ` erkannt
            if len(t.worte_text('-')) != 3:
                raise Fehler(f'Zeile {t.nr}: `+gast {t.id}` braucht drei `- `-Zeilen: Horchen, Hand, Ärmel')
            szene.setdefault('gaeste', []).append({'id': t.id, 'text': titel(t), 'klang': t.werte['klang'], 'zeilen': t.worte_text('-'), 'pech': zusammen(d, t.worte_text('!')), 'antwort': zusammen(d, t.worte_text('>'))})
            continue
        if t.typ == 'paar' and szene['handgriff'] == 'wunderkerzen':
            # `+paar wenk mit=enzo`, darunter, was geschieht, wenn ihre Wunderkerze angeht
            szene.setdefault('paare', []).append({'a': t.id, 'b': t.werte['mit'], 'text': zusammen(d, zeilen) if zeilen else ''})
            continue
        if t.typ in ('figur', 'anfang') and szene['handgriff'] == 'tanz':
            # `+figur bogen bahn=bogen schritte=r,l,r,-,h,v` mit `# ` Name, darunter, was vor dem Vortanzen gesagt wird, `! ` wenn sie sitzt, `? ` wenn man sie noch einmal tanzt
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
                continue
            x = {'id': t.id, 'titel': titel(t), 'bahn': t.werte.get('bahn', 'gerade'), 'schritte': liste(t.werte['schritte']), 'text': zusammen(d, zeilen), 'gut': zusammen(d, t.worte_text('!')), 'nochmal': zusammen(d, t.worte_text('?'))}
            if x['bahn'] not in ('gerade', 'bogen', 'kreis', 'acht') or set(x['schritte']) - set('rlhv-') or not {'r', 'l'} & set(x['schritte']) or len(x['schritte']) % 3:
                raise Fehler(f'Zeile {t.nr}: bahn=gerade, bogen, kreis oder acht, und Schritte aus r, l, h, v und - (immer drei je Takt)')
            fuesse = [z for z in x['schritte'] if z in 'rlh']
            if any(a == b for a, b in zip(fuesse, fuesse[1:])):
                raise Fehler(f'Zeile {t.nr}: zweimal hintereinander derselbe Fuß')
            if not x['gut'] or not x['nochmal']:
                raise Fehler(f'Zeile {t.nr}: Es fehlt, was gesagt wird, wenn die Figur sitzt (`! `) oder noch einmal getanzt wird (`? `)')
            szene.setdefault('figuren', []).append(x)
            continue
        if t.typ in ('statue', 'anfang') and szene['handgriff'] == 'statuen':
            # `+statue tazio art=wippt` mit `# ` Name, darunter, woran man diesen Menschen sonst erkennt (nur wer zappelt, steht auf einer Karte),
            # `> ` was er sagt, wenn man ihn erkennt, `! ` was er sagt, wenn man ihn für jemand anderen hält
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
                continue
            art = t.werte.get('art', 'still')
            if art not in ('still', 'wippt', 'niest', 'kichert', 'knistert', 'kratzt', 'nickt', 'schwankt', 'schielt'):
                raise Fehler(f'Zeile {t.nr}: art={art} gibt es nicht')
            x = {'id': t.id, 'art': art, 'name': titel(t), 'merkmal': zusammen(d, zeilen) if zeilen else '', 'gut': zusammen(d, t.worte_text('>')) if t.worte_text('>') else '', 'irrtum': zusammen(d, t.worte_text('!'))}
            if (art == 'still') == bool(x['merkmal'] and x['gut']):
                raise Fehler(f'Zeile {t.nr}: Wer zappelt, braucht ein Merkmal für die Karte und mit `> `, was er sagt, wenn man ihn erkennt. Wer stillsteht, braucht beides nicht')
            szene.setdefault('statuen', []).append(x)
            continue
        if t.typ in ('ruf', 'anfang', 'verweht') and szene['handgriff'] == 'zuruf':
            # `+ruf was` mit `# ` was drüben ankommen soll, `> ` was sie antworten, wenn es ankommt, je Wort `++wort graf richtig=ja` mit dem Wort
            # in Großbuchstaben und `! ` dem, was sie stattdessen verstehen. Über Wasser trägt nur, was kein E und kein I hat, in beiden Sprachen
            if t.typ != 'ruf':
                szene[t.typ] = zusammen(d, zeilen)
                continue
            x = {'id': t.id, 'frage': titel(t), 'antwort': zusammen(d, t.worte_text('>')), 'worte': [{'id': w.id, 'text': zusammen(d, w.worte_text('')), 'echo': zusammen(d, w.worte_text('!'))} | ({'richtig': True} if w.werte.get('richtig') == 'ja' else {}) for w in t.kinder]}
            if not 2 <= len(x['worte']) <= 4 or sum('richtig' in w for w in x['worte']) != 1 or not x['antwort']:
                raise Fehler(f'Zeile {t.nr}: `+ruf` braucht zwei bis vier `++wort`, genau eins davon mit richtig=ja, und mit `> ` die Antwort')
            for w in x['worte']:
                for s in (w['text'], d.en[w['text']]):
                    if s != s.upper() or len(s) > 18 or bool(set(s) & set('EIÉÈÊÍ')) == ('richtig' in w):
                        raise Fehler(f'Zeile {t.nr}: „{s}“: Großbuchstaben, höchstens 18, und nur das richtige Wort kommt ohne E und I aus')
                if bool(w['echo']) == ('richtig' in w):
                    raise Fehler(f'Zeile {t.nr}: „{w["text"]}“: Mit `! ` steht da, was sie verstehen, nur nicht beim richtigen')
            szene.setdefault('rufe', []).append(x)
            continue
        if t.typ == 'zaehler' and szene['handgriff'] == 'takt':
            # `+zaehler tuer zahl=9`, darunter, was geschieht, wenn sie mitzählen, und mit `! `, wenn sie wieder herausfallen
            szene.setdefault('zaehler', []).append({'bild': t.id, 'zahl': int(t.werte.get('zahl', 9)), 'text': zusammen(d, zeilen) if zeilen else ''} | ({'raus': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ in ('gast', 'marke') and szene['handgriff'] != 'zuzweit':
            # `tischordnung`: `+gast petersen` (unbekannte mit `# Name`), `+marke tuer bei=0,1` mit `# Tür`
            e = {'id': t.id} | ({'name': titel(t)} if t.worte_text('#') else {})
            if t.typ == 'marke':
                e['bei'] = [int(x) for x in liste(t.werte['bei'])]
            szene.setdefault('gaeste' if t.typ == 'gast' else 'marken', []).append(e)
            continue
        if t.typ == 'regel' and szene['handgriff'] != 'hausordnung':
            # `+regel neben=petersen,marlies`, darunter, wie es jemand sagt
            (art, wer), = t.werte.items()
            szene.setdefault('regeln', []).append({'art': art, 'wer': liste(wer), 'text': zeilen[0]})
            continue
        if t.typ in ('klopft', 'klopfe'):
            # `klopfen`: `+klopft` mit `# WER` und dem Gedanken dazu; `+klopfe`, darunter je Wort `++wort gut=ja` mit `# ICH` und dem, was dann geschieht
            for w in [t] if t.typ == 'klopft' else t.kinder:
                for wort in (titel(w), d.en[titel(w)]):
                    if not re.fullmatch('[A-IK-Z]{1,9}', wort):
                        raise Fehler(f'Zeile {w.nr}: „{wort}“ lässt sich nicht klopfen (nur Großbuchstaben, kein J)')
            if t.typ == 'klopfe' and not any(w.werte.get('gut') == 'ja' for w in t.kinder):
                raise Fehler(f'Zeile {t.nr}: ein `++wort` braucht gut=ja')
            szene.setdefault('schritte', []).append(
                {'hoer': titel(t), 'text': zusammen(d, zeilen) if zeilen else ''} if t.typ == 'klopft' else {'worte': [
                    {'wort': titel(w), 'text': zusammen(d, w.worte_text('')) if w.worte_text('') else ''} | {k: wert(v) for k, v in w.werte.items()} for w in t.kinder]})
            continue
        if t.typ in ('sende', 'lies') and szene['handgriff'] == 'blinken':
            # `blinken`: `+sende` (alle Lampen) oder `+lies` (das Schiff), je mit `# WORT` und dem, was danach geschieht
            for wort in (titel(t), d.en[titel(t)]):
                if not re.fullmatch('[A-Z]{1,6}', wort):
                    raise Fehler(f'Zeile {t.nr}: „{wort}“ lässt sich nicht blinken (nur Großbuchstaben, höchstens sechs)')
            szene.setdefault('schritte', []).append({t.typ: titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ in ('spruch', 'fehler') and szene['handgriff'] == 'knoten':
            # `knoten`: `+spruch` mit drei Zeilen `- `, `+fehler teich`, `+fehler baeume`, `+fehler selbst` mit einem Satz
            if t.typ == 'spruch':
                szene['spruch'] = t.worte_text('-')
            else:
                szene.setdefault('fehler', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            continue
        if t.typ in ('bild', 'pol', 'richtung') and szene['handgriff'] == 'sterne':
            # `sterne`: `+bild wagen`, `+pol` oder `+richtung sued`, je mit `# Name`, dem Text danach und bei der Richtung `! `, warum eine andere nicht stimmt
            if t.typ == 'bild' and t.id not in STERNBILDER:
                raise Fehler(f'Zeile {t.nr}: das Sternbild „{t.id}“ gibt es nicht (nur {", ".join(STERNBILDER)})')
            s = {'pol': True} if t.typ == 'pol' else {t.typ: t.id}
            szene.setdefault('schritte', []).append(s | {'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}) | {'warum': w for w in t.worte_text('!')})
            continue
        if t.typ == 'fang':
            # `magnet`: `+fang glas was=einmachglas x=62 tief=92 schwer=2 muss=ja gibt=f_x` und darunter, was man dazu denkt
            if t.werte.get('was') not in BILDER:
                raise Fehler(f'Zeile {t.nr}: „was={t.werte.get("was")}“ kann keine Szene zeichnen')
            szene.setdefault('funde', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items() if k != 'gibt'} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            if 'gibt' in t.werte:
                funde[t.id] = liste(t.werte['gibt'])
            continue
        if t.typ == 'blick':
            # `blicke`: `+blick edda`, `# Edda` und darunter, was man dazu denkt. Die Leute stehen in lib/handgriffe/bild/hochzeitsbild.dart.
            if t.id not in HOCHZEITSGAESTE:
                raise Fehler(f'Zeile {t.nr}: „{t.id}“ sitzt nicht auf dem Bild (nur {", ".join(HOCHZEITSGAESTE)})')
            szene.setdefault('blicke', []).append({'id': t.id, 'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ == 'gebot':
            # `gebote`: `+gebot zobel geste=karte preis=450 nebenbei=edda:faecher,milo:winken schauen=renate`, darunter, was der Auktionator danach sagt
            w = t.werte
            neben = [dict(zip(('wer', 'geste'), n.split(':'))) for n in liste(w.get('nebenbei', ''))]
            for g in [w['geste'], *(n['geste'] for n in neben)]:
                if g not in GESTEN:
                    raise Fehler(f'Zeile {t.nr}: die Geste „{g}“ gibt es nicht (nur {", ".join(GESTEN)})')
            szene.setdefault('gebote', []).append({'wer': t.id, 'geste': w['geste'], 'preis': int(w['preis']), 'nebenbei': neben, 'schauen': liste(w.get('schauen', ''))} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ == 'protest':
            # `gebote`: `+protest edda`, darunter, was jemand sagt, der gar nicht geboten hat. `bild` ist der Rahmen.
            szene.setdefault('proteste', []).append({'wer': t.id, 'text': zusammen(d, zeilen)})
            continue
        if t.typ in ('tafel', 'ausgerollt'):
            # `blicke`: `+tafel` mit dem halben Titel und darunter dem Rest, `+ausgerollt` mit dem Gedanken, wenn der Streifen offen liegt
            if t.typ == 'tafel':
                szene |= dict(zip(('tafel', 'tafel_rest'), zeilen))
            else:
                szene['ausgerollt'] = zusammen(d, zeilen)
            continue
        if t.typ in ('leitung', 'anschluss') and szene['handgriff'] == 'vermittlung':
            # `+leitung crane nach=foyer` mit `# Schild`, darunter, was man hört, und mit `! `, was geschieht, wenn es stimmt. Ohne `nach`
            # wartet der Anrufer. `+anschluss foyer`, darunter, was dort ein falscher Anrufer auslöst; ohne `# ` hat er kein Schild.
            e = {'id': t.id, 'name': titel(t) if t.worte_text('#') else ''}
            if t.typ == 'leitung':
                e |= {'ruf': zusammen(d, zeilen)} | ({'nach': t.werte['nach']} if 'nach' in t.werte else {}) | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {})
            else:
                e['falsch'] = zusammen(d, zeilen) if zeilen else ''
            szene.setdefault('leitungen' if t.typ == 'leitung' else 'anschluesse', []).append(e)
            continue
        if t.typ == 'kurbel':
            # `vermittlung`: Danach ruft man selbst an. Darunter, was jemand dazu sagt.
            szene['kurbel'] = zusammen(d, zeilen)
            continue
        if t.typ in ('hoert', 'pfeift', 'nochmal') and szene['handgriff'] == 'regler':
            # `regler`: was man hört, sobald er offen ist, was bei zu viel geschieht und was jemand sagt, wenn der Zeiger oben ist und die Nadel nicht im Grünen
            szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ == 'schritt' and szene['handgriff'] in ('maschine', 'handwerk', 'chemie'):
            # `+schritt auf teil=bremse art=ziehen langsam=ja`, darunter die Zeile der Anleitung (kommt auch als Tipp), mit `! `,
            # was geschieht, wenn es getan ist, und mit `> `, was jemand sagt, wenn man das Teil zu früh anfasst
            szene.setdefault('schritte', []).append(
                {'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | ({'text': zusammen(d, zeilen)} if zeilen else {})
                | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}) | ({'frueh': zusammen(d, t.worte_text('>'))} if t.worte_text('>') else {}))
            continue
        if t.typ == 'zutat' and szene['handgriff'] == 'kochen':
            # `+zutat kurkuma tat=streuen runden=3`, `# Kurkuma` (steht auf dem Zettel), darunter die Zeile des Rezepts, mit `! `,
            # was man danach denkt, und mit `> `, was jemand sagt, wenn sie zu früh kommt. `mit=ja` heißt: zusammen mit der vorigen
            szene.setdefault('schritte', []).append(
                {'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | ({'name': titel(t)} if t.worte_text('#') else {}) | ({'text': zusammen(d, zeilen)} if zeilen else {})
                | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}) | ({'frueh': zusammen(d, t.worte_text('>'))} if t.worte_text('>') else {}))
            continue
        if t.typ == 'ruf' and szene['handgriff'] in ('kochen', 'maschine', 'handwerk', 'chemie'):
            # `+ruf eile` (kochen: eile, erst, brennt, weint, nachsehen, spaeter; maschine: eile, laeuten, lahm, ungeduld, zukurz, zuweit, spaeter; chemie: warm, einer, nass, brodelt, zuviel, eile, spaeter), mehrere derselben Art der Reihe nach
            szene.setdefault('rufe', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            continue
        if t.typ == 'rat' and szene['handgriff'] in ('kochen', 'maschine', 'handwerk', 'chemie'):
            szene.setdefault('tipps', []).append({'text': zusammen(d, zeilen)})
            continue
        if t.typ == 'anfang' and szene['handgriff'] in ('kochen', 'maschine', 'handwerk', 'chemie'):
            szene['anfang'] = zusammen(d, zeilen)
            continue
        if t.typ == 'zettel' and szene['handgriff'] == 'handwerk':
            # `+zettel`, darunter mit `- ` die Zeilen, die im Bild auf Papier stehen (`zweiplaene`, `zettelriss`)
            szene['zeilen'] = t.worte_text('-')
            continue
        if t.typ == 'schritt' and szene['handgriff'] == 'taschenuhr':
            # `+schritt krone` (krone, deckel, feder, schrauben, werk), darunter der Zettel dazu (kommt als Tipp)
            # und mit `! `, was man denkt, wenn es gelungen ist
            szene.setdefault('schritte', []).append({'id': t.id, 'text': zusammen(d, zeilen)} | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'zufrueh' and szene['handgriff'] == 'taschenuhr':
            # `+zufrueh deckel` (deckel, schrauben, werk) oder `+zufrueh eile`, wenn die Feder zu schnell läuft
            szene.setdefault('zufrueh', {})[t.id] = zusammen(d, zeilen)
            continue
        if t.typ == 'anfang' and szene['handgriff'] == 'taschenuhr':
            szene['anfang'] = zusammen(d, zeilen)
            continue
        if t.typ == 'rolle' and szene['handgriff'] == 'waage':
            # `+rolle drei buch=21 wiegt=63 farbe=a8483e`, darunter, was dasteht, wenn sie gewogen ist
            szene.setdefault('rollen', []).append({'id': t.id} | {k: v if k == 'farbe' else wert(v) for k, v in t.werte.items()} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ in ('anfang', 'allein', 'ruf') and szene['handgriff'] == 'waage':
            szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ == 'daneben' and szene['handgriff'] == 'waage':
            szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('zeilen', 'anfang', 'bricht', 'daneben') and szene['handgriff'] == 'streifen':
            # `+zeilen`: je Zeile ein Streifen, in der richtigen Reihenfolge; `+bricht`, was jemand sagt, wenn man Verkohltes reißt
            if t.typ == 'zeilen':
                szene['zeilen'] = t.worte_text('')
            elif t.typ == 'daneben':
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ == 'ton' and szene['handgriff'] == 'hoerfolge':
            # `+ton tuer klang=szene_quietschen,klopfen1:0.8`, in der richtigen Reihenfolge, darunter, was es war, mit `! `, was jemand ruft
            szene.setdefault('bilder', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen)} | ({'ruf': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'bild' and szene['handgriff'] == 'bilderreihe':
            # `+bild telefon wer=zobel wasser=0.5 hand=ja`, in der richtigen Reihenfolge, darunter, was man darauf sieht
            szene.setdefault('bilder', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen)})
            continue
        if t.typ in ('anfang', 'daneben') and szene['handgriff'] in ('bilderreihe', 'hoerfolge'):
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('ding', 'anfang', 'danach', 'reisst', 'kampf', 'entgleitet', 'kippt', 'haelt') and szene['handgriff'] == 'faust':
            if t.typ == 'ding':
                # `+ding kordel form=kordel farbe=E8DFC8 miene=froh` mit `# Kordel`, darunter, was er beim ersten Mal sagt, mit `! `,
                # was er sagt, wenn er es noch einmal bekommt und es das falsche ist
                szene.setdefault('dinge', []).append({'id': t.id} | dict(t.werte) | {'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}) | ({'falsch': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('steht', 'anfang', 'daneben') and szene['handgriff'] == 'kette':
            if t.typ == 'steht':
                # `+steht frank` mit `# Frank`, darunter, wo er stehen will, mit `! `, was er sagt, wenn er falsch steht, und mit
                # `? `, was man sieht, wenn er schon zugepackt hat. Von vorn nach hinten, so wie es am Ende richtig ist
                szene.setdefault('leute', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'name': titel(t), 'wunsch': zusammen(d, zeilen)} | {w: zusammen(d, t.worte_text(z)) for z, w in (('!', 'falsch'), ('?', 'text')) if t.worte_text(z)})
            elif t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('station', 'anfang', 'acht', 'satz', 'fort') and szene['handgriff'] == 'dunkelgang':
            if t.typ == 'station':
                # `+station klappe` und darunter, was in dem Augenblick dasteht. Die acht Stationen liegen fest
                if t.id not in ('aufbruch', 'klappe', 'stoss', 'licht', 'gurt', 'greifen', 'schluessel', 'brot'):
                    raise Fehler(f'Zeile {t.nr}: die Station „{t.id}“ gibt es nicht')
                szene.setdefault('stationen', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('karte', 'anfang', 'psst', 'daneben') and szene['handgriff'] == 'souffleur':
            if t.typ == 'karte':
                # `+karte fenster geste=fenster pause=ja`, in der richtigen Reihenfolge, mit `# ` und dem Satz, darunter, was auf der
                # Bühne geschieht, mit `! `, was dasteht, wenn man sie an der falschen Stelle flüstert. `pause`: Danach schweigen alle
                if t.werte.get('geste') not in ('fenster', 'drohen', 'werben', 'ablegen', 'krone', 'platz', 'horchen', 'schwoeren'):
                    raise Fehler(f'Zeile {t.nr}: die Geste „{t.werte.get("geste")}“ gibt es nicht')
                szene.setdefault('karten', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'text': titel(t), 'tut': zusammen(d, zeilen)} | ({'falsch': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            elif t.typ == 'daneben':
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('streifen', 'sagt', 'anfang', 'stimmt') and szene['handgriff'] == 'fragestreifen':
            if t.typ == 'streifen':
                # `+streifen wort`, von oben nach unten, darunter je `++wort papier richtig=ja` ein Stück der Frage
                x = {'id': t.id, 'worte': [{'id': w.id, 'text': zusammen(d, w.worte_text(''))} | ({'richtig': True} if w.werte.get('richtig') == 'ja' else {}) for w in t.kinder]}
                if not 2 <= len(x['worte']) <= 6 or sum('richtig' in w for w in x['worte']) != 1:
                    raise Fehler(f'Zeile {t.nr}: `+streifen` braucht zwei bis sechs `++wort`, genau eins davon mit richtig=ja')
                szene.setdefault('streifen', []).append(x)
            elif t.typ == 'sagt':
                # `+sagt wort=papier wer=katze`, darunter, was darauf geantwortet wird. Was fehlt, ist egal. Die erste, die passt, gilt
                szene.setdefault('sagt', []).append({'wenn': dict(t.werte), 'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('fenster', 'anfang', 'zuwenig', 'mitte', 'hocker', 'stimmt', 'loeffel', 'servietten', 'gedeckt') and szene['handgriff'] == 'tischdecken':
            # `+fenster dritter leute=brenner,milo`, `+fenster keller ding=kessel`, darunter, was man dort sieht
            if t.typ == 'fenster':
                szene.setdefault('fenster', []).append({'id': t.id, 'leute': [x for x in t.werte.get('leute', '').split(',') if x]} | ({'ding': t.werte['ding']} if 'ding' in t.werte else {}) | {'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('spur', 'ding', 'anfang', 'suchen', 'leer', 'frage', 'da', 'nein', 'falsch', 'gereiht') and szene['handgriff'] == 'faehrte':
            # `+spur hin wer=burgwart art=stiefel punkte=17.5,42;31,33*3;18,16`, darunter, was man denkt, wenn man sie ganz gegangen ist. `*3`: dort
            # stand jemand drei Schritte lang, dazu passt `++halt`. `++lupe`: ein Abdruck aus der Nähe. luecke=1: links hinten fehlt ein Stollen
            zahl = lambda w: {k: (float(v) if k in ('x', 'y', 'gross', 'dreh', 'schritt', 'luecke', 'muss') else v) for k, v in w.items()}
            if t.typ == 'spur':
                szene.setdefault('spuren', []).append({'id': t.id} | zahl(t.werte) | ({'text': zusammen(d, zeilen)} if zeilen else {}) | {u.typ: zusammen(d, u.worte_text('')) for u in t.kinder})
            elif t.typ == 'ding':
                szene.setdefault('dinge', []).append({'was': t.id} | zahl(t.werte))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('werk', 'anfang', 'gleich', 'frage', 'ja', 'nein', 'selbst') and szene['handgriff'] == 'stoppuhr':
            # `+werk kuckuck nach=5`, darunter, was man denkt, wenn man es gemessen hat. `++nein`: wenn man bei der Frage darauf zeigt. Das erste geht richtig
            if t.typ == 'werk':
                szene.setdefault('werke', []).append({'id': t.id, 'nach': float(t.werte.get('nach', 0))} | ({'art': t.werte['art']} if 'art' in t.werte else {}) | ({'text': zusammen(d, zeilen)} if zeilen else {}) | {u.typ: zusammen(d, u.worte_text('')) for u in t.kinder})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('zeichen', 'anfang', 'falsch', 'nirgends', 'rest', 'fetzen', 'wort', 'fertig') and szene['handgriff'] == 'landkarte':
            # `+zeichen bahn art=zug wo=66,16;56,20;36,49`, darunter, was in der Legende steht, und mit `++da`, was man denkt, wenn es seinen Platz hat. Eines ohne `wo`
            if t.typ == 'zeichen':
                szene.setdefault('zeichen', []).append({'id': t.id, 'art': t.werte.get('art', t.id)} | ({'wo': t.werte['wo']} if 'wo' in t.werte else {}) | {'text': zusammen(d, zeilen)} | {u.typ: zusammen(d, u.worte_text('')) for u in t.kinder})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('reihe', 'anfang', 'loch', 'schere', 'abgesetzt', 'glatt', 'kerben') and szene['handgriff'] == 'scherenschnitt':
            # `+reihe` mit den Namen auf dem Foto von links, mit Kommas, und einem `?` dort, wo jemand fehlt
            szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'faecher', 'ganz', 'zuerst', 'zuletzt', 'stueck') and szene['handgriff'] == 'kerbzettel':
            if t.typ != 'stueck':
                szene[t.typ] = zusammen(d, zeilen)
                continue
            # `+stueck jahr=1891` (0: erst jetzt), `# Was darauf steht`, was man beim Anlegen denkt, `! ` was man denkt, wenn man das Jahr kennt
            stueck = {'text': titel(t)}
            if 'jahr' in t.werte:
                stueck['jahr'] = int(t.werte['jahr'])
            for feld, zeichen in (('sagt', ''), ('dazu', '!')):
                if z := t.worte_text(zeichen):
                    stueck[feld] = zusammen(d, z)
            szene.setdefault('stuecke', []).append(stueck)
            continue
        if t.typ in ('anfang', 'stimmt', 'fehlt', 'ganz', 'zettel') and szene['handgriff'] == 'kurbelrechner':
            # `+zettel stueck=11 preis=1202 bezahlt=13220` mit `# Fracht` und darunter `Kisten`. Statt `bezahlt=` auch `voll=600`: So viel war es einmal
            if t.typ == 'zettel':
                szene.setdefault('zettel', []).append({'titel': titel(t), 'ware': zusammen(d, zeilen)} | {k: int(v) for k, v in t.werte.items()})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'klemmt', 'gefunden', 'ganz', 'fach') and szene['handgriff'] == 'buecherwand':
            # `+fach` mit `# Schild`, darin je Buch ein `++band` (das gesuchte `++band gesucht=0`) mit `# Titel` und darunter, was man denkt, wenn man es herauszieht
            if t.typ == 'fach':
                szene.setdefault('faecher', []).append({'name': titel(t), 'baende': [{'titel': titel(u)} | ({'text': zusammen(d, z)} if (z := u.worte_text('')) else {}) | {k: v if k == 'bild' else int(v) for k, v in u.werte.items()} for u in t.kinder]})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'zettel', 'ganz', 'person', 'probe') and szene['handgriff'] == 'stofflupe':
            # `+person wer=merle stueck=strickjacke stoff=zopf farbe=2f5d43 gesucht=1`, von hinten nach vorn, darunter was man liest, wenn man sie einkreist.
            # `+probe stoff=cord` mit `# Name` kommt auf die Karte mit den Stoffproben.
            if t.typ == 'person':
                szene.setdefault('leute', []).append(({'name': titel(t)} if t.worte_text("#") else {}) | {k: v for k, v in t.werte.items() if k != 'gesucht'} | ({'gesucht': True} if t.werte.get('gesucht') else {}) | ({'text': z} if (z := zusammen(d, zeilen)) else {}))
            elif t.typ == 'probe':
                szene.setdefault('proben', []).append({'name': titel(t)} | dict(t.werte))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'voll', 'ganz', 'zettel', 'ding') and szene['handgriff'] == 'packen':
            # `+ding was=hemd farbe=e8e2d4 dreh=1 zahl=3`, mit `nein=1` will jemand nicht, dass es mitkommt. Darunter, was man beim Hineinlegen liest.
            if t.typ == 'ding':
                szene.setdefault('dinge', []).append({k: v if k == 'farbe' else wert(v) for k, v in t.werte.items() if k != 'nein'} | ({'nein': True} if t.werte.get('nein') else {}) | ({'text': z} if (z := zusammen(d, zeilen)) else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'frage', 'ganz', 'laut', 'echo', 'geraeusch', 'taub') and szene['handgriff'] == 'laermstreifen':
            # `+laut bild=glocke geste=schuetteln form=glocke klang=glocke minute=0`, mit `fehlt=1` steht es nicht auf dem Streifen.
            # Darunter: `# Schildchen` am Ding, eine Zeile für den Zettel, danach was man liest, wenn es verglichen ist.
            if t.typ == 'laut':
                if len(zeilen) < 2:
                    raise Fehler(f'Zeile {t.nr}: Unter `+laut` stehen `# Schildchen`, der Satz auf dem Zettel und was man danach liest')
                w = {k: v if k in ('bild', 'geste', 'form', 'klang') else wert(v) for k, v in t.werte.items() if k != 'fehlt'}
                szene.setdefault('laute', []).append(w | ({'fehlt': True} if t.werte.get('fehlt') else {}) | {'name': titel(t), 'zettel': zeilen[0], 'text': zusammen(d, zeilen[1:])})
            elif t.typ == 'echo':
                szene.setdefault('echos', []).append({'laut': wert(t.werte['laut']) - 1, 'minute': wert(t.werte['minute'])})
            elif t.typ == 'geraeusch':
                szene.setdefault('andere', []).append({'form': t.werte['form'], 'minute': wert(t.werte['minute'])})
            elif t.typ == 'taub':
                szene['taub'] = [wert(t.werte['von']), wert(t.werte['bis'])]
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'ganz', 'kante', 'nochmal', 'nochwie') and szene['handgriff'] == 'kantenprobe':
            # `+kante art=lineal`, darunter `# Schild`, die Zeile, die noch auf dem alten Papier steht, und was man liest, wenn es passt.
            # `+nochmal`: danach macht man es noch ein paar Mal genauso, jede Zeile steht auf einem Zettel.
            if t.typ == 'kante':
                if len(zeilen) < 2:
                    raise Fehler(f'Zeile {t.nr}: Unter `+kante` stehen `# Schild`, die Zeile auf dem alten Papier und was man liest, wenn es passt')
                szene.setdefault('kanten', []).append({'art': t.werte['art'], 'name': titel(t), 'zeile': zeilen[0], 'text': zusammen(d, zeilen[1:])})
            elif t.typ == 'nochmal':
                szene['nochmal'] = zeilen
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'ganz', 'links', 'rechts', 'figur', 'tut', 'satz') and szene['handgriff'] == 'kastanien':
            # `+figur art=dackel` mit `# Name`, danach `+tut probe=kopf` mit dem, was man bei dieser Figur liest.
            # `+satz probe=kopf soll=ein`: der Zettel, darunter (nur bei einer einzigen Figur), was man nach dem Ausprobieren liest.
            if t.typ == 'figur':
                szene.setdefault('figuren', []).append({'art': t.werte['art'], 'name': titel(t)})
            elif t.typ == 'tut':
                szene['figuren'][-1][t.werte['probe']] = zusammen(d, zeilen)
            elif t.typ == 'satz':
                szene.setdefault('saetze', []).append({'probe': t.werte['probe'], 'soll': t.werte['soll'], 'text': zeilen[0]} | ({'danach': zusammen(d, zeilen[1:])} if zeilen[1:] else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'ganz', 'tuch', 'satz') and szene['handgriff'] == 'tuchprobe':
            # `+satz gefuehl=waerme soll=warm`: ein Zettel. `+tuch art=boa` mit `# Name` und dem, was man hört, wenn es das falsche war.
            if t.typ == 'tuch':
                szene.setdefault('tuecher', []).append({'art': t.werte['art'], 'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            elif t.typ == 'satz':
                szene.setdefault('saetze', []).append({'gefuehl': t.werte['gefuehl'], 'soll': t.werte['soll'], 'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'ganz', 'kopf', 'zeile', 'schild') and szene['handgriff'] == 'kleiderstange':
            # `+zeile zahl=2` mit dem, was auf der Quittung steht. `+schild was=feder zu=3` mit `# Name` (steht auf der Rückseite) und der Notiz.
            # `zu` zählt die Zeilen ab eins. Genau ein Schild hat keine Zeile. `boden` heißt: Es liegt auf dem Boden, der Bügel ist fort.
            if t.typ == 'zeile':
                szene.setdefault('zeilen', []).append({'text': zusammen(d, zeilen)} | ({'zahl': int(t.werte['zahl'])} if 'zahl' in t.werte else {}))
            elif t.typ == 'schild':
                szene.setdefault('schilder', []).append({'was': t.werte['was'], 'name': titel(t), 'text': zusammen(d, zeilen)} | ({'zu': int(t.werte['zu']) - 1} if 'zu' in t.werte else {}) | ({'boden': True} if 'boden' in t.werte else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'ding') and szene['handgriff'] == 'handyfoto':
            # `+ding art=tasche von=34 bis=100 seltsam=ja` mit dem, was man dazu denkt. Ohne `seltsam` ist es gewöhnlich und steht nur im Weg.
            if t.typ == 'ding':
                szene.setdefault('dinge', []).append({'art': t.werte['art'], 'text': zusammen(d, zeilen)} | {w: int(t.werte[w]) for w in ('von', 'bis') if w in t.werte} | ({'seltsam': True} if 'seltsam' in t.werte else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'regel', 'sehen', 'falschding', 'falschzeichen', 'stimmtnicht') and szene['handgriff'] == 'hausordnung':
            # `+regel nr=17 ding=lampe wenn=tag` mit `# ` und der Regel, `? ` und der Frage zu jeder Bedingung, darunter, was beim Stempeln
            # gesagt wird. Ohne `ding` gilt sie für nichts, und der Text sagt, warum. `+sehen art=uhr` ist, was man beim Ansehen denkt.
            if t.typ == 'regel':
                r = {'nr': int(t.werte['nr']), 'text': titel(t)} | {k: t.werte[k] for k in ('ding', 'wenn', 'ausser') if k in t.werte} | ({'nebenbei': True} if t.werte.get('nebenbei') == 'ja' else {})
                if zeilen:
                    r['gut' if 'ding' in r else 'nein'] = zusammen(d, zeilen)
                if t.worte_text('?'):
                    r['fragen'] = t.worte_text('?')
                szene.setdefault('regeln', []).append(r)
            elif t.typ == 'sehen':
                szene.setdefault('sehen', {})[t.werte['art']] = zusammen(d, zeilen)
            elif t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault(t.typ, []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('anfang', 'tuer', 'weg', 'fehlt') and szene['handgriff'] == 'laufweg':
            # `+tuer nr=1` mit `# ` und dem Schild, `+weg von=1 nach=1 klang=pp|pp` mit dem, was man zu diesem Weg denkt.
            if t.typ == 'tuer':
                szene.setdefault('tueren', []).append({'nr': int(t.werte['nr']), 'name': titel(t)})
            elif t.typ == 'weg':
                szene.setdefault('wege', []).append({'von': int(t.werte['von']), 'nach': int(t.werte['nach'])} | ({'klang': t.werte['klang']} if 'klang' in t.werte else {}) | {'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'zettel') and szene['handgriff'] == 'schreibprobe':
            # `+zettel form=etikett macken=a:hoch,r:schief` mit `# ` und dem, was darauf steht. `macken=keine`: von einer Maschine ohne Fehler.
            if t.typ == 'zettel':
                z = {'text': titel(t)} | ({'form': 'etikett'} if t.werte.get('form') == 'etikett' else {})
                if 'macken' in t.werte:
                    z['macken'] = {} if t.werte['macken'] == 'keine' else dict(m.split(':') for m in t.werte['macken'].split(','))
                if zeilen:
                    z['gut'] = zusammen(d, zeilen)
                szene.setdefault('zettel', []).append(z)
            else:
                szene['anfang'] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'dienst', 'fund', 'mitte', 'stern') and szene['handgriff'] == 'wochenplan':
            # `+dienst wer=Immel von=12-7 bis=1-2`, `+fund bild=… tag=12-20 seite=nach` mit `# ` (Schildchen), darunter, was man davon weiß,
            # und was dasteht, wenn es auf dem falschen Tag liegt. `+mitte bild=…` ist das, um das es geht.
            if t.typ == 'dienst':
                szene.setdefault('dienst', []).append({k: t.werte[k] for k in ('wer', 'von', 'bis')})
            elif t.typ == 'fund':
                if len(zeilen) != 2:
                    raise Fehler(f'Zeile {t.nr}: `+fund` braucht zwei Zeilen: was man davon weiß und was beim falschen Tag dasteht')
                szene.setdefault('funde', []).append({'name': titel(t), 'bild': t.werte['bild'], 'tag': t.werte['tag'], 'seite': t.werte['seite'], 'text': zeilen[0], 'falsch': zeilen[1]})
            elif t.typ == 'mitte':
                szene['mitte'] = {'bild': t.werte['bild'], 'name': titel(t)}
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'frage', 'hell', 'farbe', 'regler', 'handy') and szene['handgriff'] == 'zwilling':
            # `+regler was=schrift von=4 ziel=62`, `+farbe grad=150 stark=45` und darunter, was dabei auffällt, `+hell` ebenso.
            # `+handy wer=ahmet was=akku ab=85 bis=100` mit `# ` (Name), darunter, woran man es erkennt und was dasteht, wenn man es fälschlich wählt.
            # `+handy wer=can richtig=ja` ist das gesuchte.
            if t.typ == 'regler':
                szene.setdefault('regler', []).append({'was': t.werte['was'], 'von': float(t.werte['von']), 'ziel': float(t.werte['ziel'])})
            elif t.typ == 'handy':
                p = {'wer': t.werte['wer'], 'name': titel(t)}
                if t.werte.get('richtig') == 'ja':
                    p['richtig'] = True
                else:
                    if len(zeilen) != 2:
                        raise Fehler(f'Zeile {t.nr}: `+handy` braucht zwei Zeilen: woran man es erkennt und was dasteht, wenn man es fälschlich wählt')
                    p |= {'was': t.werte['was'], 'ab': float(t.werte['ab']), 'bis': float(t.werte['bis']), 'text': zeilen[0], 'falsch': zeilen[1]}
                if aus := {k: t.werte[k] for k in ('coat', 'hair', 'skin', 'hat', 'build', 'outfit', 'gender', 'headColor') if k in t.werte}:
                    p['look'] = aus
                szene.setdefault('leute', []).append(p)
            elif t.typ == 'farbe':
                szene['farbe'] = {'grad': float(t.werte['grad']), 'stark': float(t.werte['stark'])}
                if zeilen:
                    szene['farbtext'] = zusammen(d, zeilen)
            else:
                szene['helltext' if t.typ == 'hell' else t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'dann', 'frage', 'falsch', 'heute', 'blatt', 'ziel') and szene['handgriff'] == 'mitschrift':
            # `+heute` mit `# ` (was auf dem eigenen Zettel steht), `+blatt folge=18.4 klang=szene_haengt kreis=0.769` mit `# `,
            # `+ziel blatt=-1 von=9.4 bis=13` und darunter, was dazu zu sagen ist. Sekunden mit Klang sind positiv, Pausen negativ.
            if t.typ == 'heute':
                szene['name'] = titel(t)
            elif t.typ == 'blatt':
                b = {'name': titel(t), 'folge': [float(x) for x in t.werte['folge'].split(',')]}
                if 'klang' in t.werte:
                    b['klang'] = t.werte['klang']
                if 'kreis' in t.werte:
                    b['kreis'] = float(t.werte['kreis'])
                szene.setdefault('blaetter', []).append(b)
            elif t.typ == 'ziel':
                z = {'blatt': int(t.werte['blatt']), 'text': zusammen(d, zeilen)}
                for k in ('von', 'bis'):
                    if k in t.werte:
                        z[k] = float(t.werte[k])
                szene.setdefault('ziele', []).append(z)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'frage', 'falsch', 'rest', 'person', 'ding') and szene['handgriff'] == 'verteilen':
            # `+person leyla` mit `# ` (Name), darunter, was sie sagt, wenn sie ihres bekommt; `? ` davor: was sie von sich erzählt, `! `: wenn es das Falsche ist.
            # `+person niemand stuhl=ja` ist ein leerer Platz. `+ding bild=rucksack wem=tugba drin=zettel,klebeband` mit `# ` (Name), darunter, was man darin sieht;
            # haube=ja: unter einer silbernen Haube; farbe=2F7F86.
            if t.typ == 'person':
                # hat=none und dergleichen gehen dem vor, wie die Person im Kapitel aussieht
                p = {'wer': t.id, 'name': titel(t)}
                if zeilen:
                    p['dank'] = zusammen(d, zeilen)
                for zeichen, feld in (('?', 'vor'), ('!', 'nein')):
                    if t.worte_text(zeichen):
                        p[feld] = zusammen(d, t.worte_text(zeichen))
                if t.werte.get('stuhl') == 'ja':
                    p['stuhl'] = True
                if aus := {k: t.werte[k] for k in ('coat', 'hair', 'skin', 'hat', 'build', 'outfit', 'gender', 'headColor') if k in t.werte}:
                    p['look'] = aus
                szene.setdefault('leute', []).append(p)
            elif t.typ == 'ding':
                g = {'bild': t.werte['bild'], 'wem': t.werte.get('wem', ''), 'name': titel(t)}
                if zeilen:
                    g['text'] = zusammen(d, zeilen)
                if 'drin' in t.werte:
                    g['drin'] = t.werte['drin'].split(',')
                if 'farbe' in t.werte:
                    g['farbe'] = t.werte['farbe']
                if t.werte.get('haube') == 'ja':
                    g['haube'] = True
                szene.setdefault('dinge', []).append(g)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'falsch', 'ganz', 'schilder', 'platz') and szene['handgriff'] == 'querschnitt':
            # `+platz raum=bett wer=witwe geste=schlafen` mit `# ` und dem Zimmer, darunter, was sie von sich sagt, wenn man sie nimmt (mit `$ dunkel`: was man aus dem Zimmer
            # hört, dazu `klang=szene_ruehren`). `? `: was sie im falschen Zimmer sagt. `! `: was dasteht, wenn sie richtig steht. Ohne `wer` bleibt das Zimmer leer.
            # `von=murat`: Diesen Satz sagt nicht die Figur selbst, sondern Marek über sie; `von=niemand`: das steht nur da.
            # `+schilder` sind Namen für die Figuren, eine Zeile je `+platz` mit `wer`, wenn der Vorname nicht reicht.
            if t.typ == 'schilder':
                szene['schilder'] = [zusammen(d, [z]) for z in zeilen]
                continue
            if t.typ != 'platz':
                szene[t.typ] = zusammen(d, zeilen)
                continue
            x = {'raum': t.werte['raum'], 'text': titel(t)} | {k: t.werte[k] for k in ('wer', 'von', 'geste', 'klang') if k in t.werte}
            if zeilen:
                x['hoert' if szene.get('dunkel') else 'sagt'] = zusammen(d, zeilen)
            for zeichen, feld in (('?', 'nein'), ('!', 'da')):
                if t.worte_text(zeichen):
                    x[feld] = zusammen(d, t.worte_text(zeichen))
            if aus := {k: t.werte[k] for k in ('coat', 'hair', 'skin', 'hat', 'build', 'outfit', 'gender', 'headColor') if k in t.werte}:
                x['look'] = aus
            szene.setdefault('plaetze', []).append(x)
            continue
        if t.typ in ('anfang', 'ganz', 'schloss', 'schluessel') and szene['handgriff'] == 'schluesselbund':
            # `+schloss ort=tor stoff=rost bart=1011 gang=schwer` mit `# ` und dem Schild, `? ` beim Antippen, darunter, was dasteht, wenn es offen ist.
            # `+schluessel griff=ring stoff=rost bart=1011 lang=26` und darunter, was dasteht, wenn man ihn in die Hand nimmt.
            if t.typ in ('schloss', 'schluessel'):
                x = {k: (float(v) if '.' in v else int(v)) if k == 'lang' else (v == 'ja' if k == 'blank' else v) for k, v in t.werte.items()}
                if t.typ == 'schloss':
                    x['name'] = titel(t)
                    if t.worte_text('?'):
                        x['text'] = zusammen(d, t.worte_text('?'))
                    x['auf'] = zusammen(d, zeilen)
                else:
                    x['text'] = zusammen(d, zeilen)
                szene.setdefault({'schloss': 'schloesser'}.get(t.typ, t.typ), []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('heute', 'anfang', 'suche', 'ziehe', 'nicht', 'blatt', 'hingesehen', 'auchda') and szene['handgriff'] == 'zurueckblaettern':
            # `+blatt theke` mit `# ` (Überschrift): was er gesagt hat, `? `: was man dazu notiert hat, `! `: was man nicht gesehen hat. Das jüngste Blatt zuerst.
            # Dahinter `+hingesehen teller`: wohin man gesehen hat, je Zeile ein Satz, wenn es den Blick zurückzieht. `+auchda fenster`: was sonst noch da war.
            if t.typ == 'blatt':
                szene.setdefault('blaetter', []).append({'bild': t.id, 'titel': titel(t), 'sagt': zusammen(d, zeilen), 'notiz': zusammen(d, t.worte_text('?')), 'dort': zusammen(d, t.worte_text('!')), 'ruft': [], 'dinge': []})
            elif t.typ == 'hingesehen':
                szene['blaetter'][-1]['ruft'] = [zusammen(d, [z]) for z in zeilen]
                szene['blaetter'][-1]['dinge'].append({'id': t.id, 'richtig': True})
            elif t.typ == 'auchda':
                szene['blaetter'][-1]['dinge'].append({'id': t.id, 'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'boe', 'wieder', 'person', 'riss') and szene['handgriff'] == 'waescheleine':
            # `+person konrad` mit `# ` (Name), darunter, was er zu seinem Bild sagt; `? ` davor: was er von sich aus erzählt, `! `: zu einem fremden Bild.
            # `+riss konrad`: sein Scherenschnitt, darunter, was man darauf sieht, mit `$ umdrehen: true`: was hinten steht. In dieser Reihenfolge liegen sie im Sand.
            if t.typ == 'person':
                p = {'wer': t.id, 'name': titel(t)}
                if zeilen:
                    p['dank'] = zusammen(d, zeilen)
                for zeichen, feld in (('?', 'vor'), ('!', 'nein')):
                    if t.worte_text(zeichen):
                        p[feld] = zusammen(d, t.worte_text(zeichen))
                szene.setdefault('leute', []).append(p)
            elif t.typ == 'riss':
                szene.setdefault('bilder', []).append({'wer': t.id, 'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('zeile', 'zauber', 'glyphe', 'stumm') and szene['handgriff'] == 'zauberwand':
            # `+zeile z1 bilder=zwiebel,messer`: eine Zeile im Heft. `+zauber schnitt was=messer auf=zwiebel wird=zwiebel_klein mal=3 zeile=1`: was geschieht, eine Zeile je Mal.
            # `+glyphe vogel`: was einem zu einem Zeichen einfällt, das zu nichts gut ist. `+stumm`: wenn zwei nichts miteinander zu tun haben.
            w = [zusammen(d, [z]) for z in zeilen]
            if t.typ == 'zeile':
                szene.setdefault('zeilen', []).append({'bilder': t.werte['bilder'], 'text': w[0]})
            elif t.typ == 'zauber':
                szene.setdefault('regeln', []).append({**{k: t.werte[k] for k in ('was', 'auf', 'wird', 'rest', 'malt') if k in t.werte}, **{k: int(t.werte[k]) for k in ('mal', 'zeile') if k in t.werte}, 'texte': [{'text': x} for x in w]})
            elif t.typ == 'glyphe':
                szene.setdefault('glyphen', {})[t.id] = w[0]
            else:
                szene['stumm'] = [{'text': x} for x in w]
            continue
        if t.typ in ('amtsperson', 'einwand', 'abschnitt') and szene['handgriff'] == 'schlupfloch':
            # `+amtsperson bodkin`: was auf dem Buch steht, was die Person zum verbietenden Satz sagt, und dann lauter Sprüche für alle anderen.
            # `+einwand apfel bild=apfel`: Name, Anhänger vorher, Anhänger nachher, der Einwand, die Antwort.
            # `+abschnitt speisen gegen=1:apfel loch=2:birne,3:tuch`: Überschrift und zwei bis vier Sätze. `gegen`: Satz eins verbietet den Apfel. `loch`: hier passt etwas hindurch, die dünne Stelle steht zwischen zwei `|`.
            w = [zusammen(d, [z]) for z in zeilen]
            if t.typ == 'amtsperson':
                eigen = szene.get('aussehen')
                szene.update({**({'aussehen': eigen} if eigen else {}), 'wer': t.id, 'band': w[0], 'verboten': w[1], 'nein': [{'text': x} for x in w[2:]]})
            elif t.typ == 'einwand':
                if len(w) != 5:
                    raise Fehler(f'Zeile {t.nr}: `+einwand` braucht fünf Zeilen: Name, vorher, nachher, Einwand, Antwort')
                szene.setdefault('sachen', []).append({'id': t.id, 'bild': t.werte['bild'], **({'farbe': t.werte['farbe']} if 'farbe' in t.werte else {}), 'name': w[0], 'vorher': w[1], 'nachher': w[2], 'sagt': w[3], 'gut': w[4]})
            else:
                bei = {k: dict((int(x.split(':')[0]), x.split(':')[1]) for x in t.werte[a].split(',')) if a in t.werte else {} for k, a in (('gegen', 'gegen'), ('fuer', 'loch'))}
                szene.setdefault('seiten', []).append({'titel': w[0], 'saetze': [{'text': x, **{k: v[n] for k, v in bei.items() if n in v}} for n, x in enumerate(w[1:], 1)]})
            continue
        if t.typ in ('patient', 'befund', 'kartei') and szene['handgriff'] == 'sprechstunde':
            # `+patient neffe tut=bauch`: Name und was er zur Begrüßung sagt. Dahinter `+befund neffe_herz wo=herz ist=walzer`: was man an dieser Stelle hört oder sieht.
            # `+kartei neffe`: eine Karte ohne Namen, und wem sie gehört.
            w = [zusammen(d, [z]) for z in zeilen]
            if t.typ == 'patient':
                eigen = szene.get('aussehen', {}).get(t.id)
                szene.setdefault('patienten', []).append({'wer': t.id, **({'aussehen': eigen} if eigen else {}), 'name': w[0], 'tut': t.werte.get('tut', ''), 'sagt': w[1] if len(w) > 1 else '', 'befunde': []})
            elif t.typ == 'befund':
                szene['patienten'][-1]['befunde'].append({'wo': t.werte['wo'], 'ist': t.werte['ist'], 'text': zusammen(d, zeilen)})
            else:
                szene.setdefault('kartei', []).append({'wem': t.id, 'text': zusammen(d, zeilen)})
            continue
        if t.typ in ('mittel', 'haustuer') and szene['handgriff'] == 'herauslocken':
            # `+mittel ofen art=rufen wer=jette`: womit man jemanden vor die Tür bekommt, eine Zeile für die Karte.
            # `+haustuer mandel tut=backt lockt=ofen`: Name am Schild, was man durch die Tür hört, was beim Herauskommen, was beim Falschen.
            if t.typ == 'mittel':
                szene.setdefault('mittel', []).append({'id': t.id, 'art': t.werte['art'], 'text': zusammen(d, zeilen), **{k: t.werte[k] for k in ('was', 'wer') if k in t.werte}})
            else:
                eigen = szene.get('aussehen', {}).get(t.id)
                w = [zusammen(d, [z]) for z in zeilen]
                if len(w) != 4:
                    raise Fehler(f'Zeile {t.nr}: `+haustuer` braucht vier Zeilen: Name, Horchen, Herauskommen, Nein')
                szene.setdefault('tueren', []).append({**({'aussehen': eigen} if eigen else {'wer': t.id}), 'name': w[0], 'tut': t.werte['tut'], 'lockt': t.werte['lockt'], 'lausch': w[1], 'kommt': w[2], 'nein': w[3]})
            continue
        if t.typ in ('singt', 'chor') and szene['handgriff'] == 'dirigieren':
            # `+singt laterne`: die Frage, wie das Lied heißt, und was zu lesen ist, wenn es passt. Ohne Frage (nur ein Titel) liegt das Blatt bloß dabei.
            # `+chor`: was der Chorleiter zum falschen Lied sagt, wenn die Laterne ihn erwischt und wenn es zu schnell geht.
            if t.typ == 'chor':
                szene.update({k: zusammen(d, [z]) for k, z in zip(('falsch', 'ertappt', 'schnell'), zeilen)})
            else:
                w = [zusammen(d, [z]) for z in zeilen]
                szene.setdefault('lieder', []).append({'lied': t.id, 'titel': w[1] if len(w) > 1 else w[0]})
                if len(w) > 1:
                    szene.setdefault('fragen', []).append({'lied': t.id, 'text': w[0], **({'gut': w[2]} if len(w) > 2 else {})})
            continue
        if t.typ == 'gestaendnis' and szene['handgriff'] == 'nachstellen':
            # `+gestaendnis waiter art=gong [um=0:57 mit=student zahl=6]`: Name, was beim Aussuchen, nach einem sachten und nach einem kräftigen Versuch zu hören ist
            # (die beiden fehlen bei `uhr` und `kisten`), was am Ende auf dem Zettel steht, und was die Person dazu sagt.
            dauert = t.werte.get('art') in ('uhr', 'kisten')
            x = {'wer': t.id, 'art': t.werte.get('art', ''), **{k: t.werte[k] for k in ('um', 'mit') if k in t.werte}, **({'zahl': int(t.werte['zahl'])} if 'zahl' in t.werte else {})}
            szene.setdefault('gestaendnisse', []).append({**x, **{k: zusammen(d, [z]) for k, z in zip(('name', 'sagt', 'grund', 'ende') if dauert else ('name', 'sagt', 'leise', 'laut', 'grund', 'ende'), zeilen)}})
            continue
        if t.typ in ('tuer', 'stempel', 'brief') and szene['handgriff'] == 'zustellen':
            # `+tuer id was=umzug`: Name auf dem Brief, was beim Klingeln, was nach dem Stempel zu hören ist. `+stempel id was=umzug`: was er heißt,
            # und was zu hören ist, wenn er nicht passt. `+brief id was=umzug zahl=4`: ein Brief zum Schluss, dazu die Frage und was zur falschen Tür zu hören ist.
            felder = {'tuer': ('name', 'klingelt', 'danach'), 'stempel': ('wort', 'falsch'), 'brief': ('text', 'nein')}[t.typ]
            x = {'was': t.werte.get('was', ''), **({'zahl': int(t.werte.get('zahl', 1))} if t.typ == 'brief' else {}), **{k: zusammen(d, [z]) for k, z in zip(felder, zeilen)}}
            if t.typ == 'brief':
                szene['frage'] = x
            else:
                szene.setdefault('tueren' if t.typ == 'tuer' else 'stempel', []).append(x)
            continue
        if t.typ == 'kerze' and szene['handgriff'] == 'kerzen':
            # `+kerze lady um=22:30 halter=griff`: Name auf dem Schild, die Uhrzeit in Worten, dazu, was man dabei merkt.
            szene.setdefault('kerzen', []).append({'um': t.werte.get('um', ''), 'halter': t.werte.get('halter', 'leuchter'), **{k: zusammen(d, [z]) for k, z in zip(('name', 'zeit', 'danach'), zeilen)}})
            continue
        if t.typ in ('garn', 'stueck') and szene['handgriff'] == 'stricken':
            # `+garn rosa farbe=E493AC`: ein Knäuel. `+stueck ring garn=rosa art=locker`: die Stunde, wie das Stück aussieht, dazu, was man dann sieht. Das älteste Stück zuerst.
            if t.typ == 'garn':
                szene.setdefault('garne', []).append({'id': t.id, 'farbe': t.werte.get('farbe', '')})
            else:
                szene.setdefault('stuecke', []).append({**{k: t.werte[k] for k in ('garn', 'art') if k in t.werte}, **{k: zusammen(d, [z]) for k, z in zip(('stunde', 'name', 'danach'), zeilen)}})
            continue
        if t.typ in ('anfang', 'freund', 'fremd', 'botschaft', 'satz') and szene['handgriff'] == 'doppelsinn':
            # `+freund hein ort=boot`: Name. `+botschaft flut`: was ankommen soll. `+satz besuch fuer=flut freund=flut fremd=krone`: der Satz, dazu, was daraus wird. Woran beide denken, ist je ein Bild.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            elif t.typ in ('freund', 'fremd'):
                szene |= {t.typ: t.id, f'{t.typ}_name': zusammen(d, zeilen), f'{t.typ}_ort': t.werte.get('ort', '')}
            elif t.typ == 'botschaft':
                szene.setdefault('botschaften', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            else:
                szene.setdefault('saetze', []).append({**{k: t.werte[k] for k in ('fuer', 'art', 'freund', 'fremd') if k in t.werte}, **{k: zusammen(d, [z]) for k, z in zip(('text', 'folge'), zeilen)}})
            continue
        if t.typ in ('anfang', 'gast', 'paar', 'daneben') and szene['handgriff'] == 'zuzweit':
            # `+gast rosi geste=tippen`: Name, was man über die Person erfährt, dazu, was sie bei den Falschen tut. `+paar rosi mit=can`: was geschieht, wenn beide sich finden.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            elif t.typ == 'daneben':
                szene.setdefault('daneben', []).extend(zusammen(d, [z]) for z in zeilen)
            elif t.typ == 'paar':
                szene.setdefault('paare', []).append({'a': t.id, 'b': t.werte.get('mit', ''), 'text': zusammen(d, zeilen)})
            else:
                szene.setdefault('gaeste', []).append({'id': t.id, **({'geste': t.werte['geste']} if 'geste' in t.werte else {}), **{k: zusammen(d, [z]) for k, z in zip(('name', 'text', 'falsch'), zeilen)}})
            continue
        if t.typ in ('anfang', 'fall', 'ding', 'unfug') and szene['handgriff'] == 'ausprobieren':
            # `+fall tee`: was man sieht, was dann gut ist. `+ding tasse`: Name, wie es aussieht, was sonst damit geschieht. `+unfug fall=tee ding=pilz`: ein Satz nur dafür.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            elif t.typ == 'unfug':
                ziel = next((f for f in szene.get('faelle', []) if f['id'] == t.werte['fall']), None)
                if ziel is None:
                    raise Fehler(f'Zeile {b.nr}: `+unfug fall={t.werte["fall"]}` steht vor seinem `+fall` oder den gibt es nicht')
                ziel.setdefault('falsch', {})[t.werte['ding']] = zusammen(d, zeilen)
            else:
                felder = ('text', 'gut') if t.typ == 'fall' else ('name', 'text', 'falsch')
                szene.setdefault('faelle' if t.typ == 'fall' else 'dinge', []).append({'id': t.id, **{k: zusammen(d, [z]) for k, z in zip(felder, zeilen)}})
            continue
        if t.typ in ('anfang', 'tuer', 'ding') and szene['handgriff'] == 'treppenhaus':
            # `+tuer kubin farbe=6b4a34 kopf=muetze klang=60,_ drin=lineal deko=stiefel`, darunter: Name, was man hört, was man sieht, richtig, falsch.
            # `+ding blatt wem=kubin bild=saege` oder `papier=lineal tinte=2b2622`: was es ist, bei Papier darunter, was darauf steht.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                felder = ('name', 'hoert', 'sieht', 'gut', 'falsch') if t.typ == 'tuer' else ('text', 'zeile')
                szene.setdefault('tueren' if t.typ == 'tuer' else 'dinge', []).append({'id': t.id, **{k: v for k, v in t.werte.items()}, **{k: zusammen(d, [z]) for k, z in zip(felder, zeilen)}})
            continue
        if t.typ in ('zeichen', 'zeile', 'patzer') and szene['handgriff'] == 'regiebuch':
            # `+zeichen bogen tat=luft`: was man über das Zeichen weiß, darunter, was es bedeutet. `+zeile zeichen=bogen rolle=dame bild=saal`:
            # der gesprochene Text, darunter das Wort, das man vorsagt. `+patzer tat=schnee`: was man sagt, wenn es falsch schneit.
            if t.typ == 'zeichen':
                szene.setdefault('zeichen', []).append({'id': t.id, 'tat': t.werte['tat'], **({'form': t.werte['form']} if 'form' in t.werte else {}), **{k: zusammen(d, [z]) for k, z in zip(('text', 'gut'), zeilen)}})
            elif t.typ == 'zeile':
                szene.setdefault('zeilen', []).append({'zeichen': t.werte['zeichen'], 'rolle': t.werte['rolle'], 'bild': t.werte['bild'], **{k: zusammen(d, [z]) for k, z in zip(('text', 'wort'), zeilen)}})
            else:
                szene.setdefault('falsch', {})[t.werte['tat']] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'falsch', 'blatt') and szene['handgriff'] == 'tischrunde':
            # `+blatt fatma` in der richtigen Reihenfolge, darunter die Zeile oben (das Ende vom Satz davor) und die unten (der Anfang vom nächsten).
            # `nur=oben` oder `nur=unten`: Die andere ist umgeknickt. `zu=ja`: Es liegt mit der Schrift nach unten.
            if t.typ == 'blatt':
                felder = () if 'zu' in t.werte else (t.werte['nur'],) if 'nur' in t.werte else ('oben', 'unten')
                szene.setdefault('blaetter', []).append({'id': t.id, **({'zu': True} if 'zu' in t.werte else {}), **{k: zusammen(d, [z]) for k, z in zip((*felder, 'gut'), zeilen)}})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'falsch', 'leitung', 'schild') and szene['handgriff'] == 'anschrauben':
            # `+leitung a spur=lineal klang=ticken`, darunter, was am Stecker auffällt, und was man hört.
            # `+schild crane ort=a` mit `# Crane`, darunter, wer das ist, und was dasteht, wenn es fest ist.
            if t.typ in ('anfang', 'falsch'):
                szene[t.typ] = zusammen(d, zeilen)
            elif t.typ == 'leitung':
                szene.setdefault('orte', []).append({'id': t.id, **{k: t.werte[k] for k in ('spur', 'klang') if k in t.werte}, **{k: zusammen(d, [z]) for k, z in zip(('text', 'hoert'), zeilen)}})
            else:
                szene.setdefault('schilder', []).append({'id': t.id, 'name': titel(t), **({'ort': t.werte['ort']} if 'ort' in t.werte else {}), **{k: zusammen(d, [z]) for k, z in zip(('text', 'gut'), zeilen)}})
            continue
        if t.typ in ('anfang', 'falsch', 'stimme', 'eigen') and szene['handgriff'] == 'papagei':
            # `+stimme tams ding=fischtuete runde=1` mit `# Frau Tams aus der Fischbude`, darunter ihr Satz, was man über das Ding weiß, und was dasteht, wenn beides beisammen ist.
            # `+eigen runde=2` mit Wörtern, die er von sich aus sagt.
            if t.typ in ('anfang', 'falsch'):
                szene[t.typ] = zusammen(d, zeilen)
                continue
            runden, nr = szene.setdefault('runden', []), int(t.werte.get('runde', 1))
            while len(runden) < nr:
                runden.append({'stimmen': []})
            if t.typ == 'eigen':
                runden[nr - 1]['eigen'] = zusammen(d, zeilen)
            else:
                runden[nr - 1]['stimmen'].append(t.id)
                szene.setdefault('stimmen', []).append({'id': t.id, 'name': titel(t), 'ding': t.werte.get('ding', ''), **{k: zusammen(d, [z]) for k, z in zip(('satz', 'text', 'gut'), zeilen)}})
            continue
        if t.typ in ('anfang', 'zeug', 'fleck') and szene['handgriff'] == 'fleckenprobe':
            # `+zeug kerze bild=kerze farbe=B23A2E sorte=wachs` mit `# Rote Kerze`, darunter, was man beim ersten Mal darüber sagt.
            # `+fleck boden grund=holz teile=kerze:getropft,dose:gerieben` mit `# Fußboden`, darunter, was dasteht, wenn der eigene Fleck genauso aussieht.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            elif t.typ == 'zeug':
                szene.setdefault('zeug', []).append({'id': t.id, 'name': titel(t), 'bild': t.werte.get('bild', 'dose'), 'farbe': '#' + t.werte.get('farbe', '7A4A2A').lstrip('#'), 'sorte': t.werte.get('sorte', 'creme'), **({'text': zusammen(d, zeilen)} if zeilen else {})})
            else:
                szene.setdefault('flecken', []).append({'id': t.id, 'name': titel(t), 'grund': t.werte.get('grund', 'leinen'), 'teile': t.werte.get('teile', '').split(','), **({'text': zusammen(d, zeilen)} if zeilen else {})})
            continue
        if t.typ in ('anfang', 'echt', 'band') and szene['handgriff'] == 'gegenton':
            # `+echt klimpern um=33 lang=8 stark=0.6 form=klimpern klang=szene_klimpern` (wirklich passiert) oder `+band ketten …` (kam vom Band), mit `# ` und einem Wort fürs Schildchen,
            # darunter, was dasteht, wenn man es antippt, mit `! `, was `wer=` ruft. `um` und `lang` in Hundertsteln des Streifens.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault('laute', []).append({'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'kurz': titel(t), 'text': zusammen(d, zeilen)} | ({'band': True} if t.typ == 'band' else {}) | ({'ruf': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ in ('anfang', 'plan', 'rohr') and szene['handgriff'] == 'planrolle':
            # `+plan lager bild=zelte` mit `# ` und dem Schildchen seiner Röhre, darunter, was man auf dem Blatt sieht (eine zweite Zeile steht klein auf dem Plan selbst, `wer=` sagt die erste).
            # `+rohr nordfluegel`: eine Röhre, zu der kein Plan gehört. Steht etwas darunter, steckt schon etwas darin, und es klappert.
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            elif t.typ == 'rohr':
                szene.setdefault('rohre', []).append({'id': t.id, 'name': titel(t), **({'klappert': zusammen(d, zeilen)} if zeilen else {})})
            else:
                szene.setdefault('plaene', []).append({
                    'id': t.id, 'bild': t.werte.get('bild', ''), 'name': titel(t), **({'text': zusammen(d, zeilen[:1])} if zeilen else {}),
                    **({'schrift': zusammen(d, zeilen[1:2])} if len(zeilen) > 1 else {}), **({'wer': t.werte['wer']} if t.werte.get('wer') else {}),
                })
            continue
        if t.typ in ('anfang', 'figur', 'irrt') and szene['handgriff'] == 'klappbuch':
            # `+figur sacht kleid=eule beine=luke wer=milo` mit `# ` und dem Namen, darunter drei Zeilen: wer das sonst ist, als was, tut was. `! `: was `wer` sagt, wenn alle drei Teile beisammen sind.
            # `+irrt kopf=kubin kleid=petersen wer=milo`: ein Satz für genau diese falsche Mischung (je die Kennung der Figur, zu der das Teil gehört).
            if t.typ == 'figur':
                if len(zeilen) != 3:
                    raise Fehler(f'Zeile {t.nr}: `+figur` braucht unter dem Namen genau drei Zeilen: wer das sonst ist, als was, tut was')
                szene.setdefault('figuren', []).append({
                    'id': t.id, 'kleid': t.werte.get('kleid', ''), 'beine': t.werte.get('beine', ''), 'name': titel(t),
                    **{k: zusammen(d, [z]) for k, z in zip(('dazu', 'als', 'tut'), zeilen)},
                    **({'kopf': t.werte['kopf']} if t.werte.get('kopf') else {}), **({'wer': t.werte['wer']} if t.werte.get('wer') else {}),
                    **({'text': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}),
                })
            elif t.typ == 'irrt':
                szene.setdefault('irrt', []).append({'text': zusammen(d, zeilen), **{k: t.werte[k] for k in ('kopf', 'kleid', 'beine', 'wer') if t.werte.get(k)}})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'last', 'dagegen', 'rest', 'wackelt') and szene['handgriff'] == 'entlasten':
            # `+last stiefel was=stiefel wer=dale` mit `# ` und dem Wort auf dem Gewicht, darunter der Verdacht, `! `: was `wer` sagt, wenn er sich erledigt hat.
            # `+dagegen stiefel was=preisetikett` mit `# ` und dem Namen, darunter, was es beweist. `+dagegen nett1 nett=ja was=maske` beweist nichts, `! `: was dann dasteht.
            # `+rest`: eine Zeile, die übrig bleibt, wenn der Name weg ist. `+wackelt wer=dale`: was jemand sagt, wenn man danebenliegt.
            if t.typ in ('last', 'dagegen'):
                x = {'was': t.werte.get('was', ''), 'name': titel(t), 'text': zusammen(d, zeilen), **({'wer': t.werte['wer']} if t.werte.get('wer') else {})}
                x.update({'id': t.id} if t.typ == 'last' else ({} if t.werte.get('nett') == 'ja' else {'gegen': t.id}))
                if t.worte_text('!'):
                    x['leicht' if t.typ == 'last' else 'falsch'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('lasten' if t.typ == 'last' else 'gegen', []).append(x)
            elif t.typ in ('rest', 'wackelt'):
                szene.setdefault(t.typ, []).append({'text': zusammen(d, zeilen), **({'wer': t.werte['wer']} if t.werte.get('wer') else {})})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'dann', 'rand', 'raum', 'besuch') and szene['handgriff'] == 'tastenplan':
            # `+raum winter seite=berg b=9 bild=palme` mit `# ` und dem Namen auf dem Plan, darunter, was dasteht, wenn man es zu seinem Ton gefunden hat.
            # `+besuch winter`: Dorthin geht der Hut, darunter, was dasteht, wenn der Ton wirklich kommt. `+rand`: noch eine Zeile am Rand des Plans.
            if t.typ == 'raum':
                szene.setdefault('raeume', []).append({'id': t.id, 'name': titel(t), 'seite': t.werte.get('seite', 'berg'), 'b': float(t.werte.get('b', 1)), 'bild': t.werte.get('bild', ''), **({'text': zusammen(d, zeilen)} if zeilen else {})})
            elif t.typ == 'besuch':
                szene.setdefault('runde', []).append({'raum': t.id, **({'text': zusammen(d, zeilen)} if zeilen else {})})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'strom', 'wackelt', 'teil', 'fleck') and szene['handgriff'] == 'radiobau':
            # `+teil platz=antenne was=eierschneider wer=student` mit `# ` und dem Namen, darunter, was `wer` sagt, wenn es sitzt, `! `: wenn es falsch liegt. Ohne `platz` taugt es zu nichts.
            # `+fleck klang=quelle_pfeifton hoehe=0.8 wer=student`: eine Stelle auf dem Kristall, mit `richtig=ja` die gesuchte. `+wackelt wer=…`: wer sich so freut, dass die Nadel rutscht.
            if t.typ in ('teil', 'fleck', 'wackelt'):
                x = {k: v == 'ja' if k == 'richtig' else (float(v) if k == 'hoehe' else v) for k, v in t.werte.items()}
                if t.typ == 'teil':
                    x['name'] = titel(t)
                if zeilen:
                    x['text'] = zusammen(d, zeilen)
                if t.worte_text('!'):
                    x['falsch'] = zusammen(d, t.worte_text('!'))
                szene.setdefault({'teil': 'teile', 'fleck': 'flecken'}.get(t.typ, t.typ), []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
                if t.werte.get('wer'):
                    szene[t.typ + 'wer'] = t.werte['wer']
            continue
        if t.typ in ('anfang', 'ganz', 'regler', 'leer') and szene['handgriff'] == 'kopfhoerer':
            # `+regler nr=12 ort=kabine leise=ja wackelt=ja wer=hedda` mit `# ` und dem Schild, darunter, was man hört, `! `: was `wer` sagt, wenn das Schild klebt.
            # `+leer ort=gans` mit `# `: ein Ort, an dem kein Mikrofon hängt.
            if t.typ in ('regler', 'leer'):
                x = {k: v == 'ja' if k in ('leise', 'wackelt') else v for k, v in t.werte.items()}
                x['name'] = titel(t)
                if zeilen:
                    x['text'] = zusammen(d, zeilen)
                if t.worte_text('!'):
                    x['dazu'] = zusammen(d, t.worte_text('!'))
                szene.setdefault(t.typ, []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'frage', 'falsch', 'ganz', 'leitung') and szene['handgriff'] == 'hausstrom':
            # `+leitung geraet=laterne` mit `# ` und dem Schild, `? ` und dem Zettel, darunter, was dasteht, wenn die Sicherung draußen ist.
            if t.typ == 'leitung':
                szene.setdefault('leitungen', []).append({'geraet': t.werte['geraet'], 'name': titel(t), 'zettel': zusammen(d, t.worte_text('?')), 'aus': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'danach', 'falsch', 'ganz', 'zeichen') and szene['handgriff'] == 'zeichensprache':
            # `+zeichen art=vogel` mit `# ` und dem Wort, darunter, was dasteht, wenn man es nachgemacht hat. `! `: was dasteht, wenn man es am Ende selbst sagt.
            # `+falsch`: jede Zeile ist eine Antwort auf Zeichen, die nichts heißen.
            if t.typ == 'zeichen':
                x = {'id': t.werte['art'], 'name': titel(t)}
                if zeilen:
                    x['text'] = zusammen(d, zeilen)
                if t.worte_text('!'):
                    x['da'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('zeichen', []).append(x)
            else:
                szene[t.typ] = [zusammen(d, [z]) for z in zeilen] if t.typ == 'falsch' else zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'sauber', 'falsch', 'ganz', 'satz', 'uebrig') and szene['handgriff'] == 'nachtragen':
            # `+satz bild=umschlag wer=elif` mit `# ` und dem halben Satz, darunter, wie er weitergeht (das steht auf dem Fundstück). `? ` davor: was jetzt fälschlich dasteht
            # und weg muss. `! `: was gesagt wird, wenn er ganz ist. `+uebrig bild=kuchenstueck` ist ein Fundstück, das zu keinem Satz gehört.
            if t.typ == 'satz':
                x = {'halb': titel(t), 'rest': zusammen(d, zeilen), 'bild': t.werte['bild']} | {k: t.werte[k] for k in ('wer', 'farbe') if k in t.werte}
                for zeichen, feld in (('?', 'alt'), ('!', 'dazu')):
                    if t.worte_text(zeichen):
                        x[feld] = zusammen(d, t.worte_text(zeichen))
                if aus := {k: t.werte[k] for k in ('coat', 'hair', 'skin', 'hat', 'build', 'outfit', 'gender', 'headColor') if k in t.werte}:
                    x['look'] = aus
                szene.setdefault('saetze', []).append(x)
            elif t.typ == 'uebrig':
                szene.setdefault('uebrig', []).append({'bild': t.werte['bild'], 'text': zusammen(d, zeilen)} | ({'farbe': t.werte['farbe']} if 'farbe' in t.werte else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'falsch', 'ganz', 'paar') and szene['handgriff'] == 'haelften':
            # `+paar` mit `# linke Hälfte` und darunter der rechten
            if t.typ == 'paar':
                szene.setdefault('paare', []).append({'links': titel(t), 'rechts': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('sichtung', 'anfang', 'falsch', 'seite', 'zugleich', 'doppelt', 'welche', 'nein', 'zwei') and szene['handgriff'] == 'zweimonde':
            # `+sichtung walter um=21.00 ort=foyer bauch=links`, darunter die Aussage, und in `++gut`, was man denkt, wenn die Figur dort steht
            if t.typ == 'sichtung':
                szene.setdefault('sichtungen', []).append({'id': t.id} | t.werte | {'text': zusammen(d, zeilen)} | {u.typ: zusammen(d, u.worte_text('')) for u in t.kinder})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('krapfen', 'anfang', 'pech', 'neu', 'uebrig') and szene['handgriff'] == 'krapfen':
            # `+krapfen zucker`, darunter, was man denkt, wenn er aufgegessen ist. Der mit dem Senf hat keinen Text
            if t.typ == 'krapfen':
                szene.setdefault('krapfen', []).append({'id': t.id} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('geraet', 'anfang', 'hell', 'zuviel', 'wieder', 'knall') and szene['handgriff'] == 'steckdosen':
            # `+geraet kaffee watt=1400`, darunter, was man merkt, wenn es zum ersten Mal läuft. fest=ja: steckt schon und bleibt
            if t.typ == 'geraet':
                szene.setdefault('geraete', []).append({'id': t.id, 'watt': int(t.werte['watt'])} | ({'fest': True} if t.werte.get('fest') == 'ja' else {'text': zusammen(d, zeilen)}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('anfang', 'abdruck', 'rohr', 'heiss', 'da') and szene['handgriff'] == 'leitung':
            # `+rohr kuehlraum`, darunter, woran man merkt, dass es das falsche ist. `+abdruck` viermal, der Reihe nach
            if t.typ == 'rohr':
                szene.setdefault('rohre', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            elif t.typ == 'abdruck':
                szene.setdefault('abdruecke', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('schatten', 'wort', 'anfang', 'allein', 'damals', 'heute', 'falsch', 'stimmt') and szene['handgriff'] == 'milchglas':
            if t.typ == 'schatten':
                # `+schatten mandel`, darunter, was gerufen wird und was drinnen ankommt. `++wieder`: schaut noch einmal herein und sagt das
                wieder = [zusammen(d, w.worte_text('')) for w in t.kinder if w.typ == 'wieder']
                szene.setdefault('schatten', []).append({'id': t.id, 'text': zusammen(d, zeilen)} | ({'wieder': wieder[0]} if wieder else {}))
            elif t.typ == 'wort':
                # `+wort gut=ja` mit `# ` dem Satz auf dem Zettel. Unter einem falschen steht, warum er nichts nützt
                gut = t.werte.get('gut') == 'ja'
                if gut == bool(zeilen):
                    raise Fehler(f'Zeile {t.nr}: `+wort` braucht `# ` und entweder gut=ja oder darunter, warum es nicht der Satz ist')
                szene.setdefault('worte', []).append({'text': titel(t)} | ({'gut': True} if gut else {'sagt': zusammen(d, zeilen)}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('ding', 'anfang') and szene['handgriff'] == 'augen':
            # `+ding oeffner wann=damals`: Das fehlt jetzt. `wann=jetzt`: Das ist neu. Ohne `wann`: Es war immer da. Darunter, was gesagt wird
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
                continue
            orte = {'arbeitszimmer': ('hirsch', 'soldaten', 'soldat', 'oeffner', 'kerzen', 'feuer', 'lampe', 'tinte', 'kassette', 'brief', 'buch', 'siegellack', 'fenster')}
            if t.id not in orte.get(szene.get('ort'), ()) or t.werte.get('wann', 'immer') not in ('immer', 'damals', 'jetzt') or not zeilen:
                raise Fehler(f'Zeile {t.nr}: `+ding` braucht ein Ding vom Ort „{szene.get("ort")}“ ({", ".join(orte.get(szene.get("ort"), ()))}), dazu `wann=damals` oder `wann=jetzt`, und einen Text')
            szene.setdefault('dinge', []).append({'id': t.id, 'wann': t.werte.get('wann', 'immer'), 'text': zusammen(d, zeilen)})
            continue
        if t.typ in ('blatt', 'paar', 'stelle', 'anfang', 'falsch', 'gewoehnlich') and szene['handgriff'] == 'doppellupe':
            if t.typ == 'blatt':
                # `+blatt links papier=schild fehler=e:haengt,N:ecke`, `# ` was es ist, darunter Zeile für Zeile, was darauf steht
                if t.id not in ('links', 'rechts') or not zeilen:
                    raise Fehler(f'Zeile {t.nr}: `+blatt links` oder `+blatt rechts`, darunter, was darauf steht')
                x = {'name': titel(t), 'papier': t.werte.get('papier', 'bogen'), 'fehler': t.werte.get('fehler', ''), 'text': '\n'.join(zeilen)} | ({'schrift': 'hand'} if t.werte.get('schrift') == 'hand' else {})
                d.en.setdefault(x['text'], '\n'.join(d.en[z] for z in zeilen))
                for text in (x['text'], d.en[x['text']]):
                    if len(text.split('\n')) > 9 or max(map(len, text.split('\n'))) > (34 if 'schrift' in x else 28):
                        raise Fehler(f'Zeile {t.nr}: höchstens neun Zeilen mit je 28 Zeichen (von Hand 34): „{max(text.split(chr(10)), key=len)}“')
                szene.setdefault('blaetter', []).append(x)
            elif t.typ == 'paar':
                # `+paar zeichen=e gleich=ja`, darunter, was gesagt wird, wenn man es erkannt hat
                szene.setdefault('paare', []).append({'zeichen': t.werte['zeichen'], 'gleich': t.werte.get('gleich') != 'nein', 'gut': zusammen(d, zeilen)})
            elif t.typ == 'stelle':
                # `+stelle blatt=links`: `# ` die Frage, die Zeile, die es verrät, `> ` was gesagt wird
                szene['stelle'] = {'blatt': t.werte.get('blatt', 'links'), 'frage': titel(t), 'zeile': zeilen[0], 'gut': zusammen(d, t.worte_text('>'))}
            elif t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault(t.typ, []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('stueck', 'anfang', 'strich', 'verkehrt', 'zart', 'daneben', 'reiben') and szene['handgriff'] == 'klebelade':
            if t.typ == 'stueck':
                # `+stueck gabeln zeichen=gabel klang=tisch_besteck`, in der richtigen Reihenfolge. Erst, was auf der Karte steht, dann, was man
                # hört, wenn es auf die Spule läuft. Mit `! `, was gesagt wird, wenn man es zu früh nimmt. Dazu `verkehrt=ja` und `zart=ja`
                male = ('gabel', 'duene', 'note', 'fernseher', 'blume', 'mond', 'gespenst', 'palme')
                klang = t.werte.get('klang', '')
                if t.werte.get('zeichen') not in male or len(zeilen) < 2:
                    raise Fehler(f'Zeile {t.nr}: `+stueck` braucht `zeichen=` ({", ".join(male)}) und zwei Texte')
                if klang and not any((WURZEL / 'assets/klang').glob(f'{klang}*')):
                    raise Fehler(f'Zeile {t.nr}: den Klang {klang} gibt es nicht in assets/klang')
                x = {'id': t.id, 'zeichen': t.werte['zeichen'], 'klang': klang, 'text': zusammen(d, zeilen[:1]), 'gut': zusammen(d, zeilen[1:])}
                for w in ('verkehrt', 'zart'):
                    if t.werte.get(w) == 'ja':
                        x[w] = True
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('stuecke', []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('schritt', 'anfang', 'streifen') and szene['handgriff'] == 'zeitraffer':
            if t.typ == 'schritt':
                # `+schritt feder um=16.30`, in der richtigen Reihenfolge. Erst, was geschieht, dann, was man danach sieht. Mit `! `, was gesagt
                # wird, wenn man die Hand zu früh nimmt
                griffe = ('feder', 'schere', 'suche', 'ordnung', 'tee', 'donner', 'besuch')
                if t.id not in griffe or not re.fullmatch(r'[0-9]{1,2}\.[0-9]{2}', t.werte.get('um', '')) or len(zeilen) < 2:
                    raise Fehler(f'Zeile {t.nr}: `+schritt` braucht einen von {", ".join(griffe)}, `um=16.30` und zwei Texte')
                x = {'id': t.id, 'was': t.id, 'um': t.werte['um'], 'text': zusammen(d, zeilen[:1]), 'nachher': zusammen(d, zeilen[1:])}
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('schritte', []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('satz', 'anfang', 'streich', 'zulang', 'fehlt', 'weg', 'wieder') and szene['handgriff'] == 'kuerzen':
            if t.typ == 'satz':
                # `+satz dolch`, in der richtigen Reihenfolge, erst der lange Satz, darunter der kurze, der davon übrig bleibt, und in der
                # nächsten Zeile, was gesagt wird, wenn er durch ist. Mit `! `, was gesagt wird, wenn er noch nicht dran ist
                if len(zeilen) < 2:
                    raise Fehler(f'Zeile {t.nr}: `+satz` braucht einen langen und einen kurzen Satz')
                x = {'id': t.id, 'lang': zusammen(d, zeilen[:1]), 'kurz': zusammen(d, zeilen[1:2])}
                if zeilen[2:]:
                    x['gut'] = zusammen(d, zeilen[2:])
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                for lang, kurz in ((x['lang'], x['kurz']), (d.en[x['lang']], d.en[x['kurz']])):
                    blank = lambda s: [re.sub('[^a-zäöüß0-9]', '', w.lower()) for w in s.split()]
                    rest, alle = blank(kurz), blank(lang)
                    for w in alle:
                        if rest and rest[0] == w:
                            rest.pop(0)
                    doppelt = [w for w in blank(kurz) if alle.count(w) != blank(kurz).count(w)]
                    if rest or doppelt or len(alle) - len(blank(kurz)) < 4:
                        raise Fehler(f'Zeile {t.nr}: „{kurz}“ muss in „{lang}“ stecken, Wort für Wort, keins doppelt, und mindestens vier Wörter müssen zu viel sein ({rest or doppelt})')
                szene.setdefault('saetze', []).append(x)
            elif t.typ == 'fehlt':
                szene.setdefault('fehlt', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('figur', 'anfang', 'kopf', 'ordnung', 'stimmt') and szene['handgriff'] == 'drahtschatten':
            if t.typ == 'figur':
                # `+figur hammer motiv=hammer`, in der richtigen Reihenfolge, darunter die Zeile fürs Blatt und in der nächsten, was gesagt
                # wird, wenn man das Bild erkennt. Mit `! `, was gesagt wird, wenn die Zeile beim Stempeln zu weit oben steht
                motive = re.findall(r"^    '(\w+)': \(\) => \[", (WURZEL / 'lib/handgriffe/drahtmotive.dart').read_text(encoding='utf-8'), re.M)
                if not zeilen or t.werte.get('motiv', t.id) not in motive:
                    raise Fehler(f'Zeile {t.nr}: `+figur` braucht eine Zeile und eins der Motive {", ".join(motive)}')
                x = {'id': t.id, 'motiv': t.werte.get('motiv', t.id), 'text': zusammen(d, zeilen[:1])}
                if zeilen[1:]:
                    x['gut'] = zusammen(d, zeilen[1:])
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('figuren', []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('zettel', 'anfang', 'tanz', 'haengt') and szene['handgriff'] == 'magnettafel':
            if t.typ == 'zettel':
                # `+zettel torte um=00.00 bild=torte spur=hut`, in der Reihenfolge der Zeiten, darunter, was draufsteht, und in der nächsten
                # Zeile, was gesagt wird, wenn er hängt. Mit `! `, was gesagt wird, wenn er falsch hängt. Nur die mit `spur` liegen unten
                if not zeilen or not re.fullmatch(r'\d\d\.\d\d', t.werte.get('um', '')):
                    raise Fehler(f'Zeile {t.nr}: `+zettel` braucht einen Text und `um=21.30`')
                if t.werte.get('spur', 'hut') not in ('sahne', 'leuchter', 'russ', 'akku', 'hut'):
                    raise Fehler(f'Zeile {t.nr}: die Spur „{t.werte["spur"]}“ gibt es nicht')
                x = {'id': t.id} | t.werte | {'text': zusammen(d, zeilen[:1])}
                if zeilen[1:]:
                    x['gut'] = zusammen(d, zeilen[1:])
                if t.worte_text('!'):
                    x['falsch'] = zusammen(d, t.worte_text('!'))
                szene.setdefault('zettel', []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('satz', 'kopf', 'anfang', 'rand', 'klemmt', 'trocken', 'zart') and szene['handgriff'] == 'protokoll':
            if t.typ == 'satz':
                # `+satz kiste`, in der richtigen Reihenfolge, erst der Satz, darunter, was gesagt wird, wenn er dasteht, und mit `! `,
                # was gesagt wird, wenn er noch nicht dran ist. Der letzte Satz endet mit einem Punkt, und der braucht Kraft
                if not zeilen:
                    raise Fehler(f'Zeile {t.nr}: `+satz` braucht einen Satz')
                x = {'id': t.id, 'text': zusammen(d, zeilen[:1])}
                if zeilen[1:]:
                    x['gut'] = zusammen(d, zeilen[1:])
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                for a in (x['text'], d.en[x['text']]):
                    if not a.endswith('.') or max(map(len, a.split())) > 30:
                        raise Fehler(f'Zeile {t.nr}: „{a}“ muss mit einem Punkt enden, und kein Wort darf länger als 30 Zeichen sein')
                szene.setdefault('saetze', []).append(x)
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('satz', 'kopf', 'anfang', 'schnell', 'halb', 'offen', 'daneben') and szene['handgriff'] == 'diktat':
            if t.typ == 'satz':
                # `+satz taler`, in der richtigen Reihenfolge, mit `# ` und dem Stichwort auf dem Zettel, darunter der Satz und in der
                # nächsten Zeile, was gesagt wird, wenn er richtig dasteht. Mit `! `, was gefragt wird, wenn er noch nicht dran ist, mit
                # `? `, was ankommt: derselbe Satz, genau ein Wort ist anders
                if not zeilen:
                    raise Fehler(f'Zeile {t.nr}: `+satz` braucht einen Satz')
                x = {'id': t.id, 'kurz': titel(t), 'text': zusammen(d, zeilen[:1])}
                if zeilen[1:]:
                    x['gut'] = zusammen(d, zeilen[1:])
                if t.worte_text('!'):
                    x['frueh'] = zusammen(d, t.worte_text('!'))
                if t.worte_text('?'):
                    x['hoert'] = zusammen(d, t.worte_text('?'))
                    for a, b in ((x['text'], x['hoert']), (d.en[x['text']], d.en[x['hoert']])):
                        a, b = a.split(), b.split()
                        if len(a) != len(b) or sum(v != w for v, w in zip(a, b)) != 1:
                            raise Fehler(f'Zeile {t.nr}: in „{" ".join(b)}“ muss genau ein Wort anders sein')
                szene.setdefault('saetze', []).append(x)
            elif t.typ == 'daneben':
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('zeile', 'kopf', 'anfang', 'klirrt') and szene['handgriff'] == 'dienst':
            if t.typ == 'zeile':
                # `+zeile tee um=10.00`, in der richtigen Reihenfolge, mit `# ` und dem, was im Plan steht, darunter, was dasteht, wenn
                # es getan ist, mit `! `, wenn es noch nicht dran war, mit `? `, wenn man nach dem greift, was liegen bleiben soll
                was = t.werte.get('was', t.id)
                if was not in ('tee', 'loeffel', 'schluessel', 'donner', 'lampen', 'silber', 'kissen', 'klopfen'):
                    raise Fehler(f'Zeile {t.nr}: das Zimmer „{was}“ gibt es nicht')
                if not re.fullmatch(r'\d{1,2}\.\d\d', t.werte.get('um', '')):
                    raise Fehler(f'Zeile {t.nr}: `um=` braucht eine Uhrzeit wie 10.05')
                szene.setdefault('zeilen', []).append({'id': t.id, 'was': was, 'um': t.werte['um'], 'text': titel(t), 'gut': zusammen(d, zeilen)}
                    | {w: zusammen(d, t.worte_text(z)) for z, w in (('!', 'frueh'), ('?', 'nie')) if t.worte_text(z)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('bild', 'anfang', 'quietscht') and szene['handgriff'] == 'comic':
            if t.typ == 'bild':
                # `+bild hilde was=einwurf` mit `# ` und dem Satz zum Bild, darunter, was dasteht, wenn es fertig ist, mit `! `, was
                # dasteht, wenn es noch nicht dran ist
                szene.setdefault('bilder', []).append({'id': t.id} | t.werte | {'text': titel(t), 'gut': zusammen(d, zeilen)} | ({'frueh': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('blatt', 'fremd', 'anfang', 'reisst', 'gegen') and szene['handgriff'] == 'knuell':
            if t.typ == 'blatt':
                # `+blatt gruss papier=karo` mit `# ` und dem Satz, der stimmt, darunter, was jemand dazu sagt, mit `! `, was jemand sagt,
                # wenn er im Brief zu früh kommt. Darunter je Satz, der nicht stimmt, `++statt` mit `# ` und dem, was jemand dazu sagt
                szene.setdefault('blaetter', []).append({'id': t.id} | t.werte | {'text': titel(t), 'gut': zusammen(d, zeilen)} | ({'frueh': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {})
                    | {'falsch': [{'text': titel(w), 'sagt': zusammen(d, w.worte_text(''))} for w in t.kinder]})
            elif t.typ == 'fremd':
                szene.setdefault('fremde', []).append({'id': t.id} | t.werte | {'text': zusammen(d, zeilen)})
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('gang', 'anfang', 'suppe', 'nochmal', 'daneben') and szene['handgriff'] == 'blitz':
            if t.typ == 'gang':
                # `+gang merle wer=azad uhr=23/52 art=klemmt traegt=tasche gang=gummi` mit `# Azad`, darunter, was auf dem Bild zu
                # sehen ist, mit `! `, was vorher gerufen wird. `zurueck=ja`: Er kommt aus der Tür heraus
                w = {k: [int(x) for x in v.split('/')] if k == 'uhr' else wert(v) for k, v in t.werte.items()}
                szene.setdefault('gaenge', []).append({'wer': t.id} | w | {'name': titel(t), 'text': zusammen(d, zeilen)} | ({'ruf': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            elif t.typ == 'daneben':
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ in ('haufen', 'fremdes', 'gaenger', 'anfang', 'gang', 'klebt', 'daneben') and szene['handgriff'] == 'kasse':
            if t.typ == 'haufen':
                # `+haufen eintritt worin=korb soll=3/4/2/0/1/5/3/2 ist=… fremd=knopf schein=20` mit `# Eintritt`: Zahlen je Rinne von
                # 2 € bis 1 Cent; darunter, was man beim Ausleeren liest, mit `! `, was gesagt wird, wenn es gezählt ist
                w = {k: [int(x) for x in v.split('/')] if k in ('soll', 'ist') else v.split(',') if k == 'fremd' else wert(v) for k, v in t.werte.items()}
                for k in ('soll', 'ist'):
                    if k in w and (len(w[k]) != 8 or max(w[k]) > 8):
                        raise Fehler(f'Zeile {t.nr}: {k} braucht acht Zahlen, keine über acht')
                szene.setdefault('haufen', []).append({'id': t.id} | w | {'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}) | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            elif t.typ == 'fremdes':
                next(h for h in szene['haufen'] if h['id'] == t.id)['fund'] = zusammen(d, zeilen)
            elif t.typ == 'gaenger':
                # `+gaenger hilde gang=schlappen klang=muenze wo=links sohle=pantoffel hat=ja` mit `# klick`, darunter, was unter dem Schuh zu sehen ist
                szene.setdefault('gaenger', []).append({'wer': t.id} | {k: wert(v) for k, v in t.werte.items()} | ({'wort': titel(t)} if t.worte_text('#') else {}) | {'text': zusammen(d, zeilen)})
            elif t.typ == 'daneben':
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            else:
                szene[t.typ] = zusammen(d, zeilen)
            continue
        if t.typ == 'karte' and szene['handgriff'] == 'pantomime':
            # `+karte salz was=salzstreuer passt=schuetteln` mit `# Salzstreuer`, darunter, wie er schaut, wenn man sie hochhält
            szene.setdefault('karten', []).append({'id': t.id} | dict(t.werte) | {'name': titel(t)} | ({'falsch': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ == 'runde' and szene['handgriff'] == 'pantomime':
            # `+runde salz gesten=ohr,schuetteln klang=…`: gesucht ist die Karte `salz`; darunter, worum es geht, mit `! `, was danach geschieht
            szene.setdefault('runden', []).append({'id': t.id} | dict(t.werte) | ({'text': zusammen(d, zeilen)} if zeilen else {}) | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ in ('anfang', 'daneben') and szene['handgriff'] == 'pantomime':
            if t.typ == 'anfang':
                szene['anfang'] = zusammen(d, zeilen)
            else:
                szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'uhr' and szene['handgriff'] == 'tasten':
            # `+uhr erste um=9:30 dreh=0`, darunter, was man denkt, bevor man sie fühlt, mit `! `, was man denkt, wenn es stimmt
            szene.setdefault('uhren', []).append(
                {'id': t.id} | {k: v if k == 'um' else wert(v) for k, v in t.werte.items()}
                | ({'vor': zusammen(d, zeilen)} if zeilen else {}) | ({'text': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'hastig' and szene['handgriff'] == 'tasten':
            szene['hastig'] = zusammen(d, zeilen)
            continue
        if t.typ == 'verbraucher' and szene['handgriff'] == 'sicherungen':
            # `+verbraucher kessel braucht=7` mit `# Punschkessel`, darunter, was geschieht, wenn er zum ersten Mal läuft
            szene.setdefault('verbraucher', []).append({'id': t.id, 'name': titel(t)} | {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen) if zeilen else ''})
            continue
        if t.typ == 'knall' and szene['handgriff'] == 'sicherungen':
            # was geschieht, wenn es geknallt hat, der Reihe nach
            szene.setdefault('knall', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'merkmal' and szene['handgriff'] == 'kurve':
            # `+merkmal tuer art=tal um=19 lang=0.75 tief=0.2` mit `# Haustür` für das Fähnchen, darunter der Zettel,
            # und mit `! `, was man denkt, wenn man es gefunden hat. Ohne Zettel sucht es niemand.
            szene.setdefault('merkmale', []).append(
                {'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | ({'name': titel(t)} if t.worte_text('#') else {})
                | ({'text': zusammen(d, zeilen)} if zeilen else {}) | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'daneben' and szene['handgriff'] == 'kurve':
            # was man denkt, wenn an der Stelle nichts ist, der Reihe nach
            szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'etappe' and szene['handgriff'] == 'tragen':
            # `+etappe links sek=4.5` (gerade, links, rechts, stufe, tuer, beine), darunter, was der andere dabei sagt
            szene.setdefault('weg', []).append({'art': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen) if zeilen else ''})
            continue
        if t.typ == 'anfang' and szene['handgriff'] == 'tragen':
            # der erste Satz, wenn es keine Torte ist
            szene['anfang'] = zusammen(d, zeilen)
            continue
        if t.typ == 'rutscht' and szene['handgriff'] == 'tragen':
            # was jemand sagt, wenn die Torte an den Rand gerutscht ist, der Reihe nach
            szene.setdefault('rutscht', []).append(zusammen(d, zeilen))
            continue
        if t.typ in ('brenzlig', 'kleiner') and szene['handgriff'] == 'trocknen':
            # was jemand sagt, wenn es brenzlig riecht, und wem der Hut noch passt, je dreimal der Reihe nach
            szene.setdefault(t.typ, []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'zwerg' and szene['handgriff'] == 'zwerge':
            # `+zwerg winkt nr=22`, darunter, was auf seinem Schild steht, und mit `! `, was man denkt, wenn es wieder hängt
            szene.setdefault('zwerge', []).append(
                {'id': t.id} | {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen)} | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'daneben' and szene['handgriff'] == 'zwerge':
            # was man denkt, wenn das Schild nicht passt, der Reihe nach
            szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'zeichen' and szene['handgriff'] == 'bilderschrift':
            # `+zeichen vogel`, darunter, was einem dazu einfällt, wenn man das falsche antippt
            szene.setdefault('zeichen', []).append({'id': t.id, 'text': zusammen(d, zeilen)})
            continue
        if t.typ == 'fund' and szene['handgriff'] == 'bilderschrift':
            # was man beim ersten, zweiten, dritten Fund denkt, der Reihe nach
            szene.setdefault('funde', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'einstellung' and szene['handgriff'] == 'zwinkern':
            # `+einstellung sek=4.5 stoert=staub` (auch `fliege` oder nichts), darunter, was gerade geschieht, und mit `! `, was danach jemand sagt
            szene.setdefault('einstellungen', []).append(
                {k: wert(v) for k, v in t.werte.items()} | {'text': zusammen(d, zeilen) if zeilen else ''} | ({'gut': zusammen(d, t.worte_text('!'))} if t.worte_text('!') else {}))
            continue
        if t.typ == 'schnitt' and szene['handgriff'] == 'zwinkern':
            # was geschieht, wenn man bei rotem Licht geblinzelt hat; mehrere der Reihe nach
            szene.setdefault('schnitt', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'tasse' and szene['handgriff'] == 'einschenken':
            # `+tasse frank ziel=0.95` mit `# Frank` (auch ohne) und darunter, was geschieht, wenn sie richtig voll ist
            szene.setdefault('tassen', []).append({'id': t.id, 'name': titel(t) if t.worte_text('#') else '', 'ziel': wert(t.werte.get('ziel', '0.8')), 'text': zusammen(d, zeilen) if zeilen else ''})
            continue
        if t.typ == 'verschuettet' and szene['handgriff'] == 'einschenken':
            # was jemand sagt oder tut, wenn etwas danebengeht
            szene['verschuettet'] = zusammen(d, zeilen)
            continue
        if t.typ == 'zettel' and szene['handgriff'] == 'waehlscheibe':
            # `waehlscheibe`: was auf dem Zettel mit der Nummer steht, Zeile für Zeile
            szene['zettel'] = zeilen
            continue
        if t.typ == 'falsch' and szene['handgriff'] == 'waehlscheibe':
            # `+falsch`, darunter, wer abhebt, wenn man sich verwählt hat; mehrere der Reihe nach
            szene.setdefault('falsch', []).append(zusammen(d, zeilen))
            continue
        if t.typ == 'wechsel':
            # `schleifen`: was jemand sagt, wenn die erste Klinge stumpf ist
            szene['wechsel'] = zusammen(d, zeilen)
            continue
        if t.typ in ('ton', 'gesicht', 'schweigen'):
            szene.setdefault('schritte', []).append(gespraechsschritt(d, t))
            continue
        if t.typ == 'moment' and szene['handgriff'] == 'stille':
            # `+moment wespe klang=szene_wespe`, `# Wegwedeln` steht auf dem Knopf, den man nicht drücken soll, darunter, was geschieht
            szene.setdefault('momente', []).append({'text': zeilen[0], 'knopf': titel(t)} | {k: t.werte[k] for k in ('klang',) if k in t.werte})
            continue
        if t.typ == 'weiche':
            # `rohrpost`: `+weiche w1 x=50 y=90 links=w2 rechts=kueche steht=rechts klemmt=ja rechts_ueber=73/59,73/29`
            szene.setdefault('weichen', []).append({'id': t.id} | {k: [[float(z) for z in p.split('/')] for p in liste(v)] if k.endswith('_ueber') else wert(v) for k, v in t.werte.items()})
            continue
        if t.typ == 'station':
            # `rohrpost`: `+station kueche x=8 y=26` mit `# Name`; `still=ja` trägt erst ein Schild, wenn dort etwas landet
            szene.setdefault('stationen', []).append({'id': t.id, 'name': titel(t)} | {k: wert(v) for k, v in t.werte.items()})
            continue
        if t.typ == 'buechse':
            # `rohrpost`: `+buechse nach=kueche offen=ja`, `# Was drin ist`, darunter, was man hört, wenn sie ankommt
            szene.setdefault('buechsen', []).append({k: wert(v) for k, v in t.werte.items()} | {'name': titel(t)} | ({'text': zusammen(d, zeilen)} if zeilen else {}))
            continue
        if t.typ == 'ziel' and szene['handgriff'] == 'fernrohr':
            # `+ziel vier ort=zehner gibt=`, `# Name`, Text. Die Plätze stehen in lib/handgriffe/bild/zehner.dart.
            if t.werte['ort'] not in FALKENPLAETZE:
                raise Fehler(f'Zeile {t.nr}: Platz „{t.werte["ort"]}“ gibt es im Fernrohr nicht')
            szene.setdefault('ziele', []).append({'id': t.id, 'ort': t.werte['ort'], 'name': titel(t), 'text': '\n'.join(zeilen)})
            d.en.setdefault('\n'.join(zeilen), '\n'.join(d.en[z] for z in zeilen))
            if 'gibt' in t.werte:
                funde[t.id] = liste(t.werte['gibt'])
            continue
        if t.typ == 'kind' and szene['handgriff'] == 'daneben':
            # `+kind carla gibt=`, `# Carla`, erste Zeile: wen man sucht, zweite: was das Kind dann sagt.
            if t.id not in KLASSENKINDER:
                raise Fehler(f'Zeile {t.nr}: Kind „{t.id}“ sitzt nicht in lib/handgriffe/bild/klasse.dart')
            szene.setdefault('kinder', []).append({'id': t.id, 'name': titel(t), 'text': zeilen[0], 'antwort': zeilen[1]})
            if 'gibt' in t.werte:
                funde[t.id] = liste(t.werte['gibt'])
            continue
        if t.typ == 'moment':
            # `+moment 23:10 butler=uhr zofe=- edmund=kamin|tisch liegt=edmund`, Text, `! butler: Einwand`
            m = {'zeit': t.id, 'text': zeilen[0], 'loesung': {}}
            for wer, wo in t.werte.items():
                if wer in ('liegt', 'geduckt'):
                    m.setdefault('haltung', {}).update({x: wer for x in liste(wo)})
                else:
                    m['loesung'][wer] = wo.split('|') if '|' in wo else wo
            if ein := {wer: x for z, wer, x in t.texte if z == '!'}:
                m['einwaende'] = ein
            szene.setdefault('momente', []).append(m)
            continue
        if t.typ == 'antwort':
            # Schlussfrage bei `funk`, `wand` und `geraeusche`: `+antwort richtig=ja`, sonst sagt `! `, warum nicht.
            szene.setdefault('antworten', []).append({k: wert(v) for k, v in t.werte.items()} | {'text': zeilen[0]} | {'warum': w for w in t.worte_text('!')})
            continue
        if t.typ == 'raum':
            # `schritte`: `+raum flur boden=teppich x=0 y=13 b=23 h=2` mit `# Name`
            szene.setdefault('raeume', []).append({'id': t.id, 'name': titel(t)} | {k: wert(v) for k, v in t.werte.items()})
            continue
        if t.typ == 'tuer':
            # `schritte`: `+tuer flur nach=studio art=tuer`
            szene.setdefault('tueren', []).append({'von': t.id} | {k: wert(v) for k, v in t.werte.items()})
            continue
        if t.typ == 'unterwegs':
            # `schritte`: `+unterwegs papier2 bei=1` mit höchstens drei Wörtern
            szene.setdefault('unterwegs', []).append({'klang': t.id, 'text': zeilen[0]} | {k: wert(v) for k, v in t.werte.items()})
            continue
        if t.typ == 'band':
            szene.setdefault('band', []).append({'klang': t.id, 'text': zeilen[0]} | {k: wert(v) for k, v in t.werte.items()})
            continue
        if t.typ in HOEREN:
            e = {k: wert(v) for k, v in t.werte.items() if k != 'gibt'} | {'name': titel(t), 'text': ' '.join(zeilen)}
            for k in ('wo', 'bis'):
                if k in t.werte and t.typ == 'rede':
                    e[k] = [float(x) for x in t.werte[k].split('/')]
            if t.worte:
                e['id' if t.typ in ('person', 'versteck') else 'wer'] = t.id
            if not e['text']:
                del e['text']
            elif len(zeilen) > 1:
                d.en.setdefault(e['text'], ' '.join(d.en[z] for z in zeilen))
            if w := t.worte_text('!'):
                e['warum'] = w[0]
            if t.typ in ('anruf', 'versteck'):
                szene[t.typ] = e
            else:
                szene.setdefault(HOEREN[t.typ], []).append(e)
            if 'gibt' in t.werte:
                funde[t.id] = liste(t.werte['gibt'])
            continue
        if t.typ not in listen:
            # Text mit mehreren Zeilen: `+text`, `+kopf`, `+gruss`, `+ende`, `+frage`
            szene[t.typ] = '\n'.join(zeilen)
            d.en[szene[t.typ]] = '\n'.join(d.en[z] for z in zeilen)
            continue
        e = {k: wert(v) for k, v in t.werte.items() if k != 'gibt'}
        if t.worte:
            e['id'] = t.id
        if n := t.worte_text('#'):
            e['name'] = n[0]
        if zeilen:
            e['text'] = zeilen[0]
        if w := t.worte_text('-'):
            e['worte'] = w[0]
        if 'gibt' in t.werte:
            funde[t.id] = liste(t.werte['gibt'])
        if w := t.worte_text('!'):
            e['warum'] = w[0]
        if 'was' in e and e['was'] not in BILDER | GERAEUSCHE:
            raise Fehler(f'Zeile {t.nr}: „was={e["was"]}“ kann keine Szene zeichnen')
        szene.setdefault(listen[t.typ], []).append(e)
    if szene['handgriff'] in ('tathergang', 'dietrich', 'tresor', 'tonband', 'klavier', 'stimmprobe', 'funk', 'wand', 'geraeusche', 'schritte'):
        szene.setdefault('id', b.id)
    if szene['handgriff'] in ('tonband', 'stimmprobe', 'funk', 'wand'):
        szene['kapitel'] = kapitel
    if szene['handgriff'] == 'doppellupe':
        pruefe_doppellupe(d, b, szene)
    if szene['handgriff'] == 'tischordnung':
        loesungen = sitzordnung(szene)
        if len(loesungen) != 1:
            raise Fehler(f'Zeile {b.nr}: die Sitzordnung hat {"keine" if not loesungen else "mehr als eine"} Lösung')
        szene['loesung'] = loesungen[0]
    if szene['handgriff'] == 'gebote':
        szene['leute'] = liste(szene['leute'])
        da = {*szene['leute'], 'bild'}
        for g in szene['gebote']:
            if fremd := {g['wer'], *g['schauen'], *(n['wer'] for n in g['nebenbei'])} - da:
                raise Fehler(f'Zeile {b.nr}: {", ".join(sorted(fremd))} sitzt nicht im Saal')
            if g['wer'] in g['schauen'] or any(n['wer'] == g['wer'] for n in g['nebenbei']):
                raise Fehler(f'Zeile {b.nr}: „{g["wer"]}“ bietet und tut zugleich etwas anderes')
            if (g['geste'] == 'finger') != (g['wer'] == 'bild'):
                raise Fehler(f'Zeile {b.nr}: den Finger gibt es nur am Bild')
        if ohne := da - {p['wer'] for p in szene.get('proteste', [])}:
            raise Fehler(f'Zeile {b.nr}: `+protest` fehlt für {", ".join(sorted(ohne))}')
    if szene['handgriff'] == 'fragestreifen':
        streifen, antworten, gebraucht = szene.get('streifen', []), szene.get('sagt', []), set()
        for a in antworten:
            for k, v in a['wenn'].items():
                if v not in [w['id'] for s in streifen if s['id'] == k for w in s['worte']]:
                    raise Fehler(f'Zeile {b.nr}: `+sagt` nennt {k}={v}, das steht auf keinem Streifen')
        for frage in itertools.product(*([(s['id'], w) for w in s['worte']] for s in streifen)):
            if all('richtig' in w for _, w in frage):
                continue
            steht = {k: w['id'] for k, w in frage}
            passt = next((i for i, a in enumerate(antworten) if all(steht[k] == v for k, v in a['wenn'].items())), None)
            if passt is None:
                raise Fehler(f'Zeile {b.nr}: auf „{" ".join(w["text"] for _, w in frage)}“ antwortet niemand')
            gebraucht.add(passt)
        if len(streifen) != 3 or len(gebraucht) != len(antworten):
            raise Fehler(f'Zeile {b.nr}: es braucht drei Streifen, und diese Antworten kommen nie vor: {[a["text"] for i, a in enumerate(antworten) if i not in gebraucht]}')
    if szene['handgriff'] == 'tischdecken':
        wohnt = [x for f in szene.get('fenster', []) for x in f['leute']]
        if len(szene.get('gaeste', [])) != 8 or not set(wohnt) <= set(szene['gaeste']) or len(set(wohnt)) != len(wohnt) or not {f['id'] for f in szene['fenster']} <= {'dritter', 'zweiter', 'links', 'rechts', 'unten', 'keller'}:
            raise Fehler(f'Zeile {b.nr}: acht `$ gaeste`, und wer in einem `+fenster` steht, sitzt auch am Tisch')
    if szene['handgriff'] == 'faehrte':
        w = szene.get('spuren', [])
        for x in w:
            if x.get('art', 'stiefel') not in ('stiefel', 'schuh', 'absatz', 'filz', 'pfote', 'huf') or not re.fullmatch(r'[\d.]+,[\d.]+(\*\d+)?(;[\d.]+,[\d.]+(\*\d+)?)+', x.get('punkte', '')):
                raise Fehler(f'Zeile {b.nr}: `+spur {x["id"]}` braucht `punkte=x,y;x,y;…` und als `art` stiefel, schuh, absatz, filz, pfote oder huf')
        ids = [x['id'] for x in w]
        if not ids or len(set(ids)) != len(ids) or not set(szene.get('folge', [])) <= set(ids) or szene.get('folge', []) != [i for i in ids if i in szene.get('folge', [])]:
            raise Fehler(f'Zeile {b.nr}: `$ folge` nennt Spuren in der Reihenfolge, in der sie auch dastehen: {ids}')
        if 'wo' in szene and (szene['wo'] not in (('lager', 'probier', 'fabriktor', 'pfoertner', 'kontor', 'salon', 'muster', 'mal') if szene.get('hof') == 'fabrik' else ('torhaus', 'tor', 'turm', 'keller')) or 'frage' not in szene) or 'suche' in szene and not {'suchen', 'leer'} <= set(szene):
            raise Fehler(f'Zeile {b.nr}: zu `$ wo` gehört `+frage`, zu `$ suche` gehören `+suchen` und `+leer`')
    if szene['handgriff'] == 'stoppuhr':
        w = szene.get('werke', [])
        if len(w) < 3 or any(x.get('art', x['id']) not in ('kirche', 'telefon', 'kuckuck', 'mond', 'standuhr', 'radio', 'wecker') or not 0 <= x['nach'] <= 8 for x in w) or w[0]['nach'] != 0 or szene.get('wem') not in [x['id'] for x in w] or 'frage' not in szene:
            raise Fehler(f'Zeile {b.nr}: mindestens drei `+werk`, das erste mit nach=0, keines später als acht Sekunden, dazu `$ wem` und `+frage`')
    if szene['handgriff'] == 'landkarte':
        w = szene.get('zeichen', [])
        if not 3 <= len(w) <= 8 or sum('wo' not in x for x in w) != 1 or any(x['art'] not in ('zug', 'wanderer', 'boot', 'seilbahn', 'huette', 'ente', 'kirche', 'hirsch') for x in w):
            raise Fehler(f'Zeile {b.nr}: drei bis acht `+zeichen`, genau eines davon ohne `wo`')
    if szene['handgriff'] == 'scherenschnitt':
        if szene.get('motiv') not in ('hedda', 'katze', 'ente', 'teekanne', 'glocke', 'fisch', 'tanne', 'schluessel') or 'reihe' in szene and szene['reihe'].count('?') != 1:
            raise Fehler(f'Zeile {b.nr}: `$ motiv` aus scherenmotive.dart, und in `+reihe` genau ein `?`')
    if szene['handgriff'] == 'kerbzettel':
        jahre = [int(j) for j in szene.get('jahre', '').split(',') if j]
        if not 2 <= len(szene.get('stuecke', ())) <= 9 or any('jahr' in s and s['jahr'] not in jahre for s in szene['stuecke']):
            raise Fehler(f'Zeile {b.nr}: zwei bis neun `+stueck`, und jedes `jahr=` steht auch in `$ jahre`')
    if szene['handgriff'] == 'kurbelrechner':
        w = szene.get('zettel', [])
        if not 1 <= len(w) <= 6 or sum('voll' in z or z.get('bezahlt', z['stueck'] * z['preis']) != z['stueck'] * z['preis'] for z in w) != 1:
            raise Fehler(f'Zeile {b.nr}: ein bis sechs `+zettel`, und auf genau einem fehlt etwas (`bezahlt=` weniger als `stueck` mal `preis`, oder `voll=`)')
        if any(z['preis'] > 99999 or z.get('bezahlt', 0) > min(99999, z['stueck'] * z['preis']) or z['stueck'] > 999 or z['stueck'] * z['preis'] > z.get('voll', 9999999) for z in w):
            raise Fehler(f'Zeile {b.nr}: Die Maschine hat oben fünf Stellen und unten sieben, und niemand hat zu viel bezahlt')
    if szene['handgriff'] == 'buecherwand':
        w = szene.get('faecher', [])
        nummern = sorted(b_['gesucht'] for f in w for b_ in f['baende'] if 'gesucht' in b_)
        if not 2 <= len(w) <= 7 or not nummern or nummern != list(range(len(nummern))) or any(len(f['baende']) > 2 * szene.get('reihen', 5) for f in w):
            raise Fehler(f'Zeile {b.nr}: zwei bis sieben `+fach`, darin höchstens zwei `++band` je Reihe, und die gesuchten zählen `gesucht=0`, `gesucht=1` …')
    if szene['handgriff'] == 'stofflupe':
        w, stoffe = szene.get('leute', []), {'strick', 'zopf', 'cord', 'baumwolle', 'jeans', 'leder', 'filz', 'daune', 'karo', 'fischgrat', 'glatt'}
        if not 4 <= len(w) <= 24 or not any(m.get('gesucht') for m in w) or any(m.get(k, 'cord') not in stoffe for m in [*w, *szene.get('proben', [])] for k in ('stoff', 'unterstoff', 'kopfstoff')) or any(not re.fullmatch('[0-9a-f]{6}', str(m[k])) for m in [*w, *szene.get('proben', [])] for k in ('farbe', 'unter', 'kopffarbe', 'tuch') if k in m):
            raise Fehler(f'Zeile {b.nr}: vier bis vierundzwanzig `+person`, mindestens eine mit `gesucht=1`, jede Farbe sechs Stellen mit mindestens einem Buchstaben, und als Stoff nur {", ".join(sorted(stoffe))}')
    if szene['handgriff'] == 'packen':
        formen = {k: ''.join(z).count('#') for k, z in re.findall(r"'(\w+)': Packform\(const \[(.*?)\]\)", (WURZEL / 'lib/handgriffe/packen_spiel.dart').read_text(encoding='utf-8'))}
        w, platz = szene.get('dinge', []), szene.get('breite', 6) * szene.get('hoehe', 5)
        if fremd := [x.get('was') for x in w if x.get('was') not in formen]:
            raise Fehler(f'Zeile {b.nr}: „{fremd[0]}“ kann man nicht einpacken, nur {", ".join(sorted(formen))}')
        voll = sum(formen[x['was']] * x.get('zahl', 1) for x in w if not x.get('nein'))
        if not w or voll > platz or any(not re.fullmatch('[0-9a-f]{6}', str(x['farbe'])) for x in w if 'farbe' in x):
            raise Fehler(f'Zeile {b.nr}: Die `+ding` brauchen zusammen {voll} Kästchen, der Koffer hat {platz}. Jede Farbe hat sechs Stellen mit mindestens einem Buchstaben')
    if szene['handgriff'] == 'laermstreifen':
        w, dart = szene.get('laute', []), (WURZEL / 'lib/handgriffe/laermstreifen_spiel.dart').read_text(encoding='utf-8')
        formen = set(re.findall(r"^  '(\w+)': _\w+,$", dart, re.M))
        if not 2 <= len(w) <= 6 or {x['form'] for x in w + szene.get('andere', [])} - formen or any(x['geste'] not in ('schuetteln', 'ruehren', 'fallen', 'halten', 'klopfen') for x in w):
            raise Fehler(f'Zeile {b.nr}: Zwei bis sechs `+laut`, jedes mit einer Geste und einer Form aus {", ".join(sorted(formen))}')
        if len({x['form'] for x in w}) < len(w) or not all(x.get('fehlt') or x.get('ende', x['minute']) >= x['minute'] for x in w):
            raise Fehler(f'Zeile {b.nr}: Jedes `+laut` braucht seine eigene Form')
        a, e = szene.get('taub', [99, 99])
        if any(bool(x.get('fehlt')) != (a <= x['minute'] - 0.4 and x['minute'] + 0.4 <= e) for x in w):
            raise Fehler(f'Zeile {b.nr}: Was fehlt, muss mitten in `+taub von=… bis=…` liegen, alles andere davor')
    if szene['handgriff'] == 'kurve':
        formen = set(re.findall(r"^  '(\w+)': _", (WURZEL / 'lib/handgriffe/laermstreifen_spiel.dart').read_text(encoding='utf-8'), re.M))
        for x in szene.get('merkmale', []):
            if x.get('art') not in ('dellen', 'tal', 'krakel', 'stufe', 'absturz', 'laut', 'glatt') or x['art'] == 'laut' and x.get('form') not in formen:
                raise Fehler(f'Zeile {b.nr}: `+merkmal {x["id"]}` braucht `art=` (dellen, tal, krakel, stufe, absturz, laut, glatt), bei `laut` auch `form=` aus {", ".join(sorted(formen))}')
            if not szene.get('von', 14) <= x['um'] <= x['um'] + x.get('lang', 0.5) <= szene.get('bis', 31):
                raise Fehler(f'Zeile {b.nr}: `+merkmal {x["id"]}` liegt nicht auf dem Streifen')
    if szene['handgriff'] == 'kantenprobe':
        dart = (WURZEL / 'lib/handgriffe/kantenprobe_spiel.dart').read_text(encoding='utf-8')
        arten, w, k = set(re.findall(r'^  (\w+)\(krumm:', dart, re.M)), szene.get('werkzeuge', []), [x['art'] for x in szene.get('kanten', [])]
        if not 3 <= len(w) <= 6 or len(set(w)) < len(w) or set(w) - arten:
            raise Fehler(f'Zeile {b.nr}: `$ werkzeuge:` nennt drei bis sechs verschiedene aus {", ".join(sorted(arten))}')
        if not 1 <= len(k) <= 5 or len(set(k)) < len(k) or set(k) - set(w):
            raise Fehler(f'Zeile {b.nr}: Eine bis fünf `+kante art=…`, jede mit einem eigenen Werkzeug aus dem Kasten')
    if szene['handgriff'] == 'kastanien':
        dart = (WURZEL / 'lib/handgriffe/kastanien_spiel.dart').read_text(encoding='utf-8')
        arten = {a: dict(re.findall(r"(\w+): '(\w+)'", w)) for a, w in re.findall(r"^  (\w+)\((kopf: .*)\)[,;]$", dart, re.M)}
        werte = {'kopf': 'ein bleibt', 'kippen': 'selbst hilfe liegt', 'licht': 'oben unten nie', 'rufen': 'blitz flink halbe nacht nie', 'streichen': 'ja nein', 'bahn': 'ja nein', 'hut': 'ja nein'}
        f, w = [x['art'] for x in szene.get('figuren', [])], szene.get('saetze', [])
        if not 1 <= len(f) <= 6 or len(set(f)) < len(f) or set(f) - set(arten):
            raise Fehler(f'Zeile {b.nr}: Eine bis sechs verschiedene `+figur art=…` aus {", ".join(sorted(arten))}')
        if not 2 <= len(w) <= (8 if len(f) == 1 else 4) or any(x['soll'] not in werte.get(x['probe'], '').split() for x in w) or len({x['probe'] for x in w}) < len(w):
            raise Fehler(f'Zeile {b.nr}: `+satz probe=… soll=…` passt nicht. Möglich: {werte}')
        if len(f) > 1 and sum(all(arten[a].get(x['probe'], 'nein') == x['soll'] for x in w) for a in f) != 1:
            raise Fehler(f'Zeile {b.nr}: Zu genau einer Figur müssen alle Sätze passen')
    if szene['handgriff'] == 'tuchprobe':
        dart = (WURZEL / 'lib/handgriffe/tuchprobe_spiel.dart').read_text(encoding='utf-8')
        arten = {a: dict(re.findall(r"(\w+): '(\w+)'", w)) for a, w in re.findall(r"^  (\w+)\((waerme: .*)\)[,;]$", dart, re.M)}
        f, w = [x['art'] for x in szene.get('tuecher', [])], szene.get('saetze', [])
        if not 2 <= len(f) <= 6 or len(set(f)) < len(f) or set(f) - set(arten):
            raise Fehler(f'Zeile {b.nr}: Zwei bis sechs verschiedene `+tuch art=…` aus {", ".join(sorted(arten))}')
        if not 2 <= len(w) <= 4 or len({x['gefuehl'] for x in w}) < len(w) or any(x['soll'] not in {a.get(x['gefuehl']) for a in arten.values()} for x in w):
            raise Fehler(f'Zeile {b.nr}: `+satz gefuehl=… soll=…` passt nicht. Möglich: {arten}')
        if sum(all(arten[a][x['gefuehl']] == x['soll'] for x in w) for a in f) != 1:
            raise Fehler(f'Zeile {b.nr}: Zu genau einem Tuch müssen alle Zettel passen')
    if szene['handgriff'] == 'kleiderstange':
        z, s = szene.get('zeilen', []), szene.get('schilder', [])
        if not 2 <= len(z) <= 6 or not 3 <= len(s) <= 10:
            raise Fehler(f'Zeile {b.nr}: Zwei bis sechs `+zeile` und drei bis zehn `+schild`')
        if [sum(x.get('zu') == i for x in s) for i in range(len(z))] != [x.get('zahl', 1) for x in z] or sum('zu' not in x for x in s) != 1:
            raise Fehler(f'Zeile {b.nr}: Jede Zeile braucht so viele Schilder, wie `zahl` sagt, und genau ein Schild bleibt ohne Zeile')
    if szene['handgriff'] == 'handyfoto':
        x = szene.get('dinge', [])
        if {y['art'] for y in x} - {'tasche', 'glitzer', 'gesicht', 'uhr', 'gemaelde', 'fenster', 'vorhang', 'teller', 'finger', 'umschlag', 'daumen'} or len({y['art'] for y in x}) != len(x):
            raise Fehler(f'Zeile {b.nr}: `+ding` mit unbekannter oder doppelter `art`')
        if not 1 <= sum(y.get('seltsam', False) for y in x) <= 6 or any(y.get('seltsam') and y['art'] in ('gesicht', 'finger', 'umschlag', 'daumen') for y in x):
            raise Fehler(f'Zeile {b.nr}: Ein bis sechs Dinge sind `seltsam=ja`, nie `gesicht`, `finger`, `umschlag` oder `daumen`')
    if szene['handgriff'] == 'hausordnung':
        zeichen = {'tag': 'himmel', 'nacht': 'himmel', 'regen': 'himmel', 'zug': 'zug', 'mittag': 'uhr', 'sonntag': 'tag', 'kaelte': 'grad', 'durst': 'durst', 'tropft': 'tropft'}
        z, x = szene['zimmer'], szene.get('regeln', [])
        for r in x:
            bed = [w for k in ('wenn', 'ausser') for w in r.get(k, '').split(',') if w]
            if r.get('ding', 'lampe') not in ('lampe', 'vorhang', 'radio', 'ofen', 'fenster', 'tisch') or any(zeichen.get(w) not in z for w in bed) or len(r.get('fragen', [])) != len(bed) or (bed and 'ding' not in r):
                raise Fehler(f'Zeile {b.nr}: Paragraf {r["nr"]}: unbekanntes `ding`, eine Bedingung, die man im `zimmer` nicht sieht, oder nicht zu jeder eine Frage')
        if not 3 <= len(x) <= 10 or len({r['nr'] for r in x}) != len(x):
            raise Fehler(f'Zeile {b.nr}: `hausordnung` braucht drei bis zehn `+regel` mit verschiedenen Nummern')
    if szene['handgriff'] == 'laufweg':
        x, t = szene['boden'], [y['nr'] for y in szene.get('tueren', [])]
        if len({len(z) for z in x}) != 1 or not re.fullmatch(r'[ptsdwg.SFKTLCP0-9]+', ''.join(x)) or sorted(t) != sorted(int(z) for z in ''.join(x) if z.isdigit()) or t != list(range(1, len(t) + 1)):
            raise Fehler(f'Zeile {b.nr}: `boden` braucht gleich lange Zeilen aus bekannten Zeichen, und zu jeder Ziffer eine `+tuer`, von 1 an')
        if any(z.isdigit() for y in x[1:-1] for z in y) or not re.fullmatch(r'[ptsdwg.]*\|[ptsdwg.]*', szene['gehoert']) or x[szene['ziel'][1]][szene['ziel'][0]] not in 'ptsdwg.':
            raise Fehler(f'Zeile {b.nr}: Türen liegen in der ersten oder letzten Zeile, `gehoert` hat genau eine Pause `|`, und am `ziel` steht nichts')
    if szene['handgriff'] == 'schreibprobe':
        x, eigen, arten = szene.get('zettel', []), szene['maschine'], {'fehlt', 'hoch', 'tief', 'schief', 'blass', 'voll', 'doppelt'}
        anders = [any(z.get('macken', eigen).get(c) != eigen.get(c) for c in z['text'] if c != ' ') for z in x]
        if not 2 <= len(x) <= 6 or any(w not in arten for m in [eigen, *(z.get('macken', {}) for z in x)] for w in m.values()):
            raise Fehler(f'Zeile {b.nr}: `schreibprobe` braucht zwei bis sechs `+zettel` und nur Macken, die es gibt')
        if True not in anders or False not in anders or any(len(z['text']) > 46 or max(map(len, z['text'].split())) > 18 for z in x):
            raise Fehler(f'Zeile {b.nr}: Ein Zettel muss von hier sein und einer nicht, und jeder passt auf drei Zeilen zu achtzehn Zeichen')
    if szene['handgriff'] == 'wochenplan' and (not {'nach', 'vor'} >= {f['seite'] for f in szene.get('funde', [])} or not 1 <= len(szene.get('funde', [])) <= 3 or not szene.get('dienst') or 'mitte' not in szene):
        raise Fehler(f'Zeile {b.nr}: `wochenplan` braucht ein bis drei `+fund` mit seite=nach oder seite=vor, `+dienst` und `+mitte`')
    if szene['handgriff'] == 'zwilling' and (not 1 <= len(szene.get('regler', [])) <= 3 or 'farbe' not in szene or (szene.get('leute') and sum('richtig' in p for p in szene['leute']) != 1)):
        raise Fehler(f'Zeile {b.nr}: `zwilling` braucht `+farbe`, ein bis drei `+regler` und unter den `+handy` genau eines mit richtig=ja')
    if szene['handgriff'] == 'mitschrift' and (not szene.get('folge') or szene['folge'][0] <= 0 or not szene.get('blaetter') or not szene.get('ziele') or any(z['blatt'] >= len(szene['blaetter']) for z in szene['ziele'])):
        raise Fehler(f'Zeile {b.nr}: `mitschrift` braucht `$ folge: [9.4, -3.6, 5]` (zuerst Klang), mindestens ein `+blatt` und je gesuchter Stelle ein `+ziel`')
    if szene['handgriff'] == 'verteilen':
        wer, alle_ = [p['wer'] for p in szene.get('leute', [])], [g['wem'] for g in szene.get('dinge', [])]
        wem = [w for w in alle_ if w]
        # Ein Ding ohne `wem` bleibt übrig, dann darf aber niemand leer ausgehen.
        if not 2 <= len(wer) <= 8 or not 2 <= len(alle_) <= 8 or len(set(wer)) != len(wer) or set(wem) - set(wer) or len(set(wer) - set(wem)) + len(alle_) - len(wem) > 1:
            raise Fehler(f'Zeile {b.nr}: `verteilen` braucht zwei bis acht `+person` und `+ding`; jedes gehört einer davon, höchstens eine geht leer aus oder höchstens ein Ding bleibt übrig')
    if szene['handgriff'] == 'schluesselbund':
        def geht(k, s):
            a, b_ = k.get('stiel', 'voll'), s.get('stiel', 'voll')
            if 'flach' in (a, b_):
                return a == b_ and k['bart'] == s['bart']
            return a == b_ and len(k['bart']) == len(s['bart']) and k['bart'].endswith('1') and all(x == '0' for x, y in zip(k['bart'], s['bart']) if y == '0')
        schl, bund = szene.get('schloesser', ()), szene.get('schluessel', ())
        if not (1 <= len(schl) <= 4 and len(schl) <= len(bund) <= 9) or any(not re.fullmatch('[01]{1,4}', x.get('bart', '')) for x in (*schl, *bund)):
            raise Fehler(f'Zeile {b.nr}: `schluesselbund` braucht ein bis vier `+schloss` und bis neun `+schluessel`, jeder mit `bart=` aus höchstens vier Ziffern 0 und 1')
        if any(sum(geht(k, s) for k in bund) != 1 for s in schl) or any(sum(geht(k, s) for s in schl) > 1 for k in bund):
            raise Fehler(f'Zeile {b.nr}: Zu jedem Schloss muss genau ein Schlüssel passen, und keiner zu zweien')
    if szene['handgriff'] == 'zurueckblaettern':
        da = {'theke': {'teller', 'fenster', 'tasse'}, 'becken': {'stiefel', 'fax', 'becken'}, 'boe': {'tuer', 'palme', 'tasche'}, 'vordach': {'block', 'becken', 'tassen'}}
        blaetter = szene.get('blaetter', [])
        if not szene.get('wer') or not 1 <= len(blaetter) <= 4:
            raise Fehler(f'Zeile {b.nr}: `zurueckblaettern` braucht `$ wer` und ein bis vier `+blatt`')
        for x in blaetter:
            ids = [q['id'] for q in x['dinge']]
            if not set(ids) <= da.get(x['bild'], set()) or len(set(ids)) != len(ids) or sum(q.get('richtig', False) for q in x['dinge']) != 1 or not x['ruft']:
                raise Fehler(f'Zeile {b.nr}: `zurueckblaettern`: Blatt {x["bild"]} braucht genau ein `+hingesehen` mit mindestens einem Satz, und nur Dinge aus {sorted(da.get(x["bild"], set()))}')
    if szene['handgriff'] == 'waescheleine':
        wer, risse = [p['wer'] for p in szene.get('leute', [])], [x['wer'] for x in szene.get('bilder', [])]
        if not 2 <= len(wer) <= 8 or len(set(wer)) != len(wer) or sorted(wer) != sorted(risse):
            raise Fehler(f'Zeile {b.nr}: `waescheleine` braucht zwei bis acht `+person` und zu jeder genau einen `+riss` mit derselben Kennung')
    if szene['handgriff'] == 'zauberwand':
        texte, zeichen, n = szene.pop('glyphen', {}), [], {}
        for y, reihe in enumerate(szene.pop('wand', '').split('/')):
            for x in reihe.split(','):
                n[x] = n.get(x, 0) + 1
                ident = x if n[x] == 1 else f'{x}{n[x]}'
                zeichen.append({'id': ident, 'bild': x, 'reihe': y, **({'text': texte[ident]} if ident in texte else {})})
        szene['zeichen'] = zeichen
        da, zeilen_n = {x['id'] for x in zeichen}, len(szene.get('zeilen', []))
        if not 4 <= len(zeichen) <= 18 or not 1 <= zeilen_n <= 6 or sorted(r['zeile'] for r in szene.get('regeln', []) if r.get('zeile')) != list(range(1, zeilen_n + 1)):
            raise Fehler(f'Zeile {b.nr}: `zauberwand` braucht `$ wand`, ein bis sechs `+zeile` und zu jeder genau ein `+zauber` mit `zeile=`')
        if not set(texte) <= da or any(not set(filter(None, r.get('malt', '').split(','))) <= da for r in szene['regeln']):
            raise Fehler(f'Zeile {b.nr}: `zauberwand`: `+glyphe` oder `malt=` nennt ein Zeichen, das nicht in `$ wand` steht')
    if szene['handgriff'] == 'schlupfloch':
        da = [x['id'] for x in szene.get('sachen', [])]
        alle = [z for y in szene.get('seiten', []) for z in y['saetze']]
        if not 2 <= len(da) <= 6 or not 3 <= len(szene.get('seiten', [])) <= 7 or 'wer' not in szene or not szene['nein']:
            raise Fehler(f'Zeile {b.nr}: `schlupfloch` braucht `+amtsperson` mit mindestens drei Zeilen, zwei bis sechs `+einwand` und drei bis sieben `+abschnitt`')
        for k, a in (('fuer', 'loch'), ('gegen', 'gegen')):
            if sorted(z[k] for z in alle if k in z) != sorted(da):
                raise Fehler(f'Zeile {b.nr}: `schlupfloch`: Jedes Ding aus `+einwand` steht genau einmal in einem `{a}=`')
        if any(('fuer' in z) != (z['text'].count('|') == 2) for z in alle):
            raise Fehler(f'Zeile {b.nr}: `schlupfloch`: Die dünne Stelle steht zwischen zwei `|`, und nur in Sätzen mit `loch=`')
    if szene['handgriff'] == 'sprechstunde':
        szene.pop('aussehen', None)
        kennt = {'herz': ('ok', 'leise', 'stolpert', 'galoppiert', 'walzer', 'huepft'), 'lunge': ('ok', 'pfeift', 'regen', 'frosch'), 'bauch': ('ok', 'knurrt', 'rennen', 'wecker', 'falter'), 'stirn': ('ok', 'gewitter'), 'augen': ('ok', 'muede', 'traenen', 'weit'), 'ohr': ('rund', 'klein', 'spitz', 'kerbe', 'lang', 'perle'), 'hand': ('ok', 'butter', 'tinte', 'erde', 'mehl', 'faden')}
        leute = [x['wer'] for x in szene.get('patienten', [])]
        if not 3 <= len(leute) <= 6 or sorted(leute) != sorted(k['wem'] for k in szene.get('kartei', [])):
            raise Fehler(f'Zeile {b.nr}: `sprechstunde` braucht drei bis sechs `+patient` und für jeden genau eine `+kartei`')
        for x in szene['patienten']:
            orte = [y['wo'] for y in x['befunde']]
            if not 1 <= len(orte) <= 3 or len(set(orte)) < len(orte) or any(y['ist'] not in kennt.get(y['wo'], ()) for y in x['befunde']):
                raise Fehler(f'Zeile {b.nr}: `sprechstunde`: {x["wer"]} braucht ein bis drei `+befund` an verschiedenen Stellen ({kennt})')
    if szene['handgriff'] == 'herauslocken':
        szene.pop('aussehen', None)
        kennt = ('backt', 'misst', 'schraubt', 'blaettert', 'schlaeft', 'schach', 'strickt', 'giesst', 'telefoniert', 'tanzt', 'geigt', 'isst')
        da = [m['id'] for m in szene.get('mittel', [])]
        will = [x['lockt'] for x in szene.get('tueren', [])]
        if not 3 <= len(will) <= 6 or not 3 <= len(da) <= 6 or len(set(will)) < len(will) or not set(will) <= set(da):
            raise Fehler(f'Zeile {b.nr}: `herauslocken` braucht drei bis sechs `+haustuer` und `+mittel`, für jede Tür ein eigenes')
        if any(x['tut'] not in kennt for x in szene['tueren']) or any(m['art'] not in ('rufen', 'spielen', 'klingel', 'bellen', 'miau', 'duft') for m in szene['mittel']):
            raise Fehler(f'Zeile {b.nr}: `herauslocken` kennt hinter dem Vorhang nur {", ".join(kennt)}')
    if szene['handgriff'] == 'dirigieren':
        kennt = ('sternlein', 'koenigskinder', 'uebernsee', 'laterne', 'gedanken', 'haenschen', 'jakob', 'fuchs', 'kuckuck', 'mond', 'tannenbaum', 'summ', 'abend')
        lieder = [x['lied'] for x in szene.get('lieder', [])]
        if not 2 <= len(szene.get('fragen', [])) <= 6 or not 2 <= len(lieder) <= 6 or len(set(lieder)) < len(lieder) or not set(lieder) <= set(kennt):
            raise Fehler(f'Zeile {b.nr}: `dirigieren` braucht zwei bis sechs `+singt <lied>` mit Frage, Titel und Antwort, jedes Lied nur einmal (bekannt: {", ".join(kennt)})')
        # In der Mappe liegen sie nach dem Alphabet.
        szene['lieder'].sort(key=lambda x: re.sub(r'\W', '', x['titel']).lower())
    if szene['handgriff'] == 'nachstellen':
        kennt, dauert, ge = ('gong', 'schnarchen', 'schreien', 'niesen', 'pusten', 'ball', 'angel', 'teppich', 'uhr', 'kisten'), ('uhr', 'kisten'), szene.get('gestaendnisse', [])
        if not 2 <= len(ge) <= 6 or any(x['art'] not in kennt or not all(k in x for k in ('name', 'sagt', 'grund', 'ende')) or (x['art'] == 'uhr' and 'mit' not in x) for x in ge):
            raise Fehler(f'Zeile {b.nr}: `nachstellen` braucht zwei bis sechs `+gestaendnis <person> art=…` (bekannt: {", ".join(kennt)}) mit sechs Zeilen, bei `uhr` und `kisten` mit vier, und bei `uhr` ein `mit=<person>`')
    if szene['handgriff'] == 'zustellen':
        kennt = ('umzug', 'zurueck', 'trauer', 'porto', 'hund', 'reise', 'verwischt', 'schlaf')
        tueren, stempel, frage = [x['was'] for x in szene.get('tueren', [])], [x['was'] for x in szene.get('stempel', [])], szene.get('frage')
        if not 2 <= len(tueren) <= 7 or not len(tueren) <= len(stempel) <= 8 or len(set(tueren)) < len(tueren) or len(set(stempel)) < len(stempel) or not set(tueren) <= set(stempel) or not set(stempel) <= set(kennt) or (frage and frage['was'] not in tueren) or any('name' not in x for x in szene['tueren']):
            raise Fehler(f'Zeile {b.nr}: `zustellen` braucht zwei bis sieben `+tuer … was=…` mit Namen und zu jeder einen `+stempel … was=…` (bekannt: {", ".join(kennt)}), jedes nur einmal, `+brief` nur mit einem `was`, das es an einer Tür gibt')
    if szene['handgriff'] == 'kerzen':
        def wann(x):
            m = re.fullmatch(r'(\d\d?):(\d\d)', x or '')
            return int(m[1]) * 60 + int(m[2]) if m else None
        kerzen, jetzt, kerbe, kerben = szene.get('kerzen', []), wann(szene.get('jetzt')), szene.get('kerbe', 60), szene.get('kerben', 6)
        brennt = [None if wann(x['um']) is None or jetzt is None else (jetzt - wann(x['um'])) % 1440 for x in kerzen]
        if not 2 <= len(kerzen) <= 5 or None in brennt or len(set(brennt)) < len(brennt) or not all(kerbe / 6 < b <= kerbe * (kerben - 0.5) for b in brennt) or any('zeit' not in x or x['halter'] not in ('leuchter', 'tasse', 'griff', 'laterne', 'teller') for x in kerzen):
            raise Fehler(f'Zeile {b.nr}: `kerzen` braucht `$ jetzt: "1:30"` und zwei bis fünf `+kerze … um=22:30 halter=leuchter|tasse|griff|laterne|teller` mit Name und Uhrzeit in Worten, keine zwei zur selben Zeit und keine länger als eine ganze Kerze')
    if szene['handgriff'] == 'stricken':
        garne, stuecke = {x['id'] for x in szene.get('garne', [])}, szene.get('stuecke', [])
        paare = [(x.get('garn'), x.get('art')) for x in stuecke]
        if not garne or not 2 <= len(stuecke) <= 6 or len(set(paare)) < len(paare) or any(g not in garne or a not in ('locker', 'fest', 'gefallen', 'gleich', 'halb') for g, a in paare) or any('name' not in x for x in stuecke) or 'halb' in [a for _, a in paare[:-1]]:
            raise Fehler(f'Zeile {b.nr}: `stricken` braucht `+garn`, zwei bis sechs verschiedene `+stueck … garn=… art=locker|fest|gefallen|gleich|halb` mit Stunde und Aussehen, das halbe zuletzt')
    if szene['handgriff'] == 'doppelsinn':
        soll, saetze = [x['id'] for x in szene.get('botschaften', [])], szene.get('saetze', [])
        if not soll or sorted(soll) != sorted(x['fuer'] for x in saetze if 'fuer' in x) or any(('fuer' in x) == ('art' in x) or not {'freund', 'fremd'} <= x.keys() for x in saetze) or len(saetze) > 9 or 'freund_name' not in szene or 'fremd_name' not in szene:
            raise Fehler(f'Zeile {b.nr}: `doppelsinn` braucht `+freund`, `+fremd`, zu jeder `+botschaft` genau einen `+satz … fuer=…`, sonst `art=klar` oder `art=wirr`, je Satz zwei Bilder und höchstens neun Sätze')
        bilder = ''.join(p.read_text(encoding='utf-8') for p in sorted((WURZEL / 'lib/handgriffe/bild').glob('fundstuecke*.dart')))
        if fehlt := {w for x in saetze for w in (x['freund'], x['fremd']) if w not in ('flut', 'boot', 'rueckwaerts', 'herz', 'sechs', 'wolke') and f"'{w}': Fundstueck(" not in bilder}:
            raise Fehler(f'Zeile {b.nr}: Kein Bild für {", ".join(sorted(fehlt))} (`lib/handgriffe/bild/fundstuecke*.dart`)')
    if szene['handgriff'] == 'zuzweit':
        gaeste, paare = [x['id'] for x in szene.get('gaeste', [])], [x for p in szene.get('paare', []) for x in (p['a'], p['b'])]
        if not 4 <= len(gaeste) <= 12 or sorted(gaeste) != sorted(paare) or len(set(gaeste)) != len(gaeste):
            raise Fehler(f'Zeile {b.nr}: `zuzweit` braucht vier bis zwölf `+gast`, und jeder steht in genau einem `+paar … mit=…`')
    if szene['handgriff'] == 'ausprobieren':
        gehoert = {'tee': 'tasse', 'kerze': 'dochtschere', 'socke': 'pilz', 'handschuh': 'weiter', 'stiefel': 'knecht', 'ohr': 'rohr', 'ruecken': 'kratzer', 'nuss': 'knacker'}
        faelle, dinge = [x['id'] for x in szene.get('faelle', [])], [x['id'] for x in szene.get('dinge', [])]
        if not 2 <= len(faelle) <= 8 or not len(faelle) <= len(dinge) <= 8 or set(faelle) - set(gehoert) or set(dinge) - set(gehoert.values()):
            raise Fehler(f'Zeile {b.nr}: `ausprobieren` braucht zwei bis acht `+fall` ({", ".join(gehoert)}) und mindestens so viele `+ding` ({", ".join(gehoert.values())})')
        if fehlt := [gehoert[f] for f in faelle if gehoert[f] not in dinge]:
            raise Fehler(f'Zeile {b.nr}: Es fehlt `+ding {", ".join(fehlt)}`')
        if any(d not in dinge for f in szene['faelle'] for d in f.get('falsch', {})):
            raise Fehler(f'Zeile {b.nr}: `+unfug` nennt ein Ding, das es nicht gibt')
    if szene['handgriff'] == 'treppenhaus':
        tueren, dinge = szene.get('tueren', []), szene.get('dinge', [])
        if not 4 <= len(tueren) <= 6 or not 2 <= len(dinge) <= 6:
            raise Fehler(f'Zeile {b.nr}: `treppenhaus` braucht vier bis sechs `+tuer` und zwei bis sechs `+ding`')
        wem = [x.get('wem') for x in dinge]
        if fremd := [x for x in wem if x not in [t['id'] for t in tueren]]:
            raise Fehler(f'Zeile {b.nr}: `wem` nennt eine Tür, die es nicht gibt: {", ".join(map(str, fremd))}')
        if len(set(wem)) != len(wem):
            raise Fehler(f'Zeile {b.nr}: An jede Tür gehört höchstens ein Ding')
        if any(('bild' in x) == ('papier' in x) for x in dinge):
            raise Fehler(f'Zeile {b.nr}: `+ding` braucht entweder `bild=` oder `papier=`')
    if szene['handgriff'] == 'regiebuch':
        ids, tat = [x['id'] for x in szene.get('zeichen', [])], {x['tat'] for x in szene.get('zeichen', [])}
        if not ids or len(tat) != len(ids) or tat - {'luft', 'warten', 'fluestern', 'vorhang', 'schnee'}:
            raise Fehler(f'Zeile {b.nr}: `regiebuch` braucht `+zeichen` mit je einer eigenen `tat` (luft, warten, fluestern, vorhang, schnee)')
        for x in szene.get('zeilen', []):
            if x['zeichen'] not in ids or x['rolle'] not in ('dame', 'graf', 'holle', 'komiker') or x['bild'] not in ('saal', 'schloss', 'wald', 'winter'):
                raise Fehler(f'Zeile {b.nr}: `+zeile` mit unbekanntem Zeichen, unbekannter Rolle oder unbekanntem Bild')
        if fehlt := [x for x in ids if x not in [y['zeichen'] for y in szene.get('zeilen', [])]]:
            raise Fehler(f'Zeile {b.nr}: Diese Zeichen kommen in keiner `+zeile` vor: {", ".join(fehlt)}')
    if szene['handgriff'] == 'tischrunde':
        bl, liegt = szene.get('blaetter', []), szene.get('liegt', 1)
        if not 4 <= len(bl) <= 9 or not 1 <= liegt <= len(bl) - 2:
            raise Fehler(f'Zeile {b.nr}: `tischrunde` braucht vier bis neun `+blatt`, und mindestens zwei davon noch in der Hand')
        for i in range(liegt - 1, len(bl) - 1):
            if not bl[i].get('unten') or not bl[i + 1].get('oben'):
                raise Fehler(f'Zeile {b.nr}: Zwischen `+blatt {bl[i]["id"]}` und `+blatt {bl[i + 1]["id"]}` fehlt ein halber Satz')
        if fremd := [x for x in szene.get('stapel', '').split(',') if x and x not in [y['id'] for y in bl[liegt:]]]:
            raise Fehler(f'Zeile {b.nr}: `stapel` nennt, was nicht in der Hand ist: {", ".join(fremd)}')
    if szene['handgriff'] == 'anschrauben':
        orte, ziele = [o['id'] for o in szene.get('orte', ())], [x['ort'] for x in szene.get('schilder', ()) if 'ort' in x]
        if not 3 <= len(orte) <= 6 or not 2 <= len(szene.get('schilder', ())) <= 6:
            raise Fehler(f'Zeile {b.nr}: `anschrauben` braucht drei bis sechs `+leitung` und zwei bis sechs `+schild`')
        if not ziele or len(set(ziele)) != len(ziele) or set(ziele) - set(orte):
            raise Fehler(f'Zeile {b.nr}: Jedes `+schild` braucht `ort=` mit einer eigenen `+leitung`')
        if ohne := [o['id'] for o in szene['orte'] if not o.get('text')]:
            raise Fehler(f'Zeile {b.nr}: Bei `+leitung` fehlt, was am Stecker auffällt: {", ".join(ohne)}')
    if szene['handgriff'] == 'papagei':
        if not 2 <= len(szene.get('stimmen', ())) <= 6 or any(not 1 <= len(r['stimmen']) <= 3 for r in szene['runden']):
            raise Fehler(f'Zeile {b.nr}: `papagei` braucht zwei bis sechs `+stimme`, in jeder Runde eine bis drei')
        if ohne := [x['id'] for x in szene['stimmen'] if not x['ding'] or not x.get('satz')]:
            raise Fehler(f'Zeile {b.nr}: Bei `+stimme` fehlt `ding=` oder der Satz: {", ".join(ohne)}')
    if szene['handgriff'] == 'fleckenprobe':
        zeug, arten = [x['id'] for x in szene.get('zeug', ())], ('getropft', 'gerieben', 'gedrueckt')
        if not 2 <= len(zeug) <= 6 or not 1 <= len(szene.get('flecken', ())) <= 4:
            raise Fehler(f'Zeile {b.nr}: `fleckenprobe` braucht zwei bis sechs `+zeug` und einen bis vier `+fleck`')
        if falsch := [w for x in szene['flecken'] for w in x['teile'] if w.partition(':')[0] not in zeug or w.partition(':')[2] not in arten]:
            raise Fehler(f'Zeile {b.nr}: Bei `teile=` steht das Zeug und `getropft`, `gerieben` oder `gedrueckt`: {", ".join(falsch)}')
    if szene['handgriff'] == 'gegenton':
        regeln, la = (WURZEL / 'lib/handgriffe/gegenton_spiel.dart').read_text(encoding='utf-8'), szene.get('laute', ())
        if not all(any(bool(x.get('band')) == w for x in la) for w in (True, False)):
            raise Fehler(f'Zeile {b.nr}: `gegenton` braucht mindestens ein `+echt` und ein `+band`')
        if fehlt := [str(x.get('form')) for x in la if f"\n  '{x.get('form')}': (t)" not in regeln]:
            raise Fehler(f'Zeile {b.nr}: Diese Form gibt es nicht: {", ".join(fehlt)} (`tonhuellen` in `lib/handgriffe/gegenton_spiel.dart`)')
        if raus := [x['id'] for x in la if not 0 <= x.get('um', -1) <= 100 - x.get('lang', 8)]:
            raise Fehler(f'Zeile {b.nr}: Liegt nicht ganz auf dem Streifen (`um` und `lang` von 0 bis 100): {", ".join(raus)}')
        if lang := [x['kurz'] for x in la if len(x['kurz']) > 13]:
            raise Fehler(f'Zeile {b.nr}: Das Schildchen ist zu lang: {", ".join(lang)}')
    if szene['handgriff'] == 'planrolle':
        malt, pl = (WURZEL / 'lib/handgriffe/bild/planbilder.dart').read_text(encoding='utf-8'), szene.get('plaene', ())
        ids = [x['id'] for x in (*pl, *szene.get('rohre', ()))]
        if not 2 <= len(pl) <= 7 or len(ids) > 8 or len(set(ids)) != len(ids):
            raise Fehler(f'Zeile {b.nr}: `planrolle` braucht zwei bis sieben `+plan` und mit den `+rohr` höchstens acht Röhren, jede mit eigener Kennung')
        if fehlt := [x['bild'] for x in pl if f"\n  '{x['bild']}': _" not in malt]:
            raise Fehler(f'Zeile {b.nr}: Nicht gezeichnet: {", ".join(fehlt)} (`lib/handgriffe/bild/planbilder.dart`)')
    if szene['handgriff'] == 'klappbuch':
        malt, fi = (WURZEL / 'lib/handgriffe/bild/klappkostueme.dart').read_text(encoding='utf-8'), szene.get('figuren', ())
        oben, unten = malt.split('klappbeine = {')
        if not 2 <= len(fi) <= 8 or len({x['id'] for x in fi}) != len(fi):
            raise Fehler(f'Zeile {b.nr}: `klappbuch` braucht zwei bis acht `+figur`, jede mit eigener Kennung')
        if fehlt := [x['kleid'] for x in fi if f"\n  '{x['kleid']}': (z)" not in oben] + [x['beine'] for x in fi if f"\n  '{x['beine']}': (z)" not in unten]:
            raise Fehler(f'Zeile {b.nr}: Nicht gemalt: {", ".join(fehlt)} (`lib/handgriffe/bild/klappkostueme.dart`)')
        if fremd := [x[k] for x in szene.get('irrt', ()) for k in ('kopf', 'kleid', 'beine') if k in x and x[k] not in {y['id'] for y in fi}]:
            raise Fehler(f'Zeile {b.nr}: `+irrt` nennt {", ".join(fremd)}, das ist keine `+figur`')
    if szene['handgriff'] == 'entlasten':
        bilder = ''.join(p.read_text(encoding='utf-8') for p in sorted((WURZEL / 'lib/handgriffe/bild').glob('fundstuecke*.dart')))
        la, ge = szene.get('lasten', ()), szene.get('gegen', ())
        if not szene.get('name') or not 1 <= len(la) <= 6 or len(ge) > 8:
            raise Fehler(f'Zeile {b.nr}: `entlasten` braucht `$ name`, ein bis sechs `+last` und höchstens acht `+dagegen`')
        if sorted(x['id'] for x in la) != sorted(x['gegen'] for x in ge if 'gegen' in x):
            raise Fehler(f'Zeile {b.nr}: Zu jeder `+last` gehört genau ein `+dagegen` mit derselben Kennung, alles andere bekommt `nett=ja`')
        if fehlt := [x['was'] for x in (*la, *ge) if f"'{x['was']}': Fundstueck(" not in bilder]:
            raise Fehler(f'Zeile {b.nr}: Kein Bild für {", ".join(fehlt)} (`lib/handgriffe/bild/fundstuecke*.dart`)')
    if szene['handgriff'] == 'tastenplan':
        zimmer, hoert, geht = szene.get('raeume', ()), [x for x in str(szene.get('hoert', '')).split(',') if x], [x['raum'] for x in szene.get('runde', ())]
        kennt = [x['id'] for x in zimmer]
        if len(set(kennt)) != len(kennt) or not {*hoert, *geht} <= set(kennt):
            raise Fehler(f'Zeile {b.nr}: `$ hoert` und `+besuch` nennen nur Zimmer, die es als `+raum` gibt, jedes `+raum` genau einmal')
        for seite in ('berg', 'tal'):
            breit = [x['b'] for x in zimmer if x['seite'] == seite]
            if not 1 <= len(breit) <= 5 or min(breit) / sum(breit) < 0.14:
                raise Fehler(f'Zeile {b.nr}: `tastenplan` braucht auf der Seite {seite} ein bis fünf `+raum`, keines schmaler als ein Siebtel des Hauses')
        if len(set(hoert)) != len(hoert) or not hoert and not geht:
            raise Fehler(f'Zeile {b.nr}: `$ hoert: "a,b"` nennt jedes Zimmer höchstens einmal, und ganz ohne `hoert` und `+besuch` gibt es nichts zu tun')
    if szene['handgriff'] == 'radiobau':
        bilder = ''.join(p.read_text(encoding='utf-8') for p in sorted((WURZEL / 'lib/handgriffe/bild').glob('fundstuecke*.dart')))
        tl, fl, vier = szene.get('teile', ()), szene.get('flecken', ()), ['antenne', 'detektor', 'lautsprecher', 'strom']
        if sorted(x['platz'] for x in tl if 'platz' in x) != vier or not 4 <= len(tl) <= 8:
            raise Fehler(f'Zeile {b.nr}: `radiobau` braucht für {", ".join(vier)} je ein `+teil platz=…` und höchstens vier Dinge ohne `platz`')
        if fehlt := [x.get('was') for x in tl if f"'{x.get('was')}': Fundstueck(" not in bilder]:
            raise Fehler(f'Zeile {b.nr}: Kein Bild für {", ".join(map(str, fehlt))} (`lib/handgriffe/bild/fundstuecke*.dart`)')
        if sum(bool(x.get('richtig')) for x in fl) != 1 or len(fl) > 5:
            raise Fehler(f'Zeile {b.nr}: Auf dem Kristall ist genau ein `+fleck richtig=ja`, mit den falschen höchstens fünf')
        if sorted(szene.get('plaetze', ','.join(vier)).split(',')) != vier:
            raise Fehler(f'Zeile {b.nr}: `$ plaetze` nennt jeden Platz einmal: oben links, oben rechts, unten links, unten rechts')
    if szene['handgriff'] == 'kopfhoerer':
        dart = (WURZEL / 'lib/handgriffe/kopfhoerer_spiel.dart').read_text(encoding='utf-8')
        kennt, r = set(re.findall(r"^  (\w+)\('\w*', [\d.]+, ", dart, re.M)), szene.get('regler', ())
        w = [x.get('ort') for x in (*r, *szene.get('leer', ()))]
        if not (2 <= len(r) <= 6 and len(w) <= 8) or len(set(w)) < len(w) or set(w) - kennt or len({x.get('nr') for x in r}) < len(r):
            raise Fehler(f'Zeile {b.nr}: `kopfhoerer` braucht zwei bis sechs `+regler nr=… ort=…`, mit `+leer` höchstens acht verschiedene Orte aus {", ".join(sorted(kennt))}')
        if set(szene.get('bilder', ','.join(w)).split(',')) != set(w):
            raise Fehler(f'Zeile {b.nr}: `$ bilder` nennt jeden Ort einmal')
    if szene['handgriff'] == 'hausstrom':
        dart = (WURZEL / 'lib/handgriffe/hausstrom_spiel.dart').read_text(encoding='utf-8')
        kennt, w = set(re.findall(r"^  (\w+)\('\w*'\)[,;]", dart, re.M)), [x['geraet'] for x in szene.get('leitungen', ())]
        if not 2 <= len(w) <= 6 or len(set(w)) < len(w) or set(w) - kennt:
            raise Fehler(f'Zeile {b.nr}: `hausstrom` braucht zwei bis sechs verschiedene `+leitung geraet=…` aus {", ".join(sorted(kennt))}')
        if set(szene.get('haus', ','.join(w)).split(',')) != set(w) or szene.get('zuletzt', w[0]) not in w or ('zuletzt' in szene) != ('frage' in szene):
            raise Fehler(f'Zeile {b.nr}: `$ haus` nennt jedes Gerät einmal, `$ zuletzt` eines davon, und dazu gehört `+frage`')
    if szene['handgriff'] == 'zeichensprache':
        dart = (WURZEL / 'lib/handgriffe/zeichensprache_spiel.dart').read_text(encoding='utf-8')
        kennt, w = set(re.findall(r"^  '(\w+)': \(form:", dart, re.M)), [x['id'] for x in szene.get('zeichen', ())]
        if not 1 <= len(w) <= 7 or len(set(w)) < len(w) or set(w) - kennt or set(szene.get('satz', w[0] if w else '').split(',')) - set(w):
            raise Fehler(f'Zeile {b.nr}: `zeichensprache` braucht ein bis sieben verschiedene `+zeichen art=…` aus {", ".join(sorted(kennt))}, und in `$ satz` stehen nur die')
    if szene['handgriff'] == 'querschnitt':
        w = [x for x in szene.get('plaetze', ()) if x.get('wer')]
        if not 3 <= len(w) <= len(szene['plaetze']) <= 8 or len({x['raum'] for x in szene['plaetze']}) != len(szene['plaetze']) or len(szene.get('schilder', w)) != len(w):
            raise Fehler(f'Zeile {b.nr}: `querschnitt` braucht drei bis acht `+platz`, jeder in einem anderen Raum, und so viele `+schilder` wie Leute, wenn es welche gibt')
        if szene.get('dunkel') and not all(x.get('klang') for x in w):
            raise Fehler(f'Zeile {b.nr}: im Dunkeln braucht jedes `+platz` mit `wer` ein `klang=`')
    if szene['handgriff'] == 'nachtragen' and (not 3 <= len(szene.get('saetze', ())) <= 6 or len(szene['saetze']) + len(szene.get('uebrig', ())) > 8 or len({x['rest'] for x in szene['saetze']}) != len(szene['saetze'])):
        raise Fehler(f'Zeile {b.nr}: `nachtragen` braucht drei bis sechs `+satz`, jeder geht anders weiter, und zusammen mit `+uebrig` höchstens acht Fundstücke')
    if szene['handgriff'] == 'haelften' and not 3 <= len(szene.get('paare', ())) <= 6:
        raise Fehler(f'Zeile {b.nr}: drei bis sechs `+paar`')
    if szene['handgriff'] == 'zweimonde':
        w = szene.get('sichtungen', [])
        if len(w) < 4 or any(x.get('ort') not in ('fundus', 'foyer', 'garderobe', 'saal', 'buehne', 'heizung', 'unten', 'strasse') or x.get('bauch') not in ('links', 'rechts') for x in w) or len({x['ort'] for x in w}) != len(w):
            raise Fehler(f'Zeile {b.nr}: mindestens vier `+sichtung`, jede an einem anderen Ort, mit `bauch=links` oder `bauch=rechts`')
        if [x['um'] for x in w] != sorted(x['um'] for x in w) or w[-1]['um'] != w[-2]['um'] or w[-1]['bauch'] == w[-2]['bauch'] or sum(x['bauch'] == w[-1]['bauch'] for x in w[:-1]) != 1:
            raise Fehler(f'Zeile {b.nr}: Die letzten beiden Sichtungen sind zur selben Zeit und verschieden herum, und genau eine frühere war auch schon der andere')
    if szene['handgriff'] == 'krapfen':
        ids = [x['id'] for x in szene.get('krapfen', [])]
        if not 3 <= len(ids) == len(set(ids)) <= 7 or not set(ids) <= {'zucker', 'glasur', 'streusel', 'ohne', 'kirsche', 'schoko', 'kokos'} or [x['id'] for x in szene['krapfen'] if 'text' not in x] != [szene.get('senf')]:
            raise Fehler(f'Zeile {b.nr}: drei bis sieben verschiedene `+krapfen`, und nur der aus `$ senf` hat keinen Text: {ids}')
    if szene['handgriff'] == 'steckdosen':
        g = szene.get('geraete', [])
        fest, frei = sum(x['watt'] for x in g if x.get('fest')), [x for x in g if not x.get('fest')]
        paare = [(a['id'], b['id']) for i, a in enumerate(frei) for b in frei[i + 1:] if fest + a['watt'] + b['watt'] > szene['grenze']]
        allein = [x['id'] for x in frei if fest + x['watt'] > szene['grenze']]
        if not {x['id'] for x in g} <= {'teekocher', 'kaffee', 'handy', 'verstaerker', 'kette'} or not 3 <= len(frei) <= 4 or len(g) - len(frei) != 1 or len(paare) != 1 or allein:
            raise Fehler(f'Zeile {b.nr}: die Leiste braucht ein festes Gerät und drei oder vier freie, und genau zwei davon dürfen zusammen zu viel sein: {paare} {allein}')
    if szene['handgriff'] == 'leitung':
        if len(szene.get('abdruecke', [])) != 4 or {x['id'] for x in szene.get('rohre', [])} != {'wasser', 'kuehlraum', 'kontor', 'probiersaal'}:
            raise Fehler(f'Zeile {b.nr}: die Leitung braucht viermal `+abdruck` und `+rohr` für wasser, kuehlraum, kontor und probiersaal')
    if szene['handgriff'] == 'milchglas':
        ids = [s['id'] for s in szene.get('schatten', [])] + [szene.get('bleibt')]
        if not 4 <= len(set(ids)) == len(ids) <= 8 or None in ids:
            raise Fehler(f'Zeile {b.nr}: das Milchglas braucht drei bis sieben verschiedene `+schatten` und `$ bleibt`: {ids}')
        if not 2 <= len(szene.get('worte', [])) <= 3 or sum('gut' in w for w in szene['worte']) != 1 or not szene.get('damals'):
            raise Fehler(f'Zeile {b.nr}: das Milchglas braucht `+damals` und zwei oder drei `+wort`, genau eins davon mit gut=ja')
    if szene['handgriff'] == 'befragen':
        # Womit die Person zu erzählen anfängt.
        szene['satz'] = szene.pop('ende')
    if szene['handgriff'] == 'knoten' and (len(szene.get('spruch', [])) != 3 or {f['id'] for f in szene.get('fehler', [])} != {'teich', 'baeume', 'selbst'}):
        raise Fehler(f'Zeile {b.nr}: der Knoten braucht `+spruch` mit drei Zeilen und `+fehler` für teich, baeume und selbst')
    if szene['handgriff'] == 'rohrpost':
        wege = rohrpost(szene)
        if len(wege) != 1:
            raise Fehler(f'Zeile {b.nr}: die Rohrpost hat {len(wege)} Lösungen: {wege}')
    if 'antworten' in szene and sum(x.get('richtig', False) for x in szene['antworten']) != 1:
        raise Fehler(f'Zeile {b.nr}: genau eine `+antwort` braucht richtig=ja')
    if 'plaetze' in szene and 'momente' in szene:
        plaetze = {p['id'] for p in szene['plaetze']} | {'-'}
        for m in szene['momente']:
            for wer, wo in m['loesung'].items():
                if wer not in szene['figuren'] or not set([wo] if isinstance(wo, str) else wo) <= plaetze:
                    raise Fehler(f'Zeile {b.nr}: {m["zeit"]} „{wer}={wo}“ kennt die Szene nicht')
    for s in szene.get('stellen', []):
        if s['worte'] not in szene['text'] or d.en[s['worte']] not in d.en[szene['text']]:
            raise Fehler(f'Zeile {b.nr}: „{s["worte"]}“ steht nicht wörtlich im Text')
    return szene, funde


def raetsel(d, b, id_):
    """Ein Rätsel aus seinem Block; auch die Zustellungen (tool/geschichte/bauen.py) nehmen es."""
    art = b.werte['art']
    if art not in RAETSEL:
        raise Fehler(f'Zeile {b.nr}: unbekanntes Rätsel „{art}“')
    r = b.nimm({'id': b.id, 'art': art, 'titel': titel(b), 'text': b.zeilen(), 'hilfen': b.worte_text('?'), 'geloest': b.zeilen('!')}, 'gibt')
    for z, wer, t in b.texte:
        if z == '$':
            r[wer] = json.loads(t)
    if art == 'handgriff':
        r['szene'], r['funde'] = handgriff(d, b, {f: r.pop(f) for f in [w for z, w, _ in b.texte if z == '$']}, id_)
        r['text'] = []
        return r
    if art == 'schleichen':
        # Ein Gang für lib/game/schleich_plan.dart: `$`-Werte, `+saetze`, dazu was geschieht, wenn es misslingt.
        r['gang'] = {f: r.pop(f) for f in [w for z, w, _ in b.texte if z == '$']}
        r['art'] = art
        for t in b.kinder:
            if t.typ == 'saetze':
                r['gang']['saetze'] = [x for x in t.zeilen() if isinstance(x, dict)]
            elif t.typ in ('entdeckt', 'verloren'):
                r[t.typ] = t.zeilen()
            else:
                raise Fehler(f'Zeile {t.nr}: unbekannt „+{t.typ}“')
        if 'entdeckt' not in r or (r['gang']['art'] == 'folgen') != ('verloren' in r):
            raise Fehler(f'Zeile {b.nr}: was geschieht, wenn man entdeckt wird (und beim Folgen: die Spur verliert)?')
        return r
    for t in b.kinder:
        r[t.typ] = t.worte_text('') if t.typ != 'klartext' else t.worte_text('')[0]
    if art == 'auswahl':
        # Im Text zählt man ab eins. Mit einer Null davor war ein Rätsel im Siegel einmal gar nicht zu lösen
        if not all(1 <= n <= len(r['optionen']) for n in r['loesung']):
            raise Fehler(f'Zeile {b.nr}: `$ loesung:` zählt die Antworten ab 1, es gibt {len(r["optionen"])}')
        r['loesung'] = [n - 1 for n in r['loesung']]
    if art == 'schloss' and not (r['loesung'] and set(r['loesung']) <= set(r.get('zeichen', '0123456789'))):
        raise Fehler(f'Zeile {b.nr}: „{r["loesung"]}“ lässt sich an diesem Schloss nicht einstellen')
    if art in ('zuordnen', 'gitter') and len(r['links']) != len(r['rechts']):
        raise Fehler(f'Zeile {b.nr}: links und rechts sind verschieden lang')
    return r


def lies(d, id_):
    k = d.eins('kapitel')
    akte, nr = id_.rsplit('_', 1)
    aus = {'format': 'ermittlung/1', 'id': id_, 'akte': k.werte.get('akte', akte), 'nr': int(nr), 'titel': titel(k),
           'untertitel': k.worte_text('*')[0], 'minuten': int(k.werte['minuten']), 'start': platz(k.werte['start'])}
    if 'zeit' in k.werte:
        aus['zeit'] = k.werte['zeit']
    if 'trocken' in k.worte:
        aus['wetter'] = False
    k.nimm(aus, 'braucht', 'nimmt', 'ende', 'tot')
    if 'verborgen' in k.werte:
        # `verborgen=barkasse:ereignis:zurueck`: Der Raum fehlt auf der Karte, bis das gilt. Mehrere: `garten,steg:ereignis:da;boot:ereignis:los`.
        aus['verborgen'] = {}
        for teil in k.werte['verborgen'].split(';'):
            raeume, wenn = teil.split(':', 1)
            aus['verborgen'] |= {raum: liste(wenn) for raum in liste(raeume)}
    for teil in ('vorspann', 'abspann'):
        if b := d.eins(teil):
            aus[teil] = b.zeilen()
    aus['neue'] = [{'id': b.id, 'name': titel(b), 'titel': b.worte_text('*')[0], 'look': {x: y.replace('_', ' ') for x, y in b.werte.items()}} for b in d.alle('neu')]
    aus['personen'] = {}
    for b in d.alle('personen'):
        aus['personen'] |= {n: platz(o) for n, o in b.werte.items()}
    aus['fakten'] = []
    for b in d.alle('fakt'):
        f = {'id': b.id, 'titel': titel(b), 'text': ' '.join(b.worte_text(''))}
        # Der Text eines Fakts ist ein Absatz: Zeilen werden verbunden, auch auf Englisch.
        if len(b.worte_text('')) > 1:
            d.en[f['text']] = ' '.join(d.en[t] for t in b.worte_text(''))
        for w in b.worte[1:]:
            if w in ('bleibt', 'amRand'):
                f[w] = True
            elif w in ('ding', 'aussage', 'schrift', 'gedanke'):
                f['art'] = w
            else:
                raise Fehler(f'Zeile {b.nr}: unbekannt „{w}“')
        if z := b.worte_text('-'):
            f['zeilen'] = z
        for p in b.kinder:
            f['pruefung'] = p.nimm({'frage': titel(p), 'loesung': [int(x) - 1 for x in liste(p.werte['zeilen'])], 'text': ' '.join(p.worte_text(''))}, 'gibt', 'wenn')
        aus['fakten'].append(f)
    aus['stellen'] = []
    for b in d.alle('stelle'):
        s = b.nimm({'id': b.id, 'ort': platz(b.werte.get('ort', b.id)), 'titel': titel(b), 'text': b.zeilen()}, 'gibt', 'wenn')
        s['handgriffe'] = []
        for g in b.kinder:
            h = g.nimm({'id': g.id, 'text': titel(g), 'zeilen': g.zeilen()}, 'gibt', 'wenn')
            for n in ('braucht', 'raetsel'):
                if n in g.werte:
                    h[n] = g.werte[n]
            if f := g.worte_text('!'):
                h['fehlt'] = f[0]
            s['handgriffe'].append(h)
        aus['stellen'].append(s)
    aus['gespraeche'] = []
    for b in d.alle('gespraech'):
        g = b.nimm({'person': b.id, 'gruss': b.zeilen(), 'themen': [], 'reaktionen': [], 'nichts': []}, 'wenn')
        if frueher := sum(x['person'] == b.id for x in aus['gespraeche']):
            g['id'] = f'{b.id}#{frueher + 1}'
        for t in b.kinder:
            if t.typ == 'thema':
                g['themen'].append(t.nimm({'id': f'{b.id}_{t.id}', 'frage': titel(t), 'zeilen': t.zeilen()}, 'gibt', 'wenn'))
            elif t.typ == 'zeige':
                g['reaktionen'].append(t.nimm({'fakt': liste(t.id), 'zeilen': t.zeilen()}, 'gibt', 'wenn'))
            elif t.typ == 'nichts':
                g['nichts'] += t.zeilen()
            else:
                raise Fehler(f'Zeile {t.nr}: unbekannt „+{t.typ}“')
        aus['gespraeche'].append(g)
    aus['verhoere'] = []
    for b in d.alle('verhoer'):
        v = b.nimm({'id': b.id, 'person': b.werte['person'], 'titel': titel(b), 'geduld': int(b.werte.get('geduld', 5)), 'runden': []}, 'wenn', 'gibt')
        ende = []
        for r in b.kinder:
            if r.typ == 'runde':
                # Was am Ende einer Runde gesagt wird, leitet die nächste ein.
                v['runden'].append({'auftakt': ende + r.zeilen(), 'hilfe': zusammen(d, r.worte_text('?')), 'behauptungen': [
                    s.nimm({'text': titel(s), 'mehr': s.folge('>'), 'bruch': s.folge('!')}, 'gibt', 'bricht') for s in r.kinder]})
                ende = []
            elif r.typ == 'falsch':
                v['falsch'] = v.get('falsch', []) + [z for z in r.zeilen() if z not in v.get('falsch', [])]
            elif r.typ == 'abbruch':
                v['abbruch'] = r.zeilen()
            elif r.typ == 'ende':
                ende = v['ende'] = r.zeilen()
            else:
                raise Fehler(f'Zeile {r.nr}: unbekannt „+{r.typ}“')
        aus['verhoere'].append(v)
    aus['raetsel'] = []
    for b in d.alle('raetsel'):
        aus['raetsel'].append(raetsel(d, b, id_))
    for b in d.alle('schluss'):
        # Im Notizbuch lässt sich erst ab zwei Karten etwas verbinden.
        if len(set(liste(b.id))) < 2:
            raise Fehler(f'Zeile {b.nr}: @schluss braucht mindestens zwei Fakten')
    aus['schluesse'] = [b.nimm({'aus': liste(b.id), 'zeilen': b.zeilen()}, 'gibt') for b in d.alle('schluss')]
    aus['ziele'] = [b.nimm({'id': b.id, 'text': titel(b), 'hilfen': b.worte_text('?')}, 'wenn', 'fertig') for b in d.alle('ziel')]
    aus['dinge'] = []
    for b in d.alle('ding'):
        x = b.nimm({'id': b.id, 'zeilen': b.zeilen(), 'fehlt': b.zeilen('!')}, 'zu', 'gibt')
        for w in b.worte[1:]:
            if w not in ('offen', 'aus'):
                raise Fehler(f'Zeile {b.nr}: unbekannt „{w}“')
            x['stand'] = w
        aus['dinge'].append({n: v for n, v in x.items() if v != []})
    aus['ereignisse'] = []
    for b in d.alle('ereignis'):
        e = b.nimm({'id': b.id, 'zeilen': b.zeilen()}, 'wenn', 'gibt')
        if t := b.worte_text('#'):
            e['titel'] = t[0]
        if 'zeit' in b.werte:
            e['zeit'] = b.werte['zeit']
        if 'wetter' in b.werte:
            if b.werte['wetter'] not in ('an', 'aus'):
                raise Fehler(f'Zeile {b.nr}: wetter=an oder wetter=aus')
            e['wetter'] = b.werte['wetter'] == 'an'
        if 'zu' in b.werte:
            e['zu'] = platz(b.werte['zu'])
        if 'ab' in b.werte:
            n = int(b.werte['ab'])
            if 'zu' not in b.werte or not 2 <= n <= len(e['zeilen']):
                raise Fehler(f'Zeile {b.nr}: ab= ist die Zeile, mit der man nach zu= geht (2 bis {len(e["zeilen"])})')
            e['ab'] = n - 1
        for t in b.kinder:
            if t.typ == 'personen':
                e['personen'] = e.get('personen', {}) | {n: platz(o) for n, o in t.werte.items()}
            elif t.typ == 'wahl':
                e['wahl'] = {'frage': titel(t), 'optionen': [o.nimm({'id': o.id, 'text': titel(o), 'zeilen': o.zeilen()}, 'gibt') for o in t.kinder]}
            else:
                raise Fehler(f'Zeile {t.nr}: unbekannt „+{t.typ}“')
        aus['ereignisse'].append(e)
    if b := d.eins('bericht'):
        r = b.nimm({'titel': titel(b), 'saetze': b.worte_text(''), 'hilfen': b.worte_text('?'), 'luecken': {}, 'listen': {}}, 'wenn', 'gibt')
        for l in b.kinder:
            # Wörter der Liste: „- Wort“ (gleich da) oder „+wort wenn=…“; das richtige je Lücke steht im Kopf.
            worte = [{'text': t} for t in l.worte_text('-')]
            for w in l.kinder:
                worte.append(w.nimm({'text': w.worte_text('')[0]}, 'wenn'))
            r['listen'][l.id] = worte
            for luecke, n in l.werte.items():
                r['luecken'][luecke] = {'liste': l.id, 'wort': int(n) - 1}
        aus['bericht'] = r
    return {k: v for k, v in aus.items() if v not in ([], {}, None)}


# --- Prüfen ---------------------------------------------------------------------


def gilt(wenn, da):
    return all(any((t[1:] not in da) if t[0] == '!' else (t in da) for t in w.split('|')) for w in wenn or [])


def bedingungen(o):
    """Alle Merkmale, nach denen ein Kapitel fragt."""
    if isinstance(o, dict):
        for a, b in o.items():
            if a in ('wenn', 'fertig', 'ende', 'zu') and isinstance(b, list) and all(isinstance(x, str) for x in b):
                for w in b:
                    yield from (t.lstrip('!') for t in w.split('|'))
            elif a == 'braucht' and isinstance(b, str):
                yield b
            else:
                yield from bedingungen(b)
    elif isinstance(o, list):
        for x in o:
            yield from bedingungen(x)


def pruefe(k, orte, raeume, dinge, figuren, bleibende, ausfuehrlich):
    """Spielt das Kapitel in Gedanken durch: Ist alles erreichbar, geht es zu Ende?"""
    f = []
    fakten = {x['id']: x for x in k.get('fakten', [])}
    raetsel = {r['id']: r for r in k.get('raetsel', [])}
    neue = {n['id'] for n in k.get('neue', [])}
    for ort in [k['start']] + [s['ort'] for s in k.get('stellen', [])] + list(k.get('personen', {}).values()) + [o for e in k.get('ereignisse', []) for o in list(e.get('personen', {}).values()) + [e.get('zu')]]:
        if isinstance(ort, str) and ort not in orte:
            f.append(f'Ort „{ort}“ gibt es nicht')
        elif isinstance(ort, list) and not any(a['x'] <= ort[0] < a['x'] + a['b'] and a['y'] <= ort[1] < a['y'] + a['l'] for a in raeume):
            f.append(f'Platz {ort[0]}/{ort[1]} liegt in keinem Raum')
    for x in k.get('dinge', []):
        if x['id'] not in dinge:
            f.append(f'Ding „{x["id"]}“ gibt es nicht')
        if x.get('zu') and not x.get('fehlt'):
            f.append(f'Ding „{x["id"]}“ ist verschlossen, sagt aber nichts dazu („! “)')
    leute = set(k.get('personen', {})) | {p for e in k.get('ereignisse', []) for p in e.get('personen', {})}
    for p in leute | {g['person'] for g in k.get('gespraeche', [])} | {v['person'] for v in k.get('verhoere', [])}:
        if p not in figuren and p not in neue:
            f.append(f'Person „{p}“ gibt es nicht')
    for name in ('braucht', 'nimmt'):
        for b in k.get(name, []):
            if b not in bleibende:
                f.append(f'„{b}“ bringt kein früheres Kapitel mit')

    def durchgang(da):
        getan = set()
        plaetze = dict(k.get('personen', {}))
        geaendert = True

        def gib(merkmal, x):
            nonlocal geaendert
            for m in [merkmal] + list(x.get('gibt', [])):
                if m not in da:
                    da.add(m)
            if merkmal not in getan:
                getan.add(merkmal)
                geaendert = True

        jeder_wert = set()

        def sammle(o):
            if isinstance(o, dict):
                for a, b in o.items():
                    if a == 'gibt':
                        jeder_wert.update(b)
                    else:
                        sammle(b)
            elif isinstance(o, list):
                for x in o:
                    sammle(x)
        sammle(k)
        while geaendert:
            geaendert = False
            for s in k.get('stellen', []):
                if f'stelle:{s["id"]}' not in getan and gilt(s.get('wenn'), da):
                    gib(f'stelle:{s["id"]}', s)
                if f'stelle:{s["id"]}' in getan:
                    for h in s.get('handgriffe', []):
                        m = f'griff:{s["id"]}.{h["id"]}'
                        if m not in getan and gilt(h.get('wenn'), da) and ('braucht' not in h or h['braucht'] in da):
                            if r := h.get('raetsel'):
                                if raetsel[r]['art'] == 'schleichen':
                                    gib(f'entdeckt:{r}', {})
                                gib(f'raetsel:{r}', {'gibt': [*raetsel[r].get('gibt', []), *(x for l in raetsel[r].get('funde', {}).values() for x in l)]})
                            gib(m, h)
            for x in k.get('dinge', []):
                if f'ding:{x["id"]}' not in getan and gilt(x.get('zu'), da):
                    gib(f'ding:{x["id"]}', x)
            for g in k.get('gespraeche', []):
                # Bei mehreren Gesprächen mit derselben Person gilt das letzte passende.
                if plaetze.get(g['person']) is None or [x for x in k['gespraeche'] if x['person'] == g['person'] and gilt(x.get('wenn'), da)][-1:] != [g]:
                    continue
                wer = g.get('id', g['person'])
                if f'gruss:{wer}' not in getan:
                    gib(f'gruss:{wer}', {})
                for t in g['themen']:
                    if f'thema:{t["id"]}' not in getan and gilt(t.get('wenn'), da):
                        gib(f'thema:{t["id"]}', t)
                for i, r in enumerate(g['reaktionen']):
                    m = f'reaktion:{wer}.{i}'
                    if m not in getan and gilt(r.get('wenn'), da) and any(x in da for x in r['fakt']):
                        gib(m, r)
            for v in k.get('verhoere', []):
                if f'verhoer:{v["id"]}' in getan or not gilt(v.get('wenn'), da) or plaetze.get(v['person']) is None:
                    continue
                for i, r in enumerate(v['runden']):
                    gebrochen = False
                    for j, s in enumerate(r['behauptungen']):
                        gib(f'satz:{v["id"]}.{i}.{j}', s)
                        gebrochen |= any(x in da for x in s.get('bricht', []))
                    if not gebrochen:
                        break
                else:
                    gib(f'verhoer:{v["id"]}', v)
            for x in list(fakten.values()):
                if (p := x.get('pruefung')) and x['id'] in da and f'geprueft:{x["id"]}' not in getan and gilt(p.get('wenn'), da):
                    gib(f'geprueft:{x["id"]}', p)
            for s in k.get('schluesse', []):
                m = 'schluss:' + '+'.join(sorted(s['aus']))
                if m not in getan and all(x in da for x in s['aus']):
                    gib(m, s)
            for e in k.get('ereignisse', []):
                if f'ereignis:{e["id"]}' not in getan and gilt(e.get('wenn'), da):
                    gib(f'ereignis:{e["id"]}', e)
                    plaetze.update(e.get('personen', {}))
                    for o in e.get('wahl', {}).get('optionen', []):
                        gib(f'wahl:{e["id"]}={o["id"]}', o)
            b = k.get('bericht')
            if b and 'bericht' not in getan and gilt(b.get('wenn'), da):
                offen = [l for l, x in b['luecken'].items() if not gilt(b['listen'][x['liste']][x['wort']].get('wenn'), da)]
                if not offen:
                    gib('bericht', b)
        return da, getan, jeder_wert

    # Was frühere Kapitel über alle Akten hinweg gemerkt haben (g_…), kann gelten oder auch nicht: beides durchspielen.
    frueher = {t for t in bedingungen(k) if t.startswith('g_')}
    da, getan, jeder_wert = durchgang(set(k.get('braucht', [])))
    da2, getan2, _ = durchgang(set(k.get('braucht', [])) | set(k.get('nimmt', [])) | frueher)
    if not gilt(k.get('ende', ['bericht']), da) or not gilt(k.get('ende', ['bericht']), da2):
        f.append('Das Kapitel geht nicht zu Ende')
    for x in fakten:
        if x not in da and 'amRand' not in fakten[x] and x in da2:
            f.append(f'Fakt „{x}“ gibt es nur mit einem Fund aus einem früheren Kapitel, er muss amRand sein')
    da |= da2
    getan |= getan2
    for x in fakten:
        if x not in da:
            f.append(f'Fakt „{x}“ ist nicht zu finden')
    for a, praefix in (('stellen', 'stelle'), ('verhoere', 'verhoer'), ('raetsel', 'raetsel'), ('ereignisse', 'ereignis'), ('dinge', 'ding')):
        for x in k.get(a, []):
            if f'{praefix}:{x["id"]}' not in getan:
                f.append(f'{praefix} „{x["id"]}“ kommt nie dran')
    doppelt = [t['id'] for g in k.get('gespraeche', []) for t in g['themen']]
    f += [f'Thema „{x}“ gibt es zweimal' for x in sorted(set(doppelt)) if doppelt.count(x) > 1]
    for g in k.get('gespraeche', []):
        for t in g['themen']:
            # Wer es vorher versäumt hat, kann es hier nachholen: `wenn=!f_x gibt=f_x`.
            nachgeholt = any(f'!{x}' in t.get('wenn', []) for x in t.get('gibt', []))
            if not nachgeholt and f'thema:{t["id"]}' not in getan:
                f.append(f'Thema „{t["id"]}“ kommt nie dran')
    for z in k.get('ziele', []):
        if not gilt(z.get('fertig'), da):
            f.append(f'Ziel „{z["id"]}“ ist nicht zu erreichen')
        if not z.get('hilfen'):
            f.append(f'Ziel „{z["id"]}“ hat keine Hilfe')
    for s in k.get('schluesse', []):
        for x in s['aus']:
            if x not in fakten and x not in bleibende:
                f.append(f'Schluss aus unbekanntem Fakt „{x}“')
    for g in k.get('gespraeche', []):
        for r in g['reaktionen']:
            for x in r['fakt']:
                if x not in fakten and x not in bleibende:
                    f.append(f'{g["person"]} reagiert auf unbekannten Fakt „{x}“')
    for b in [x for v in k.get('verhoere', []) for r in v['runden'] for s in r['behauptungen'] for x in s.get('bricht', [])]:
        if b not in fakten and b not in bleibende:
            f.append(f'Verhör bricht an unbekanntem Fakt „{b}“')
    # Merkmale in Bedingungen, die niemand setzt, sind Tippfehler.
    for t in sorted(set(bedingungen(k))):
        if t not in da and t not in bleibende and not t.startswith('g_'):
            f.append(f'Bedingung „{t}“ setzt niemand')
    return f


def texte(o, k=''):
    """Alle lesbaren Texte eines Kapitels."""
    if isinstance(o, str):
        yield o
    elif isinstance(o, list):
        for x in o:
            yield from texte(x, k)
    elif isinstance(o, dict):
        for a, b in o.items():
            yield from texte(b, a)


def verloren(d, k):
    """Zeilen aus dem Drehbuch, die nirgends im Kapitel ankommen: meist ein Zeichen am falschen Teil."""
    da = ' '.join(' '.join(texte(k)).split())
    abbruch = {t for v in d.alle('verhoer') for r in v.kinder if r.typ == 'abbruch' for _, _, t in r.texte}
    return [t for t in d.en if t and ' '.join(t.split()) not in da and t not in abbruch]


def minuten(k, en):
    """Geschätzte Spielzeit: Lesen (170 Wörter je Minute) und Zeit für jeden Handgriff."""
    woerter = sum(len(t.split()) for t in set(texte(k)) if t in en)
    n = len
    tun = (n(k.get('stellen', [])) * 0.5 + sum(n(s.get('handgriffe', [])) for s in k.get('stellen', [])) * 0.15
           + sum(n(v['runden']) for v in k.get('verhoere', [])) * 1.2 + n(k.get('raetsel', [])) * 2.5 + n(k.get('schluesse', [])) * 0.8
           + sum(1 for f in k.get('fakten', []) if 'pruefung' in f) * 1.2 + (3 if 'bericht' in k else 0))
    return woerter, round(woerter / 170 + tun)


# Wer auf der Kachel eines solchen Möbels steht, sitzt darauf (lib/game/scene/sitze.dart).
SITZE = {'chair', 'armchair', 'sofa', 'seat', 'party_bank', 'bar_stool'}


def stellungen(k, r):
    """Steht jemand in einem Möbel oder genau auf einem anderen? Dann sieht man ihn nicht. Geht die Ereignisse in der Folge des Drehbuchs durch."""
    orte = {o['id']: (o['x'], o['y']) for o in r['orte']} | {e['id']: (e['x'] + 0.5, e['y'] + 0.5) for e in r['einrichtung']}
    voll = {(e['x'], e['y']): e['name'] for e in r['einrichtung'] if e.get('blockiert') and e['typ'] not in SITZE | {'rug'}}
    f, lage = [], {}
    for wann, neu in [('Am Anfang', k.get('personen', {}))] + [(f'Nach „{e["id"]}“', e.get('personen', {})) for e in k.get('ereignisse', [])]:
        lage |= {p: tuple(o) if isinstance(o, list) else orte.get(o) for p, o in neu.items()}
        for p in neu:
            if not (o := lage[p]):
                continue
            if m := voll.get((int(o[0]), int(o[1]))):
                f.append(f'{wann} steht „{p}“ in „{m}“ ({o[0]}/{o[1]})')
            f += [f'{wann} stehen „{p}“ und „{q}“ aufeinander ({o[0]}/{o[1]})' for q, a in lage.items() if a and q != p and (q not in neu or q > p) and max(abs(a[0] - o[0]), abs(a[1] - o[1])) < 0.6]
    return f


def schreibe(ziel, text):
    """Mit `--pruefen` bleibt die Datei, wie sie ist, und wird nur gemeldet, wenn sie nicht zum Drehbuch passt."""
    if not PRUEFEN:
        ziel.write_text(text, encoding='utf-8')
    elif not ziel.exists() or ziel.read_text(encoding='utf-8') != text:
        ABWEICHEND.append(ziel.relative_to(WURZEL))


PRUEFEN, ABWEICHEND = '--pruefen' in sys.argv, []


def main():
    nur = '' if PRUEFEN else sys.argv[1] if len(sys.argv) > 1 else None
    folge = json.loads((QUELLEN / 'reihenfolge.json').read_text(encoding='utf-8'))
    da = {f'{p.parent.name}_{p.stem}': p for p in QUELLEN.glob('*/[0-9][0-9].txt')}

    # reihenfolge.json ist die Spielfolge: ganze Akten und dazwischen einzelne Kapitel.
    def rang(i):
        for name in (i, i.rsplit('_', 1)[0]):
            if name in folge:
                return folge.index(name), i
        raise Fehler(f'{i}: Die Akte fehlt in reihenfolge.json')
    kapitel = sorted(da, key=rang)
    # Eine Geschichte, die noch wächst: gebaut und geprüft, aber im Spiel unsichtbar, bis sie hier verschwindet.
    wartet = set(json.loads((QUELLEN / 'wartet.json').read_text(encoding='utf-8')))
    fertig = [k for k in kapitel if k.rsplit('_', 1)[0] not in wartet]
    bleibende, tafeln, uebersicht, schlecht = {}, {}, {}, 0
    gebaut = {}
    summe = 0
    for id_ in kapitel:
        d = Drehbuch(da[id_])
        try:
            k = lies(d, id_)
        except (Fehler, KeyError, IndexError) as e:
            raise Fehler(f'{id_}: {e!r}')
        akte = k['akte']
        # Eigene Orte der großen Geschichte (die Detektei) liegen neben den Akten.
        ort = ZIEL / 'orte' / akte if (ZIEL / 'orte' / akte).is_dir() else WURZEL / 'content/party' / akte
        r = json.loads((ort / 'raeume.json').read_text(encoding='utf-8'))
        dinge = {e['id'] for e in r['einrichtung']} | {t['id'] for t in r['tueren']}
        orte = {o['id'] for o in r['orte']} | dinge
        figuren = json.loads((ort / 'figuren.json').read_text(encoding='utf-8'))
        kennungen = {x['id'] for x in alle_figuren(figuren)}
        f = pruefe(k, orte, [x['rechteck'] for x in r['rooms']], dinge, kennungen, bleibende, id_ == nur)
        f += stellungen(k, r)
        f += [f'Weder ein Raum noch ein Möbel: „{x}“' for x in k.get('verborgen', {}) if x not in {y['id'] for y in r['rooms'] + r['einrichtung']}]
        ids = {x for x in texte(k) if re.fullmatch(r'[a-z0-9_:.=|!]+', x)}
        f += [f'Text „{t}“ sieht aus wie eine Kennung' for t in d.en if t in ids]
        for x in k.get('fakten', []):
            if x.get('bleibt'):
                if x['id'] in bleibende:
                    f.append(f'„{x["id"]}“ gibt es schon in {bleibende[x["id"]]}')
                bleibende[x['id']] = id_
        f += [f'Kommt im Spiel nicht vor: „{t[:60]}“' for t in verloren(d, k)]
        tafel = tafeln.setdefault(id_.rsplit('_', 1)[0], {})
        for t, e in d.en.items():
            if tafel.get(t, e) != e:
                f.append(f'Zwei Übersetzungen in der Akte: „{t[:50]}“')
            tafel[t] = e
        w, m = minuten(k, d.en)
        summe += m
        # Titel und Dauer stehen im Verzeichnis, damit die Startseite nicht jedes Kapitel lesen muss.
        # Die Dauer ist gerechnet, nicht aus dem Drehbuch: Vorn soll keine zu große Zahl stehen.
        uebersicht[id_] = {x: {'de': k[x], 'en': d.en.get(k[x], k[x])} for x in ('titel', 'untertitel')} | {'minuten': max(5, round(m / 5) * 5)}
        if nur in (None, id_):
            print(f'{id_}: {w} Wörter, etwa {m} Minuten' + (f', {len(f)} Fehler' if f else ''))
            for x in f:
                print('   ', x)
        schlecht += len(f)
        ziel = ZIEL / id_.rsplit('_', 1)[0] / f'{id_.rsplit("_", 1)[1]}.json'
        ziel.parent.mkdir(parents=True, exist_ok=True)
        schreibe(ziel, json.dumps(k, ensure_ascii=False, indent=1) + '\n')
        gebaut[id_] = k
    # Steht eine Tafel nicht in felder.json, bleibt das Kapitel auf Englisch stumm deutsch.
    bekannt = json.loads((TAFELN.parent / 'felder.json').read_text(encoding='utf-8'))['tafeln'][TAFELN.name]
    for a in tafeln:
        if f'ermittlung_{a}' not in bekannt:
            schlecht += 1
            print(f'content/sprachen/felder.json: „ermittlung_{a}“ fehlt unter tafeln.{TAFELN.name}')
    for a, t in tafeln.items():
        schreibe(TAFELN / f'ermittlung_{a}.json', json.dumps({'format': 'sprachtafel/1', 'sprache': 'en', 'akte': f'ermittlung_{a}', 'texte': dict(sorted(t.items()))}, ensure_ascii=False, indent=1) + '\n')
    # Das Rätselkabinett zählt und nennt die Rätsel, ohne ein Kapitel zu lesen: Kennung, Art, Titel. Gänge laufen in der
    # Spielwelt und gehören nicht hinein.
    raetsel = {
        k: [[r['id'], r['szene']['handgriff'] if r['art'] == 'handgriff' else r['art'], r['titel'], tafeln[k.rsplit('_', 1)[0]].get(r['titel'], r['titel'])] for r in gebaut[k].get('raetsel', []) if r['art'] != 'schleichen']
        for k in fertig
    }
    schreibe(ZIEL / 'raetsel.json', '{\n' + ',\n'.join(f' {json.dumps(k)}: {json.dumps(v, ensure_ascii=False)}' for k, v in raetsel.items()) + '\n}\n')
    schreibe(ZIEL / 'index.json', json.dumps({'kapitel': fertig, 'uebersicht': {k: uebersicht[k] for k in fertig}, 'bleibende': {f: k for f, k in bleibende.items() if k in fertig}, 'folgen': folgen({k: gebaut[k] for k in fertig}), **({'wartet': {f: k for f, k in bleibende.items() if k not in fertig}} if len(fertig) < len(kapitel) else {}), 'orte': sorted(o.name for o in (ZIEL / 'orte').glob('*') if o.is_dir())}, ensure_ascii=False, indent=1) + '\n')
    print(f'{len(kapitel)} Kapitel, etwa {summe / 60:.1f} Stunden' + (f', davon {len(kapitel) - len(fertig)} noch unsichtbar (wartet.json)' if len(fertig) < len(kapitel) else ''))
    for z in ABWEICHEND:
        print(f'{z} passt nicht zum Drehbuch: dort ändern, dann python3 tool/ermittlung/bauen.py')
    sys.exit(1 if ABWEICHEND or schlecht and not PRUEFEN else 0)


def folgen(kapitel):
    """Merker aus einer Entscheidung → spätere Kapitel, die danach fragen."""
    def fragt(x, unter=None):
        if isinstance(x, dict):
            for k, v in x.items():
                yield from fragt(v, k)
        elif isinstance(x, list):
            for v in x:
                yield from fragt(v, unter)
        elif isinstance(x, str) and unter != 'gibt' and re.fullmatch(r'!?g_[a-z0-9_]+', x):
            yield x.lstrip('!')
    aus, gewaehlt = {}, set()
    for id_, k in kapitel.items():
        for m in sorted(set(fragt(k)) & gewaehlt):
            aus.setdefault(m, []).append(id_)
        gewaehlt |= {m for e in k.get('ereignisse', []) for o in (e.get('wahl') or {}).get('optionen', []) for m in o.get('gibt', []) if m.startswith('g_')}
    return dict(sorted(aus.items()))


def alle_figuren(o):
    if isinstance(o, dict):
        if isinstance(o.get('id'), str) and ('name' in o or 'anzeigename' in o):
            yield o
        for v in o.values():
            yield from alle_figuren(v)
    elif isinstance(o, list):
        for x in o:
            yield from alle_figuren(x)


if __name__ == '__main__':
    try:
        main()
    except Fehler as e:
        sys.exit(f'Fehler: {e}')
