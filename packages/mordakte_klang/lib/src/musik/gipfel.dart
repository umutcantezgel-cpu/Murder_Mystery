part of 'atmosphaeren.dart';

// Die Tannenhöhe an Silvester: ein Fernsehhaus, das seit Jahren leer steht, dann
// hundert Leute darin, dann hundert Leute, die still sind, und am Morgen eine Meise.

/// Wind am Mast: Die Halteseile singen, jedes seinen eigenen Ton.
void _mastwind(Bus b, KlangZufall z, List<double> toene, double g, RingKurve boe) {
  final n = b.n;
  for (final (nr, f) in toene.indexed) {
    final p = Float64List(n), a = Filter.band(f, q: 34), c = Filter.band(2.01 * f, q: 30), rausch = [for (var i = 0; i < n; i++) z.rauschen()];
    // Zweimal herum, damit die Seile am Anfang schon schwingen.
    for (var runde = 0; runde < 2; runde++) {
      for (var i = 0; i < n; i++) {
        final h = math.pow(boe.bei(i + nr * n ~/ (toene.length + 1)), 2.2);
        p[i] = (0.05 + 0.95 * h) * (a.schritt(rausch[i]) + 0.4 * c.schritt(rausch[i]));
      }
    }
    b.mische(Probe.mono(p), 0, g: g / (1 + 0.25 * nr), lage: -0.7 + 1.4 * nr / math.max(1, toene.length - 1));
  }
}

/// Ein Klappstuhl, eine Tür, ein Schritt: was im Haus nachgibt, wenn es warm wird.
void _hausknackt(Bus b, KlangZufall z, List<(double, double)> wann, double g) {
  for (final (t, lage) in wann) {
    b.mische(_schlag(0.3, [(210 + 90 * z.naechste(), 0.7, 0.06), (880 + 300 * z.naechste(), 0.35, 0.03)]), _n(t), g: g * (0.6 + 0.4 * z.naechste()), lage: lage);
  }
}

/// Der frühe Nachmittag: Es brennt Licht, es gibt Tee, zu sehen ist niemand. Die
/// Heizung läuft sich warm, und draußen singt der Mast.
Bus atmoTannenhoehe() {
  final n = _n(58), z = KlangZufall(1901), wind = RingKurve(z, n, 9), zug = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(42), () => Filter.glocke(66, 4, q: 1.6)], gleich: 0.4, huelle: (i) => 0.10 * (0.7 + 0.4 * zug.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(480, q: 1.1), () => Filter.tief(1400)], gleich: 0.2, huelle: (i) => 0.05 * math.pow(wind.bei(i), 2)));
  _mastwind(b, z, const [146.8, 196.0, 246.9, 329.6], 0.55, wind);
  final innen = Bus(n);
  // Leuchtstoffröhren im langen Flur, eine davon überlegt es sich noch.
  final rohr = Float64List(n);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, a = 0.004 * (0.8 + 0.3 * zug.bei(i));
    rohr[i] = a * (math.sin(zweiPi * 100 * s) + 0.6 * math.sin(zweiPi * 200 * s) + 0.4 * math.sin(zweiPi * 400 * s) + 0.16 * math.sin(zweiPi * 1200 * s));
  }
  b.mische(Probe.mono(rohr), 0, lage: 0.3);
  for (final ab in const [12.2, 12.5, 13.4, 40.6, 41.1]) {
    innen.mische(_schlag(0.12, [(1900 + 500 * z.naechste(), 0.5, 0.02), (3600, 0.3, 0.012)]), _n(ab), g: 0.04, lage: 0.3);
  }
  // Heizungsrohre strecken sich.
  _hausknackt(innen, z, const [(3.4, -0.6), (9.1, 0.5), (9.5, 0.5), (21.0, -0.3), (27.7, 0.7), (28.0, 0.7), (28.5, 0.7), (37.2, -0.8), (46.3, 0.1), (53.5, -0.5)], 0.06);
  for (final (ab, lage) in const [(17.3, -0.4), (34.1, 0.6), (50.0, 0.2)]) {
    for (var k = 0; k < 5; k++) {
      innen.mische(_schlag(0.4, [(520 + 60 * k * z.naechste(), 0.5, 0.16), (1240, 0.2, 0.07)]), _n(ab + 0.19 * k + 0.06 * z.naechste()), g: 0.03 * (1 - 0.13 * k), lage: lage);
    }
  }
  // Schnee rutscht vom Dach, und irgendwo läuft ein Teekessel nicht über.
  for (final (ab, lage) in const [(24.0, -0.7), (44.2, 0.8)]) {
    innen.mische(_wisch(z, 1.6, Filter.band(420, q: 0.6), ein: 0.35, tau: 0.3), _n(ab), g: 0.13, lage: lage);
    innen.mische(_schlag(0.4, const [(62, 0.9, 0.12), (110, 0.4, 0.07)]), _n(ab + 0.75), g: 0.13, lage: lage);
  }
  innen.mische(_knarren(z, 0.9, 190), _n(31.2), g: 0.035, lage: -0.5);
  // Die Eule auf dem Dach. Eine zweite antwortet, aber nur einmal.
  for (final (ab, f, lage, g) in const [(6.2, 392.0, -0.3, 0.035), (32.8, 392.0, -0.3, 0.03), (35.1, 466.0, 0.6, 0.024)]) {
    for (final (dt, lang) in const [(0.0, 0.34), (0.62, 0.16), (0.86, 0.62)]) {
      innen.mische(_pfiff(lang, f * 1.02, f * 0.97, triller: 7, hub: 0.012, a: 0.7), _n(ab + dt), g: g, lage: lage);
    }
  }
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(2.1, vor: 0.028, dumpf: 0.55, samen: 1902).hall(innen), 0.7);
  return _fertig(b, -34);
}

