part of 'atmosphaeren.dart';

// Der See im August: ein altes Schiff, zuerst mit Motor, dann ohne, ein Morgen
// mit Blässhühnern und eine Pension, in der einundzwanzig Eier kochen.

/// Eine Stockente. Sie hat etwas gegen das, was gerade vorbeikommt.
void _ente(Bus b, KlangZufall z, double ab, double g, double lage, {int mal = 5}) {
  var t = ab;
  for (var k = 0; k < mal; k++) {
    final lang = k == 0 ? 0.26 : 0.17, f = 262 * (1 - 0.018 * k) * (1 + 0.02 * z.rauschen());
    final p = Float64List(_n(lang)), f1 = Filter.band(1080, q: 2.4), f2 = Filter.band(2250, q: 2.2), f3 = Filter.band(3300, q: 2.5), s = Schwinger();
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(f * (1.08 - 0.2 * u)) * (0.75 + 0.25 * math.sin(zweiPi * 62 * i / musikRate)) + 0.12 * z.rauschen();
      p[i] = (f1.schritt(x) + 0.75 * f2.schritt(x) + 0.3 * f3.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.7) * (1 - 0.11 * k);
    }
    b.mische(Probe.mono(p), _n(t), g: g, lage: lage);
    t += lang + 0.05 + 0.02 * k;
  }
}

/// Ein Blässhuhn: ein kurzer, blecherner Ton, als hätte jemand auf eine Tröte getreten.
void _blesshuhn(Bus b, KlangZufall z, double ab, double g, double lage) {
  final p = Float64List(_n(0.11)), f1 = Filter.band(1650, q: 3), f2 = Filter.band(3400, q: 3), s = Schwinger();
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, x = s.saege(560 * (0.92 + 0.2 * math.sin(math.pi * u)));
    p[i] = (f1.schritt(x) + 0.6 * f2.schritt(x)) * math.pow(math.sin(math.pi * u), 0.5);
  }
  b.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
}

/// Spatzen in einer Hecke. Es geht um nichts, aber laut.
void _spatzen(Bus b, KlangZufall z, double ab, double dauer, double g, double lage) {
  for (final t in _zeiten(z, ab, ab + dauer, 0.3, streuung: 0.7)) {
    final f = 3200 + 900 * z.naechste();
    b.mische(_pfiff(0.07 + 0.05 * z.naechste(), f * 1.12, f * (0.82 + 0.2 * z.naechste()), triller: 90, hub: 0.06, a: 0.5 + 0.5 * z.naechste()), _n(t), g: g, lage: lage + 0.25 * z.rauschen());
  }
}

/// Wasser an einem Schiffsrumpf: ein kleines Klatschen, und der hohle Bauch antwortet.
void _amRumpf(Bus b, KlangZufall z, double t, double g, double lage) {
  b.mische(_wisch(z, 0.5, Filter.band(430 + 300 * z.naechste(), q: 1), ein: 0.07, tau: 0.12), _n(t), g: g, lage: lage);
  for (var k = 0; k < 3; k++) {
    b.mische(_pfuetze(z), _n(t + 0.08 + 0.3 * z.naechste()), g: 0.55 * g, lage: lage);
  }
  if (z.naechste() < 0.5) b.mische(_schlag(0.8, const [(68, 0.9, 0.28), (118, 0.5, 0.2), (196, 0.25, 0.12)]), _n(t + 0.1), g: 0.8 * g, lage: 0.6 * lage);
}

/// Herr Müller, ein grüner Zweizylinder: Er lässt sich Zeit und klopft dabei gegen sich selbst.
Float64List _mueller(KlangZufall z, int n, int takte) {
  final p = Float64List(n), ventil = Filter.band(1900, q: 1.4);
  _hafendiesel(p, z, touren: takte / (n / musikRate));
  for (var k = 0; k < takte * 2; k++) {
    final i0 = k * n ~/ (takte * 2), a = (k.isEven ? 0.12 : 0.07) * (0.8 + 0.4 * z.naechste());
    for (var i = 0; i < _n(0.02) && i0 + i < n; i++) {
      p[i0 + i] += a * ventil.schritt(z.rauschen()) * math.exp(-i / musikRate / 0.004);
    }
  }
  return p;
}

