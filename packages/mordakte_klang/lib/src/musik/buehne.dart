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
  'bunt_klatsch': (_buntKlatsch, -20),
  'bunt_klatsch_hand': (_buntKlatschHand, -19),
  'bunt_torte': (_buntTorte, -23),
  'bunt_vorhang_zu': (_buntVorhangZu, -23),
  'bunt_vorhang_auf': (_buntVorhangAuf, -23),
  'probe_pfoten': (_probePfoten, -23),
  'probe_pfoten_saal': (_probePfotenSaal, -21),
  'probe_jubel': (_probeJubel, -19),
  'probe_husten': (_probeHusten, -25),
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

/// Ein einzelnes Klatschen, sofort da und nach einer Viertelsekunde vorbei: Es soll genau auf dem Schlag liegen.
Bus _einKlatsch(KlangZufall z, List<(double f, double q, double a, double tau)> hand, double an) {
  final p = Float64List(_n(0.23));
  for (final (f, q, a, tau) in hand) {
    final band = Filter.band(f * (0.95 + 0.1 * z.naechste()), q: q);
    for (var i = 0; i < p.length; i++) {
      p[i] += a * band.schritt(z.rauschen()) * math.min(1, (i + 1) / (an * musikRate)) * math.exp(-i / (tau * musikRate));
    }
  }
  // Drei nahe Wände, mehr Raum passt nicht in eine Viertelsekunde.
  final q = Float64List.fromList(p);
  for (final (t, g) in const [(0.011, 0.24), (0.019, 0.17), (0.033, 0.11)]) {
    for (var i = _n(t); i < p.length; i++) {
      p[i] += g * q[i - _n(t)];
    }
  }
  final b = Bus(p.length, ring: false)..mische(Probe.mono(p), 0);
  return b..blende(aus: 0.09);
}

/// Philomena Samt klatscht vor, in Handschuhen bis zum Ellbogen.
Bus _buntKlatsch(int v) => _einKlatsch(KlangZufall(9860 + v), const [(210, 0.9, 1.5, 0.017), (520, 0.8, 1.0, 0.013), (1150, 0.7, 0.28, 0.008)], 0.0012);

/// Und eine bloße Hand klatscht nach.
Bus _buntKlatschHand(int v) => _einKlatsch(KlangZufall(9870 + v), const [(430, 0.9, 0.6, 0.012), (1450, 1.1, 1.0, 0.0065), (2900, 0.8, 0.6, 0.003)], 0.0003);

/// Ein Schnitt durch die Torte: Die Glasur knackt, die Sahne gibt nach, und unten wartet der Teller.
Bus _buntTorte(int v) {
  final z = KlangZufall(9880 + v), p = Float64List(_n(1.5));
  for (var k = 0; k < 7; k++) {
    _korn(p, z, 0.012 + 0.03 * k * (0.7 + 0.5 * z.naechste()), 0.32 * (1 - 0.09 * k), 2100, 5200, 0.012);
  }
  _stoss(p, z, 0.004, 0.5, 0.004, [Filter.band(1700, q: 0.8)]);
  final sahne = Filter.tief(1250), unten = Filter.hoch(160), nass = Wanderer(z, 42);
  for (var i = 0, n = _n(0.62), ab = _n(0.14); i < n; i++) {
    final u = i / n;
    p[ab + i] += 0.5 * unten.schritt(sahne.schritt(z.rauschen())) * (0.5 + 0.7 * nass.schritt().abs()) * weich(u / 0.2) * weich((1 - u) / 0.35);
  }
  _koerper(p, z, 0.8, 0.34, const [(1870, 1, 0.14), (3120, 0.7, 0.1), (4750, 0.4, 0.07), (760, 0.5, 0.05)]);
  _stoss(p, z, 0.8, 0.4, 0.004, [Filter.band(900, q: 0.8)]);
  // Die Hälften lehnen sich voneinander weg.
  _stoss(p, z, 1.02, 0.5, 0.03, [Filter.tief(420)]);
  return _imVariete(Bus(p.length, ring: false)..mische(Probe.mono(p), 0), hall: 0.12, nach: 0.4);
}

