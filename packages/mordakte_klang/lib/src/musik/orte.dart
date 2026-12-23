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
/// jemand, dem das alles recht ist. [dunkel] ist derselbe Zug ohne Strom: Die
/// Rohre sind kalt, und niemand schläft.
Bus atmoSchneezug({bool dunkel = false}) {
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
    if (dunkel) break;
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
  for (var t = 1.4; t < 38 && !dunkel; t += 4.6 + 0.3 * z.naechste()) {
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
  return _fertig(b, dunkel ? -34 : -30);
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

/// Mitten im Sandsturm: Der Wind hat keine Richtung mehr. Sand schleift am
/// Zelt, die Bahnen schlagen, am Tor schreien die Dosen, und das Laternenseil
/// brummt wie eine Saite.
Bus atmoSandsturm() {
  final n = _n(44), z = KlangZufall(1459);
  final boe = RingKurve(z, n, 15), lang = RingKurve(z, n, 5);
  double zug(int i) => klemme(0.45 + 0.45 * boe.bei(i) + 0.35 * lang.bei(i) - 0.15, 0, 1.2);
  final b = _bett(n, z, [() => Filter.tief(360), () => Filter.hoch(34)], gleich: 0.4, huelle: (i) => 0.8 * zug(i));
  b.addiere(_bett(n, z, [() => Filter.band(760, q: 0.5)], gleich: 0.25, huelle: (i) => 0.36 * math.pow(zug(i), 2)));
  // Trockener Sturm: Statt Regen zischt Sand, in Schleiern, die am Ohr vorbeiziehen.
  for (final (hz, spaet, laut) in const [(4200.0, 0, 0.20), (6300.0, 14000, 0.14)]) {
    b.addiere(_bett(n, z, [() => Filter.band(hz, q: 0.55)], gleich: 0.05, rosa: false, huelle: (i) => laut * math.pow(zug((i - spaet + n) % n), 2.6)));
  }
  final koerner = Bus(n);
  _tropfen(koerner, z, jeSekunde: 340, fMin: 2300, fMax: 6400, staerke: 0.17, t60: 0.007, haerte: 2.8);
  for (var i = 0; i < n; i++) {
    final h = math.pow(zug((i - 7000 + n) % n), 2.2);
    koerner.l[i] *= h;
    koerner.r[i] *= h;
  }
  b.addiere(koerner);
  for (final (f0, lage, spaet) in const [(290.0, -0.55, 0), (415.0, 0.5, 6000), (618.0, 0.05, 13000)]) {
    final p = Float64List(n), f = Filter.band(f0, q: 9), rosa = RosaRauschen(z);
    for (var i = 0; i < n; i++) {
      final g = zug((i - spaet + n) % n);
      if (i & 127 == 0) f.stimme(Filter.band(f0 * (0.78 + 0.5 * g), q: 9));
      p[i] = f.schritt(rosa.schritt()) * math.pow(g, 2.4);
    }
    final naht = _n(0.4);
    for (var i = 0; i < naht; i++) {
      p[i] *= weich(i / naht);
      p[n - 1 - i] *= weich(i / naht);
    }
    b.mische(Probe.mono(p), 0, g: 0.95, lage: lage);
  }
  final lager = Bus(n);
  // Zeltbahnen: Sie schlagen in Schüben, die nächste ganz nah.
  for (final (abstand, lage, nah) in const [(1.7, -0.45, 1.0), (2.6, 0.6, 0.6)]) {
    for (var t = 0.4 + abstand * z.naechste(); t < 42.5; t += abstand * (0.6 + 0.8 * z.naechste())) {
      final g = zug(_n(t)), schlaege = 2 + z.naechste() * 5 * g, hz = 8 + 5 * z.naechste();
      for (var k = 0; k < schlaege; k++) {
        final ab = _n(t + k / hz + 0.012 * z.naechste());
        lager.mische(_wisch(z, 0.12, Filter.band(170 + 130 * z.naechste(), q: 0.7), ein: 0.003, tau: 0.026), ab, g: 0.62 * nah * g * math.pow(0.86, k), lage: lage);
        lager.mische(_wisch(z, 0.05, Filter.band(1300, q: 0.6), ein: 0.001, tau: 0.008), ab, g: 0.17 * nah * g * math.pow(0.86, k), lage: lage);
      }
    }
  }
  // Die Dosen am Tor: ein ganzer Draht voll, wenn die Böe ihn packt.
  for (final (ab, dauer) in const [(4.2, 2.2), (13.7, 3.1), (21.5, 1.6), (29.8, 2.8), (38.4, 2.0)]) {
    for (var k = 0; k < dauer * 22; k++) {
      final x = z.naechste(), f = 560 + 520 * z.naechste();
      lager.mische(_schlag(0.18, [(f, 0.5, 0.08), (f * 2.32, 0.45, 0.06), (f * 3.9, 0.3, 0.04)]), _n(ab + dauer * x), g: 0.05 * math.sin(math.pi * x) * (0.3 + 0.7 * z.naechste()), lage: 0.75 - 0.3 * z.naechste());
    }
  }
  b.addiere(lager);
  // Das Seil: ein tiefer Ton, den der Wind anstreicht. Daran klappern Laternen.
  final saite = Float64List(n), koerper = Filter.tief(520, q: 0.8);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, g = zug((i - 3000 + n) % n);
    // Ganze Schwingungen je Runde: 58 und 87 Hertz schließen nahtlos an.
    final x = math.sin(zweiPi * 58 * s) + 0.7 * math.sin(zweiPi * 116 * s + 0.4) + 0.5 * math.sin(zweiPi * 174 * s) + 0.32 * math.sin(zweiPi * 232 * s + 1) + 0.2 * math.sin(zweiPi * 348 * s);
    saite[i] = koerper.schritt(x) * math.pow(g, 1.8) * 0.045;
  }
  b.mische(Probe.mono(saite), 0, lage: 0.15);
  for (final t in _zeiten(z, 0.8, 42.8, 2.4)) {
    b.mische(_schlag(0.35, const [(1980, 0.4, 0.12), (3240, 0.3, 0.09), (820, 0.3, 0.07)]), _n(t), g: 0.035 * zug(_n(t)), lage: -0.2 + 0.7 * z.naechste());
  }
  return _fertig(b, -26);
}

/// Besuchszimmer in Kairo: Ein Deckenventilator hinkt, vor dem Gitterfenster
/// ruft ein Händler, Hufe ziehen einen Karren vorbei, eine Straßenbahn läutet,
/// und auf dem Sims sitzen Tauben. Innen ist es kühl und still.
Bus atmoKairo() {
  final n = _n(44), z = KlangZufall(1471);
  final leben = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(240), () => Filter.hoch(50)], gleich: 0.4, huelle: (i) => 0.2);
  final gasse = _bett(n, z, [() => Filter.band(620, q: 0.5), () => Filter.tief(1500)], gleich: 0.25, huelle: (i) => 0.15 * (0.4 + 0.8 * leben.bei(i)));
  // Leute in der Gasse, keiner davon meint uns.
  for (final (ab, dauer, f0, lage, g) in const [(0.6, 7.5, 118.0, -0.5, 0.10), (6.8, 6.0, 205.0, 0.4, 0.06), (15.0, 9.0, 131.0, 0.2, 0.09), (22.0, 7.0, 226.0, -0.4, 0.05), (30.5, 8.0, 109.0, 0.5, 0.10), (36.0, 5.5, 190.0, -0.1, 0.06)]) {
    gasse.mische(_murmeln(z, dauer, f0), _n(ab), g: g, lage: lage);
  }
  // Der Händler: zwei Töne, der zweite so lang, wie der Atem reicht.
  for (final (ab, um, lage) in const [(4.0, 1.0, -0.3), (18.6, 1.03, 0.1), (33.4, 0.98, 0.45)]) {
    var t = ab;
    final s = Schwinger(z.naechste()), f1 = Filter.band(640, q: 4), f2 = Filter.band(1180, q: 5);
    for (final (midi, dauer) in const [(58, 0.28), (62, 0.24), (63, 0.95), (62, 0.3), (58, 0.7)]) {
      final p = Float64List(_n(dauer)), f = frequenz(midi) * um;
      for (var i = 0; i < p.length; i++) {
        final u = i / musikRate, x = s.saege(f * (1 - 0.05 * math.exp(-u / 0.04) + 0.01 * math.sin(zweiPi * 5.6 * u) * weich(u / 0.3)));
        p[i] = (f1.schritt(x) + 0.7 * f2.schritt(x)) * weich(u / 0.03) * weich((dauer - u) / 0.09);
      }
      gasse.mische(Probe.mono(p), _n(t), g: 0.17, lage: lage);
      t += dauer;
    }
  }
  // Ein Esel vor einem Karren: vier Hufe, zwei Räder, ein loses Brett.
  for (var k = 0; k < 34; k++) {
    final x = k / 33, nah = math.pow(math.sin(math.pi * x), 1.3).toDouble(), t = 9.2 + 0.27 * k + (k.isOdd ? 0.05 : 0) + 0.015 * z.naechste(), lage = 0.85 - 1.7 * x;
    gasse.mische(_schlag(0.12, [(k.isEven ? 720 : 860, 0.6, 0.03), (1650, 0.4, 0.02), (240, 0.4, 0.04)]), _n(t), g: 0.17 * nah, lage: lage);
    if (k % 3 == 1) gasse.mische(_schlag(0.2, const [(180, 0.6, 0.07), (410, 0.4, 0.05), (980, 0.2, 0.03)]), _n(t + 0.1), g: 0.10 * nah, lage: lage);
  }
  // Die Straßenbahn, zwei Ecken weiter.
  for (final ab in const [25.6, 26.15, 27.1]) {
    gasse.mische(_schlag(1.4, const [(1180, 0.6, 1.0), (2790, 0.4, 0.6), (4900, 0.15, 0.3)]), _n(ab), g: 0.055, lage: 0.6);
  }
  // Was durchs Fenster kommt, kommt durch dicke Mauern.
  gasse.filtere([() => Filter.tief(1900)]);
  b.addiere(gasse, 0.75);
  final innen = Bus(n);
  // Der Ventilator: ein Flügel hängt tiefer als die anderen. 33 Runden je Schleife.
  for (var k = 0; k < 132; k++) {
    final t = k * 44 / 132, schwer = k % 4 == 0;
    innen.mische(_wisch(z, 0.32, Filter.band(schwer ? 300 : 380, q: 0.7), ein: 0.13, tau: 0.06), _n(t), g: schwer ? 0.10 : 0.06, lage: 0.1);
    if (schwer) innen.mische(_schlag(0.06, const [(1420, 0.4, 0.018), (520, 0.4, 0.025)]), _n(t + 0.16), g: 0.030, lage: 0.1);
  }
  // Tauben auf dem Sims.
  for (final (ab, mal) in const [(2.3, 3), (13.2, 2), (21.0, 4), (39.6, 2)]) {
    for (var k = 0; k < mal; k++) {
      for (final (dt, dauer, f) in const [(0.0, 0.16, 470.0), (0.2, 0.42, 520.0), (0.66, 0.24, 455.0)]) {
        innen.mische(_pfiff(dauer, f * 0.94, f, triller: 24, hub: 0.03), _n(ab + 1.05 * k + dt), g: 0.05, lage: -0.65);
      }
    }
  }
  // Der Wärter blättert um und räuspert sich mit dem Stuhl.
  for (final ab in const [7.7, 19.9, 31.0, 41.2]) {
    innen.mische(_wisch(z, 0.4, Filter.band(3600, q: 0.6), ein: 0.10, tau: 0.07), _n(ab), g: 0.05, lage: 0.7);
  }
  innen.mische(_knarren(z, 0.7, 340), _n(16.4), g: 0.10, lage: 0.7);
  for (var k = 0; k < 6; k++) {
    innen.mische(_schlag(0.3, [(3200 + 3000 * z.naechste(), 0.4, 0.12), (5100 + 2000 * z.naechste(), 0.2, 0.08)]), _n(35.6 + 0.07 * k + 0.05 * z.naechste()), g: 0.022, lage: 0.7);
  }
  b.addiere(innen, 0.7);
  b.addiere(Raum.saal().hall(innen..addiere(gasse, 0.25))..filtere([() => Filter.tief(3400)]), 0.5);
  return _fertig(b, -29);
}

