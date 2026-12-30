part of 'atmosphaeren.dart';

// Zartbitter 1908: eine Schokoladenfabrik am Abend. Alles hier ist gerechnet.

/// Eine Blase in dicker Schokolade: Sie steigt träge, platzt weich und lässt ein Loch zurück.
Probe _blase(KlangZufall z, {double gross = 1}) {
  final p = Float64List(_n(0.34 * gross)), f = (92 + 90 * z.naechste()) / gross, platz = Filter.band(520 / gross, q: 1.1);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate / gross;
    // Erst zieht sie sich hoch, dann schnappt sie zu.
    ph += f * (1 + 1.3 * weich(s / 0.09) + 2.2 * weich((s - 0.1) / 0.05)) / musikRate;
    p[i] = math.sin(zweiPi * ph) * weich(s / 0.03) * math.exp(-math.pow(math.max(0, s - 0.08) / 0.05, 1.3)) + 0.5 * platz.schritt(z.rauschen()) * weich((s - 0.1) / 0.006) * math.exp(-math.max(0, s - 0.1) / 0.014);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.003, aus: 0.03);
  return q;
}

/// Die Fabrik: ein Kessel, der alles warm hält, ein Riemen über drei Säle hinweg, Leitungen, die gurgeln, und Schnee vor den Fenstern.
Bus atmoSchokolade() {
  final n = _n(40), z = KlangZufall(1571);
  final glut = RingKurve(z, n, 11), dampf = RingKurve(z, n, 17);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(48)], gleich: 0.5, huelle: (i) => 0.34 * (0.7 + 0.5 * glut.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(3100, q: 0.5), () => Filter.tief(5200)], gleich: 0.1, rosa: false, huelle: (i) => 0.022 * math.pow(dampf.bei(i), 2.4)));
  // Die Transmission: zwei Wellen, die sich nicht ganz einig sind.
  final brumm = Bus(n);
  for (final (f, g, l) in const [(49.0, 0.030, 0.0), (49.5, 0.024, 0.3), (98.0, 0.014, -0.3), (147.0, 0.007, 0.2)]) {
    for (var i = 0; i < n; i++) {
      final x = g * math.sin(zweiPi * f * i / musikRate) * (0.8 + 0.4 * glut.bei(i));
      brumm.l[i] += x * (1 - l);
      brumm.r[i] += x * (1 + l);
    }
  }
  b.addiere(brumm);
  final weit = Bus(n);
  // Der Riemen hat eine Naht. Sie kommt alle anderthalb Sekunden vorbei.
  for (var t = 0.4; t < 39.9; t += 40 / 26) {
    weit.mische(_wisch(z, 0.2, Filter.band(360 + 40 * z.naechste(), q: 0.9), ein: 0.02, tau: 0.045), _n(t), g: 0.12, lage: -0.55);
    weit.mische(_schlag(0.12, const [(132, 0.7, 0.05), (310, 0.3, 0.03)]), _n(t + 0.03), g: 0.07, lage: -0.55);
  }
  // Zwei Kupferkessel nebenan.
  for (final t in _zeiten(z, 0.2, 39.4, 0.62, streuung: 0.85)) {
    weit.mische(_blase(z, gross: 0.8 + 0.7 * z.naechste()), _n(t), g: 0.07 + 0.09 * z.naechste(), lage: 0.35 + 0.3 * z.rauschen());
  }
  // Leitungen gurgeln: eine Kette kleiner Blasen, die immer schneller wird.
  for (final (ab, lage) in const [(7.3, -0.7), (19.6, 0.75), (31.8, -0.2)]) {
    var t = ab;
    for (var k = 0; k < 11; k++) {
      weit.mische(_blase(z, gross: 0.34 + 0.025 * k), _n(t), g: 0.055 + 0.005 * k, lage: lage);
      t += 0.17 - 0.009 * k + 0.05 * z.naechste();
    }
  }
  // Jemand legt weit weg einen Löffel auf Marmor, jemand stapelt Bleche.
  for (final (t, lage) in const [(12.4, 0.5), (12.9, 0.5), (26.7, -0.6), (35.2, 0.6)]) {
    weit.mische(_schlag(0.5, [(1870 + 300 * z.naechste(), 0.6, 0.16), (4120, 0.3, 0.08), (760, 0.4, 0.05)]), _n(t), g: 0.02, lage: lage);
  }
  weit.filtere([() => Filter.tief(2300)]);
  final halle = Raum.neu(1.5, vor: 0.02, dumpf: 0.7, samen: 3171);
  b.addiere(weit, 0.75);
  b.addiere(halle.hall(weit), 0.4);
  return _fertig(b, -37);
}

