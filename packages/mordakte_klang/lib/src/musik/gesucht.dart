part of 'geraeusche.dart';

// „Gesucht!“: Handy an der Stirn, alle rufen durcheinander. Die drei Klänge müssen auch dann noch zu
// verstehen sein, wenn sechs Leute gleichzeitig „Känguru!“ schreien, darum sitzen sie hell und kurz.

final Map<String, (Bus Function(int v), double)> _gesucht = {
  'gesucht_richtig': (_gesuchtRichtig, -17),
  'gesucht_weiter': (_gesuchtWeiter, -20),
  'gesucht_aus': (_gesuchtAus, -17),
};

/// Ein Metallstab, angeschlagen mit einem harten Schlägel.
void _stab(Float64List p, KlangZufall z, double ab, double f, double a, double t60) {
  _stoss(p, z, ab, 0.2 * a, 0.0011, [Filter.hoch(2600)]);
  for (final (r, k, t) in const [(1.0, 1.0, 1.0), (2.756, 0.34, 0.42), (5.404, 0.12, 0.2)]) {
    if (f * r < 15000) mode(p, f * r, a * k * 0.5, t60 * t, ab: _n(ab), phase: 0.3 * z.naechste());
  }
}

/// Richtig: Der Stempel fällt auf den Steckbrief, und zwei Glöckchen freuen sich.
Bus _gesuchtRichtig(int v) {
  final z = KlangZufall(9960 + v), p = Float64List(_n(0.78));
  _stoss(p, z, 0.002, 1.0, 0.007, [Filter.tief(1300), Filter.hoch(60)]);
  _koerper(p, z, 0.002, 0.62, const [(82, 1, 0.13), (141, 0.8, 0.1), (236, 0.5, 0.07), (640, 0.24, 0.04), (1180, 0.16, 0.025)]);
  final (tief, hoch) = const [(1318.5, 1975.5), (1318.5, 1760.0), (1480.0, 1975.5)][v % 3];
  _stab(p, z, 0.055, tief, 0.42, 0.5);
  _stab(p, z, 0.145, hoch, 0.55, 0.75);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.86);
}

/// Weiter: Die Karte wird weggewischt und liegt schon woanders.
Bus _gesuchtWeiter(int v) {
  final z = KlangZufall(9970 + v), p = Float64List(_n(0.36));
  final dauer = 0.17 + 0.02 * v, w = Wanderer(z, 60), r = RosaRauschen(z);
  // Eine Resonanz, die nach unten rutscht.
  var tief = 0.0, band = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer), f = 4600 * math.pow(0.2, u);
    final g = 2 * math.sin(math.pi * math.min(f, musikRate / 7) / musikRate), x = r.schritt() + 0.5 * z.rauschen();
    tief += g * band;
    band += g * (x - tief - 0.55 * band);
    p[i] += 0.55 * band * math.pow(math.sin(math.pi * math.pow(u, 0.8)), 1.3) * (0.85 + 0.3 * w.schritt());
  }
  // Pappe schnippt um.
  _stoss(p, z, dauer - 0.015, 0.55, 0.003, [Filter.band(1500 + 150.0 * v, q: 0.9)]);
  _koerper(p, z, dauer - 0.015, 0.3, const [(310, 1, 0.04), (520, 0.7, 0.03), (980, 0.4, 0.018)], streu: 0.06);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.7);
}

/// Die Zeit ist um: ein Wecker mit zwei Glocken. Er rasselt sich vom Nachttisch, die Feder springt heraus, und
/// danach fällt ihm noch ein Schlag ein.
Bus _gesuchtAus(int v) {
  final z = KlangZufall(9980 + v), p = Float64List(_n(2.0));
  void schale(double ab, bool links, double a) {
    final f = links ? 2093.0 : 2349.3;
    _stoss(p, z, ab, 0.3 * a, 0.0012, [Filter.hoch(2200)]);
    for (final (r, k, t) in const [(1.0, 1.0, 0.34), (1.007, 0.5, 0.3), (2.71, 0.5, 0.16), (4.9, 0.2, 0.08)]) {
      mode(p, f * r, 0.3 * a * k, t, ab: _n(ab));
    }
    _koerper(p, z, ab, 0.1 * a, const [(210, 1, 0.03), (460, 0.6, 0.02)], streu: 0.05);
  }

  var t = 0.004, links = true;
  while (t < 0.98) {
    schale(t, links, 0.85 + 0.15 * z.naechste());
    links = !links;
    // Zum Schluss geht ihm die Luft aus.
    t += (0.046 + 0.004 * z.rauschen()) * (t < 0.7 ? 1 : 1 + 5 * (t - 0.7));
  }
  // Die Feder.
  var ph = 0.0;
  for (var i = _n(1.04); i < _n(1.7); i++) {
    final u = i / musikRate - 1.04;
    ph += zweiPi * (205 + 260 * u + 46 * math.sin(zweiPi * (15 - 6 * u) * u)) / musikRate;
    final x = math.sin(ph) + 0.5 * math.sin(2.01 * ph) + 0.3 * math.sin(3.03 * ph) + 0.16 * math.sin(5.1 * ph);
    p[i] += 0.3 * x * weich(u / 0.004) * math.exp(-u * 5.2);
  }
  schale(1.62, true, 0.75);
  return _raum(p, raum: Raum.zimmer, hall: 0.12, nach: 0.3, ziel: 0.8);
}