/// Sommerfest in der Kleingartenanlage: Leute an langen Tischen, Grillen in
/// der Hecke, ein Akkordeon zwei Parzellen weiter. Auf dem Rost zischt es,
/// Flaschen stoßen an, und ein Kronkorken springt.
Bus atmoGartenfest() {
  final n = _n(44), z = KlangZufall(1483);
  final laune = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(1000), () => Filter.hoch(140)], gleich: 0.25, huelle: (i) => 0.06);
  final leute = Bus(n);
  // Zwölf Stimmen, mal hier, mal da; wer weiter weg sitzt, klingt dumpfer.
  for (var k = 0; k < 17; k++) {
    final ab = 40 * z.naechste(), dauer = 2.4 + 4.5 * z.naechste(), frau = k.isOdd;
    if (ab + dauer > 43.5) continue;
    leute.mische(_murmeln(z, dauer, (frau ? 195 : 112) * (0.92 + 0.2 * z.naechste())), _n(ab), g: (0.05 + 0.06 * z.naechste()) * (0.6 + 0.5 * laune.bei(_n(ab))), lage: -0.8 + 1.6 * z.naechste());
  }
  // Gelächter: drei, vier Stimmen, jede mit ihrem eigenen Hahaha.
  for (final (ab, zahl, lage) in const [(10.4, 4, -0.45), (24.8, 3, 0.5), (36.2, 5, 0.1)]) {
    for (var wer = 0; wer < zahl; wer++) {
      final f0 = (wer.isOdd ? 270.0 : 160.0) * (0.9 + 0.25 * z.naechste()), silben = 4 + (z.naechste() * 5).floor(), schritt = 0.17 + 0.03 * z.naechste();
      final s = Schwinger(z.naechste()), f1 = Filter.band(760, q: 4), f2 = Filter.band(1350, q: 5), t0 = ab + 0.7 * z.naechste();
      for (var k = 0; k < silben; k++) {
        final p = Float64List(_n(0.12)), f = f0 * (1.12 - 0.035 * k);
        for (var i = 0; i < p.length; i++) {
          final u = i / p.length, x = s.saege(f * (1 - 0.12 * u)) + 0.5 * z.rauschen();
          p[i] = (f1.schritt(x) + 0.6 * f2.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 1.5);
        }
        leute.mische(Probe.mono(p), _n(t0 + k * schritt), g: 0.13 * math.pow(0.9, k), lage: lage + 0.3 * z.rauschen());
      }
    }
  }
  leute.filtere([() => Filter.tief(2600)]);
  b.addiere(leute, 0.8);
  // Grillen in der Hecke.
  for (final (f, takt, lage, g) in const [(4350.0, 0.66, -0.75, 0.016), (4680.0, 0.80, 0.7, 0.012), (4120.0, 0.59, 0.3, 0.007)]) {
    final mal = (44 / takt).round(), mut = RingKurve(z, n, 10);
    for (var k = 0; k < mal; k++) {
      final ab = k * n ~/ mal, m = mut.bei(ab);
      if (m < 0.25) continue;
      final p = Float64List(_n(0.15));
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, h = math.sin(math.pi * klemme((s % 0.05) / 0.034, 0, 1));
        p[i] = h * h * math.sin(zweiPi * f * s);
      }
      b.mische(Probe.mono(p), ab, g: g * (m - 0.15), lage: lage);
    }
  }
  final tisch = Bus(n);
  // Der Rost: Fett tropft in die Glut.
  for (final (ab, dauer) in const [(3.1, 1.6), (12.9, 2.2), (19.7, 1.2), (28.4, 2.6), (39.0, 1.5)]) {
    tisch.mische(_wisch(z, dauer, Filter.band(4700, q: 0.5), ein: 0.04, tau: dauer * 0.3), _n(ab), g: 0.07, lage: 0.6);
    for (var k = 0; k < 14; k++) {
      tisch.mische(_schlag(0.03, [(2200 + 3000 * z.naechste(), 0.5, 0.006)]), _n(ab + dauer * 0.7 * z.naechste()), g: 0.05 * z.naechste(), lage: 0.6);
    }
  }
  // Anstoßen, Geschirr, ein Kronkorken.
  for (final (ab, zahl) in const [(6.6, 5), (17.2, 3), (33.5, 6)]) {
    for (var k = 0; k < zahl; k++) {
      final f = 1650 + 900 * z.naechste();
      tisch.mische(_schlag(0.6, [(f, 0.5, 0.28), (f * 2.63, 0.3, 0.16), (f * 4.4, 0.12, 0.08)]), _n(ab + 0.55 * z.naechste()), g: 0.035 * (0.5 + 0.5 * z.naechste()), lage: -0.4 + 0.5 * z.naechste());
    }
  }
  for (final t in _zeiten(z, 1, 43, 2.9)) {
    final f = 2100 + 1500 * z.naechste();
    tisch.mische(_schlag(0.2, [(f, 0.4, 0.05), (f * 1.7, 0.3, 0.03), (640, 0.2, 0.03)]), _n(t), g: 0.035 * (0.4 + 0.6 * z.naechste()), lage: -0.7 + 1.2 * z.naechste());
  }
  for (final ab in const [15.3, 30.9]) {
    tisch.mische(_wisch(z, 0.18, Filter.band(2600, q: 0.7), ein: 0.002, tau: 0.03), _n(ab), g: 0.20, lage: 0.25);
    for (final (dt, a) in const [(0.42, 1.0), (0.58, 0.5), (0.66, 0.3)]) {
      tisch.mische(_schlag(0.12, const [(3900, 0.5, 0.04), (6100, 0.3, 0.03)]), _n(ab + dt), g: 0.03 * a, lage: 0.35);
    }
  }
  b.addiere(tisch);
  // Zwei Parzellen weiter spielt einer Akkordeon, immer denselben Walzer.
  final fern = Bus(n);
  const s = 0.42;
  const weise = [(0, 2, 69), (2, 1, 71), (3, 2, 72), (5, 1, 71), (6, 2, 69), (8, 1, 65), (9, 3, 67), (12, 2, 65), (14, 1, 67), (15, 2, 69), (17, 1, 65), (18, 2, 64), (20, 1, 62), (21, 3, 60)];
  for (final ab in const [2.0, 21.6]) {
    for (final (schlag, dauer, midi) in weise) {
      fern.mische(akkordeon(frequenz(midi), dauer * s * 0.94, 0.6, z), _n(ab + schlag * s), g: 0.10, lage: -0.6);
    }
    for (var takt = 0; takt < 8; takt++) {
      final griff = const [[53, 57, 60], [53, 57, 60], [53, 57, 60], [48, 52, 58], [53, 57, 60], [53, 57, 60], [48, 52, 58], [53, 57, 60]][takt];
      for (final schlag in const [1, 2]) {
        for (final m in griff) {
          fern.mische(akkordeon(frequenz(m), s * 0.4, 0.4, z), _n(ab + (3 * takt + schlag) * s), g: 0.04, lage: -0.6);
        }
      }
    }
  }
  fern.filtere([() => Filter.tief(1300), () => Filter.hoch(180)]);
  b.addiere(fern, 0.5);
  b.addiere(Raum.saal().hall(fern..addiere(leute, 0.3)), 0.5);
  return _fertig(b, -28);
}

