part of 'szenen.dart';

// Die Schokoladenfabrik Bonbonneur in der Nacht auf Nikolaus: ein altes Ventil, eine Pfeife, ein Boden aus Schokolade,
// ein sehr gutes Gebiss und ein Schwein, von dem alle wissen.

/// Der Flur zwischen den Sälen: Fliesen, Messingrohre, eine lange Wand.
Raum _fabrikflur(int samen) => Raum.neu(1.7, vor: 0.02, dumpf: 0.5, samen: samen);

/// Der Gießsaal: viel Kupfer, viel Platz.
Raum _giesssaal(int samen) => Raum.neu(1.3, vor: 0.016, dumpf: 0.42, samen: samen);

/// Dünnes Porzellan stößt an Porzellan.
void _porzellan(Float64List p, KlangZufall z, double t, double a, {double hoch = 1}) {
  _stoss(p, z, t, 0.1 * a, 0.0009, Filter.hoch(4600));
  _moden(p, z, t, 0.2 * a, [(2140 * hoch, 1, 0.24), (3470 * hoch, 0.8, 0.17), (5230 * hoch, 0.5, 0.1), (7900 * hoch, 0.25, 0.06)]);
}

/// Eine dünne, spröde Schicht gibt nach: ein paar sehr kurze Risse dicht hintereinander.
void _knackt(Float64List p, KlangZufall z, double t, double a, {double hell = 1, int risse = 5, double lang = 0.05}) {
  for (var k = 0; k < risse; k++) {
    final ab = t + lang * math.pow(z.naechste(), 1.6), g = a * (k == 0 ? 1.0 : 0.3 + 0.5 * z.naechste());
    _stoss(p, z, ab, 0.8 * g, 0.0011, Filter.band((2300 + 1500 * z.naechste()) * hell, q: 0.8));
    _moden(p, z, ab, 0.18 * g, [(930 * hell, 1, 0.022), (1850 * hell, 0.8, 0.016), (3300 * hell, 0.5, 0.01)]);
  }
}

/// Ein Heizungsrohr, an das jemand mit dem Knöchel klopft.
void _rohrpoch(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.4 * a, 0.004, Filter.band(620 * f, q: 0.8));
  _moden(p, z, t, 0.34 * a, [(212 * f, 1, 0.2), (534 * f, 0.8, 0.17), (1010 * f, 0.5, 0.12), (1660 * f, 0.3, 0.08)]);
}

/// Eine leere Kakaodose aus Blech.
void _blechdose(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.5 * a, 0.0025, Filter.band(2100 * f, q: 0.6));
  _moden(p, z, t, 0.26 * a, [(382 * f, 1, 0.16), (905 * f, 0.9, 0.13), (1490 * f, 0.6, 0.1), (2580 * f, 0.4, 0.07), (4100 * f, 0.2, 0.04)]);
}

/// „Oink“, aber zufrieden.
void _grunzt(Float64List p, KlangZufall z, double ab, double dauer, double f, double a) {
  final s = Schwinger(z.naechste()), kehle = Filter.band(420, q: 1.3), nase = Filter.band(1080, q: 1.6), rau = Wanderer(z, 60);
  for (var i = 0, n = _n(dauer); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, x = s.saege(f * (1.12 - 0.3 * u + 0.1 * rau.schritt())) * (0.62 + 0.38 * math.sin(zweiPi * 27 * i / musikRate)) + 0.3 * z.rauschen();
    p[_n(ab) + i] += a * (kehle.schritt(x) + 0.5 * nase.schritt(x)) * weich(u / 0.12) * math.pow(1 - u, 0.7);
  }
}

/// Weit hinten im Haus knallt das alte Ventil, und die Etagere auf dem Tisch erschrickt.
Bus _ventilknall(KlangZufall z) {
  final fern = Float64List(_n(2.6));
  _stoss(fern, z, 0.02, 1.3, 0.05, Filter.tief(310));
  _stoss(fern, z, 0.02, 0.5, 0.012, Filter.band(900, q: 0.6));
  _moden(fern, z, 0.02, 0.5, const [(74, 1, 0.5), (131, 0.9, 0.42), (287, 0.6, 0.34), (466, 0.4, 0.26)]);
  _wusch(fern, z, 0.1, 2.4, 0.16, Filter.band(2600, q: 0.4), ein: 0.12);
  final b = _raum(fern, raum: _fabrikflur(4301), hall: 0.55, nach: 1.0), nah = Float64List(_n(1.5));
  for (var k = 0; k < 16; k++) {
    final u = k / 16;
    _porzellan(nah, z, 0.02 + 0.05 * k + 0.03 * z.naechste(), (1 - u) * (0.5 + 0.5 * z.naechste()), hoch: 0.9 + 0.35 * z.naechste());
  }
  b.mische(Probe.mono(nah), _n(0.16), g: 0.55, lage: 0.25);
  return b;
}

