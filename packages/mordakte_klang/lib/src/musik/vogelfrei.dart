part of 'geraeusche.dart';

// Die Verfolgung auf der Europakarte: was die Elster aus dem Ärmel zieht und womit die Bahnpolizei antwortet.

final Map<String, (Bus Function(int v), double)> _vogelfrei = {
  'vogel_taube': (_vogelTaube, -22),
  'vogel_dackel': (_vogelDackel, -20),
  'vogel_telegraf': (_vogelTelegraf, -23),
  'vogel_schranke': (_vogelSchranke, -21),
  'vogel_lok': (_vogelLok, -21),
  'vogel_fernrohr': (_vogelFernrohr, -23),
  'vogel_entwischt': (_vogelEntwischt, -19.5),
};

/// Eine Brieftaube geht ab: Der Käfig klappt auf, sie gurrt einmal, dann klatschen die Flügel und werden kleiner.
Bus _vogelTaube(int v) {
  final z = KlangZufall(10400 + v), p = Float64List(_n(2.4));
  _koerper(p, z, 0.01, 0.16, const [(1240, 0.6, 0.03), (2480, 1, 0.022), (4060, 0.5, 0.016)]);
  // „Gurr“: ein weicher Ton, der rollt.
  final s = Schwinger(0), mund = Filter.band(520, q: 1.1);
  final g = _n(0.42);
  for (var i = 0; i < g; i++) {
    final u = i / g, t = i / musikRate, f = 300 + 70 * math.sin(math.pi * u) + (v.isEven ? 26 : 0);
    final rolle = 0.62 + 0.38 * math.sin(zweiPi * 21 * t);
    p[_n(0.12) + i] += 0.34 * math.pow(math.sin(math.pi * u), 0.8) * rolle * mund.schritt(s.saege(f) + 0.14 * z.rauschen());
  }
  final luft = Filter.band(760, q: 0.6), feder = Filter.band(2600, q: 0.6);
  var t = 0.6, pause = 0.082;
  for (var k = 0; t < 2.05; k++) {
    final a = math.min(1.0, 0.55 + 0.2 * k) * math.exp(-math.max(0, t - 0.95) / 0.42), n = _n(pause * 0.92);
    for (var i = 0; i < n; i++) {
      final x = z.rauschen();
      p[_n(t) + i] += a * (0.62 * luft.schritt(x) + 0.26 * feder.schritt(x)) * math.pow(math.sin(math.pi * i / n), 2);
    }
    // Die ersten Schläge klatschen über dem Rücken zusammen.
    if (k < 7) _stoss(p, z, t + pause * 0.4, 0.3 * a, 0.006, [Filter.band(1500, q: 0.7)]);
    t += pause * (0.97 + 0.06 * z.naechste());
    pause *= 1.02;
  }
  return _raum(p, hall: 0.24, nach: 0.7, ziel: 0.7);
}

/// Der Dackel hat etwas gerochen: erst schnuppert er, dann sagt er es, zweimal und nicht laut.
Bus _vogelDackel(int v) {
  final z = KlangZufall(10440 + v), p = Float64List(_n(1.5));
  final nase = Filter.band(2100, q: 0.9);
  for (var k = 0; k < 4; k++) {
    final n = _n(0.06), ab = _n(0.03 + 0.105 * k);
    for (var i = 0; i < n; i++) {
      p[ab + i] += 0.2 * math.sin(math.pi * i / n) * nase.schritt(z.rauschen());
    }
  }
  final hoch = const [1.0, 1.08, 0.94][(v - 1) % 3];
  for (final (ab, f, a, d) in [(0.52, 330.0, 1.0, 0.15), if (v != 3) (0.82, 372.0, 0.82, 0.12)]) {
    final n = _n(d), s = Schwinger(z.naechste()), m1 = Filter.band(780, q: 1.8), m2 = Filter.band(1650, q: 2.2), brust = Filter.band(320, q: 1.2);
    for (var i = 0; i < n; i++) {
      final u = i / n, h = f * hoch * (1 + 0.5 * math.sin(math.pi * math.min(1, 1.6 * u)) - 0.28 * u), x = s.saege(h * (1 + 0.03 * z.rauschen())) + 0.32 * z.rauschen();
      p[_n(ab) + i] += a * weich(u / 0.05) * math.pow(1 - u, 0.6) * (0.7 * m1.schritt(x) + 0.42 * m2.schritt(x) + 0.55 * brust.schritt(x));
    }
  }
  return _raum(p, hall: 0.2, nach: 0.5, ziel: 0.72);
}

