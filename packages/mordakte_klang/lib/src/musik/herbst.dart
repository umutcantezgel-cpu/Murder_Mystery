part of 'atmosphaeren.dart';

// Das Stadtmuseum an einem Samstag im Oktober: Das Dach hat ein Loch, neun Eimer
// haben neun Töne, und im Hof wohnt ein Igel unter dem Lieferwagen.

/// Ein Tropfen fällt in einen Eimer, in dem schon etwas steht. Je voller, desto
/// höher das „Plitsch“; der Eimer selbst klingt immer gleich.
void _eimertropfen(Bus b, KlangZufall z, double ab, double f, double g, double lage, {double blech = 1}) {
  final p = Float64List(_n(0.75));
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    if (t < 0.004) p[i] += 0.3 * z.rauschen() * (1 - t / 0.004);
    if (t > 0.016) {
      final u = t - 0.016;
      ph += f * (1 + 0.5 * (1 - math.exp(-u / 0.028))) / musikRate;
      p[i] += math.sin(zweiPi * ph) * math.exp(-u / 0.07) * weich(u / 0.002);
    }
  }
  for (final (v, a, t60) in const [(1.5, 0.16, 0.5), (2.76, 0.1, 0.34), (5.4, 0.05, 0.16)]) {
    mode(p, f * v, a * blech, t60, ab: _n(0.02));
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0004, aus: 0.06);
  b.mische(q, _n(ab), g: g, lage: lage);
}

/// Trockene und nasse Blätter, die eine Weile unterwegs sind.
void _blatt(Bus b, KlangZufall z, double ab, double g, double von, double nach, {int hopser = 7}) {
  var t = ab;
  for (var k = 0; k < hopser; k++) {
    final u = k / hopser;
    b.mische(_wisch(z, 0.09, Filter.band(2300 + 2200 * z.naechste(), q: 1.0), ein: 0.003, tau: 0.018), _n(t), g: g * (1 - 0.6 * u) * (0.6 + 0.4 * z.naechste()), lage: von + (nach - von) * u);
    t += 0.05 + 0.13 * z.naechste();
  }
}

/// Das Museum am Tag: hohe Räume, höfliche Schritte, sehr leise Meinungen. Aus
/// einem Saal kommt das Ticken, aus einem anderen tropft es.
Bus atmoMuseumtag() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(2201), zug = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(48), () => Filter.glocke(96, 3, q: 1.4)], gleich: 0.4, huelle: (i) => 0.16 * (0.75 + 0.3 * zug.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(820, q: 0.6), () => Filter.tief(2200)], gleich: 0.15, huelle: (i) => 0.03 + 0.05 * math.pow(zug.bei(i + n ~/ 3), 2)));
  final nass = Bus(n);
  for (final (f, takt, ab, lage, g) in const [(300.0, 1.0, 0.0, 0.35, 0.10), (238.0, 1.0, 0.31, 0.6, 0.07), (520.0, 2.0, 0.17, 0.1, 0.028)]) {
    final tick = uhrtick(f, 0.3, 0.7, z), tack = uhrtick(f * 0.84, 0.3, 0.6, z);
    for (var i = 0; i < (dauer * takt).round(); i++) {
      nass.mische(i.isEven ? tick : tack, _n((ab + i) / takt), g: g, lage: lage);
    }
  }
  // Besuch. Er geht so, wie man in Museen geht: drei Schritte, stehen, nicken.
  for (final (ab, zahl, von, bis) in const [(1.8, 5, -0.8, -0.5), (6.6, 4, -0.5, -0.2), (17.2, 7, 0.7, 0.2), (28.4, 4, 0.2, 0.0), (35.0, 6, -0.7, -0.2), (47.6, 8, 0.1, 0.8)]) {
    _gehen(nass, z, ab: ab, zahl: zahl, takt: 0.68, von: von, bis: bis, g: 0.075);
  }
  for (final (ab, lang, f, lage) in const [(9.6, 2.6, 190.0, -0.35), (12.6, 1.8, 118.0, -0.25), (23.0, 3.2, 215.0, 0.5), (40.2, 2.4, 125.0, -0.4), (43.2, 1.6, 200.0, -0.3)]) {
    nass.mische(murmeln(z, lang, f), _n(ab), g: 0.075, lage: lage);
  }
  // Jemand liest das Schild, findet es unfreiwillig komisch und reißt sich zusammen.
  _lachen(nass, z, 25.9, 260, 0.022, 0.5, zahl: 2);
  // Parkett.
  nass.mische(_knarren(z, 0.7, 290), _n(20.6), g: 0.05, lage: 0.3);
  nass.mische(_knarren(z, 0.9, 240), _n(38.0), g: 0.045, lage: -0.3);
  // Weit weg, in der Halle.
  for (final (ab, f) in const [(4.2, 392.0), (11.4, 440.0), (15.8, 330.0), (22.1, 392.0), (30.6, 523.0), (33.4, 440.0), (45.8, 349.0), (53.0, 392.0)]) {
    _eimertropfen(nass, z, ab, f * 1.5, 0.028, -0.6);
  }
  nass.filtere([() => Filter.tief(3400)]);
  b.addiere(nass, 0.8);
  b.addiere(Raum.saal().hall(nass), 1.9);
  return _fertig(b, -32);
}

