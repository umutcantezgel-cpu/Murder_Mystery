part of 'geraeusche.dart';

// „Kurbel und Klavier“: das Klavier unter der Leinwand, der Saal und die Kabine
// mit dem Projektor. Das Klavier ist seit 1911 nicht gestimmt worden.

final Map<String, (Bus Function(int v), double)> _kino = {
  for (final m in kinotastenMitte) 'taste_kino_$m': ((v) => _kinotaste(m), -20.5),
  'kino_brennt': (_kinoBrennt, -19),
  'kino_klebt': (_kinoKlebt, -21),
  'kino_an': (_kinoAn, -23),
  'kino_lacht': (_kinoLacht, -20),
  'kino_raunt': (_kinoRaunt, -24),
  'kino_staunt': (_kinoStaunt, -20),
  'kino_klatscht': (_kinoKlatscht, -21),
};

/// Zwei Chöre, die sich nicht ganz einig sind: Daran erkennt man ein Kinoklavier.
Bus _kinotaste(int m) {
  final f = 440 * math.pow(2, (m - 69) / 12).toDouble(), z = KlangZufall(9900 + m);
  final dauer = m < 46 ? 2.2 : m < 70 ? 1.8 : 1.3, b = Bus(_n(dauer + 0.45), ring: false);
  double um(double cent) => f * math.pow(2, cent / 1200);
  b
    ..mische(barklavier(um(-7), dauer, 0.82, z), 0, g: 0.62, lage: -0.12)
    ..mische(barklavier(um(8), dauer, 0.72, z), _n(0.003), g: 0.5, lage: 0.14);
  // Der Hammer ist hart geworden, und das Holz spricht mit.
  final p = Float64List(_n(0.12));
  _stoss(p, z, 0, 0.09, 0.003, [Filter.band(2400, q: 0.8)]);
  _koerper(p, z, 0, 0.06, const [(142, 1, 0.05), (268, 0.6, 0.035)]);
  b.mische(Probe.mono(p), 0);
  b.addiere(Raum.zimmer().hall(b), 0.17);
  return _fertig(b, 0.74, aus: 0.4);
}

/// Ein Kinosaal: neunzig Sitze, Samt, niedrige Decke.
Bus _imSaal(Bus b, {double hall = 0.2}) {
  final aus = Bus(b.n, ring: false)..mische(Probe(b.l, b.r), 0);
  aus.addiere(Raum.zimmer().hall(b), hall);
  aus.blende(ein: 0.004, aus: 0.5);
  aus.begrenze(0.82);
  return aus;
}

/// Der Film steht still und die Lampe brennt weiter: Es zischt, es wellt sich, dann
/// reißt es, und das lose Ende schlägt um die Spule.
Bus _kinoBrennt(int v) {
  final z = KlangZufall(9930 + v), p = Float64List(_n(2.6));
  final zisch = Filter.band(5200, q: 0.7), dunkel = Filter.band(900, q: 0.8), w = Wanderer(z, 14);
  for (var i = 0; i < _n(1.15); i++) {
    final u = i / _n(1.15);
    p[i] += (0.34 * zisch.schritt(z.rauschen()) + 0.2 * dunkel.schritt(z.rauschen())) * math.pow(u, 1.4) * weich((1 - u) / 0.04) * (0.8 + 0.4 * w.schritt());
  }
  for (var k = 0; k < 16; k++) {
    _korn(p, z, 0.2 + 0.9 * math.sqrt(z.naechste()), 0.1 + 0.14 * z.naechste(), 1800, 6400, 0.006);
  }
  _stoss(p, z, 1.15, 0.9, 0.006, [Filter.band(2100, q: 0.6)]);
  var t = 1.24, takt = 0.052;
  while (t < 2.35) {
    _stoss(p, z, t, 0.5 * (1 - (t - 1.24) / 1.6), 0.0045, [Filter.band(1500 + 500 * z.naechste(), q: 0.8)]);
    _koerper(p, z, t, 0.1, const [(420, 1, 0.02), (910, 0.5, 0.012)], streu: 0.1);
    t += takt;
    takt *= 1.075;
  }
  return _raum(p, hall: 0.18, nach: 0.4, ziel: 0.8);
}

