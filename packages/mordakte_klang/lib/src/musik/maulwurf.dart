part of 'geraeusche.dart';

// „Maulwurf im Haus“: sechs Klänge für eine Nacht, in der jeder unschuldig ist. Alle leise genug, dass man
// daneben flüstern kann, und keiner verrät etwas, das nicht ohnehin auf dem Tisch liegt.

final Map<String, (Bus Function(int v), double)> _maulwurf = {
  'maul_umschlag': (_maulUmschlag, -22),
  'maul_sauber': (_maulSauber, -20),
  'maul_patzer': (_maulPatzer, -18.5),
  'maul_laterne_eins': ((v) => _maulLaterne(0), -19),
  'maul_laterne_zwei': ((v) => _maulLaterne(1), -19),
  'maul_laterne_drei': ((v) => _maulLaterne(2), -19),
  'maul_huegel': (_maulHuegel, -18),
  'maul_zentrale': (_maulZentrale, -19.5),
};

/// Der Umschlag geht auf: ein Daumen unter der Lasche, der Kleber gibt nach, und die Karten rutschen heraus.
Bus _maulUmschlag(int v) {
  final z = KlangZufall(9200 + v), p = Float64List(_n(1.0)), riss = 0.34 + 0.05 * v;
  _streift(p, z, 0.02, riss, 0.4, [Filter.band(2300 + 250.0 * v, q: 0.8), Filter.hoch(700)], unruhe: 0.9, rau: 190, steil: 0.9);
  for (var k = 0; k < 46; k++) {
    _korn(p, z, 0.03 + riss * z.naechste(), 0.24 * math.pow(z.naechste(), 2.5), 1300, 6200, 0.006);
  }
  _papier(p, z, riss + 0.04, 0.2, a: 0.55, hoch: 4300, knitter: 0.7);
  for (final (t, a) in [(riss + 0.25, 0.5), (riss + 0.33, 0.36), (riss + 0.4, 0.22)]) {
    _stoss(p, z, t, 0.5 * a, 0.0035, [Filter.tief(2400), Filter.hoch(170)]);
    _koerper(p, z, t, 0.4 * a, const [(176, 1, 0.06), (345, 0.6, 0.04), (760, 0.3, 0.024)], streu: 0.05);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.7);
}

/// Eine saubere Karte: Notburgas Bleistift macht einen Haken, und die Lampe daneben nickt. Im Spiel wird der Ton
/// mit jeder Karte höher.
Bus _maulSauber(int v) {
  final z = KlangZufall(9210 + v), p = Float64List(_n(1.1)), f = 622.3;
  _streift(p, z, 0.005, 0.07, 0.4, [Filter.band(3100, q: 1.2)], unruhe: 0.6, rau: 120);
  _streift(p, z, 0.085, 0.13, 0.5, [Filter.band(3700, q: 1.2)], unruhe: 0.6, rau: 140, steil: 0.6);
  _stoss(p, z, 0.215, 0.2, 0.002, [Filter.band(1700, q: 0.8)]);
  for (final (t, n, a) in [(0.12, f, 0.55), (0.24, f * 1.5, 0.8)]) {
    for (final (r, k, d) in const [(1.0, 1.0, 0.36), (2.76, 0.22, 0.12), (5.4, 0.08, 0.05), (0.5, 0.25, 0.3)]) {
      mode(p, n * r, 0.22 * a * k, d, ab: _n(t));
    }
  }
  return _raum(p, raum: _kammer, hall: 0.24, nach: 0.35, ziel: 0.7);
}

/// Eine Karte mit Maulwurf: Zwei Pfoten graben, es rumst, und etwas Kleines niest.
Bus _maulPatzer(int v) {
  final z = KlangZufall(9220 + v), p = Float64List(_n(1.35));
  for (final (k, t) in const [0.01, 0.13, 0.235, 0.33].indexed) {
    _streift(p, z, t, 0.085, 0.62 - 0.06 * k, [Filter.band(760 + 130.0 * (k.isOdd ? 1 : 0), q: 0.7), Filter.hoch(180)], unruhe: 1, rau: 70, steil: 0.7);
    for (var n = 0; n < 9; n++) {
      _korn(p, z, t + 0.02 + 0.09 * z.naechste(), 0.26 * math.pow(z.naechste(), 2), 420, 2100, 0.012);
    }
  }
  _stoss(p, z, 0.46, 0.9, 0.028, [Filter.tief(300)], an: 0.004);
  _koerper(p, z, 0.46, 0.7, const [(84, 1, 0.16), (131, 0.7, 0.12), (236, 0.4, 0.07)]);
  // Hatschi, in der Größe eines Hausschuhs.
  final s1 = Schwinger(z.naechste()), nase = Filter.band(1650, q: 2.4), luft = Filter.band(3300, q: 0.8);
  for (var i = 0; i < _n(0.42); i++) {
    final s = i / musikRate, j = _n(0.74) + i;
    final hol = weich(s / 0.05) * weich((0.17 - s) / 0.05), aus = s < 0.2 ? 0.0 : weich((s - 0.2) / 0.008) * math.exp(-(s - 0.2) / 0.05);
    final f = s < 0.2 ? 610 + 900 * s : 980 - 1500 * (s - 0.2);
    p[j] += 0.3 * hol * nase.schritt(s1.saege(f)) + aus * (0.34 * luft.schritt(z.rauschen()) + 0.26 * nase.schritt(s1.saege(f)));
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.8);
}

