part of 'atmosphaeren.dart';

// Das Haus der Detektei an Heiligabend und das Haus am Hang. In beiden wohnen
// Leute, die man erst hört und dann kennt.

/// Das Haus an Heiligabend: Draußen schluckt der Schnee alles, darum hört man
/// drinnen, was sonst untergeht. Die Rohre wandern durch alle Stockwerke, oben
/// geht jemand auf Socken, und niemand macht eine Tür auf.
Bus atmoHaus() {
  final n = _n(56), z = KlangZufall(1601), leben = RingKurve(z, n, 7), zug = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(44)], gleich: 0.4, huelle: (i) => 0.075 * (0.7 + 0.4 * leben.bei(i)));
  // Im Schacht zieht es, ganz leise, und die Töne wandern.
  b.addiere(_bett(n, z, [() => Filter.band(410, q: 3.5), () => Filter.tief(900)], gleich: 0.3, huelle: (i) => 0.05 * math.pow(zug.bei(i), 2)));
  final innen = Bus(n);
  // Heizungsrohre: Es klopft unten, und eine halbe Sekunde später klopft es oben.
  for (final (ab, f, lage) in const [(3.4, 610.0, -0.5), (17.8, 540.0, 0.3), (18.5, 545.0, 0.2), (34.0, 655.0, -0.3), (47.6, 580.0, 0.6)]) {
    innen.mische(_schlag(0.7, [(f, 0.5, 0.16), (f * 2.76, 0.25, 0.09), (f * 0.5, 0.3, 0.1)]), _n(ab), g: 0.07, lage: lage);
    innen.mische(_schlag(0.7, [(f * 1.01, 0.4, 0.2), (f * 2.76, 0.15, 0.1)]), _n(ab + 0.46), g: 0.032, lage: -lage);
  }
  // Wasser läuft durch die Wand nach unten und hat es nicht weit.
  for (final (ab, lang, lage) in const [(8.6, 3.2, 0.5), (40.2, 2.6, -0.6)]) {
    for (var t = 0.0; t < lang; t += 0.05 + 0.09 * z.naechste()) {
      innen.mische(_pfuetze(z), _n(ab + t), g: 0.028 * math.sin(math.pi * (0.05 + 0.9 * t / lang)) * (0.4 + 0.6 * z.naechste()), lage: lage);
    }
  }
  // Jemand auf Socken: Man hört nicht die Füße, man hört die Dielen.
  for (final (ab, zahl, lage) in const [(12.2, 5, -0.2), (29.6, 6, 0.4), (51.0, 4, 0.1)]) {
    for (var k = 0; k < zahl; k++) {
      innen.mische(_schlag(0.24, const [(74, 0.9, 0.08), (148, 0.4, 0.05)]), _n(ab + 0.62 * k + 0.05 * z.naechste()), g: 0.05, lage: lage + 0.05 * k);
      if (k.isOdd) innen.mische(_knarren(z, 0.26, 290.0 + 40 * k), _n(ab + 0.62 * k + 0.08), g: 0.022, lage: lage + 0.05 * k);
    }
  }
  // Der Schnee rutscht von einem Sims.
  innen.mische(_wisch(z, 1.2, Filter.band(480, q: 0.5), ein: 0.3, tau: 0.3), _n(23.4), g: 0.07, lage: 0.7);
  innen.mische(_schlag(0.3, const [(58, 1, 0.13), (120, 0.4, 0.07)]), _n(24.1), g: 0.09, lage: 0.7);
  // Neun Briefschlitze, und durch einen zieht es.
  for (final t in const [44.1, 44.28, 44.5]) {
    innen.mische(_schlag(0.12, const [(1320, 0.5, 0.03), (2740, 0.3, 0.02), (510, 0.3, 0.03)]), _n(t), g: 0.035, lage: -0.75);
  }
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(1.9, vor: 0.024, dumpf: 0.5, samen: 1602).hall(innen), 0.5);
  return _fertig(b, -34);
}

