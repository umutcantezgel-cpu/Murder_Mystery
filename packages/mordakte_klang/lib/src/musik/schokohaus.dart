part of 'atmosphaeren.dart';

// Zartbitter 1908, die lange Ermittlung: dieselbe Fabrik zu fünf Tageszeiten. Alles gerechnet.

/// Drei Schläge Marmor: Der Meister schabt im Walzertakt. Die Eins ist länger.
void _schabt(Bus b, KlangZufall z, double ab, int takte, double g, double lage) {
  for (var k = 0; k < 3 * takte; k++) {
    final eins = k % 3 == 0;
    b.mische(_wisch(z, eins ? 0.34 : 0.2, Filter.band(eins ? 2100 : 2700, q: 0.9), ein: 0.03, tau: eins ? 0.11 : 0.06), _n(ab + 0.42 * k + 0.012 * z.naechste()), g: g * (eins ? 1 : 0.6), lage: lage);
    if (eins) b.mische(_schlag(0.2, const [(1480, 0.5, 0.05), (2930, 0.3, 0.03)]), _n(ab + 0.42 * k + 0.2), g: g * 0.4, lage: lage);
  }
}

/// Der Kessel, wie man ihn drei Räume weiter hört: ein Brummen, das einatmet und ausatmet.
Bus _kesselbrumm(int n, KlangZufall z, int atemzuege, double g) {
  final b = Bus(n), glut = RingKurve(z, n, 9);
  for (final (f, a, l) in const [(43.0, 1.0, 0.0), (43.4, 0.8, 0.25), (86.1, 0.42, -0.25), (129.3, 0.2, 0.15), (172.0, 0.08, -0.1)]) {
    for (var i = 0; i < n; i++) {
      final x = g * a * math.sin(zweiPi * (f * n / musikRate).round() * i / n) * (0.55 + 0.3 * math.sin(zweiPi * atemzuege * i / n) + 0.3 * glut.bei(i));
      b.l[i] += x * (1 - l);
      b.r[i] += x * (1 + l);
    }
  }
  return b;
}

/// Ein warmes Rohr, das sich dehnt: tick, tick, und nach einer Weile noch eins.
void _rohrTickt(Bus b, KlangZufall z, double ab, int zahl, double g, double lage) {
  var t = ab;
  for (var k = 0; k < zahl; k++) {
    final f = 1720 + 160 * z.naechste();
    b.mische(_schlag(0.4, [(f, 0.6, 0.09), (f * 2.41, 0.3, 0.05), (f * 0.31, 0.35, 0.12)]), _n(t), g: g * (0.7 + 0.5 * z.naechste()), lage: lage);
    t += 0.24 * (1 + 0.45 * k) + 0.1 * z.naechste();
  }
}

