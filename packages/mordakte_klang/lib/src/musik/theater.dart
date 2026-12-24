part of 'atmosphaeren.dart';

// Die Kammerspiele am Markt, hundertelf Plätze. Erst rascheln alle, dann hält
// ein ganzer Saal die Luft an, und zuletzt hört man, was eine Bühne tut, wenn
// niemand mehr zusieht.

/// Vor dem Vorhang und in der Pause: Der Saal ist halb voll, und wer schon sitzt,
/// raschelt. Mäntel, Bonbonpapier, Platz dreizehn.
Bus atmoSaal() {
  final n = _n(52), z = KlangZufall(1621), leben = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(50)], gleich: 0.4, huelle: (i) => 0.15 * (0.8 + 0.3 * leben.bei(i)));
  final innen = Bus(n);
  saalRedet(innen, z, 0, 51, leute: 64, g: 0.5);
  saalRedet(innen, z, 6, 9, leute: 10, g: 0.5);
  saalRedet(innen, z, 31, 11, leute: 14, g: 0.6);
  // Samtsitze klappen herunter, und jeder denkt, seiner sei der leise.
  for (final (ab, lage) in const [(2.1, -0.5), (7.4, 0.3), (8.2, 0.5), (15.8, -0.2), (22.5, 0.7), (29.3, -0.7), (36.6, 0.1), (44.9, -0.4)]) {
    innen.mische(_knarren(z, 0.3, 330 + 90 * z.naechste()), _n(ab), g: 0.05, lage: lage);
    innen.mische(_schlag(0.3, const [(96, 0.9, 0.09), (228, 0.4, 0.05), (610, 0.15, 0.03)]), _n(ab + 0.28), g: 0.12, lage: lage);
  }
  // Platz dreizehn.
  for (final ab in const [11.6, 33.2, 47.9]) {
    innen.mische(_pfiff(0.22, 930, 1240, triller: 31, hub: 0.05, a: 0.5), _n(ab), g: 0.05, lage: 0.15);
    innen.mische(_pfiff(0.26, 1210, 880, triller: 27, hub: 0.05, a: 0.5), _n(ab + 0.3), g: 0.045, lage: 0.15);
  }
  // Bonbonpapier. Wer es langsam aufwickelt, braucht nur länger.
  for (final (ab, lang, lage) in const [(4.6, 1.8, 0.6), (25.4, 3.4, -0.35), (40.3, 1.4, 0.4)]) {
    for (var t = 0.0; t < lang; t += 0.02 + 0.13 * math.pow(z.naechste(), 2)) {
      innen.mische(_schlag(0.03, [(3100 + 3400 * z.naechste(), 0.6, 0.006), (1500, 0.2, 0.004)]), _n(ab + t), g: 0.02 + 0.03 * z.naechste(), lage: lage);
    }
  }
  // Programmhefte, Hüsteln, ein Mantel.
  for (var k = 0; k < 13; k++) {
    innen.mische(_wisch(z, 0.4, Filter.band(2300 + 1500 * z.naechste(), q: 0.7), ein: 0.07, tau: 0.08), _n(1 + 48 * z.naechste()), g: 0.05, lage: 0.9 * z.rauschen());
  }
  for (final (ab, f, lage) in const [(18.9, 165.0, -0.6), (19.35, 150.0, -0.6), (38.0, 260.0, 0.55), (49.0, 130.0, -0.1)]) {
    innen.mische(_silbe(z, f, 0.13, 620, 1250, biege: -0.3, rau: 0.9), _n(ab), g: 0.10, lage: lage);
  }
  b.addiere(innen, 0.85);
  b.addiere(Raum.neu(1.1, vor: 0.018, dumpf: 0.65, samen: 1622).hall(innen), 0.6);
  return _fertig(b, -29);
}

