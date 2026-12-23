part of 'atmosphaeren.dart';

// Orte der langen Kapitel: am Tag, unter der Erde, im stehenden Zug. Gebaut wie
// die Atmosphären der Akten, nahtlose Schleifen von rund einer Dreiviertelminute.

/// Zufällige Zeitpunkte zwischen [von] und [bis] im mittleren Abstand [schritt].
Iterable<double> _zeiten(KlangZufall z, double von, double bis, double schritt, {double streuung = 0.5}) sync* {
  for (var t = von + schritt * z.naechste(); t < bis; t += schritt * (1 - streuung + 2 * streuung * z.naechste())) {
    yield t;
  }
}

/// Eine Stimme ohne Worte: Sägezahn durch zwei Formanten, im Takt der Silben.
/// Aus der Ferne und im Hall klingt sie nach Leuten, aus der Nähe nach nichts.
Probe _murmeln(KlangZufall z, double dauer, double f0) {
  final p = Float64List(_n(dauer));
  final s = Schwinger(z.naechste()), hoehe = Wanderer(z, 3), f1 = Filter.band(500, q: 5), f2 = Filter.band(1400, q: 6);
  final silben = 4.2 + 1.4 * z.naechste(), pausen = 1.6 + 1.4 * z.naechste();
  var naechste = 0, laut = 0.0;
  final huelle = Glatt(9);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    if (i >= naechste) {
      naechste = i + _n((0.7 + 0.6 * z.naechste()) / silben);
      f1.stimme(Filter.band(320 + 480 * z.naechste(), q: 5));
      f2.stimme(Filter.band(900 + 1300 * z.naechste(), q: 6));
      laut = (t % (pausen + 0.8)) > pausen ? 0 : 0.4 + 0.6 * z.naechste();
    }
    final x = s.saege(f0 * (1 + 0.13 * hoehe.schritt() - 0.06 * (t % pausen) / pausen));
    p[i] = (f1.schritt(x) + 0.5 * f2.schritt(x)) * huelle.schritt(laut);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.05, aus: 0.15);
  return q;
}

/// Ein Rauschstoß durch [filter], der in [ein] anschwillt und mit [tau] fällt.
Probe _wisch(KlangZufall z, double dauer, Filter filter, {double ein = 0.03, double tau = 0.12}) {
  final p = Float64List(_n(dauer));
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    p[i] = filter.schritt(z.rauschen()) * weich(t / ein) * math.exp(-math.max(0, t - ein) / tau);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.001, aus: 0.02);
  return q;
}

/// Mehrere Moden auf einmal: Frequenz, Stärke, Nachhall.
Probe _schlag(double dauer, List<(double, double, double)> moden) {
  final p = Float64List(_n(dauer));
  for (final (f, a, t60) in moden) {
    mode(p, f, a, t60);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0008, aus: 0.03);
  return q;
}