/// Halb zehn, zwanzig Leute auf dem Sonnendeck, Lampions, Kakao. Unter allem
/// klopft der Motor, und hinten läuft das Wasser wieder zusammen.
Bus atmoSee() {
  const dauer = 58.0;
  final n = _n(dauer), z = KlangZufall(4401), wind = RingKurve(z, n, 8), kiel = RingKurve(z, n, 31);
  final b = _bett(n, z, [() => Filter.band(620, q: 0.4), () => Filter.hoch(80)], gleich: 0.25, huelle: (i) => 0.085 * (0.6 + 0.55 * kiel.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(2300, q: 0.5)], gleich: 0.15, huelle: (i) => 0.022 * math.pow(wind.bei(i), 1.6)));
  final motor = Bus(n)..mische(Probe.mono(_mueller(z, n, 319)), 0, g: 0.15, lage: -0.2);
  motor.filtere([() => Filter.tief(420)]);
  b.addiere(motor);
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.3, dauer - 1, 1.7, streuung: 0.7)) {
    nah.mische(_wisch(z, 0.9, Filter.band(700 + 300 * z.naechste(), q: 0.6), ein: 0.16, tau: 0.22), _n(t), g: 0.05 + 0.04 * z.naechste(), lage: 0.8 * z.rauschen());
    nah.mische(_pfuetze(z), _n(t + 0.3), g: 0.04, lage: 0.7 * z.rauschen());
  }
  for (var k = 0; k < 22; k++) {
    final lang = 2.2 + 3.6 * z.naechste();
    weit.mische(murmeln(z, lang, z.naechste() < 0.5 ? 108 + 38 * z.naechste() : 190 + 80 * z.naechste()), _n((dauer - 1 - lang) * z.naechste()), g: 0.035 + 0.025 * z.naechste(), lage: 0.9 * z.rauschen());
  }
  _lachen(weit, z, 9.0, 215, 0.06, 0.5);
  _lachen(weit, z, 31.2, 165, 0.055, -0.6);
  _lachen(weit, z, 47.5, 300, 0.05, 0.2);
  // Sechzig Tassen im Bord. Bei jeder Welle überlegen es sich zwei.
  for (final ab in const [4.4, 15.8, 23.1, 38.6, 52.0]) {
    weit.mische(_schlag(0.5, [(2150 + 300 * z.naechste(), 1, 0.2), (4700, 0.4, 0.1)]), _n(ab), g: 0.02, lage: 0.35);
    weit.mische(_schlag(0.5, [(2420 + 300 * z.naechste(), 1, 0.2), (5200, 0.4, 0.1)]), _n(ab + 0.09), g: 0.013, lage: 0.35);
  }
  // Die Lampions schaukeln an ihrem Kabel.
  for (final (ab, f) in const [(7.2, 520.0), (20.4, 610.0), (34.1, 480.0), (49.3, 560.0)]) {
    nah.mische(_knarren(z, 0.5, f), _n(ab), g: 0.022, lage: 0.7 * z.rauschen());
  }
  _grillen(weit, z, dauer, const [(4350.0, 0.78, -0.9, 0.004), (4620.0, 0.92, 0.9, 0.003)]);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.0, vor: 0.05, dumpf: 0.7, samen: 4402).hall(weit..addiere(nah, 0.3)), 0.4);
  return _fertig(b, -30);
}

/// Die Maschine ist aus. Keine Welle, kein Wind. Am Rumpf redet das Wasser im
/// Schlaf, eine Planke erinnert sich an etwas, und am Ufer, sehr weit weg,
/// sind die Grillen wach.
Bus atmoSeestill() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(4409), hauch = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(50)], gleich: 0.35, huelle: (i) => 0.045 * (0.5 + 0.6 * hauch.bei(i)));
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.8, dauer - 1.2, 3.1, streuung: 0.7)) {
    _amRumpf(nah, z, t, 0.03 + 0.03 * z.naechste(), 0.8 * z.rauschen());
  }
  for (final (ab, f, lage) in const [(5.6, 210.0, -0.4), (18.9, 165.0, 0.5), (27.4, 240.0, -0.7), (41.2, 185.0, 0.3), (50.0, 225.0, -0.2)]) {
    nah.mische(_knarren(z, 1.1, f), _n(ab), g: 0.05, lage: lage);
  }
  // Leute, die flüstern, obwohl es keiner verlangt hat.
  for (final (ab, silben, lage) in const [(11.0, 7, 0.6), (13.1, 4, 0.45), (33.5, 6, -0.6), (46.4, 5, 0.7)]) {
    var t = ab;
    for (var k = 0; k < silben; k++) {
      nah.mische(_wisch(z, 0.16, Filter.band(1700 + 1900 * z.naechste(), q: 1.1), ein: 0.04, tau: 0.04), _n(t), g: 0.022, lage: lage);
      t += 0.15 + 0.08 * z.naechste();
    }
  }
  // Einmal springt ein Fisch. Danach tut er, als wäre er es nicht gewesen.
  weit.mische(_schlag(0.25, const [(210, 1, 0.08), (430, 0.5, 0.05)]), _n(23.6), g: 0.05, lage: 0.75);
  for (var k = 0; k < 6; k++) {
    weit.mische(_pfuetze(z), _n(23.65 + 0.5 * z.naechste()), g: 0.06, lage: 0.75);
  }
  _grillen(weit, z, dauer, const [(4320.0, 0.8, -0.95, 0.0055), (4680.0, 0.94, 0.95, 0.004), (4100.0, 1.1, -0.6, 0.0025)]);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(2.2, vor: 0.09, dumpf: 0.6, samen: 4410).hall(weit..addiere(nah, 0.35)), 0.55);
  return _fertig(b, -37);
}

