import '../game/scene/menge.dart';

/// Viele Leute auf einmal, solange der Text von ihnen erzählt. Sie gehören zum Bild: Man spricht nicht mit ihnen.
class Menschenmenge {
  const Menschenmenge(this.wenn, this.leute);

  /// Merkmale wie bei Orten und Gesprächen: `!` heißt noch nicht, `|` heißt oder.
  final List<String> wenn;
  final List<Mensch> leute;
}

/// Kapitel → wer dort steht und sitzt. Wer einen Stuhl der Karte hat, sieht wie der Stuhl. Wo schon jemand mit Namen ist,
/// bleibt der Platz frei.
final mengen = <String, List<Menschenmenge>>{
  'siegel_04': [
    // Sechzig Arbeiter in sechs geraden Reihen. Am Zahltag wird es nach und nach leerer.
    Menschenmenge(const ['ereignis:e_arbeiter', '!ereignis:e_lohn'], _sechzig),
    Menschenmenge(const ['ereignis:e_lohn', '!ereignis:e_brunnen'], [
      for (final (i, m) in _sechzig.indexed)
        if (i >= 20 && i * 7 % 5 >= 2) m,
    ]),
  ],
  'geschichte_10': [Menschenmenge(const ['ereignis:abend10'], _foyer)],
  'geschichte_11': [
    Menschenmenge(const ['!ereignis:tau11|ereignis:ankunft11'], _foyer),
  ],
  'geschichte_12': [
    Menschenmenge(const ['!ereignis:kisten12|ereignis:fehlt12', '!ereignis:muede12'], _foyer),
    // Alle hinaus: Erst sehen sie in den Himmel, dann halten immer zwei eine Wunderkerze.
    Menschenmenge(const ['ereignis:kisten12', '!raetsel:r_funken12', '!ereignis:aus12'], _terrasse),
    Menschenmenge(const ['raetsel:r_funken12', '!ereignis:aus12'], [for (final (i, m) in _terrasse.indexed) i.isEven ? m : Mensch(m.x, m.y, m.nr, m.tracht, lage: Lage.wunderkerze, blick: m.blick)]),
    Menschenmenge(const ['ereignis:aus12', '!ereignis:fehlt12'], _terrasse),
    // Zum Sonnenaufgang kommen sie einzeln wieder heraus und sehen alle in dieselbe Richtung.
    Menschenmenge(const ['ereignis:morgen12', '!ereignis:licht12'], [for (final m in _terrasse) Mensch(m.x, m.y, m.nr, m.tracht, lage: Lage.steht, blick: 0.35 + (m.nr % 5 - 2) * 0.12)]),
    Menschenmenge(const ['ereignis:muede12', '!ereignis:morgen12'], [for (final m in _foyer) if (m.lage == Lage.sitzt) Mensch(m.x, m.y, m.nr, m.tracht, lage: Lage.schlaeft, blick: m.blick)]),
  ],
  // Die Feier auf der Burg: Auf den Stühlen sitzen sie, an den Mauern und oben auf dem Wehrgang stehen sie.
  'geschichte_18': [Menschenmenge(const ['ereignis:fest18', '!ereignis:schluss18'], _burghof)],
  // Der heißeste Tag des Jahres: Auf der Wiese liegt Handtuch neben Handtuch. Vor dem Sprung sehen alle zum Turm.
  'geschichte_19': [
    Menschenmenge(const ['!ereignis:bereit19|ereignis:sprung19', '!ereignis:abend19'], _wiese),
    Menschenmenge(const ['ereignis:bereit19', '!ereignis:sprung19'], [for (final m in _wiese) Mensch(m.x, m.y, m.nr, m.tracht, lage: m.lage, blick: 0.75 + (m.nr % 5 - 2) * 0.15)]),
  ],
  // Die sieben b: in den Pausen auf dem Hof, in der Stunde an ihren achtundzwanzig Tischen, nachts in der Sternwarte.
  'geschichte_21': [
    Menschenmenge(const ['!ereignis:beweis21'], _schulhof),
    Menschenmenge(const ['ereignis:beweis21', '!ereignis:pause21'], _klasse),
    Menschenmenge(const ['ereignis:pause21', '!ereignis:tuer21'], _schulhof),
    Menschenmenge(const ['ereignis:tuer21', '!ereignis:nacht21'], _klasse),
    Menschenmenge(const ['ereignis:nacht21'], _sternwarte),
  ],
  // Die sieben b in Hamburg: In der Halle warten, auf dem Speicher schlafen, mit Lampen am Kai stehen.
  'geschichte_24': [
    Menschenmenge(const ['!ereignis:hinauf24'], _halle),
    Menschenmenge(const ['ereignis:hinauf24', '!ereignis:neun24'], _speicher),
    Menschenmenge(const ['ereignis:neun24', '!ereignis:einwurf24'], [for (final (i, (x, y)) in _kaireihe.indexed) if (i % 5 != 2 && i != 8 && i != 11) Mensch(x, y - 0.4 - i % 3 * 0.35, i * 3 + 1, Tracht.winter, lage: Lage.lampe, blick: 2.6 - i % 4 * 0.5)]),
    Menschenmenge(const ['ereignis:einwurf24', '!ereignis:aufbruch24'], [
      for (final (i, (x, y, blick)) in const [
        (22.55, 4.5, 0.0), (22.5, 5.45, 0.1), (24.45, 3.45, 3.1), (24.6, 4.35, -0.05), (24.5, 6.5, 0.05), (25.55, 5.6, 3.2), (26.5, 4.6, 0.0), (28.45, 5.5, 0.1), (28.5, 6.45, 3.1), (28.4, 3.4, 0.0), //
        (30.5, 2.5, 0.1), (30.4, 3.4, 3.2), (30.5, 4.4, 0.0), (32.5, 4.5, 1.5), (31.5, 5.5, 0.05), (31.4, 6.5, 3.1), (20.6, 4.5, 1.5), (21.4, 6.4, 0.0), (32.4, 2.5, 1.6), (26.6, 2.4, 0.1),
      ].indexed)
        Mensch(x, y, i * 3 + 1, Tracht.klasse, lage: Lage.liegt, blick: blick),
    ]),
    Menschenmenge(const ['ereignis:aufbruch24', '!ereignis:auftrag24'], _speicher),
    Menschenmenge(const ['ereignis:auftrag24', '!ereignis:aufstellen24'], _halle),
    // Achtundzwanzig Lampen.
    Menschenmenge(const ['ereignis:aufstellen24', '!ereignis:schiff24'], [for (final (i, (x, y)) in _kaireihe.indexed) Mensch(x, y, i * 3 + 1, Tracht.winter, lage: Lage.lampe, blick: 1.57)]),
    Menschenmenge(const ['ereignis:zurueck24'], _bude),
  ],
  // Um acht ist im Saal kein Stuhl mehr frei.
  'geschichte_22': [Menschenmenge(const ['ereignis:auktion22', '!ereignis:apfel22'], _auktion)],
};