/// Der Telegraf fragt „WO“: kurz, lang, lang. Lang, lang, lang. Man hört die Taste, den Summer und das Holz darunter.
Bus _vogelTelegraf(int v) {
  final z = KlangZufall(10480 + v), p = Float64List(_n(2.0)), s = Schwinger(0);
  const einheit = 0.062;
  var t = 0.03;
  for (final buchstabe in v.isOdd ? const ['.--', '---'] : const ['...', '..']) {
    for (final zeichen in buchstabe.split('')) {
      final d = zeichen == '.' ? einheit : 3 * einheit, n = _n(d);
      _stoss(p, z, t, 0.5, 0.0016, [Filter.band(2700, q: 0.8)]);
      _koerper(p, z, t, 0.18, const [(410, 1, 0.05), (1130, 0.6, 0.03)]);
      for (var i = 0; i < n; i++) {
        p[_n(t) + i] += 0.2 * weich(i / _n(0.004)) * weich((n - i) / _n(0.006)) * (s.sinus(690) + 0.3 * math.sin(zweiPi * 1380 * i / musikRate));
      }
      _stoss(p, z, t + d, 0.26, 0.0014, [Filter.band(3300, q: 0.8)]);
      t += d + einheit;
    }
    t += 2.2 * einheit;
  }
  return _raum(p, hall: 0.12, nach: 0.35, ziel: 0.66);
}

/// Die Schranke geht zu: Es läutet, eine Kette rasselt über die Rolle, der Balken fällt in die Gabel.
Bus _vogelSchranke(int v) {
  final z = KlangZufall(10520 + v), p = Float64List(_n(2.6));
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, 0.02 + 0.17 * k, 0.24, const [(1870, 1, 0.5), (2790, 0.55, 0.34), (4480, 0.3, 0.2), (935, 0.3, 0.6)], streu: 0.004);
    _stoss(p, z, 0.02 + 0.17 * k, 0.14, 0.0012, [Filter.hoch(3000)]);
  }
  for (var k = 0; k < 26; k++) {
    final t = 0.3 + 0.043 * k + 0.008 * z.naechste();
    _stoss(p, z, t, 0.16 + 0.05 * z.naechste(), 0.003, [Filter.band(1900 + 900 * z.naechste(), q: 1.2)]);
  }
  _stoss(p, z, 1.5, 1.0, 0.03, [Filter.tief(520)], an: 0.002);
  _koerper(p, z, 1.5, 0.6, const [(118, 1, 0.24), (236, 0.7, 0.16), (512, 0.5, 0.1), (1040, 0.25, 0.06)]);
  _koerper(p, z, 1.61, 0.22, const [(126, 1, 0.16), (560, 0.5, 0.08)]);
  return _raum(p, hall: 0.22, nach: 0.7, ziel: 0.74);
}

/// Volldampf für zwei Strecken: ein Pfiff mit zwei Tönen, dann fassen die Räder.
Bus _vogelLok(int v) {
  final z = KlangZufall(10560 + v), p = Float64List(_n(2.5));
  final a = Schwinger(0), b = Schwinger(0.3), hauch = Filter.band(2400, q: 0.7);
  for (final (ab, d) in const [(0.03, 0.24), (0.36, 0.62)]) {
    final n = _n(d);
    for (var i = 0; i < n; i++) {
      final u = i / n, f = 1 - 0.05 * math.exp(-u * 14) - 0.03 * math.pow(u, 6), h = weich(u / 0.06) * weich((1 - u) / 0.12);
      p[_n(ab) + i] += h * (0.24 * a.sinus(784 * f) + 0.2 * b.sinus(988 * f) + 0.2 * hauch.schritt(z.rauschen()));
    }
  }
  final dampf = Filter.band(640, q: 0.5);
  var t = 1.05, pause = 0.27;
  while (t < 2.25) {
    final n = _n(math.min(0.2, pause * 0.8));
    for (var i = 0; i < n; i++) {
      p[_n(t) + i] += 0.85 * weich(i / _n(0.008)) * math.exp(-i / (n * 0.32)) * dampf.schritt(z.rauschen());
    }
    t += pause;
    pause *= 0.84;
  }
  return _raum(p, hall: 0.26, nach: 0.9, ziel: 0.7);
}