/// Samstagnachmittag, alles läuft: zwei Riemen, ein Laufband, Kupferkessel, Bleche, jemand schabt Marmor im Walzertakt und summt.
Bus atmoSchokotag() {
  final n = _n(48), z = KlangZufall(1601), kraft = RingKurve(z, n, 13);
  final b = _bett(n, z, [() => Filter.tief(340), () => Filter.hoch(52)], gleich: 0.45, huelle: (i) => 0.2 * (0.75 + 0.4 * kraft.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(1500, q: 0.5)], gleich: 0.2, huelle: (i) => 0.03 * (0.6 + 0.6 * kraft.bei(i))))
    ..addiere(_kesselbrumm(n, z, 7, 0.05));
  final weit = Bus(n);
  // Zwei Riemen mit verschieden langer Naht.
  for (final (zahl, f, lage, g) in const [(32, 340.0, -0.6, 0.13), (45, 520.0, 0.5, 0.08)]) {
    for (var k = 0; k < zahl; k++) {
      final t = 48.0 / zahl * k + 0.21;
      weit.mische(_wisch(z, 0.18, Filter.band(f + 30 * z.naechste(), q: 0.9), ein: 0.02, tau: 0.045), _n(t), g: g, lage: lage);
      weit.mische(_schlag(0.12, [(f * 0.38, 0.7, 0.05), (f * 0.9, 0.3, 0.03)]), _n(t + 0.03), g: g * 0.6, lage: lage);
    }
  }
  // Das Laufband trägt Bleche vorbei.
  for (var k = 0; k < 120; k++) {
    weit.mische(_schlag(0.1, [(560 + 50.0 * (k % 3), 0.7, 0.03), (1330, 0.3, 0.02)]), _n(0.4 * k + 0.01 * z.naechste()), g: 0.028, lage: 0.15);
  }
  for (final t in _zeiten(z, 0.1, 47.6, 0.42, streuung: 0.85)) {
    weit.mische(_blase(z, gross: 0.6 + 0.7 * z.naechste()), _n(t), g: 0.06 + 0.08 * z.naechste(), lage: 0.4 + 0.3 * z.rauschen());
  }
  _schabt(weit, z, 6.2, 5, 0.15, 0.62);
  _schabt(weit, z, 27.4, 6, 0.15, 0.62);
  // Er summt nur die Stelle, die er am liebsten hat.
  final summt = linie([
    for (final (t, d, f) in const [(0.0, 0.8, 185.0), (0.84, 0.2, 164.8), (1.05, 0.2, 185.0), (1.26, 1.1, 220.0), (2.52, 0.8, 196.0), (3.36, 0.2, 185.0), (3.57, 0.2, 196.0), (3.78, 1.1, 246.9)]) LinienTon(t, d, f, 0.5),
  ], LinienArt.summen, z);
  weit.mische(summt, _n(28.7), g: 0.16, lage: 0.62);
  // Bleche, ein Lachen durch zwei Türen, und Dampf lässt Dampf ab.
  for (final (t, lage) in const [(3.1, -0.4), (3.45, -0.4), (15.8, 0.3), (22.7, -0.7), (23.1, -0.7), (39.9, 0.1)]) {
    weit.mische(_schlag(0.7, [(1240 + 420 * z.naechste(), 0.6, 0.2), (3320, 0.35, 0.12), (560, 0.4, 0.07)]), _n(t), g: 0.05, lage: lage);
  }
  _lachen(weit, z, 18.2, 400, 0.05, -0.5, zahl: 4);
  for (final (t, lage) in const [(11.6, -0.75), (36.3, 0.8)]) {
    weit.mische(_wisch(z, 1.3, Filter.band(2600, q: 0.5), ein: 0.05, tau: 0.35), _n(t), g: 0.07, lage: lage);
  }
  weit.filtere([() => Filter.tief(3600)]);
  b.addiere(weit, 0.85);
  b.addiere(Raum.neu(1.4, vor: 0.02, dumpf: 0.6, samen: 3301).hall(weit), 0.36);
  return _fertig(b, -34);
}

/// Dieselbe Fabrik um drei Uhr nachts: Alles steht. Der Kessel atmet, Rohre ticken, Schnee wischt an den hohen Fenstern entlang, und
/// irgendwo läuft die Uhr, die niemand angehalten hat.
Bus atmoSchokonacht() {
  final n = _n(48), z = KlangZufall(1607), schnee = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(180), () => Filter.hoch(38)], gleich: 0.5, huelle: (i) => 0.24 * (0.7 + 0.4 * schnee.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.hoch(4300), () => Filter.tief(9500)], gleich: 0.05, rosa: false, huelle: (i) => 0.012 * math.pow(schnee.bei(i), 1.8)))
    ..addiere(_kesselbrumm(n, z, 8, 0.075));
  final weit = Bus(n);
  for (var k = 0; k < 48; k++) {
    weit.mische(_schlag(0.12, [(k.isEven ? 1480 : 1230, 0.6, 0.022), (k.isEven ? 410 : 360, 0.4, 0.05), (2900, 0.2, 0.01)]), _n(k + 0.31), g: 0.034, lage: -0.45);
  }
  _rohrTickt(weit, z, 4.6, 5, 0.05, 0.7);
  _rohrTickt(weit, z, 19.2, 3, 0.04, -0.75);
  _rohrTickt(weit, z, 33.7, 6, 0.045, 0.45);
  // Zwei Blasen im Kupfer. Er träumt.
  for (final t in _zeiten(z, 1.5, 47.0, 4.6, streuung: 0.7)) {
    weit.mische(_blase(z, gross: 0.9 + 0.7 * z.naechste()), _n(t), g: 0.07, lage: 0.35);
  }
  // Vier kleine Füße, dann ist wieder nichts.
  for (final (ab, lage) in const [(13.4, 0.6), (41.2, -0.6)]) {
    for (var k = 0; k < 8; k++) {
      weit.mische(_schlag(0.06, [(1080 + 120.0 * (k % 2), 0.6, 0.018), (2340, 0.3, 0.01)]), _n(ab + 0.11 * k + 0.03 * z.naechste()), g: 0.026 * (1 - 0.07 * k), lage: lage);
    }
  }
  weit.mische(_knarren(z, 0.9, 150), _n(26.8), g: 0.04, lage: 0.2);
  weit.filtere([() => Filter.tief(3000)]);
  b.addiere(weit, 0.8);
  b.addiere(Raum.neu(2.2, vor: 0.03, dumpf: 0.6, samen: 3307).hall(weit), 0.55);
  return _fertig(b, -38);
}