/// Grabung bei Tag: Schaufeln im Sand, zwei Hacken, ein Sieb. Einer ruft vor,
/// die Reihe antwortet, und eine Fliege hat sich für jemanden entschieden.
Bus atmoGrabung() {
  final n = _n(44), z = KlangZufall(1409);
  final luft = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.tief(800), () => Filter.hoch(130)], gleich: 0.25, huelle: (i) => 0.13 * (0.3 + luft.bei(i)));
  final arbeit = Bus(n);
  // Schaufeln: ein Stich, ein Schwung, der Sand rieselt vom Haufen.
  for (final (lage, ab, takt, g) in const [(-0.6, 0.4, 3.1, 0.20), (0.15, 1.7, 3.7, 0.13), (0.7, 2.6, 4.3, 0.09)]) {
    for (var t = ab; t < 42; t += takt * (0.92 + 0.16 * z.naechste())) {
      if (z.naechste() < 0.18) continue;
      arbeit.mische(_wisch(z, 0.3, Filter.band(1500 + 500 * z.naechste(), q: 0.8), ein: 0.05, tau: 0.07), _n(t), g: g, lage: lage);
      arbeit.mische(_wisch(z, 0.9, Filter.band(3100 + 700 * z.naechste(), q: 0.6), ein: 0.12, tau: 0.22), _n(t + 0.85), g: g * 0.6, lage: lage + 0.1);
    }
  }
  // Hacken: trockener Schlag, manchmal trifft eine auf Stein.
  for (final (lage, ab, takt) in const [(-0.25, 0.9, 1.9), (0.45, 1.3, 2.3)]) {
    for (var t = ab; t < 43; t += takt * (0.96 + 0.08 * z.naechste())) {
      final pause = (t / 11).floor().isOdd == (lage > 0);
      if (pause) continue;
      final stein = z.naechste() < 0.22;
      arbeit.mische(_schlag(0.3, [(118, 0.8, 0.09), (240, 0.4, 0.05), if (stein) ...[(2650, 0.35, 0.16), (4180, 0.2, 0.1)]]), _n(t), g: 0.13, lage: lage);
      arbeit.mische(_wisch(z, 0.12, Filter.band(1900, q: 0.7), ein: 0.002, tau: 0.03), _n(t), g: 0.10, lage: lage);
    }
  }
  // Das Sieb: hin und her, vier Mal in der Sekunde.
  for (final ab in const [8.2, 27.5]) {
    for (var k = 0; k < 15; k++) {
      final h = math.sin(math.pi * (k + 1) / 16);
      arbeit.mische(_wisch(z, 0.24, Filter.band(k.isEven ? 2700 : 3300, q: 0.9), ein: 0.06, tau: 0.05), _n(ab + 0.24 * k), g: 0.12 * h, lage: 0.35 + (k.isEven ? 0.05 : -0.05));
    }
  }
  b.addiere(arbeit);
  // Vorsänger und Reihe, vom Hang gegenüber.
  final lied = Bus(n);
  void ruf(double ab, List<(double, double)> toene, int stimmen, double g) {
    for (var s = 0; s < stimmen; s++) {
      var t = ab + 0.05 * z.naechste();
      final um = 1 + 0.012 * z.rauschen(), lage = stimmen == 1 ? -0.3 : -0.5 + z.naechste(), saege = Schwinger(z.naechste());
      final f1 = Filter.band(560 + 90 * z.naechste(), q: 4), f2 = Filter.band(1050 + 150 * z.naechste(), q: 5);
      for (final (midi, dauer) in toene) {
        final p = Float64List(_n(dauer)), f = frequenz(midi) * um;
        for (var i = 0; i < p.length; i++) {
          final u = i / musikRate, x = saege.saege(f * (1 - 0.06 * math.exp(-u / 0.05) + 0.008 * math.sin(zweiPi * 5.3 * u)));
          p[i] = (f1.schritt(x) + 0.6 * f2.schritt(x)) * weich(u / 0.06) * weich((dauer - u) / 0.12);
        }
        lied.mische(Probe.mono(p), _n(t), g: g, lage: lage);
        t += dauer;
      }
    }
  }

  for (final ab in const [3.4, 16.2, 33.0]) {
    ruf(ab, const [(57, 0.5), (60, 0.35), (62, 0.9), (60, 0.8)], 1, 0.11);
    ruf(ab + 3.1, const [(50, 0.5), (53, 0.35), (55, 1.2)], 6, 0.045);
  }
  lied.filtere([() => Filter.tief(1700)]);
  b.addiere(lied, 0.4);
  b.addiere(Raum.saal().hall(lied..addiere(arbeit, 0.12)), 0.6);
  // Die Fliege kommt, umrundet und überlegt es sich.
  for (final (ab, dauer) in const [(12.6, 2.6), (22.1, 1.7), (38.3, 3.0)]) {
    final p = Probe.neu(dauer), s = Schwinger(), w = Wanderer(z, 7), hell = Filter.band(1300, q: 0.7);
    for (var i = 0; i < p.l.length; i++) {
      final t = i / musikRate, u = t / dauer, r = math.sin(zweiPi * 1.1 * t + 0.6), h = math.pow(math.sin(math.pi * u), 2) * (0.6 + 0.4 * math.cos(zweiPi * 1.1 * t));
      final x = s.saege(196 * (1 + 0.09 * w.schritt() + 0.05 * r)), y = (0.25 * x + hell.schritt(x)) * h;
      p.l[i] = y * math.sqrt(0.5 - 0.42 * r);
      p.r[i] = y * math.sqrt(0.5 + 0.42 * r);
    }
    b.mische(p, _n(ab), g: 0.05);
  }
  return _fertig(b, -28);
}