/// Grillen im nassen Gras: jede in ihrer Tonhöhe, ihrem Takt und ihrer Laune.
void _grillen(Bus b, KlangZufall z, double dauer, List<(double, double, double, double)> tiere) {
  for (final (f, takt, lage, g) in tiere) {
    final mal = (dauer / takt).round(), mut = RingKurve(z, b.n, 7);
    for (var k = 0; k < mal; k++) {
      final ab = k * b.n ~/ mal, m = mut.bei(ab);
      if (m < 0.25) continue;
      final p = Float64List(_n(0.15));
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, h = math.sin(math.pi * klemme((s % 0.05) / 0.034, 0, 1));
        p[i] = h * h * math.sin(zweiPi * f * s);
      }
      b.mische(Probe.mono(p), ab, g: g * m, lage: lage);
    }
  }
}

/// Tropfen, die nach dem Regen von den Blättern fallen, in Pfützen und auf Holz.
void _nachtropfen(Bus b, KlangZufall z, double dauer, double abstand, double g) {
  for (final t in _zeiten(z, 0.2, dauer - 0.4, abstand, streuung: 0.8)) {
    b.mische(_pfuetze(z), _n(t), g: g * (0.35 + 0.65 * z.naechste()), lage: 0.8 * z.rauschen());
  }
}

/// Kleingarten nach dem Gewitter: Es tropft aus den Bäumen, die Grillen fangen
/// vorsichtig wieder an, und hinter der Hecke läuft eine Pumpe, von der
/// niemand etwas weiß. Einmal fährt oben ein Zug vorbei.
Bus atmoGartennacht() {
  const dauer = 43.0;
  final n = _n(dauer), z = KlangZufall(1481), hauch = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(700), () => Filter.hoch(120)], gleich: 0.25, huelle: (i) => 0.10 * (0.35 + 0.8 * hauch.bei(i)));
  final nass = Bus(n);
  _nachtropfen(nass, z, dauer, 0.62, 0.10);
  b.addiere(nass);
  b.addiere(Raum.saal().hall(nass), 0.25);
  _grillen(b, z, dauer, const [(4280.0, 0.66, -0.75, 0.022), (4650.0, 0.81, 0.6, 0.017), (4020.0, 0.94, 0.15, 0.010)]);
  // Die Pumpe: Rindenmulch brummt nicht. Dieser schon.
  final pumpe = Float64List(n), kasten = Filter.band(196, q: 2), an = RingKurve(z, n, 4);
  final f = (49 * dauer).round() / dauer;
  for (var i = 0; i < n; i++) {
    final w = zweiPi * f * i / musikRate;
    pumpe[i] = (0.6 + 0.4 * an.bei(i)) * (0.5 * math.sin(2 * w) + 0.3 * math.sin(4 * w) + 0.15 * math.sin(6 * w) + 0.5 * kasten.schritt(z.rauschen()));
  }
  b.mische(Probe.mono(pumpe), 0, g: 0.010, lage: 0.5);
  // Ein Güterzug auf dem Damm, weit hinter der Unterführung.
  final zug = Probe.neu(13.0), tief = Filter.tief(240), r = RosaRauschen(z);
  for (var i = 0; i < zug.l.length; i++) {
    final s = i / musikRate, u = s / 13.0, stoss = 0.6 + 0.4 * math.pow(math.sin(math.pi * ((s / 0.74) % 1)), 6);
    final x = tief.schritt(r.schritt()) * math.pow(math.sin(math.pi * u), 1.6) * stoss, lage = -0.7 + 1.3 * u;
    zug.l[i] = x * math.sqrt(0.5 - 0.48 * lage);
    zug.r[i] = x * math.sqrt(0.5 + 0.48 * lage);
  }
  b.mische(zug, _n(24.5), g: 0.13);
  // Etwas mit kleinen Händen untersucht einen Teller.
  for (final (t, a) in const [(17.2, 1.0), (17.42, 0.5), (18.3, 0.7), (18.36, 0.4)]) {
    b.mische(_schlag(0.2, const [(1420, 1, 0.09), (2830, 0.7, 0.07)]), _n(t), g: 0.020 * a, lage: -0.45);
  }
  return _fertig(b, -29);
}

