part of 'geraeusche.dart';

// Der Tisch des Geräuschemachers (`lib/auf_sendung`). Nichts klingt wie das, was es ist:
// Kokosnüsse sind ein Pferd, ein Blech ist Donner. Jeder Klang ist ein einziger Handgriff,
// das Tempo macht, wer davor steht.

final Map<String, (Bus Function(int v), double)> _tisch = {
  'tisch_kokos': (_tischKokos, -20),
  'tisch_blech': (_tischBlech, -16),
  'tisch_sellerie': (_tischSellerie, -19),
  'tisch_handschuh': (_tischHandschuh, -22),
  'tisch_stock': (_tischStock, -22),
  'tisch_knoechel': (_tischKnoechel, -20),
  'tisch_kuebel': (_tischKuebel, -17.5),
  'tisch_lineal': (_tischLineal, -15.5),
  'tisch_kette': (_tischKette, -20),
  'tisch_ballon': (_tischBallon, -21),
  'tisch_besteck': (_tischBesteck, -20),
  'tisch_wanne': (_tischWanne, -20),
  'tisch_hupe': (_tischHupe, -18.5),
  'tisch_glocke': (_tischGlocke, -19),
  'tisch_licht': (_tischLicht, -23),
  'tisch_tasche': (_tischTasche, -25),
};

/// Zwei halbe Kokosnüsse auf einem Kistendeckel mit Sand: hohl, und jede Hälfte hat ihren Ton.
Bus _tischKokos(int v) {
  final z = KlangZufall(9100 + v);
  final p = Float64List(_n(0.32)), f = (v.isOdd ? 1.0 : 0.79) * (1 + 0.02 * z.rauschen());
  _stoss(p, z, 0.002, 0.9, 0.0016, [Filter.band(1700, q: 0.7)]);
  _koerper(p, z, 0.002, 1.1, [(640 * f, 1, 0.045), (1120 * f, 0.75, 0.032), (1890 * f, 0.4, 0.02), (3050 * f, 0.15, 0.012)], streu: 0.012);
  _koerper(p, z, 0.002, 0.45, const [(96, 1, 0.07), (168, 0.7, 0.055), (262, 0.4, 0.04)], streu: 0.05);
  // Der Sand springt ein wenig nach.
  for (var k = 0; k < 9; k++) {
    _korn(p, z, 0.012 + 0.07 * z.naechste(), 0.05 * z.naechste(), 2600, 6400, 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.75);
}

/// Das Donnerblech, einmal kräftig geschüttelt: Die Platte beult sich, und jede Beule redet.
Bus _tischBlech(int v) {
  final z = KlangZufall(9120 + v);
  final dauer = 2.7 + 0.5 * v, p = Float64List(_n(dauer));
  final wackel = 5.2 + 1.1 * z.naechste();
  for (final (f, a) in const [(43.0, 1.0), (58.0, 0.95), (71.0, 0.8), (97.0, 0.75), (124.0, 0.6), (163.0, 0.5), (211.0, 0.36), (287.0, 0.25), (396.0, 0.15), (538.0, 0.09)]) {
    var ph = 6.28 * z.naechste();
    final eigen = wackel * (0.8 + 0.5 * z.naechste()), los = 6.28 * z.naechste(), aus = 0.5 + 0.5 * dauer * math.pow(60 / f, 0.3);
    for (var i = 0; i < p.length; i++) {
      final t = i / musikRate, biegt = math.exp(-t * 0.9);
      ph += zweiPi * f * (1 + 0.16 * biegt * math.sin(zweiPi * eigen * t + los)) / musikRate;
      p[i] += 0.3 * a * math.sin(ph) * weich(t / 0.035) * weich((dauer - t) / 1.1) * math.exp(-t / aus) * (0.62 + 0.38 * math.sin(zweiPi * eigen * t + los * 1.7));
    }
  }
  // Das Knattern der dünnen Kante.
  var t = 0.01;
  while (t < dauer * 0.8) {
    final h = math.exp(-t * 1.5) * (0.4 + 0.6 * math.pow(math.sin(math.pi * wackel * t), 2));
    _stoss(p, z, t, 0.5 * h * (0.4 + 0.6 * z.naechste()), 0.004, [Filter.band(420 + 900 * z.naechste(), q: 1.1)]);
    t += 0.012 + 0.03 * z.naechste();
  }
  _stoss(p, z, 0.01, 0.9, 0.12, [Filter.tief(260), Filter.hoch(38)], an: 0.02, rosa: true);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.7, ziel: 0.82);
}