/// Nebelregel: Die Dampfpfeife im Flur schreit dreimal.
Bus _nebelpfeife(KlangZufall z) {
  final p = Float64List(_n(3.5));
  for (final (k, ab) in const [0.02, 0.98, 1.94].indexed) {
    _dampfpfiff(p, z, ab, k == 2 ? 1.05 : 0.5, 0.6, rohre: const [932, 1175, 1480]);
  }
  return _raum(p, raum: _fabrikflur(4302), hall: 0.22, nach: 1.3);
}

/// Es klopft in den warmen Rohren und wandert die Wand entlang, von links nach rechts.
Bus _rohrwandert(KlangZufall z) {
  final b = Bus(_n(4.0), ring: false);
  var t = 0.03;
  for (var k = 0; k < 9; k++) {
    final p = Float64List(_n(0.42));
    _rohrpoch(p, z, 0.004, 0.55 + 0.45 * math.sin(math.pi * (k + 1) / 10), f: 1 + 0.02 * k);
    b.mische(Probe.mono(p), _n(t), g: 0.8, lage: -0.9 + 1.8 * k / 8);
    t += 0.33 + 0.05 * z.naechste();
  }
  return b
    ..addiere(_fabrikflur(4303).hall(b), 0.3)
    ..blende(ein: 0.002, aus: 0.5);
}

/// Ein Haken quietscht, eine Laterne schwingt aus dem Weiß heran.
Bus _laternenhaken(KlangZufall z) {
  final p = Float64List(_n(2.9));
  for (var k = 0; k < 5; k++) {
    final ab = 0.03 + 0.55 * k, a = (0.5 + 0.12 * k) * (k.isEven ? 1 : 0.7), f = k.isEven ? 1480.0 : 1240.0, s = Schwinger(), rau = Wanderer(z, 70);
    for (var i = 0, n = _n(0.26); i < n; i++) {
      final u = i / n;
      p[_n(ab) + i] += 0.12 * a * math.sin(math.pi * u) * s.saege(f * (1 + 0.16 * math.sin(math.pi * u) + 0.02 * rau.schritt())) * (0.5 + 0.5 * rau.schritt().abs());
    }
    _stoss(p, z, ab + 0.24, 0.16 * a, 0.0015, Filter.band(3300, q: 0.9));
    _moden(p, z, ab + 0.24, 0.07 * a, const [(1720, 1, 0.12), (3050, 0.6, 0.08)]);
  }
  return _raum(p, raum: _fabrikflur(4304), hall: 0.25, nach: 0.7);
}

/// Das Glöckchen am großen Hahn läutet genau einmal. Dann kommt etwas Langes, Weiches, wie ein sehr schwerer Vorhang.
Bus _hahnglocke(KlangZufall z) {
  final p = Float64List(_n(6.6));
  _stoss(p, z, 0.02, 0.14, 0.001, Filter.hoch(4200));
  _moden(p, z, 0.02, 0.3, const [(1175, 0.6, 1.9), (1182, 0.35, 1.8), (2410, 1, 1.3), (3930, 0.55, 0.8), (5900, 0.3, 0.45)]);
  final dick = Filter.tief(340), mund = Filter.band(520, q: 0.7), w = Wanderer(z, 3), n = _n(5.2);
  for (var i = 0; i < n; i++) {
    final u = i / n, x = z.rauschen(), h = weich(u / 0.22) * weich((1 - u) / 0.5);
    p[_n(1.1) + i] += h * (0.62 + 0.3 * w.schritt()) * (1.1 * dick.schritt(x) + 0.32 * mund.schritt(x));
  }
  // Es fällt in dicken Falten.
  for (var k = 0; k < 26; k++) {
    final t = 1.7 + 4.2 * math.pow(z.naechste(), 0.9);
    _wusch(p, z, t, 0.22 + 0.2 * z.naechste(), 0.3, Filter.band(190 + 240 * z.naechste(), q: 1.4), ein: 0.4);
  }
  return _raum(p, raum: _giesssaal(4305), hall: 0.4, nach: 1.2);
}