/// Fünf Uhr früh nach dem Gewitter: eine Amsel auf dem Vereinsheim, eine zweite
/// hinter dem Damm. Noch zirpt eine Grille, und es tropft kaum mehr.
Bus atmoGartenfrueh() {
  const dauer = 45.0;
  final n = _n(dauer), z = KlangZufall(1487), hauch = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(900), () => Filter.hoch(150)], gleich: 0.25, huelle: (i) => 0.08 * (0.35 + 0.8 * hauch.bei(i)));
  _nachtropfen(b, z, dauer, 1.7, 0.06);
  _grillen(b, z, dauer, const [(4280.0, 0.78, -0.75, 0.010)]);
  // Amseln flöten tief und rund, ziehen die Töne und kratzen am Ende.
  final voegel = Bus(n);
  void amsel(double ab, double g, double lage, double hoehe) {
    var t = ab;
    final toene = 3 + (3 * z.naechste()).floor();
    for (var k = 0; k < toene; k++) {
      final f = hoehe * const [1.0, 1.125, 1.25, 1.5, 0.84][(5 * z.naechste()).floor()], lang = 0.16 + 0.2 * z.naechste();
      voegel.mische(_pfiff(lang, f * (0.94 + 0.1 * z.naechste()), f * (0.95 + 0.12 * z.naechste()), triller: 7, hub: 0.012, a: 0.7 + 0.3 * z.naechste()), _n(t), g: g, lage: lage);
      t += lang + 0.02 + 0.05 * z.naechste();
    }
    for (var k = 0; k < 5; k++) {
      final f = hoehe * (2.1 + 0.9 * z.naechste());
      voegel.mische(_pfiff(0.03 + 0.02 * z.naechste(), f * 1.15, f * 0.85, a: 0.4), _n(t), g: g, lage: lage);
      t += 0.045;
    }
  }

  for (final ab in const [1.2, 6.9, 12.1, 18.8, 23.9, 30.2, 35.1, 40.8]) {
    amsel(ab + 0.6 * z.naechste(), 0.060, -0.35, 1950);
  }
  for (final ab in const [4.0, 9.6, 15.6, 21.4, 27.3, 33.0, 38.3]) {
    amsel(ab + 0.6 * z.naechste(), 0.022, 0.7, 2150);
  }
  b.addiere(voegel);
  b.addiere(Raum.saal().hall(voegel), 0.30);
  return _fertig(b, -29);
}

/// Paris im Schnee, eine schmale Straße zwischen einem Gefängnis und einem
/// Café. Der Schnee schluckt alles, was weiter weg ist als eine Laterne: Es
/// bleiben eine Schaufel, Schritte, ein Zeitungsjunge und die Straßenbahn.
/// [abend] ist dieselbe Straße um sechs. Es schneit nicht mehr, und niemand
/// geht irgendwohin.
Bus atmoParis({bool abend = false}) {
  final n = _n(44), z = KlangZufall(abend ? 1481 : 1479);
  final leben = RingKurve(z, n, 8), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(45)], gleich: 0.45, huelle: (i) => (abend ? 0.16 : 0.24) * (0.6 + 0.5 * leben.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(520, q: 0.6), () => Filter.tief(1300)], gleich: 0.25, huelle: (i) => (abend ? 0.05 : 0.09) * (0.3 + wind.bei(i))));
  final strasse = Bus(n), fern = Bus(n);
  void schritte(double ab, int zahl, double takt, double von, double bis, double g) {
    for (var k = 0; k < zahl; k++) {
      final x = k / (zahl - 1), t = ab + takt * k + 0.02 * z.naechste();
      // Schnee gibt erst nach und knirscht dann.
      strasse.mische(_wisch(z, 0.26, Filter.band(k.isEven ? 1500 : 1700, q: 0.7), ein: 0.045, tau: 0.05), _n(t), g: g * math.sin(math.pi * (0.12 + 0.76 * x)), lage: von + (bis - von) * x);
      strasse.mische(_schlag(0.12, const [(88, 0.6, 0.05), (160, 0.3, 0.04)]), _n(t + 0.03), g: 0.5 * g, lage: von + (bis - von) * x);
    }
  }

  if (abend) {
    // Die Laternen brennen mit Gas und haben etwas zu erzählen.
    final gas = _bett(n, z, [() => Filter.band(2900, q: 1.1)], gleich: 0.1, rosa: false, huelle: (i) => 0.035 + 0.01 * wind.bei(i));
    b.addiere(gas);
    schritte(6.5, 9, 0.62, 0.5, 0.2, 0.09);
    schritte(27.8, 7, 0.7, -0.6, -0.35, 0.07);
    // Schnee rutscht von einem Sims.
    for (final (ab, lage) in const [(15.2, -0.5), (36.4, 0.6)]) {
      strasse.mische(_wisch(z, 1.1, Filter.band(620, q: 0.5), ein: 0.25, tau: 0.3), _n(ab), g: 0.12, lage: lage);
      strasse.mische(_schlag(0.3, const [(62, 1, 0.12), (130, 0.4, 0.07)]), _n(ab + 0.55), g: 0.12, lage: lage);
    }
    // Eine Kirche schlägt, zwei Viertel weiter.
    for (final ab in const [10.0, 12.6, 15.2, 17.8]) {
      fern.mische(_schlag(4.5, const [(196, 0.7, 4.0), (392, 0.35, 2.6), (466, 0.3, 2.2), (588, 0.2, 1.6)]), _n(ab), g: 0.10, lage: 0.35);
    }
  } else {
    // Jemand schaufelt sein Stück Gehweg frei: hinein, heben, weg damit.
    for (final (ab, zahl) in const [(3.2, 5), (24.6, 4)]) {
      for (var k = 0; k < zahl; k++) {
        final t = ab + 2.15 * k + 0.2 * z.naechste();
        strasse.mische(_wisch(z, 0.5, Filter.band(1900, q: 0.6), ein: 0.16, tau: 0.08), _n(t), g: 0.15, lage: -0.55);
        strasse.mische(_schlag(0.25, const [(640, 0.4, 0.06), (1710, 0.4, 0.09), (3240, 0.2, 0.06)]), _n(t + 0.05), g: 0.045, lage: -0.55);
        strasse.mische(_wisch(z, 0.45, Filter.band(700, q: 0.6), ein: 0.05, tau: 0.09), _n(t + 0.95), g: 0.09, lage: -0.7);
      }
    }
    schritte(1.0, 15, 0.52, -0.7, 0.7, 0.13);
    schritte(17.5, 13, 0.41, 0.8, -0.3, 0.10);
    schritte(33.2, 16, 0.58, 0.2, -0.8, 0.12);
    // Der Zeitungsjunge ruft drei Silben, und die letzte geht nach oben.
    for (final (ab, um) in const [(12.4, 1.0), (14.3, 1.0), (30.8, 1.04), (39.0, 0.98)]) {
      var t = ab;
      final s = Schwinger(z.naechste()), f1 = Filter.band(760, q: 4), f2 = Filter.band(1650, q: 5);
      for (final (midi, dauer) in const [(62, 0.17), (62, 0.2), (67, 0.62)]) {
        final p = Float64List(_n(dauer)), f = frequenz(midi) * um;
        for (var i = 0; i < p.length; i++) {
          final u = i / musikRate, x = s.saege(f * (1 + 0.03 * weich(u / 0.3)));
          p[i] = (f1.schritt(x) + 0.6 * f2.schritt(x)) * weich(u / 0.025) * weich((dauer - u) / 0.12);
        }
        fern.mische(Probe.mono(p), _n(t), g: 0.12, lage: 0.6);
        t += dauer + 0.02;
      }
    }
    // Ein Auto kriecht vorbei und hupt, weil es das immer tut.
    for (final (ab, f) in const [(9.4, 392.0), (9.75, 392.0), (28.2, 330.0)]) {
      final p = Float64List(_n(0.24)), s = Schwinger(0), rohr = Filter.band(f * 2, q: 1.5);
      for (var i = 0; i < p.length; i++) {
        final u = i / musikRate;
        p[i] = rohr.schritt(s.saege(f * (1 - 0.06 * weich((u - 0.12) / 0.1)))) * weich(u / 0.02) * weich((0.24 - u) / 0.06);
      }
      fern.mische(Probe.mono(p), _n(ab), g: 0.16, lage: -0.3);
    }
  }
  // Die Straßenbahn auf dem Boulevard.
  for (final ab in abend ? const [31.0, 31.5] : const [20.4, 20.9, 21.7]) {
    fern.mische(_schlag(1.6, const [(1010, 0.6, 1.1), (2420, 0.35, 0.6), (4210, 0.12, 0.3)]), _n(ab), g: 0.06, lage: -0.65);
  }
  fern.filtere([() => Filter.tief(1300)]);
  b.addiere(strasse, 0.9);
  b.addiere(fern, 0.8);
  // Kaum Hall: Es liegt überall Watte.
  b.addiere(Raum.neu(0.9, vor: 0.03, dumpf: 0.8, samen: 1482).hall(strasse..addiere(fern, 1.6)), 0.35);
  return _fertig(b, abend ? -34 : -29);
}

