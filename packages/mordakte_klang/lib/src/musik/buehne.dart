part of 'geraeusche.dart';

// Der bunte Abend: sechs Leute im Graben, vierzig im Saal, und alle haben eine Meinung.

final Map<String, (Bus Function(int v), double)> _buehne = {
  'bunt_tusch': (_buntTusch, -15.5),
  'bunt_wirbel': (_buntWirbel, -16),
  'bunt_schlag': (_buntSchlag, -17),
  'bunt_applaus': (_buntApplaus, -18),
  'bunt_jubel': (_buntJubel, -16.5),
  'bunt_buh': (_buntBuh, -19.5),
  'bunt_glueck': (_buntGlueck, -19),
  'bunt_eile': (_buntEile, -20),
};

/// Graben und Saal: Was in [b] liegt, klingt zu [hall] Teilen im Raum nach.
Bus _imVariete(Bus b, {double hall = 0.3, double nach = 0.9}) {
  final n = b.n + _n(nach), aus = Bus(n, ring: false), weg = Bus(n, ring: false);
  aus.mische(Probe(b.l, b.r), 0);
  weg.mische(Probe(b.l, b.r), 0);
  aus.addiere(Raum.saal().hall(weg), hall);
  aus.blende(aus: nach * 0.9);
  aus.begrenze(0.84);
  return aus;
}

double _hz(String ton) => frequenz(note(ton));

/// „Ta-taa!“ Einmal steigt der Akkord, einmal bleibt er liegen und das Becken steigt.
Bus _buntTusch(int v) {
  final z = KlangZufall(9700 + v), b = Bus(_n(2.6), ring: false);
  void akkord(double t, double d, double a, List<String> toene) {
    for (final (i, ton) in toene.indexed) {
      b.mische(blech(_hz(ton), d, a, z), _n(t + 0.006 * z.naechste()), g: 0.8, lage: -0.5 + i / (toene.length - 1));
    }
  }

  if (v == 1) {
    akkord(0.0, 0.1, 0.7, const ['F3', 'Bb3', 'D4', 'F4']);
    akkord(0.16, 0.1, 0.72, const ['F3', 'Bb3', 'D4', 'F4']);
    akkord(0.32, 1.25, 0.95, const ['Bb3', 'D4', 'F4', 'Bb4']);
    b.mische(trommelwirbel(0, 1.2, 0.6, z), _n(0.34), g: 0.5, lage: 0.1);
    b.mische(becken(0, 1, 0.9, z), _n(0.32), g: 0.7, lage: 0.35);
    b.mische(grossetrommel(0, 0.5, 0.9, z), _n(0.32), g: 0.8);
    b.mische(kleinetrommel(0, 0.2, 0.95, z), _n(1.62), g: 0.7);
    b.mische(grossetrommel(0, 0.5, 1, z), _n(1.62), g: 0.9);
  } else {
    akkord(0.0, 0.28, 0.8, const ['Bb3', 'D4', 'F4', 'Bb4']);
    akkord(0.42, 1.15, 0.95, const ['C4', 'Eb4', 'A4', 'C5']);
    akkord(1.6, 0.5, 1, const ['Bb3', 'F4', 'Bb4', 'D5']);
    b.mische(trommelwirbel(0, 1.1, 0.7, z), _n(0.46), g: 0.6, lage: 0.1);
    b.mische(becken(0, 1, 1, z), _n(1.6), g: 0.75, lage: 0.35);
    b.mische(grossetrommel(0, 0.5, 1, z), _n(1.6), g: 0.9);
  }
  return _imVariete(b);
}