/// Saal vier. Über der Leiter ist der Himmel offen, darunter steht ein Eimer, der
/// immer auf die Zwei tropft, und auf zwölf Klappstühlen wird gewartet.
Bus atmoSaalvier() {
  const dauer = 54.0;
  final n = _n(dauer), z = KlangZufall(2207), boe = RingKurve(z, n, 8), blatt = RingKurve(z, n, 40);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(48)], gleich: 0.35, huelle: (i) => 0.11 * (0.75 + 0.3 * boe.bei(i)));
  // Der Himmel, durch ein Loch so groß wie ein Klavier.
  b.addiere(_bett(n, z, [() => Filter.band(610, q: 1.1), () => Filter.tief(2600)], gleich: 0.6, huelle: (i) => 0.13 * math.pow(boe.bei(i), 1.8)));
  b.addiere(_bett(n, z, [() => Filter.band(3300, q: 0.5)], gleich: 0.5, huelle: (i) => 0.022 * boe.bei(i) * blatt.bei(i)));
  final nah = Bus(n);
  // Drei Viertel zu 0,45 Sekunden: eins, plitsch, drei. Manchmal setzt er aus.
  for (var takt = 0; takt < 40; takt++) {
    if (const {6, 7, 15, 22, 23, 24, 31, 38}.contains(takt)) continue;
    _eimertropfen(nah, z, 1.35 * takt + 0.45, takt % 4 == 3 ? 523 : 587, 0.05 * (0.8 + 0.4 * z.naechste()), -0.7);
  }
  // Klappstühle. Jeder hat etwas zu sagen, wenn man sich anlehnt.
  for (final (ab, f, lage) in const [(3.1, 520.0, -0.1), (14.8, 610.0, 0.25), (26.2, 480.0, -0.3), (41.7, 560.0, 0.4)]) {
    nah.mische(_knarren(z, 0.35, f), _n(ab), g: 0.08, lage: lage);
    nah.mische(_schlag(0.12, const [(420, 1, 0.03), (1300, 0.4, 0.02)]), _n(ab + 0.3), g: 0.05, lage: lage);
  }
  // Leise Meinungen, ein Fächer, ein Katalog, eine Hand vor einem Telefon.
  for (final (ab, lang, f, lage) in const [(5.2, 3.4, 196.0, 0.3), (9.2, 1.4, 112.0, -0.2), (18.4, 2.8, 122.0, 0.4), (29.0, 3.6, 205.0, 0.6), (35.6, 1.8, 180.0, -0.15), (46.2, 3.0, 208.0, 0.6)]) {
    nah.mische(murmeln(z, lang, f), _n(ab), g: 0.06, lage: lage);
  }
  for (final ab in const [11.6, 33.0]) {
    for (var k = 0; k < 9; k++) {
      nah.mische(_wisch(z, 0.16, Filter.band(1250 + 150.0 * (k % 2), q: 0.6), ein: 0.06, tau: 0.03), _n(ab + 0.21 * k), g: 0.05, lage: -0.25);
    }
  }
  for (final ab in const [21.4, 44.0]) {
    nah.mische(_wisch(z, 0.32, Filter.band(3100, q: 0.6), ein: 0.12, tau: 0.06), _n(ab), g: 0.06, lage: 0.2);
  }
  // Einer hustet so, wie man vor Bildern hustet.
  nah.mische(_wisch(z, 0.13, Filter.band(850, q: 1.0), ein: 0.008, tau: 0.03), _n(38.8), g: 0.09, lage: 0.1);
  nah.mische(_wisch(z, 0.12, Filter.band(780, q: 1.0), ein: 0.008, tau: 0.03), _n(39.05), g: 0.07, lage: 0.1);
  // Ein Blatt kommt durch das Dach. Es hat keine Karte gelöst.
  _blatt(nah, z, 50.2, 0.035, -0.7, -0.4, hopser: 5);
  b.addiere(nah, 0.9);
  b.addiere(Raum.saal().hall(nah), 1.1);
  return _fertig(b, -32);
}