/// Quer über den Hof klingelt das Telefon im Pförtnerhaus, so laut, dass Schnee vom Christbaum fällt.
Bus _hoftelefon(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _weckerglocke(p, z, 0.02, 1.1, 0.62);
  _weckerglocke(p, z, 1.75, 1.1, 0.62);
  // Der Christbaum gibt etwas ab.
  _wusch(p, z, 2.2, 0.9, 0.7, Filter.band(1300, q: 0.5), ein: 0.35);
  _stoss(p, z, 3.02, 1.2, 0.05, Filter.tief(240));
  return _raum(p, raum: _draussen(), hall: 0.3, nach: 0.7);
}

/// Schnee rutscht vom Draht und nimmt die Stimme mit. Danach ist nur noch Leitung.
Bus _drahtschnee(KlangZufall z) {
  final p = Float64List(_n(3.4)), eng = Filter.band(1500, q: 1.1), leer = Filter.band(420, q: 1.6), s = Schwinger();
  final knurr = _stimme(z, const [(50, 1.2, 'o'), (48, 0.8, 'a'), (50, 0.7, 'e')], 0.3, tuer: 2400);
  for (var i = 0; i < _n(0.85) && i < knurr.length; i++) {
    p[i] += 0.9 * eng.schritt(knurr[i]) * weich((_n(0.85) - i) / _n(0.02));
  }
  _wusch(p, z, 0.62, 0.62, 0.8, Filter.band(1700, q: 0.5), ein: 0.5);
  _stoss(p, z, 1.22, 1.5, 0.055, Filter.tief(250));
  _stoss(p, z, 1.22, 0.3, 0.02, Filter.band(900, q: 0.6));
  for (var i = _n(1.3); i < p.length; i++) {
    final t = (i - _n(1.3)) / musikRate;
    p[i] += weich(t / 0.3) * weich((2.1 - t) / 0.6) * (0.012 * s.saege(50) + 0.03 * leer.schritt(z.rauschen()));
  }
  return _raum(p, raum: _stube(4306), hall: 0.12, nach: 0.4);
}

/// Die Flurstanduhr schlägt zwölf, und niemand hat daran gedacht, sie anzuhalten.
Bus _flurzwoelf(KlangZufall z) {
  final p = Float64List(_n(8.2));
  for (var k = 0; k < 12; k++) {
    final t = 0.04 + 0.6 * k, a = k == 11 ? 1.0 : 0.82 + 0.1 * z.naechste();
    _stoss(p, z, t, 0.2 * a, 0.004, Filter.band(700, q: 0.7));
    _moden(p, z, t, 0.2 * a, const [(196, 0.8, 1.9), (392, 1, 1.6), (467, 0.55, 1.3), (588, 0.45, 1.1), (788, 0.36, 0.9), (1180, 0.18, 0.5)]);
  }
  return _raum(p, raum: _fabrikflur(4307), hall: 0.38, nach: 0.65);
}

/// Schritte über eine erstarrte Schicht Schokolade. Sie knackt wie die erste Pfütze im Winter.
Bus _spiegelboden(KlangZufall z) {
  final p = Float64List(_n(4.2));
  var t = 0.04;
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, t, 0.4, 0.02, Filter.tief(300));
    _knackt(p, z, t + 0.015, 0.5 + 0.2 * z.naechste(), hell: 0.95 + 0.3 * z.naechste(), risse: 6, lang: 0.09);
    // Der Riss läuft noch ein Stück weiter.
    for (var r = 0; r < 5; r++) {
      _knackt(p, z, t + 0.12 + 0.07 * r + 0.03 * z.naechste(), 0.16 * (1 - r / 6), hell: 1.4 + 0.25 * r, risse: 2, lang: 0.02);
    }
    t += 0.62 + 0.08 * z.naechste();
  }
  return _raum(p, raum: _giesssaal(4308), hall: 0.3, nach: 0.8);
}

