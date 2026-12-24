part of 'atmosphaeren.dart';

// Das Freibad Lerchenfeld: laut, dann so still wie sonst nur im Februar, und am
// Abend gemütlich. Dazu, was die Stille stört, solange es an ist.

/// Jemand ruft über das Wasser. Man versteht nur, dass es Spaß macht.
void _badruf(Bus b, KlangZufall z, double ab, double f, double g, double lage, {int art = 0}) {
  final silben = switch (art) {
    0 => const [(1.0, 0.16), (1.32, 0.42)],
    1 => const [(1.25, 0.6)],
    2 => const [(1.1, 0.13), (1.1, 0.13), (1.4, 0.3)],
    _ => const [(1.35, 0.22), (1.05, 0.3)],
  };
  var t = ab;
  for (final (h, l) in silben) {
    b.mische(_silbe(z, f * h, l, 760 + 260 * z.naechste(), 1700 + 700 * z.naechste(), biege: 0.07, rau: 0.08), _n(t), g: g, lage: lage);
    t += l + 0.02;
  }
}

/// Einer springt. Von Weitem ist es nur ein dumpfer Schlag mit Schaum.
void _badsprung(Bus b, KlangZufall z, double ab, double g, double lage, {double gross = 1}) {
  b.mische(_schlag(0.4, [(74 / gross, 1, 0.16), (128 / gross, 0.5, 0.1)]), _n(ab), g: g, lage: lage);
  b.mische(_wisch(z, 0.9, Filter.band(820 / gross, q: 0.4), ein: 0.03, tau: 0.2), _n(ab), g: 1.1 * g, lage: lage);
  b.mische(_wisch(z, 1.2, Filter.band(3000, q: 0.4), ein: 0.08, tau: 0.32), _n(ab + 0.05), g: 0.42 * g, lage: lage);
  for (var k = 0; k < 7; k++) {
    b.mische(_pfuetze(z), _n(ab + 0.25 + 0.8 * z.naechste()), g: 0.35 * g * z.naechste(), lage: lage);
  }
}