final _sechzig = [
  for (final (i, (x, y)) in Menge.reihen(31, -1.2, reihen: 6, je: 10).indexed) Mensch(x, y, i, Tracht.wueste, blick: Menge.west, sonne: true, zweige: i == 59),
];

/// Klappstühle in drei Reihen.
final _foyer = [
  for (final (i, (x, y)) in [
    for (final y in const [19.5, 21.5, 23.5])
      for (final x in const [15.5, 16.5, 17.5, 18.5, 21.5, 22.5, 23.5, 24.5, 25.5]) (x, y),
  ].indexed)
    Mensch(x, y, i * 3 + i ~/ 9, Tracht.silvester),
  // Wer keinen Stuhl mehr bekam, steht an der Wand.
  for (final (i, (x, y, blick)) in const [
    (26.6, 23.4, -1.9), (27.5, 23.5, -1.6), (28.4, 23.4, -2.4), (29.4, 23.5, 2.6), (30.4, 23.4, -2.2), (30.5, 22.3, 2.8), (30.4, 21.2, 3.1), //
    (14.5, 22.6, -0.6), (13.5, 23.6, -1.2), (14.3, 23.5, -1.6), (19.6, 23.6, -1.4), (20.4, 23.5, -1.8), (13.4, 20.4, 0.2), (13.5, 19.3, 0.7),
  ].indexed)
    Mensch(x, y, i * 3 + 7, Tracht.silvester, lage: Lage.steht, blick: blick),
];

/// Am Geländer und an der Hauswand, damit in der Mitte Platz bleibt.
final _terrasse = [
  for (final (i, (x, y, blick)) in const [
    (38.4, 9.2, 2.6), (38.5, 10.2, 3.4), (38.4, 12.6, 2.8), (38.5, 13.5, 3.6), (38.4, 15.6, 2.9), (38.5, 16.7, 3.5), (38.4, 17.8, 2.7), (38.5, 18.8, 3.3), //
    (38.4, 20.6, 2.9), (38.4, 22.6, 3.5), (37.3, 21.5, -0.3), (36.4, 21.6, 0.3), (32.6, 12.7, 0.3), (32.5, 13.7, -0.4), (32.5, 16.4, 0.5), (32.5, 21.6, -0.5), (34.5, 21.6, 3.4),
  ].indexed)
    Mensch(x, y, i * 3 + 4, Tracht.silvester, lage: Lage.steht, blick: blick),
];