/// Der große Wirbel vor der letzten Nummer. Drei Sekunden, dann fällt der Schlag.
Bus _buntWirbel(int v) {
  final z = KlangZufall(9720 + v), b = Bus(_n(4.4), ring: false);
  b.mische(trommelwirbel(0, 2.9, 1, z), 0, lage: 0.08);
  b.mische(beckenwirbel(0, 2.7, 0.8, z), _n(0.25), g: 0.45, lage: 0.4);
  b.mische(kleinetrommel(0, 0.2, 1, z), _n(2.97), lage: 0.05);
  b.mische(grossetrommel(0, 0.6, 1, z), _n(2.97), g: 1.1);
  b.mische(becken(0, 1, 1, z), _n(2.97), g: 0.95, lage: 0.3);
  return _imVariete(b, hall: 0.26);
}

/// „Ba-dumm, tss.“
Bus _buntSchlag(int v) {
  final z = KlangZufall(9740 + v), b = Bus(_n(1.7), ring: false), eile = v == 1 ? 1.0 : 0.86;
  b.mische(trommelDum(0, 0.3, 0.8, z), 0, lage: -0.3);
  b.mische(trommelDum(0, 0.3, 0.95, z), _n(0.15 * eile), g: 0.9, lage: 0.25);
  b.mische(kleinetrommel(0, 0.2, 0.7, z), _n(0.15 * eile), g: 0.4);
  b.mische(becken(0, 1, 0.62, z), _n(0.46 * eile), g: 0.9, lage: 0.4);
  b.mische(grossetrommel(0, 0.4, 0.8, z), _n(0.46 * eile), g: 0.7);
  return _imVariete(b, hall: 0.2, nach: 0.7);
}

/// Der Saal klatscht. Mal höflich, mal so, dass die Lampen wackeln.
Bus _buntApplaus(int v) {
  final z = KlangZufall(9760 + v), dauer = const [2.6, 3.4, 3.0][v - 1], b = Bus(_n(dauer + 0.2), ring: false);
  saalKlatscht(b, z, 0, dauer, leute: const [22, 44, 34][v - 1], g: 1, an: 0.35, aus: 1.3);
  if (v > 1) _pfiff2(b, z, 0.7 + 0.4 * z.naechste(), 0.5);
  return _imVariete(b, hall: 0.34);
}

/// Alles springt auf: Applaus, Pfiffe und ein langes „Hooo!“
Bus _buntJubel(int v) {
  final z = KlangZufall(9780 + v), b = Bus(_n(4.2), ring: false);
  saalKlatscht(b, z, 0, 4.0, leute: 52, g: 0.9, an: 0.3, aus: 1.5);
  _saalRuft(b, z, 0.08, 1.5, leute: 30, g: 1.1, von: 0.86, bis: 1.12, formanten: const (640, 1080));
  for (final t in [0.35, 0.9 + 0.3 * z.naechste(), 1.7 + 0.4 * z.naechste()]) {
    _pfiff2(b, z, t, 0.55);
  }
  saalLacht(b, z, 1.4, 2.2, leute: 16, g: 0.7);
  return _imVariete(b, hall: 0.34);
}

/// „Buuuh“, aber freundlich: In der Mitte müssen die Ersten schon lachen.
Bus _buntBuh(int v) {
  final z = KlangZufall(9800 + v), b = Bus(_n(2.9), ring: false);
  _saalRuft(b, z, 0.02, 1.7 + 0.2 * v, leute: 26, g: 1.5, von: 1.08, bis: 0.78, formanten: const (310, 690));
  saalLacht(b, z, 1.1, 1.7, leute: 14, g: 0.75);
  return _imVariete(b, hall: 0.3);
}