/// Passage du Miroir: ein langer Gang mit Glasdach. Oben liegt der Schnee und
/// rutscht, unten klingt jeder Schritt zweimal. Im Fenster mit den Puppen läuft
/// eine Spieluhr aus. (Wer hinten im Archiv tippt, steht in `quelle_tippen`.)
Bus atmoPassage() {
  final n = _n(42), z = KlangZufall(1487);
  final zug = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(320), () => Filter.hoch(55), () => Filter.glocke(118, 4, q: 1.4)], gleich: 0.4, huelle: (i) => 0.24 + 0.08 * zug.bei(i));
  // Es zieht durch die Scheiben, eine davon sitzt locker.
  b.addiere(_bett(n, z, [() => Filter.band(760, q: 9)], gleich: 0.2, huelle: (i) => 0.22 * math.pow(zug.bei(i + n ~/ 4), 3)));
  final nass = Bus(n);
  for (final (ab, zahl, takt, von, bis, f) in const [(1.4, 14, 0.5, 0.8, -0.6, 1250.0), (19.2, 17, 0.36, -0.8, 0.8, 1720.0), (33.6, 10, 0.55, 0.3, 0.9, 1100.0)]) {
    for (var k = 0; k < zahl; k++) {
      final x = k / (zahl - 1), g = math.sin(math.pi * (0.1 + 0.8 * x));
      nass.mische(_schlag(0.1, [(170 + 14 * z.naechste(), 0.5, 0.05), (f, 0.35, 0.022), (f * 2.3, 0.16, 0.012)]), _n(ab + takt * k + 0.012 * z.naechste()), g: 0.13 * g, lage: von + (bis - von) * x);
    }
  }
  // Der Schnee rutscht über das Glas und fällt in den Hof.
  for (final (ab, lage) in const [(10.6, -0.3), (29.8, 0.5)]) {
    nass.mische(_wisch(z, 1.6, Filter.band(1500, q: 0.5), ein: 0.5, tau: 0.35), _n(ab), g: 0.10, lage: lage);
    nass.mische(_schlag(0.4, const [(74, 1, 0.14), (420, 0.2, 0.08), (1190, 0.1, 0.1)]), _n(ab + 1.15), g: 0.09, lage: lage);
  }
  // Es taut an einer Stelle. Immer an derselben.
  for (var t = 2.7; t < 41; t += 3.9 + 0.6 * z.naechste()) {
    nass.mische(_schlag(0.5, const [(1460, 0.6, 0.1), (2930, 0.3, 0.06), (720, 0.3, 0.12)]), _n(t), g: 0.035, lage: 0.15);
  }
  final hinten = Bus(n);
  // Hinter dem Fenster mit den Puppen läuft eine Spieluhr aus. Es ist der
  // Walzer des Kontors, und jedes Mal kommt sie ein paar Töne weniger weit.
  for (final (ab, zahl) in const [(6.4, 9), (24.6, 6)]) {
    var t = ab;
    for (final (k, midi) in const [74, 77, 85, 81, 73, 76, 81, 80, 77].take(zahl).indexed) {
      hinten.mische(spieluhr(frequenz(midi + 12), 0.8, 0.5, z), _n(t), g: 0.11, lage: -0.45);
      t += 0.42 * (1 + 0.1 * k + 0.03 * k * k);
    }
  }
  hinten.filtere([() => Filter.tief(2600)]);
  nass.addiere(hinten, 0.8);
  b.addiere(nass, 0.7);
  b.addiere(Raum.neu(2.4, vor: 0.022, dumpf: 0.4, samen: 1488).hall(nass), 0.7);
  return _fertig(b, -30);
}

/// Ein kleines Café im Winter: Der Ofen bullert, Löffel klingeln, die
/// Kaffeemaschine zischt, und drei Tische weiter ist jemand anderer Meinung.
Bus atmoCafe() {
  final n = _n(42), z = KlangZufall(1489);
  final leben = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(330), () => Filter.hoch(60)], gleich: 0.4, huelle: (i) => 0.22);
  final innen = Bus(n);
  for (var k = 0; k < 30; k++) {
    final dauer = 2.4 + 3.4 * z.naechste(), ab = (41.4 - dauer) * z.naechste();
    innen.mische(_murmeln(z, dauer, z.naechste() < 0.55 ? 104 + 38 * z.naechste() : 180 + 70 * z.naechste()), _n(ab), g: (0.05 + 0.05 * z.naechste()) * (0.6 + 0.6 * leben.bei(_n(ab))), lage: 0.9 * z.rauschen());
  }
  // Löffel und Tassen, meistens zu zweit.
  for (var k = 0; k < 21; k++) {
    final ab = 0.4 + 40.6 * z.naechste(), lage = 0.85 * z.rauschen(), f = 2500 + 1500 * z.naechste();
    for (var i = 0; i < 1 + (3 * z.naechste()).floor(); i++) {
      innen.mische(_schlag(0.4, [(f, 0.5, 0.16), (f * 1.83, 0.3, 0.1), (f * 0.42, 0.25, 0.05)]), _n(ab + 0.21 * i + 0.04 * z.naechste()), g: 0.035 + 0.03 * z.naechste(), lage: lage);
    }
  }
  // Dampf für die Milch: ein Zischen, das in die Kanne hinuntergeht.
  for (final ab in const [8.0, 28.6]) {
    final p = Float64List(_n(3.4)), f = Filter.band(3300, q: 0.8), g = Filter.band(900, q: 2.2);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, x = z.rauschen();
      if (i % 64 == 0) g.stimme(Filter.band(1300 - 190 * s, q: 2.2));
      p[i] = (0.5 * f.schritt(x) + g.schritt(x)) * weich(s / 0.12) * weich((3.4 - s) / 0.2);
    }
    innen.mische(Probe.mono(p), _n(ab), g: 0.10, lage: 0.6);
    innen.mische(_schlag(0.2, const [(210, 0.6, 0.06), (980, 0.4, 0.05)]), _n(ab + 3.7), g: 0.12, lage: 0.6);
    innen.mische(_schlag(0.2, const [(200, 0.6, 0.06), (960, 0.4, 0.05)]), _n(ab + 3.95), g: 0.10, lage: 0.6);
  }
  // Der Ofen.
  for (var t = 0.5; t < 41; t += 0.7 + 2.4 * z.naechste()) {
    innen.mische(_schlag(0.06, [(900 + 1400 * z.naechste(), 0.5, 0.012), (320, 0.3, 0.02)]), _n(t), g: 0.05 + 0.05 * z.naechste(), lage: -0.75);
  }
  for (final (ab, l) in const [(4.8, 0.2), (18.7, -0.4), (35.1, 0.5)]) {
    innen.mische(_knarren(z, 0.45, 310), _n(ab), g: 0.06, lage: l);
  }
  // Einmal geht die Tür: Glocke, ein kalter Atemzug, wieder zu.
  innen.mische(_schlag(1.2, const [(2093, 0.5, 0.7), (4710, 0.3, 0.3), (7300, 0.1, 0.15)]), _n(22.4), g: 0.05, lage: -0.3);
  innen.mische(_schlag(0.9, const [(2093, 0.5, 0.6), (4710, 0.3, 0.25)]), _n(22.62), g: 0.035, lage: -0.3);
  innen.mische(_wisch(z, 1.7, Filter.band(620, q: 0.4), ein: 0.5, tau: 0.4), _n(22.4), g: 0.08, lage: -0.3);
  innen.mische(_schlag(0.2, const [(110, 0.8, 0.08), (260, 0.4, 0.06)]), _n(24.2), g: 0.13, lage: -0.3);
  b.addiere(innen, 0.85);
  b.addiere(Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 1490).hall(innen), 0.5);
  return _fertig(b, -29);
}