/// Ein Samstag im Juli, dreiunddreißig Grad: Kinder, Wasser, nackte Füße auf
/// Stein, irgendwo ein Ball, und die Pumpen brummen unter allem mit.
Bus atmoFreibad() {
  final n = _n(58), z = KlangZufall(4301), wind = RingKurve(z, n, 8), laut = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.band(700, q: 0.35), () => Filter.hoch(90)], gleich: 0.25, huelle: (i) => 0.075 * (0.7 + 0.5 * laut.bei(i)));
  // Drei große Kastanien.
  b.addiere(_bett(n, z, [() => Filter.band(2900, q: 0.4), () => Filter.tief(7000)], gleich: 0.15, huelle: (i) => 0.05 * math.pow(wind.bei(i), 1.7)));
  // Das Wasser schwappt über die Kante und durch das Gitter zurück.
  for (final t in _zeiten(z, 0.3, 57, 0.55, streuung: 0.8)) {
    b.mische(_pfuetze(z), _n(t), g: 0.03 + 0.04 * z.naechste(), lage: 0.7 * z.rauschen());
  }
  final weit = Bus(n), nah = Bus(n);
  // Hundert Unterhaltungen, von denen keine wichtig ist.
  for (var k = 0; k < 46; k++) {
    final lang = 2.0 + 4 * z.naechste();
    weit.mische(murmeln(z, lang, z.naechste() < 0.45 ? 110 + 40 * z.naechste() : 200 + 150 * z.naechste()), _n((57 - lang) * z.naechste()), g: 0.035 + 0.03 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  for (var t = 0.4; t < 56; t += 0.5 + 1.1 * z.naechste()) {
    _badruf(weit, z, t, 330 + 260 * z.naechste(), 0.045 + 0.055 * math.pow(z.naechste(), 2), 0.95 * z.rauschen(), art: (4 * z.naechste()).floor());
  }
  for (final (ab, g, lage, gross) in const [(2.2, 0.16, 0.6, 1.0), (7.9, 0.1, 0.75, 1.3), (13.4, 0.2, 0.5, 0.9), (19.0, 0.12, -0.3, 0.8), (24.8, 0.19, 0.65, 1.1), (31.6, 0.1, -0.5, 0.7), (37.1, 0.22, 0.55, 1.2), (43.7, 0.13, 0.7, 1.0), (50.3, 0.17, 0.45, 0.9), (54.6, 0.09, -0.2, 0.8)]) {
    _badsprung(weit, z, ab, g, lage, gross: gross);
  }
  // Nasse Füße, erst schnell, dann ermahnt.
  for (final (ab, zahl, von, nach) in const [(5.0, 11, -0.9, 0.5), (22.0, 9, 0.8, -0.4), (40.2, 12, -0.6, 0.9)]) {
    for (var k = 0; k < zahl; k++) {
      final u = k / zahl, t = ab + (k < zahl * 0.6 ? 0.21 * k : 0.21 * zahl * 0.6 + 0.4 * (k - zahl * 0.6));
      nah.mische(_wisch(z, 0.1, Filter.band(1150 + 400 * z.naechste(), q: 0.7), ein: 0.002, tau: 0.014), _n(t), g: 0.075, lage: von + (nach - von) * u);
    }
  }
  // Ein Wasserball: Er klingt nach nichts, und das mit Nachdruck.
  for (final (ab, lage) in const [(10.4, -0.5), (11.6, -0.1), (12.9, -0.55), (33.8, -0.4), (35.0, -0.05)]) {
    nah.mische(_schlag(0.3, const [(196, 1, 0.09), (402, 0.5, 0.05)]), _n(ab), g: 0.075, lage: lage);
  }
  _lachen(weit, z, 16.4, 420, 0.07, -0.6);
  _lachen(weit, z, 29.0, 360, 0.06, 0.3);
  _lachen(weit, z, 46.8, 460, 0.075, -0.2);
  _segler(weit, z, 26.0, 0.018, -0.7, 0.8, zahl: 5);
  _segler(weit, z, 48.6, 0.014, 0.8, -0.5);
  // Die Pumpen. Man hört sie erst, wenn sie aus sind.
  final pumpe = Float64List(n);
  for (final (f, a) in const [(49.0, 0.024), (98.0, 0.03), (147.0, 0.014), (196.0, 0.008)]) {
    // Ganze Schwingungen je Schleife, sonst knackt die Naht.
    final g = (f * n / musikRate).round() * musikRate / n;
    for (var i = 0; i < n; i++) {
      pumpe[i] += a * math.sin(zweiPi * g * i / musikRate);
    }
  }
  b.mische(Probe.mono(pumpe), 0, g: 0.7, lage: -0.2);
  b.addiere(nah, 0.9);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.2, vor: 0.07, dumpf: 0.62, samen: 4302).hall(weit..addiere(nah, 0.4)), 0.55);
  return _fertig(b, -29);
}