/// Eine Laterne geht an. Von der ersten bis zur dritten steigt der Ton, und die dritte bleibt stehen.
Bus _maulLaterne(int stufe) {
  final z = KlangZufall(9231 + stufe), p = Float64List(_n(2.0));
  // Türchen auf, Zündholz, Gas.
  _koerper(p, z, 0.01, 0.3, const [(1850, 1, 0.05), (3120, 0.7, 0.035), (820, 0.5, 0.04)]);
  _streift(p, z, 0.12, 0.13, 0.5, [Filter.band(3500, q: 0.9)], unruhe: 0.8, rau: 170, steil: 0.7);
  final flamme = Filter.band(900, q: 0.5), rosa = RosaRauschen(z), w = Wanderer(z, 14);
  for (var i = 0; i < _n(1.1); i++) {
    final s = i / musikRate;
    p[_n(0.25) + i] += flamme.schritt(rosa.schritt()) * weich(s / 0.03) * (0.5 * math.exp(-s / 0.09) + 0.14 * math.exp(-s / 0.5)) * (1 + 0.5 * w.schritt()) * 1.6;
  }
  // Das Glas wird warm: Es, G, B, wie in der Musik.
  final toene = [
    for (var k = 0; k <= stufe; k++) (0.36 + 0.16 * k, const [622.3, 784.0, 932.3][k]),
    if (stufe == 2) (0.86, 1244.5),
  ];
  for (final (t, f) in toene) {
    for (final (r, a, d) in const [(1.0, 1.0, 0.62), (2.0, 0.24, 0.34), (2.74, 0.2, 0.2), (5.38, 0.07, 0.08)]) {
      mode(p, f * r, 0.17 * a, d, ab: _n(t));
    }
  }
  _koerper(p, z, 0.62, 0.2, const [(1620, 1, 0.045), (2890, 0.7, 0.03)]);
  return _raum(p, raum: _gang, hall: 0.22, nach: 0.6, ziel: 0.74);
}

/// Das Parkett hebt sich: Es knarrt, eine Leiste springt, Erde rieselt, und dann ist da ein Hügel.
Bus _maulHuegel(int v) {
  final z = KlangZufall(9240 + v), p = Float64List(_n(2.1));
  for (var k = 0; k < 6; k++) {
    _streift(p, z, 0.02 + 0.115 * k, 0.09, 0.2 + 0.07 * k, [Filter.band(520 + 60.0 * (k % 2), q: 0.7)], unruhe: 1, rau: 60, steil: 0.7);
  }
  _knarzt(p, z, 0.24, 0.52, 0.4, 34, 92 + 8.0 * v, const [(228, 1, 0.024), (517, 0.7, 0.018), (980, 0.35, 0.011)]);
  _stoss(p, z, 0.8, 1.0, 0.004, [Filter.band(1500, q: 0.6)]);
  _koerper(p, z, 0.8, 0.95, const [(262, 1, 0.09), (560, 0.8, 0.06), (1110, 0.5, 0.035), (1900, 0.25, 0.02)], streu: 0.04);
  _stoss(p, z, 0.83, 0.9, 0.05, [Filter.tief(240)], an: 0.006);
  for (var k = 0; k < 90; k++) {
    final t = 0.84 + 0.95 * math.pow(z.naechste(), 1.7);
    _korn(p, z, t, 0.3 * math.pow(z.naechste(), 2) * (1.9 - t), 380, 2600, 0.014);
  }
  _stoss(p, z, 0.9, 0.34, 0.2, [Filter.band(800, q: 0.5)], an: 0.05, rosa: true);
  // Die Leiste legt sich noch zweimal hin.
  for (final (t, a) in const [(1.12, 0.42), (1.23, 0.24), (1.3, 0.12)]) {
    _stoss(p, z, t, 0.4 * a, 0.0025, [Filter.tief(3000), Filter.hoch(200)]);
    _koerper(p, z, t, 0.6 * a, const [(372, 1, 0.05), (790, 0.7, 0.035), (1480, 0.35, 0.02)], streu: 0.05);
  }
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.4, ziel: 0.84);
}

/// Die Nachtzentrale ruft an: zweimal kurz, wie es nur das Haustelefon tut, dann nimmt jemand ab.
Bus _maulZentrale(int v) {
  final z = KlangZufall(9250 + v), p = Float64List(_n(1.9));
  _Moden schale(double f) => [(f, 0.5, 0.42), (f * 1.007, 0.25, 0.36), (f * 2.33, 0.36, 0.24), (f * 3.9, 0.2, 0.14), (f * 5.7, 0.1, 0.08)];
  final a = schale(742), c = schale(934);
  for (final ab in const [0.01, 0.5]) {
    var t = ab;
    for (var k = 0; t < ab + 0.27; k++) {
      _koerper(p, z, t, 0.2, k.isEven ? a : c, streu: 0.0005);
      _stoss(p, z, t, 0.08, 0.001, [Filter.hoch(2300)]);
      t += 1 / 33;
    }
  }
  // Hörer von der Gabel, die Schnur wippt, und die Leitung rauscht ein wenig.
  _stoss(p, z, 1.05, 0.5, 0.003, [Filter.band(1300, q: 0.6)]);
  _koerper(p, z, 1.05, 0.5, const [(410, 1, 0.04), (880, 0.7, 0.028), (1720, 0.4, 0.016)]);
  _koerper(p, z, 1.13, 0.24, const [(530, 1, 0.03), (1240, 0.6, 0.02)]);
  final leitung = Filter.band(1500, q: 0.7);
  for (var i = 0; i < _n(0.6); i++) {
    final s = i / musikRate;
    p[_n(1.16) + i] += 0.05 * leitung.schritt(z.rauschen()) * weich(s / 0.02) * weich((0.6 - s) / 0.3);
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.18, nach: 0.35, ziel: 0.6);
}
