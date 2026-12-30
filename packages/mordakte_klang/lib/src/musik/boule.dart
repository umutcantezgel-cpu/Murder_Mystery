part of 'geraeusche.dart';

// Boule im Stadtpark: Kugeln aus Stahl, ein Schweinchen aus Buchsbaum, ein Platz aus Kies. Eine Kugel wiegt mehr als ein
// halbes Kilo. Man hört zuerst das Gewicht und dann die Steine, die davor weglaufen.

final Map<String, (Bus Function(int v), double)> _boule = {
  'boule_kies': (_bouleKies, -20),
  'boule_schnee': (_bouleSchnee, -21.5),
  'boule_klack': (_bouleKlack, -18.5),
  'boule_sau': (_bouleSau, -20.5),
  'boule_sau_kies': (_bouleSauKies, -24),
  'boule_balken': (_bouleBalken, -19.5),
  'boule_rollt': (_bouleRollt, -23.5),
  'boule_hand': (_bouleHand, -24),
  'boule_schwung': (_bouleSchwung, -26),
  'boule_mass': (_bouleMass, -22),
  'boule_kiste': (_bouleKiste, -19.5),
};

/// Kieselsteine, die auseinanderspringen: [zahl] Stück ab [ab], die meisten gleich, ein paar später.
void _kiesel(Float64List p, KlangZufall z, double ab, double dauer, double a, int zahl, {double hoch = 1}) {
  for (var k = 0; k < zahl; k++) {
    final x = math.pow(z.naechste(), 2.0).toDouble(), st = a * math.pow(z.naechste(), 2.4) * (1 - 0.7 * x), t = ab + dauer * x;
    _korn(p, z, t, st * 0.5, 1200 * hoch, 6200 * hoch, 0.012);
    _stoss(p, z, t, st * 0.5, 0.0018, [Filter.band((1500 + 3000 * z.naechste()) * hoch, q: 1)]);
  }
}

/// Die Moden einer hohlen Stahlkugel: hoch und kurz, weil eine Hand oder der Kies sie gleich wieder dämpft.
const _Moden _stahlkugel = [(3150, 0.55, 0.05), (5230, 1, 0.075), (7410, 0.6, 0.06), (9870, 0.32, 0.045), (12600, 0.14, 0.03)];

/// Sie landet: Gewicht, eine Mulde, Steinchen, und sie setzt sich noch einmal.
Bus _bouleKies(int v) {
  final z = KlangZufall(9700 + v), p = Float64List(_n(0.62)), f = const [96.0, 108.0, 88.0, 102.0][v % 4];
  _koerper(p, z, 0.003, 0.75, [(f, 1, 0.11), (f * 1.9, 0.45, 0.07), (f * 3.1, 0.2, 0.04)]);
  _stoss(p, z, 0.002, 0.8, 0.013, [Filter.tief(520)], an: 0.002);
  _stoss(p, z, 0.003, 0.5, 0.022, [Filter.band(1500, q: 0.6)], an: 0.003, rosa: true);
  _koerper(p, z, 0.003, 0.05, _stahlkugel);
  _kiesel(p, z, 0.004, 0.2, 0.85, 90);
  _kiesel(p, z, 0.13 + 0.03 * z.naechste(), 0.16, 0.4, 34);
  for (var k = 0; k < 5; k++) {
    _korn(p, z, 0.2 + 0.24 * z.naechste(), 0.12, 1800, 4800, 0.02);
  }
  return _raum(p, hall: 0.06, nach: 0.12, ziel: 0.76);
}

/// Im Winter: Sie verschwindet bis zur Hälfte, und der Schnee knirscht zu.
Bus _bouleSchnee(int v) {
  final z = KlangZufall(9710 + v), p = Float64List(_n(0.55));
  _koerper(p, z, 0.004, 0.6, [(78 + 7.0 * v, 1, 0.1), (150, 0.4, 0.06)]);
  _stoss(p, z, 0.004, 0.8, 0.032, [Filter.tief(640)], an: 0.006, rosa: true);
  for (var k = 0; k < 70; k++) {
    final x = math.pow(z.naechste(), 1.5).toDouble();
    _stoss(p, z, 0.01 + 0.2 * x, 0.34 * (1 - 0.75 * x) * z.naechste(), 0.003, [Filter.band(700 + 1500 * z.naechste(), q: 1.4)]);
  }
  _streift(p, z, 0.17, 0.22, 0.09, [Filter.band(1900, q: 0.6)]);
  return _raum(p, hall: 0.03, nach: 0.08, ziel: 0.7);
}