final _burghof = [
  // Die Stühle des Hofes.
  for (final (i, (x, y)) in const [(20.5, 9.5), (21.5, 9.5), (23.5, 9.5), (20.5, 10.5), (21.5, 10.5), (23.5, 10.5)].indexed) Mensch(x, y, i * 3 + 1, Tracht.fest),
  // Mitgebrachte dazu, bis an den Brunnen.
  for (final (i, (x, y)) in const [(16.5, 9.6), (17.5, 9.6), (18.5, 9.6), (16.5, 10.6), (17.5, 10.6), (18.5, 10.6), (19.5, 10.6), (19.5, 9.6)].indexed)
    Mensch(x, y, i * 7 + 3, Tracht.fest, lage: Lage.stuhl, blick: Menge.nord),
  // Wer steht, lehnt an der Mauer.
  for (final (i, (x, y, blick)) in const [
    (15.6, 5.4, 0.9), (16.5, 5.5, 0.6), (17.5, 5.4, 0.8), (18.4, 5.5, 0.5), (23.4, 5.4, 1.4), (20.4, 5.5, 0.6), (12.5, 6.6, 0.2), (12.4, 9.7, -0.2), (13.5, 10.5, -0.4), //
    (27.6, 2.5, 2.2), (28.5, 2.4, 2.4), (29.5, 2.5, 2.1), (30.4, 2.4, 2.5), (31.5, 2.5, 2.2), (32.5, 2.4, 2.4), (33.4, 2.5, 2.1), (27.5, 4.5, 2.9), (27.5, 5.6, 3.2), (29.5, 4.5, 2.6),
  ].indexed)
    Mensch(x, y, i * 3 + 2, Tracht.fest, lage: Lage.steht, blick: blick),
];

final _wiese = [
  for (final (i, (x, y, blick)) in const [
    (10.6, 8.7, 0.4), (11.7, 8.8, 1.2), (13.6, 8.7, 2.0), (14.7, 8.9, 0.9), (18.5, 8.8, 1.9), (19.6, 8.7, 0.8), (21.4, 8.8, 2.4), //
    (10.6, 10.4, 0.1), (13.9, 10.3, 1.4), (18.4, 10.4, 2.8), (19.6, 10.2, 1.1), (21.3, 10.9, 2.2), (10.7, 12.1, -0.5), (11.6, 12.9, 0.8), (17.0, 11.5, 0.6), (17.9, 12.4, 1.7), //
    (10.6, 13.9, 0.3), (13.4, 13.8, 1.0), (17.4, 13.9, 2.5), (20.9, 13.7, 2.9), (10.7, 15.6, -0.3), (13.9, 15.4, 0.7), (15.2, 15.7, 1.5), (16.4, 14.9, 0.4), (18.9, 15.3, 2.1), (20.3, 14.8, 0.9), //
    (14.4, 17.3, 0.5), (15.6, 17.2, 1.2), (19.0, 17.3, 2.3), (20.2, 17.2, 0.7), (21.4, 17.3, 1.6),
  ].indexed)
    Mensch(x, y, i * 3 + i ~/ 7, Tracht.bad, blick: blick),
  // Auch um die Becken liegt man dicht an dicht.
  for (final (i, (x, y, blick)) in const [
    (23.6, 10.8, 0.2), (23.5, 13.6, -0.3), (23.6, 15.2, 0.5), (26.6, 16.6, -1.3), (28.0, 16.7, -1.8), (29.3, 16.6, -1.5), (33.2, 16.7, -1.7), (34.6, 16.6, -1.2), (41.4, 16.6, -1.9), //
    (10.6, 19.8, 0.6), (11.8, 19.7, 1.3), (13.4, 19.6, 1.8), (20.6, 22.6, 2.9), (20.5, 24.6, -2.6), (12.0, 22.3, 0.2), (17.6, 25.4, -1.7), (19.0, 25.6, -2.2), //
    (24.4, 26.3, -0.9), (26.0, 26.2, -1.5), (27.6, 26.3, -1.2), (31.4, 26.3, -1.8),
  ].indexed)
    Mensch(x, y, i * 7 + 5, Tracht.bad, blick: blick),
];

final _klasse = [
  for (final (i, (x, y)) in const [(29.5, 12.5), (30.5, 12.5), (32.5, 12.5), (33.5, 12.5), (35.5, 12.5), (36.5, 12.5), (38.5, 12.5), (39.5, 12.5), (29.5, 14.5), (30.5, 14.5), (32.5, 14.5), (33.5, 14.5), (35.5, 14.5), (36.5, 14.5), (38.5, 14.5), (39.5, 14.5), (41.5, 14.5), (42.5, 14.5), (29.5, 16.5), (30.5, 16.5), (32.5, 16.5), (33.5, 16.5), (35.5, 16.5), (36.5, 16.5), (38.5, 16.5), (39.5, 16.5), (41.5, 16.5), (42.5, 16.5)].indexed) Mensch(x, y, i * 3 + i ~/ 8, Tracht.klasse),
];