/// Zweiter Teil, ohne Zettel. Hundertelf Leute sind so still, dass man die
/// Lampen hört. Einmal raschelt ein Taschentuch.
Bus atmoSaalstill() {
  final n = _n(48), z = KlangZufall(1625), leben = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(230), () => Filter.hoch(44)], gleich: 0.4, huelle: (i) => 0.10 * (0.8 + 0.3 * leben.bei(i)));
  final innen = Bus(n);
  saalAtmet(innen, z, 0, 47.5, leute: 34, g: 1.25);
  // Glühfäden singen, wenn man sie nicht ganz hochdreht.
  final warm = Float64List(n);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, a = 0.0045 * (0.7 + 0.5 * leben.bei(i));
    warm[i] = a * (math.sin(zweiPi * 100 * s) + 0.7 * math.sin(zweiPi * 300 * s) + 0.35 * math.sin(zweiPi * 500 * s) + 0.12 * math.sin(zweiPi * 1100 * s));
  }
  b.mische(Probe.mono(warm), 0, lage: 0.2);
  innen.mische(_knarren(z, 0.5, 300), _n(9.2), g: 0.04, lage: 0.5);
  innen.mische(_knarren(z, 0.7, 240), _n(35.6), g: 0.035, lage: -0.5);
  // Taschentücher. Can hat für jeden eins dabei und für sich zwei.
  for (final (ab, lage) in const [(17.4, -0.2), (18.3, -0.2), (41.0, 0.4)]) {
    innen.mische(_wisch(z, 0.5, Filter.band(2100, q: 0.6), ein: 0.12, tau: 0.09), _n(ab), g: 0.06, lage: lage);
  }
  innen.mische(_silbe(z, 210, 0.16, 330, 2300, biege: -0.2, rau: 1.4), _n(19.2), g: 0.05, lage: -0.2);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.2, vor: 0.02, dumpf: 0.6, samen: 1626).hall(innen), 0.5);
  return _fertig(b, -36);
}

/// Nach der Vorstellung: leere Reihen, Seile im Schnürboden, Lampen, die sich
/// knackend abkühlen, und Papierschnee, der sich setzt. Draußen fällt echter.
Bus atmoLeerbuehne() {
  final n = _n(56), z = KlangZufall(1631), zug = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(240), () => Filter.hoch(42), () => Filter.glocke(84, 4, q: 1.8)], gleich: 0.35, huelle: (i) => 0.11 * (0.75 + 0.35 * zug.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(620, q: 1.2), () => Filter.tief(1500)], gleich: 0.2, huelle: (i) => 0.022 * (0.4 + math.pow(zug.bei(i + n ~/ 2), 2))));
  final innen = Bus(n);
  // Seile und Holz, ganz oben.
  for (final (ab, lang, f, lage) in const [(3.8, 1.5, 150.0, 0.5), (16.2, 1.1, 205.0, -0.6), (27.5, 1.8, 128.0, 0.2), (44.8, 1.3, 175.0, -0.3)]) {
    innen.mische(_knarren(z, lang, f), _n(ab), g: 0.055, lage: lage);
  }
  // Scheinwerfer kühlen ab: Es tickt, erst schnell, dann vergisst es das.
  for (final (ab, zahl, f, lage) in const [(6.6, 7, 1650.0, -0.7), (31.0, 6, 1950.0, 0.75)]) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      innen.mische(_schlag(0.2, [(f * (0.97 + 0.06 * z.naechste()), 0.6, 0.05), (f * 2.3, 0.3, 0.03), (f * 0.42, 0.2, 0.03)]), _n(t), g: 0.055 * (1 - 0.08 * k), lage: lage);
      t += 0.35 + 0.42 * k + 0.2 * z.naechste();
    }
  }
  // Papierschnee rutscht nach.
  for (final (ab, lang, lage) in const [(12.0, 1.6, -0.2), (22.6, 2.2, 0.1), (39.5, 1.4, -0.35), (51.3, 1.8, 0.3)]) {
    for (var t = 0.0; t < lang; t += 0.008 + 0.05 * z.naechste()) {
      innen.mische(_schlag(0.02, [(2600 + 4600 * z.naechste(), 0.5, 0.004)]), _n(ab + t), g: 0.012 * math.sin(math.pi * t / lang) * (0.3 + 0.7 * z.naechste()), lage: lage);
    }
  }
  // Ein Tropfen im Brunnen. Das Wasser ist echt, darauf hat Herr Krall bestanden.
  for (final ab in const [9.4, 19.7, 34.9, 48.6]) {
    innen.mische(_schlag(0.4, [(1180 + 260 * z.naechste(), 0.6, 0.10), (2210, 0.2, 0.05)]), _n(ab), g: 0.045, lage: -0.45);
  }
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(2.3, vor: 0.03, dumpf: 0.5, samen: 1632).hall(innen), 0.75);
  return _fertig(b, -35);
}

// --- Was im Haus einzeln klingt ---------------------------------------------------------

