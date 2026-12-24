part of 'atmosphaeren.dart';

// Die Burg im Juni: oben Mauersegler und Klappstühle, nachts eine Flamme, auf
// die jemand aufpasst, und unter allem ein Stollen, der atmet.

/// Mauersegler jagen sich um den Turm. Sie schreien dabei, aus Freude.
void _segler(Bus b, KlangZufall z, double ab, double g, double von, double nach, {int zahl = 4}) {
  for (var k = 0; k < zahl; k++) {
    final dauer = 0.55 + 0.4 * z.naechste(), p = Probe.neu(dauer), f0 = 4700 + 900 * z.naechste(), rau = 88 + 30 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < p.l.length; i++) {
      final u = i / p.l.length, s = i / musikRate;
      ph += (f0 * (1 + 0.12 * math.sin(math.pi * u) - 0.16 * u) + 260 * math.sin(zweiPi * rau * s)) / musikRate;
      final x = weich(u / 0.2) * weich((1 - u) / 0.4) * (0.6 + 0.4 * math.sin(zweiPi * rau * s)) * (math.sin(zweiPi * ph) + 0.25 * math.sin(2 * zweiPi * ph));
      final lage = (von + (nach - von) * ((k + u) / zahl)).clamp(-1.0, 1.0);
      p.l[i] = x * math.sqrt(0.5 - 0.48 * lage);
      p.r[i] = x * math.sqrt(0.5 + 0.48 * lage);
    }
    b.mische(p, _n(ab + 0.31 * k + 0.12 * z.naechste()), g: g * (0.6 + 0.5 * math.sin(math.pi * (k + 0.5) / zahl)));
  }
}

/// Eine Dohle: kurz, hell und immer ein wenig empört.
void _dohlen(Bus b, KlangZufall z, double ab, double g, double lage, {int mal = 2}) {
  for (var k = 0; k < mal; k++) {
    final p = Float64List(_n(0.17)), hals = Filter.band(1700, q: 1.6), s = Schwinger(z.naechste());
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(900 + 560 * math.sin(math.pi * math.min(1, 1.35 * u))) + 0.3 * z.rauschen();
      p[i] = weich(u / 0.1) * weich((1 - u) / 0.4) * hals.schritt(x);
    }
    b.mische(Probe.mono(p), _n(ab + 0.34 * k + 0.06 * z.naechste()), g: g, lage: lage);
  }
}

/// Ein Freitag im Juni. Der Wind kommt den Berg herauf und riecht nach Heu,
/// jemand stellt Stühle auf, und eine Hummel hat sich im Datum geirrt.
Bus atmoBurgjuni() {
  final n = _n(56), z = KlangZufall(4201), wind = RingKurve(z, n, 7), laub = RingKurve(z, n, 11);
  final b = _bett(n, z, [() => Filter.tief(520), () => Filter.hoch(70)], gleich: 0.3, huelle: (i) => 0.10 * (0.35 + 0.8 * wind.bei(i)));
  // Der alte Apfelbaum im Zwinger.
  b.addiere(_bett(n, z, [() => Filter.band(2600, q: 0.4), () => Filter.tief(6500)], gleich: 0.15, huelle: (i) => 0.055 * math.pow(laub.bei(i), 1.8)));
  final nah = Bus(n), weit = Bus(n);
  for (final (ab, g, von, nach, zahl) in const [(3.5, 0.03, -0.8, 0.7, 5), (15.0, 0.022, 0.9, -0.3, 4), (28.5, 0.034, -0.4, 0.95, 6), (43.0, 0.02, 0.6, -0.8, 4)]) {
    _segler(weit, z, ab, g, von, nach, zahl: zahl);
  }
  for (final (ab, g, lage, mal) in const [(8.2, 0.05, 0.6, 2), (21.7, 0.035, -0.6, 1), (36.4, 0.05, 0.5, 3), (50.6, 0.03, -0.3, 2)]) {
    _dohlen(weit, z, ab, g, lage, mal: mal);
  }
  // Klappstühle. Es sollen zweihundert werden.
  for (final (ab, lage) in const [(6.1, -0.3), (7.4, -0.15), (24.6, 0.35), (25.8, 0.45), (27.1, 0.5), (46.8, -0.5)]) {
    nah.mische(_schlag(0.4, const [(410, 1, 0.06), (980, 0.6, 0.04), (175, 0.6, 0.09)]), _n(ab), g: 0.05, lage: lage);
    nah.mische(_knarren(z, 0.35, 420), _n(ab - 0.25), g: 0.035, lage: lage);
  }
  // Die Hummel: von links nach rechts, mit einem Umweg.
  final hummel = Probe.neu(9), s1 = Schwinger(), dumpf = Filter.tief(900), torkeln = Wanderer(z, 2);
  for (var i = 0; i < hummel.l.length; i++) {
    final u = i / hummel.l.length, t = torkeln.schritt(), x = dumpf.schritt(s1.saege(172 * (1 + 0.07 * t))) * math.pow(math.sin(math.pi * u), 2) * (0.7 + 0.3 * t), lage = (-0.8 + 1.5 * u + 0.25 * math.sin(9 * u)).clamp(-1.0, 1.0);
    hummel.l[i] = x * math.sqrt(0.5 - 0.48 * lage);
    hummel.r[i] = x * math.sqrt(0.5 + 0.48 * lage);
  }
  nah.mische(hummel, _n(11.5), g: 0.035);
  _amsel(weit, z, 32.6, 1480, 0.03, -0.65);
  _amsel(weit, z, 40.2, 1480, 0.022, -0.65, halb: true);
  b.addiere(nah);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(1.3, vor: 0.05, dumpf: 0.6, samen: 4202).hall(weit..addiere(nah, 0.6)), 0.45);
  return _fertig(b, -32);
}