/// Schnitt, Schnitt, schaben, Kitt, andrücken. Er macht das seit achtzehn Jahren.
Bus _kinoKlebt(int v) {
  final z = KlangZufall(9940 + v), p = Float64List(_n(2.1));
  for (final t in const [0.05, 0.34]) {
    _stoss(p, z, t, 0.3, 0.004, [Filter.band(3800, q: 1.2)]);
    _koerper(p, z, t, 0.12, const [(2900, 1, 0.07), (4300, 0.5, 0.05)]);
    _stoss(p, z, t + 0.085, 0.5, 0.003, [Filter.band(2600, q: 0.9)]);
  }
  final schab = Filter.band(3300, q: 0.9);
  for (var k = 0; k < 4; k++) {
    final ab = _n(0.66 + 0.13 * k), n = _n(0.09);
    for (var i = 0; i < n; i++) {
      p[ab + i] += 0.3 * schab.schritt(z.rauschen()) * math.sin(math.pi * i / n);
    }
  }
  _stoss(p, z, 1.34, 0.7, 0.012, [Filter.tief(700)]);
  _koerper(p, z, 1.34, 0.34, const [(190, 1, 0.09), (410, 0.5, 0.05)]);
  _stoss(p, z, 1.62, 0.5, 0.004, [Filter.band(1800, q: 0.8)]);
  _koerper(p, z, 1.62, 0.2, const [(620, 1, 0.05), (1340, 0.4, 0.03)]);
  return _raum(p, hall: 0.14, nach: 0.3, ziel: 0.7);
}

/// Der Projektor läuft an: Hebel, dann greift die Klaue immer schneller in den Film.
Bus _kinoAn(int v) {
  final z = KlangZufall(9950 + v), p = Float64List(_n(2.0));
  _stoss(p, z, 0.02, 0.8, 0.005, [Filter.band(1500, q: 0.7)]);
  _koerper(p, z, 0.02, 0.4, const [(330, 1, 0.06), (780, 0.5, 0.04)]);
  var t = 0.2, takt = 0.19;
  while (t < 1.7) {
    final a = 0.34 * weich((1.8 - t) / 0.7);
    _stoss(p, z, t, a, 0.004, [Filter.band(2100, q: 0.8)]);
    _koerper(p, z, t + 0.012, a * 0.4, const [(510, 1, 0.025), (1180, 0.5, 0.014)], streu: 0.05);
    t += takt;
    takt = math.max(0.0625, takt * 0.84);
  }
  return _raum(p, hall: 0.16, nach: 0.3, ziel: 0.66);
}

/// Falsches Blatt zur falschen Szene: Erst kichert Reihe vier, dann alle.
Bus _kinoLacht(int v) {
  final z = KlangZufall(9960 + v), b = Bus(_n(3.1), ring: false);
  saalLacht(b, z, 0, 2.3, leute: 20 + 8 * v, g: 1.1);
  return _imSaal(b);
}

/// Neunzig Leute werden unruhig: Köpfe drehen sich, ein Sitz klappt, einer räuspert sich.
Bus _kinoRaunt(int v) {
  final z = KlangZufall(9970 + v), b = Bus(_n(2.9), ring: false);
  saalRedet(b, z, 0, 2.7, leute: 18, g: 1.2, an: 0.7);
  final p = Float64List(_n(0.4)), t = 0.02;
  _stoss(p, z, t, 0.3, 0.01, [Filter.tief(900)]);
  _koerper(p, z, t, 0.2, const [(160, 1, 0.08), (370, 0.5, 0.04)]);
  b.mische(Probe.mono(p), _n(0.6 + 0.8 * z.naechste()), g: 0.4, lage: v.isOdd ? -0.6 : 0.5);
  return _imSaal(b);
}

/// Der ganze Saal zieht die Luft ein, und eine Dame sagt „Oh!“.
Bus _kinoStaunt(int v) {
  final z = KlangZufall(9980 + v), b = Bus(_n(1.7), ring: false);
  for (var k = 0; k < 34; k++) {
    final lang = 0.34 + 0.22 * z.naechste(), p = Float64List(_n(lang)), f = Filter.band(1300 + 1500 * z.naechste(), q: 1.0);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length;
      p[i] = f.schritt(z.rauschen()) * math.pow(u, 1.3) * weich((1 - u) / 0.12);
    }
    b.mische(Probe.mono(p), _n(0.12 * z.naechste()), g: 0.11 * (0.4 + 0.6 * z.naechste()), lage: 0.9 * z.rauschen());
  }
  _saalRuft(b, z, 0.42, 0.62, leute: 7 + 3 * v, g: 1.5, von: 1.12, bis: 0.82, formanten: const (430, 820));
  return _imSaal(b, hall: 0.26);
}

/// Kurzer Applaus mitten im Film: für die Kleine mit der Feder.
Bus _kinoKlatscht(int v) {
  final z = KlangZufall(9990 + v), b = Bus(_n(2.4), ring: false);
  saalKlatscht(b, z, 0, 2.1, leute: 15 + 5 * v, g: 1, an: 0.3, aus: 1.2);
  return _imSaal(b);
}