/// Ein Messingfernrohr wird auseinandergezogen, drei Rohre, dreimal rastet es ein.
Bus _vogelFernrohr(int v) {
  final z = KlangZufall(10600 + v), p = Float64List(_n(1.2));
  for (var k = 0; k < 3; k++) {
    final ab = 0.03 + 0.27 * k, n = _n(0.17), schleif = Filter.band(1700 + 420.0 * k, q: 1.3);
    for (var i = 0; i < n; i++) {
      final u = i / n;
      p[_n(ab) + i] += 0.34 * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 1.2) * schleif.schritt(z.rauschen());
    }
    _stoss(p, z, ab + 0.18, 0.42, 0.0016, [Filter.band(2600 + 300.0 * k, q: 0.9)]);
    _koerper(p, z, ab + 0.18, 0.2, [(980 + 160.0 * k, 1, 0.12), (2310 + 300.0 * k, 0.7, 0.08), (3900, 0.3, 0.05)]);
  }
  return _raum(p, hall: 0.12, nach: 0.35, ziel: 0.62);
}

/// Gerade noch: Ein Mantel fliegt, vier schnelle Schritte, die Abteiltür rollt zu, und etwas Kleines aus Silber bleibt liegen.
Bus _vogelEntwischt(int v) {
  final z = KlangZufall(10640 + v), p = Float64List(_n(2.7));
  final stoff = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(0.3); i++) {
    final u = i / _n(0.3);
    p[_n(0.01) + i] += 0.5 * math.pow(math.sin(math.pi * math.pow(u, 0.6)), 2) * stoff.schritt(z.rauschen());
  }
  for (var k = 0; k < 5; k++) {
    final t = 0.2 + 0.125 * k, a = 0.62 - 0.05 * k;
    _stoss(p, z, t, a, 0.007, [Filter.band(1500 + 120.0 * k, q: 0.7)]);
    _koerper(p, z, t, 0.34 * a, const [(190, 1, 0.06), (420, 0.6, 0.04)]);
  }
  // Die Tür rollt und schlägt an.
  final rolle = Filter.band(420, q: 0.6);
  for (var i = 0; i < _n(0.34); i++) {
    final u = i / _n(0.34);
    p[_n(0.86) + i] += 0.6 * math.pow(u, 0.7) * (0.75 + 0.25 * math.sin(zweiPi * 34 * i / musikRate)) * rolle.schritt(z.rauschen());
  }
  _stoss(p, z, 1.2, 1.1, 0.026, [Filter.tief(700)], an: 0.001);
  _koerper(p, z, 1.2, 0.6, const [(92, 1, 0.22), (184, 0.7, 0.16), (610, 0.4, 0.09), (1480, 0.2, 0.06)]);
  // Ein Löffel, eine Brosche, ein Orden: Das Verlorene tanzt aus.
  var t = 1.5 + (v.isEven ? 0.05 : 0.0), pause = 0.19;
  for (var k = 0; k < 9; k++) {
    final f = (v.isEven ? 2960 : 3420) * (1 + 0.008 * z.rauschen());
    _koerper(p, z, t, 0.26 * math.pow(0.78, k), [(f, 1, 0.34), (f * 1.62, 0.6, 0.22), (f * 2.41, 0.35, 0.14)], streu: 0.003);
    t += pause;
    pause *= 0.72;
  }
  return _raum(p, hall: 0.22, nach: 0.8, ziel: 0.76);
}
