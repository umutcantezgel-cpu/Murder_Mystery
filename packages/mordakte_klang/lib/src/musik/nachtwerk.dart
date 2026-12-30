part of 'geraeusche.dart';

// „Einbruch rückwärts“: Zwei schleichen durch ein fremdes Haus und bringen etwas zurück. Alles, was Lärm macht, ist lustig
// und nah am Mikrofon, alles, was gelingt, ist leise. Die Katze ist beleidigt, die Ente kann nichts dafür.

final Map<String, (Bus Function(int v), double)> _nachtwerk = {
  'nacht_miau': (_nachtMiau, -19.5),
  'nacht_ente': (_nachtEnte, -18.5),
  'nacht_murmel': (_nachtMurmel, -21),
  'nacht_diele': (_nachtDiele, -20),
  'nacht_huch': (_nachtHuch, -21),
  'nacht_wach': (_nachtWach, -18.5),
  'nacht_ruhe': (_nachtRuhe, -22),
  'nacht_funk': (_nachtFunk, -26),
  'nacht_taste': (_nachtTaste, -25),
  for (var k = 0; k < 3; k++) 'nacht_summ_$k': ((v) => _nachtSumm(k, v), -22),
  'nacht_rums': (_nachtRums, -18.5),
  'nacht_heben': (_nachtHeben, -24),
  'nacht_dietrich': (_nachtDietrich, -23),
  'nacht_seil': (_nachtSeil, -23),
  'nacht_hakt': (_nachtHakt, -21),
  'nacht_laden': (_nachtLaden, -21),
  'nacht_lade': (_nachtLade, -23),
  'nacht_mhm': (_nachtMhm, -22),
  'nacht_hm': (_nachtHm, -21),
  'nacht_geschafft': (_nachtGeschafft, -19),
  'nacht_kreis': (_nachtKreis, -22),
};

/// Eine Kehle, die Tonhöhe und Vokal unterwegs ändert: [f] in Hertz, [m] die beiden Formanten, beides über 0 bis 1.
void _laut(Float64List p, KlangZufall z, double ab, double dauer, double a, double Function(double u) f, (double, double) Function(double u) m, {double hauch = 0.12, double beben = 0, double schnurr = 0, double ein = 0.08, double aus = 0.25}) {
  final s = Schwinger(), w = Wanderer(z, 24), i0 = _n(ab), n = _n(dauer);
  var t1 = 0.0, b1 = 0.0, t2 = 0.0, b2 = 0.0, t3 = 0.0, b3 = 0.0;
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final u = i / n, t = i / musikRate;
    final (f1, f2) = m(u);
    final h = f(u) * (1 + 0.01 * w.schritt() + beben * math.sin(zweiPi * 6.2 * t));
    final x = s.saege(h) * (1 - schnurr * (0.5 + 0.5 * math.sin(zweiPi * 27 * t))) + hauch * z.rauschen();
    double g(double fr) => 2 * math.sin(math.pi * math.min(fr, musikRate / 7) / musikRate);
    t1 += g(f1) * b1;
    b1 += g(f1) * (x - t1 - 0.2 * b1);
    t2 += g(f2) * b2;
    b2 += g(f2) * (x - t2 - 0.14 * b2);
    t3 += g(3400) * b3;
    b3 += g(3400) * (x - t3 - 0.2 * b3);
    p[i0 + i] += a * (0.2 * b1 + 0.12 * b2 + 0.035 * b3) * weich(u / ein) * weich((1 - u) / aus);
  }
}

/// Die Katze des Hauses. Sie wurde angeleuchtet und möchte darüber sprechen. Vier Beschwerden, von knapp bis ausführlich.
Bus _nachtMiau(int v) {
  final z = KlangZufall(12100 + v);
  final (f, dauer) = const [(560.0, 0.74), (640.0, 0.5), (500.0, 1.05), (600.0, 0.62)][v % 4];
  final p = Float64List(_n(dauer + 0.35));
  // „Mi“ mit geschlossenem Maul, „a“ weit offen, „u“ nachtragend.
  double hoehe(double u) => f * (0.86 + 0.42 * weich(u / 0.3) - 0.5 * weich((u - 0.42) / 0.55) + (v % 4 == 2 ? 0.1 * math.sin(zweiPi * 2.2 * u) : 0));
  (double, double) maul(double u) {
    final auf = weich((u - 0.1) / 0.3) * weich((1 - u) / 0.42), vorn = 1 - weich((u - 0.08) / 0.5);
    return (380 + 760 * auf, 1000 + 700 * auf + 1500 * vorn);
  }

  _laut(p, z, 0.01, dauer, 1, hoehe, maul, hauch: 0.1, beben: 0.008, ein: 0.12, aus: 0.3);
  // Danach gurrt sie noch, weil sie recht hat.
  if (v.isOdd) _laut(p, z, dauer + 0.05, 0.24, 0.4, (u) => 250 + 90 * u, (_) => (420, 1300), hauch: 0.2, schnurr: 0.9);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.4, ziel: 0.7);
}