/// Das Haus am Hang, nach zehn: Station drei schläft, jeder auf seine Art. Eine
/// Uhr, ein Wagen mit einem lauten Rad, Hausschuhe, die nicht im Bett sind, und
/// der Wind, der die Tannenhöhe heruntergelaufen kommt.
Bus atmoHanghaus() {
  final n = _n(60), z = KlangZufall(1607), wind = RingKurve(z, n, 8), leben = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(250), () => Filter.hoch(46)], gleich: 0.4, huelle: (i) => 0.07 * (0.75 + 0.3 * leben.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(520, q: 1.6), () => Filter.tief(1300)], gleich: 0.2, huelle: (i) => 0.06 * math.pow(wind.bei(i), 1.8)));
  final innen = Bus(n), fern = Bus(n);
  // Die Stationsuhr. Zu jeder vollen Minute ruckt sie, sonst hält sie sich zurück.
  for (var k = 0; k < 60; k++) {
    innen.mische(_schlag(0.06, [(k % 60 == 42 ? 1500 : 2150, 0.5, 0.011), (3900, 0.2, 0.007)]), _n(k.toDouble()), g: k % 60 == 42 ? 0.05 : 0.014, lage: 0.35);
  }
  // Zwei schnarchen, nicht im selben Zimmer und nicht im selben Takt.
  void schnarcht(double takt, double f, double g, double lage, double versatz) {
    for (var t = versatz; t < 56; t += takt * (1 + 0.04 * z.naechste())) {
      final p = Float64List(_n(1.5)), s = Schwinger(), nase = Filter.band(f * 7, q: 1.6), rachen = Filter.band(f * 3.2, q: 1.4);
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length, x = s.saege(f * (1 + 0.12 * math.sin(math.pi * u))) * (0.6 + 0.4 * z.rauschen()) + 0.2 * z.rauschen();
        p[i] = (rachen.schritt(x) + 0.5 * nase.schritt(x)) * math.pow(math.sin(math.pi * math.min(1, u * 1.15)).abs(), 1.4);
      }
      fern.mische(Probe.mono(p), _n(t), g: g, lage: lage);
      fern.mische(_wisch(z, 1.1, Filter.band(900, q: 0.8), ein: 0.25, tau: 0.3), _n(t + 1.9), g: 0.5 * g, lage: lage);
    }
  }

  schnarcht(4.3, 52, 0.10, -0.7, 0.6);
  schnarcht(5.1, 78, 0.055, 0.6, 2.0);
  // Hausschuhe, die eigentlich im Bett sein sollten. Dann ein Stock. Dann warten sie, ob jemand etwas gehört hat.
  for (final (ab, zahl, von, bis) in const [(9.0, 9, -0.5, 0.2), (18.5, 7, 0.2, 0.7), (48.2, 10, 0.6, -0.4)]) {
    for (var k = 0; k < zahl; k++) {
      final lage = von + (bis - von) * k / zahl;
      innen.mische(_wisch(z, 0.36, Filter.band(1250, q: 0.6), ein: 0.12, tau: 0.06), _n(ab + 0.74 * k), g: 0.05, lage: lage);
      if (k % 3 == 1) innen.mische(_schlag(0.12, const [(240, 0.7, 0.05), (690, 0.3, 0.025)]), _n(ab + 0.74 * k + 0.3), g: 0.05, lage: lage);
    }
  }
  // Der Teewagen. Sein viertes Rad hat eine eigene Meinung.
  for (var t = 0.0; t < 6.0; t += 0.09 + 0.05 * z.naechste()) {
    final x = t / 6, h = math.sin(math.pi * x);
    fern.mische(_schlag(0.1, [(1800 + 1600 * z.naechste(), 0.4, 0.03), (260, 0.4, 0.03)]), _n(33.0 + t), g: 0.035 * h * (0.4 + 0.6 * z.naechste()), lage: -0.8 + 1.5 * x);
  }
  for (var k = 0; k < 8; k++) {
    fern.mische(_pfiff(0.18, frequenz(86), frequenz(87), triller: 23, hub: 0.008, a: 0.5), _n(33.3 + 0.7 * k), g: 0.016 * math.sin(math.pi * (k + 0.5) / 8), lage: -0.8 + 0.2 * k);
  }
  // Eine Klingel, weit hinten. Eine Schwester, die schon unterwegs war.
  for (final t in const [41.0, 41.9]) {
    fern.mische(_schlag(1.2, const [(880, 0.5, 0.45), (1760, 0.15, 0.25)]), _n(t), g: 0.03, lage: 0.8);
  }
  for (var k = 0; k < 7; k++) {
    fern.mische(_schlag(0.1, const [(175, 0.6, 0.05), (1050, 0.2, 0.016)]), _n(42.6 + 0.46 * k), g: 0.05 * (1 - 0.1 * k), lage: 0.7);
  }
  fern.filtere([() => Filter.tief(1300)]);
  b.addiere(innen, 0.85);
  b.addiere(fern, 0.9);
  b.addiere(Raum.neu(1.7, vor: 0.022, dumpf: 0.45, samen: 1608).hall(innen..addiere(fern, 1.2)), 0.42);
  return _fertig(b, -34);
}