/// Zwanzig Minuten Nebel: Man sieht die eigene Hand nicht, und auch die Ohren sind wie in Watte. Es zischt aus allen Ecken, tropft vom
/// Glas und atmet, und jedes Geräusch ist näher, als man dachte.
Bus atmoSchokonebel() {
  final n = _n(42), z = KlangZufall(1609), zug = RingKurve(z, n, 7), stoss = RingKurve(z, n, 15);
  final b = _bett(n, z, [() => Filter.band(620, q: 0.45), () => Filter.tief(1500)], gleich: 0.25, huelle: (i) => 0.3 * (0.6 + 0.6 * zug.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(2700, q: 0.5), () => Filter.tief(4400)], gleich: 0.05, huelle: (i) => 0.12 * math.pow(stoss.bei(i), 2.2)))
    ..addiere(_kesselbrumm(n, z, 6, 0.06));
  final nah = Bus(n);
  // Tropfen auf Marmor, auf Blech und auf eine Tasse.
  for (final t in _zeiten(z, 0.3, 41.4, 1.15, streuung: 0.8)) {
    final art = (3 * z.naechste()).floor();
    final moden = switch (art) {
      0 => const [(720.0, 0.5, 0.03), (1880.0, 0.3, 0.015)],
      1 => const [(1310.0, 0.5, 0.12), (3050.0, 0.3, 0.06)],
      _ => const [(2180.0, 0.45, 0.2), (4630.0, 0.2, 0.08)],
    };
    nah.mische(_pfuetze(z), _n(t), g: 0.05 + 0.04 * z.naechste(), lage: 1.6 * (z.naechste() - 0.5));
    nah.mische(_schlag(0.3, moden), _n(t + 0.002), g: 0.03, lage: 1.6 * (z.naechste() - 0.5));
  }
  // Der Dampf drückt gegen eine Dichtung und findet einen Weg.
  for (final (ab, l, lage) in const [(5.8, 2.6, -0.8), (18.4, 1.8, 0.8), (30.9, 3.1, 0.1)]) {
    nah.mische(_wisch(z, l, Filter.band(3300, q: 0.7), ein: l * 0.55, tau: 0.3), _n(ab), g: 0.12, lage: lage);
  }
  b.addiere(nah, 0.9);
  b.addiere(Raum.neu(1.1, vor: 0.008, dumpf: 0.75, samen: 3313).hall(nah), 0.35);
  return _fertig(b, -33);
}