/// Auf die Badeente getreten. Sie holt Luft, sie quietscht, und beim Loslassen quietscht sie noch einmal, nach innen.
Bus _nachtEnte(int v) {
  final z = KlangZufall(12110 + v), p = Float64List(_n(0.95)), f = const [820.0, 920.0, 760.0, 1010.0][v % 4];
  void quiek(double ab, double dauer, double a, double von, double bis) {
    final s = Schwinger(), rohr = Filter.band(2100, q: 1.6), bauch = Filter.band(1150, q: 1.2), i0 = _n(ab), n = _n(dauer);
    for (var i = 0; i < n; i++) {
      final u = i / n, t = i / musikRate, druck = weich(u / 0.12) * weich((1 - u) / 0.22);
      final h = von * math.pow(bis / von, u) * (1 + 0.1 * (druck - 1)) * (1 + 0.03 * math.sin(zweiPi * 31 * t));
      final x = s.puls(h, 0.24) + 0.25 * z.rauschen();
      p[i0 + i] += a * druck * (0.6 * rohr.schritt(x) + 0.5 * bauch.schritt(x));
    }
  }

  // Die Luft kommt vor dem Ton.
  _stoss(p, z, 0.0, 0.25, 0.02, [Filter.band(1700, q: 0.6)], an: 0.012);
  quiek(0.018, 0.2, 0.8, f * 1.05, f * 1.32);
  quiek(0.24, 0.1, 0.5, f * 1.3, f * 0.92);
  // Und nun langsam, langsam wieder aufstehen.
  _stoss(p, z, 0.42, 0.12, 0.05, [Filter.band(2300, q: 0.6)], an: 0.05);
  quiek(0.47, 0.3, 0.3, f * 0.7, f * 1.02);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.35, ziel: 0.72);
}

/// Eine Murmel. Sie springt, sie rollt, sie rollt weiter, und sie findet das einzige Tischbein im Raum.
Bus _nachtMurmel(int v) {
  final z = KlangZufall(12120 + v), p = Float64List(_n(2.1));
  const glas = [(3350.0, 1.0, 0.035), (5480.0, 0.6, 0.024), (7900.0, 0.3, 0.014)], brett = [(212.0, 1.0, 0.05), (395.0, 0.6, 0.035), (760.0, 0.3, 0.02)];
  void tick(double t, double a) {
    _stoss(p, z, t, 0.2 * a, 0.0009, [Filter.hoch(1800)]);
    _koerper(p, z, t, 0.3 * a, glas, streu: 0.02);
    _koerper(p, z, t, 0.42 * a, brett, streu: 0.05);
  }

  var t = 0.004, d = 0.2 + 0.03 * v, a = 1.0;
  while (d > 0.018) {
    tick(t, a);
    t += d;
    d *= 0.62;
    a *= 0.66;
  }
  // Rollen heißt: viele kleine Fugen. Von Diele zu Diele klackt es doppelt.
  final ende = 1.62 + 0.12 * v, fuge = 0.17 + 0.02 * v;
  var naechste = t + fuge;
  while (t < ende) {
    _stoss(p, z, t, 0.05 + 0.05 * z.naechste(), 0.003, [Filter.band(900 + 900 * z.naechste(), q: 1.1)]);
    _korn(p, z, t, 0.03, 2800, 5200, 0.012);
    if (t > naechste) {
      tick(t, 0.24);
      tick(t + 0.022, 0.13);
      naechste += fuge * (1.05 + 0.1 * z.naechste());
    }
    t += 0.006 + 0.007 * z.naechste();
  }
  tick(ende + 0.01, 0.6);
  tick(ende + 0.13, 0.12);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.7);
}