/// Im Grab: So still, dass man den Sand hört. Er rieselt aus einer Fuge, hört
/// auf, fängt wieder an. Oben, sehr weit weg, arbeitet noch jemand.
Bus atmoGrab() {
  final n = _n(42), z = KlangZufall(1423);
  final zug = RingKurve(z, n, 6), rinnt = RingKurve(z, n, 11);
  final b = _bett(n, z, [() => Filter.tief(150), () => Filter.hoch(38)], gleich: 0.5, huelle: (i) => 0.34 * (0.7 + 0.4 * zug.bei(i)));
  // Der Schacht atmet.
  b.addiere(_bett(n, z, [() => Filter.band(268, q: 5)], gleich: 0.4, huelle: (i) => 0.42 * math.pow(zug.bei((i + n ~/ 3) % n), 2)));
  // Karbidlampe: ein dünnes Zischen, dicht am Ohr.
  b.addiere(_bett(n, z, [() => Filter.hoch(4200), () => Filter.tief(8200)], gleich: 0.7, rosa: false, huelle: (i) => 0.012));
  final koerner = Bus(n);
  _tropfen(koerner, z, jeSekunde: 150, fMin: 2300, fMax: 6800, staerke: 0.12, t60: 0.01, haerte: 2.6);
  for (var i = 0; i < n; i++) {
    final h = klemme((rinnt.bei(i) - 0.52) * 3.4, 0, 1);
    koerner.l[i] *= h * 0.5;
    koerner.r[i] *= h;
  }
  b.addiere(koerner, 0.8);
  final weit = Bus(n);
  // Ein Steinchen löst sich und springt zwei Stufen hinunter.
  for (final (ab, lage) in const [(7.4, -0.5), (23.9, 0.6), (35.2, 0.1)]) {
    var t = ab, g = 0.10;
    for (var k = 0; k < 4 + (3 * z.naechste()).floor(); k++) {
      weit.mische(_schlag(0.12, [(1650 + 500 * z.naechste(), 0.5, 0.03), (3300 + 900 * z.naechste(), 0.3, 0.02), (620, 0.25, 0.04)]), _n(t), g: g, lage: lage);
      t += 0.30 * math.pow(0.72, k) + 0.03;
      g *= 0.66;
    }
  }
  for (var t = 1.1; t < 41; t += 2.05 + 0.12 * z.naechste()) {
    if ((t / 9).floor() % 3 == 2) continue;
    weit.mische(_schlag(0.3, const [(104, 0.8, 0.12), (212, 0.4, 0.08), (690, 0.08, 0.05)]), _n(t), g: 0.055, lage: 0.3);
  }
  // Der Stein arbeitet.
  weit.mische(_knarren(z, 0.5, 96), _n(15.3), g: 0.12, lage: -0.3);
  weit.mische(_knarren(z, 0.35, 84), _n(30.8), g: 0.10, lage: 0.4);
  b.addiere(weit, 0.35);
  b.addiere(Raum.gewoelbe().hall(weit..addiere(koerner, 0.25)), 0.9);
  return _fertig(b, -31);
}