/// [leute] rufen gemeinsam eine Silbe, die Stimme wandert vom [von]- zum [bis]-Fachen.
void _saalRuft(Bus b, KlangZufall z, double ab, double dauer, {required int leute, required double g, required double von, required double bis, required (double, double) formanten}) {
  for (var k = 0; k < leute; k++) {
    final lang = dauer * (0.62 + 0.38 * z.naechste()), wann = 0.4 * math.pow(z.naechste(), 1.6), grund = z.naechste() < 0.5 ? 104 + 50 * z.naechste() : 188 + 96 * z.naechste();
    final p = Float64List(_n(lang)), s = Schwinger(z.naechste()), w = Wanderer(z, 5), mund = 0.92 + 0.18 * z.naechste();
    final a = Filter.band(formanten.$1 * mund, q: 5), c = Filter.band(formanten.$2 * mund, q: 6), luft = Filter.band(1700, q: 0.7);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, h = weich(u / 0.09) * weich((1 - u) / 0.3);
      final ton = s.saege(grund * (von + (bis - von) * u) * (1 + 0.012 * w.schritt() + 0.008 * math.sin(zweiPi * 5.2 * i / musikRate)));
      p[i] = h * (a.schritt(ton) + 0.5 * c.schritt(ton) + 0.03 * luft.schritt(z.rauschen()));
    }
    b.mische(Probe.mono(p), _n(ab + wann), g: 0.13 * g * (0.4 + 0.6 * z.naechste()), lage: 0.95 * z.rauschen());
  }
}

/// Jemand pfeift auf zwei Fingern: hinauf, kurz oben bleiben, hinunter.
void _pfiff2(Bus b, KlangZufall z, double ab, double dauer) {
  final p = Float64List(_n(dauer)), s = Schwinger(), hauch = Filter.band(2600, q: 2), f0 = 1750 + 350 * z.naechste();
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, f = f0 * (1 + 0.55 * math.sin(math.pi * math.min(1, u * 1.15)));
    p[i] = weich(u / 0.08) * weich((1 - u) / 0.2) * (0.9 * s.sinus(f) + 0.25 * hauch.schritt(z.rauschen()));
  }
  b.mische(Probe.mono(p), _n(ab), g: 0.055, lage: 0.9 * z.rauschen());
}

/// Viel Glück: Ein Glockenspiel läuft die Treppe hinauf, eine Triangel wartet oben.
Bus _buntGlueck(int v) {
  final z = KlangZufall(9820 + v), b = Bus(_n(1.5), ring: false);
  for (final (i, ton) in (v == 1 ? const ['F5', 'Bb5', 'D6', 'F6', 'Bb6'] : const ['D5', 'G5', 'Bb5', 'D6', 'G6']).indexed) {
    b.mische(celesta(_hz(ton), 0.9, 0.5 + 0.06 * i, z), _n(0.075 * i), g: 0.9, lage: -0.4 + 0.2 * i);
  }
  final p = Float64List(_n(1.1));
  mode(p, 4180, 0.16, 0.9);
  mode(p, 6890, 0.09, 0.6);
  mode(p, 9240, 0.05, 0.4);
  b.mische(Probe.mono(p), _n(0.42), g: 0.8, lage: 0.4);
  return _imVariete(b, hall: 0.24, nach: 0.7);
}

/// Schneller! Holzblöcke im Galopp und eine Fahrradklingel, die es eilig hat.
Bus _buntEile(int v) {
  final z = KlangZufall(9840 + v), b = Bus(_n(1.3), ring: false);
  var t = 0.0;
  for (var k = 0; k < 9; k++) {
    b.mische(xylophon(_hz(k.isEven ? 'C6' : 'G5') * (1 + 0.004 * z.rauschen()), 0.1, 0.6 + 0.03 * k, z), _n(t), g: 0.9, lage: k.isEven ? -0.25 : 0.25);
    t += 0.105 * math.pow(0.955, k);
  }
  final p = Float64List(_n(0.6));
  for (var k = 0; k < 7; k++) {
    mode(p, k.isEven ? 2950 : 3320, 0.13, 0.22, ab: _n(0.034 * k));
    mode(p, 7100, 0.03, 0.08, ab: _n(0.034 * k));
  }
  b.mische(Probe.mono(p), _n(t + 0.02), lage: 0.1 * v);
  return _imVariete(b, hall: 0.16, nach: 0.5);
}
