"""Erzählerstimme backen: aus den Erzähltexten der Akten werden Aufnahmen.

    pip install pocket-tts==4.0.1 "tokenizers<0.22" faster-whisper==1.2.1 num2words librosa soundfile
    python stimme.py texte    <repo> <arbeit>      Texte sammeln, in Abschnitte teilen
    python stimme.py sprechen <arbeit> [i/n]       Abschnitte sprechen (n Prozesse teilen sich die Arbeit)
    python stimme.py pruefen  <arbeit> [i/n]       zurückschreiben lassen und mit dem Text vergleichen
    python stimme.py packen   <repo> <arbeit>      zusammensetzen, pegeln, nach assets/klang/stimme (nur Neues, mit --neu alles)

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
import json
import re
import subprocess
import sys
from pathlib import Path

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


# Aussprache: So liest die Stimme Namen, die sie sonst verschluckt.
AUSSPRACHE = {
    'Can': 'Dschan', 'Cans': 'Dschans', 'Zeynep': 'Sejnep', 'Zeyneps': 'Sejneps', 'Rojda': 'Roschda', 'Rojdas': 'Roschdas',
    'Wojtek': 'Woitek', 'Wojteks': 'Woiteks', 'Kaan': 'Kahn', 'Kaans': 'Kahns', 'Tugba': 'Tuhba', 'Tugbas': 'Tuhbas', 'Diyar': 'Dijar', 'Diyars': 'Dijars',
    'Lejla': 'Leila', 'Tomasz': 'Tomasch', 'Zofia': 'Sofia', 'Clique': 'Klicke', 'Track': 'Träck', 'Trenchcoat': 'Trentschkoht', 'Tattoo': 'Tattu',
    # Blue Palm, Florida: Die Namen sind amerikanisch.
    'Viv': 'Wiff', 'Vivs': 'Wiffs', 'Lucky': 'Lacki', 'Luckys': 'Lackis', 'Dale': 'Dejl', 'Key': 'Kie', 'Honey': 'Hanni', 'Cop': 'Kopp', 'Evelyn': 'Ewelin', 'Dales': 'Dejls', 'Gus': 'Gass', 'Marcy': 'Marsi', 'Dottie': 'Dotti',
    'Lucero': 'Lussero', 'Blue': 'Bluh', 'Palm': 'Pahm', 'Houston': 'Juhsten', 'Police': 'Polihs', 'Nashville': 'Näschwill', 'Miami': 'Maiämi',
    'Lounge': 'Laundsch', 'Hotellounge': 'Hotellaundsch', 'Jukebox': 'Dschuhkbox',
    # Ravensmoor, Nachtexpress, Sendeschluss, Das rote Siegel.
    'Crane': 'Krejn', 'Patience': 'Passiangs', 'Aires': 'Eires', 'Ruby': 'Ruhbi', 'Rubys': 'Ruhbis', 'Lindqvist': 'Lindkwist', 'Lindqvists': 'Lindkwists',
    'Szabó': 'Sabo', 'Lafleur': 'Laflör', 'Chicago': 'Schikago', 'Vera': 'Wera', 'Veras': 'Weras', 'Voss': 'Foss', 'Ashcombe': 'Äschkomm', 'Harriet': 'Härriet',
}
# Dasselbe für englische Texte: deutsche und türkische Namen in englischer Lautung.
AUSSPRACHE_EN = {
    'Cem': 'Jem', 'Zeynep': 'Zaynep', 'Rojda': 'Rozhda', 'Lejla': 'Layla', 'Rüdiger': 'Roodiger', 'Brändli': 'Brendly', 'Jutta': 'Yutta', 'Swantje': 'Svantya', 'Wojtek': 'Voytek',
    'Pawel': 'Pavel', 'Tomasz': 'Tomash', 'Harz': 'Harts', 'Merle': 'Merla', 'Szabó': 'Sabbo', 'Olli': 'Olly', 'Glück': 'Glook', 'Doktor': 'Doctor', 'Siegfried': 'Seegfreed', 'Kaan': 'Kahn',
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
    t = re.sub(r'[„“‚‘"]', '', text).replace(' – ', ', ').replace('–', ', ').replace('…', '.').replace(' €', ' Euro')
    if KURZ == 'de':
        t = re.sub(r'\b(\d\d?):(\d\d)\b', lambda m: zahl(int(m[1])) + ' Uhr' + (' ' + zahl(int(m[2])) if int(m[2]) else ''), t)
        t = re.sub(r'\b\d{1,4}\b', lambda m: zahl(int(m[0])), t)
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


def pruefsumme(text):
    """Dieselbe Prüfsumme wie `Aufnahmen.pruefsumme` in lib/klang/aufnahmen.dart."""
    h = 7
    for i in range(0, len(b := text.encode('utf-16-le')), 2):
        h = (h * 31 + b[i] + 256 * b[i + 1]) % 4294967291
    return h


def teile(akte, kennung, text):
    """Ein Text als Folge von (Abschnitt, Stimme, Halbtöne)."""
    erzaehler = (STIMME, 0)
    if kennung == 'kammer.tatmoment':
        return tatmoment(text)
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
        folge = [(t.strip(' ,“”') if i % 2 == 0 else t, figur if i % 2 else erzaehler) for i, t in enumerate(re.split(r'[„“]([^“”]*)[“”]', text))]
    else:
        folge = [(text, erzaehler)]
    return [(s, *wer) for t, wer in folge if re.search(r'\w', t) for s in abschnitte(t if len(folge) == 1 or t[-1] in '.!?…' else t.rstrip(',;:') + '.')]


def kennzahl(s, stimme=None):
    return hashlib.sha1(f'{stimme or STIMME}|{SPRACHE}|{gesprochen(s)}'.encode()).hexdigest()[:16]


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
    modell = TTSModel.load_model(language=SPRACHE)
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


def klangbild(x, halbtoene=None):
    """Ein Abschnitt, beschnitten und auf gleiche Lautheit gebracht: der Erzähler
    ohne [halbtoene], eine Figur mit ihrer eigenen Tonlage."""
    import numpy as np

    laut = np.where(np.abs(x) > 0.012 * np.abs(x).max())[0]
    x = x[max(0, laut[0] - 480):laut[-1] + 1900].copy()
    x[:240] *= np.linspace(0, 1, 240)
    x[-1200:] *= np.linspace(1, 0, 1200)
    # Alle Stimmen gleich laut, gemessen nur dort, wo gesprochen wird.
    huelle = np.sqrt(np.mean(x[:len(x) // 600 * 600].reshape(-1, 600) ** 2, 1))
    x *= 0.1 / np.sqrt(np.mean(huelle[huelle > 0.1 * huelle.max()] ** 2))
    if halbtoene is None:
        # Trittschall weg, etwas Wärme und Klarheit.
        kette = 'highpass=f=65,equalizer=f=160:t=q:w=1:g=1.5,equalizer=f=3200:t=q:w=1:g=1.5'
    else:
        # Die Figur sitzt mit im Raum: eigene Tonlage, etwas Abstand, weniger Wärme als der Erzähler.
        kette = 'highpass=f=90,equalizer=f=2800:t=q:w=1:g=1.5,aecho=0.9:0.6:13|23|37:0.10|0.07|0.05'
        if halbtoene:
            kette = f'rubberband=pitch={2 ** (halbtoene / 12):.4f}:formant=shifted,' + kette
    roh = ['-f', 'f32le', '-ar', str(RATE), '-ac', '1']
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', *roh, '-i', '-', '-af', kette, *roh, '-'], input=x.astype('f4').tobytes(), capture_output=True, check=True).stdout, 'f4')


# Sanft verdichtet, gleiche Lautheit für alle Stimmen.
FEIN = 'acompressor=threshold=-22dB:ratio=2.5:attack=8:release=160:makeup=2,loudnorm=I=-18:TP=-2:LRA=9'


def aufnahme(arbeit, fertig, folge, ziel):
    """Setzt die Abschnitte eines Textes zu einer Datei zusammen, mit den
    Geräuschen dazwischen, falls es welche gibt. Gibt ihre Dauer in Sekunden
    zurück, oder None, wenn ein Abschnitt noch fehlt."""
    import numpy as np
    import soundfile as sf

    beste = [fertig.get(kennzahl(s, stimme), {}) if stimme else None for s, stimme, _ in folge]
    if any(e is not None and (e.get('bester') is None or e['wert'] < 0.85) for e in beste):
        return None
    ton, zuvor, effekte = [np.zeros(int(0.12 * RATE))], None, []
    for (s, stimme, halbtoene), e in zip(folge, beste):
        if not stimme:
            effekte += [(sum(map(len, ton)) / RATE + ab, name, pegel) for name, ab, pegel in s[0]]
            ton.append(np.zeros(int(s[1] * RATE)))
            zuvor = None
            continue
        x, _ = sf.read(arbeit / 'roh' / f'{kennzahl(s, stimme)}_{e["bester"]}.wav')
        if zuvor:
            ton.append(np.zeros(int((0.42 if zuvor == stimme else 0.24) * RATE)))
        ton.append(klangbild(x, None if stimme == STIMME else halbtoene))
        zuvor = stimme
    ton = np.concatenate([*ton, np.zeros(int(0.42 * RATE))])
    if effekte:
        return hoerspiel(ton, effekte, ziel)
    # Opus braucht für Sprache kaum halb so viel Platz wie das Vorbis der Musik. 16 kbit/s haben
    # dieselbe Bandbreite wie die 20 der ersten Aufnahmen und halten die App unter 180 MB.
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(RATE), '-ac', '1', '-i', '-', '-af', FEIN,
                    '-ar', str(RATE), '-ac', '1', '-map_metadata', '-1', '-c:a', 'libopus', '-b:a', '16k', '-application', 'voip', ziel], input=ton.astype('f4').tobytes(), check=True)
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


if __name__ == '__main__':
    befehl, *rest = (a for a in sys.argv[1:] if a != '--neu')
    if rest and rest[-1].startswith('--sprache='):
        KURZ = rest.pop().split('=')[1]
        STIMME, SPRACHE = SPRACHEN[KURZ]
    {'texte': texte, 'sprechen': sprechen, 'pruefen': pruefen, 'packen': packen}[befehl](*[Path(r) if '/' in r and not re.fullmatch(r'\d+/\d+', r) else r for r in rest])