/// Die Diele, vor der Oma gewarnt hat. Sie knarrt nicht, sie erzählt.
Bus _nachtDiele(int v) {
  final z = KlangZufall(12130 + v);
  final (dauer, f, um) = const [(0.9, 330.0, 1), (0.62, 415.0, -1), (1.15, 290.0, 1), (0.8, 370.0, -1)][v % 4];
  final p = Float64List(_n(dauer + 0.75)), holz = [(f, 1.0, 0.04), (f * 1.68, 0.75, 0.03), (f * 2.83, 0.5, 0.018), (f * 4.4, 0.2, 0.01)];
  _stoss(p, z, 0.002, 0.3, 0.008, [Filter.tief(700)]);
  _koerper(p, z, 0.002, 0.3, const [(92, 1, 0.1), (171, 0.6, 0.07)]);
  _angel(p, z, 0.06, dauer, 0.34, um > 0 ? 17 : 62, um > 0 ? 88 : 21, holz);
  // Der Fuß geht ganz vorsichtig wieder herunter. Das hilft nichts.
  _angel(p, z, dauer + 0.2, 0.3, 0.2, 44, 70, [for (final (x, a, t) in holz) (x * 1.12, a, t)]);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.5, ziel: 0.62);
}

/// „Huch!“, aber so leise, wie man es sagt, wenn man an einem Seil vor einem fremden Fenster hängt.
Bus _nachtHuch(int v) {
  final z = KlangZufall(12140 + v), p = Float64List(_n(0.85)), f = const [250.0, 178.0, 310.0][v % 3];
  // Erst die Luft hinein, dann das u, dann das ch.
  _stoss(p, z, 0.0, 0.22, 0.03, [Filter.band(1500, q: 0.7)], an: 0.1);
  _laut(p, z, 0.17, 0.2, 0.9, (u) => f * (1.35 - 0.3 * u), (u) => (360 + 40 * u, 900 - 100 * u), hauch: 0.5, ein: 0.1, aus: 0.3);
  _stoss(p, z, 0.34, 0.34, 0.045, [Filter.band(1350, q: 1.1)], an: 0.03);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.58);
}

/// Jemand sitzt aufrecht im Bett: Die Matratze springt, die Nachtmütze kommt etwas später an, und dann ein sehr kurzes „Hm?“
Bus _nachtWach(int v) {
  final z = KlangZufall(12150 + v), p = Float64List(_n(1.7)), feder = const [98.0, 110.0, 87.3][v % 3], stimme = const [138.0, 208.0, 118.0][v % 3];
  _stoss(p, z, 0.0, 0.5, 0.05, [Filter.band(620, q: 0.5)], an: 0.03, rosa: true);
  // Drei Sprungfedern, die seit Jahren verschiedener Meinung sind.
  for (final (k, (t, r, a)) in const [(0.02, 1.0, 1.0), (0.09, 1.33, 0.6), (0.17, 0.89, 0.5)].indexed) {
    var ph = 0.0;
    for (var i = 0; i < _n(0.8); i++) {
      final s = i / musikRate, h = feder * r * (1 + 0.55 * math.exp(-s * 11)) * (1 + 0.09 * math.exp(-s * 3) * math.sin(zweiPi * (10.5 - k) * s));
      ph += zweiPi * h / musikRate;
      final i0 = _n(t) + i;
      if (i0 < p.length) p[i0] += 0.34 * a * weich(s / 0.002) * math.exp(-s * 5.5) * (math.sin(ph) + 0.6 * math.sin(3.01 * ph) * math.exp(-s * 5) + 0.42 * math.sin(6.3 * ph) * math.exp(-s * 9));
    }
  }
  _koerper(p, z, 0.24, 0.4, const [(146, 1, 0.06), (322, 0.6, 0.04), (610, 0.3, 0.02)]);
  _laut(p, z, 0.86, 0.34, 0.8, (u) => stimme * (0.92 + 0.62 * weich((u - 0.25) / 0.7)), (u) => (290 + 40 * u, 1050), hauch: 0.14, ein: 0.1, aus: 0.16);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.8);
}