/// Eine Praline: erst knackt sie, dann ist sie weich.
Bus _praline(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _knackt(p, z, 0.02, 0.9, hell: 0.8, risse: 6, lang: 0.04);
  _stoss(p, z, 0.025, 0.4, 0.01, Filter.band(520, q: 0.8));
  for (var k = 0; k < 4; k++) {
    _wusch(p, z, 0.32 + 0.31 * k, 0.17, 0.3 * (1 - 0.15 * k), Filter.band(760 - 60.0 * k, q: 1.6), ein: 0.4);
  }
  return _raum(p, raum: _stube(4309), hall: 0.1, nach: 0.3);
}

/// Valentin streicht Schokolade und summt seinen Walzer dazu. Bei jeder Eins fährt der Spachtel über das Kupfer.
Bus _spachtelwalzer(KlangZufall z) {
  const schlag = 0.36;
  const weise = [(50, 1.0, 'm'), (57, 1.0, 'm'), (57, 1.0, 'm'), (54, 1.0, 'm'), (57, 1.0, 'm'), (57, 1.0, 'm'), (52, 1.0, 'm'), (55, 1.0, 'm'), (59, 1.0, 'm'), (57, 2.6, 'm')];
  final p = Float64List(_n(12 * schlag + 0.5)), lied = _stimme(z, weise, schlag, tuer: 1300);
  for (var i = 0; i < lied.length && _n(0.05) + i < p.length; i++) {
    p[_n(0.05) + i] += 0.62 * lied[i];
  }
  for (var takt = 0; takt < 4; takt++) {
    final ab = 0.02 + 3 * schlag * takt;
    _wusch(p, z, ab, 0.5, 0.42, Filter.band(2300, q: 0.7), ein: 0.2);
    _wusch(p, z, ab, 0.5, 0.3, Filter.band(640, q: 1.2), ein: 0.3);
    _moden(p, z, ab + 0.02, 0.05, const [(610, 1, 0.5), (1320, 0.5, 0.35)]);
  }
  return _raum(p, raum: _giesssaal(4310), hall: 0.28, nach: 0.9);
}

/// Die Rechenmaschine im Kontor: vier Tasten, die Kurbel, und eine Klingel bestätigt die Summe.
Bus _summenklingel(KlangZufall z) {
  final p = Float64List(_n(3.2));
  for (final t in const [0.02, 0.2, 0.4, 0.56]) {
    _stoss(p, z, t, 0.55, 0.003, Filter.band(1700, q: 0.7));
    _moden(p, z, t, 0.2, const [(480, 1, 0.05), (1240, 0.6, 0.04)]);
  }
  // Die Kurbel nimmt lauter kleine Zähne mit.
  for (var k = 0; k < 22; k++) {
    _stoss(p, z, 0.86 + 0.026 * k, 0.24 + 0.1 * math.sin(k * 0.6), 0.0016, Filter.band(2400 + 40.0 * k, q: 1.1));
  }
  _stoss(p, z, 1.48, 0.9, 0.006, Filter.band(700, q: 0.6));
  _moden(p, z, 1.5, 0.3, const [(2093, 1, 1.1), (2101, 0.4, 1.0), (4260, 0.6, 0.6), (6900, 0.3, 0.3)]);
  return _raum(p, raum: _stube(4311), hall: 0.2, nach: 0.6);
}

/// Jemand klopft mit einem Löffel an ein Glas, und alle hören auf zu kauen.
Bus _loeffelglas(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (k, t) in const [0.02, 0.27, 0.52, 0.68].indexed) {
    final a = k == 3 ? 1.0 : 0.8;
    _stoss(p, z, t, 0.14 * a, 0.0012, Filter.hoch(5000));
    _moden(p, z, t, 0.26 * a, const [(1396, 1, 0.9), (3320, 0.5, 0.45), (5900, 0.3, 0.25), (8700, 0.15, 0.12)]);
  }
  return _raum(p, raum: _giesssaal(4312), hall: 0.35, nach: 0.9);
}