/// Das Auge steht über dem Motel: kein Wind, kein Regen, Sterne. Es tropft vom
/// Dach ins Becken, und rundherum, sehr weit weg und auf allen Seiten, dreht
/// sich eine Wand. Man hört sie nur, wenn man die Luft anhält.
Bus atmoAuge() {
  final n = _n(46), z = KlangZufall(1481);
  final kreis = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(150), () => Filter.hoch(30)], gleich: 0.0, huelle: (i) => 0.15 + 0.1 * kreis.bei(i));
  // Die Wand geht einmal um das Haus herum.
  final wand = Float64List(n), rosa = RosaRauschen(z), f = Filter.band(260, q: 0.8);
  for (var i = 0; i < n; i++) {
    wand[i] = 0.055 * f.schritt(rosa.schritt());
  }
  final l = Float64List(n), r = Float64List(n);
  for (var i = 0; i < n; i++) {
    final w = zweiPi * i / n, rand = weich(i / _n(0.4)) * weich((n - 1 - i) / _n(0.4));
    l[i] = wand[i] * (1 + 0.8 * math.sin(w)) * rand;
    r[i] = wand[i] * (1 - 0.8 * math.sin(w)) * rand;
  }
  b.mische(Probe(l, r), 0, g: 1);
  // Das Becken schwappt noch.
  final becken = Bus(n);
  for (final t in _zeiten(z, 0.6, 45, 2.1, streuung: 0.6)) {
    becken.mische(_pfuetze(z), _n(t), g: 0.05 + 0.06 * z.naechste(), lage: -0.3 + 0.5 * z.naechste());
  }
  _nachtropfen(becken, z, 45, 0.75, 0.07);
  _nachtropfen(becken, z, 45, 2.6, 0.13);
  b.addiere(becken);
  b.addiere(Raum.gewoelbe().hall(becken), 0.42);
  // Das Schild hält durch.
  final schild = Float64List(n);
  for (final (h, a) in const [(120.0, 1.0), (240.0, 0.6), (360.0, 0.4), (600.0, 0.2)]) {
    for (var i = 0; i < n; i++) {
      schild[i] += 0.0035 * a * math.sin(zweiPi * h * i / musikRate);
    }
  }
  b.mische(Probe.mono(schild), 0, g: 1, lage: 0.65);
  // Eine einzige Grille traut sich heraus. Dann besinnt sie sich.
  _grillen(b, z, 14, const [(4150.0, 2.1, 0.010, -0.7)]);
  return _fertig(b, -37);
}

/// Franks Wagen im zweiten Teil des Sturms: Regen auf Blech, der Wind schiebt,
/// die Federn geben nach. Drinnen ist es fast gemütlich, das ist das Schlimme.
Bus atmoWagen() {
  final n = _n(44), z = KlangZufall(1483);
  final boe = RingKurve(z, n, 12), guss = RingKurve(z, n, 19);
  double zug(int i) => klemme(0.2 + 0.9 * boe.bei(i) - 0.1, 0, 1.1);
  // Das Dach.
  final b = _bett(n, z, [() => Filter.band(620, q: 0.6), () => Filter.tief(2600)], gleich: 0.35, rosa: false, huelle: (i) => 0.13 * (0.45 + 0.8 * guss.bei(i)));
  // Die Scheiben: hell und nass.
  b.addiere(_bett(n, z, [() => Filter.hoch(2200), () => Filter.tief(6800)], gleich: 0.1, rosa: false, huelle: (i) => 0.035 * (0.4 + guss.bei((i + 7000) % n))));
  // Draußen der Wind, durch die Türen hindurch.
  b.addiere(_bett(n, z, [() => Filter.tief(260), () => Filter.hoch(32)], gleich: 0.5, huelle: (i) => 0.95 * zug(i)));
  for (final (f0, lage) in const [(290.0, -0.7), (415.0, 0.7)]) {
    final p = Float64List(n), f = Filter.band(f0, q: 9), rosa = RosaRauschen(z);
    for (var i = 0; i < n; i++) {
      final g = zug(i);
      if (i & 127 == 0) f.stimme(Filter.band(f0 * (0.8 + 0.35 * g), q: 9));
      p[i] = f.schritt(rosa.schritt()) * math.pow(g, 2.6) * weich(i / _n(0.4)) * weich((n - 1 - i) / _n(0.4));
    }
    b.mische(Probe.mono(p), 0, g: 0.55, lage: lage);
  }
  final innen = Bus(n);
  // Einzelne dicke Tropfen genau über dem Kopf.
  _tropfen(innen, z, jeSekunde: 34, fMin: 380, fMax: 900, staerke: 0.16, t60: 0.03, haerte: 1.6);
  for (final (ab, d) in const [(4.2, 0.9), (13.7, 1.2), (24.1, 0.8), (33.5, 1.1), (40.3, 0.7)]) {
    innen.mische(_knarren(z, d, 380), _n(ab), g: 0.10, lage: 0.35);
  }
  // Etwas Leeres rollt an der Bordsteinkante entlang.
  for (final ab in const [9.3, 29.2]) {
    for (var k = 0; k < 6; k++) {
      innen.mische(_schlag(0.3, [(980 + 90 * z.naechste(), 0.7, 0.07), (2140, 0.4, 0.05)]), _n(ab + 0.21 * k * (1 + 0.1 * z.naechste())), g: 0.03 * (1 - k / 8), lage: -0.8 + 0.22 * k);
    }
  }
  b.addiere(innen);
  b.addiere(Raum.neu(0.25, vor: 0.003, dumpf: 0.7, samen: 1484).hall(innen), 0.3);
  return _fertig(b, -27);
}

