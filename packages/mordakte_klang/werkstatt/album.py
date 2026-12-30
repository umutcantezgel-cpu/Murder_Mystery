"""Soundtrack-Album: aus den Schleifen des Spiels werden Stücke zum Durchhören.

    pip install numpy soundfile pyloudnorm
    dart run packages/mordakte_klang/bin/backen.dart --wav=<wav>    # Stücke und Atmosphären
    python album.py <wav> <ziel> [titelbild.jpg] [--teil=2]

Ein Stück läuft zweimal: erst ruhig, beim zweiten Mal kommt die Spannungsspur
dazu, wie im Lauf eines Abends. Die ruhigen Fassungen laufen einmal, ebenso lange Stücke ohne Spannungsspur. Am Anfang und am Ende hört man den Ort der Akte.
Teil 1 ist die Musik der acht Akten, Teil 2 die der langen Geschichte und der
Altstadt, Teil 3 die des zweiten Buchs, Teil 4 die der langen Fälle.
Heraus kommen MP3 (für Steam Pflicht) und FLAC, mit Tags und Titelbild.
"""
import subprocess
import sys
from pathlib import Path

import numpy as np
import pyloudnorm
import soundfile as sf

INTERPRET, JAHR = 'Mordakte', '2027'
NAMEN = {1: 'Mordakte. Musik zum Spiel', 2: 'Mordakte. Die andere Hälfte', 3: 'Mordakte. Zwölf Karten', 4: 'Mordakte. Lange Nächte'}