// --- Fünf Wohnungen, durch den Fahrstuhlschacht gehört ----------------------------------

/// Eine ganze Rede ohne Wörter: [silben] als (Tonhöhe, Dauer), dazwischen Pausen mit Höhe 0.
double _rede(Bus b, KlangZufall z, double ab, double f, List<(double, double)> silben, {double g = 0.18, double rau = 0.08}) {
  var t = ab;
  for (final (hoehe, lang) in silben) {
    if (hoehe > 0) b.mische(_silbe(z, f * hoehe, lang, 420 + 380 * z.naechste(), 1150 + 900 * z.naechste(), biege: 0.05 * z.rauschen(), rau: rau), _n(t), g: g * (0.8 + 0.3 * z.naechste()));
    t += lang + 0.03;
  }
  return t;
}

/// Herr Petersen backt. Ein Blech kommt aus dem Ofen, dann zählt er: leise, und
/// bis zweiundfünfzig. Er ist jedes Mal erst bei acht, wenn die Dose zu ist.
Bus quelleBleche() {
  final n = _n(36), z = KlangZufall(5501), b = Bus(n);
  void blech(double ab, double g) {
    for (final (dt, a) in const [(0.0, 1.0), (0.09, 0.5), (0.31, 0.35)]) {
      b.mische(_schlag(0.9, [(196, 0.7, 0.2), (431, 0.6, 0.26), (787, 0.5, 0.2), (1310, 0.35, 0.14), (2290, 0.2, 0.08)]), _n(ab + dt), g: g * a);
    }
    b.mische(_wisch(z, 0.5, Filter.band(1900, q: 0.8), ein: 0.1, tau: 0.1), _n(ab - 0.35), g: 0.6 * g);
  }

  // Die Ofentür, das Blech, und er pustet auf seine Finger.
  b.mische(_knarren(z, 0.5, 260), _n(0.8), g: 0.10);
  b.mische(_schlag(0.3, const [(118, 0.9, 0.09), (310, 0.5, 0.06)]), _n(1.35), g: 0.24);
  blech(2.3, 0.2);
  b.mische(_schlag(0.3, const [(112, 0.9, 0.09), (295, 0.5, 0.06)]), _n(3.4), g: 0.26);
  for (final t in const [4.2, 4.6, 4.95]) {
    b.mische(_wisch(z, 0.3, Filter.band(1500, q: 0.7), ein: 0.08, tau: 0.06), _n(t), g: 0.12);
  }
  // Eins, zwei, drei: Jedes Plätzchen bekommt eine Zahl.
  for (final (ab, zahl) in const [(6.6, 8), (20.6, 9)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + 1.02 * k;
      b.mische(_silbe(z, 118 - 1.5 * (k % 4), 0.2 + 0.12 * z.naechste(), 430 + 220 * z.naechste(), 1200 + 700 * z.naechste(), biege: -0.08, rau: 0.35), _n(t), g: 0.12);
      b.mische(_schlag(0.09, [(980 + 200 * z.naechste(), 0.4, 0.014), (330, 0.5, 0.025)]), _n(t + 0.42), g: 0.14);
    }
    // Der Deckel.
    final zu = ab + 1.02 * zahl + 0.3;
    b.mische(_schlag(0.5, const [(520, 0.7, 0.12), (1180, 0.5, 0.09), (2350, 0.3, 0.05)]), _n(zu), g: 0.18);
    b.mische(_schlag(0.3, const [(610, 0.6, 0.06), (1420, 0.4, 0.04)]), _n(zu + 0.22), g: 0.16);
  }
  // Ein sehr höfliches Seufzen.
  b.mische(_wisch(z, 1.0, Filter.band(820, q: 0.9), ein: 0.3, tau: 0.24), _n(33.4), g: 0.10);
  return _inMono(b, -29);
}