/// Eine Stange Sellerie, gebrochen: Knochen hören sich genauso an.
Bus _tischSellerie(int v) {
  final z = KlangZufall(9140 + v);
  final p = Float64List(_n(0.42));
  var t = 0.004;
  for (var k = 0; k < 26; k++) {
    final a = k == 7 ? 1.0 : 0.5 * math.pow(z.naechste(), 1.6);
    _stoss(p, z, t, a.toDouble(), 0.0013, [Filter.band(1500 + 2600 * z.naechste(), q: 1.2)]);
    _korn(p, z, t, 0.35 * a, 900, 3800, 0.012);
    t += 0.0025 + 0.013 * z.naechste() * (k < 8 ? 1 : 0.8);
  }
  // Nasse Fasern reißen nach.
  _stoss(p, z, 0.08, 0.35, 0.03, [Filter.band(2400, q: 0.7)], an: 0.01);
  _koerper(p, z, 0.06, 0.35, const [(310, 1, 0.03), (560, 0.7, 0.025)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.8);
}

/// Ein Paar Lederhandschuhe, gegeneinandergeschlagen: Eine Taube fliegt auf.
Bus _tischHandschuh(int v) {
  final z = KlangZufall(9160 + v);
  final p = Float64List(_n(0.62));
  var t = 0.005, a = 1.0;
  final schritt = 0.062 + 0.008 * z.naechste();
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, t, a, 0.011, [Filter.tief(1500), Filter.hoch(120)], an: 0.004);
    _stoss(p, z, t + 0.004, 0.3 * a, 0.006, [Filter.band(2600, q: 0.6)], an: 0.002);
    _koerper(p, z, t, 0.2 * a, const [(140, 1, 0.03), (230, 0.6, 0.022)], streu: 0.1);
    t += schritt * (1 - 0.03 * k) * (0.92 + 0.16 * z.naechste());
    a *= 0.86;
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.7);
}

/// Ein Spazierstock: die Zwinge auf Parkett.
Bus _tischStock(int v) {
  final z = KlangZufall(9180 + v);
  final p = Float64List(_n(0.32));
  _stoss(p, z, 0.002, 0.8, 0.0009, [Filter.hoch(1700)]);
  _koerper(p, z, 0.002, 0.7, const [(870, 1, 0.034), (1530, 0.6, 0.024), (2420, 0.35, 0.016)], streu: 0.02);
  _boden(p, z, 0.002, 0.7);
  _stoss(p, z, 0.052 + 0.01 * z.naechste(), 0.14, 0.001, [Filter.hoch(1900)]);
  return _fuss(p);
}

/// Einmal klopfen, mit dem Knöchel auf ein Türblatt ohne Tür.
Bus _tischKnoechel(int v) {
  final z = KlangZufall(9200 + v);
  final p = Float64List(_n(0.36));
  _stoss(p, z, 0.002, 0.9, 0.003, [Filter.tief(2500), Filter.hoch(110)]);
  _koerper(p, z, 0.002, 0.8, const [(126, 1, 0.12), (212, 0.95, 0.1), (338, 0.65, 0.075), (505, 0.42, 0.055), (930, 0.2, 0.028)], streu: 0.02);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.75);
}

/// Scherben, aus dem Kübel gekippt: Jede Scherbe war einmal etwas Besseres.
Bus _tischKuebel(int v) {
  final z = KlangZufall(9220 + v);
  final p = Float64List(_n(1.5));
  _stoss(p, z, 0.004, 1, 0.004, [Filter.hoch(1600)]);
  _koerper(p, z, 0.004, 0.4, const [(164, 1, 0.07), (292, 0.6, 0.05)]);
  for (var k = 0; k < 74; k++) {
    final t = 0.004 + 1.05 * math.pow(z.naechste(), 2.1), a = 0.42 * math.exp(-t * 2.4) * (0.25 + 0.75 * z.naechste());
    final f = 1500 * math.pow(5.2, z.naechste());
    for (final (m, g, t60) in const [(1.0, 1.0, 0.085), (2.32, 0.55, 0.05), (3.85, 0.3, 0.03)]) {
      if (f * m < 15000) mode(p, f * m, a * g, t60 * (0.6 + 0.8 * z.naechste()), ab: _n(t), phase: 6.28 * z.naechste());
    }
    if (k % 3 == 0) _stoss(p, z, t, 0.5 * a, 0.0008, [Filter.hoch(3200)]);
  }
  // Der Kübel gibt seinen Teil dazu.
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, 0.06 + 0.5 * z.naechste(), 0.06, const [(410, 1, 0.16), (733, 0.7, 0.12), (1190, 0.4, 0.08)]);
  }
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.2, ziel: 0.82);
}

