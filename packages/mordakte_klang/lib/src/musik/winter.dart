part of 'atmosphaeren.dart';

// Die Landungsbrücken in der längsten Nacht des Jahres. Der Schnee nimmt dem Hafen die
// oberen Töne weg; übrig bleiben Wasser, Eis an den Ketten und alles, was sich bewegt.

/// Eis an einer Kette: ein kleiner, harter Ton, der sich mit dem nächsten nicht einig ist.
Probe _eiston(KlangZufall z) {
  final f = 1700 + 1700 * z.naechste();
  return _schlag(0.8, [(f, 0.8, 0.42), (2.41 * f, 0.45, 0.24), (3.93 * f, 0.22, 0.12)]);
}

/// Ein Schwall Wasser hebt die Ketten an, und [zahl] Eiszapfen reden mit.
void _ketteklingelt(Bus b, KlangZufall z, double ab, int zahl, double g, double lage) {
  for (var k = 0; k < zahl; k++) {
    b.mische(_eiston(z), _n(ab + 0.16 * k + 0.2 * z.naechste()), g: g * (0.35 + 0.65 * z.naechste()), lage: lage + 0.25 * z.rauschen());
  }
}

/// Der Hafen im Schnee, abends: Die Flut redet leiser als im April, die Bahn auf dem
/// Viadukt fährt auf Watte, und am Weihnachtsbaum aus Schrauben dreht sich etwas.
Bus atmoHafenwinter() {
  final n = _n(60), z = KlangZufall(4701), welle = RingKurve(z, n, 15), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(360), () => Filter.hoch(50)], gleich: 0.35, huelle: (i) => 0.09 * (0.45 + 0.65 * math.pow(welle.bei(i), 1.3)));
  b.addiere(_bett(n, z, [() => Filter.band(780, q: 0.5)], gleich: 0.2, huelle: (i) => 0.035 * math.pow(wind.bei(i), 1.8)));
  // Schnee: kein Geräusch, nur etwas weniger Stille.
  b.addiere(_bett(n, z, [() => Filter.hoch(4200), () => Filter.tief(8800)], gleich: 0.1, huelle: (i) => 0.006 * (0.5 + 0.6 * wind.bei(i))));
  final nah = Bus(n), weit = Bus(n);
  for (var t = 0.8; t < 58.4; t += 2.1 + 2.6 * z.naechste()) {
    final g = 0.03 + 0.05 * z.naechste(), lage = 0.8 * z.rauschen();
    nah.mische(_wisch(z, 0.7, Filter.band(380 + 260 * z.naechste(), q: 0.9), ein: 0.1, tau: 0.18), _n(t), g: g, lage: lage);
    for (var k = 0; k < 3; k++) {
      nah.mische(_pfuetze(z), _n(t + 0.1 + 0.4 * z.naechste()), g: 0.45 * g, lage: lage);
    }
    if (z.naechste() < 0.4) _ketteklingelt(nah, z, t + 0.3, 3 + (4 * z.naechste()).floor(), 0.02, lage);
  }
  for (final (ab, f, lage) in const [(6.0, 165.0, 0.5), (19.4, 205.0, -0.45), (33.8, 150.0, 0.4), (49.0, 190.0, -0.5)]) {
    nah.mische(_knarren(z, 1.6, f), _n(ab), g: 0.08, lage: lage);
  }
  // Kräne, die auch im Schnee arbeiten, und eine Bahn nach Hause.
  final bahn = Float64List(_n(14)), schiene = Filter.band(240, q: 0.9);
  for (var i = 0; i < bahn.length; i++) {
    bahn[i] = math.pow(math.sin(math.pi * i / bahn.length), 1.8) * schiene.schritt(z.rauschen());
  }
  weit.mische(Probe.mono(bahn), _n(26), g: 0.09, lage: 0.55);
  for (final (ab, mal) in const [(12.0, 3), (43.5, 2)]) {
    for (var k = 0; k < mal; k++) {
      weit.mische(_schlag(1.4, const [(196, 0.7, 0.7), (523, 0.4, 0.5), (871, 0.2, 0.3)]), _n(ab + 0.95 * k), g: 0.026, lage: -0.65);
    }
  }
  _moewe(weit, 38.0, 0.018, 0.6);
  _schneerutscht(weit, z, 53.4, 0.1, -0.3);
  weit.filtere([() => Filter.tief(2400)]);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.85);
  b.addiere(Raum.neu(1.7, vor: 0.06, dumpf: 0.8, samen: 4702).hall(weit..addiere(nah, 0.25)), 0.45);
  return _fertig(b, -32);
}