/// Hundert Leute, die einander nicht kennen, und sechs Kannen Tee. Klappstühle,
/// Kuchengabeln, ein Lachen, das sich umsieht, und eine Gans.
Bus atmoHundert() {
  final n = _n(56), z = KlangZufall(1905), leben = RingKurve(z, n, 7), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(320), () => Filter.hoch(52)], gleich: 0.4, huelle: (i) => 0.12 * (0.75 + 0.35 * leben.bei(i)));
  _mastwind(b, z, const [146.8, 220.0], 0.2, wind);
  final innen = Bus(n);
  saalRedet(innen, z, 0, 55.5, leute: 92, g: 0.62);
  saalRedet(innen, z, 8, 12, leute: 16, g: 0.8);
  saalRedet(innen, z, 30, 14, leute: 18, g: 0.8);
  saalLacht(innen, z, 13.5, 3.2, leute: 8, g: 0.7);
  saalLacht(innen, z, 38.2, 4.0, leute: 13, g: 0.75);
  // Kuchengabeln und Tassen.
  for (var k = 0; k < 40; k++) {
    final ab = 0.4 + 54 * z.naechste(), f = 2500 + 2200 * z.naechste(), lage = 0.9 * z.rauschen();
    for (var i = 0; i < 1 + (2.4 * z.naechste()).floor(); i++) {
      innen.mische(_schlag(0.3, [(f, 0.5, 0.12), (f * 1.68, 0.3, 0.07), (f * 0.42, 0.2, 0.05)]), _n(ab + 0.22 * i), g: 0.012 + 0.022 * z.naechste(), lage: lage);
    }
  }
  // Jemand klappt einen Stuhl auf und fragt ihn vorher nicht.
  for (final (ab, lage) in const [(4.2, -0.6), (5.0, -0.5), (22.3, 0.7), (35.6, 0.2), (47.9, -0.8), (48.4, -0.7)]) {
    innen.mische(_schlag(0.3, [(172, 0.7, 0.07), (402, 0.6, 0.06), (1030, 0.4, 0.08), (2280, 0.25, 0.06)]), _n(ab), g: 0.10, lage: lage);
  }
  // Die Tür geht auf, es zieht herein, und jemand tritt sich die Schuhe ab.
  for (final ab in const [18.0, 43.5]) {
    innen.mische(_wisch(z, 2.6, Filter.band(520, q: 0.6), ein: 0.4, tau: 0.6), _n(ab), g: 0.10, lage: 0.85);
    for (var k = 0; k < 5; k++) {
      innen.mische(_schlag(0.14, const [(105, 0.8, 0.05), (290, 0.4, 0.03)]), _n(ab + 0.9 + 0.27 * k), g: 0.08, lage: 0.8);
    }
  }
  // Eine Gans hat etwas dazu zu sagen.
  for (final (ab, zahl) in const [(26.4, 3), (52.0, 2)]) {
    for (var k = 0; k < zahl; k++) {
      innen.mische(_silbe(z, 250 + 30 * z.naechste(), 0.11, 760, 1650, biege: -0.12, rau: 0.5), _n(ab + 0.24 * k), g: 0.07, lage: -0.3);
    }
  }
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.5, vor: 0.022, dumpf: 0.6, samen: 1906).hall(innen), 0.6);
  return _fertig(b, -28);
}