/// Das Foyer: Kuchengabeln, Tassen, und alle reden über denselben halben Satz.
Bus quelleFoyer() {
  final n = _n(38), z = KlangZufall(5601), b = Bus(n);
  saalRedet(b, z, 0, 37.4, leute: 70, g: 1.0);
  for (var k = 0; k < 34; k++) {
    final ab = 0.3 + 37 * z.naechste(), f = 2700 + 1700 * z.naechste();
    for (var i = 0; i < 1 + (3 * z.naechste()).floor(); i++) {
      b.mische(_schlag(0.35, [(f, 0.5, 0.13), (f * 1.71, 0.3, 0.08), (f * 0.44, 0.25, 0.05)]), _n(ab + 0.24 * i + 0.05 * z.naechste()), g: 0.03 + 0.04 * z.naechste());
    }
  }
  // Herr Pfannstiel verbreitet Ruhe. Es ist sehr laut, wie er das macht.
  for (final ab in const [8.8, 26.0]) {
    var t = ab;
    for (final (h, lang) in const [(1.0, 0.22), (1.25, 0.34), (1.12, 0.2), (0.94, 0.2), (1.3, 0.42), (0.8, 0.5)]) {
      b.mische(_silbe(z, 138 * h, lang, 560 + 260 * z.naechste(), 1300 + 700 * z.naechste(), biege: -0.08, rau: 0.12), _n(t), g: 0.2);
      t += lang + 0.05;
    }
    saalLacht(b, z, t + 0.3, 1.6, leute: 7, g: 0.8);
  }
  return _inMono(b, -26);
}

/// Die Standuhr im Foyer. Sie geht, und sie räuspert sich. Schlagen kann sie nicht mehr.
Bus quelleHuestuhr() {
  final n = _n(36), z = KlangZufall(5603), b = Bus(n);
  for (var k = 0; k < 36; k++) {
    b.mische(uhrtick(k.isEven ? 262 : 224, 0.3, 0.7, z), _n(k + (k.isEven ? 0.0 : 0.03)), g: 0.24);
  }
  for (final ab in const [14.45, 32.4]) {
    // Das Schlagwerk holt aus …
    for (var t = 0.0; t < 0.9; t += 0.055) {
      b.mische(_schlag(0.06, [(1300 + 260 * z.naechste(), 0.4, 0.012), (420, 0.3, 0.012)]), _n(ab + t), g: 0.07 + 0.05 * t);
    }
    // … und es kommt nur Husten.
    for (final (dt, a) in const [(1.05, 1.0), (1.42, 0.7)]) {
      b.mische(_wisch(z, 0.3, Filter.band(720, q: 1.2), ein: 0.012, tau: 0.06), _n(ab + dt), g: 0.3 * a);
      b.mische(_schlag(0.5, const [(196, 0.7, 0.09), (311, 0.5, 0.12), (740, 0.25, 0.06), (1660, 0.12, 0.05)]), _n(ab + dt), g: 0.13 * a);
    }
  }
  return _inMono(b, -30);
}

/// Pia näht im Fundus. Links herum ist die Naht golden, rechts herum schwarz,
/// und dazwischen dreht sie den Stoff.
Bus quelleNaehmaschine() {
  final n = _n(34), z = KlangZufall(5605), b = Bus(n);
  void naht(double ab, double lang, double schnell) {
    var t = 0.0;
    while (t < lang) {
      final x = t / lang, tempo = schnell * weich(x / 0.18 + 0.2) * weich((1 - x) / 0.14 + 0.18);
      b.mische(_schlag(0.09, [(176, 0.8, 0.03), (690 + 60 * z.naechste(), 0.5, 0.02), (2350, 0.3, 0.012)]), _n(ab + t), g: 0.17);
      b.mische(_schlag(0.05, [(980, 0.4, 0.012), (3600, 0.25, 0.008)]), _n(ab + t + 0.42 / tempo), g: 0.10);
      t += 1 / tempo;
    }
  }

  naht(0.8, 4.6, 11);
  naht(6.7, 2.0, 8);
  naht(12.2, 6.2, 13);
  naht(21.0, 1.6, 7);
  naht(24.4, 5.4, 12);
  // Der Stoff, die Schere, ein Fadenende.
  for (final ab in const [5.7, 9.4, 18.9, 23.1, 30.4]) {
    b.mische(_wisch(z, 0.8, Filter.band(1150, q: 0.6), ein: 0.2, tau: 0.17), _n(ab), g: 0.14);
  }
  for (final ab in const [10.4, 19.9, 31.5]) {
    b.mische(_wisch(z, 0.14, Filter.band(4200, q: 1.1), ein: 0.03, tau: 0.03), _n(ab), g: 0.22);
    b.mische(_schlag(0.1, const [(3300, 0.5, 0.02), (5600, 0.3, 0.012)]), _n(ab + 0.09), g: 0.09);
  }
  return _inMono(b, -28);
}