/// Samstagmorgen, der Himmel ist gebügelt: Alles tropft, jedes Dach in seinem
/// eigenen Takt, die Dünung geht wieder, eine Möwe erzählt die Nacht nach, und
/// irgendwo zieht jemand Nägel aus einem Brett.
Bus atmoNachsturm() {
  final n = _n(48), z = KlangZufall(1487);
  final wellen = Float64List(n);
  for (var i = 0; i < n; i++) {
    final u = (i * 5 / n) % 1;
    wellen[i] = u < 0.6 ? math.pow(math.sin(math.pi * u / 1.2), 2).toDouble() : math.pow(math.cos(math.pi * (u - 0.6) / 0.8), 2).toDouble();
  }
  final b = _bett(n, z, [() => Filter.tief(700), () => Filter.hoch(80)], gleich: 0.15, huelle: (i) => 0.05 + 0.15 * wellen[i]);
  b.addiere(_bett(n, z, [() => Filter.hoch(1800), () => Filter.tief(6200)], gleich: 0.1, rosa: false, huelle: (i) => 0.032 * math.pow(wellen[(i - 14000 + n) % n], 2)));
  final hof = Bus(n);
  // Vier Dachrinnen, vier Takte.
  for (final (abstand, g, lage) in const [(0.47, 0.055, -0.7), (0.73, 0.07, 0.5), (1.31, 0.09, -0.1), (2.17, 0.12, 0.8)]) {
    final zahl = (48 / abstand).round();
    for (var k = 0; k < zahl; k++) {
      hof.mische(_pfuetze(z), _n(48 * k / zahl + 0.02 * z.naechste()), g: g * (0.7 + 0.5 * z.naechste()), lage: lage);
    }
  }
  // Der Pelikan auf dem Dach klappert, wenn niemand hinsieht.
  for (final ab in const [11.2, 31.6]) {
    for (var k = 0; k < 5; k++) {
      hof.mische(_schlag(0.2, [(640 + 40 * z.naechste(), 0.9, 0.05), (1180, 0.6, 0.04)]), _n(ab + 0.1 * k + 0.02 * z.naechste()), g: 0.05, lage: 0.35);
    }
  }
  // Jemand zieht Nägel. Jeder quietscht ein bisschen anders.
  for (final (ab, f) in const [(5.6, 880.0), (8.1, 940.0), (20.3, 840.0), (22.6, 990.0), (39.4, 900.0)]) {
    hof.mische(_knarren(z, 0.5, f), _n(ab), g: 0.05, lage: -0.5);
    hof.mische(_schlag(0.3, [(220, 0.7, 0.08), (510, 0.5, 0.06), (1300, 0.3, 0.03)]), _n(ab + 0.55), g: 0.06, lage: -0.5);
  }
  void moewe(double ab, double g, double lage, int lacher) {
    for (var k = 0; k <= lacher; k++) {
      final d = k == 0 ? 0.6 : 0.2, h = k == 0 ? 960.0 : 1040 - 20.0 * k;
      final p = Float64List(_n(d)), f1 = Filter.band(1500, q: 1.4), f2 = Filter.band(3100, q: 1.6), s = Schwinger();
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length, x = s.saege(h * (0.78 + 0.34 * math.sin(math.pi * math.pow(u, 0.6)) - 0.12 * u));
        p[i] = (f1.schritt(x) + 0.7 * f2.schritt(x)) * math.pow(math.sin(math.pi * u), 0.6);
      }
      hof.mische(Probe.mono(p), _n(k == 0 ? ab : ab + 0.5 + 0.24 * k), g: g, lage: lage);
    }
  }

  moewe(2.4, 0.045, 0.3, 5);
  moewe(16.9, 0.03, -0.6, 0);
  moewe(26.0, 0.05, 0.1, 7);
  moewe(43.2, 0.028, 0.7, 3);
  b.addiere(hof);
  b.addiere(Raum.saal().hall(hof), 0.2);
  return _fertig(b, -30);
}

/// Brückenstraße, sechster März: Sechs Wochen lang war alles gefroren, und jetzt
/// läuft es davon. Fünf Dachrinnen, jede in ihrem eigenen Takt, im Rinnstein ein
/// Bach, Spatzen, die sich darüber aufregen, und ab und zu ein Wagen, der eine
/// Pfütze findet.
Bus atmoTauwetter() {
  const lang = 52.0;
  final n = _n(lang), z = KlangZufall(1491), wind = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(520), () => Filter.hoch(55)], gleich: 0.35, huelle: (i) => 0.13 * (0.6 + 0.5 * wind.bei(i)));
  // Der Rinnstein gluckst vor sich hin.
  b.addiere(_bett(n, z, [() => Filter.band(980, q: 0.8), () => Filter.tief(2600)], gleich: 0.2, rosa: false, huelle: (i) => 0.030 + 0.018 * wind.bei((i + n ~/ 3) % n)));
  final hof = Bus(n);
  for (var t = 0.2; t < lang - 0.3; t += 0.09 + 0.34 * z.naechste()) {
    final f = 420 + 620 * z.naechste();
    hof.mische(_schlag(0.09, [(f, 0.7, 0.02), (f * 1.5, 0.3, 0.012)]), _n(t), g: 0.018 + 0.022 * z.naechste(), lage: 0.25 + 0.3 * z.rauschen());
  }
  // Fünf Rinnen: auf Stein, in die Pfütze, auf Blech, in die Tonne, auf ein Schild.
  for (final (abstand, g, lage, ton) in const [(0.39, 0.040, -0.8, 0.0), (0.61, 0.055, 0.55, 0.0), (0.97, 0.060, -0.35, 1240.0), (1.44, 0.085, 0.8, 310.0), (2.31, 0.055, 0.1, 1870.0)]) {
    final zahl = (lang / abstand).round();
    for (var k = 0; k < zahl; k++) {
      final ab = _n(lang * k / zahl + 0.018 * z.naechste()), v = g * (0.7 + 0.5 * z.naechste());
      hof.mische(_pfuetze(z), ab, g: ton == 0 ? v : 0.4 * v, lage: lage);
      if (ton > 0) hof.mische(_schlag(0.4, [(ton * (0.99 + 0.02 * z.naechste()), 0.5, ton < 500 ? 0.12 : 0.07), (ton * 2.7, 0.25, 0.04)]), ab, g: v, lage: lage);
    }
  }
  // Spatzen. Sie haben sechs Wochen nichts gesagt.
  for (final (ab, zahl, lage, hoch) in const [(3.1, 5, -0.6, 3900.0), (9.7, 3, 0.4, 4300.0), (15.2, 7, -0.5, 4000.0), (24.6, 4, 0.7, 4500.0), (31.0, 6, -0.2, 3800.0), (38.9, 3, 0.3, 4200.0), (45.4, 6, -0.7, 4100.0)]) {
    for (var k = 0; k < zahl; k++) {
      final p = Float64List(_n(0.075)), f = hoch * (0.92 + 0.16 * z.naechste());
      var ph = 0.0;
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length;
        ph += f * (1 + 0.22 * math.sin(math.pi * u) - 0.16 * u) / musikRate;
        p[i] = math.sin(zweiPi * ph) * math.pow(math.sin(math.pi * u), 0.7);
      }
      hof.mische(Probe.mono(p), _n(ab + 0.17 * k + 0.05 * z.naechste()), g: 0.016 + 0.012 * z.naechste(), lage: lage);
    }
  }
  // Zweimal fährt jemand durch, einmal rutscht ein Dach.
  for (final (ab, dauer, laut, von) in const [(18.5, 6.0, 0.22, -0.8), (40.2, 5.2, 0.17, 0.8)]) {
    final fahrt = Float64List(_n(dauer)), roll = Filter.band(330, q: 0.5), spritz = Filter.band(2300, q: 0.5);
    for (var i = 0; i < fahrt.length; i++) {
      final s = i / musikRate, nah = math.exp(-math.pow((s - 0.5 * dauer) / 0.9, 2)), x = z.rauschen();
      final nass = weich((s - 0.5 * dauer) / 0.05) * math.exp(-math.max(0.0, s - 0.5 * dauer) / 0.35);
      fahrt[i] = weich(s / 0.8) * weich((dauer - s) / 0.8) * (roll.schritt(x) * (0.15 + nah) + 0.9 * nass * spritz.schritt(x));
    }
    hof.mische(Probe.mono(fahrt), _n(ab), g: laut, lage: 0.5 * von);
  }
  hof.mische(_wisch(z, 1.4, Filter.band(480, q: 0.6), ein: 0.8, tau: 0.25), _n(28.2), g: 0.20, lage: 0.6);
  hof.mische(_schlag(0.5, const [(62, 0.9, 0.12), (120, 0.6, 0.09)]), _n(29.5), g: 0.24, lage: 0.6);
  // Eine Straßenbahn klingelt zwei Straßen weiter.
  for (final ab in const [12.4, 12.8]) {
    hof.mische(_schlag(1.4, const [(1480, 0.5, 0.6), (2960, 0.25, 0.4), (4010, 0.12, 0.25)]), _n(ab), g: 0.018, lage: -0.9);
  }
  b.addiere(hof);
  b.addiere(Raum.neu(1.2, vor: 0.025, dumpf: 0.5, samen: 1492).hall(hof), 0.3);
  return _fertig(b, -29);
}