/// Die rote Lampe brennt. Hundert Leute sind still, und das ist etwas anderes,
/// als wenn niemand da ist. Die große Uhr geht, und der Notstrom brummt.
Bus atmoRotlicht() {
  final n = _n(48), z = KlangZufall(1911), leben = RingKurve(z, n, 8), wind = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(220), () => Filter.hoch(42)], gleich: 0.4, huelle: (i) => 0.09 * (0.8 + 0.3 * leben.bei(i)));
  _mastwind(b, z, const [146.8, 196.0, 293.7], 0.3, wind);
  final strom = Float64List(n);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, a = 0.006 * (0.8 + 0.3 * leben.bei(i));
    strom[i] = a * (math.sin(zweiPi * 50 * s) + 0.8 * math.sin(zweiPi * 100 * s + 1) + 0.4 * math.sin(zweiPi * 150 * s) + 0.2 * math.sin(zweiPi * 300 * s));
  }
  b.mische(Probe.mono(strom), 0, lage: -0.3);
  final innen = Bus(n);
  saalAtmet(innen, z, 0, 47.5, leute: 40, g: 1.1);
  // Die große Uhr im Foyer: Hinter der offenen Studiotür, ein Schlag je Sekunde.
  for (var k = 0; k < 48; k++) {
    innen.mische(_schlag(0.2, [(k.isEven ? 1180 : 940, 0.4, 0.03), (2600, 0.15, 0.014), (310, 0.4, 0.05)]), _n(k.toDouble()), g: 0.035, lage: 0.55);
  }
  for (final (ab, f, lage) in const [(7.4, 260.0, -0.6), (19.8, 310.0, 0.3), (28.5, 230.0, 0.8), (41.2, 280.0, -0.2)]) {
    innen.mische(_knarren(z, 0.5, f), _n(ab), g: 0.035, lage: lage);
  }
  // Papier, ein Schluck Tee, ein Schal.
  for (final (ab, lage) in const [(12.6, 0.1), (24.0, -0.4), (36.9, 0.5)]) {
    innen.mische(_wisch(z, 0.5, Filter.band(2100, q: 0.6), ein: 0.12, tau: 0.09), _n(ab), g: 0.05, lage: lage);
  }
  innen.mische(_schlag(0.3, const [(420, 0.6, 0.05), (1180, 0.4, 0.05), (2150, 0.25, 0.08)]), _n(33.3), g: 0.03, lage: 0.2);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.4, vor: 0.02, dumpf: 0.6, samen: 1912).hall(innen), 0.5);
  return _fertig(b, -36);
}

/// Unter dem Mast und in der Bergstation: Wind, vier singende Seile, Schnee an
/// der Klappe, und das dicke Seil, das über die Rolle läuft oder es sein lässt.
Bus atmoMast() {
  final n = _n(50), z = KlangZufall(1915), wind = RingKurve(z, n, 9), boe = RingKurve(z, n, 13);
  final b = _bett(n, z, [() => Filter.band(330, q: 0.6), () => Filter.tief(1700)], gleich: 0.25, huelle: (i) => 0.30 * (0.25 + math.pow(wind.bei(i), 1.7)));
  b.addiere(_bett(n, z, [() => Filter.hoch(2400), () => Filter.tief(7000)], gleich: 0.1, huelle: (i) => 0.035 * math.pow(boe.bei(i), 3)));
  _mastwind(b, z, const [98.0, 146.8, 220.0, 293.7], 1.5, wind);
  final draussen = Bus(n);
  // Eine Kiste aus Blech, die an ihren Puffern reibt.
  for (final (ab, lage) in const [(5.2, 0.6), (17.9, 0.6), (31.4, 0.6), (43.0, 0.6)]) {
    draussen.mische(_knarren(z, 0.8, 330), _n(ab), g: 0.05, lage: lage);
    draussen.mische(_schlag(0.4, const [(92, 0.7, 0.14), (205, 0.4, 0.09), (690, 0.15, 0.06)]), _n(ab + 0.75), g: 0.08, lage: lage);
  }
  // Ein Haken schlägt an den Mast. Er hat das ganze Jahr nichts anderes gemacht.
  for (var t = 2.0; t < 48; t += 2.1 + 3.6 * z.naechste()) {
    for (var k = 0; k < 1 + (3 * z.naechste()).floor(); k++) {
      draussen.mische(_schlag(1.1, const [(1210, 0.5, 0.5), (1965, 0.35, 0.35), (3280, 0.2, 0.2)]), _n(t + 0.27 * k), g: 0.018 * (0.4 + 0.6 * z.naechste()), lage: -0.65);
    }
  }
  b.addiere(draussen);
  b.addiere(Raum.neu(1.8, vor: 0.03, dumpf: 0.7, samen: 1916).hall(draussen), 0.4);
  return _fertig(b, -31);
}