/// Eine Haselnuss rollt über den Boden, immer weiter, bis zur anderen Wand.
Bus _haselnuss(KlangZufall z) {
  final p = Float64List(_n(5.4)), holz = Filter.band(1250, q: 0.9), tief = Filter.band(420, q: 0.8);
  _stoss(p, z, 0.02, 0.8, 0.003, Filter.band(1800, q: 0.6));
  var ph = 0.0;
  for (var i = 0, n = _n(4.4); i < n; i++) {
    final u = i / n, tempo = 13 * (1 - 0.55 * u);
    ph += tempo / musikRate;
    // Sie ist nicht ganz rund.
    final buckel = math.pow(0.5 + 0.5 * math.sin(zweiPi * ph), 3).toDouble(), x = z.rauschen();
    p[_n(0.06) + i] += (0.16 + 0.55 * buckel) * (0.55 * holz.schritt(x) + 0.35 * tief.schritt(x)) * weich(u / 0.02) * (1 - 0.62 * u);
  }
  // „Sie hält.“
  _stoss(p, z, 4.5, 0.34, 0.003, Filter.band(1500, q: 0.7));
  _moden(p, z, 4.5, 0.1, const [(560, 1, 0.04), (1300, 0.6, 0.03)]);
  _stoss(p, z, 4.68, 0.12, 0.003, Filter.band(1500, q: 0.7));
  return _raum(p, raum: _fabrikflur(4313), hall: 0.32, nach: 0.9);
}

/// Eine saure Gurke. Sie knackt so laut, dass es im ganzen Saal hallt.
Bus _gurkenbiss(KlangZufall z) {
  final p = Float64List(_n(2.3));
  _knackt(p, z, 0.02, 1.0, hell: 0.62, risse: 12, lang: 0.09);
  _stoss(p, z, 0.03, 0.9, 0.014, Filter.band(1250, q: 0.5));
  for (var k = 0; k < 5; k++) {
    final t = 0.5 + 0.33 * k;
    _knackt(p, z, t, 0.42 * (1 - 0.13 * k), hell: 0.55, risse: 7, lang: 0.07);
    _wusch(p, z, t, 0.12, 0.3 * (1 - 0.13 * k), Filter.band(1500, q: 0.8), ein: 0.3);
  }
  return _raum(p, raum: _giesssaal(4314), hall: 0.5, nach: 1.2);
}

/// In der elften Dose gluckst es. Auf Kakao gluckst nichts.
Bus _dosengluckst(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (ab, f, a) in const [(0.08, 210.0, 1.0), (0.31, 262.0, 0.75), (0.7, 188.0, 0.9), (0.88, 240.0, 0.6), (1.32, 225.0, 0.45)]) {
    var ph = 0.0;
    for (var i = 0, n = _n(0.13); i < n; i++) {
      final u = i / n;
      ph += f * (1 + 1.1 * u * u) / musikRate;
      p[_n(ab) + i] += 0.5 * a * weich(u / 0.1) * math.pow(1 - u, 1.3) * (math.sin(zweiPi * ph) + 0.3 * math.sin(2 * zweiPi * ph));
    }
    _wusch(p, z, ab + 0.03, 0.14, 0.18 * a, Filter.band(900, q: 1.0), ein: 0.3);
  }
  _blechdose(p, z, 0.02, 0.25, f: 0.9);
  _moden(p, z, 0.1, 0.05, const [(382, 1, 0.5), (905, 0.7, 0.4)]);
  return _raum(p, raum: _stube(4315), hall: 0.15, nach: 0.4);
}

/// Balduins Wächteruhr sticht ein Loch ins Papier, und jemand atmet auf.
Bus _wachloch(KlangZufall z) {
  final p = Float64List(_n(2.0));
  // Der Schlüssel, eine halbe Drehung, das Loch.
  _stoss(p, z, 0.02, 0.35, 0.003, Filter.band(2700, q: 0.8));
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, 0.18 + 0.045 * k, 0.24, 0.0014, Filter.band(3300, q: 1.0));
  }
  _stoss(p, z, 0.46, 1.0, 0.004, Filter.band(1300, q: 0.6));
  _moden(p, z, 0.46, 0.24, const [(640, 1, 0.07), (1720, 0.7, 0.05), (3900, 0.4, 0.03)]);
  _wusch(p, z, 0.86, 1.0, 0.13, Filter.band(1050, q: 0.7), ein: 0.12);
  return _raum(p, raum: _fabrikflur(4317), hall: 0.22, nach: 0.6);
}

