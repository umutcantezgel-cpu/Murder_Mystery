part of 'geraeusche.dart';

// Das Haus Unruh: ein Schrank voller Uhrwerke, ein Papagei aus Blech und eine Wand, hinter
// der die anderen schneller sind.

final Map<String, (Bus Function(int v), double)> _unruh = {
  'unruh_kuckuck': (_unruhKuckuck, -20),
  'unruh_kraechz': (_unruhKraechz, -20),
  'unruh_aufziehen': (_unruhAufziehen, -23),
  'unruh_drueben_fach': (_druebenFach, -21),
  'unruh_drueben_fehler': (_druebenFehler, -22),
  'unruh_drueben_jubel': (_druebenJubel, -19.5),
};

/// Ein Ruf, nicht zwei: Wer die Rufe zählen soll, bekommt sie einzeln. Ein Kuckuck aus Blech,
/// dem beim zweiten Ton die Luft ausgeht.
Bus _unruhKuckuck(int v) {
  final z = KlangZufall(9900 + v), p = Float64List(_n(0.95));
  _stoss(p, z, 0, 0.4, 0.003, [Filter.band(1500, q: 0.8)]);
  _koerper(p, z, 0, 0.16, const [(720, 1, 0.04), (1340, 0.6, 0.025), (2900, 0.3, 0.015)]);
  void pfeife(double ab, double dauer, double f, double matt) {
    final hauch = Filter.band(f * 2.1, q: 1.2), anblasen = Filter.band(f * 3, q: 2);
    var ph = 0.0;
    for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, h = weich(s / 0.02) * weich((dauer - s) / 0.05);
      ph += zweiPi * f * (1 - 0.02 * math.exp(-s / 0.018) - matt * s / dauer) / musikRate;
      final w = z.rauschen();
      p[_n(ab) + i] += h * (0.5 * (math.sin(ph) + 0.13 * math.sin(3 * ph) + 0.05 * math.sin(5 * ph)) + 0.12 * hauch.schritt(w) + 0.5 * math.exp(-s / 0.013) * anblasen.schritt(w));
    }
  }

  pfeife(0.06, 0.18, 698, 0.004);
  pfeife(0.33, 0.34, 554, 0.022);
  _stoss(p, z, 0.76, 0.3, 0.003, [Filter.band(1100, q: 0.8)]);
  _koerper(p, z, 0.76, 0.13, const [(560, 1, 0.045), (1050, 0.6, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.4);
}

/// Der Papagei macht den Schnabel auf. Innen dreht sich ein Zahnrad, außen klingt Blech.
/// Fassung 1 fragt, 2 schimpft, 3 lacht jemanden aus.
Bus _unruhKraechz(int v) {
  final z = KlangZufall(9920 + v), p = Float64List(_n(1.5));
  final rufe = switch (v) {
    1 => const [(0.10, 0.42, 620.0, 1050.0)],
    2 => const [(0.08, 0.17, 1000.0, 720.0), (0.33, 0.34, 1080.0, 560.0)],
    _ => const [(0.06, 0.11, 780.0, 900.0), (0.23, 0.11, 830.0, 960.0), (0.40, 0.11, 880.0, 1020.0), (0.58, 0.32, 990.0, 620.0)],
  };
  for (final (ab, dauer, von, bis) in rufe) {
    final s = Schwinger(z.naechste()), w = Wanderer(z, 30), a = Filter.band(1250, q: 3), c = Filter.band(2700, q: 4), blech = Filter.band(4300, q: 6), luft = Filter.band(3300, q: 0.8);
    for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
      final t = i / musikRate, u = t / dauer, h = weich(u / 0.08) * weich((1 - u) / 0.22);
      // Das Krächzen: Die Stimme setzt siebzigmal in der Sekunde halb aus.
      final rau = 0.55 + 0.45 * math.sin(zweiPi * (72 + 14 * u) * t + 2 * w.schritt());
      final ton = s.saege((von + (bis - von) * u) * (1 + 0.03 * w.schritt()));
      p[_n(ab) + i] += h * rau * (0.8 * a.schritt(ton) + 0.7 * c.schritt(ton) + 0.45 * blech.schritt(ton) + 0.16 * luft.schritt(z.rauschen()));
    }
  }
  // Das Rädchen im Bauch läuft nach.
  for (var t = 0.0; t < 1.15; t += 0.034 + 0.02 * t) {
    _korn(p, z, t, 0.05 * (1.2 - t), 2600, 4200, 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.25, ziel: 0.78);
}

/// Der Schlüssel im Rücken: fünf Rasten, dann hält die Feder.
Bus _unruhAufziehen(int v) {
  final z = KlangZufall(9940 + v), p = Float64List(_n(0.95));
  for (var i = 0; i < 5; i++) {
    final t = 0.02 + 0.15 * i + 0.008 * z.rauschen();
    _angel(p, z, t, 0.09, 0.05, 90 + 12.0 * i, 150 + 14.0 * i, const [(980, 1, 0.012), (2100, 0.6, 0.009)]);
    _stoss(p, z, t + 0.09, 0.5, 0.0012, [Filter.band(3100, q: 0.7)]);
    _koerper(p, z, t + 0.09, 0.32, [(1280.0 + 60 * i, 1, 0.03), (2680.0 + 90 * i, 0.7, 0.02), (4700, 0.3, 0.012)], streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.7);
}

/// Was nebenan geschieht: Die Mauer lässt nur den Bauch durch, der Putz knistert ein wenig.
Bus _durchDieMauer(Bus b, {double tief = 520, double hall = 0.22}) {
  b.filtere([() => Filter.tief(tief), () => Filter.tief(tief * 1.7), () => Filter.hoch(75)]);
  final aus = Bus(b.n + _n(0.6), ring: false), weg = Bus(b.n + _n(0.6), ring: false);
  aus.mische(Probe(b.l, b.r), 0);
  weg.mische(Probe(b.l, b.r), 0);
  aus.addiere(_kammer().hall(weg), hall);
  aus.blende(aus: 0.4);
  aus.begrenze(0.8);
  return aus;
}

/// Nebenan geht ein Fach auf: ein Riegel, dann freuen sich zwei oder drei.
Bus _druebenFach(int v) {
  final z = KlangZufall(9960 + v), p = Float64List(_n(1.9)), b = Bus(_n(1.9), ring: false);
  _stoss(p, z, 0.01, 1, 0.004, [Filter.tief(1800)]);
  _koerper(p, z, 0.01, 0.9, const [(118, 1, 0.12), (236, 0.9, 0.1), (410, 0.7, 0.08), (760, 0.4, 0.05)], streu: 0.05);
  _stoss(p, z, 0.17, 0.6, 0.004, [Filter.tief(1500)]);
  _koerper(p, z, 0.17, 0.5, const [(142, 1, 0.1), (305, 0.8, 0.08), (610, 0.5, 0.05)], streu: 0.05);
  b.mische(Probe.mono(p), 0, g: 1.1);
  _saalRuft(b, z, 0.34, 0.62 + 0.1 * v, leute: 4, g: 5, von: 0.82, bis: 1.16, formanten: const (520, 980));
  return _durchDieMauer(b, tief: 640);
}

/// Nebenan rappelt es, und jemand stöhnt auf.
Bus _druebenFehler(int v) {
  final z = KlangZufall(9970 + v), p = Float64List(_n(1.8)), b = Bus(_n(1.8), ring: false);
  for (var i = 0; i < 5; i++) {
    final t = 0.01 + 0.07 * i + 0.012 * z.naechste(), a = 0.9 - 0.13 * i;
    _stoss(p, z, t, a, 0.004, [Filter.tief(1400)]);
    _koerper(p, z, t, 0.7 * a, const [(96, 1, 0.09), (203, 0.8, 0.07), (377, 0.5, 0.05)], streu: 0.12);
  }
  b.mische(Probe.mono(p), 0);
  _saalRuft(b, z, 0.45, 0.8, leute: 3, g: 5.5, von: 1.08, bis: 0.74, formanten: const (360, 720));
  return _durchDieMauer(b, tief: 600);
}

/// Die anderen waren schneller. Sie sagen es nicht, man hört es.
Bus _druebenJubel(int v) {
  final z = KlangZufall(9980 + v), b = Bus(_n(3.6), ring: false);
  _saalRuft(b, z, 0.02, 1.5, leute: 7, g: 3.4, von: 0.84, bis: 1.14, formanten: const (620, 1060));
  _saalRuft(b, z, 1.3, 0.9, leute: 6, g: 3, von: 0.9, bis: 1.1, formanten: const (560, 1000));
  saalKlatscht(b, z, 0.4, 2.9, leute: 5, g: 2.4, an: 0.2, aus: 0.9);
  // Jemand hüpft.
  final p = Float64List(_n(3.0));
  for (var t = 0.35; t < 2.3; t += 0.31 + 0.05 * z.naechste()) {
    _stoss(p, z, t, 0.8, 0.006, [Filter.tief(500)]);
    _koerper(p, z, t, 0.7, const [(78, 1, 0.13), (154, 0.7, 0.09)], streu: 0.06);
  }
  b.mische(Probe.mono(p), 0, g: 0.8);
  return _durchDieMauer(b, tief: 720, hall: 0.28);
}