/// Und wieder hin: ein Gähnen, das Kissen, und nach einer Sekunde der erste Schnarcher.
Bus _nachtRuhe(int v) {
  final z = KlangZufall(12160 + v), p = Float64List(_n(3.1)), f = const [130.0, 215.0, 112.0][v % 3];
  _laut(p, z, 0.02, 0.8, 0.55, (u) => f * (1.45 - 0.55 * u), (u) => (420 + 320 * math.sin(math.pi * u), 1150 - 200 * u), hauch: 0.6, ein: 0.3, aus: 0.4);
  _stoss(p, z, 0.86, 0.6, 0.06, [Filter.tief(520)], an: 0.03, rosa: true);
  _stoss(p, z, 0.9, 0.3, 0.12, [Filter.band(900, q: 0.5)], an: 0.06, rosa: true);
  // Der Schnarcher: rau hinein, ein Pfeifen hinaus.
  final s = Schwinger(), rachen = Filter.band(230, q: 1.3), nase = Filter.band(520, q: 1.4);
  for (var i = 0; i < _n(0.75); i++) {
    final u = i / _n(0.75), x = s.saege((v.isOdd ? 62 : 47) * (1 + 0.15 * math.sin(math.pi * u))) * (0.6 + 0.4 * z.rauschen()) + 0.2 * z.rauschen();
    p[_n(1.55) + i] += 0.42 * (rachen.schritt(x) + 0.6 * nase.schritt(x)) * math.pow(math.sin(math.pi * math.min(1, u * 1.12)).abs(), 1.3);
  }
  var ph = 0.0;
  for (var i = 0; i < _n(0.5); i++) {
    final u = i / _n(0.5);
    ph += zweiPi * (1180 - 260 * u + 30 * math.sin(zweiPi * 5 * u)) / musikRate;
    p[_n(2.45) + i] += 0.035 * math.sin(math.pi * u) * (math.sin(ph) + 0.4 * z.rauschen());
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.25, ziel: 0.6);
}

/// Oma ist dran: Die Taste klackt, es rauscht kurz auf, und das Rauschen klappt wieder zu.
Bus _nachtFunk(int v) {
  final z = KlangZufall(12170 + v), p = Float64List(_n(0.24)), dauer = 0.07 + 0.012 * v, r = Filter.band(1750 + 120.0 * v, q: 0.8), hoch = Filter.hoch(500);
  _stoss(p, z, 0.001, 0.3, 0.0012, [Filter.band(2300, q: 0.8)]);
  _koerper(p, z, 0.001, 0.2, const [(1240, 1, 0.012), (2650, 0.6, 0.008)], streu: 0.05);
  for (var i = 0; i < _n(dauer); i++) {
    final s = i / musikRate;
    p[_n(0.008) + i] += 0.3 * hoch.schritt(r.schritt(z.rauschen())) * weich(s / 0.004) * weich((dauer - s) / 0.006);
  }
  _stoss(p, z, 0.014 + dauer, 0.2, 0.0016, [Filter.tief(1500)]);
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.08, ziel: 0.5);
}

/// Der eigene Ruf: Daumen auf die Taste, Daumen wieder weg.
Bus _nachtTaste(int v) {
  final z = KlangZufall(12180 + v), p = Float64List(_n(0.2));
  for (final (t, a, f) in [(0.002, 1.0, 1450.0), (0.082 + 0.008 * v, 0.6, 1820.0)]) {
    _stoss(p, z, t, 0.4 * a, 0.0011, [Filter.band(f * 1.6, q: 0.8)]);
    _koerper(p, z, t, 0.42 * a, [(f, 1, 0.014), (f * 2.1, 0.5, 0.009), (410, 0.7, 0.02)], streu: 0.04);
  }
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.06, ziel: 0.5);
}

/// Wer Wache hat, summt: „Schlaf, Kindlein, schlaf“, drei Töne hinunter, eine ältere Stimme und eine tiefe. Der dritte ruht sich aus.
Bus _nachtSumm(int k, int v) {
  final z = KlangZufall(12190 + 10 * k + v), dauer = const [0.95, 0.9, 1.7][k], p = Float64List(_n(dauer + 0.1));
  final f = frequenz(const [64, 62, 60][k] - (v.isOdd ? 12 : 0) + 3);
  _laut(p, z, 0.012, dauer, 1, (u) => f * (1 - 0.05 * math.exp(-u * 16)), (u) => (280, 950 + 60 * math.sin(math.pi * u)), hauch: 0.06, beben: k == 2 ? 0.007 : 0.003, ein: 0.1, aus: 0.36);
  // Ein wenig Luft, sonst summt eine Maschine.
  _stoss(p, z, 0.0, 0.03, 0.1, [Filter.band(1300, q: 0.5)], an: 0.08);
  return _raum(p, raum: _kammer, hall: 0.22, nach: 0.3, ziel: 0.55);
}