/// Eine Tafel Schokolade bricht genau in der Mitte durch. Das Silberpapier hat es kommen sehen.
Bus _tafelbricht(KlangZufall z) {
  final p = Float64List(_n(1.9));
  for (var k = 0; k < 34; k++) {
    final t = 0.02 + 0.62 * z.naechste();
    _stoss(p, z, t, 0.16 * (0.4 + 0.6 * z.naechste()), 0.0012, Filter.hoch(3800 + 2600 * z.naechste()));
  }
  _knackt(p, z, 0.86, 1.0, hell: 0.72, risse: 4, lang: 0.012);
  _moden(p, z, 0.86, 0.22, const [(470, 1, 0.05), (1130, 0.8, 0.035)]);
  for (var k = 0; k < 8; k++) {
    _stoss(p, z, 1.02 + 0.09 * k + 0.05 * z.naechste(), 0.05, 0.001, Filter.band(3200, q: 1.0));
  }
  return _raum(p, raum: _stube(4318), hall: 0.14, nach: 0.4);
}

/// Nebenan klirrt eine Tasse. Jemand hat mitgehört.
Bus _tassenebenan(KlangZufall z) {
  final p = Float64List(_n(1.2)), wand = Filter.tief(1900);
  for (final (t, a) in const [(0.02, 1.0), (0.11, 0.6), (0.17, 0.4), (0.21, 0.25)]) {
    _porzellan(p, z, t, a, hoch: 0.82);
  }
  _stoss(p, z, 0.4, 0.3, 0.01, Filter.band(700, q: 0.7));
  for (var i = 0; i < p.length; i++) {
    p[i] = wand.schritt(p[i]);
  }
  return _raum(p, raum: _stube(4319), hall: 0.35, nach: 0.6);
}

/// Klong. Die Dose ist nicht leer.
Bus _klong(KlangZufall z) {
  final p = Float64List(_n(1.2));
  _stoss(p, z, 0.02, 0.5, 0.004, Filter.band(800, q: 0.6));
  _moden(p, z, 0.02, 0.5, const [(236, 1, 0.42), (590, 0.7, 0.3), (1120, 0.35, 0.2)]);
  return _raum(p, raum: _stube(4320), hall: 0.18, nach: 0.5);
}

/// Sechs Uhr: Im Schloss macht es klack, das Tor geht von allein auf, und draußen steht sehr viel Vorfreude und sagt nichts.
Bus _torsechs(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _stoss(p, z, 0.02, 0.3, 0.002, Filter.band(3000, q: 0.9));
  _stoss(p, z, 0.42, 1.3, 0.007, Filter.band(560, q: 0.6));
  _moden(p, z, 0.42, 0.6, const [(168, 1, 0.4), (347, 0.8, 0.32), (742, 0.5, 0.22), (1530, 0.3, 0.12)]);
  // Zwei Flügel aus Eisen, frisch geölt, aber nur der eine.
  final s = Schwinger(), rau = Wanderer(z, 40), rost = Filter.band(1050, q: 2.0);
  for (var i = 0, n = _n(2.6); i < n; i++) {
    final u = i / n, f = 300 + 170 * math.sin(math.pi * u) + 14 * rau.schritt();
    p[_n(0.75) + i] += 0.3 * math.sin(math.pi * u) * rost.schritt(s.saege(f) * (0.4 + 0.6 * rau.schritt().abs()) + 0.25 * z.rauschen());
  }
  _stoss(p, z, 3.45, 0.7, 0.03, Filter.tief(300));
  // Sechzig Mützen, sechzig Laternen. Eine Nase läuft.
  for (var k = 0; k < 14; k++) {
    _stapft(p, z, 2.4 + 2.0 * z.naechste(), 0.08 + 0.08 * z.naechste());
  }
  _wusch(p, z, 4.1, 0.16, 0.13, Filter.band(2700, q: 0.9), ein: 0.3);
  return _raum(p, raum: _draussen(), hall: 0.35, nach: 0.7);
}