/// Zu zweit und zu dritt, einander zugewandt.
final _schulhof = [
  for (final (i, (x, y, blick)) in const [
    (1.6, 7.4, 0.3), (2.6, 7.7, 3.4), (1.7, 11.2, 0.6), (2.5, 11.9, -2.3), (3.4, 11.3, 2.9), (4.4, 4.4, 1.9), (7.4, 4.6, 2.2), (8.6, 5.6, -2.4), (10.4, 2.6, 2.6), //
    (9.6, 8.4, 2.4), (9.7, 11.4, -2.6), (10.6, 6.5, 3.0), (4.6, 13.6, 0.4), (5.5, 16.4, -0.9), (7.4, 16.3, -2.2), (3.4, 15.6, -0.4), (2.6, 16.5, -0.7), (10.5, 11.2, 3.5),
  ].indexed)
    Mensch(x, y, i * 3 + 1, Tracht.klasse, lage: Lage.steht, blick: blick),
];

final _sternwarte = [
  for (final (i, (x, y, blick)) in const [
    (44.5, 1.6, 0.9), (45.5, 1.5, 1.2), (50.5, 1.6, 1.8), (51.4, 1.7, 2.3), (51.5, 3.4, 2.9), (50.5, 4.4, 3.3), (51.4, 5.2, 3.2), (45.5, 8.4, -0.8), (48.6, 8.5, -1.9), (50.5, 8.4, -2.3), (51.4, 8.3, -2.5), (44.4, 4.5, 0.2),
  ].indexed)
    Mensch(x, y, i * 3 + 2, Tracht.klasse, blick: blick),
];

final _auktion = [
  for (final (i, (x, y)) in const [(5.5, 5.5), (34.5, 5.5), (35.5, 5.5), (36.5, 5.5), (40.5, 5.5), (41.5, 5.5), (42.5, 5.5), (34.5, 7.5), (35.5, 7.5), (36.5, 7.5), (40.5, 7.5), (41.5, 7.5), (42.5, 7.5)].indexed) Mensch(x, y, i * 3 + i ~/ 6 + 2, Tracht.silvester),
];

/// In der Wartehalle zwischen den Rucksäcken.
final _halle = [
  for (final (i, (x, y, blick)) in const [
    (2.5, 9.6, 0.4), (3.4, 9.5, 2.8), (2.6, 11.6, 0.2), (3.4, 12.4, -0.9), (5.5, 12.5, -0.6), (6.4, 12.4, -2.2), (7.5, 9.5, 1.2), (8.4, 9.6, 2.2), (10.5, 9.5, 0.9), (11.4, 10.4, 2.9), (11.5, 12.4, -2.3), (10.6, 12.5, -0.9), (8.6, 12.4, -1.6), (12.4, 11.5, 3.2),
  ].indexed)
    Mensch(x, y, i * 3 + 1, Tracht.winter, lage: Lage.steht, blick: blick),
];

/// Auf den Teppichen, dicht beieinander.
final _speicher = [
  for (final (i, (x, y, blick)) in const [
    (22.6, 4.5, 0.6), (22.5, 5.5, -0.3), (24.5, 4.5, 0.9), (25.5, 3.6, 2.2), (25.6, 5.6, 2.9), (24.5, 6.6, -0.8), (28.5, 5.5, 2.4), (28.4, 3.5, 0.9), (30.4, 4.4, 2.8), (30.5, 3.5, 2.4), (31.5, 3.5, 1.9), (32.4, 4.5, 2.7), (31.6, 6.4, -2.4), (28.6, 6.5, -2.0), (20.6, 4.5, 0.3), (21.5, 6.5, -0.6), (30.5, 2.4, 1.8), (26.6, 2.5, 1.2),
  ].indexed)
    Mensch(x, y, i * 3 + 1, Tracht.klasse, blick: blick),
];

/// Links und rechts von denen, die einen Namen haben.
final _kaireihe = [
  for (var i = 0; i < 9; i++) (1.6 + i * 0.62, 18.5),
  for (var i = 0; i < 11; i++) (18.3 + i * 0.62, 18.5),
];

/// Suppe in der Fischbude.
final _bude = [
  for (final (i, (x, y, blick)) in const [(15.6, 10.5, 0.4), (16.6, 13.4, -1.2), (17.4, 12.6, -0.6), (20.4, 12.5, 3.0), (19.5, 10.5, 2.2), (20.5, 10.4, 2.6), (15.5, 13.4, -0.5), (21.4, 11.5, 3.1)].indexed)
    Mensch(x, y, i * 3 + 1, Tracht.klasse, lage: Lage.steht, blick: blick),
];