/// Bahnsteig, Wien 1931, kurz vor der Abfahrt: Die Lokomotive atmet, Karren
/// rattern, viele Leute sagen gleichzeitig auf Wiedersehen.
Bus atmoBahnsteig() {
  final n = _n(44), z = KlangZufall(1427);
  final dampf = RingKurve(z, n, 10);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(60)], gleich: 0.4, huelle: (i) => 0.24);
  b.addiere(_bett(n, z, [() => Filter.hoch(1800), () => Filter.tief(7000)], gleich: 0.25, rosa: false, huelle: (i) => 0.05 * math.pow(dampf.bei(i), 2)));
  final halle = Bus(n);
  // Luftpumpe der Lokomotive: zwei Takte, immer gleich müde.
  for (var k = 0; k < 40; k++) {
    final t = 0.3 + k * 1.09;
    halle.mische(_wisch(z, 0.34, Filter.band(k.isEven ? 900 : 720, q: 0.9), ein: 0.02, tau: 0.09), _n(t), g: k.isEven ? 0.11 : 0.08, lage: -0.65);
    halle.mische(_schlag(0.2, const [(92, 0.7, 0.1), (310, 0.3, 0.05)]), _n(t + 0.02), g: 0.07, lage: -0.65);
  }
  // Der Zylinder lässt Dampf ab.
  for (final ab in const [10.4, 30.2]) {
    final p = Float64List(_n(2.8)), f = Filter.band(2600, q: 0.5);
    for (var i = 0; i < p.length; i++) {
      final t = i / musikRate;
      p[i] = f.schritt(z.rauschen()) * weich(t / 0.05) * math.exp(-t / 1.1) * (1 - 0.25 * math.sin(zweiPi * 11 * t));
    }
    final q = Probe.mono(p);
    kanten(q, aus: 0.4);
    halle.mische(q, _n(ab), g: 0.13, lage: -0.6);
  }
  // Leute.
  for (var k = 0; k < 26; k++) {
    final dauer = 3.0 + 3 * z.naechste();
    halle.mische(_murmeln(z, dauer, z.naechste() < 0.5 ? 105 + 40 * z.naechste() : 185 + 60 * z.naechste()), _n((43.5 - dauer) * z.naechste()), g: 0.055 + 0.05 * z.naechste(), lage: 0.9 * z.rauschen());
  }
  for (final (ab, von, bis, takt) in const [(4.2, 0.8, -0.2, 0.41), (20.6, -0.5, 0.6, 0.47), (34.1, 0.7, 0.1, 0.38)]) {
    for (var k = 0; k < 11; k++) {
      halle.mische(_schlag(0.09, [(160 + 20 * z.naechste(), 0.5, 0.05), (1300, 0.18, 0.02)]), _n(ab + takt * k), g: 0.09, lage: von + (bis - von) * k / 10);
    }
  }
  // Ein Gepäckkarren mit einem Rad, das nicht rund ist.
  for (final ab in const [14.0, 37.0]) {
    for (var k = 0; k < 26; k++) {
      final x = k / 25, nah = math.sin(math.pi * (0.1 + 0.85 * x));
      halle.mische(_schlag(0.08, [(210 + 60 * z.naechste(), 0.5, 0.04), (870, 0.3, 0.03), (2300, 0.15, 0.02)]), _n(ab + 0.13 * k + (k % 4 == 0 ? 0.03 : 0)), g: (k % 4 == 0 ? 0.12 : 0.06) * nah, lage: 0.8 - 1.5 * x);
    }
  }
  // Die Bahnhofsglocke, zweimal.
  for (final ab in const [25.6, 26.5]) {
    halle.mische(_schlag(2.6, const [(784, 0.5, 2.4), (1572, 0.35, 1.7), (2130, 0.2, 1.1), (3160, 0.12, 0.6)]), _n(ab), g: 0.06, lage: 0.5);
  }
  b.addiere(halle, 0.55);
  b.addiere(Raum.saal().hall(halle)..filtere([() => Filter.tief(3800)]), 0.8);
  return _fertig(b, -28);
}