/// Sechs Uhr früh, bevor jemand schreit. Es schneit, der Kai ist weiß und leer, und man
/// hört das Eis an den Ketten klingeln. Sonst wirklich nichts.
Bus atmoHafennacht() {
  final n = _n(56), z = KlangZufall(4711), welle = RingKurve(z, n, 9), wind = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(45)], gleich: 0.4, huelle: (i) => 0.07 * (0.5 + 0.55 * welle.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(520, q: 0.7)], gleich: 0.2, huelle: (i) => 0.028 * math.pow(wind.bei(i), 2.0)));
  final nah = Bus(n), weit = Bus(n);
  for (final (ab, zahl, lage) in const [(2.4, 7, -0.5), (9.0, 4, 0.6), (15.8, 9, -0.2), (24.0, 5, 0.4), (31.6, 8, -0.6), (40.2, 4, 0.2), (47.0, 7, 0.55)]) {
    nah.mische(_wisch(z, 0.9, Filter.band(330 + 160 * z.naechste(), q: 0.9), ein: 0.14, tau: 0.22), _n(ab - 0.4), g: 0.05, lage: lage);
    _ketteklingelt(nah, z, ab, zahl, 0.026, lage);
  }
  nah.mische(_knarren(z, 1.9, 140), _n(20.6), g: 0.07, lage: 0.4);
  nah.mische(_knarren(z, 1.6, 170), _n(43.4), g: 0.06, lage: -0.4);
  // Drüben schläft auch keiner: eine Maschine, die man nur im Bauch hört.
  final m = Float64List(n), dumpf = Filter.tief(85);
  for (var i = 0; i < n; i++) {
    final u = i / musikRate * 1.5, v = u - u.floorToDouble();
    m[i] = 0.5 * math.exp(-v * 4) * weich(v / 0.06) * math.sin(zweiPi * 41 * i / musikRate) + 0.6 * dumpf.schritt(z.rauschen()) * (0.4 + 0.6 * math.exp(-v * 4));
  }
  weit.mische(Probe.mono(m), 0, g: 0.02, lage: 0.3);
  _schneerutscht(weit, z, 36.0, 0.13, 0.75);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(2.0, vor: 0.07, dumpf: 0.8, samen: 4712).hall(weit..addiere(nah, 0.4)), 0.5);
  return _fertig(b, -35);
}

/// Ein Mensch atmet im Schlaf, [takte] Mal im ganzen Stück, damit die Schleife ihn nicht weckt.
void _schlaeft(Bus b, KlangZufall z, int takte, double g, double lage, double hell) {
  final n = b.l.length, p = Float64List(n), luft = Filter.band(hell, q: 0.8), v = z.naechste();
  for (var i = 0; i < n; i++) {
    final u = takte * i / n + v, w = u - u.floorToDouble();
    p[i] = luft.schritt(z.rauschen()) * (w < 0.4 ? math.pow(math.sin(math.pi * w / 0.4), 1.6) : 0.6 * math.pow(math.sin(math.pi * (w - 0.4) / 0.6), 2.4));
  }
  b.mische(Probe.mono(p), 0, g: g, lage: lage);
}