/// Der Lieferhof am Abend: nasses Laub, zwei Laternen, ein Ahorn, der sich Zeit
/// lässt. Unter dem Lieferwagen ohne Räder schnauft jemand.
Bus atmoHerbsthof() {
  const dauer = 58.0;
  final n = _n(dauer), z = KlangZufall(2213), wind = RingKurve(z, n, 9), blatt = RingKurve(z, n, 52);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(60)], gleich: 0.35, huelle: (i) => 0.1 * (0.55 + 0.6 * wind.bei(i)));
  // Die Krone ist noch halb voll.
  b.addiere(_bett(n, z, [() => Filter.band(2300, q: 0.4), () => Filter.tief(6400)], gleich: 0.2, huelle: (i) => 0.13 * math.pow(wind.bei(i), 1.6) * (0.4 + 0.6 * blatt.bei(i))));
  // Zwei Laternen summen, jede für sich.
  for (var i = 0; i < n; i++) {
    final s = i / musikRate;
    b.l[i] += 0.0022 * (math.sin(zweiPi * 100 * s) + 0.4 * math.sin(zweiPi * 300 * s));
    b.r[i] += 0.0018 * (math.sin(zweiPi * 100 * s + 1) + 0.5 * math.sin(zweiPi * 200 * s));
  }
  final nah = Bus(n), weit = Bus(n);
  for (final (ab, von, nach, h) in const [(2.6, -0.5, 0.1, 9), (10.4, 0.6, 0.2, 6), (17.8, -0.2, 0.5, 11), (27.0, 0.3, -0.4, 7), (36.2, -0.7, -0.1, 10), (49.4, 0.2, 0.7, 8)]) {
    _blatt(nah, z, ab, 0.06, von, nach, hopser: h);
  }
  // Es tropft vom Ast ins Laub, unregelmäßig.
  for (var t = 1.2; t < dauer - 0.5; t += 0.9 + 2.6 * z.naechste()) {
    nah.mische(_schlag(0.06, [(900 + 500 * z.naechste(), 1, 0.014), (2600, 0.5, 0.008)]), _n(t), g: 0.035 * (0.5 + 0.5 * z.naechste()), lage: 1.4 * z.naechste() - 0.7);
  }
  // Der Igel. Er sucht etwas und findet es ohne Eile.
  for (final (ab, mal) in const [(7.2, 6), (22.4, 8), (41.8, 7)]) {
    for (var k = 0; k < mal; k++) {
      nah.mische(_wisch(z, 0.1, Filter.band(1500 + 500 * z.naechste(), q: 1.6), ein: 0.03, tau: 0.02), _n(ab + 0.27 * k + 0.05 * z.naechste()), g: 0.05, lage: -0.55);
    }
    _blatt(nah, z, ab + 0.27 * mal, 0.045, -0.6, -0.45, hopser: 6);
  }
  // Die Stadt: ein Turm, der Viertel schlägt, ein Zug, ein letzter Bus.
  for (final (ab, f) in const [(31.0, 392.0), (32.3, 330.0)]) {
    weit.mische(_schlag(3.6, [(f, 1, 2.6), (f * 2.0, 0.5, 1.7), (f * 2.42, 0.42, 1.3), (f * 3.02, 0.25, 0.8)]), _n(ab), g: 0.03, lage: 0.5);
  }
  _auto(weit, z, 45.0, tempo: 0.7, laut: 0.045);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(1.1, vor: 0.05, dumpf: 0.7, samen: 2214).hall(weit..addiere(nah, 0.3)), 0.5);
  return _fertig(b, -33);
}