/// Unter der Bühne: dreimal mit dem Knöchel an ein Rohr, Pause, dreimal. Ein Rohr
/// klopft nicht so regelmäßig.
Bus quelleRohrklopfen() {
  final n = _n(24), z = KlangZufall(5607), b = Bus(n);
  for (final (ab, a) in const [(0.6, 1.0), (3.4, 0.9), (11.8, 1.0), (14.6, 0.95)]) {
    for (var k = 0; k < 3; k++) {
      final t = ab + 0.46 * k + 0.012 * z.naechste();
      b.mische(_schlag(1.2, [(412, 0.6, 0.5), (1090, 0.5, 0.36), (2050, 0.3, 0.2), (3340, 0.14, 0.1), (206, 0.35, 0.3)]), _n(t), g: 0.2 * a * (k == 0 ? 0.85 : 1));
      b.mische(_schlag(0.05, const [(690, 0.7, 0.012), (240, 0.5, 0.02)]), _n(t), g: 0.2 * a);
    }
  }
  // Dazwischen rieselt es von oben, und jemand seufzt.
  for (var t = 0.0; t < 2.6; t += 0.02 + 0.08 * z.naechste()) {
    b.mische(_schlag(0.02, [(3400 + 3600 * z.naechste(), 0.5, 0.005)]), _n(7.6 + t), g: 0.05 * math.sin(math.pi * t / 2.6));
  }
  b.mische(_wisch(z, 1.2, Filter.band(900, q: 0.9), ein: 0.4, tau: 0.3), _n(19.4), g: 0.12);
  final trocken = Bus(n)..addiere(b);
  b.addiere(Raum.neu(1.5, vor: 0.016, dumpf: 0.55, samen: 1634).hall(trocken), 0.6);
  return _inMono(b, -28);
}

/// Das Lichtpult: zwölf Regler, und jeder Kreis brummt ein bisschen anders.
/// Zusammen ergibt es fast einen Akkord.
Bus quelleLichtpult() {
  final n = _n(20), z = KlangZufall(5609), b = Bus(n), atem = RingKurve(z, n, 5), p = Float64List(n);
  for (final (f, a) in const [(50.0, 0.5), (100.0, 1.0), (150.0, 0.5), (200.0, 0.4), (250.0, 0.35), (300.0, 0.5), (450.0, 0.2), (600.0, 0.12), (1050.0, 0.05), (1350.0, 0.04)]) {
    final eigen = RingKurve(z, n, 4 + (3 * z.naechste()).floor()), ph = z.naechste();
    for (var i = 0; i < n; i++) {
      p[i] += a * (0.55 + 0.7 * eigen.bei(i)) * math.sin(zweiPi * (f * i / musikRate + ph));
    }
  }
  final rau = Filter.band(3000, q: 1.4);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate;
    p[i] = 0.06 * p[i] * (0.8 + 0.3 * atem.bei(i)) + 0.02 * rau.schritt(z.rauschen()) * math.pow(math.sin(zweiPi * 50 * s).abs(), 6);
  }
  b.mische(Probe.mono(p), 0);
  // Ein Relais, das sich einmal anders entscheidet.
  for (final t in const [6.2, 6.29, 14.7]) {
    b.mische(_schlag(0.08, const [(1450, 0.6, 0.02), (3100, 0.4, 0.012), (300, 0.4, 0.03)]), _n(t), g: 0.12);
  }
  return _inMono(b, -32);
}

/// Der Hörer hängt am Kabel und schwingt gegen die Wand. Er tutet, und weil er
/// sich dreht, wird das Tuten laut und leise.
Bus quelleHoererpendelt() {
  const schwung = 1.6;
  final n = _n(schwung * 15), z = KlangZufall(5611), b = Bus(n), p = Float64List(n), schmal = [Filter.hoch(380), Filter.tief(2900)];
  var ph = 0.0;
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, w = zweiPi * s / schwung, an = s % 0.96 < 0.48 ? 1.0 : 0.0, k = weich((s % 0.96) / 0.006) * weich((0.48 - s % 0.96) / 0.006);
    ph += 425 * (1 + 0.004 * math.cos(w)) / musikRate;
    var x = an * k * (math.sin(zweiPi * ph) + 0.18 * math.sin(3 * zweiPi * ph));
    for (final f in schmal) {
      x = f.schritt(x);
    }
    p[i] = 0.16 * x * (0.45 + 0.55 * math.pow(0.5 + 0.5 * math.sin(w), 1.5));
  }
  b.mische(Probe.mono(p), 0);
  for (var k = 0; k < 15; k++) {
    final a = 0.6 + 0.4 * z.naechste();
    b.mische(_schlag(0.2, const [(520, 0.6, 0.03), (1340, 0.4, 0.02), (170, 0.5, 0.04)]), _n(schwung * (k + 0.75)), g: 0.12 * a);
    if (k % 3 == 1) b.mische(_knarren(z, 0.3, 520), _n(schwung * (k + 0.2)), g: 0.02);
  }
  return _inMono(b, -30);
}
