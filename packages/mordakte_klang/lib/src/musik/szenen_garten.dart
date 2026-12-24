part of 'szenen.dart';

// Mai auf Parzelle dreizehn: ein Tor, fünf Spaten, elf Minuten Stille und
// jemand, der es nicht eilig hat.

/// Draußen, zwischen Hecken: fast kein Raum.
Raum _draussen() => Raum.neu(0.32, vor: 0.012, dumpf: 0.85, samen: 3301);

/// Eine Angel, die lange keiner geölt hat: gleitet von [f0] nach [f1].
void _angel(Float64List p, KlangZufall z, double ab, double lang, double a, double f0, double f1, {double ruck = 34}) {
  final g1 = Filter.band(2.3 * (f0 + f1) / 2, q: 3.2), g2 = Filter.band(4.4 * (f0 + f1) / 2, q: 4), zittern = Wanderer(z, 11);
  var ph = z.naechste(), r = 0.0;
  for (var i = 0; i < _n(lang) && _n(ab) + i < p.length; i++) {
    final u = i / _n(lang), f = f0 + (f1 - f0) * weich(u) + 0.03 * f0 * zittern.schritt();
    ph += f / musikRate;
    r += ruck * (0.7 + 0.6 * u) / musikRate;
    final saege = 2 * (ph - ph.floorToDouble()) - 1, haften = 0.35 + 0.65 * math.pow(1 - (r - r.floorToDouble()), 2), x = saege * haften + 0.04 * z.rauschen();
    p[_n(ab) + i] += a * weich(u / 0.1) * weich((1 - u) / 0.2) * (0.16 * x + 0.8 * g1.schritt(x) + 0.42 * g2.schritt(x));
  }
}

/// Das Tor von Parzelle dreizehn: auf, und der Riegel sagt auch etwas.
Bus _gartentor(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _moden(p, z, 0.04, 0.22, const [(1240, 1, 0.09), (2870, 0.7, 0.06), (4300, 0.3, 0.03)]);
  _angel(p, z, 0.22, 0.95, 0.4, 410, 690);
  _angel(p, z, 1.3, 0.42, 0.26, 640, 470, ruck: 26);
  _stoss(p, z, 1.86, 0.3, 0.02, Filter.tief(320));
  _moden(p, z, 1.87, 0.12, const [(610, 1, 0.12), (1240, 0.6, 0.08)]);
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.4);
}