/// Neun Eimer in der Halle, und jeder hat einen anderen Ton. Zusammen sind sie
/// ein sehr langsames Lied. Acht kennen „Das Reh am Bach“, der neunte ist neu.
Bus quelleNeuneimer() {
  // C D E F G A H C, so voll, wie sie gerade sind.
  const lied = [67, 69, 67, 64, 60, 62, 64, 65, 64, 67, 69, 71, 72, 69, 67, 65, 62, 60];
  const schritt = 1.15;
  final dauer = schritt * (lied.length + 4), n = _n(dauer), z = KlangZufall(2219), b = Bus(n);
  for (final (k, m) in lied.indexed) {
    _eimertropfen(b, z, 0.2 + schritt * k + 0.12 * z.naechste(), frequenz(m), 0.5 * (0.7 + 0.3 * z.naechste()), 0, blech: 1.3);
  }
  // Der Neue. Er liegt einen Viertelton daneben und tropft, wann er will.
  for (final ab in const [4.4, 11.3, 15.9, 22.6]) {
    _eimertropfen(b, z, ab, frequenz(66) * 1.03, 0.3, 0, blech: 1.6);
  }
  b.addiere(Raum.saal().hall(b), 0.6);
  return _inMono(b, -31);
}

/// Die Direktion: Eine Feder unterschreibt. Dann blättert jemand um, und sie
/// unterschreibt wieder. Gelesen wird dazwischen nicht.
Bus quelleFuellfeder() {
  final n = _n(24), z = KlangZufall(2227), b = Bus(n);
  void strich(double ab, double lang, double g) {
    final p = Float64List(_n(lang)), f = Filter.band(3600 + 900 * z.naechste(), q: 1.1), h = Filter.band(1700, q: 0.8), w = 7 + 5 * z.naechste();
    for (var i = 0; i < p.length; i++) {
      final t = i / musikRate, u = t / lang, x = z.rauschen();
      p[i] = (f.schritt(x) + 0.35 * h.schritt(x)) * (0.45 + 0.55 * math.sin(zweiPi * w * t).abs()) * math.pow(math.sin(math.pi * u), 0.4);
    }
    b.mische(Probe.mono(p), _n(ab), g: g);
  }

  for (final ab in const [0.6, 4.9, 8.8, 13.6, 17.4, 20.9]) {
    strich(ab, 0.34, 0.3);
    strich(ab + 0.4, 0.62, 0.34);
    strich(ab + 1.1, 0.26, 0.3);
    // Der Punkt.
    b.mische(_schlag(0.05, const [(1900, 1, 0.012), (4100, 0.5, 0.006)]), _n(ab + 1.45), g: 0.12);
    // Und umblättern.
    b.mische(_wisch(z, 0.42, Filter.band(2700, q: 0.5), ein: 0.16, tau: 0.08), _n(ab + 2.0), g: 0.2);
    b.mische(_wisch(z, 0.14, Filter.band(1500, q: 0.6), ein: 0.01, tau: 0.03), _n(ab + 2.34), g: 0.16);
  }
  return _inMono(b, -34);
}