/// Nach Mitternacht: dieselben hundert Leute, aber jetzt fragen sie. Es wird
/// lauter gelacht, jemand spielt drei Töne auf dem Klavier, und unten im Tal
/// verschießt einer seine letzten Raketen.
Bus atmoNeujahr() {
  final n = _n(56), z = KlangZufall(1921), leben = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(320), () => Filter.hoch(52)], gleich: 0.4, huelle: (i) => 0.12 * (0.75 + 0.35 * leben.bei(i)));
  final innen = Bus(n), fern = Bus(n);
  saalRedet(innen, z, 0, 55.5, leute: 84, g: 0.62);
  for (final (ab, lang, leute) in const [(3.0, 3.0, 9), (11.8, 4.4, 20), (24.5, 3.2, 11), (33.0, 4.6, 24), (46.0, 3.6, 14)]) {
    saalLacht(innen, z, ab, lang, leute: leute, g: 0.7);
  }
  for (var k = 0; k < 26; k++) {
    final ab = 0.4 + 54 * z.naechste(), f = 1900 + 1300 * z.naechste();
    innen.mische(_schlag(0.8, [(f, 0.4, 0.5), (f * 2.31, 0.2, 0.25), (f * 0.5, 0.15, 0.1)]), _n(ab), g: 0.018 + 0.02 * z.naechste(), lage: 0.9 * z.rauschen());
  }
  // Drei Töne, und noch einmal, weil es schön war.
  for (final ab in const [18.2, 20.9, 41.5]) {
    for (final (k, ton) in const [72, 77, 81].indexed) {
      innen.mische(filzklavier(frequenz(ton), 1.2, 0.35, z), _n(ab + 0.42 * k), g: 0.16, lage: -0.55);
    }
  }
  // Das Tal: Raketen, sehr weit weg und sehr weit unten.
  for (final (ab, lage) in const [(7.6, 0.5), (15.4, -0.7), (16.1, -0.5), (29.0, 0.8), (37.4, -0.2), (38.3, 0.1), (51.2, 0.6)]) {
    fern.mische(_wisch(z, 0.9, Filter.band(170, q: 0.6), ein: 0.01, tau: 0.16), _n(ab), g: 0.4, lage: lage);
    for (var k = 0; k < 7; k++) {
      fern.mische(_wisch(z, 0.1, Filter.band(900, q: 0.7), ein: 0.002, tau: 0.02), _n(ab + 0.5 + 0.09 * k + 0.05 * z.naechste()), g: 0.07, lage: lage);
    }
  }
  fern.filtere([() => Filter.tief(900)]);
  b.addiere(fern, 0.5);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.5, vor: 0.022, dumpf: 0.6, samen: 1922).hall(innen), 0.6);
  return _fertig(b, -28);
}