/// Stahl trifft Stahl. Danach liegen beide woanders, und man hört auch das.
Bus _bouleKlack(int v) {
  final z = KlangZufall(9720 + v), p = Float64List(_n(0.72));
  _stoss(p, z, 0.002, 1.3, 0.0011, [Filter.hoch(1500)], an: 0.0001);
  _stoss(p, z, 0.002, 0.7, 0.004, [Filter.band(2600 + 220.0 * v, q: 0.9)], an: 0.0002);
  _koerper(p, z, 0.002, 0.62, _stahlkugel, streu: 0.02);
  _koerper(p, z, 0.0023, 0.5, [for (final (f, a, t) in _stahlkugel) (f * 1.046, a, t * 1.1)], streu: 0.02);
  _koerper(p, z, 0.002, 0.3, const [(410, 1, 0.03), (890, 0.6, 0.025)]);
  final t = 0.085 + 0.03 * z.naechste();
  _stoss(p, z, t, 0.42, 0.014, [Filter.tief(480)], an: 0.002);
  _koerper(p, z, t, 0.3, const [(104, 1, 0.08), (196, 0.4, 0.05)]);
  _kiesel(p, z, t, 0.24, 0.5, 54);
  if (v.isOdd) {
    // Sie küssen sich noch einmal, ganz leicht.
    _koerper(p, z, 0.2 + 0.02 * v, 0.1, _stahlkugel);
  }
  return _raum(p, hall: 0.09, nach: 0.2, ziel: 0.82);
}

/// Das Schweinchen: Buchsbaum, so groß wie eine Walnuss. Ein helles, trockenes Tock.
Bus _bouleSau(int v) {
  final z = KlangZufall(9730 + v), p = Float64List(_n(0.5)), h = const [1.0, 1.06, 0.95][v % 3];
  _stoss(p, z, 0.002, 0.6, 0.0014, [Filter.band(3000, q: 0.8)], an: 0.0002);
  _koerper(p, z, 0.002, 0.8, [(1720 * h, 1, 0.035), (2890 * h, 0.6, 0.024), (4550 * h, 0.3, 0.015)]);
  _koerper(p, z, 0.002, 0.16, _stahlkugel);
  var t = 0.09 + 0.02 * z.naechste(), a = 0.24, d = 0.075;
  for (var k = 0; k < 4; k++) {
    _koerper(p, z, t, a * 0.6, [(1690 * h, 1, 0.02), (2840 * h, 0.5, 0.014)]);
    _kiesel(p, z, t, 0.03, a, 7, hoch: 1.2);
    t += d;
    d *= 0.78;
    a *= 0.68;
  }
  return _raum(p, hall: 0.08, nach: 0.16, ziel: 0.78);
}

/// Nur das Schweinchen fällt: Es hüpft, weil es nichts wiegt.
Bus _bouleSauKies(int v) {
  final z = KlangZufall(9740 + v), p = Float64List(_n(0.66)), h = const [1.0, 0.94, 1.08][v % 3];
  var t = 0.003, a = 0.7, d = 0.15 + 0.02 * z.naechste();
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, t, a * 0.5, [(1240 * h, 1, 0.018), (2310 * h, 0.5, 0.012)]);
    _stoss(p, z, t, a * 0.4, 0.004, [Filter.band(900, q: 0.8)]);
    _kiesel(p, z, t, 0.05, a * 0.9, 12, hoch: 1.15);
    t += d;
    d *= 0.66;
    a *= 0.62;
  }
  return _raum(p, hall: 0.05, nach: 0.1, ziel: 0.7);
}

/// Zu lang: Der Balken am Rand nimmt sie an, dumpf und ohne Vorwurf.
Bus _bouleBalken(int v) {
  final z = KlangZufall(9750 + v), p = Float64List(_n(0.7)), f = const [152.0, 168.0, 141.0][v % 3];
  _stoss(p, z, 0.002, 0.7, 0.003, [Filter.tief(1800)], an: 0.0004);
  _koerper(p, z, 0.002, 0.95, [(f, 1, 0.16), (f * 2.42, 0.6, 0.1), (f * 4.3, 0.35, 0.06), (f * 6.9, 0.16, 0.035)]);
  _koerper(p, z, 0.002, 0.08, _stahlkugel);
  _knarzt(p, z, 0.05, 0.09, 0.06, 260, 210, [(f * 2.42, 1, 0.05), (f * 4.3, 0.6, 0.04)]);
  final t = 0.17 + 0.03 * z.naechste();
  _stoss(p, z, t, 0.3, 0.012, [Filter.tief(500)], an: 0.002);
  _kiesel(p, z, t, 0.2, 0.42, 36);
  return _raum(p, hall: 0.1, nach: 0.2, ziel: 0.78);
}

/// Sie rollt aus: Steine knacken, immer langsamer, bis einer sie hält.
Bus _bouleRollt(int v) {
  final z = KlangZufall(9760 + v), dauer = const [1.5, 1.15, 1.9][v % 3], p = Float64List(_n(dauer + 0.15));
  var t = 0.0;
  while (t < dauer) {
    final tempo = math.pow(1 - t / dauer, 1.25).toDouble();
    final a = 0.16 + 0.55 * tempo;
    final weg = z.naechste();
    _korn(p, z, t, a * 0.34 * math.pow(weg, 1.6), 900 + 700 * tempo, 3600 + 2200 * tempo, 0.013);
    _stoss(p, z, t, a * 0.42 * math.pow(z.naechste(), 1.6), 0.0024, [Filter.band(1100 + 2100 * z.naechste(), q: 0.9)]);
    if (weg > 0.86) _stoss(p, z, t, a * 0.55, 0.008, [Filter.tief(300)], an: 0.002);
    t += 0.004 + 0.05 * math.pow(1 - tempo, 2.2) + 0.006 * z.naechste();
  }
  // Der letzte Stein: ein kleines, zufriedenes Nachgeben.
  _stoss(p, z, dauer, 0.16, 0.01, [Filter.tief(420)], an: 0.003);
  _kiesel(p, z, dauer, 0.05, 0.16, 8);
  for (var i = 0; i < _n(0.03); i++) {
    p[i] *= i / _n(0.03);
  }
  return _raum(p, hall: 0.04, nach: 0.1, ziel: 0.6);
}

