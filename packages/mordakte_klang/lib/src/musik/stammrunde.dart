part of 'geraeusche.dart';

// „Die Stammrunde“: eine Kaffeekanne ohne Henkel, an der mit jedem Abend ein Ding mehr hängt, und zwei Hände.

final Map<String, (Bus Function(int v), double)> _stammrunde = {
  'stamm_pokal': (_stammPokal, -20),
  'stamm_pokal_steht': (_stammPokalSteht, -19),
  'stamm_klatscht': (_stammKlatscht, -18.5),
};

/// Was am Pokal hängt: Glöckchen, Schlüssel, Löffel, Knopf, Muschel, Wäscheklammer.
const _anhaenger = [
  [(2349.0, 0.8, 0.5), (4860.0, 0.36, 0.28), (7120.0, 0.14, 0.14)],
  [(3120.0, 0.7, 0.16), (5210.0, 0.4, 0.1), (6900.0, 0.2, 0.06)],
  [(1890.0, 0.7, 0.22), (3740.0, 0.5, 0.14), (6050.0, 0.2, 0.07)],
  [(2650.0, 0.6, 0.022), (4100.0, 0.4, 0.016)],
  [(1450.0, 0.6, 0.03), (2980.0, 0.5, 0.02), (4700.0, 0.2, 0.012)],
  [(820.0, 0.7, 0.03), (1630.0, 0.5, 0.02), (2500.0, 0.2, 0.012)],
];

void _klimpert(Float64List p, KlangZufall z, double t, double a) {
  final d = _anhaenger[(z.naechste() * _anhaenger.length).floor().clamp(0, _anhaenger.length - 1)];
  _stoss(p, z, t, 0.05 * a, 0.0012, [Filter.hoch(1800)]);
  _koerper(p, z, t, 0.34 * a, d, streu: 0.03);
}

/// Das Blech der Kanne selbst: dünn, bauchig, innen leer.
void _kanne(Float64List p, KlangZufall z, double t, double a) => _koerper(p, z, t, a, const [(412, 1, 0.09), (873, 0.8, 0.12), (1390, 0.5, 0.08), (2210, 0.26, 0.05)], streu: 0.02);

/// Der Pokal wird angehoben und über den Tisch gereicht: Alles, was daran hängt, schwingt mit.
Bus _stammPokal(int v) {
  final z = KlangZufall(9310 + v), p = Float64List(_n(1.75));
  _streift(p, z, 0.01, 0.09, 0.3, [Filter.band(1100, q: 0.8)], unruhe: 0.8, rau: 90);
  _kanne(p, z, 0.06, 0.3);
  // Zwei Schwünge: hoch, hinüber.
  for (final (ab, dauer, a) in [(0.06, 0.46, 0.9), (0.62 + 0.06 * v, 0.62, 1.0)]) {
    for (var k = 0; k < 13; k++) {
      final x = z.naechste();
      _klimpert(p, z, ab + dauer * math.pow(x, 1.35), a * (0.35 + 0.65 * z.naechste()) * (1 - 0.6 * x));
    }
  }
  _kanne(p, z, 0.66 + 0.06 * v, 0.2);
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.35, ziel: 0.7);
}

/// Der Pokal steht: Blech auf Holz, er wackelt noch zweimal, und die Dinge kommen eins nach dem anderen zur Ruhe.
Bus _stammPokalSteht(int v) {
  final z = KlangZufall(9320 + v), p = Float64List(_n(1.5));
  for (final (t, a) in [(0.01, 1.0), (0.12 + 0.02 * v, 0.42), (0.205 + 0.03 * v, 0.2)]) {
    _stoss(p, z, t, 0.7 * a, 0.006, [Filter.tief(1500), Filter.hoch(90)]);
    _koerper(p, z, t, 0.62 * a, const [(148, 1, 0.09), (287, 0.7, 0.06), (540, 0.35, 0.035)]);
    _kanne(p, z, t, 0.62 * a);
  }
  for (var k = 0; k < 15; k++) {
    final x = z.naechste();
    _klimpert(p, z, 0.02 + 0.85 * x * x, (0.3 + 0.7 * z.naechste()) * math.exp(-2.6 * x));
  }
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.35, ziel: 0.78);
}

/// Einmal klatschen. Fünf Paar Hände, jedes anders gewölbt.
Bus _stammKlatscht(int v) {
  final z = KlangZufall(9330 + v), p = Float64List(_n(0.42)), hohl = const [1050.0, 1320.0, 880.0, 1560.0, 1180.0][v % 5];
  // Finger, Ballen, Fläche: drei Stöße in wenigen Millisekunden.
  for (final (t, a) in [(0.004, 0.4), (0.0075 + 0.001 * (v % 3), 0.62), (0.0135, 1.0)]) {
    _stoss(p, z, t, 0.95 * a, 0.007, [Filter.band(hohl, q: 0.8), Filter.hoch(320)]);
    _stoss(p, z, t, 0.42 * a, 0.0016, [Filter.hoch(2400)]);
  }
  _stoss(p, z, 0.016, 0.62, 0.024, [Filter.band(hohl * 0.72, q: 1.1)], an: 0.001);
  _koerper(p, z, 0.0135, 0.16, [(hohl * 0.5, 1, 0.014), (hohl * 1.02, 0.8, 0.01)], streu: 0.04);
  // Die Spitze abrunden, sonst klingt ein Paar Hände doppelt so laut wie das andere.
  final hoch = p.fold(1e-9, (m, x) => math.max(m, x.abs()));
  for (var i = 0; i < p.length; i++) {
    final x = 3.2 * p[i] / hoch;
    p[i] = x / (1 + x.abs());
  }
  return _raum(p, raum: Raum.zimmer, hall: 0.2, nach: 0.25, ziel: 0.85);
}