/// Der Speicher bei Nacht: achtundzwanzig Decken, nicht ganz im Takt, und ein Sägewerk.
/// Der Balken arbeitet, der Samowar kühlt ab, jemand dreht sich auf Vögeln um.
Bus atmoSpeichernacht() {
  final n = _n(58), z = KlangZufall(4721);
  final b = _bett(n, z, [() => Filter.tief(230), () => Filter.hoch(45)], gleich: 0.45, huelle: (i) => 0.05);
  final schlaf = Bus(n);
  for (var k = 0; k < 16; k++) {
    _schlaeft(schlaf, z, 17 + (6 * z.naechste()).floor(), 0.035 + 0.02 * z.naechste(), -0.95 + 1.9 * k / 15, 600 + 700 * z.naechste());
  }
  // Das Sägewerk ist Herr Immel. Zwischendurch überlegt er.
  final gaumen = Filter.band(400, q: 1.3), nase = Filter.band(950, q: 1.1), s = Schwinger();
  final saege = Float64List(n);
  for (final ab in const [1.0, 4.0, 7.1, 10.3, 13.4, 21.0, 24.2, 27.3, 30.6, 40.0, 43.1, 46.3, 49.4, 52.6]) {
    for (var i = 0; i < _n(1.35); i++) {
      final u = i / _n(1.35), x = s.saege(56 * (1 + 0.28 * u));
      saege[_n(ab) + i] += math.pow(math.sin(math.pi * u), 1.3) * (0.9 * gaumen.schritt(x) + 0.5 * nase.schritt(z.rauschen() * (0.35 + 0.65 * x)));
    }
  }
  schlaf.mische(Probe.mono(saege), 0, g: 0.05, lage: 0.6);
  final haus = Bus(n);
  for (final (ab, f, lage) in const [(16.8, 190.0, -0.4), (35.2, 160.0, 0.5), (55.0, 210.0, 0.0)]) {
    haus.mische(_knarren(z, 1.1, f), _n(ab), g: 0.05, lage: lage);
  }
  for (final (ab, lage) in const [(18.6, -0.6), (33.2, 0.4), (38.0, -0.2)]) {
    haus.mische(_wisch(z, 0.8, Filter.band(760, q: 0.6), ein: 0.2, tau: 0.16), _n(ab), g: 0.07, lage: lage);
  }
  for (final ab in const [9.6, 28.9, 51.2]) {
    haus.mische(_schlag(0.4, const [(1240, 0.8, 0.09), (2870, 0.4, 0.05)]), _n(ab), g: 0.016, lage: 0.25);
  }
  final kai = Bus(n);
  _ketteklingelt(kai, z, 12.0, 5, 0.03, -0.85);
  _ketteklingelt(kai, z, 45.0, 6, 0.028, -0.85);
  kai.filtere([() => Filter.tief(1500)]);
  b.addiere(schlaf, 0.95);
  b.addiere(haus, 0.95);
  b.addiere(kai, 0.7);
  b.addiere(Raum.neu(0.9, vor: 0.014, dumpf: 0.8, samen: 4722).hall(haus..addiere(schlaf, 0.8)), 0.4);
  return _fertig(b, -36);
}

/// Auf der „Frieda“, neben zwölftausend Tonnen. Es gibt keinen Himmel, nur eine Wand,
/// die atmet, und dazwischen das Wasser, das sich nicht entscheiden kann.
Bus atmoLaengsseits() {
  const dauer = 48.0;
  final n = _n(dauer), z = KlangZufall(4731), welle = RingKurve(z, n, 19);
  final b = _bett(n, z, [() => Filter.tief(520), () => Filter.hoch(45)], gleich: 0.3, huelle: (i) => 0.11 * (0.5 + 0.6 * math.pow(welle.bei(i), 1.3)));
  // Die Bugwelle, eingesperrt zwischen Holz und Eisen.
  b.addiere(_bett(n, z, [() => Filter.band(950, q: 0.5)], gleich: 0.25, huelle: (i) => 0.05 * (0.4 + 0.8 * welle.bei(i))));
  final wand = Float64List(n), dumpf = Filter.tief(100), eisen = Filter.band(205, q: 1.2);
  const huebe = 1.875 * dauer;
  for (var i = 0; i < n; i++) {
    final u = huebe * i / n, v = u - u.floorToDouble(), h = math.exp(-v * 4.5) * weich(v / 0.05), x = z.rauschen(), s = i / musikRate;
    wand[i] = 0.7 * h * math.sin(zweiPi * 41 * s) + 0.35 * h * math.sin(zweiPi * 62.5 * s) + 1.3 * dumpf.schritt(x) * (0.4 + 0.6 * h) + 0.3 * eisen.schritt(x) * h;
  }
  final m = Float64List(_n(dauer));
  _hafendiesel(m, z, touren: 7.5);
  final nah = Bus(n), eng = Bus(n);
  nah.mische(Probe.mono(wand), 0, g: 0.12, lage: 0.35);
  nah.mische(Probe.mono(m), 0, g: 0.055, lage: -0.3);
  for (var t = 0.5; t < dauer - 1.5; t += 1.2 + 1.6 * z.naechste()) {
    final g = 0.05 + 0.07 * z.naechste(), lage = 0.2 + 0.6 * z.naechste();
    eng.mische(_wisch(z, 0.6, Filter.band(520 + 420 * z.naechste(), q: 0.8), ein: 0.07, tau: 0.14), _n(t), g: g, lage: lage);
    for (var k = 0; k < 3; k++) {
      eng.mische(_pfuetze(z), _n(t + 0.1 + 0.3 * z.naechste()), g: 0.5 * g, lage: lage);
    }
  }
  // Der Fender gibt nach, und die Wand antwortet mit einem Ton, den man eher sieht.
  for (final (ab, f) in const [(7.0, 120.0), (22.5, 135.0), (37.8, 115.0)]) {
    eng.mische(_knarren(z, 1.9, f), _n(ab), g: 0.1, lage: 0.4);
    eng.mische(_schlag(2.2, const [(47, 1, 1.0), (71, 0.6, 0.9), (118, 0.4, 0.6), (203, 0.15, 0.4)]), _n(ab + 1.7), g: 0.12, lage: 0.4);
  }
  b.addiere(nah, 1);
  b.addiere(eng, 0.95);
  b.addiere(Raum.neu(2.6, vor: 0.04, dumpf: 0.55, samen: 4732).hall(eng..addiere(nah, 0.15)), 0.5);
  return _fertig(b, -28);
}