/// Frau Doktor Yilmaz erklärt ein Schlüsselbein. Sie fragt nach, sie wartet, und
/// das Skelett lässt sich Zeit. Es klappert nur einmal, aus Höflichkeit.
Bus quelleSchluesselbein() {
  final n = _n(33), z = KlangZufall(5507), b = Bus(n);
  const satz = [(1.0, 0.16), (1.08, 0.13), (1.0, 0.18), (0.94, 0.12), (1.05, 0.15), (0.98, 0.2), (0.0, 0.18), (1.02, 0.14), (1.1, 0.12), (1.0, 0.16), (0.9, 0.3)];
  const frage = [(1.0, 0.14), (0.98, 0.12), (1.06, 0.16), (1.18, 0.14), (1.42, 0.3)];
  _rede(b, z, 0.8, 192, satz);
  _rede(b, z, 3.6, 192, frage);
  // Pause. Nichts.
  _rede(b, z, 8.4, 188, frage);
  _rede(b, z, 12.0, 196, satz);
  _rede(b, z, 14.6, 190, satz);
  // Sie zeigt es ihm. Holz auf Holz, und ein Finger aus Kunststoff.
  for (final (t, a) in const [(17.6, 1.0), (17.72, 0.7), (17.8, 0.5), (18.0, 0.8), (18.12, 0.4)]) {
    b.mische(_schlag(0.12, [(1150 + 420 * z.naechste(), 0.6, 0.022), (2300 + 700 * z.naechste(), 0.3, 0.014), (460, 0.4, 0.03)]), _n(t), g: 0.2 * a);
  }
  _rede(b, z, 19.4, 196, frage);
  // Eine Seite wird umgeblättert, und sie gibt sich die Antwort selbst.
  b.mische(_wisch(z, 0.36, Filter.band(3300, q: 0.5), ein: 0.12, tau: 0.05), _n(24.2), g: 0.13);
  b.mische(_wisch(z, 0.4, Filter.band(1700, q: 0.5), ein: 0.06, tau: 0.09), _n(24.46), g: 0.10);
  _rede(b, z, 25.6, 188, const [(0.96, 0.22), (0.0, 0.2), (1.0, 0.14), (1.06, 0.12), (0.92, 0.32)]);
  return _inMono(b, -30);
}

/// Bei Milo redet ein Radio, und jemand sagt an den falschen Stellen „ja“.
Bus quelleRadiokind() {
  final n = _n(34), z = KlangZufall(5519), b = Bus(n), funk = Bus(n);
  for (final (ab, lang, f) in const [(0.4, 5.2, 116.0), (6.6, 4.1, 116.0), (12.2, 6.0, 204.0), (19.4, 3.6, 116.0), (24.0, 5.4, 204.0), (30.2, 3.0, 116.0)]) {
    funk.mische(murmeln(z, lang, f), _n(ab), g: 0.32);
  }
  for (var i = 0; i < n; i++) {
    final x = 0.012 * z.rauschen();
    funk.l[i] += x;
    funk.r[i] += x;
  }
  // Ein sehr kleiner Lautsprecher.
  funk.filtere([() => Filter.hoch(420), () => Filter.tief(2900), () => Filter.glocke(1500, 6, q: 1.2)]);
  b.addiere(funk, 0.8);
  void ja(double ab, double f, {double lang = 0.22}) {
    b.mische(_silbe(z, f, 0.07, 330, 2350, rau: 0.03), _n(ab), g: 0.16);
    b.mische(_silbe(z, f * 1.05, lang, 850, 1450, biege: -0.16, rau: 0.05), _n(ab + 0.07), g: 0.24);
  }

  ja(3.1, 318);
  ja(9.0, 335);
  ja(9.5, 312, lang: 0.34);
  ja(15.9, 300);
  // Hier hätte er Nein sagen müssen.
  ja(22.6, 352, lang: 0.4);
  // Er baumelt mit den Füßen, und der Stuhl macht mit.
  for (var k = 0; k < 9; k++) {
    b.mische(_schlag(0.12, [(k.isEven ? 210 : 188, 0.7, 0.045), (520, 0.25, 0.022)]), _n(25.0 + 0.52 * k + 0.03 * z.naechste()), g: 0.10);
  }
  return _inMono(b, -30);
}