# Stück, Titel, Atmosphäre.
LISTEN = {1: [
    ('detektei', 'Nach Mitternacht', 'atmo_buero'),
    ('schlosskeller', 'Geisterwalzer', 'atmo_keller'),
    ('gewoelbe', 'Passacaglia auf Schartenfels', 'atmo_wind'),
    ('ravensmoor', 'Die Standuhr', 'atmo_salon'),
    ('nachtexpress', 'Schlafwagen-Swing', 'atmo_zug'),
    ('blue_palm', 'Zimmer 7', 'atmo_neon'),
    ('sendeschluss', 'Bitte warten', 'atmo_studio'),
    ('abendfrieden', 'Ruheprobe', 'atmo_garten'),
    ('siegel', 'Tal des Mondes', 'atmo_wueste'),
    ('zartbitter', 'Vierhundert Nikoläuse', 'atmo_schokolade'),
    ('maskenball', 'Zwanzig Minuten Sonne', 'atmo_palazzo'),
    ('anklage', 'Anklage', None),
    ('finale', 'Finale', None),
    ('aufloesung', 'Der Regen lässt nach', 'atmo_regen'),
    ('aufloesung_dunkel', 'Zu spät', 'atmo_regen'),
    ('trailer', 'Der Fall beginnt', None),
    ('schlosskeller_ruhig', 'Spieluhr im Dunkeln', 'atmo_keller'),
    ('gewoelbe_ruhig', 'Am erloschenen Kamin', 'atmo_wind'),
    ('ravensmoor_ruhig', 'Das Haus schläft', 'atmo_salon'),
    ('nachtexpress_ruhig', 'Barwagen, drei Uhr', 'atmo_zug'),
    ('blue_palm_ruhig', 'Stromausfall', 'atmo_neon'),
    ('sendeschluss_ruhig', 'Leeres Studio', 'atmo_studio'),
    ('abendfrieden_ruhig', 'Letzte Lampions', 'atmo_garten'),
    ('siegel_ruhig', 'Glut', 'atmo_wueste'),
    ('zartbitter_ruhig', 'Zwei Löffel Zucker', 'atmo_schokolade'),
    ('maskenball_ruhig', 'Wer tanzt da?', 'atmo_palazzo'),
], 2: [
    ('geschichte', 'Die andere Hälfte', 'atmo_buero'),
    ('archiv', 'Fünf Dienstbücher', None),
    ('kontor', 'Wir schneiden nur', 'atmo_regen'),
    ('museum', 'Guten Abend, Stopfpilz', None),
    ('altstadt', 'Linie drei', 'atmo_morgen'),
    ('beschattung', 'Dreißig Schritte Abstand', None),
    ('paris', 'Dreißig Schritte Schnee', 'atmo_schneezug'),
    ('frag_mich_nicht_de', 'Frag mich nicht', None),
    ('gestaendnis', 'Das ganze Blatt', None),
    ('bahnhof', 'Zwanzig Uhr vier', None),
    ('kammerspiele', 'Zwanzig Minuten Pause', None),
    ('einer_mehr', 'Einer mehr', 'atmo_wind'),
    ('donnerstag', 'Ist schon Donnerstag?', None),
    ('hundert_stuehle', 'Hundert Stühle', None),
    ('fuenf_leitungen', 'Fünf Leitungen', 'atmo_studio'),
    ('nachdenken', 'Nachdenken', 'atmo_regen'),
    ('altstadt_abend', 'Zweiundzwanzig Laternen', None),
    ('lichterfest', 'Wer fängt an?', None),
    ('ganz', 'Ganz', None),
    ('danach', 'Danach', 'atmo_morgen'),
], 3: [
    ('zwei_stuehle', 'Zwei Stühle', None),
    ('bis_mitternacht', 'Bis Mitternacht', None),
    ('tauwetter', 'Guten Morgen, Frau Zumbusch', 'atmo_morgen'),
    ('fruehstueck', 'Frühstück auf dem Wasser', None),
    ('atempause', 'Luft holen', None),
    ('unterwegs', 'Unterwegs', None),
    ('haltestellen', 'Siebenundzwanzig Haltestellen', None),
    ('glueck_auf', 'Glück auf', None),
    ('geleucht', 'Geleucht', 'atmo_keller'),
    ('freibad', 'Fünfundsiebzig Sommer', None),
    ('waldmeister', 'Waldmeister und Zitrone', None),
    ('windstille', 'Windstille', 'atmo_wind'),
    ('nur_eine_decke', 'Nur eine Decke', None),
    ('sieben_b', 'Klasse sieben b', None),
    ('achtundzwanzig_saetze', 'Achtundzwanzig Sätze', None),
    ('alle_lachen', 'Alle lachen über', None),
    ('freies_ende', 'Das freie Ende', None),
    ('alle_zehn', 'Guten Abend, alle zehn', None),
    ('mit_mir', 'Und meine Laterne mit', None),
    ('vierzehn_fuhren', 'Vierzehn Fuhren', None),
    ('angekommen', 'Angekommen', 'atmo_buero'),
    ('ohne_absender', 'Ohne Absender', 'atmo_wind'),
    ('achtundzwanzig', 'Achtundzwanzig Lampen', None),
    ('ein_wort', 'Ein Wort', None),
    ('laengste_nacht', 'Die längste Nacht', None),
    ('laengsseits', 'Längsseits', None),
    ('zwoelf_karten', 'Zwölf Karten', None),
], 4: [
    ('neunzehn_loeffel', 'Neunzehn Löffel', None),
    ('zwoelftes_brot', 'Das zwölfte Brot', None),
    ('zuckerguss', 'Rosa wie Zuckerguss', None),
    ('zwanzig_decken', 'Zwanzig Decken', None),
    ('spiegelverkehrt', 'Spiegelverkehrt', None),
    ('sieben_spuren', 'Sieben Spuren', None),
    ('vier_minuten_ei', 'Ein Ei, vier Minuten', None),
    ('gassenhauer', 'Der Tellertrockner', None),
    ('silas_rudert', 'Silas rudert', None),
    ('bis_an_die_fenster', 'Bis an die Fenster', None),
    ('veilchen', 'Veilchen', None),
    ('er_rollt', 'Er rollt', None),
    ('vierzig_schwaene', 'Vierzig Schwäne', None),
    ('frisch_gewaschen', 'Frisch gewaschen', None),
    ('pelikan', 'Der Pelikan bleibt', None),
    ('klebeband_viereck', 'Ein Viereck aus Klebeband', None),
    ('leere_buegel', 'Leere Bügel', None),
    ('suppe_um_eins', 'Suppe um eins', None),
    ('keine_glocke', 'Keine Glocke', None),
    ('himmelblau', 'Himmelblau', None),
    ('lehmofen', 'Sonntag am Lehmofen', None),
    ('vanille', 'Vanille', None),
    ('einmal_je_minute', 'Einmal in der Minute', None),
    ('zwei_doerfer', 'Zwei Dörfer weiter', None),
    ('ball_vertretung', 'Exzellenz von Vertretung', None),
    ('ball_furlana', 'Vier Dutzend Kerzen', None),
    ('ball_striche', 'Zwanzig Striche', None),
    ('ball_statuen', 'Wer sich rührt, ist raus', None),
    ('ball_kork', 'Bis zum Komma', None),
    ('ball_onkel', 'Der Onkel, der das Salz zählte', None),
    ('ball_hohes_c', 'Das hohe C', None),
    ('ball_spiegel', 'Sieben Spiegel', None),
    ('ball_neunter', 'Der Neunte', None),
    ('ball_blau', 'Das Blaue Zimmer', None),
    ('ball_kind', 'Wie man ein Kind hält', None),
    ('ball_auster', 'Zur Blauen Auster', None),
    ('ball_briefe', 'Dreißig Briefe', None),
    ('ball_asche', 'Aschermittwoch', None),
    ('ball_letzter', 'Der letzte Tanz', None),
]}
AUFTAKT, AUSKLANG = 5.0, 14.0