/// Ein Lineal, flach auf den Ledersessel: ein Schuss, und danach das ganze Studio.
Bus _tischLineal(int v) {
  final z = KlangZufall(9240 + v);
  final p = Float64List(_n(0.6));
  _stoss(p, z, 0.002, 1.6, 0.0022, [Filter.hoch(500)]);
  _stoss(p, z, 0.003, 1.3, 0.016, [Filter.tief(1700), Filter.hoch(80)]);
  _stoss(p, z, 0.006, 0.9, 0.05, [Filter.tief(420), Filter.hoch(45)], an: 0.002, rosa: true);
  _koerper(p, z, 0.002, 0.9, const [(71, 1, 0.16), (118, 0.7, 0.11), (205, 0.4, 0.07)]);
  _saettige(p, 1.4);
  return _raum(p, raum: _fels, hall: 0.2, nach: 1.3, ziel: 0.88);
}

/// Eine Kette in einer Zigarrenkiste.
Bus _tischKette(int v) {
  final z = KlangZufall(9260 + v);
  final p = Float64List(_n(0.95));
  var t = 0.004;
  for (var k = 0; k < 17; k++) {
    final a = (0.3 + 0.7 * z.naechste()) * math.exp(-t * 1.7), f = 1450 + 1500 * z.naechste();
    _stoss(p, z, t, 0.3 * a, 0.0009, [Filter.hoch(2200)]);
    for (final (m, g, t60) in const [(1.0, 0.5, 0.11), (1.62, 0.4, 0.08), (2.74, 0.3, 0.055), (4.1, 0.16, 0.035)]) {
      mode(p, f * m, 0.4 * a * g, t60 * (0.7 + 0.5 * z.naechste()), ab: _n(t), phase: 6.28 * z.naechste());
    }
    if (k % 4 == 0) _koerper(p, z, t, 0.22 * a, const [(236, 1, 0.05), (412, 0.7, 0.04)]);
    t += 0.018 + 0.055 * z.naechste();
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.74);
}

/// Der Hals eines Luftballons, langgezogen. Mäuse beschweren sich.
Bus _tischBallon(int v) {
  final z = KlangZufall(9280 + v);
  final lang = 0.26 + 0.1 * z.naechste(), p = Float64List(_n(lang + 0.08));
  final s = Schwinger(), t = Schwinger(0.3), haut = Filter.band(2400, q: 1.1), hell = Filter.band(4300, q: 1.6), zittert = Wanderer(z, 45);
  final von = [1050.0, 1380.0, 860.0][v - 1], bis = [1720.0, 980.0, 1540.0][v - 1];
  for (var i = 0; i < _n(lang); i++) {
    final u = i / _n(lang), f = von * math.pow(bis / von, weich(u)) * (1 + 0.035 * zittert.schritt());
    final q = s.saege(f) + 0.5 * t.saege(1.503 * f) + 0.14 * z.rauschen();
    p[_n(0.004) + i] += math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.6) * (haut.schritt(q) + 0.45 * hell.schritt(q));
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.62);
}

/// Die Besteckschublade: Ein Ritter macht einen Schritt.
Bus _tischBesteck(int v) {
  final z = KlangZufall(9300 + v);
  final p = Float64List(_n(0.75));
  for (var k = 0; k < 8; k++) {
    final t = k == 0 ? 0.003 : 0.02 + 0.26 * math.pow(z.naechste(), 1.4), a = (k == 0 ? 1 : 0.55 * (0.4 + 0.6 * z.naechste())), f = 720 + 1250 * z.naechste();
    _stoss(p, z, t.toDouble(), 0.4 * a, 0.0011, [Filter.hoch(1800)]);
    for (final (m, g, t60) in const [(1.0, 0.6, 0.2), (2.76, 0.5, 0.14), (5.4, 0.35, 0.08), (8.93, 0.14, 0.05)]) {
      if (f * m < 14000) mode(p, f * m, 0.35 * a * g, t60 * (0.7 + 0.5 * z.naechste()), ab: _n(t), phase: 6.28 * z.naechste());
    }
  }
  _koerper(p, z, 0.003, 0.7, const [(88, 1, 0.09), (149, 0.8, 0.07), (243, 0.5, 0.05)]);
  return _raum(p, raum: _gang, hall: 0.14, nach: 0.4, ziel: 0.76);
}

