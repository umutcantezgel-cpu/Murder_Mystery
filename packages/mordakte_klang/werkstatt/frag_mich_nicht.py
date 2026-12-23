"""„Frag mich nicht“: Text und Melodie des Liedes, an dem die ganze Geschichte hängt.

F-Dur, vier Schläge. Zwei Zeilen je Strophe; die erste Strophe hat zwei
Melodien, die zweite geht am Ende hinauf und bleibt dort. Schläge zählen ab dem
ersten vollen Takt, der Auftakt der zweiten Strophe liegt davor.
"""

TEXT = {
    'de': ('Frag mich nicht, wo-her ich kom-me! Frag mich, wo ich mor-gen sing!',
           'Und nennt mich ei-ner bei mei-nem Na-men, dann dreh ich mich um und bleib.'),
    'en': ("Don't you ask me where I come from! Ask me where I'll sing to-night!",
           "And if some-bo-dy calls me by my real name, I'll turn right round and stay."),
}

# So wird es zum Vorsprechen geschrieben: ohne Trennstriche, mit Satzzeichen, die Zeit lassen.
GESPROCHEN = {k: [z.replace('-', '') for z in v] for k, v in TEXT.items()}

EINS_A = [(0, 1, 65), (1, 1, 69), (2, 1, 72), (3, 1, 74), (4, 1, 74), (5, 1, 72), (6, 1, 69), (7, 0.9, 65),
          (8, 1, 67), (9, 1, 70), (10, 1, 74), (11, 1, 76), (12, 1, 76), (13, 1, 74), (14, 1.8, 70, [(15, 67)])]
EINS_B = [(0, 1, 69), (1, 1, 72), (2, 1, 77), (3, 1, 79), (4, 1, 79), (5, 1, 77), (6, 1, 74), (7, 0.9, 72),
          (8, 1, 70), (9, 1, 69), (10, 0.66, 67), (10.66, 0.34, 67), (11, 0.66, 64), (11.66, 0.34, 64), (12, 3.2, 65)]
ZWEI = {
    'de': [(-1, 1, 69), (0, 1, 72), (1, 1, 74), (2, 1, 77), (3, 0.6, 77), (3.6, 0.4, 74), (4, 1, 74), (5, 1, 72), (6, 1, 69), (7, 0.5, 69),
           (7.6, 0.4, 67), (8, 1, 69), (9, 0.6, 69), (9.6, 0.4, 72), (10, 1.5, 72), (11.6, 0.4, 72), (12, 4, 77)],
    'en': [(-1, 0.6, 69), (-0.4, 0.4, 69), (0, 1, 72), (1, 0.6, 74), (1.6, 0.4, 74), (2, 1, 77), (3, 1, 77), (4, 1, 74), (5, 1, 72), (6, 1, 69), (7, 0.5, 69),
           (7.6, 0.4, 67), (8, 1, 69), (9, 1, 72), (10, 1.5, 72), (11.6, 0.4, 72), (12, 4, 77)],
}


def zeile(strophe, sprache='de', melodie='a', lage=-12, ab=0):
    """Silben und Noten einer Strophe, [lage] Halbtöne versetzt, um [ab] Schläge verschoben."""
    noten = ZWEI[sprache] if strophe == 2 else EINS_B if melodie == 'b' else EINS_A
    return TEXT[sprache][strophe - 1], [(s + ab, d, m + lage, *([[(s2 + ab, m2 + lage) for s2, m2 in b[0]]] if b else [])) for s, d, m, *b in noten]