/// Das Besuchszimmer, dunkel. Hinter dem Vorhang aus Samt tropft es auf Blech:
/// eins, zwei, drei, vier, und jedes Mal wartet man auf den nächsten.
Bus atmoBlech() {
  const lang = 38.0;
  final n = _n(lang), z = KlangZufall(1493);
  final b = _bett(n, z, [() => Filter.tief(240), () => Filter.hoch(45)], gleich: 0.6, huelle: (i) => 0.10);
  final fern = Bus(n);
  var t = 0.6;
  for (var k = 0; t < lang - 1.2; k++) {
    final f = const [932.0, 1108.0, 880.0, 1046.0][k % 4];
    fern.mische(_schlag(0.7, [(f, 0.5, 0.16), (f * 2.41, 0.3, 0.09), (f * 3.9, 0.12, 0.05), (210, 0.3, 0.04)]), _n(t), g: 0.11 + 0.05 * z.naechste(), lage: -0.35);
    // Nach jedem vierten bleibt es länger still.
    t += k % 4 == 3 ? 3.4 + 0.8 * z.naechste() : 1.35 + 0.22 * z.naechste();
  }
  // Ein Stuhl knarrt, ein Vorhangring bewegt sich.
  fern.mische(_knarren(z, 0.5, 260), _n(14.8), g: 0.03, lage: 0.3);
  fern.mische(_schlag(0.2, const [(3300, 0.4, 0.05), (4700, 0.2, 0.03)]), _n(27.6), g: 0.02, lage: -0.4);
  b.addiere(fern, 0.8);
  b.addiere(Raum.neu(1.5, vor: 0.014, dumpf: 0.55, samen: 1494).hall(fern), 0.5);
  return _fertig(b, -36);
}

/// Die Maske, fünf nach halb zwölf: vierundzwanzig Glühbirnen summen, keine ganz
/// wie die andere, und im Flur geht jemand auf und ab und zählt. Mit [dunkel]
/// sind die Birnen herausgedreht. Er geht immer noch.
Bus atmoSpiegel({bool dunkel = false}) {
  const lang = 40.0;
  final n = _n(lang), z = KlangZufall(1495);
  final b = _bett(n, z, [() => Filter.tief(190), () => Filter.hoch(40)], gleich: 0.6, huelle: (i) => 0.11);
  if (!dunkel) {
    final birnen = Bus(n);
    for (var k = 0; k < 24; k++) {
      // Ganze Schwingungen je Schleife, dann schließt sich der Ring.
      final f = (lang * (100 + 0.35 * z.rauschen())).round() / lang, lage = 0.9 * math.sin(k * 1.7), ph = z.naechste(), a = 0.5 + 0.5 * z.naechste();
      final p = Float64List(n);
      for (var i = 0; i < n; i++) {
        final x = zweiPi * (f * i / musikRate + ph);
        p[i] = a * (0.5 * math.sin(x) + 0.24 * math.sin(2 * x + k) + 0.16 * math.sin(3 * x) + 0.12 * math.sin(6 * x + 2 * k) + 0.07 * math.sin(11 * x));
      }
      birnen.mische(Probe.mono(p), 0, g: 0.0075, lage: lage);
    }
    b.addiere(birnen);
  }
  final flur = Bus(n);
  // Sieben Schritte hin, umdrehen, sieben zurück.
  for (var runde = 0; runde < 5; runde++) {
    for (var k = 0; k < 7; k++) {
      final weg = runde.isEven ? k / 6 : 1 - k / 6, ab = 8.0 * runde + 0.5 + 0.78 * k + 0.02 * z.rauschen(), g = 0.06 + 0.05 * (1 - (2 * weg - 1).abs());
      flur.mische(_schlag(0.25, const [(96, 0.9, 0.07), (210, 0.5, 0.05), (640, 0.25, 0.02)]), _n(ab), g: g, lage: 0.35 + 0.45 * (weg - 0.5));
      flur.mische(_wisch(z, 0.09, Filter.band(1500, q: 0.8), ein: 0.01, tau: 0.03), _n(ab + 0.05), g: 0.25 * g, lage: 0.35 + 0.45 * (weg - 0.5));
    }
    flur.mische(_wisch(z, 0.4, Filter.band(900, q: 0.7), ein: 0.1, tau: 0.1), _n(8.0 * runde + 6.0), g: 0.02, lage: runde.isEven ? 0.6 : 0.1);
  }
  b.addiere(flur, dunkel ? 0.8 : 0.6);
  b.addiere(Raum.neu(1.6, vor: 0.02, dumpf: 0.6, samen: 1496).hall(flur), 0.55);
  return _fertig(b, dunkel ? -38 : -33);
}

/// Vor der Kamera, wenn niemand mehr etwas sagt. Ein Studio hört nie ganz auf
/// zu klingen: ein Scheinwerfer knackt beim Abkühlen, drei Uhren ticken, jemand
/// verlagert sein Gewicht. Mehr ist es nicht.
Bus atmoLautlos() {
  const lang = 36.0;
  final n = _n(lang), z = KlangZufall(1497);
  final b = _bett(n, z, [() => Filter.tief(160), () => Filter.hoch(35)], gleich: 0.7, huelle: (i) => 0.12);
  final fern = Bus(n);
  for (final (abstand, f, lage) in const [(0.5, 3100.0, 0.5), (0.6, 2500.0, 0.6), (0.4, 3900.0, 0.7)]) {
    final zahl = (lang / abstand).round();
    for (var k = 0; k < zahl; k++) {
      fern.mische(_schlag(0.03, [(k.isEven ? f : 0.92 * f, 0.5, 0.006)]), _n(k * abstand + 0.1 * abstand), g: 0.010, lage: lage);
    }
  }
  for (var t = 1.4; t < lang - 0.4; t += 2.6 + 4.6 * z.naechste()) {
    fern.mische(_schlag(0.12, [(1500 + 1800 * z.naechste(), 0.5, 0.03), (700, 0.25, 0.02)]), _n(t), g: 0.02 + 0.03 * z.naechste(), lage: 0.9 * z.rauschen());
  }
  fern.mische(_knarren(z, 0.4, 180), _n(21.3), g: 0.02, lage: -0.5);
  b.addiere(fern);
  b.addiere(Raum.saal().hall(fern), 0.4);
  return _fertig(b, -42);
}