/// Eine Brennnessel mit sehr viel Wurzel: zieht, hält, gibt nach. Dann sitzt er.
Bus _nesselzug(KlangZufall z) {
  final p = Float64List(_n(2.7));
  for (var k = 0; k < 46; k++) {
    final u = k / 46;
    _stoss(p, z, 0.05 + 1.15 * u + 0.02 * z.naechste(), 0.05 + 0.2 * u * z.naechste(), 0.0016, Filter.band(1500 + 1400 * z.naechste(), q: 1.1));
  }
  _wusch(p, z, 0.05, 1.2, 0.09, Filter.band(2600, q: 0.6), ein: 0.8);
  _stoss(p, z, 1.27, 0.7, 0.012, Filter.band(520, q: 0.8));
  _wusch(p, z, 1.26, 0.3, 0.26, Filter.band(1900, q: 0.5), ein: 0.08);
  _stoss(p, z, 1.62, 1.0, 0.05, Filter.tief(170));
  for (var k = 0; k < 14; k++) {
    _stoss(p, z, 1.7 + 0.6 * z.naechste(), 0.08 * z.naechste(), 0.002, Filter.hoch(1900));
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Sechs Löffel in sechs Schüsseln. Dann noch einer. Dann keiner.
Bus _loeffelhalt(KlangZufall z) {
  final p = Float64List(_n(4.2));
  void loeffel(double t, double f, double a) {
    _moden(p, z, t, 0.16 * a, [(f, 1, 0.16), (f * 1.58, 0.6, 0.1), (f * 0.42, 0.5, 0.08)]);
  }

  for (var k = 0; k < 6; k++) {
    final f = 1700 + 260.0 * k, halt = k == 5 ? 2.5 : 1.35;
    for (var t = 0.05 + 0.11 * k; t < halt; t += 0.34 + 0.16 * z.naechste()) {
      loeffel(t, f * (0.985 + 0.03 * z.naechste()), 0.4 + 0.5 * z.naechste());
    }
  }
  loeffel(2.72, 3000, 0.35);
  return _raum(p, raum: _draussen(), hall: 0.18, nach: 0.5);
}

/// Eine Taschenlampe, dreimal an, dreimal aus.
Bus _lampedreimal(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (var k = 0; k < 3; k++) {
    for (final (dt, a) in const [(0.0, 1.0), (0.2, 0.7)]) {
      _stoss(p, z, 0.05 + 0.55 * k + dt, 0.35 * a, 0.0013, Filter.band(2500, q: 1));
      _moden(p, z, 0.05 + 0.55 * k + dt, 0.12 * a, const [(1720, 1, 0.03), (3900, 0.6, 0.02)]);
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.3);
}

/// Ein Spaten in guter Erde, und was Tarek daran nicht mag.
Bus _spatenerde(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _wusch(p, z, 0.05, 0.42, 0.6, Filter.band(1500, q: 0.45), ein: 0.12);
  _moden(p, z, 0.06, 0.1, const [(1480, 1, 0.16), (2630, 0.7, 0.12), (4110, 0.4, 0.08)]);
  _stoss(p, z, 0.07, 0.5, 0.03, Filter.tief(260));
  for (var k = 0; k < 30; k++) {
    _stoss(p, z, 0.08 + 0.36 * z.naechste(), 0.22 * z.naechste(), 0.0015, Filter.band(2200 + 2000 * z.naechste(), q: 1));
  }
  _wusch(p, z, 1.0, 0.3, 0.18, Filter.band(800, q: 0.6), ein: 0.4);
  _stoss(p, z, 1.42, 0.9, 0.04, Filter.tief(230));
  for (var k = 0; k < 26; k++) {
    _stoss(p, z, 1.43 + 0.55 * math.pow(z.naechste(), 1.6), 0.16 * z.naechste(), 0.003, Filter.band(500 + 900 * z.naechste(), q: 0.9));
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Es fängt in einer Schüssel an. Dann der Zweite, dann die Dritte hinter der
/// Hand, dann der Vierte, und dann alle auf einmal, nach zwölf Jahren.
Bus _elfminuten(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false), schuessel = Bus(b.n, ring: false), hand = Bus(b.n, ring: false);
  schuessel.mische(gelaechter(z, 128, 4), _n(0.05), g: 0.5, lage: -0.3);
  schuessel.filtere([() => Filter.band(640, q: 1.4)]);
  b.addiere(schuessel, 1.6);
  b
    ..mische(gelaechter(z, 122, 6), _n(1.1), g: 0.34, lage: -0.3)
    ..mische(gelaechter(z, 98, 7), _n(1.55), g: 0.34, lage: 0.25);
  hand
    ..mische(gelaechter(z, 216, 6), _n(2.1), g: 0.3, lage: 0.5)
    ..filtere([() => Filter.tief(1100)]);
  b.addiere(hand, 1.3);
  for (final (ab, f, zahl, g, lage) in const [(2.6, 176.0, 7, 0.3, -0.6), (3.0, 126.0, 8, 0.36, -0.3), (3.2, 101.0, 8, 0.34, 0.25), (3.5, 228.0, 7, 0.32, 0.5), (4.1, 182.0, 6, 0.26, -0.6), (4.5, 96.0, 6, 0.24, 0.25), (4.7, 219.0, 5, 0.2, 0.5), (5.5, 130.0, 3, 0.16, -0.3)]) {
    b.mische(gelaechter(z, f, zahl), _n(ab), g: g, lage: lage);
  }
  b.addiere(_draussen().hall(b), 0.14);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Rüdiger lacht. Es klingt wie ein Tor, das zwölf Jahre lang keiner geölt hat.
Bus _torlachen(KlangZufall z) {
  final p = Float64List(_n(3.6));
  // Erst klemmt es.
  _angel(p, z, 0.05, 0.5, 0.18, 240, 262, ruck: 16);
  for (final (k, t) in const [0.85, 1.08, 1.3, 1.53, 1.77, 2.04].indexed) {
    _angel(p, z, t, 0.17, 0.36 - 0.03 * k, 330 - 14.0 * k, 250 - 12.0 * k, ruck: 40);
  }
  final b = _raum(p, raum: _draussen(), hall: 0.14, nach: 0.5);
  // Und darunter sitzt wirklich ein Mann.
  b.mische(gelaechter(KlangZufall(3302), 82, 7), _n(0.86), g: 0.5);
  return b..blende(ein: 0.001, aus: 0.4);
}

/// Vier Beine, ein Panzer, langes Gras. Er hat Zeit.
Bus _albertgeht(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (var k = 0; k < 7; k++) {
    final t = 0.08 + 0.84 * k + 0.08 * z.naechste();
    _wusch(p, z, t, 0.34, 0.16, Filter.band(2100, q: 0.7), ein: 0.35);
    _stoss(p, z, t + 0.02, 0.12, 0.012, Filter.band(420, q: 0.9));
    // Der Panzer schleift hinterher.
    _wusch(p, z, t + 0.3, 0.4, 0.09, Filter.band(780, q: 0.8), ein: 0.5);
    for (var m = 0; m < 5; m++) {
      _stoss(p, z, t + 0.5 * z.naechste(), 0.07 * z.naechste(), 0.0013, Filter.hoch(2900));
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.08, nach: 0.3);
}

/// Ein Biss, kauen, kauen, kauen. Und dann die nächste.
Bus _knabbert(KlangZufall z) {
  final p = Float64List(_n(5.4));
  void biss(double t, double a) {
    _stoss(p, z, t, 0.4 * a, 0.006, Filter.band(950, q: 0.9));
    for (var m = 0; m < 6; m++) {
      _stoss(p, z, t + 0.05 * z.naechste(), 0.2 * a * z.naechste(), 0.0016, Filter.band(1900 + 1700 * z.naechste(), q: 1.2));
    }
  }

  for (final ab in const [0.06, 2.85]) {
    biss(ab, 1);
    for (var k = 0; k < 6; k++) {
      biss(ab + 0.42 + 0.31 * k + 0.03 * z.naechste(), 0.42);
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.06, nach: 0.3);
}

/// Zwei Fingerspitzen auf einem Panzer: guten Tag.
Bus _panzer(KlangZufall z) {
  final p = Float64List(_n(1.0));
  for (final (t, a) in const [(0.05, 1.0), (0.34, 0.9)]) {
    _moden(p, z, t, 0.34 * a, const [(395, 1, 0.07), (930, 0.6, 0.045), (1710, 0.3, 0.025)]);
    _stoss(p, z, t, 0.2 * a, 0.003, Filter.band(1400, q: 0.8));
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.3);
}

/// Ein nasser Kuss: Ein Karpfen wechselt die Wohnung.
Bus _karpfenkuss(KlangZufall z) {
  final p = Float64List(_n(3.8));
  var ph = 0.0;
  for (var i = 0; i < _n(0.16); i++) {
    final s = i / musikRate;
    ph += (210 + 900 * math.pow(s / 0.16, 2)) / musikRate;
    p[_n(0.06) + i] += 0.6 * math.sin(zweiPi * ph) * weich(s / 0.01) * weich((0.16 - s) / 0.03);
  }
  _stoss(p, z, 0.22, 0.5, 0.004, Filter.band(1600, q: 0.9));
  _wusch(p, z, 0.24, 0.9, 0.42, Filter.band(720, q: 0.5), ein: 0.06);
  _wusch(p, z, 0.3, 1.5, 0.09, Filter.band(2600, q: 0.5), ein: 0.1);
  for (var k = 0; k < 16; k++) {
    final t = 0.4 + 2.8 * math.pow(z.naechste(), 1.4), f = 380 + 700 * z.naechste();
    var q = 0.0;
    for (var i = 0; i < _n(0.06); i++) {
      final s = i / musikRate;
      q += f * (1 + 1.3 * s / 0.06) / musikRate;
      p[_n(t) + i] += 0.16 * (1 - t / 3.6) * math.sin(zweiPi * q) * weich(s / 0.003) * math.exp(-s / 0.016);
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.14, nach: 0.5);
}

/// Ein Ruf mit offenem Mund: hinauf, halten, hinunter.
Probe _hurra(KlangZufall z, double f, double lang, {double mund = 780}) {
  final p = Float64List(_n(lang + 0.1)), s = Schwinger(z.naechste()), a = Filter.band(mund, q: 4), b = Filter.band(1.65 * mund, q: 5), c = Filter.band(2700, q: 3), luft = Filter.band(1900, q: 0.6), wand = Wanderer(z, 6);
  for (var i = 0; i < _n(lang); i++) {
    final u = i / _n(lang), hoehe = f * (0.82 + 0.3 * weich(u / 0.22) - 0.22 * weich((u - 0.6) / 0.4)) * (1 + 0.012 * wand.schritt()), t = s.saege(hoehe), x = z.rauschen();
    p[i] = weich(u / 0.06) * weich((1 - u) / 0.25) * (a.schritt(t) + 0.6 * b.schritt(t) + 0.25 * c.schritt(t) + 0.12 * luft.schritt(x));
  }
  return Probe.mono(p);
}

/// Erst sagt keiner etwas. Dann jubeln acht Leute, und ein Kind hört nicht auf.
Bus _vereinsjubel(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false);
  const leute = [(118.0, -0.5), (104.0, 0.4), (236.0, 0.65), (262.0, -0.75), (148.0, -0.2), (92.0, 0.1), (247.0, 0.3), (352.0, -0.05)];
  for (final (k, (f, lage)) in leute.indexed) {
    var t = 0.04 + 0.09 * k * z.naechste();
    for (var m = 0; m < (k == 7 ? 5 : 3); m++) {
      final lang = 0.7 + 0.55 * z.naechste();
      b.mische(_hurra(z, f * (1.35 + 0.25 * z.naechste()), lang, mund: 700 + (f > 200 ? 220 : 0) + 120 * z.naechste()), _n(t), g: 0.2 * (1 - 0.16 * m), lage: lage);
      t += lang + 0.12 + 0.25 * z.naechste();
    }
  }
  saalKlatscht(b, z, 0.5, 4.6, leute: 7, g: 0.5, an: 0.6, aus: 1.4);
  b.addiere(_draussen().hall(b), 0.16);
  return b..blende(ein: 0.001, aus: 0.9);
}

/// Eine Stoppuhr, die seit fast dreizehn Jahren läuft, und ein Daumen.
Bus _stoppuhraus(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 15; k++) {
    final t = 0.1 + 0.2 * k;
    _stoss(p, z, t, k.isEven ? 0.13 : 0.09, 0.0009, Filter.band(k.isEven ? 5000 : 4300, q: 1.6));
    _moden(p, z, t, k.isEven ? 0.07 : 0.05, [(k.isEven ? 5600 : 4900, 1, 0.022), (2100, 0.4, 0.02)]);
  }
  _stoss(p, z, 3.12, 0.4, 0.0014, Filter.band(3300, q: 1));
  _moden(p, z, 3.12, 0.3, const [(2650, 1, 0.07), (4300, 0.6, 0.05)]);
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.6);
}

/// Was Konrad gepfiffen hat, wenn er froh war.
const _konradsweise = [(67, 1.0), (71, 0.5), (74, 0.5), (76, 1.0), (74, 1.0), (72, 0.5), (71, 0.5), (69, 1.0), (74, 2.2)];

/// Zwei Tage lang hat er den Zaun gestrichen und gepfiffen.
Bus _konradpfeift(KlangZufall z) {
  final p = _gepfiffen(z, _konradsweise, 0.44), b = Float64List(p.length + _n(0.5));
  b.setAll(0, p);
  // Der Pinsel geht mit.
  for (var k = 0; k < 4; k++) {
    _wusch(b, z, 0.05 + 0.88 * k, 0.6, 0.05, Filter.band(1300, q: 0.7), ein: 0.4);
  }
  return _raum(b, raum: _draussen(), hall: 0.25, nach: 0.6);
}

/// Eine Glocke am Gartentor. Er hat geklingelt, wenn er wütend war.
Bus _gartenglocke(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (final (t, a) in const [(0.03, 1.0), (0.2, 0.8), (0.38, 1.0), (0.55, 0.75), (0.74, 0.9)]) {
    _moden(p, z, t, 0.13 * a, const [(1180, 1, 1.3), (1191, 0.5, 1.1), (2840, 0.7, 0.6), (4630, 0.35, 0.3), (590, 0.3, 0.9)]);
    _stoss(p, z, t, 0.12 * a, 0.001, Filter.hoch(3000));
  }
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.8);
}

/// Die Bienen, bevor es kalt wird: [halb] Halbtöne über dem, was sie sonst singen.
Bus _volk(KlangZufall z, double dauer, double Function(double s) halb) {
  final p = Float64List(_n(dauer));
  for (var k = 0; k < 14; k++) {
    final f = 208 + 16 * z.naechste(), wand = Wanderer(z, 3);
    var ph = z.naechste();
    for (var i = 0; i < p.length; i++) {
      ph += f * math.pow(2, halb(i / musikRate) / 12) * (1 + 0.012 * wand.schritt()) / musikRate;
      final w = zweiPi * ph;
      p[i] += 0.03 * (math.sin(w) + 0.5 * math.sin(2 * w) + 0.3 * math.sin(3 * w) + 0.14 * math.sin(5 * w));
    }
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.4) * weich((dauer - s) / 0.9);
  }
  return _raum(p, raum: _draussen(), hall: 0.06, nach: 0.3);
}

/// Ein halber Ton höher als gestern, und sie wissen, warum.
Bus _bienenhoch(KlangZufall z) => _volk(z, 4.4, (s) => weich((s - 1.4) / 1.0));

/// Sie sind wieder unten. Der Frost ist vorbei.
Bus _bienentief(KlangZufall z) => _volk(z, 4.4, (s) => 1 - weich((s - 1.4) / 1.2));

/// Die Linie vier an der letzten Haltestelle: Sie wendet, quietscht in der
/// Kurve, klingelt einmal und fährt wieder los.
Bus _wendeschleife(KlangZufall z) {
  const ende = 7.4;
  final p = Float64List(_n(ende)), rollen = Filter.tief(170, q: 0.7);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, faehrt = 0.6 + 0.4 * math.cos(zweiPi * (s - 3.6) / 7.2 + math.pi), n = z.rauschen();
    ph += (120 + 90 * weich((s - 4.6) / 2.2)) / musikRate;
    p[i] = weich(s / 0.8) * weich((ende - s) / 1.6) * faehrt * (0.8 * rollen.schritt(n) + 0.02 * math.sin(zweiPi * ph) + 0.012 * math.sin(3 * zweiPi * ph));
  }
  _angel(p, z, 1.0, 1.5, 0.05, 1180, 1290, ruck: 9);
  _angel(p, z, 2.7, 1.1, 0.035, 1320, 1240, ruck: 9);
  _moden(p, z, 4.5, 0.05, const [(1130, 1, 0.8), (1143, 0.4, 0.7), (2710, 0.7, 0.45), (4420, 0.35, 0.22)]);
  // Man hört sie über acht Gärten hinweg.
  final fern = Filter.tief(1900);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.04, dumpf: 0.7, samen: 3303), hall: 0.4, nach: 0.8);
}