/// Sechs Uhr. Herr Müller läuft wieder, das Wasser glitzert hörbar, und die
/// Blässhühner haben schon den ersten Streit.
Bus atmoSeefrueh() {
  const dauer = 54.0;
  final n = _n(dauer), z = KlangZufall(4421), kiel = RingKurve(z, n, 27);
  final b = _bett(n, z, [() => Filter.band(680, q: 0.4), () => Filter.hoch(80)], gleich: 0.25, huelle: (i) => 0.075 * (0.6 + 0.55 * kiel.bei(i)));
  final motor = Bus(n)..mische(Probe.mono(_mueller(z, n, 297)), 0, g: 0.13, lage: -0.2);
  motor.filtere([() => Filter.tief(480)]);
  b.addiere(motor);
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.3, dauer - 1, 1.5, streuung: 0.7)) {
    nah.mische(_wisch(z, 0.8, Filter.band(850 + 400 * z.naechste(), q: 0.6), ein: 0.14, tau: 0.2), _n(t), g: 0.05 + 0.035 * z.naechste(), lage: 0.8 * z.rauschen());
    nah.mische(_pfuetze(z), _n(t + 0.25), g: 0.045, lage: 0.7 * z.rauschen());
  }
  for (final (ab, lage) in const [(3.1, -0.8), (3.5, -0.8), (4.3, -0.7), (16.0, 0.8), (16.3, 0.75), (29.4, -0.6), (41.0, 0.6), (41.7, 0.65), (42.0, 0.6)]) {
    _blesshuhn(weit, z, ab, 0.05, lage);
  }
  _ente(weit, z, 22.4, 0.06, 0.7);
  _ente(weit, z, 47.8, 0.04, -0.75, mal: 3);
  _segler(weit, z, 10.5, 0.012, -0.8, 0.5);
  _segler(weit, z, 35.2, 0.01, 0.8, -0.4, zahl: 3);
  for (var k = 0; k < 7; k++) {
    final lang = 1.8 + 2.4 * z.naechste();
    weit.mische(murmeln(z, lang, z.naechste() < 0.5 ? 106 + 34 * z.naechste() : 185 + 60 * z.naechste()), _n((dauer - 1 - lang) * z.naechste()), g: 0.028, lage: 0.8 * z.rauschen());
  }
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.6, vor: 0.08, dumpf: 0.6, samen: 4422).hall(weit..addiere(nah, 0.3)), 0.45);
  return _fertig(b, -31);
}