/// Kleine Messingringe auf einer Stange, darunter ein Tuch: Erst zieht jemand, dann schwingt es aus.
Bus _tischvorhang(KlangZufall z, {required bool zu}) {
  final p = Float64List(_n(0.95)), lang = zu ? 0.46 : 0.36;
  for (var k = 0; k < 11; k++) {
    final u = k / 10, t = 0.004 + lang * math.pow(u, zu ? 0.8 : 1.25);
    _koerper(p, z, t, 0.42 * (0.6 + 0.4 * z.naechste()), const [(2650, 1, 0.05), (4300, 0.7, 0.04), (6900, 0.35, 0.025)], streu: 0.12);
  }
  final tuch = Filter.band(zu ? 700 : 950, q: 0.45);
  for (var i = 0, n = _n(lang + 0.14); i < n; i++) {
    final u = i / n;
    p[i] += 0.3 * tuch.schritt(z.rauschen()) * weich(u / 0.25) * weich((1 - u) / 0.5);
  }
  if (zu) _stoss(p, z, 0.5, 0.3, 0.028, [Filter.tief(330)]);
  return _imVariete(Bus(p.length, ring: false)..mische(Probe.mono(p), 0), hall: 0.14, nach: 0.35);
}

/// Der kleine Vorhang über dem Tisch geht zu. Was dahinter geschieht, hört man nicht.
Bus _buntVorhangZu(int v) => _tischvorhang(KlangZufall(9890 + v), zu: true);

/// Und wieder auf. Etwas fehlt.
Bus _buntVorhangAuf(int v) => _tischvorhang(KlangZufall(9895 + v), zu: false);

// Die Generalprobe: Im Parkett sitzen keine Leute, sondern Mäuse.

/// Eine Maus klatscht. Kleine Pfoten sind schnell, weich und trocken, und jede Maus hat ihr eigenes Tempo.
void _mausKlatscht(Bus b, KlangZufall z, {required double ab, required double bis, required double g, required double lage}) {
  final p = Float64List(_n(bis - ab + 0.1)), f = 1500 + 1500 * z.naechste(), tempo = 7.2 + 3.6 * z.naechste();
  var t = 0.0, k = 0;
  while (t < bis - ab) {
    final u = t / (bis - ab), a = (0.55 + 0.45 * z.naechste()) * weich(u / 0.05 + 0.3) * (1 - 0.55 * u);
    // Ballen auf Ballen: vorn ein weiches „Pf“, darüber ein winziger Klaps.
    _stoss(p, z, t, 0.55 * a, 0.0042, [Filter.band(f * 0.62, q: 0.9)], an: 0.0012);
    _stoss(p, z, t + 0.0008, 0.5 * a, 0.0021, [Filter.band(f * 1.9, q: 1.1)], an: 0.0005);
    // Zum Ende hin werden die Pfoten müde.
    t += (1 / tempo) * (0.9 + 0.2 * z.naechste()) * (1 + 0.7 * u * u);
    k++;
    // Dazwischen muss sich eine Maus auch einmal an der Nase kratzen.
    if (k % 9 == 8 && z.naechste() < 0.3) t += 0.18;
  }
  b.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
}

/// Ein Fiepen, hoch und kurz: „Da capo“, auf Mäusisch.
void _mausFiept(Bus b, KlangZufall z, double t, double g, double lage, {double f0 = 3300, double hoch = 0.35, double d = 0.13}) {
  final p = Float64List(_n(d)), s = Schwinger(), o = Schwinger(), hauch = Filter.band(f0 * 1.3, q: 1.5);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, f = f0 * (1 + hoch * math.sin(math.pi * math.min(1, u * 1.3)));
    p[i] = weich(u / 0.12) * weich((1 - u) / 0.4) * (0.8 * s.sinus(f) + 0.16 * o.sinus(2 * f) + 0.12 * hauch.schritt(z.rauschen()));
  }
  b.mische(Probe.mono(p), _n(t), g: g, lage: lage);
}

/// So viele Mäuse, wie die Nummer wach gehalten hat: Fassung 0 ist eine einzige, Fassung 9 sind zehn. Man kann sie fast zählen.
Bus _probePfoten(int v) {
  final z = KlangZufall(9900 + v), leute = v + 1, lang = 1.35 + 0.09 * leute, b = Bus(_n(lang + 0.35), ring: false);
  for (var k = 0; k < leute; k++) {
    final ab = k == 0 ? 0.0 : 0.05 + 0.5 * z.naechste();
    _mausKlatscht(b, z, ab: ab, bis: lang * (0.72 + 0.28 * z.naechste()), g: 0.8 / math.pow(leute, 0.35), lage: leute == 1 ? 0 : -0.8 + 1.6 * k / (leute - 1));
  }
  return _imVariete(b, hall: 0.13, nach: 0.3);
}