/// Ein Kupferkessel voll Schokolade. Der Rührer geht im Kreis und quietscht an einer Stelle.
Bus quelleSchokokessel() {
  final n = _n(24), z = KlangZufall(4611), b = _bett(n, z, [() => Filter.band(260, q: 0.6)], gleich: 1, huelle: (i) => 0.16 * (0.7 + 0.5 * math.sin(zweiPi * i / musikRate / 4)));
  for (final t in _zeiten(z, 0.1, 23.5, 0.36, streuung: 0.85)) {
    b.mische(_blase(z, gross: 0.7 + 0.9 * z.naechste()), _n(t), g: 0.16 + 0.24 * z.naechste());
  }
  for (var k = 0; k < 6; k++) {
    final ab = 4.0 * k + 1.3, p = Float64List(_n(0.5));
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length;
      ph += (640 + 130 * math.sin(math.pi * u)) / musikRate;
      p[i] = (math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph)) * math.pow(math.sin(math.pi * u), 2) * (0.75 + 0.25 * math.sin(zweiPi * 31 * i / musikRate));
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.022);
    // Und einmal schabt er unten über das Kupfer.
    b.mische(_wisch(z, 0.9, Filter.band(980, q: 0.8), ein: 0.3, tau: 0.3), _n(ab + 1.4), g: 0.1);
    b.mische(_schlag(0.7, const [(214, 1, 0.4), (523, 0.6, 0.3), (931, 0.35, 0.2)]), _n(ab + 1.5), g: 0.035);
  }
  return _inMono(b, -29);
}

/// Das Laufband im Flur: Rollen, eine davon eiert, und die Naht springt.
Bus quelleLaufband() {
  final n = _n(18), z = KlangZufall(4619);
  final b = _bett(n, z, [() => Filter.band(340, q: 0.6)], gleich: 1, huelle: (i) => 0.05 + 0.015 * math.sin(zweiPi * 3 * i / musikRate));
  for (var k = 0; k < 72; k++) {
    final eiert = k % 4 == 2;
    b.mische(_schlag(0.14, [(eiert ? 402 : 520.0 + 26 * (k % 3), 0.8, 0.045), (1210, 0.4, 0.03), (2480, 0.2, 0.015)]), _n(0.25 * k + (eiert ? 0.03 : 0.006 * z.naechste())), g: eiert ? 0.2 : 0.1);
  }
  for (var k = 0; k < 6; k++) {
    b.mische(_schlag(0.3, const [(168, 1, 0.09), (355, 0.6, 0.06), (890, 0.3, 0.03)]), _n(3.0 * k + 1.12), g: 0.3);
    b.mische(_wisch(z, 0.22, Filter.band(1500, q: 0.8), ein: 0.02, tau: 0.05), _n(3.0 * k + 1.14), g: 0.14);
  }
  return _inMono(b, -29);
}

/// Der Schokoladenbrunnen: Es fließt, aber viel zu dick zum Plätschern.
Bus quelleSchokobrunnen() {
  final n = _n(24), z = KlangZufall(4621), a = RingKurve(z, n, 60), c = RingKurve(z, n, 47);
  final b = Bus(n), rosa = RosaRauschen(z), f1 = Schwinger(0);
  var tief = Filter.band(380, q: 2.2), mitte = Filter.band(760, q: 2.6);
  for (var i = 0; i < n; i++) {
    if (i & 255 == 0) {
      tief.stimme(Filter.band(270 + 240 * a.bei(i), q: 2.2));
      mitte.stimme(Filter.band(560 + 420 * c.bei(i), q: 2.6));
    }
    final x = rosa.schritt();
    b.l[i] = b.r[i] = (tief.schritt(x) * (0.5 + 0.7 * c.bei(i)) + 0.55 * mitte.schritt(x) * (0.3 + 0.8 * a.bei(i))) * 0.6 + 0.004 * f1.sinus(98);
  }
  for (final t in _zeiten(z, 0.1, 23.6, 0.24, streuung: 0.8)) {
    b.mische(_blase(z, gross: 0.32 + 0.4 * z.naechste()), _n(t), g: 0.05 + 0.1 * z.naechste());
  }
  return _inMono(b, -30);
}

/// Das Walzwerk: drei Granitwalzen und ein Brett aus Kakao.
Bus quelleWalzwerk() {
  final n = _n(20), z = KlangZufall(4637);
  double rund(int i, double sek) => 0.5 + 0.5 * math.sin(zweiPi * i / musikRate / sek);
  final b = _bett(n, z, [() => Filter.tief(190), () => Filter.hoch(40)], gleich: 1, huelle: (i) => 0.5 * (0.6 + 0.4 * rund(i, 1.25)))
    ..addiere(_bett(n, z, [() => Filter.band(1250, q: 0.7)], gleich: 1, huelle: (i) => 0.09 * math.pow(rund(i, 1.25), 2)));
  final koerner = Bus(n);
  _tropfen(koerner, z, jeSekunde: 46, fMin: 900, fMax: 2600, staerke: 0.16, t60: 0.012, haerte: 3);
  b.addiere(koerner);
  for (var k = 0; k < 16; k++) {
    b.mische(_schlag(0.3, const [(96, 1, 0.1), (204, 0.5, 0.06)]), _n(1.25 * k + 0.31), g: 0.26);
  }
  return _inMono(b, -29);
}