/// Die Standuhr hat den Türrahmen getroffen. Innen antwortet alles, was hängt.
Bus _nachtRums(int v) {
  final z = KlangZufall(12220 + v), p = Float64List(_n(1.5));
  _stoss(p, z, 0.002, 1.0, 0.018, [Filter.tief(380)], an: 0.002);
  _koerper(p, z, 0.002, 1.0, const [(68, 1, 0.16), (121, 0.8, 0.12), (233, 0.5, 0.07), (418, 0.3, 0.04)]);
  _stoss(p, z, 0.004, 0.3, 0.012, [Filter.band(1100, q: 0.6)]);
  final f = const [523.3, 466.2, 587.3][v % 3];
  for (final (r, a, t) in const [(1.0, 1.0, 1.1), (2.4, 0.5, 0.7), (4.1, 0.25, 0.4)]) {
    mode(p, f * r, 0.13 * a, t, ab: _n(0.03));
    mode(p, f * r * 1.006, 0.08 * a, t, ab: _n(0.05));
  }
  for (var k = 0; k < 7; k++) {
    _koerper(p, z, 0.07 + 0.05 * k * (1 + 0.3 * z.naechste()), 0.16 * math.exp(-k / 3), const [(1650, 1, 0.03), (2900, 0.6, 0.02)], streu: 0.1);
  }
  // Absetzen, erst links, dann rechts.
  _koerper(p, z, 0.52, 0.4, const [(96, 1, 0.08), (187, 0.6, 0.05)]);
  _koerper(p, z, 0.66 + 0.03 * v, 0.28, const [(104, 1, 0.08), (201, 0.6, 0.05)]);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.45, ziel: 0.82);
}

/// Anheben: Finger ans Holz, ein kleiner Schnaufer, und unten geht der Fuß vom Boden.
Bus _nachtHeben(int v) {
  final z = KlangZufall(12230 + v), p = Float64List(_n(0.75));
  _stoss(p, z, 0.0, 0.3, 0.03, [Filter.band(1000, q: 0.5)], an: 0.03, rosa: true);
  _angel(p, z, 0.08, 0.22, 0.12, 60, 95, const [(350, 1, 0.03), (610, 0.7, 0.02), (1020, 0.4, 0.012)]);
  _laut(p, z, 0.14, 0.26, 0.4, (u) => (v.isOdd ? 190 : 128) * (1 + 0.12 * u), (_) => (400, 1000), hauch: 1.1, schnurr: 0.5, ein: 0.1, aus: 0.4);
  _koerper(p, z, 0.36, 0.3, const [(118, 1, 0.05), (240, 0.5, 0.03)]);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.25, ziel: 0.5);
}

/// Ein Schlüssel vom Bund probiert das Schloss: Der Bart tastet, die anderen Schlüssel reden mit.
Bus _nachtDietrich(int v) {
  final z = KlangZufall(12240 + v), p = Float64List(_n(0.85));
  for (var k = 0; k < 4; k++) {
    final t = 0.004 + 0.075 * k + 0.02 * z.naechste();
    _stoss(p, z, t, 0.16, 0.0012, [Filter.band(3100, q: 0.8)]);
    _koerper(p, z, t, 0.16, const [(1280, 1, 0.02), (2540, 0.6, 0.014)], streu: 0.08);
  }
  _stoss(p, z, 0.33, 0.5, 0.004, [Filter.band(900, q: 0.8)]);
  _koerper(p, z, 0.33, 0.42, const [(540, 1, 0.03), (1190, 0.6, 0.02), (2210, 0.4, 0.014)]);
  for (var k = 0; k < 7; k++) {
    final t = 0.05 + 0.6 * z.naechste();
    _koerper(p, z, t, 0.08 + 0.06 * z.naechste(), const [(4150, 1, 0.09), (5820, 0.7, 0.07), (7630, 0.4, 0.04)], streu: 0.12);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.16, ziel: 0.55);
}