/// Eis an den Ketten vom Ponton. Man hört es immer dann, wenn sonst keiner etwas sagt.
Bus quelleEisketten() {
  final n = _n(22), z = KlangZufall(4741);
  final b = _bett(n, z, [() => Filter.tief(400), () => Filter.hoch(60)], gleich: 1, huelle: (i) => 0.02);
  for (final (ab, zahl) in const [(0.8, 6), (4.6, 4), (8.2, 9), (12.9, 3), (15.7, 7), (19.0, 5)]) {
    b.mische(_pfuetze(z), _n(ab - 0.2), g: 0.08);
    _ketteklingelt(b, z, ab, zahl, 0.1, 0);
  }
  return _inMono(b, -34);
}

/// Das Schlaflager der sieben b. Wer vorbeigeht, geht leiser.
Bus quelleSchlaflager() {
  final n = _n(26), z = KlangZufall(4751), b = Bus(n);
  for (var k = 0; k < 9; k++) {
    _schlaeft(b, z, 8 + (3 * z.naechste()).floor(), 0.08, 0, 600 + 700 * z.naechste());
  }
  for (final ab in const [5.0, 17.3]) {
    b.mische(_wisch(z, 0.7, Filter.band(800, q: 0.6), ein: 0.2, tau: 0.14), _n(ab), g: 0.12);
  }
  return _inMono(b, -36);
}

/// Eine Wand aus Eisen, und dahinter vierhundert Klaviere, elf Traktoren und eine Maschine.
Bus quelleFrachter() {
  const dauer = 24.0;
  final n = _n(dauer), z = KlangZufall(4761), p = Float64List(n), dumpf = Filter.tief(120), eisen = Filter.band(230, q: 1.2), luft = Filter.band(640, q: 0.7);
  for (var i = 0; i < n; i++) {
    final u = 45 * i / n, v = u - u.floorToDouble(), h = math.exp(-v * 4.5) * weich(v / 0.05), x = z.rauschen(), s = i / musikRate;
    p[i] = 0.6 * h * math.sin(zweiPi * 62.5 * s) + 0.35 * h * math.sin(zweiPi * 83.0 * s) + 1.1 * dumpf.schritt(x) * (0.4 + 0.6 * h) + 0.4 * eisen.schritt(x) * h + 0.05 * luft.schritt(x);
  }
  final b = Bus(n)..mische(Probe.mono(p), 0, g: 0.5);
  for (final ab in const [6.0, 16.4]) {
    b.mische(_schlag(1.6, const [(71, 1, 0.8), (118, 0.7, 0.6), (203, 0.4, 0.4)]), _n(ab), g: 0.3);
  }
  return _inMono(b, -29);
}