/// Im Schacht brummt jemand, tief und auf Kniehöhe, und zählt danach Werkzeuge
/// auf. Er brummt ein Weihnachtslied, aber nur den einen Ton, den er kann.
Bus quelleBrummer() {
  final n = _n(35), z = KlangZufall(5521), b = Bus(n);
  void brummt(double ab, double lang, int midi) {
    final p = Float64List(_n(lang)), s = Schwinger(), a = Filter.band(260, q: 2.6), c = Filter.band(560, q: 2.2), f = frequenz(midi), w = Wanderer(z, 3);
    for (var i = 0; i < p.length; i++) {
      final u = i / musikRate, x = s.saege(f * (1 + 0.012 * math.sin(zweiPi * 5 * u) * weich(u / 0.6) + 0.004 * w.schritt())) + 0.1 * z.rauschen();
      p[i] = (a.schritt(x) + 0.35 * c.schritt(x)) * weich(u / 0.08) * weich((lang - u) / 0.14);
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.34);
  }

  // „Leise rieselt“: drei Töne müssten es sein. Es ist jedes Mal derselbe, dann rutscht einer.
  for (final (ab, lang, midi) in const [(0.6, 0.5, 43), (1.2, 0.25, 43), (1.5, 1.1, 43), (2.8, 0.5, 43), (3.4, 0.25, 43), (3.7, 1.3, 42), (15.4, 0.5, 43), (16.0, 0.25, 43), (16.3, 1.1, 43), (17.6, 0.5, 43), (18.2, 0.25, 43), (18.5, 1.7, 45)]) {
    brummt(ab, lang, midi);
  }
  // Schraubenzieher, klein. Schraubenzieher, groß. Zange. Die andere Zange.
  const wort = [
    [(1.06, 0.15), (1.0, 0.13), (0.96, 0.16), (0.9, 0.2), (0.0, 0.14), (0.84, 0.3)],
    [(1.06, 0.15), (1.0, 0.13), (0.96, 0.16), (0.9, 0.2), (0.0, 0.14), (1.12, 0.36)],
    [(1.05, 0.18), (0.86, 0.26)],
    [(1.0, 0.13), (1.08, 0.14), (1.0, 0.14), (1.02, 0.2), (0.82, 0.3)],
  ];
  for (final (k, t) in const [6.2, 8.4, 10.7, 12.3].indexed) {
    _rede(b, z, t, 98, wort[k], g: 0.2, rau: 0.25);
  }
  for (final (k, t) in const [21.6, 23.9, 26.0, 27.7].indexed) {
    _rede(b, z, t, 97, wort[(k + 1) % 4], g: 0.2, rau: 0.25);
  }
  // Etwas Kleines fällt sehr weit hinunter.
  b.mische(_schlag(0.2, const [(3300, 0.5, 0.05), (5100, 0.3, 0.03)]), _n(30.4), g: 0.14);
  b.mische(_schlag(0.5, const [(2900, 0.4, 0.12), (4700, 0.2, 0.08), (640, 0.3, 0.1)]), _n(31.6), g: 0.06);
  _rede(b, z, 32.4, 104, const [(0.9, 0.5)], g: 0.16, rau: 0.3);
  // Alles aus Blech, darum klingt alles nach Dose.
  b.filtere([() => Filter.glocke(310, 5, q: 2.2), () => Filter.glocke(740, 3, q: 2.5), () => Filter.tief(2600)]);
  return _inMono(b, -27);
}

/// Der Heizkessel von neunzehnhundertvierundfünfzig: Er brummt, er gluckst, er
/// tickt beim Warmwerden. Wenn keiner danebensitzt, wird er traurig.
Bus quelleKessel() {
  final n = _n(32), z = KlangZufall(5527), atem = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(40)], gleich: 1, huelle: (i) => 0.26 * (0.7 + 0.4 * atem.bei(i)));
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, x = 0.05 * (math.sin(zweiPi * 52 * s) + 0.5 * math.sin(zweiPi * 104 * s) + 0.22 * math.sin(zweiPi * 156 * s)) * (0.8 + 0.2 * math.sin(zweiPi * 0.25 * s));
    b.l[i] += x;
    b.r[i] += x;
  }
  for (final (ab, zahl) in const [(3.0, 6), (12.4, 4), (21.0, 8)]) {
    for (var k = 0; k < zahl; k++) {
      final p = Float64List(_n(0.2)), f = 170 + 120 * z.naechste();
      var ph = 0.0;
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate;
        ph += f * (1 + 3.4 * s) / musikRate;
        p[i] = math.sin(zweiPi * ph) * math.exp(-s / 0.05) * weich(s / 0.006);
      }
      b.mische(Probe.mono(p), _n(ab + 0.19 * k + 0.08 * z.naechste()), g: 0.15 * (0.5 + 0.5 * z.naechste()));
    }
  }
  for (var t = 0.7; t < 31; t += 0.8 + 2.2 * z.naechste()) {
    b.mische(_schlag(0.12, [(1250 + 900 * z.naechste(), 0.5, 0.025), (2700, 0.2, 0.015)]), _n(t), g: 0.06);
  }
  // Einmal seufzt er. Es ist nur der Druck.
  b.mische(_wisch(z, 1.6, Filter.band(1100, q: 1.2), ein: 0.5, tau: 0.4), _n(27.0), g: 0.09);
  return _inMono(b, -29);
}