def lies(ordner, name):
    x, rate = sf.read(ordner / f'{name}.wav', dtype='float32', always_2d=True)
    return (np.repeat(x, 2, 1) if x.shape[1] == 1 else x), rate


def blende(n, von, bis):
    """Weiche Blende über [n] Werte."""
    return (von + (bis - von) * (0.5 - 0.5 * np.cos(np.linspace(0, np.pi, n, dtype='float32'))))[:, None]


def stueck(ordner, name, atmo):
    x, rate = lies(ordner, f'musik_{name}')
    if name == 'trailer' or name.startswith('frag_mich_nicht'):
        return x, rate
    n, aus = len(x), int(AUSKLANG * rate)
    datei = ordner / f'musik_{name}_spannung.wav'
    einmal = name.endswith('_ruhig') or not datei.exists() and n > 115 * rate
    musik = np.concatenate([*[x] * (1 if einmal else 2), x[:aus] * blende(aus, 1, 0)])
    if datei.exists():
        s, _ = lies(ordner, f'musik_{name}_spannung')
        # Ab der Mitte des ersten Durchgangs leise dabei, im zweiten ganz da.
        huelle = np.concatenate([np.zeros((n // 2, 1), 'float32'), blende(n - n // 2, 0, 0.35), blende(n // 2, 0.35, 0.95), np.full((n - n // 2, 1), 0.95, 'float32')])
        musik[:2 * n] += np.concatenate([s, s]) * huelle
        musik[2 * n:] += s[:aus] * 0.95 * blende(aus, 1, 0)
    if atmo is None:
        return musik, rate
    a, _ = lies(ordner, atmo)
    vor = int(AUFTAKT * rate)
    ganz = np.zeros((vor + len(musik) + 2 * rate, 2), 'float32')
    ganz[vor:vor + len(musik)] = musik
    ort = np.tile(a, (len(ganz) // len(a) + 1, 1))[:len(ganz)]
    # Der Ort allein, unter der Musik fast weg, am Ende wieder da.
    h = np.full((len(ganz), 1), 0.35, 'float32')
    h[:vor] = 0.9 * blende(vor, 0, 1)
    h[vor:vor + 4 * rate] = blende(4 * rate, 0.9, 0.35)
    h[-aus:-aus // 2] = blende(len(h[-aus:-aus // 2]), 0.35, 0.9)
    h[-aus // 2:] = blende(len(h[-aus // 2:]), 0.9, 0)
    return ganz + ort * h, rate


def album(ordner, ziel, bild=None, teil=1):
    liste = LISTEN[teil]
    for art in ('mp3', 'flac'):
        (ziel / art).mkdir(parents=True, exist_ok=True)
    for nr, (name, titel, atmo) in enumerate(liste, 1):
        x, rate = stueck(ordner, name, atmo)
        laut = pyloudnorm.Meter(rate).integrated_loudness(x)
        x *= 10 ** ((-16 - laut) / 20)
        roh = ziel / 'roh.wav'
        sf.write(roh, x, rate, subtype='FLOAT')
        tags = {'title': titel, 'artist': INTERPRET, 'album_artist': INTERPRET, 'album': NAMEN[teil], 'track': f'{nr}/{len(liste)}', 'date': JAHR, 'genre': 'Soundtrack',
                'comment': 'Mit KI-Unterstützung komponiert und per Code erzeugt'}
        marken = [t for k, v in tags.items() for t in ('-metadata', f'{k}={v}')]
        datei = f'{nr:02d} {titel}'
        for art, wie in (('mp3', ['-c:a', 'libmp3lame', '-b:a', '256k', '-id3v2_version', '3']), ('flac', ['-c:a', 'flac', '-sample_fmt', 's16'])):
            mit = ['-i', bild, '-map', '0:a', '-map', '1:v', '-c:v', 'copy', '-disposition:v', 'attached_pic'] if bild else []
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', roh, *mit, '-af', 'alimiter=limit=0.89:attack=4:release=120:level=false',
                            '-map_metadata', '-1', *marken, *wie, ziel / art / f'{datei}.{art}'], check=True)
        print(f'{datei}: {len(x) / rate // 60:.0f}:{len(x) / rate % 60:02.0f}, {laut:.1f} LUFS vorher')
        roh.unlink()


if __name__ == '__main__':
    teil = next((int(a[7:]) for a in sys.argv if a.startswith('--teil=')), 1)
    album(*[Path(a) for a in sys.argv[1:] if not a.startswith('--')][:3], teil=teil)