/// Der Nachtexpress steht in der Schneewehe. Kein Schienenstoß mehr, nur Wind
/// an den Scheiben, die Heizung klopft, und zwei Abteile weiter schnarcht
/// jemand, dem das alles recht ist.
Bus atmoSchneezug() {
  final n = _n(43), z = KlangZufall(1429);
  final boe = RingKurve(z, n, 8), fein = RingKurve(z, n, 26);
  double zug(int i) => math.pow(boe.bei(i), 1.7).toDouble();
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(45)], gleich: 0.45, huelle: (i) => 0.42 * (0.25 + zug(i)));
  // Es pfeift durch den Lüfter über dem Fenster.
  for (final (f, spaet) in const [(590.0, 0), (884.0, 900)]) {
    b.addiere(_bett(n, z, [() => Filter.band(f, q: 14)], gleich: 0.3, huelle: (i) => 0.5 * math.pow(zug((i - spaet + n) % n), 1.5) * (0.4 + 0.6 * fein.bei(i))));
  }
  final flocken = Bus(n);
  _tropfen(flocken, z, jeSekunde: 70, fMin: 2100, fMax: 5200, staerke: 0.13, t60: 0.009, haerte: 3);
  for (var i = 0; i < n; i++) {
    final h = 0.1 + 1.2 * zug(i);
    flocken.l[i] *= h;
    flocken.r[i] *= h * 0.6;
  }
  b.addiere(flocken);
  final innen = Bus(n);
  // Dampfheizung: Das Rohr klopft, wird schneller, seufzt.
  for (final (ab, zahl, lage) in const [(5.6, 6, -0.6), (18.9, 4, -0.5), (33.7, 8, -0.65)]) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      innen.mische(_schlag(0.5, [(412, 0.5, 0.28), (1034, 0.35, 0.2), (1890, 0.18, 0.12), (3020, 0.08, 0.08)]), _n(t), g: 0.07 * (0.5 + 0.5 * z.naechste()), lage: lage);
      t += 0.42 * math.pow(0.88, k) + 0.05 * z.naechste();
    }
    innen.mische(_wisch(z, 1.5, Filter.band(2900, q: 0.7), ein: 0.35, tau: 0.4), _n(t + 0.3), g: 0.035, lage: lage);
  }
  for (final (ab, d, f, l) in [(2.2, 0.7, 260.0, 0.4), (11.8, 0.5, 330.0, -0.2), (26.0, 0.9, 230.0, 0.55), (39.4, 0.5, 300.0, 0.1)]) {
    innen.mische(_knarren(z, d, f), _n(ab), g: 0.07, lage: l);
  }
  // Schnarchen: ein Zug ein, ein Seufzer aus.
  for (var t = 1.4; t < 38; t += 4.6 + 0.3 * z.naechste()) {
    if (t > 21 && t < 27) continue;
    final p = Float64List(_n(2.9)), f = Filter.band(330, q: 1.6), g = Filter.band(760, q: 2), aus = Filter.band(620, q: 0.8);
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      ph += (31 - 5 * s) / musikRate;
      final x = z.rauschen(), r = math.pow(0.5 + 0.5 * math.cos(zweiPi * ph), 3);
      p[i] = s < 1.25 ? (f.schritt(x) + 0.5 * g.schritt(x)) * r * math.pow(math.sin(math.pi * s / 1.25), 1.4) : 0.22 * aus.schritt(x) * math.sin(math.pi * klemme((s - 1.5) / 1.3, 0, 1));
    }
    innen.mische(Probe.mono(p), _n(t), g: 0.07, lage: 0.7);
  }
  innen.filtere([() => Filter.tief(3200)]);
  b.addiere(innen);
  b.addiere(Raum.zimmer().hall(innen), 0.5);
  return _fertig(b, -30);
}

/// Regie und Tonkabine: Röhren brummen, Lüfter drehen, eine Bandspule eiert.
/// Ab und zu fällt ein Relais, und nebenan meldet sich der Fernschreiber.
Bus atmoRegie() {
  final n = _n(40), z = KlangZufall(1433);
  final b = _bett(n, z, [() => Filter.band(520, q: 0.5), () => Filter.tief(2400)], gleich: 0.3, huelle: (i) => 0.13);
  final brumm = Float64List(n);
  for (final (f, a) in const [(50.0, 0.030), (100.0, 0.050), (150.0, 0.016), (200.0, 0.020), (300.0, 0.009), (400.0, 0.005)]) {
    for (var i = 0; i < n; i++) {
      brumm[i] += a * math.sin(zweiPi * f * i / musikRate + f);
    }
  }
  b.mische(Probe.mono(brumm), 0, g: 0.8, lage: -0.2);
  final geraete = Bus(n);
  // Die Spule: 38 Umdrehungen in vierzig Sekunden, einmal je Runde streift sie.
  for (var k = 0; k < 38; k++) {
    final t = k * 40 / 38;
    geraete.mische(_wisch(z, 0.5, Filter.band(1150, q: 1.2), ein: 0.16, tau: 0.12), _n(t), g: 0.045, lage: 0.45);
    if (k % 2 == 0) geraete.mische(_schlag(0.05, const [(1900, 0.3, 0.02), (780, 0.3, 0.02)]), _n(t + 0.3), g: 0.02, lage: 0.45);
  }
  for (final t in _zeiten(z, 1, 39, 5.2)) {
    geraete.mische(_schlag(0.1, [(2300 + 400 * z.naechste(), 0.5, 0.025), (640, 0.5, 0.03)]), _n(t), g: 0.12, lage: -0.6 + 0.3 * z.naechste());
    if (z.naechste() < 0.5) geraete.mische(_schlag(0.1, [(2050, 0.4, 0.025), (590, 0.4, 0.03)]), _n(t + 0.11 + 0.1 * z.naechste()), g: 0.06, lage: -0.6);
  }
  // Fernschreiber hinter der Wand.
  final wand = Bus(n);
  for (final (ab, zeichen) in const [(9.0, 34), (27.4, 21)]) {
    for (var k = 0; k < zeichen; k++) {
      if (z.naechste() < 0.12) continue;
      wand.mische(_schlag(0.05, [(1500 + 700 * z.naechste(), 0.5, 0.018), (430, 0.4, 0.025)]), _n(ab + 0.15 * k), g: 0.42, lage: 0.75);
    }
    wand.mische(_schlag(0.9, const [(2093, 0.5, 0.8), (4210, 0.2, 0.4)]), _n(ab + 0.15 * zeichen + 0.2), g: 0.13, lage: 0.75);
  }
  wand.filtere([() => Filter.tief(1100)]);
  b.addiere(geraete);
  b.addiere(wand);
  b.addiere(Raum.zimmer().hall(geraete..addiere(wand)), 0.35);
  return _fertig(b, -30);
}