/// Ein Stück Seil über die Rolle. Oma hat sie geölt, 1931.
Bus _nachtSeil(int v) {
  final z = KlangZufall(12250 + v), p = Float64List(_n(0.72));
  _stoss(p, z, 0.0, 0.26, 0.09, [Filter.band(620, q: 0.5)], an: 0.06, rosa: true);
  for (var t = 0.02; t < 0.4; t += 0.03 + 0.012 * z.naechste()) {
    _koerper(p, z, t, 0.12, const [(410, 1, 0.02), (930, 0.6, 0.014)], streu: 0.12);
  }
  final f = const [1240.0, 1390.0, 1130.0, 1310.0][v % 4];
  var ph = 0.0;
  for (var i = 0; i < _n(0.24); i++) {
    final u = i / _n(0.24);
    ph += zweiPi * f * (1 + 0.16 * u + 0.02 * math.sin(zweiPi * 3 * u)) / musikRate;
    p[_n(0.14) + i] += 0.07 * math.sin(math.pi * u) * (math.sin(ph) + 0.5 * math.sin(2 * ph) + 0.25 * math.sin(3 * ph));
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.2, ziel: 0.52);
}

/// Der Knoten steckt in der Rolle: Ruck, und das ganze Seil summt wie eine Bassgeige.
Bus _nachtHakt(int v) {
  final z = KlangZufall(12260 + v), p = Float64List(_n(0.95)), f = v.isOdd ? 82.4 : 73.4;
  _stoss(p, z, 0.002, 0.7, 0.008, [Filter.tief(900)]);
  _koerper(p, z, 0.002, 0.5, const [(310, 1, 0.04), (705, 0.6, 0.025), (1580, 0.4, 0.014)]);
  for (var k = 1; k <= 6; k++) {
    mode(p, f * k * (1 + 0.0012 * k * k), 0.34 / k, 0.7 / math.sqrt(k), ab: _n(0.004));
  }
  _stoss(p, z, 0.2, 0.14, 0.03, [Filter.band(1500, q: 0.6)], an: 0.02);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.66);
}

/// Der Fensterladen geht auf, ein kleines Stück, und noch ein kleines Stück.
Bus _nachtLaden(int v) {
  final z = KlangZufall(12270 + v), p = Float64List(_n(1.0)), f = v.isOdd ? 690.0 : 610.0;
  _koerper(p, z, 0.002, 0.3, const [(420, 1, 0.03), (880, 0.6, 0.02)]);
  _angel(p, z, 0.04, 0.3, 0.24, 70, 120, [(f, 1, 0.05), (f * 1.52, 0.8, 0.04), (f * 2.7, 0.4, 0.02)]);
  _angel(p, z, 0.46, 0.36, 0.2, 110, 64, [(f * 1.1, 1, 0.05), (f * 1.66, 0.8, 0.04), (f * 2.9, 0.4, 0.02)]);
  _koerper(p, z, 0.86, 0.24, const [(186, 1, 0.06), (402, 0.5, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.2, ziel: 0.6);
}

/// Eine Schublade, die weiß, dass man sie leise aufziehen will.
Bus _nachtLade(int v) {
  final z = KlangZufall(12280 + v), p = Float64List(_n(1.0)), dauer = 0.5 + 0.08 * v;
  _koerper(p, z, 0.002, 0.24, const [(1450, 1, 0.03), (2300, 0.6, 0.02)]);
  final holz = Filter.band(480, q: 0.6), w = Wanderer(z, 18), r = RosaRauschen(z);
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer);
    p[_n(0.05) + i] += 0.5 * holz.schritt(r.schritt() * 2) * math.sin(math.pi * u) * (0.7 + 0.5 * w.schritt());
  }
  for (var k = 0; k < 5; k++) {
    _koerper(p, z, 0.1 + dauer * z.naechste(), 0.09, const [(2900, 1, 0.05), (4300, 0.6, 0.04)], streu: 0.14);
  }
  _koerper(p, z, 0.06 + dauer, 0.4, const [(162, 1, 0.07), (330, 0.7, 0.05), (590, 0.3, 0.03)]);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.25, ziel: 0.58);
}