/// Der Garten der Pension Sommer, zwanzig nach sechs: Spatzen, zwanzig Decken auf
/// der Leine, das Wasser am Steg. Im Apfelbaum sitzt eine Amsel und singt nicht.
Bus atmoPensionsgarten() {
  const dauer = 55.0;
  final n = _n(dauer), z = KlangZufall(4433), wind = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(600), () => Filter.hoch(70)], gleich: 0.3, huelle: (i) => 0.05 * (0.5 + 0.6 * wind.bei(i)));
  // Der Apfelbaum.
  b.addiere(_bett(n, z, [() => Filter.band(3100, q: 0.45), () => Filter.tief(7500)], gleich: 0.15, huelle: (i) => 0.055 * math.pow(wind.bei(i), 1.6)));
  final nah = Bus(n), weit = Bus(n);
  for (final (ab, lang, lage) in const [(1.4, 4.0, -0.7), (12.8, 2.6, -0.6), (20.0, 5.2, 0.6), (33.0, 3.0, -0.75), (44.6, 4.4, 0.55)]) {
    _spatzen(weit, z, ab, lang, 0.03, lage);
  }
  // Die Decken schlagen im Wind, sehr ordentlich eine nach der anderen.
  for (final t in _zeiten(z, 2, dauer - 2, 4.4, streuung: 0.6)) {
    nah.mische(_wisch(z, 0.7, Filter.band(360 + 160 * z.naechste(), q: 0.6), ein: 0.09, tau: 0.14), _n(t), g: 0.11 * (0.4 + wind.bei(_n(t))), lage: 0.35 + 0.3 * z.rauschen());
  }
  for (final t in _zeiten(z, 0.6, dauer - 1, 2.6, streuung: 0.7)) {
    _amRumpf(weit, z, t, 0.028, -0.8);
  }
  // Durch das Küchenfenster: Teller, Löffel, ein Deckel.
  for (final (ab, f) in const [(6.8, 1900.0), (7.1, 2350.0), (16.4, 1480.0), (26.2, 2600.0), (26.5, 2250.0), (26.75, 2480.0), (39.9, 1700.0), (48.7, 2400.0)]) {
    weit.mische(_schlag(0.4, [(f, 1, 0.14), (2.6 * f, 0.35, 0.07)]), _n(ab), g: 0.02, lage: 0.8);
  }
  // Eine Biene prüft die Rosen und dann, sicherheitshalber, dich.
  for (final (ab, von, nach) in const [(9.5, -0.9, 0.2), (36.5, 0.7, -0.6)]) {
    final p = Probe.neu(3.4), s = Schwinger(), form = Filter.band(520, q: 1.1);
    for (var i = 0; i < p.l.length; i++) {
      final u = i / p.l.length, lage = von + (nach - von) * u;
      final x = form.schritt(s.saege(218 * (1 + 0.05 * math.sin(zweiPi * 1.7 * u * 3.4) + 0.03 * math.sin(math.pi * u)))) * math.pow(math.sin(math.pi * u), 1.8);
      p.l[i] = x * math.sqrt(0.5 - 0.48 * lage);
      p.r[i] = x * math.sqrt(0.5 + 0.48 * lage);
    }
    nah.mische(p, _n(ab), g: 0.05);
  }
  for (var k = 0; k < 9; k++) {
    final lang = 1.8 + 2.6 * z.naechste();
    weit.mische(murmeln(z, lang, z.naechste() < 0.5 ? 106 + 34 * z.naechste() : 185 + 60 * z.naechste()), _n((dauer - 1 - lang) * z.naechste()), g: 0.025, lage: 0.8 * z.rauschen());
  }
  _ente(weit, z, 30.2, 0.03, -0.85, mal: 4);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(0.9, vor: 0.04, dumpf: 0.75, samen: 4434).hall(weit..addiere(nah, 0.3)), 0.4);
  return _fertig(b, -32);
}

/// Unter Deck auf der „Geduld“: Holz, sechzig Tassen an Haken und direkt hinter
/// der Wand der See.
Bus atmoSchiffsbauch() {
  final n = _n(46), z = KlangZufall(4441), welle = RingKurve(z, n, 14);
  final b = _bett(n, z, [() => Filter.tief(230), () => Filter.hoch(38)], gleich: 0.6, huelle: (i) => 0.2 * (0.45 + 0.7 * welle.bei(i)));
  for (final t in _zeiten(z, 0.4, 44.5, 1.9, streuung: 0.7)) {
    _amRumpf(b, z, t, 0.055 + 0.04 * z.naechste(), z.naechste() < 0.5 ? -0.6 : 0.6);
  }
  for (final (ab, f) in const [(6.1, 140.0), (15.3, 175.0), (24.8, 125.0), (33.0, 160.0), (41.4, 135.0)]) {
    b.mische(_knarren(z, 1.3, f), _n(ab), g: 0.11, lage: 0.4 * z.rauschen());
  }
  for (final ab in const [3.2, 11.9, 20.6, 29.7, 38.8]) {
    for (var k = 0; k < 3; k++) {
      b.mische(_schlag(0.5, [(1950 + 700 * z.naechste(), 1, 0.2), (4600, 0.35, 0.1)]), _n(ab + 0.12 * k + 0.05 * z.naechste()), g: 0.026 * (1 - 0.25 * k), lage: 0.4);
    }
  }
  return _inMono(b, -32);
}