/// Pooldeck am Vormittag, bevor der Hurrikan kommt: flache Dünung, Möwen, die
/// Umwälzpumpe gluckst, eine Leine schlägt an den Fahnenmast.
Bus atmoPool() {
  final n = _n(44), z = KlangZufall(1439);
  final wellen = Float64List(n);
  // Sechs Wellen je Schleife, jede läuft langsam auf und schnell zurück.
  for (var i = 0; i < n; i++) {
    final u = (i * 6 / n) % 1;
    wellen[i] = u < 0.55 ? math.pow(math.sin(math.pi * u / 1.1), 2).toDouble() : math.pow(math.cos(math.pi * (u - 0.55) / 0.9), 2).toDouble();
  }
  final b = _bett(n, z, [() => Filter.tief(900), () => Filter.hoch(90)], gleich: 0.2, huelle: (i) => 0.05 + 0.20 * wellen[i]);
  b.addiere(_bett(n, z, [() => Filter.hoch(1700), () => Filter.tief(6000)], gleich: 0.15, rosa: false, huelle: (i) => 0.05 * math.pow(wellen[(i - 14000 + n) % n], 2)));
  final palme = RingKurve(z, n, 9), wedel = RingKurve(z, n, 90);
  b.addiere(_bett(n, z, [() => Filter.band(3400, q: 0.7)], gleich: 0.1, huelle: (i) => 0.34 * math.pow(palme.bei(i), 2.2) * (0.3 + 0.7 * wedel.bei(i))));
  // Pumpe und Skimmer.
  final pumpe = Float64List(n);
  for (final (f, a) in const [(58.0, 0.02), (116.0, 0.026), (174.0, 0.01)]) {
    for (var i = 0; i < n; i++) {
      pumpe[i] += a * math.sin(zweiPi * f * i / musikRate);
    }
  }
  b.mische(Probe.mono(pumpe), 0, g: 0.55, lage: 0.5);
  for (final t in _zeiten(z, 0.5, 43, 0.85, streuung: 0.8)) {
    b.mische(_pfuetze(z), _n(t), g: 0.045 + 0.05 * z.naechste(), lage: 0.4 + 0.25 * z.naechste());
  }
  final hof = Bus(n);
  // Möwen: ein langer Ruf, dann Gelächter.
  void moewe(double ab, double g, double lage, {int lacher = 0}) {
    void ton(double t, double dauer, double f, double a) {
      final p = Float64List(_n(dauer)), f1 = Filter.band(1500, q: 1.4), f2 = Filter.band(3100, q: 1.6), s = Schwinger();
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length, x = s.saege(f * (0.78 + 0.34 * math.sin(math.pi * math.pow(u, 0.6)) - 0.12 * u));
        p[i] = (f1.schritt(x) + 0.7 * f2.schritt(x)) * math.pow(math.sin(math.pi * u), 0.6) * a;
      }
      hof.mische(Probe.mono(p), _n(t), g: g, lage: lage);
    }

    ton(ab, 0.62, 980, 1);
    for (var k = 0; k < lacher; k++) {
      ton(ab + 0.75 + 0.23 * k, 0.19, 1060 - 22.0 * k, 0.8 - 0.06 * k);
    }
  }

  moewe(3.0, 0.07, -0.5, lacher: 6);
  moewe(9.4, 0.035, 0.6);
  moewe(17.8, 0.055, 0.2, lacher: 4);
  moewe(26.5, 0.03, -0.75, lacher: 7);
  moewe(35.9, 0.06, -0.1);
  moewe(37.2, 0.04, 0.5, lacher: 5);
  // Die Leine am Fahnenmast.
  for (final t in _zeiten(z, 1, 42.5, 1.9, streuung: 0.7)) {
    final g = palme.bei(_n(t));
    if (g < 0.35) continue;
    hof.mische(_schlag(1.1, [(1240, 0.5, 0.9), (2790, 0.35, 0.6), (4410, 0.2, 0.35)]), _n(t), g: 0.035 * g, lage: -0.3);
  }
  b.addiere(hof);
  b.addiere(Raum.saal().hall(hof), 0.3);
  return _fertig(b, -28);
}