/// Zwei Kugeln in einer Hand: Wer wartet, klackt.
Bus _bouleHand(int v) {
  final z = KlangZufall(9770 + v), p = Float64List(_n(0.75));
  for (final (t, a) in const [
    [(0.004, 0.5), (0.24, 0.3), (0.31, 0.16)],
    [(0.004, 0.36), (0.12, 0.5), (0.42, 0.22)],
    [(0.004, 0.46), (0.36, 0.4)],
  ][v % 3]) {
    _stoss(p, z, t, a * 0.6, 0.001, [Filter.hoch(2000)], an: 0.0001);
    _koerper(p, z, t, a, [for (final (f, k, d) in _stahlkugel) (f, k, d * 0.55)], streu: 0.02);
    _koerper(p, z, t, a * 0.4, const [(620, 1, 0.02)]);
  }
  _streift(p, z, 0.05, 0.5, 0.05, [Filter.band(1500, q: 0.5)]);
  return _raum(p, hall: 0.05, nach: 0.12, ziel: 0.62);
}

/// Der Arm kommt nach vorn: Ärmel, Luft, und die Kugel ist weg.
Bus _bouleSchwung(int v) {
  final z = KlangZufall(9780 + v), p = Float64List(_n(0.5));
  _streift(p, z, 0.0, 0.3, 0.32, [Filter.band(1250 + 150.0 * v, q: 0.6)], unruhe: 0.5);
  final f = Filter.band(520, q: 0.7);
  for (var i = 0; i < _n(0.42); i++) {
    final s = i / musikRate, h = math.exp(-math.pow((s - 0.25) / 0.07, 2).toDouble());
    p[i] += f.schritt(z.rauschen()) * h * 0.8;
  }
  return _raum(p, hall: 0.03, nach: 0.08, ziel: 0.6);
}

/// Das Maßband: heraus, straff, abgelesen, und dann schnappt es zurück.
Bus _bouleMass(int v) {
  final z = KlangZufall(9790 + v), p = Float64List(_n(1.55));
  for (var k = 0; k < 24; k++) {
    final x = k / 24;
    _korn(p, z, 0.01 + 0.5 * math.pow(x, 0.9) + 0.004 * z.naechste(), 0.13 + 0.05 * z.naechste(), 2300, 4200, 0.009);
  }
  _streift(p, z, 0.0, 0.52, 0.16, [Filter.band(3300, q: 0.8)]);
  _koerper(p, z, 0.54, 0.12, const [(1180, 1, 0.05), (2640, 0.6, 0.04)]);
  final f = Filter.band(2500, q: 0.9);
  for (var i = 0; i < _n(0.34); i++) {
    final s = i / musikRate, x = s / 0.34;
    p[_n(0.98) + i] += f.schritt(z.rauschen()) * 0.4 * weich(s / 0.03) * (0.5 + 0.7 * x) * (0.75 + 0.25 * math.sin(zweiPi * (38 + 60 * x) * s));
  }
  _stoss(p, z, 1.322, 0.7, 0.0025, [Filter.band(2100, q: 0.8)]);
  _koerper(p, z, 1.322, 0.6, _messing);
  return _raum(p, hall: 0.06, nach: 0.14, ziel: 0.72);
}

/// Die Holzkiste mit zwölf Kugeln wird abgestellt, und alle zwölf suchen sich einen Platz.
Bus _bouleKiste(int v) {
  final z = KlangZufall(9800 + v), p = Float64List(_n(1.15));
  _kistenstoss(p, z, 0.004, 0.9);
  _koerper(p, z, 0.004, 0.6, const [(118, 1, 0.14), (236, 0.5, 0.09), (505, 0.3, 0.05)]);
  for (var k = 0; k < 17; k++) {
    final x = math.pow(z.naechste(), 1.7).toDouble(), a = 0.34 * (1 - 0.8 * x);
    _koerper(p, z, 0.02 + 0.62 * x, a, [for (final (f, g, d) in _stahlkugel) (f, g, d * 0.6)], streu: 0.05);
    _koerper(p, z, 0.021 + 0.62 * x, a * 0.6, const [(310, 1, 0.05), (720, 0.5, 0.03)]);
  }
  return _raum(p, hall: 0.09, nach: 0.2, ziel: 0.8);
}