/// Im Haus der Pension, kurz vor sieben: gebügelte Stille, oben geht jemand auf
/// Socken, und in der Hecke vor dem Fenster wird gestritten.
Bus atmoPension() {
  final n = _n(48), z = KlangZufall(4447), luft = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(280), () => Filter.hoch(45)], gleich: 0.5, huelle: (i) => 0.07 * (0.6 + 0.5 * luft.bei(i)));
  final fenster = Bus(n);
  for (final (ab, lang) in const [(2.0, 3.6), (14.5, 2.4), (23.0, 4.6), (37.2, 3.4)]) {
    _spatzen(fenster, z, ab, lang, 0.05, 0.3);
  }
  for (var k = 0; k < 5; k++) {
    fenster.mische(murmeln(z, 2.6, k.isEven ? 116 : 205), _n(4 + 8.4 * k), g: 0.05, lage: -0.2);
  }
  fenster.filtere([() => Filter.tief(1500)]);
  b.addiere(fenster);
  for (final (ab, zahl) in const [(8.6, 5), (28.0, 7), (43.0, 3)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_schlag(0.3, const [(82, 1, 0.09), (150, 0.4, 0.06)]), _n(ab + 0.52 * k + 0.04 * z.naechste()), g: 0.06, lage: -0.5 + 0.12 * k);
      if (k % 3 == 1) b.mische(_knarren(z, 0.35, 260), _n(ab + 0.52 * k + 0.05), g: 0.03, lage: -0.5 + 0.12 * k);
    }
  }
  for (final (ab, f) in const [(19.4, 1750.0), (19.7, 2200.0), (34.6, 2450.0)]) {
    b.mische(_schlag(0.4, [(f, 1, 0.15), (2.7 * f, 0.3, 0.08)]), _n(ab), g: 0.03, lage: 0.6);
  }
  return _inMono(b, -33);
}

/// Der Schiffsdiesel aus der Nähe. Er ist grün, heißt Müller und ist gern warm.
Bus quelleMueller() {
  final n = _n(20), z = KlangZufall(4451);
  final b = Bus(n)..mische(Probe.mono(_mueller(z, n, 110)), 0, g: 0.5);
  final pfeift = Float64List(n);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate;
    pfeift[i] = 0.010 * math.sin(zweiPi * 1240 * s) * (0.6 + 0.4 * math.sin(zweiPi * 5.5 * s));
  }
  b.mische(Probe.mono(pfeift), 0);
  return _inMono(b, -27);
}

/// Einundzwanzig Eier in einem Eierkocher für sechs. Daneben schnurrt die Uhr, die nur bis sechs zählt.
Bus quelleEierkocher() {
  final n = _n(22), z = KlangZufall(4457), hitze = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.band(520, q: 0.7)], gleich: 1, huelle: (i) => 0.2 * (0.6 + 0.6 * hitze.bei(i)));
  _tropfen(b, z, jeSekunde: 26, fMin: 260, fMax: 900, staerke: 0.24, t60: 0.03);
  // Sie stoßen aneinander und sagen jedes Mal dasselbe.
  for (final t in _zeiten(z, 0.05, 21.8, 0.16, streuung: 0.8)) {
    b.mische(_schlag(0.06, [(1650 + 900 * z.naechste(), 1, 0.016), (3900, 0.4, 0.008)]), _n(t), g: 0.05 + 0.08 * z.naechste());
  }
  for (var k = 0; k < 88; k++) {
    b.mische(_schlag(0.03, const [(3300, 1, 0.006), (5200, 0.5, 0.004)]), k * n ~/ 88, g: k.isEven ? 0.03 : 0.02);
  }
  return _inMono(b, -29);
}

/// Der Tretschwan am Haken: Er schaukelt, und sein Hals denkt darüber nach.
Bus quelleSchwan() {
  final n = _n(24), z = KlangZufall(4463);
  final b = _bett(n, z, [() => Filter.band(420, q: 0.8)], gleich: 1, huelle: (i) => 0.05);
  for (final t in _zeiten(z, 0.3, 22.6, 1.3, streuung: 0.6)) {
    _amRumpf(b, z, t, 0.09 + 0.05 * z.naechste(), 0);
  }
  for (final (ab, f) in const [(2.6, 760.0), (8.0, 910.0), (13.7, 820.0), (19.1, 980.0)]) {
    b.mische(_knarren(z, 0.6, f), _n(ab), g: 0.12);
    b.mische(_pfiff(0.32, f * 1.4, f * 1.75, a: 0.5), _n(ab + 0.25), g: 0.03);
  }
  return _inMono(b, -31);
}