/// Nikolausmorgen, sechs Uhr: Das Tor steht offen, und davor warten sehr viele Kinder im Schnee. Zuerst sagt keines etwas.
Bus atmoSchokofrueh() {
  final n = _n(46), z = KlangZufall(1613), wind = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.band(420, q: 0.5), () => Filter.tief(1300)], gleich: 0.2, huelle: (i) => 0.055 * (0.5 + 0.7 * wind.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.hoch(5000), () => Filter.tief(10500)], gleich: 0.05, huelle: (i) => 0.014 * (0.4 + 0.8 * wind.bei(i))));
  final platz = Bus(n);
  // Viele kleine Stiefel treten auf der Stelle.
  for (final t in _zeiten(z, 0.05, 45.7, 0.17, streuung: 0.8)) {
    platz.mische(_wisch(z, 0.13, Filter.band(1500 + 1300 * z.naechste(), q: 0.8), ein: 0.02, tau: 0.028), _n(t), g: 0.035 + 0.05 * z.naechste(), lage: 1.7 * (z.naechste() - 0.5));
  }
  // Jemand flüstert, jemand schnieft, jemand muss dann doch lachen.
  for (final (ab, zahl, lage) in const [(2.4, 6, -0.6), (8.1, 9, 0.5), (14.9, 5, -0.2), (21.6, 8, 0.7), (33.2, 7, -0.7), (39.6, 6, 0.2)]) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      final l = 0.07 + 0.08 * z.naechste();
      platz.mische(_wisch(z, l, Filter.band(1500 + 1500 * z.naechste(), q: 1.8), ein: 0.015, tau: 0.03), _n(t), g: 0.2, lage: lage);
      t += l + 0.05 + 0.04 * z.naechste();
    }
  }
  for (final (t, lage) in const [(6.3, 0.2), (18.8, -0.5), (29.1, 0.6)]) {
    platz.mische(_wisch(z, 0.22, Filter.band(2300, q: 1.1), ein: 0.1, tau: 0.03), _n(t), g: 0.1, lage: lage);
  }
  _lachen(platz, z, 25.3, 470, 0.05, 0.35, zahl: 3);
  _lachen(platz, z, 25.8, 520, 0.045, -0.3, zahl: 5);
  _lachen(platz, z, 42.0, 440, 0.04, -0.6, zahl: 4);
  // Ein Laternenbügel quietscht.
  for (final (t, lage) in const [(11.4, -0.4), (12.3, -0.4), (36.7, 0.55), (37.5, 0.55)]) {
    platz.mische(_schlag(0.3, const [(2430, 0.4, 0.14), (3660, 0.25, 0.09)]), _n(t), g: 0.018, lage: lage);
  }
  // Die Kirche ist wieder zu sehen. Man hört sie über drei Dächer.
  final turm = Bus(n);
  for (var k = 0; k < 6; k++) {
    turm.mische(_schlag(6, const [(196, 0.6, 3.2), (392.4, 0.5, 2.4), (466, 0.35, 1.9), (587, 0.25, 1.4), (784, 0.16, 0.9)]), _n(3.0 + 2.9 * k), g: 0.1, lage: -0.25);
  }
  turm.filtere([() => Filter.tief(900)]);
  b.addiere(turm, 0.42);
  b.addiere(platz, 0.8);
  b.addiere(Raum.neu(1.6, vor: 0.04, dumpf: 0.7, samen: 3319).hall(platz..addiere(turm)), 0.2);
  return _fertig(b, -34);
}

/// Der sechste Januar: Der Kessel ist aus. Jetzt hört man, was er vierzig Jahre lang übertönt hat: Wind im Schornstein, eine Uhr, Holz, das
/// sich zusammenzieht, und vor dem Fenster einen Spatzen.
Bus atmoSchokokalt() {
  final n = _n(46), z = KlangZufall(1619), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.band(230, q: 1.1)], gleich: 0.4, huelle: (i) => 0.26 * math.pow(wind.bei(i), 1.6).toDouble())
    ..addiere(_bett(n, z, [() => Filter.band(505, q: 5)], gleich: 0.5, huelle: (i) => 0.1 * math.pow(wind.bei(i), 3).toDouble()))
    ..addiere(_bett(n, z, [() => Filter.tief(150), () => Filter.hoch(40)], gleich: 0.5, huelle: (i) => 0.1));
  final weit = Bus(n);
  for (var k = 0; k < 46; k++) {
    weit.mische(_schlag(0.12, [(k.isEven ? 1480 : 1230, 0.6, 0.022), (k.isEven ? 410 : 360, 0.4, 0.05), (2900, 0.2, 0.01)]), _n(k + 0.31), g: 0.036, lage: -0.45);
  }
  // Kaltes Eisen klingt länger.
  for (final (t, f, lage) in const [(7.7, 612.0, 0.6), (24.5, 488.0, -0.6), (38.1, 655.0, 0.3)]) {
    weit.mische(_schlag(2.4, [(f, 0.5, 1.1), (f * 2.32, 0.3, 0.7), (f * 4.1, 0.14, 0.3)]), _n(t), g: 0.03, lage: lage);
  }
  weit
    ..mische(_knarren(z, 1.0, 160), _n(15.6), g: 0.045, lage: 0.4)
    ..mische(_knarren(z, 0.7, 190), _n(33.0), g: 0.04, lage: -0.3);
  // Der Brunnen tropft noch.
  for (final t in const [4.2, 12.9, 21.1, 30.4, 41.8]) {
    weit.mische(_blase(z, gross: 0.5), _n(t), g: 0.05, lage: 0.2);
  }
  // Der Spatz.
  for (final (ab, zahl) in const [(10.2, 4), (27.4, 6), (28.9, 3)]) {
    for (var k = 0; k < zahl; k++) {
      weit.mische(_pfiff(0.07, 3900 + 500 * z.naechste(), 3300, a: 0.7), _n(ab + 0.19 * k + 0.04 * z.naechste()), g: 0.022, lage: 0.75);
    }
  }
  b.addiere(weit, 0.85);
  b.addiere(Raum.neu(2.6, vor: 0.03, dumpf: 0.5, samen: 3323).hall(weit), 0.5);
  return _fertig(b, -38);
}

