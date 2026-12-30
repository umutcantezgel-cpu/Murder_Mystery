part of 'geraeusche.dart';

// „Der Abreißkalender“: Blätter aus dünnem Papier, oben an einem Blechfalz mit gelochter Naht.

final Map<String, (Bus Function(int v), double)> _kalender = {
  'kal_abriss': (_kalAbriss, -19),
  'kal_nach': (_kalNach, -23),
};

/// Ein Tag wird abgerissen: Loch für Loch, immer schneller, dann ist das Blatt ab und flattert.
Bus _kalAbriss(int v) {
  final z = KlangZufall(9500 + v), p = Float64List(_n(1.0));
  // Erst spannt sich das Papier, und der Block hebt sich ein wenig von der Wand.
  _papier(p, z, 0, 0.13, a: 0.3, knitter: 1.6, hoch: 2600, tief: 900);
  const loecher = 34;
  final ab = 0.075, dauer = 0.3 + 0.03 * v;
  for (var i = 0; i < loecher; i++) {
    final x = i / (loecher - 1), t = ab + dauer * math.pow(x, 0.62) * (0.985 + 0.03 * z.naechste());
    final a = (0.3 + 0.7 * x) * (0.7 + 0.5 * z.naechste());
    _stoss(p, z, t, 0.62 * a, 0.0011, [Filter.band(2700 + 2100 * x + 700 * z.naechste(), q: 1.1)]);
    _korn(p, z, t, 0.16 * a, 1400, 5200, 0.009);
  }
  // Die Fasern dazwischen reißen als ein einziger, heller werdender Strich.
  _streift(p, z, ab, dauer, 0.34, [Filter.band(3300, q: 0.7), Filter.hoch(900)], unruhe: 0.7, rau: 90);
  final los = ab + dauer;
  _stoss(p, z, los, 0.7, 0.004, [Filter.band(1900, q: 0.8)]);
  // Der Block schlägt gegen die Wand zurück, das Blatt weht nach unten.
  _stoss(p, z, los + 0.035, 0.55, 0.011, [Filter.tief(760), Filter.hoch(80)], an: 0.002);
  _koerper(p, z, los + 0.035, 0.2, const [(172, 1, 0.07), (318, 0.6, 0.05), (640, 0.25, 0.03)]);
  _papier(p, z, los + 0.02, 0.34, a: 0.6, knitter: 1.1, hoch: 3300, tief: 1000);
  _papier(p, z, los + 0.25, 0.2, a: 0.22, knitter: 0.7, hoch: 2500, tief: 900);
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.72);
}

/// Ein verpasster Tag wird schnell nachgeholt: kurz, trocken, damit sieben hintereinander nicht rauschen.
Bus _kalNach(int v) {
  final z = KlangZufall(9510 + v), p = Float64List(_n(0.2));
  _papier(p, z, 0, 0.11 + 0.02 * z.naechste(), a: 0.8, knitter: 0.7, hoch: 4300 + 600 * z.naechste(), tief: 1700);
  for (var i = 0; i < 9; i++) {
    _stoss(p, z, 0.012 + 0.0055 * i, 0.26 + 0.02 * i, 0.0009, [Filter.band(3300.0 + 260 * i, q: 1.1)]);
  }
  _stoss(p, z, 0.108, 0.42, 0.008, [Filter.tief(1100), Filter.hoch(110)], an: 0.0015);
  _koerper(p, z, 0.108, 0.1, const [(205, 1, 0.04), (390, 0.5, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.07, ziel: 0.6);
}