/// Am anderen Ende der Leitung: „Mhm“, zufrieden. Und das Gegenteil, das ein Fragezeichen hat.
Bus _nachtMhm(int v) => _durchsTelefon(v, (p, z, f) {
  _laut(p, z, 0.02, 0.17, 0.8, (u) => f * (1.02 - 0.06 * u), (_) => (270, 1000), hauch: 0.08, ein: 0.14, aus: 0.3);
  _laut(p, z, 0.23, 0.3, 1, (u) => f * (1.18 + 0.12 * math.sin(math.pi * u)), (_) => (290, 1050), hauch: 0.1, ein: 0.12, aus: 0.4);
}, 0.62);

Bus _nachtHm(int v) => _durchsTelefon(v + 4, (p, z, f) {
  _laut(p, z, 0.02, 0.52, 1, (u) => f * (0.9 - 0.08 * math.sin(math.pi * u) + 0.55 * math.pow(u, 2.4)), (u) => (280 + 60 * u, 980), hauch: 0.12, schnurr: 0.25, ein: 0.12, aus: 0.14);
}, 0.66);

Bus _durchsTelefon(int v, void Function(Float64List p, KlangZufall z, double f) male, double dauer) {
  final z = KlangZufall(12290 + v), p = Float64List(_n(dauer));
  male(p, z, const [132.0, 205.0, 116.0][v % 3]);
  for (var i = 0; i < p.length; i++) {
    p[i] = 0.7 * math.max(-1, math.min(1, p[i] * 2.6)) + 0.006 * z.rauschen();
  }
  Filter.hoch(420).lauf(p);
  Filter.tief(2900).lauf(p);
  return _raum(p, ziel: 0.6);
}

/// Das Zimmer ist geschafft: Omas Küchenlied, die ersten fünf Töne, auf dem Glockenspiel, und zwei Stricknadeln klatschen Beifall.
Bus _nachtGeschafft(int v) {
  final z = KlangZufall(12300 + v), b = Bus(_n(1.5), ring: false);
  final lauf = v.isOdd ? const [67, 71, 74, 79, 83] : const [67, 69, 71, 74, 79];
  for (final (i, t) in const [0.004, 0.13, 0.26, 0.39, 0.65].indexed) {
    b.mische(celesta(frequenz(lauf[i] + 12), 0.4, 0.62 + 0.06 * i, z), _n(t), g: 0.8, lage: -0.24 + 0.12 * i);
    b.mische(pizzicato(frequenz(lauf[i]), 0.16, 0.6, z), _n(t), g: 0.6, lage: 0.2 - 0.1 * i);
  }
  final p = Float64List(_n(0.6));
  for (final t in const [0.004, 0.12, 0.24, 0.3, 0.42]) {
    _stoss(p, z, t, 0.2, 0.0009, [Filter.hoch(2200)]);
    _koerper(p, z, t, 0.24, const [(2650, 1, 0.022), (4120, 0.7, 0.016), (6300, 0.3, 0.01)], streu: 0.04);
  }
  b.mische(Probe.mono(p), _n(0.78), g: 0.4, lage: 0.3);
  return _imVariete(b, hall: 0.1, nach: 0.3);
}

/// Auf dem alten Foto: Der Buntstift geht zweimal herum. Dann fällt der Groschen.
Bus _nachtKreis(int v) {
  final z = KlangZufall(12310 + v), p = Float64List(_n(1.55));
  final papier = Filter.band(2700, q: 0.7), koerper = Filter.band(720, q: 0.8), w = Wanderer(z, 60);
  for (var i = 0; i < _n(0.85); i++) {
    final u = i / _n(0.85), tempo = 0.55 + 0.45 * math.sin(zweiPi * 4 * u - 1);
    final x = z.rauschen() * (0.6 + 0.6 * w.schritt());
    p[_n(0.01) + i] += (0.16 * papier.schritt(x) + 0.12 * koerper.schritt(x)) * tempo * weich(u / 0.03) * weich((1 - u) / 0.05);
  }
  for (final (t, f, a) in [(0.94, 1318.5, 0.6), (1.06, 1760.0 + 215 * v, 0.9)]) {
    for (final (r, g, d) in const [(1.0, 1.0, 0.6), (2.0, 0.3, 0.35), (3.9, 0.2, 0.16)]) {
      mode(p, f * r, 0.26 * a * g, d, ab: _n(t));
    }
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.6);
}