/// Der Gerichtssaal von Mandelbruck im März: zwölf schwarze Scheiben, ein Ofen, der sein Bestes gibt, eine Uhr. Draußen taut es,
/// zwei Spatzen reden, und jemand auf einer Leiter putzt Fenster. Er ist schon bezahlt.
Bus atmoRussfenster() {
  final n = _n(52), z = KlangZufall(1903), wind = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(45)], gleich: 0.5, huelle: (i) => 0.13 * (0.8 + 0.4 * wind.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(620, q: 0.5)], gleich: 0.3, huelle: (i) => 0.028));
  final weit = Bus(n);
  // Die Uhr über dem Richtertisch geht vor. Das hat noch keiner gesehen.
  for (var k = 0; k < 52; k++) {
    weit.mische(_schlag(0.14, [(k.isEven ? 1180 : 980, 0.55, 0.026), (k.isEven ? 330 : 300, 0.45, 0.05), (2500, 0.15, 0.01)]), _n(k + 0.27), g: 0.034, lage: 0.35);
  }
  // Der Lappen: nass, durch Glas, und immer erst am Ende quietscht er.
  void wischt(double ab, double lang, double f, double g, double lage) {
    final p = Float64List(_n(lang)), nass = Filter.band(1300, q: 0.6), glas = Filter.tief(2300), rau = Wanderer(z, 24);
    var ph = z.naechste();
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, w = rau.schritt();
      ph += f * (0.88 + 0.3 * math.sin(math.pi * u) + 0.025 * w) / musikRate;
      final q = weich((u - 0.35) / 0.12) * weich((0.95 - u) / 0.1) * (0.75 + 0.35 * math.sin(zweiPi * 36 * i / musikRate));
      p[i] = weich(u / 0.12) * weich((1 - u) / 0.12) * glas.schritt(0.3 * nass.schritt(z.rauschen()) * (0.8 + 0.4 * w) + 0.2 * q * (math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph)));
    }
    weit.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
  }

  for (final (ab, zahl, f, lage) in const [(4.1, 3, 1040.0, -0.7), (17.6, 2, 940.0, -0.55), (29.3, 4, 1100.0, -0.45), (43.2, 2, 980.0, -0.35)]) {
    for (var k = 0; k < zahl; k++) {
      wischt(ab + 0.78 * k + 0.08 * z.naechste(), 0.55 + 0.12 * z.naechste(), f * (1 + 0.1 * z.rauschen()), 0.1, lage);
    }
  }
  // Ein Eimer an einer Leiter.
  weit
    ..mische(_schlag(0.5, const [(420, 0.6, 0.2), (1140, 0.4, 0.14), (2080, 0.2, 0.08)]), _n(20.4), g: 0.04, lage: -0.55)
    ..mische(_knarren(z, 0.8, 170), _n(27.2), g: 0.04, lage: -0.5)
    ..mische(_knarren(z, 0.6, 210), _n(12.6), g: 0.045, lage: 0.5);
  // Es taut von der Rinne.
  for (final t in _zeiten(z, 0.6, 51.2, 2.3, streuung: 0.7)) {
    weit.mische(_schlag(0.12, [(1250 + 500 * z.naechste(), 0.5, 0.02), (640, 0.3, 0.03)]), _n(t), g: 0.02, lage: -0.8);
  }
  // Zwei Spatzen.
  for (final (ab, zahl, f) in const [(8.9, 5, 3900.0), (10.1, 3, 4300.0), (35.4, 6, 3900.0), (37.0, 4, 4300.0), (48.3, 3, 4000.0)]) {
    for (var k = 0; k < zahl; k++) {
      weit.mische(_pfiff(0.07, f + 400 * z.naechste(), f * 0.84, a: 0.7), _n(ab + 0.18 * k + 0.05 * z.naechste()), g: 0.016, lage: -0.75);
    }
  }
  // Der Ofen in der Ecke.
  _rohrTickt(weit, z, 23.6, 4, 0.03, 0.8);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 4515).hall(weit), 0.45);
  return _fertig(b, -38);
}