/// Der Hurrikan ist da: Der Wind singt in allen Ritzen, Regen kommt waagerecht,
/// ein Laden schlägt, und das Schild draußen hält sich fest.
Bus atmoHurrikan() {
  final n = _n(44), z = KlangZufall(1447);
  final boe = RingKurve(z, n, 13), lang = RingKurve(z, n, 5);
  double zug(int i) => klemme(0.35 + 0.5 * boe.bei(i) + 0.4 * lang.bei(i) - 0.15, 0, 1.2);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(36)], gleich: 0.4, huelle: (i) => 0.8 * zug(i));
  b.addiere(_bett(n, z, [() => Filter.band(900, q: 0.5)], gleich: 0.25, huelle: (i) => 0.34 * math.pow(zug(i), 2)));
  // Heulen: Die Tonhöhe steigt mit der Böe.
  for (final (f0, lage, spaet) in const [(330.0, -0.5, 0), (470.0, 0.45, 5000), (705.0, 0.1, 11000)]) {
    final p = Float64List(n), f = Filter.band(f0, q: 11), rosa = RosaRauschen(z);
    for (var i = 0; i < n; i++) {
      final g = zug((i - spaet + n) % n);
      if (i & 127 == 0) f.stimme(Filter.band(f0 * (0.8 + 0.45 * g), q: 11));
      p[i] = f.schritt(rosa.schritt()) * math.pow(g, 2.4);
    }
    // Der Filter braucht einen Augenblick, bis er schwingt: Anfang und Ende überblenden.
    final naht = _n(0.4);
    for (var i = 0; i < naht; i++) {
      p[i] *= weich(i / naht);
      p[n - 1 - i] *= weich(i / naht);
    }
    b.mische(Probe.mono(p), 0, g: 1.1, lage: lage);
  }
  final regen = Bus(n);
  _tropfen(regen, z, jeSekunde: 420, fMin: 900, fMax: 4200, staerke: 0.22, t60: 0.014, haerte: 2.4);
  regen.addiere(_bett(n, z, [() => Filter.hoch(1500), () => Filter.tief(7000)], gleich: 0.15, rosa: false, huelle: (i) => 0.16));
  for (var i = 0; i < n; i++) {
    final h = math.pow(zug((i - 9000 + n) % n), 2.2);
    regen.l[i] *= h;
    regen.r[i] *= h;
  }
  b.addiere(regen, 0.9);
  final haus = Bus(n);
  for (final (ab, zahl) in const [(6.1, 3), (15.8, 2), (24.9, 4), (37.3, 3)]) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      haus.mische(_schlag(0.5, [(96, 0.9, 0.16), (188, 0.6, 0.12), (430, 0.35, 0.07), (1150, 0.15, 0.04)]), _n(t), g: 0.26 * (0.6 + 0.4 * z.naechste()), lage: -0.55);
      t += 0.34 + 0.5 * z.naechste();
    }
  }
  for (final (ab, d) in const [(3.0, 1.1), (12.2, 0.8), (20.4, 1.3), (31.6, 1.0), (40.2, 0.9)]) {
    haus.mische(_knarren(z, d, 610), _n(ab), g: 0.12, lage: 0.6);
  }
  b.addiere(haus);
  b.addiere(Raum.zimmer().hall(haus), 0.5);
  return _fertig(b, -26);
}