/// Dreihundert Leute sind still. Keine Pumpe, keine Fritteuse, kein Wort. Man
/// hört die Kastanien, das Wasser, das sich hinlegt, eine Leine am Mast, und wie
/// weit oben jemand sehr Kleines einen Fuß vor den anderen setzt.
Bus atmoFreibadstill() {
  final n = _n(52), z = KlangZufall(4309), wind = RingKurve(z, n, 6), blatt = RingKurve(z, n, 40);
  final b = _bett(n, z, [() => Filter.tief(380), () => Filter.hoch(60)], gleich: 0.3, huelle: (i) => 0.05 * (0.4 + 0.7 * wind.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(3000, q: 0.45), () => Filter.tief(7500)], gleich: 0.15, huelle: (i) => 0.075 * math.pow(wind.bei(i), 1.6) * (0.55 + 0.45 * blatt.bei(i))));
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.8, 51, 2.7, streuung: 0.8)) {
    nah.mische(_wisch(z, 0.7, Filter.band(440, q: 0.9), ein: 0.12, tau: 0.16), _n(t), g: 0.035, lage: 0.6 * z.rauschen());
    nah.mische(_pfuetze(z), _n(t + 0.2), g: 0.035 + 0.025 * z.naechste(), lage: 0.6 * z.rauschen());
  }
  // Die Fahnenleine schlägt an den Mast, wenn sie daran denkt.
  for (final ab in const [4.6, 5.5, 18.2, 19.6, 20.2, 33.9, 46.0, 46.7]) {
    weit.mische(_schlag(1.1, const [(610, 0.7, 0.5), (1540, 0.5, 0.36), (2890, 0.25, 0.2)]), _n(ab), g: 0.022, lage: 0.7);
  }
  // Jemand hätte fast gehustet. Ein Liegestuhl denkt an früher.
  nah.mische(_knarren(z, 0.5, 340), _n(12.4), g: 0.03, lage: -0.7);
  nah.mische(_knarren(z, 0.4, 420), _n(39.6), g: 0.024, lage: 0.4);
  nah.mische(_wisch(z, 0.4, Filter.band(2600, q: 0.5), ein: 0.1, tau: 0.1), _n(27.2), g: 0.03, lage: -0.3);
  // Oben: Krallen auf warmem Beton.
  for (final (ab, a) in const [(8.8, 1.0), (9.15, 0.9), (22.9, 0.9), (23.3, 1.0), (23.6, 0.7), (41.8, 1.0), (42.3, 0.9)]) {
    weit.mische(_schlag(0.05, const [(2700, 1, 0.01), (4100, 0.5, 0.007)]), _n(ab), g: 0.02 * a, lage: 0.15);
  }
  _segler(weit, z, 30.5, 0.009, -0.8, 0.4, zahl: 3);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.6, vor: 0.08, dumpf: 0.6, samen: 4310).hall(weit..addiere(nah, 0.4)), 0.6);
  return _fertig(b, -37);
}

/// Halb neun. Die Laternen sind an, die Grillen auch, und wer jetzt noch ins
/// Wasser geht, tut es langsam.
Bus atmoFreibadabend() {
  const dauer = 54.0;
  final n = _n(dauer), z = KlangZufall(4317), hauch = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(520), () => Filter.hoch(70)], gleich: 0.3, huelle: (i) => 0.06 * (0.5 + 0.6 * hauch.bei(i)));
  _grillen(b, z, dauer, const [(4300.0, 0.7, -0.8, 0.010), (4650.0, 0.86, 0.75, 0.008), (4050.0, 1.0, 0.2, 0.005)]);
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.5, 53, 1.3, streuung: 0.8)) {
    nah.mische(_pfuetze(z), _n(t), g: 0.03 + 0.035 * z.naechste(), lage: 0.7 * z.rauschen());
  }
  // Einer schwimmt eine Bahn, auf dem Rücken.
  for (var k = 0; k < 12; k++) {
    final t = 9.0 + 1.7 * k;
    nah.mische(_wisch(z, 0.9, Filter.band(560, q: 0.5), ein: 0.2, tau: 0.22), _n(t), g: 0.085, lage: -0.8 + 0.14 * k);
    nah.mische(_pfuetze(z), _n(t + 0.5), g: 0.05, lage: -0.8 + 0.14 * k);
  }
  for (var k = 0; k < 15; k++) {
    final lang = 2.4 + 4 * z.naechste();
    weit.mische(murmeln(z, lang, z.naechste() < 0.5 ? 108 + 40 * z.naechste() : 190 + 70 * z.naechste()), _n((dauer - 1 - lang) * z.naechste()), g: 0.03 + 0.025 * z.naechste(), lage: 0.9 * z.rauschen());
  }
  _lachen(weit, z, 14.2, 210, 0.07, 0.5);
  _lachen(weit, z, 36.5, 170, 0.06, -0.6);
  _badruf(weit, z, 22.6, 420, 0.05, 0.6);
  _badsprung(weit, z, 23.7, 0.11, 0.6);
  _badsprung(weit, z, 47.2, 0.08, 0.5, gross: 0.8);
  // Gläser unter der Kastanie.
  for (final (ab, f) in const [(6.4, 2300.0), (6.5, 2620.0), (29.8, 2450.0), (43.1, 2300.0), (43.25, 2700.0)]) {
    weit.mische(_schlag(0.7, [(f, 1, 0.3), (2.7 * f, 0.4, 0.14)]), _n(ab), g: 0.018, lage: -0.45);
  }
  _amsel(weit, z, 2.4, 1500, 0.03, -0.7);
  _amsel(weit, z, 33.0, 1500, 0.022, -0.7, halb: true);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.5, vor: 0.07, dumpf: 0.6, samen: 4318).hall(weit..addiere(nah, 0.4)), 0.55);
  return _fertig(b, -32);
}