/// Zwölf Leute, zwölf Löffel. Ein See, der sich freut.
Bus quelleLoeffel() {
  final n = _n(30), z = KlangZufall(5531), b = Bus(n);
  for (var k = 0; k < 74; k++) {
    final f = 2100 + 1500 * z.naechste(), t = 0.2 + 29.2 * z.naechste();
    b.mische(_schlag(0.3, [(f, 0.5, 0.06), (f * 1.58, 0.3, 0.04), (f * 0.42, 0.25, 0.035)]), _n(t), g: 0.05 + 0.10 * math.pow(z.naechste(), 2));
    // Manche schaben den Teller aus. Die anderen tun so, als hörten sie es nicht.
    if (k % 6 == 0) b.mische(_wisch(z, 0.4, Filter.band(3000, q: 2.4), ein: 0.12, tau: 0.08), _n(math.min(29.3, t + 0.05)), g: 0.06);
  }
  for (var k = 0; k < 9; k++) {
    b.mische(murmeln(z, 1.4 + 1.6 * z.naechste(), z.naechste() < 0.5 ? 112 + 30 * z.naechste() : 190 + 60 * z.naechste()), _n(26.5 * z.naechste()), g: 0.10);
  }
  _lachen(b, z, 9.2, 205, 0.10, 0);
  _lachen(b, z, 9.5, 150, 0.09, 0);
  _lachen(b, z, 23.4, 250, 0.08, 0, zahl: 6);
  return _inMono(b, -31);
}

/// Der Fahrstuhl fährt. Hinauf, „ping“, hinunter, „ping“. Er hat dreiundzwanzig
/// Jahre nachzuholen.
Bus quelleFahrstuhl() {
  final n = _n(40), z = KlangZufall(5533), b = Bus(n);
  void ping(double ab, double g) => b.mische(_schlag(2.6, const [(1318.5, 0.6, 1.4), (2637, 0.35, 0.9), (3990, 0.14, 0.4), (5310, 0.06, 0.2)]), _n(ab), g: g);
  void fahrt(double ab, double lang, {required bool hinauf}) {
    final p = Float64List(_n(lang)), rau = Filter.band(180, q: 0.8), kette = Filter.band(1700, q: 1.6);
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, an = weich(s / 0.9) * weich((lang - s) / 0.7), f = (hinauf ? 78 + 8 * an : 86 - 6 * an) * (0.6 + 0.4 * an);
      ph += f / musikRate;
      final x = z.rauschen();
      p[i] = an * (0.42 * math.sin(zweiPi * ph) + 0.2 * math.sin(2 * zweiPi * ph) + 0.1 * math.sin(3 * zweiPi * ph) + 0.5 * rau.schritt(x) + 0.16 * kette.schritt(x) * math.pow(0.5 + 0.5 * math.sin(zweiPi * 6.5 * s), 4));
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.2);
    b.mische(_schlag(0.4, const [(66, 0.9, 0.12), (205, 0.5, 0.08), (900, 0.15, 0.03)]), _n(ab), g: 0.2);
    b.mische(_schlag(0.4, const [(72, 0.9, 0.12), (220, 0.5, 0.08)]), _n(ab + lang - 0.35), g: 0.22);
  }

  fahrt(1.0, 7.4, hinauf: true);
  ping(8.7, 0.16);
  fahrt(12.4, 6.6, hinauf: false);
  ping(19.3, 0.17);
  fahrt(23.6, 7.8, hinauf: true);
  ping(31.7, 0.15);
  // Jemand drückt den Knopf noch einmal, einfach so.
  b.mische(_schlag(0.08, const [(1450, 0.6, 0.012), (520, 0.4, 0.02)]), _n(36.0), g: 0.12);
  ping(36.3, 0.11);
  return _inMono(b, -29);
}