/// Sonntagvormittag im Kleingarten: Spatzen in der Hecke, ein Rasensprenger
/// zählt mit, eine Biene arbeitet auch sonntags. Weit weg läutet es.
Bus atmoSonntag() {
  final n = _n(44), z = KlangZufall(1451);
  final hauch = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.tief(1100), () => Filter.hoch(150)], gleich: 0.25, huelle: (i) => 0.09 * (0.3 + 0.9 * hauch.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(3800, q: 0.6)], gleich: 0.1, huelle: (i) => 0.05 * math.pow(hauch.bei((i + 9000) % n), 2)));
  // Spatzen: kurze, freche Silben, mal einer, mal alle.
  final voegel = Bus(n);
  for (final (ab, dauer, lage) in const [(0.8, 5.5, -0.7), (8.4, 3.2, 0.6), (13.9, 6.5, -0.6), (24.6, 4.0, 0.65), (31.8, 7.0, -0.7)]) {
    for (final t in _zeiten(z, ab, ab + dauer, 0.21, streuung: 0.75)) {
      final f = 3300 + 1500 * z.naechste();
      voegel.mische(_pfiff(0.045 + 0.05 * z.naechste(), f * 1.18, f * (0.8 + 0.3 * z.naechste()), a: 0.4 + 0.6 * z.naechste()), _n(t), g: 0.045, lage: lage + 0.2 * z.rauschen());
    }
  }
  // Ein Buchfink mit immer derselben Strophe, mit Schnörkel am Ende.
  for (final ab in const [6.2, 18.0, 29.5, 40.6]) {
    var t = ab;
    for (var k = 0; k < 11; k++) {
      final f = 4300 - 135.0 * k;
      voegel.mische(_pfiff(0.07, f * 1.1, f * 0.92, a: 0.5 + 0.04 * k), _n(t), g: 0.04, lage: 0.25);
      t += 0.135 - 0.005 * k;
    }
    voegel.mische(_pfiff(0.22, 2500, 4600, a: 1), _n(t + 0.02), g: 0.045, lage: 0.25);
    voegel.mische(_pfiff(0.12, 3900, 2700, a: 0.8), _n(t + 0.24), g: 0.045, lage: 0.25);
  }
  b.addiere(voegel);
  // Rasensprenger: tsk, tsk, tsk, und schnarrend zurück.
  final garten = Bus(n);
  for (var runde = 0; runde < 4; runde++) {
    final ab = runde * 11.0;
    for (var k = 0; k < 21; k++) {
      final x = k / 20;
      garten.mische(_wisch(z, 0.2, Filter.band(3600, q: 0.8), ein: 0.004, tau: 0.045), _n(ab + 0.4 * k + 0.2), g: 0.07 * (0.6 + 0.4 * math.sin(math.pi * x)), lage: -0.1 + 0.7 * x);
    }
    for (var k = 0; k < 24; k++) {
      final x = k / 23;
      garten.mische(_wisch(z, 0.07, Filter.band(3000, q: 1), ein: 0.002, tau: 0.015), _n(ab + 8.7 + 0.075 * k), g: 0.05, lage: 0.6 - 0.7 * x);
    }
  }
  b.addiere(garten);
  // Die Biene zieht von Blüte zu Blüte.
  for (final (ab, dauer, von, bis) in const [(4.5, 3.4, -0.8, 0.1), (21.0, 2.6, 0.7, -0.2), (35.0, 3.8, -0.3, 0.8)]) {
    final p = Probe.neu(dauer), s = Schwinger(), w = Wanderer(z, 5), tief = Filter.tief(1500);
    for (var i = 0; i < p.l.length; i++) {
      final u = i / p.l.length, sitzt = u > 0.45 && u < 0.6, lage = von + (bis - von) * u;
      final y = tief.schritt(s.saege(sitzt ? 262 : 226 * (1 + 0.05 * w.schritt()))) * math.pow(math.sin(math.pi * u), 1.5) * (sitzt ? 0.25 : 1);
      p.l[i] = y * math.sqrt(0.5 - 0.48 * lage);
      p.r[i] = y * math.sqrt(0.5 + 0.48 * lage);
    }
    b.mische(p, _n(ab), g: 0.028);
  }
  // Glocken im Dorf, zwei, die sich nie ganz einig sind.
  final dorf = Bus(n);
  for (final (f, takt, ab) in const [(196.0, 1.46, 9.0), (247.0, 1.29, 9.6)]) {
    for (var k = 0; k < 11; k++) {
      final h = math.sin(math.pi * (k + 1) / 12);
      dorf.mische(_schlag(3.2, [(f, 0.4, 2.8), (f * 2, 0.5, 2.2), (f * 2.4, 0.4, 1.8), (f * 3, 0.25, 1.3), (f * 4.02, 0.2, 0.9)]), _n(ab + takt * k), g: 0.045 * h, lage: 0.55);
    }
  }
  dorf.filtere([() => Filter.tief(1300)]);
  b.addiere(dorf, 0.4);
  b.addiere(Raum.saal().hall(dorf..addiere(voegel, 0.25)), 0.5);
  return _fertig(b, -29);
}