/// Unter der Kasse, unter der Wiese: drei Pumpen in einem einzigen, zufriedenen Ton.
Bus quellePumpen() {
  final n = _n(16), z = KlangZufall(4325), b = Bus(n), p = Float64List(n), puls = RingKurve(z, n, 9), wasser = Filter.band(480, q: 0.7);
  double ganz(double f) => (f * n / musikRate).round() * musikRate / n;
  for (final (f, a) in const [(49.0, 0.8), (98.0, 1.0), (98.6, 0.5), (147.0, 0.45), (196.0, 0.3), (294.0, 0.14), (441.0, 0.06)]) {
    final g = ganz(f);
    for (var i = 0; i < n; i++) {
      p[i] += 0.2 * a * math.sin(zweiPi * g * i / musikRate);
    }
  }
  for (var i = 0; i < n; i++) {
    p[i] += 0.16 * (0.6 + 0.7 * puls.bei(i)) * wasser.schritt(z.rauschen());
  }
  b.mische(Probe.mono(p), 0);
  return _inMono(b, -26);
}

/// Die Fritteuse: ein kleines Gewitter mit Kartoffeln.
Bus quelleFritteuse() {
  final n = _n(18), z = KlangZufall(4331), hitze = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.band(3300, q: 0.35)], gleich: 1, rosa: false, huelle: (i) => 0.13 * (0.55 + 0.6 * hitze.bei(i)));
  _tropfen(b, z, jeSekunde: 60, fMin: 1500, fMax: 6500, staerke: 0.2, t60: 0.006, haerte: 3);
  for (final ab in const [6.1, 6.35, 14.8]) {
    b.mische(_schlag(0.4, const [(980, 1, 0.12), (1770, 0.8, 0.16), (2930, 0.5, 0.1)]), _n(ab), g: 0.14);
  }
  return _inMono(b, -29);
}

/// Die Haube, unter der zwei Schwestern sitzen wie zwei Pusteblumen.
Bus quelleHaartrockner() {
  final n = _n(14), z = KlangZufall(4337), zug = RingKurve(z, n, 11), p = Float64List(n), rohr = Filter.band(560, q: 2.2), luft = Filter.band(1300, q: 0.5);
  final g = (420.0 * n / musikRate).round() * musikRate / n;
  for (var i = 0; i < n; i++) {
    final r = z.rauschen(), w = zweiPi * g * i / musikRate;
    p[i] = (0.75 + 0.3 * zug.bei(i)) * (0.34 * luft.schritt(r) + 0.2 * rohr.schritt(r)) + 0.035 * math.sin(w) + 0.02 * math.sin(3 * w);
  }
  final b = Bus(n)..mische(Probe.mono(p), 0);
  return _inMono(b, -28);
}

/// Der Wasserpilz: ein Schirm aus Regen, und darunter quietscht jemand.
Bus quelleWasserpilz() {
  final n = _n(22), z = KlangZufall(4343), schirm = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.band(1500, q: 0.35), () => Filter.hoch(300)], gleich: 1, huelle: (i) => 0.22 * (0.75 + 0.3 * schirm.bei(i)));
  _tropfen(b, z, jeSekunde: 44, fMin: 500, fMax: 2600, staerke: 0.16, t60: 0.02);
  for (final (ab, f, art) in const [(3.0, 520.0, 1), (9.4, 610.0, 2), (15.8, 480.0, 0)]) {
    _badruf(b, z, ab, f, 0.12, 0, art: art);
  }
  _lachen(b, z, 10.4, 540, 0.12, 0);
  return _inMono(b, -29);
}