/// Gegen vier: Im Foyer schlafen hundert Leute auf Klappstühlen, auf Mänteln, auf
/// fremden Schultern. Der Ofen tickt, und die Uhren gehen nach.
Bus atmoHundertschlafen() {
  final n = _n(56), z = KlangZufall(1925), leben = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(230), () => Filter.hoch(42)], gleich: 0.4, huelle: (i) => 0.09 * (0.75 + 0.3 * leben.bei(i)));
  final innen = Bus(n);
  saalAtmet(innen, z, 0, 55.5, leute: 64, g: 1.7);
  void schnarcht(double takt, double f, double g, double lage, double versatz) {
    for (var t = versatz; t < 53; t += takt * (1 + 0.05 * z.naechste())) {
      final p = Float64List(_n(1.4)), s = Schwinger(), nase = Filter.band(f * 7, q: 1.6), rachen = Filter.band(f * 3.2, q: 1.4);
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length, x = s.saege(f * (1 + 0.12 * math.sin(math.pi * u))) * (0.6 + 0.4 * z.rauschen()) + 0.2 * z.rauschen();
        p[i] = (rachen.schritt(x) + 0.5 * nase.schritt(x)) * math.pow(math.sin(math.pi * math.min(1, u * 1.15)).abs(), 1.4);
      }
      innen.mische(Probe.mono(p), _n(t), g: g, lage: lage);
    }
  }

  schnarcht(4.7, 54, 0.05, -0.75, 0.8);
  schnarcht(5.6, 71, 0.032, 0.55, 2.4);
  schnarcht(3.9, 88, 0.018, 0.1, 1.5);
  // Zwei Uhren, eine davon gibt sich Mühe.
  for (var k = 0; k < 56; k++) {
    innen.mische(_schlag(0.2, [(k.isEven ? 1180 : 940, 0.4, 0.03), (310, 0.4, 0.05)]), _n(k.toDouble()), g: 0.022, lage: 0.5);
    innen.mische(_schlag(0.2, [(k.isEven ? 1510 : 1290, 0.35, 0.024), (380, 0.3, 0.04)]), _n(k + 0.31), g: 0.013, lage: -0.45);
  }
  // Jemand dreht sich um, und drei Klappstühle merken es.
  for (final (ab, lage) in const [(9.3, -0.3), (22.7, 0.7), (37.0, 0.0), (48.8, -0.8)]) {
    innen.mische(_wisch(z, 0.9, Filter.band(1300, q: 0.5), ein: 0.25, tau: 0.2), _n(ab), g: 0.07, lage: lage);
    innen.mische(_knarren(z, 0.6, 270), _n(ab + 0.3), g: 0.03, lage: lage);
  }
  // Frau Brenner geht herum und deckt alle zu.
  for (var k = 0; k < 11; k++) {
    innen.mische(_wisch(z, 0.3, Filter.band(700, q: 0.7), ein: 0.08, tau: 0.05), _n(26.5 + 0.8 * k), g: 0.03, lage: -0.6 + 0.12 * k);
  }
  innen.mische(_wisch(z, 1.4, Filter.band(900, q: 0.5), ein: 0.4, tau: 0.35), _n(35.3), g: 0.08, lage: 0.65);
  _hausknackt(innen, z, const [(5.6, 0.8), (17.1, 0.8), (17.4, 0.8), (30.2, 0.8), (44.6, 0.8), (45.3, 0.8)], 0.04);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.5, vor: 0.022, dumpf: 0.6, samen: 1926).hall(innen), 0.55);
  return _fertig(b, -36);
}