/// Eine Keksdose mit acht Tütchen Samen darin.
Bus _samendose(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (final (ab, lang) in const [(0.04, 0.4), (0.6, 0.3), (1.05, 0.5)]) {
    for (var k = 0; k < 40; k++) {
      _stoss(p, z, ab + lang * z.naechste(), 0.14 * z.naechste(), 0.0011, Filter.band(3600 + 2600 * z.naechste(), q: 1.2));
    }
    _moden(p, z, ab, 0.05, const [(720, 1, 0.12), (1610, 0.7, 0.1), (2480, 0.4, 0.07)]);
    _wusch(p, z, ab, lang, 0.08, Filter.band(2400, q: 0.6), ein: 0.3);
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Eine flache Kiste aus einem Loch: Erde rutscht, der Deckel geht auf, Stroh.
Bus _strohkiste(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 24; k++) {
    _stoss(p, z, 0.05 + 0.6 * z.naechste(), 0.18 * z.naechste(), 0.003, Filter.band(500 + 1000 * z.naechste(), q: 0.9));
  }
  _moden(p, z, 0.75, 0.26, const [(210, 1, 0.09), (480, 0.6, 0.06), (890, 0.3, 0.04)]);
  _knarzt(p, z, 1.05, 0.6, 60, 0.8, f: 540);
  for (var t = 1.8; t < 3.0; t += 0.012 + 0.03 * z.naechste()) {
    _stoss(p, z, t, 0.12 * z.naechste() * math.sin(math.pi * (t - 1.8) / 1.2), 0.0014, Filter.hoch(2600 + 1500 * z.naechste()));
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Swantje tippt. Den Punkt schlägt sie so fest an, dass er ein Loch macht.
Bus _punktloch(KlangZufall z) {
  final b = Bus(_n(3.6), ring: false);
  for (final (k, t) in const [0.05, 0.19, 0.31, 0.46, 0.58, 0.72, 0.84, 1.02, 1.14, 1.27, 1.41, 1.53].indexed) {
    b.mische(schreibtaste(440, 0.2, 0.42 + 0.1 * (k % 3), z), _n(t), g: 0.7);
  }
  b.mische(schreibtaste(330, 0.3, 1, z), _n(2.15), g: 1.5);
  final p = Float64List(b.n);
  _stoss(p, z, 2.155, 0.6, 0.008, Filter.tief(420));
  _stoss(p, z, 2.16, 0.4, 0.0012, Filter.band(3200, q: 0.9));
  b.mische(Probe.mono(p), 0);
  b.addiere(Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 3304).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Jemand schneidet eine Tür in die Stille: Am anderen Ende stellt jemand eine
/// Tasse ab.
Bus _tassefern(KlangZufall z) {
  final p = Float64List(_n(1.6));
  _moden(p, z, 0.12, 0.3, const [(1420, 1, 0.12), (2610, 0.7, 0.08), (3300, 0.4, 0.05)]);
  _moden(p, z, 0.2, 0.12, const [(1420, 1, 0.08), (2610, 0.7, 0.06)]);
  final a = Filter.band(1500, q: 0.6), hoch = Filter.hoch(380), tief = Filter.tief(3200);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = tief.schritt(hoch.schritt(math.atan(2 * p[i]))) + 0.012 * a.schritt(z.rauschen()) * weich(s / 0.05) * weich((1.6 - s) / 0.3);
  }
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.8, samen: 3305), hall: 0.05, nach: 0.2);
}