/// Das Aquarium im Tagesraum: elf Fische, eine Pumpe, und jede Blase kommt an.
Bus quelleAquarium() {
  final n = _n(28), z = KlangZufall(5557);
  final b = _bett(n, z, [() => Filter.band(300, q: 0.7), () => Filter.tief(900)], gleich: 1, huelle: (i) => 0.05);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, x = 0.012 * (math.sin(zweiPi * 100 * s) + 0.6 * math.sin(zweiPi * 200 * s) + 0.3 * math.sin(zweiPi * 300 * s));
    b.l[i] += x;
    b.r[i] += x;
  }
  for (var t = 0.0; t < 27.7; t += 0.045 + 0.16 * math.pow(z.naechste(), 2)) {
    final p = Float64List(_n(0.09)), f = 380 + 900 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      ph += f * (1 + 6 * s) / musikRate;
      p[i] = math.sin(zweiPi * ph) * math.exp(-s / 0.014) * weich(s / 0.0015);
    }
    b.mische(Probe.mono(p), _n(t), g: 0.05 + 0.09 * z.naechste());
  }
  return _inMono(b, -33);
}

// --- „Einbruch rückwärts“: Omas Küche und das Haus, in das sie einsteigt -----------------

/// Omas Küche um Mitternacht: Der Kessel summt vor sich hin, zwei Nadeln stricken, die Wanduhr hat es eilig, und unter dem
/// Herd schnurrt jemand.
Bus atmoOmakueche() {
  final n = _n(48), z = KlangZufall(1641), glut = RingKurve(z, n, 7), kessel = RingKurve(z, n, 3);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(52)], gleich: 0.4, huelle: (i) => 0.05 * (0.8 + 0.3 * glut.bei(i)));
  // Der Kessel denkt ans Pfeifen, tut es aber nicht.
  b.addiere(_bett(n, z, [() => Filter.band(1500, q: 1.2), () => Filter.tief(3600)], gleich: 0.3, huelle: (i) => 0.03 * (0.4 + kessel.bei(i))));
  final innen = Bus(n);
  for (var k = 0; k < 72; k++) {
    innen.mische(_schlag(0.06, [(k.isEven ? 1720 : 1480, 0.5, 0.012), (3300, 0.2, 0.007), (420, 0.2, 0.016)]), _n(k * 48 / 72), g: 0.026, lage: -0.55);
  }
  // Stricken: drei Maschen, ein Zug am Faden. Zwischendurch wird gezählt, dann ist es still.
  for (final (ab, reihen) in const [(1.2, 9), (16.4, 11), (33.6, 10)]) {
    var t = ab;
    for (var r = 0; r < reihen; r++) {
      for (var m = 0; m < 3; m++) {
        innen.mische(_schlag(0.05, [(2650 + 300 * z.naechste(), 0.5, 0.016), (4300, 0.3, 0.01)]), _n(t), g: 0.03 * (0.6 + 0.4 * z.naechste()), lage: 0.4);
        t += 0.27 + 0.05 * z.naechste();
      }
      innen.mische(_wisch(z, 0.2, Filter.band(2300, q: 0.6), ein: 0.06, tau: 0.05), _n(t), g: 0.012, lage: 0.42);
      t += 0.3 + 0.12 * z.naechste();
    }
  }
  // Die Glut im Herd rutscht nach.
  for (final t in const [7.3, 21.9, 30.6, 44.2]) {
    for (var k = 0; k < 5; k++) {
      innen.mische(_schlag(0.05, [(900 + 1900 * z.naechste(), 0.5, 0.012)]), _n(t + 0.5 * z.naechste()), g: 0.05 * z.naechste(), lage: -0.2);
    }
  }
  // Der Kater. Er schnurrt ein und aus, und manchmal vergisst er es.
  for (final (ab, zuege) in const [(3.0, 5), (24.0, 7)]) {
    for (var k = 0; k < zuege * 2; k++) {
      final dauer = k.isEven ? 1.05 : 0.85, p = Float64List(_n(dauer)), f = Filter.tief(320), s = Schwinger();
      for (var i = 0; i < p.length; i++) {
        final u = i / p.length;
        p[i] = f.schritt((s.saege(k.isEven ? 26 : 23) + 0.5 * z.rauschen()) * (0.5 + 0.5 * z.naechste())) * math.pow(math.sin(math.pi * u), 0.7);
      }
      innen.mische(Probe.mono(p), _n(ab + 1.0 * k), g: 0.05, lage: 0.1);
    }
  }
  // Der Löffel, der Stuhl, und der Kessel, der ein Mal überkocht.
  for (final t in const [14.2, 14.45, 14.7, 14.98]) {
    innen.mische(_schlag(0.3, const [(2210, 0.5, 0.1), (3560, 0.3, 0.07)]), _n(t), g: 0.03, lage: 0.5);
  }
  innen.mische(_knarren(z, 0.3, 330), _n(31.8), g: 0.03, lage: 0.35);
  innen.mische(_wisch(z, 0.7, Filter.band(3400, q: 0.5), ein: 0.02, tau: 0.16), _n(39.0), g: 0.035, lage: -0.15);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 1642).hall(innen), 0.3);
  return _fertig(b, -34);
}