/// Der erste Morgen: Der Schnee wird rosa, es tropft vom Mast, eine Kohlmeise
/// findet, es sei Frühling, und alle halten eine Tasse.
Bus atmoNeujahrsmorgen() {
  final n = _n(52), z = KlangZufall(1931), hauch = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(800), () => Filter.hoch(120)], gleich: 0.25, huelle: (i) => 0.09 * (0.35 + 0.8 * hauch.bei(i)));
  _mastwind(b, z, const [293.7, 440.0], 0.12, hauch);
  final innen = Bus(n), voegel = Bus(n);
  // „Zizibe“, im Januar und viel zu früh: zwei Töne hoch, einer tiefer.
  void meise(double ab, int mal, double f, double g, double lage) {
    for (var k = 0; k < mal; k++) {
      final t = ab + 0.52 * k;
      voegel.mische(_pfiff(0.10, f, f * 0.995, a: 0.7), _n(t), g: g, lage: lage);
      voegel.mische(_pfiff(0.10, f, f * 0.995, a: 0.7), _n(t + 0.14), g: g, lage: lage);
      voegel.mische(_pfiff(0.17, f * 0.79, f * 0.785, a: 0.9), _n(t + 0.28), g: g, lage: lage);
    }
  }

  meise(2.2, 4, 5200, 0.05, -0.6);
  meise(11.4, 5, 5200, 0.05, -0.6);
  meise(16.0, 3, 4800, 0.02, 0.8);
  meise(25.8, 4, 5200, 0.05, -0.55);
  meise(30.4, 3, 4800, 0.02, 0.8);
  meise(41.0, 6, 5200, 0.05, -0.6);
  // Der erste Rabe des Jahres.
  for (final (ab, lage) in const [(7.0, 0.5), (7.6, 0.55), (35.5, -0.2)]) {
    voegel.mische(_silbe(z, 290, 0.3, 900, 1700, biege: -0.12, rau: 0.9), _n(ab), g: 0.05, lage: lage);
  }
  for (var t = 0.7; t < 51; t += 0.9 + 1.7 * z.naechste()) {
    innen.mische(_pfuetze(z), _n(t), g: 0.025 + 0.03 * z.naechste(), lage: 0.4 + 0.4 * z.rauschen());
  }
  // Hundert Leute, die sich nichts beweisen müssen.
  saalRedet(innen, z, 0, 51.5, leute: 26, g: 0.42);
  saalLacht(innen, z, 20.6, 2.6, leute: 4, g: 0.45);
  for (var k = 0; k < 14; k++) {
    innen.mische(_schlag(0.3, [(2100 + 1500 * z.naechste(), 0.5, 0.09), (760, 0.3, 0.05)]), _n(1 + 49 * z.naechste()), g: 0.02, lage: 0.8 * z.rauschen());
  }
  for (final (ab, zahl) in const [(13.8, 6), (37.8, 8)]) {
    for (var k = 0; k < zahl; k++) {
      innen.mische(_wisch(z, 0.24, Filter.band(1700, q: 0.6), ein: 0.05, tau: 0.05), _n(ab + 0.5 * k), g: 0.07, lage: -0.7 + 0.14 * k);
    }
  }
  // Die Kirche im Tal läutet Neujahr ein, aber nur, wenn der Wind es will.
  for (var k = 0; k < 9; k++) {
    voegel.mische(_schlag(3.2, const [(196, 0.4, 2.6), (392, 0.6, 2.0), (466, 0.4, 1.6), (587, 0.25, 1.2)]), _n(22.0 + 1.5 * k), g: 0.02 * math.sin(math.pi * (k + 0.7) / 9.5), lage: 0.3);
  }
  b.addiere(innen, 0.9);
  b.addiere(voegel, 0.9);
  b.addiere(Raum.neu(1.9, vor: 0.05, dumpf: 0.6, samen: 1932).hall(voegel..addiere(innen, 0.4)), 0.45);
  return _fertig(b, -31);
}

// --- Was im Haus läuft ------------------------------------------------------------------

/// Die Vermittlung: sechs Leitungen, Relais, die sich unterhalten, und eine davon
/// räuspert sich, sehr weit unten.
Bus quelleVermittlung() {
  final n = _n(34), z = KlangZufall(5621), b = Bus(n), p = Float64List(n);
  final schmal = [Filter.hoch(260), Filter.tief(3000)], leben = RingKurve(z, n, 6);
  final roh = Bus(n);
  for (final (ab, lang, f) in const [(1.0, 6.0, 172.0), (4.5, 5.0, 236.0), (13.0, 7.0, 128.0), (18.5, 6.0, 205.0), (26.5, 5.5, 245.0)]) {
    roh.mische(murmeln(z, lang, f), _n(ab), g: 0.16);
  }
  roh.mische(_silbe(z, 118, 0.26, 520, 1200, biege: -0.2, rau: 1.2), _n(24.2), g: 0.2);
  roh.mische(_silbe(z, 126, 0.2, 560, 1250, biege: -0.2, rau: 1.2), _n(24.6), g: 0.16);
  for (var runde = 0; runde < 2; runde++) {
    for (var i = 0; i < n; i++) {
      p[i] = schmal[1].schritt(schmal[0].schritt(roh.l[i] + roh.r[i] + (0.012 + 0.012 * leben.bei(i)) * z.rauschen() + 0.02 * math.sin(zweiPi * 50 * (i % musikRate) / musikRate)));
    }
  }
  b.mische(Probe.mono(p), 0);
  for (var t = 0.4; t < 33; t += 0.5 + 2.2 * z.naechste()) {
    for (var k = 0; k < 1 + (4 * z.naechste()).floor(); k++) {
      b.mische(_schlag(0.05, [(1400 + 900 * z.naechste(), 0.5, 0.012), (520, 0.4, 0.016)]), _n(t + 0.09 * k), g: 0.05 + 0.05 * z.naechste());
    }
  }
  return _inMono(b, -33);
}