/// Zum Schluss klatschen alle, die noch da sind: einmal das halbe Parkett, einmal das ganze.
Bus _probePfotenSaal(int v) {
  final z = KlangZufall(9920 + v), leute = v == 0 ? 18 : 42, lang = v == 0 ? 2.3 : 2.9, b = Bus(_n(lang + 0.4), ring: false);
  for (var k = 0; k < leute; k++) {
    _mausKlatscht(b, z, ab: 0.7 * math.pow(z.naechste(), 1.5).toDouble(), bis: lang * (0.66 + 0.34 * z.naechste()), g: 0.3 * (0.5 + 0.5 * z.naechste()), lage: 0.95 * z.rauschen());
  }
  return _imVariete(b, hall: 0.2, nach: 0.5);
}

/// Alle sechzig stehen auf den Sitzen. Sie fiepen, und ein Klappsitz gibt nach.
Bus _probeJubel(int v) {
  final z = KlangZufall(9930 + v), b = Bus(_n(3.9), ring: false);
  for (var k = 0; k < 58; k++) {
    _mausKlatscht(b, z, ab: 0.55 * z.naechste(), bis: 3.5 * (0.7 + 0.3 * z.naechste()), g: 0.27 * (0.5 + 0.5 * z.naechste()), lage: 0.95 * z.rauschen());
  }
  for (var k = 0; k < 15; k++) {
    final t = 0.25 + 2.7 * z.naechste();
    _mausFiept(b, z, t, 0.05 + 0.05 * z.naechste(), 0.85 * z.rauschen(), f0: 2600 + 1500 * z.naechste(), hoch: 0.2 + 0.35 * z.naechste(), d: 0.09 + 0.1 * z.naechste());
  }
  final sitz = Float64List(_n(0.5));
  _stoss(sitz, z, 0, 0.7, 0.012, [Filter.band(420, q: 1.2)]);
  _koerper(sitz, z, 0.002, 0.3, const [(230, 1, 0.12), (610, 0.6, 0.07), (1240, 0.3, 0.04)]);
  _stoss(sitz, z, 0.17, 0.3, 0.01, [Filter.band(480, q: 1.2)]);
  b.mische(Probe.mono(sitz), _n(1.62), g: 0.4, lage: 0.45);
  return _imVariete(b, hall: 0.22, nach: 0.6);
}

/// Niemand klatscht. Dann hustet eine Maus, und das ist ihr sofort peinlich.
Bus _probeHusten(int v) {
  final z = KlangZufall(9940 + v), b = Bus(_n(1.7), ring: false), lage = v == 0 ? 0.4 : -0.5;
  void hust(double t, double a, double d) {
    final p = Float64List(_n(d + 0.05)), s = Schwinger(), rachen = Filter.band(1500 + 200 * z.naechste(), q: 2.2), nase = Filter.band(3500, q: 2.6), kehle = Filter.band(2300, q: 3);
    for (var i = 0; i < p.length; i++) {
      final u = i / _n(d), r = z.rauschen(), huelle = u < 1 ? math.min(1, i / (0.0022 * musikRate)) * math.exp(-3.4 * u) : math.exp(-3.4) * weich(1 - (u - 1) * d / 0.05);
      p[i] = huelle * (0.9 * rachen.schritt(r) + 0.45 * nase.schritt(r) + 0.55 * kehle.schritt(s.saege(760 * (1 - 0.35 * math.min(1, u)))));
    }
    b.mische(Probe.mono(p), _n(t), g: a, lage: lage);
  }

  hust(0.03, 0.75, 0.07);
  hust(v == 0 ? 0.19 : 0.17, 0.95, 0.1);
  if (v == 1) hust(0.34, 0.5, 0.06);
  // Und ganz klein: „Verzeihung.“
  _mausFiept(b, z, 0.86, 0.2, lage, f0: 3500, hoch: -0.18, d: 0.1);
  _mausFiept(b, z, 1.0, 0.16, lage, f0: 3000, hoch: -0.22, d: 0.13);
  return _imVariete(b, hall: 0.2, nach: 0.6);
}