/// Erst lacht eines, dann lachen alle, und dann wollen alle einen mit Ohren haben.
Bus _kinderlachen(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  for (var k = 0; k < 20; k++) {
    final f = 330 + 190 * z.naechste(), ab = k == 0 ? 0.03 : 0.9 + 1.7 * z.naechste() * z.naechste() + 0.5 * z.naechste(), zahl = 4 + (z.naechste() * 5).floor(), p = Float64List(_n(0.2 * zahl + 0.3));
    final hell = [Filter.band(1050 + 250 * z.naechste(), q: 3), Filter.band(2700 + 300 * z.naechste(), q: 4)], s = Schwinger(z.naechste()), rau = Wanderer(z, 30);
    for (var j = 0; j < zahl; j++) {
      final silbe = _n(0.01 + (0.17 + 0.02 * z.naechste()) * j);
      for (var i = 0, n = _n(0.12); i < n; i++) {
        final u = i / n, x = s.saege(f * (1.25 - 0.05 * j) * (1 + 0.1 * math.sin(math.pi * u)) * (1 + 0.012 * rau.schritt())) + 0.07 * z.rauschen();
        p[silbe + i] += 0.6 * math.pow(math.sin(math.pi * u), 0.7) * (1 - 0.07 * j) * (hell[0].schritt(x) + 0.7 * hell[1].schritt(x));
      }
    }
    b.mische(Probe.mono(p), _n(ab), g: k == 0 ? 0.5 : 0.2 + 0.14 * z.naechste(), lage: k == 0 ? 0 : -0.9 + 1.8 * z.naechste());
  }
  return b
    ..addiere(_draussen().hall(b), 0.35)
    ..blende(ein: 0.005, aus: 1.4);
}

/// Finchen lässt ein Tablett fallen. Es braucht eine Weile, bis es sich beruhigt.
Bus _tablettfaellt(KlangZufall z) {
  final p = Float64List(_n(2.8));
  void blech(double t, double a) {
    _stoss(p, z, t, 0.7 * a, 0.004, Filter.band(1900, q: 0.5));
    _moden(p, z, t, 0.3 * a, const [(318, 0.7, 0.5), (742, 1, 0.42), (1367, 0.8, 0.34), (2230, 0.6, 0.24), (3710, 0.35, 0.14)]);
  }

  blech(0.02, 1);
  // Es kreiselt auf dem Rand, immer schneller, immer flacher.
  var t = 0.36, abstand = 0.17;
  while (abstand > 0.018) {
    blech(t, 0.2 + 1.9 * abstand);
    t += abstand;
    abstand *= 0.87;
  }
  for (var k = 0; k < 9; k++) {
    _stoss(p, z, 0.08 + 0.7 * z.naechste(), 0.3, 0.006, Filter.band(900 + 500 * z.naechste(), q: 0.8));
  }
  return _raum(p, raum: _giesssaal(4321), hall: 0.35, nach: 0.9);
}

/// Hinter den Kohlen antwortet etwas. Es klingt zufrieden.
Bus _kohlengrunz(KlangZufall z) {
  final p = Float64List(_n(2.2)), bretter = Filter.tief(1700);
  _grunzt(p, z, 0.03, 0.24, 84, 0.9);
  _grunzt(p, z, 0.42, 0.2, 90, 0.8);
  _grunzt(p, z, 0.86, 0.6, 72, 0.9);
  for (var k = 0; k < 3; k++) {
    _wusch(p, z, 1.55 + 0.16 * k, 0.12, 0.2, Filter.band(1500, q: 0.8), ein: 0.25);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] = bretter.schritt(p[i]);
  }
  return _raum(p, raum: _stube(4322), hall: 0.2, nach: 0.5);
}

/// Hinter den Brettern raschelt es, und Kaspar hustet, bis es aufhört.
Bus _bretterhusten(KlangZufall z) {
  final p = Float64List(_n(4.2));
  for (var k = 0; k < 26; k++) {
    final t = 0.02 + 2.5 * z.naechste();
    _wusch(p, z, t, 0.08 + 0.1 * z.naechste(), 0.16, Filter.band(2300 + 900 * z.naechste(), q: 0.7), ein: 0.3);
  }
  _grunzt(p, z, 0.5, 0.18, 88, 0.3);
  for (final (ab, a) in const [(0.95, 0.7), (1.8, 0.85), (2.65, 1.0)]) {
    final h = _hustet(z, 96, 0.9 * a);
    for (var i = 0; i < h.length; i++) {
      p[_n(ab) + i] += h[i];
    }
  }
  return _raum(p, raum: _rohrkeller(4323), hall: 0.18, nach: 0.7);
}