/// Der graue Schrank mit dem Notstrom. Er hält ein ganzes Haus im Gespräch.
Bus quelleNotstrom() {
  final n = _n(24), z = KlangZufall(5623), b = Bus(n), p = Float64List(n), blech = Filter.band(240, q: 2), topf = Filter.tief(420), leben = RingKurve(z, n, 9);
  // 28 Zündungen in der Sekunde, und in vierundzwanzig Sekunden geht es genau auf.
  for (var runde = 0; runde < 2; runde++) {
    for (var i = 0; i < n; i++) {
      final s = i / musikRate, ph = (28 * s) % 1, stoss = math.exp(-ph * 5) * (0.8 + 0.2 * math.sin(zweiPi * 7 * s)), w = z.rauschen();
      p[i] = (0.75 + 0.25 * leben.bei(i)) * (0.9 * topf.schritt(w * stoss + 0.5 * stoss) + 0.4 * blech.schritt(w * stoss)) + 0.05 * math.sin(zweiPi * 100 * s) + 0.03 * math.sin(zweiPi * 300 * s);
    }
  }
  b.mische(Probe.mono(p), 0);
  for (var k = 0; k < 24; k++) {
    b.mische(_schlag(0.06, [(1900 + 200 * z.naechste(), 0.3, 0.012)]), _n(k + 0.4 * z.naechste()), g: 0.03);
  }
  return _inMono(b, -29);
}

/// Das kleine Radio in der Kabine. Es spielt gerade, wie hundert Leute schlafen.
Bus quelleSchlafradio() {
  final n = _n(40), z = KlangZufall(5625), b = Bus(n), leute = Bus(n), p = Float64List(n);
  saalAtmet(leute, z, 0, 39.5, leute: 50, g: 2.2);
  leute.mische(_knarren(z, 0.6, 280), _n(14.0), g: 0.1);
  leute.mische(_silbe(z, 96, 1.2, 420, 900, biege: 0.1, rau: 1.2), _n(8.0), g: 0.09);
  leute.mische(_silbe(z, 96, 1.2, 420, 900, biege: 0.1, rau: 1.2), _n(27.0), g: 0.09);
  final unten = Filter.hoch(240), oben = Filter.tief(3300);
  for (var runde = 0; runde < 2; runde++) {
    for (var i = 0; i < n; i++) {
      p[i] = oben.schritt(unten.schritt(leute.l[i] + leute.r[i] + 0.012 * z.rauschen()));
    }
  }
  b.mische(Probe.mono(p), 0);
  return _inMono(b, -34);
}

/// Rosi sitzt im Schreibzimmer an Maschine sechs und tippt immer denselben Satz:
/// „Hallo du.“ Das Komma fehlt, und sie weiß es.
Bus quelleRositippt() {
  final n = _n(36), z = KlangZufall(5627), b = Bus(n);
  void taste(double t, double a) {
    b.mische(_schlag(0.2, [(195 + 12 * z.naechste(), 0.8, 0.05), (730, 0.6, 0.03), (1900 + 200 * z.naechste(), 0.6, 0.025), (3900, 0.3, 0.014)]), _n(t), g: 0.2 * a);
    b.mische(_wisch(z, 0.03, Filter.band(2700, q: 0.7), ein: 0.0006, tau: 0.003), _n(t), g: 0.5 * a);
  }

  for (final ab in const [1.0, 10.5, 20.0, 29.0]) {
    var t = ab;
    for (final (wort, pause) in const [(5, 0.8), (2, 0.0)]) {
      for (var k = 0; k < wort; k++) {
        taste(t, 0.8 + 0.2 * z.naechste());
        t += 0.2 + 0.05 * z.naechste();
      }
      t += pause;
    }
    taste(t + 0.9, 1);
    // Sie zieht den Wagen zurück und sieht sich an, was da steht.
    b.mische(_schlag(1.0, const [(2093, 0.4, 0.8), (4210, 0.18, 0.4)]), _n(t + 1.4), g: 0.1);
    b.mische(_wisch(z, 0.4, Filter.band(1500, q: 0.8), ein: 0.25, tau: 0.05), _n(t + 1.6), g: 0.2);
  }
  return _inMono(b, -30);
}