/// Die Burg bei Nacht. Grillen in den Mauern, unten der Bach, und am Brunnen
/// knistert ein Licht für die, die noch unterwegs sind.
Bus atmoBurgnacht() {
  const dauer = 48.0;
  final n = _n(dauer), z = KlangZufall(4207), hauch = RingKurve(z, n, 6), flamme = RingKurve(z, n, 40);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(60)], gleich: 0.3, huelle: (i) => 0.10 * (0.35 + 0.8 * hauch.bei(i)));
  _grillen(b, z, dauer, const [(4350.0, 0.72, -0.8, 0.013), (4720.0, 0.88, 0.7, 0.010), (4100.0, 1.02, 0.3, 0.006)]);
  // Der Bach, weit unter der Mauer.
  b.addiere(_bett(n, z, [() => Filter.band(760, q: 0.7), () => Filter.tief(1500)], gleich: 0.5, huelle: (i) => 0.022));
  final nah = Bus(n);
  b.addiere(_bett(n, z, [() => Filter.band(460, q: 0.8)], gleich: 0.9, huelle: (i) => 0.022 * (0.4 + 0.9 * flamme.bei(i))));
  _tropfen(nah, z, jeSekunde: 3.4, fMin: 2100, fMax: 5200, staerke: 0.10, t60: 0.004, haerte: 4);
  for (final (ab, f, lage) in const [(9.5, 240.0, -0.5), (33.8, 205.0, 0.6)]) {
    nah.mische(_knarren(z, 1.1, f), _n(ab), g: 0.05, lage: lage);
  }
  b.addiere(nah, 0.8);
  b.addiere(Raum.neu(1.6, vor: 0.05, dumpf: 0.7, samen: 4208).hall(nah), 0.35);
  return _fertig(b, -34);
}

/// Der Wetterstollen: sechs Atemzüge, dann fängt er von vorn an. Dazwischen
/// tropft es, und das Holz überlegt, ob es noch trägt. Es trägt.
Bus atmoStollen() {
  const dauer = 48.0;
  final n = _n(dauer), z = KlangZufall(4213), unruhe = RingKurve(z, n, 9);
  double atem(int i, double versatz) => math.pow(0.5 - 0.5 * math.cos(zweiPi * (6 * i / n + versatz)), 1.7).toDouble();
  final b = _bett(n, z, [() => Filter.tief(190), () => Filter.hoch(45)], gleich: 0.5, huelle: (i) => 0.26 * (0.4 + 0.8 * atem(i, 0)));
  b.addiere(_bett(n, z, [() => Filter.band(360, q: 1.6)], gleich: 0.3, huelle: (i) => 0.15 * atem(i, 0.04) * (0.6 + 0.6 * unruhe.bei(i))));
  // Ausgeatmet wird höher als ein.
  b.addiere(_bett(n, z, [() => Filter.band(640, q: 3)], gleich: 0.3, huelle: (i) => 0.05 * atem(i, 0.5) * (0.5 + 0.7 * unruhe.bei(i))));
  final nass = Bus(n);
  for (final (abstand, lage, g) in const [(3.4, -0.6, 0.22), (5.3, 0.5, 0.17), (8.6, 0.0, 0.26)]) {
    var t = abstand * z.naechste();
    while (t < dauer - 0.4) {
      nass.mische(_pfuetze(z), _n(t), g: g * (0.5 + 0.6 * z.naechste()), lage: lage);
      t += abstand * (0.8 + 0.4 * z.naechste());
    }
  }
  for (final (ab, lang, f, lage) in const [(10.6, 1.5, 150.0, 0.5), (27.3, 1.1, 185.0, -0.5), (41.0, 1.7, 135.0, 0.3)]) {
    nass.mische(_knarren(z, lang, f), _n(ab), g: 0.10, lage: lage);
  }
  // Ein Steinchen macht sich auf den Weg.
  for (final (t, a) in const [(19.2, 1.0), (19.5, 0.6), (19.68, 0.4), (19.8, 0.22)]) {
    nass.mische(_schlag(0.2, const [(900, 1, 0.03), (2100, 0.6, 0.02)]), _n(t), g: 0.09 * a, lage: -0.35);
  }
  b.addiere(nass, 0.4);
  b.addiere(Raum.neu(2.8, vor: 0.035, dumpf: 0.7, samen: 4214).hall(nass), 0.9);
  return _fertig(b, -30);
}

/// Ein Bach, der aus einer Mauer kommt, als hätte er nie jemanden getroffen.
Bus quelleBach() {
  final n = _n(23), z = KlangZufall(4219), b = Bus(n), a = RingKurve(z, n, 30), c = RingKurve(z, n, 11);
  b.addiere(_bett(n, z, [() => Filter.band(820, q: 0.7)], gleich: 1, huelle: (i) => 0.12 * (0.6 + 0.6 * a.bei(i))));
  b.addiere(_bett(n, z, [() => Filter.band(2300, q: 0.6)], gleich: 1, huelle: (i) => 0.06 * (0.4 + 0.8 * c.bei(i))));
  for (var k = 0; k < 330; k++) {
    final f = 420 * math.pow(5.2, z.naechste()), dauer = 0.02 + 0.05 * z.naechste(), p = Float64List(_n(dauer * 1.6));
    var ph = z.naechste();
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      ph += f * (1 + 7 * s) / musikRate;
      p[i] = math.sin(zweiPi * ph) * weich(s / 0.003) * math.exp(-s / (dauer * 0.4)) * weich((p.length - i) / 60);
    }
    b.mische(Probe.mono(p), (z.naechste() * n).floor(), g: 0.05 + 0.10 * math.pow(z.naechste(), 2));
  }
  return _inMono(b, -29);
}