/// „Jetzt“, sagt der Kessel: ein einziges Pling, und die Arbeit ist getan.
Bus _kesselpling(KlangZufall z) {
  final p = Float64List(_n(1.6));
  _stoss(p, z, 0.02, 0.1, 0.001, Filter.hoch(4500));
  _moden(p, z, 0.02, 0.34, const [(1760, 1, 1.2), (1767, 0.4, 1.1), (3580, 0.5, 0.6), (5850, 0.25, 0.3)]);
  return _raum(p, raum: _rohrkeller(4324), hall: 0.35, nach: 1.0);
}

/// Der erste Kratzer im schönsten Koffer von allen.
Bus _ersterkratzer(KlangZufall z) {
  final p = Float64List(_n(1.4)), w = Wanderer(z, 60), f1 = Filter.band(3400, q: 3), f2 = Filter.band(1500, q: 1.5);
  for (var i = 0, n = _n(0.75); i < n; i++) {
    final u = i / n, ruck = (0.45 + 0.55 * w.schritt().abs()) * (u < 0.3 ? 0.4 : 1.0), x = z.rauschen();
    p[_n(0.05) + i] += weich(u / 0.05) * weich((1 - u) / 0.08) * ruck * (0.6 * f1.schritt(x) + 0.5 * f2.schritt(x));
  }
  _stoss(p, z, 0.82, 0.3, 0.003, Filter.band(2600, q: 0.8));
  return _raum(p, raum: _stube(4325), hall: 0.12, nach: 0.35);
}

/// Es schlägt eins. Die Glocke am Tor tut es ganz leise, als wüsste sie Bescheid.
Bus _leiseeins(KlangZufall z) => _torglocke(z, 1);

/// Um zwei traut sie sich schon ein bisschen mehr.
Bus _leisezwei(KlangZufall z) => _torglocke(z, 2);

Bus _torglocke(KlangZufall z, int mal) {
  final p = Float64List(_n(1.5 + 1.5 * mal));
  for (var k = 0; k < mal; k++) {
    _stoss(p, z, 0.02 + 1.5 * k, 0.05, 0.006, Filter.band(600, q: 0.7));
    _moden(p, z, 0.02 + 1.5 * k, 0.3, const [(330, 0.7, 2.6), (660, 1, 2.2), (787, 0.5, 1.7), (990, 0.35, 1.3), (1320, 0.2, 0.9)]);
  }
  return _raum(p, raum: _draussen(), hall: 0.4, nach: 0.9);
}

/// Ein Nikolaus aus Schokolade wird wieder zugeklopft. Innen ist er hohl.
Bus _hohlklopfen(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (t, a) in const [(0.02, 0.7), (0.3, 0.8), (0.56, 0.75), (0.86, 1.0)]) {
    _stoss(p, z, t, 0.5 * a, 0.004, Filter.band(700, q: 0.7));
    _moden(p, z, t, 0.4 * a, const [(286, 1, 0.09), (531, 0.8, 0.07), (1080, 0.4, 0.04)]);
  }
  _knackt(p, z, 1.12, 0.3, hell: 0.8, risse: 3);
  return _raum(p, raum: _fabrikflur(4326), hall: 0.22, nach: 0.6);
}

/// Ein Sprachrohr: Jemand pustet hinein, am anderen Ende pfeift es, und dann räuspert sich die Wand.
Bus _sprachrohr(KlangZufall z) {
  final p = Float64List(_n(2.6)), rohr = [Filter.band(410, q: 5), Filter.band(1230, q: 5)], wand = Wanderer(z, 9);
  var ph = 0.0;
  for (var i = 0, n = _n(0.8); i < n; i++) {
    final u = i / n, h = weich(u / 0.12) * weich((1 - u) / 0.2);
    ph += (1660 + 60 * weich(u / 0.3) + 12 * wand.schritt()) / musikRate;
    p[_n(0.02) + i] += 0.3 * h * (math.sin(zweiPi * ph) + 0.3 * z.rauschen());
  }
  _moden(p, z, 1.0, 0.3, const [(520, 1, 0.12), (1340, 0.7, 0.09), (2600, 0.4, 0.05)]);
  final r = _hustet(z, 150, 0.8);
  for (var i = 0; i < r.length; i++) {
    p[_n(1.35) + i] += 1.6 * (rohr[0].schritt(r[i]) + 0.8 * rohr[1].schritt(r[i]));
  }
  return _raum(p, raum: _stube(4327), hall: 0.25, nach: 0.6);
}