/// Das fremde Haus, zwei Uhr nachts. Die Standuhr geht für zwei. Oben schnarcht jemand, und einmal hört er damit auf.
Bus atmoSchlafhaus() {
  final n = _n(60), z = KlangZufall(1651), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(190), () => Filter.hoch(40)], gleich: 0.4, huelle: (i) => 0.055 * (0.8 + 0.3 * wind.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(560, q: 2.2), () => Filter.tief(1100)], gleich: 0.2, huelle: (i) => 0.04 * math.pow(wind.bei(i), 2)));
  final innen = Bus(n), oben = Bus(n);
  for (var k = 0; k < 40; k++) {
    final tick = k.isEven;
    innen.mische(_schlag(0.16, [(tick ? 640 : 520, 0.6, 0.03), (tick ? 1480 : 1210, 0.3, 0.014), (210, 0.4, 0.05)]), _n(1.5 * k), g: 0.05, lage: -0.4);
  }
  // Fünf Züge, dann nichts. Dann die Matratze. Dann, zur allgemeinen Erleichterung, wieder.
  for (final t in const [2.0, 6.4, 10.9, 15.2, 19.7, 31.5, 36.0, 40.3, 44.9, 49.2, 53.6]) {
    final p = Float64List(_n(1.7)), s = Schwinger(), nase = Filter.band(410, q: 1.5), rachen = Filter.band(190, q: 1.3), stockt = t == 19.7;
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(50 * (1 + 0.14 * math.sin(math.pi * u))) * (0.6 + 0.4 * z.rauschen()) + 0.2 * z.rauschen();
      p[i] = stockt && u > 0.55 ? p[i] : (rachen.schritt(x) + 0.55 * nase.schritt(x)) * math.pow(math.sin(math.pi * math.min(1, u * 1.15)).abs(), 1.4);
    }
    final q = Probe.mono(p);
    oben.mische(q, _n(t), g: 0.13, lage: 0.55);
    if (!stockt) {
      oben.mische(_pfiff(0.8, 1150, 860, triller: 5, hub: 0.02, a: 0.4), _n(t + 2.1), g: 0.014, lage: 0.55);
      oben.mische(_wisch(z, 0.9, Filter.band(1000, q: 0.7), ein: 0.25, tau: 0.25), _n(t + 2.0), g: 0.05, lage: 0.55);
    }
  }
  oben.mische(_knarren(z, 0.5, 260), _n(23.6), g: 0.07, lage: 0.5);
  oben.mische(_schlag(0.5, const [(102, 0.8, 0.16), (149, 0.4, 0.11)]), _n(24.3), g: 0.1, lage: 0.5);
  oben.mische(_wisch(z, 0.8, Filter.band(700, q: 0.5), ein: 0.2, tau: 0.2), _n(24.5), g: 0.09, lage: 0.55);
  oben.filtere([() => Filter.tief(1500)]);
  // Holz, das sich setzt, ein Rohr, und ein Zweig, der ans Fenster will.
  for (final (t, f, lage) in const [(8.4, 330.0, 0.1), (28.2, 270.0, -0.6), (47.3, 390.0, 0.3)]) {
    innen.mische(_knarren(z, 0.2, f), _n(t), g: 0.035, lage: lage);
  }
  innen.mische(_schlag(0.7, const [(590, 0.4, 0.16), (1630, 0.2, 0.09)]), _n(13.1), g: 0.04, lage: 0.7);
  for (final t in const [34.2, 34.5, 34.62, 35.4]) {
    innen.mische(_schlag(0.05, const [(2400, 0.4, 0.012), (3900, 0.2, 0.008)]), _n(t), g: 0.03, lage: -0.8);
  }
  b.addiere(innen, 0.9);
  b.addiere(oben, 0.9);
  b.addiere(Raum.neu(1.6, vor: 0.02, dumpf: 0.5, samen: 1652).hall(innen..addiere(oben, 0.8)), 0.45);
  return _fertig(b, -34);
}