/// Hinter der Bretterwand wohnt jemand. Es grunzt zufrieden, schnüffelt und dreht sich im Stroh um.
Bus quelleTrueffel() {
  final n = _n(26), z = KlangZufall(4639), b = _bett(n, z, [() => Filter.band(300, q: 0.7)], gleich: 1, huelle: (i) => 0.012);
  Probe grunzt(double dauer, double f, double a) {
    final p = Float64List(_n(dauer)), s = Schwinger(z.naechste()), kehle = Filter.band(420, q: 1.3), nase = Filter.band(1080, q: 1.6), rau = Wanderer(z, 60);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length;
      final x = s.saege(f * (1.12 - 0.3 * u + 0.1 * rau.schritt())) * (0.62 + 0.38 * math.sin(zweiPi * 27 * i / musikRate)) + 0.3 * z.rauschen();
      p[i] = a * (kehle.schritt(x) + 0.5 * nase.schritt(x)) * weich(u / 0.12) * math.pow(1 - u, 0.7);
    }
    final q = Probe.mono(p);
    kanten(q, ein: 0.004, aus: 0.03);
    return q;
  }

  void schnueffelt(double ab, int zahl) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_wisch(z, 0.13, Filter.band(1700 + 200 * (k % 2), q: 0.8), ein: 0.03, tau: 0.03), _n(ab + 0.17 * k), g: 0.2);
    }
  }

  for (final (ab, zahl) in const [(1.0, 3), (8.6, 2), (14.2, 4), (21.8, 2)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(grunzt(0.2 + 0.16 * z.naechste(), 78 + 14 * z.naechste(), k == zahl - 1 ? 0.8 : 1), _n(ab + 0.42 * k + 0.08 * z.naechste()), g: 0.8);
    }
  }
  schnueffelt(4.4, 5);
  schnueffelt(17.4, 7);
  // Stroh, und danach ein langer Seufzer.
  for (var k = 0; k < 26; k++) {
    b.mische(_wisch(z, 0.06, Filter.band(2600 + 1500 * z.naechste(), q: 0.9), ein: 0.004, tau: 0.012), _n(11.0 + 1.4 * z.naechste()), g: 0.12);
  }
  b.mische(grunzt(1.1, 64, 0.5), _n(12.7), g: 0.8);
  return _inMono(b, -29);
}

/// Das Uhrwerk am Fabriktor: Pendel, Hemmung, und alle zehn Sekunden fällt ein Zahn.
Bus quelleTorwerk() {
  final n = _n(20), b = Bus(n);
  for (var k = 0; k < 20; k++) {
    final tack = k.isOdd;
    b.mische(_schlag(0.5, [(tack ? 196 : 231, 1, 0.12), (tack ? 610 : 688, 0.7, 0.08), (1490, 0.4, 0.05), (3320, 0.22, 0.03)]), _n(k.toDouble() + 0.02), g: 0.5);
    b.mische(_schlag(0.2, const [(2210, 0.6, 0.03), (4100, 0.4, 0.02)]), _n(k + 0.075), g: 0.14);
  }
  for (final ab in const [6.4, 16.4]) {
    for (var k = 0; k < 9; k++) {
      b.mische(_schlag(0.12, [(940.0 + 30 * (k % 2), 0.7, 0.03), (2300, 0.5, 0.02)]), _n(ab + 0.055 * k), g: 0.2);
    }
    b.mische(_schlag(1.2, const [(118, 1, 0.3), (263, 0.7, 0.35), (547, 0.5, 0.5), (1120, 0.25, 0.4)]), _n(ab + 0.6), g: 0.42);
  }
  return _inMono(b, -30);
}

/// Der Druckmesser beim Pförtner: Der Zeiger zittert, und das Rohr dahinter pfeift durch die Zähne.
Bus quelleDruckmesser() {
  final n = _n(16), z = KlangZufall(4651), druck = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.band(4200, q: 0.8)], gleich: 1, rosa: false, huelle: (i) => 0.03 + 0.09 * math.pow(druck.bei(i), 2));
  for (final t in _zeiten(z, 0.05, 15.8, 0.3, streuung: 0.9)) {
    b.mische(_schlag(0.08, [(2900 + 500 * z.naechste(), 0.6, 0.02), (5300, 0.3, 0.012)]), _n(t), g: 0.05 + 0.13 * druck.bei(_n(t)));
  }
  return _inMono(b, -32);
}