/// Mit der flachen Hand in die Wanne: Jemand ist im Wasser, freiwillig oder nicht.
Bus _tischWanne(int v) {
  final z = KlangZufall(9320 + v);
  final p = Float64List(_n(1.2));
  _stoss(p, z, 0.004, 0.9, 0.035, [Filter.tief(2600), Filter.hoch(160)], an: 0.006);
  _stoss(p, z, 0.03, 0.4, 0.14, [Filter.band(1700, q: 0.5)], an: 0.04);
  _koerper(p, z, 0.004, 0.5, const [(82, 1, 0.1), (137, 0.6, 0.08)]);
  for (var k = 0; k < 34; k++) {
    final ab = 0.05 + 0.75 * math.pow(z.naechste(), 1.6), tau = 0.007 + 0.022 * z.naechste(), a = 0.24 * z.naechste() * math.exp(-ab * 1.8);
    var ph = 0.0;
    final f0 = 320 + 900 * z.naechste(), i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 6));
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      ph += zweiPi * f0 * (1 + 1.3 * t / (tau * 6)) / musikRate;
      p[i0 + i] += a * math.sin(ph) * weich(t / 0.002) * math.exp(-t / tau);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.2, ziel: 0.72);
}

/// Eine Hupe mit Gummiball. Beim Loslassen holt sie Luft.
Bus _tischHupe(int v) {
  final z = KlangZufall(9340 + v);
  final lang = 0.34 + 0.05 * v, p = Float64List(_n(lang + 0.22));
  final s = Schwinger(), t = Schwinger(0.4), form = [Filter.band(640, q: 1.4), Filter.band(1280, q: 2), Filter.band(2500, q: 2.2)];
  for (var i = 0; i < _n(lang); i++) {
    final x = i / musikRate, u = x / lang, f = (v == 1 ? 262.0 : 247.0) * (1 - 0.07 * math.pow(u, 3)) * (1 + 0.05 * math.exp(-x / 0.02));
    final q = s.saege(f) + 0.6 * t.puls(f * 1.004, 0.3) + 0.05 * z.rauschen();
    p[i] += weich(x / 0.012) * weich((lang - x) / 0.05) * (0.8 * form[0].schritt(q) + form[1].schritt(q) + 0.5 * form[2].schritt(q));
  }
  _stoss(p, z, lang + 0.02, 0.12, 0.04, [Filter.band(900, q: 0.7)], an: 0.03);
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.2, ziel: 0.72);
}

/// Eine Glocke von der Alm. Nah am Mikrofon ist sie ein Kirchturm.
Bus _tischGlocke(int v) {
  final z = KlangZufall(9360 + v);
  final p = Float64List(_n(2.4)), f = v == 1 ? 1.0 : 1.006;
  _stoss(p, z, 0.002, 0.5, 0.0016, [Filter.band(2100, q: 0.7)]);
  for (final (m, a, t60) in const [(262.0, 0.7, 2.1), (264.3, 0.4, 1.9), (523.0, 0.55, 1.5), (631.0, 0.6, 1.3), (789.0, 0.34, 1.0), (1052.0, 0.32, 0.8), (1583.0, 0.2, 0.5), (2230.0, 0.12, 0.3), (3170.0, 0.06, 0.18)]) {
    mode(p, m * f, 0.5 * a, t60, ab: _n(0.002), phase: 0.5 * z.naechste());
  }
  return _raum(p, raum: _gang, hall: 0.22, nach: 0.7, ziel: 0.72);
}

/// Das rote Licht über der Tür: Der Schalter fällt, die Röhre zieht an.
Bus _tischLicht(int v) {
  final z = KlangZufall(9380 + v);
  final p = Float64List(_n(0.6));
  _stoss(p, z, 0.003, 0.9, 0.0015, [Filter.band(2300, q: 0.7)]);
  _koerper(p, z, 0.003, 0.6, const [(430, 1, 0.03), (980, 0.7, 0.02), (1900, 0.4, 0.014)]);
  final n = _n(0.45);
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    p[_n(0.02) + i] += 0.07 * weich(t / 0.03) * weich((0.45 - t) / 0.3) * (math.sin(zweiPi * 100 * t) + 0.5 * math.sin(zweiPi * 200 * t) + 0.3 * math.sin(zweiPi * 700 * t));
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.6);
}

/// Lenis Handtasche: Papier gleitet hinein, der Bügel schnappt zu, zwei Kugeln übereinander.
Bus _tischTasche(int v) {
  final z = KlangZufall(9400 + v);
  final p = Float64List(_n(1.25));
  _papier(p, z, 0.02, 0.42, a: 0.5, knitter: 0.7);
  for (final (ab, a) in const [(0.66, 0.35), (0.705, 1.0)]) {
    _stoss(p, z, ab, 0.7 * a, 0.0012, [Filter.band(2700, q: 0.8)]);
    _koerper(p, z, ab, 0.55 * a, const [(1480, 1, 0.05), (2390, 0.8, 0.04), (3870, 0.5, 0.028)], streu: 0.01);
    _koerper(p, z, ab, 0.4 * a, const [(210, 1, 0.045), (370, 0.6, 0.03)]);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.6);
}
