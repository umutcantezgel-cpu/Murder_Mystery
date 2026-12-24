part of 'atmosphaeren.dart';

// Das Haus am Hang am Martinstag: Seit vier Uhr schneit es, seit sieben kommt keiner
// mehr weg, und in den Rohren hinter der Wand steckt etwas, das Luft holt.

/// Schnee fällt vom Dach oder vom Ast, dumpf und ohne Entschuldigung.
void _schneerutscht(Bus b, KlangZufall z, double ab, double g, double lage) {
  final p = Float64List(_n(1.5)), rutsch = Filter.band(850, q: 0.5), dumpf = Filter.tief(210);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    p[i] = 0.35 * rutsch.schritt(x) * weich(s / 0.4) * weich((0.72 - s) / 0.14);
    if (s > 0.68) p[i] += 2.6 * dumpf.schritt(x) * math.exp(-(s - 0.68) / 0.09) * weich((s - 0.68) / 0.004);
  }
  final q = Probe.mono(p);
  kanten(q, aus: 0.1);
  b.mische(q, _n(ab), g: g, lage: lage);
}

/// Filzpantoffeln: Sie heben sich nicht, sie nehmen den Boden mit.
void _pantoffeln(Bus b, KlangZufall z, double ab, int zahl, double g, double von, double nach, {double takt = 0.7, bool stock = false}) {
  for (var k = 0; k < zahl; k++) {
    final lage = von + (nach - von) * k / zahl, t = ab + takt * k + 0.05 * z.naechste();
    b.mische(_wisch(z, 0.34, Filter.band(1150 + 250 * z.naechste(), q: 0.6), ein: 0.12, tau: 0.05), _n(t), g: g * (0.8 + 0.3 * z.naechste()), lage: lage);
    if (stock && k.isOdd) b.mische(_schlag(0.12, const [(225, 0.8, 0.05), (640, 0.35, 0.025)]), _n(t + 0.28), g: 0.9 * g, lage: lage);
  }
}

/// Der Heizkörper dehnt sich aus. Er war im Sommer kleiner.
void _heizt(Bus b, KlangZufall z, double ab, double g, double lage, {int mal = 5}) {
  var t = ab;
  for (var k = 0; k < mal; k++) {
    final f = 980 + 260 * z.naechste();
    b.mische(_schlag(0.3, [(f, 1, 0.07), (2.3 * f, 0.5, 0.05), (4.1 * f, 0.2, 0.03)]), _n(t), g: g * (0.5 + 0.5 * z.naechste()), lage: lage);
    t += 0.16 + 0.5 * z.naechste() * (1 + 0.4 * k);
  }
}

/// Das Haus am Hang, eingeschneit. Draußen ist nichts, und das hört man: Der Schnee
/// schluckt den Berg. Drinnen arbeiten die Heizkörper, und auf Station drei sind alle
/// genau so lange leise, wie jemand hinhört.
Bus atmoMartinshaus() {
  const dauer = 60.0;
  final n = _n(dauer), z = KlangZufall(2311), wind = RingKurve(z, n, 7), haus = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(210), () => Filter.hoch(42)], gleich: 0.45, huelle: (i) => 0.075 * (0.75 + 0.3 * haus.bei(i)));
  // Flocken am Fenster: kein Rauschen, eher das Gegenteil davon.
  b.addiere(_bett(n, z, [() => Filter.hoch(3600), () => Filter.tief(7600)], gleich: 0.1, huelle: (i) => 0.009 * (0.3 + wind.bei(i))));
  b.addiere(_bett(n, z, [() => Filter.band(330, q: 2.2)], gleich: 0.2, huelle: (i) => 0.05 * math.pow(wind.bei(i), 2.0)));
  final innen = Bus(n), fern = Bus(n);
  // Die Standuhr geht elf Minuten nach und lässt sich auch beim Ticken Zeit.
  for (var k = 0; k * 1.2 < dauer - 0.1; k++) {
    final h = k.isEven;
    innen.mische(_schlag(0.16, [(h ? 520 : 455, 0.7, 0.03), (h ? 1480 : 1330, 0.45, 0.018), (150, 0.4, 0.05)]), _n(1.2 * k), g: 0.03, lage: 0.4);
  }
  for (final (ab, m, lage) in const [(4.2, 6, -0.7), (19.6, 4, 0.65), (37.8, 7, -0.6), (52.0, 4, 0.7)]) {
    _heizt(innen, z, ab, 0.03, lage, mal: m);
  }
  _pantoffeln(innen, z, 10.4, 9, 0.05, 0.7, -0.1, stock: true);
  _pantoffeln(innen, z, 44.0, 8, 0.045, -0.6, 0.3);
  // Zwölf reden hinter einer Tür, und dann nicht mehr. Dann einer, der noch nicht fertig war.
  for (final (ab, lang, hoch) in const [(23.0, 5.4, 118.0), (23.6, 4.8, 205.0), (24.4, 4.0, 152.0)]) {
    fern.mische(murmeln(z, lang, hoch), _n(ab), g: 0.13, lage: 0.15);
  }
  _rede(fern, z, 29.6, 132, const [(1.0, 0.16), (0.9, 0.22)], g: 0.05);
  // Jemand übt das Laternenlied und lässt das Ende weg.
  for (final (t, m) in const [(32.0, 57), (32.42, 62), (33.0, 62), (33.3, 66), (33.7, 62), (34.0, 66), (34.4, 69)]) {
    fern.mische(filzklavier(frequenz(m), 0.6, 0.34, z), _n(t), g: 0.3, lage: -0.35);
  }
  // Ein Wasserhahn, ein Deckel, eine Tür mit Filz.
  fern.mische(_schlag(0.3, const [(640, 0.6, 0.07), (1720, 0.4, 0.04)]), _n(16.2), g: 0.05, lage: 0.6);
  fern.mische(_wisch(z, 0.8, Filter.band(420, q: 0.6), ein: 0.3, tau: 0.2), _n(41.0), g: 0.08, lage: -0.7);
  fern.mische(_schlag(0.3, const [(96, 1, 0.1), (240, 0.5, 0.05)]), _n(41.9), g: 0.07, lage: -0.7);
  // In der Wand holt etwas Luft.
  for (final ab in const [7.0, 27.4, 48.6]) {
    fern.mische(_wisch(z, 2.6, Filter.band(147, q: 9), ein: 1.1, tau: 0.6), _n(ab), g: 0.5, lage: -0.2);
  }
  fern.filtere([() => Filter.tief(1250)]);
  final draussen = Bus(n);
  _schneerutscht(draussen, z, 14.0, 0.2, 0.8);
  _schneerutscht(draussen, z, 55.6, 0.16, -0.8);
  draussen.filtere([() => Filter.tief(700)]);
  b.addiere(innen, 0.9);
  b.addiere(fern, 0.9);
  b.addiere(draussen, 0.8);
  b.addiere(Raum.neu(1.5, vor: 0.02, dumpf: 0.5, samen: 2312).hall(innen..addiere(fern, 1.1)), 0.4);
  return _fertig(b, -34);
}

/// Der Rohrkeller: vier Messingrohre, die eine Meinung haben. Drei davon rauschen nur,
/// das vierte holt Luft und kommt bis zu einer Stelle, und dann nicht weiter.
Bus atmoRohrgang() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(2317);
  final b = _bett(n, z, [() => Filter.tief(160), () => Filter.hoch(38)], gleich: 0.3, huelle: (i) => 0.12);
  // Der Kompressor nebenan, der eigentlich Feierabend hat.
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, x = 0.006 * (math.sin(zweiPi * 50 * s) + 0.7 * math.sin(zweiPi * 100 * s) + 0.25 * math.sin(zweiPi * 150 * s));
    b.l[i] += 0.7 * x;
    b.r[i] += x;
  }
  final rohre = Bus(n);
  for (final (f, a, zug, versatz, lage) in const [(98.0, 0.8, 4, 0.0, -0.75), (147.0, 0.5, 5, 0.3, -0.25), (131.0, 0.55, 3, 0.7, 0.75)]) {
    final p = Float64List(n), rohr = Filter.band(f, q: 24), ober = Filter.band(3 * f, q: 18);
    final rausch = [for (var i = 0; i < n; i++) z.rauschen()];
    for (var runde = 0; runde < 2; runde++) {
      for (var i = 0; i < n; i++) {
        final h = math.pow(0.5 + 0.5 * math.sin(zweiPi * (zug * i / n + versatz)), 2);
        p[i] = a * (0.2 + 0.8 * h) * (rohr.schritt(rausch[i]) + 0.3 * ober.schritt(rausch[i]));
      }
    }
    rohre.mische(Probe.mono(p), 0, g: 1.0, lage: lage);
  }
  // Das vierte. Ein, und noch ein bisschen, und dann stößt es an.
  for (final ab in const [3.0, 14.2, 25.4, 36.6, 47.8]) {
    final p = Float64List(_n(5.6)), rohr = Filter.band(220, q: 14), luft = Filter.band(900, q: 1.2);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, x = z.rauschen();
      final h = s < 3.1 ? math.pow(weich(s / 3.1), 1.6) : math.exp(-(s - 3.1) / 0.5);
      p[i] = h * (1.3 * rohr.schritt(x) + 0.16 * luft.schritt(x));
    }
    rohre.mische(Probe.mono(p), _n(ab), g: 1.0, lage: 0.25);
    for (final (dt, a) in const [(3.08, 1.0), (3.34, 0.45), (3.5, 0.2)]) {
      rohre.mische(_schlag(0.7, const [(690, 1, 0.24), (1540, 0.5, 0.14), (260, 0.6, 0.08)]), _n(ab + dt), g: 0.06 * a, lage: 0.25);
    }
  }
  final keller = Bus(n);
  for (final (ab, f) in const [(6.4, 1250.0), (18.8, 1420.0), (21.0, 1180.0), (33.7, 1330.0), (44.9, 1250.0), (53.1, 1500.0)]) {
    keller.mische(_schlag(0.2, [(f, 1, 0.05), (1.6 * f, 0.4, 0.03)]), _n(ab), g: 0.03, lage: 1.6 * z.naechste() - 0.8);
  }
  _heizt(keller, z, 30.0, 0.025, -0.8, mal: 4);
  b.addiere(rohre, 0.85);
  b.addiere(keller, 1);
  b.addiere(Raum.neu(2.1, vor: 0.02, dumpf: 0.55, samen: 2318).hall(rohre..addiere(keller, 1.6)), 0.4);
  return _fertig(b, -34);
}

/// Halb acht am Morgen danach. Der Schnee liegt so hoch wie die Klingel, der Himmel ist
/// fertig, und drinnen singt ein Haus, das es sich dreizehn Jahre lang verkniffen hat.
Bus atmoSchneemorgen() {
  const dauer = 58.0;
  final n = _n(dauer), z = KlangZufall(2323), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(50)], gleich: 0.35, huelle: (i) => 0.05 * (0.7 + 0.4 * wind.bei(i)));
  final nah = Bus(n), weit = Bus(n), haus = Bus(n);
  // Es taut an genau einer Stelle, über der Tür.
  for (var t = 0.8; t < dauer - 0.4; t += 1.1 + 1.0 * z.naechste()) {
    nah.mische(_schlag(0.09, [(1500 + 300 * z.naechste(), 1, 0.02), (3300, 0.4, 0.01)]), _n(t), g: 0.03 * (0.5 + 0.5 * z.naechste()), lage: 0.3);
  }
  // Eine Meise prüft, ob schon Frühling ist. Ein Spatz weiß es besser.
  for (final (ab, lage) in const [(5.0, -0.6), (21.4, 0.5), (39.0, -0.5)]) {
    for (var k = 0; k < 4; k++) {
      nah.mische(_pfiff(0.13, frequenz(102), frequenz(102), a: 0.5), _n(ab + 0.42 * k), g: 0.028, lage: lage);
      nah.mische(_pfiff(0.17, frequenz(98), frequenz(98), a: 0.5), _n(ab + 0.42 * k + 0.19), g: 0.024, lage: lage);
    }
  }
  _spatzen(nah, z, 12.6, 3.2, 0.03, 0.7);
  _spatzen(nah, z, 46.2, 2.6, 0.028, 0.65);
  _schneerutscht(nah, z, 17.2, 0.22, -0.7);
  _schneerutscht(nah, z, 33.6, 0.18, 0.55);
  // Jemand schippt. Es ist nicht der mit den zwei linken Händen.
  for (final (ab, mal) in const [(8.4, 4), (26.0, 5), (51.0, 3)]) {
    for (var k = 0; k < mal; k++) {
      nah.mische(_wisch(z, 0.5, Filter.band(1900, q: 0.5), ein: 0.12, tau: 0.12), _n(ab + 1.35 * k), g: 0.07, lage: -0.35);
      nah.mische(_schlag(0.2, const [(1420, 0.5, 0.04), (3100, 0.3, 0.03)]), _n(ab + 1.35 * k + 0.02), g: 0.02, lage: -0.35);
      nah.mische(_wisch(z, 0.3, Filter.tief(420), ein: 0.01, tau: 0.07), _n(ab + 1.35 * k + 0.72), g: 0.22, lage: -0.5);
    }
  }
  // Unten auf der Straße der Räumdienst, sehr weit weg und sehr zuversichtlich.
  _auto(weit, z, 41.0, tempo: 0.45, laut: 0.05);
  weit.mische(_schlag(3.0, const [(523, 1, 2.2), (1046, 0.4, 1.4), (1265, 0.3, 1.1)]), _n(29.0), g: 0.025, lage: -0.5);
  // Und durch die Scheibe: Löffel, Stimmen, ein Klavier, dessen A nicht mehr klirrt.
  for (var k = 0; k < 6; k++) {
    final lang = 2.4 + 2.4 * z.naechste();
    haus.mische(murmeln(z, lang, const [120.0, 210.0, 160.0][k % 3]), _n((dauer - 1 - lang) * z.naechste()), g: 0.11, lage: 0.35);
  }
  for (var k = 0; k < 16; k++) {
    haus.mische(_schlag(0.2, [(2600 + 1100 * z.naechste(), 1, 0.08), (5200, 0.4, 0.04)]), _n((dauer - 1) * z.naechste()), g: 0.05, lage: 0.4);
  }
  for (final (t, m) in const [(36.0, 57), (36.4, 62), (37.0, 62), (37.3, 66), (37.7, 62), (38.0, 66), (38.4, 69), (39.4, 66), (40.0, 62), (40.4, 64), (40.8, 64), (41.1, 64), (41.5, 64), (41.8, 66), (42.1, 64), (42.5, 62)]) {
    haus.mische(filzklavier(frequenz(m), 0.8, 0.4, z), _n(t), g: 0.42, lage: 0.4);
  }
  _lachen(haus, z, 43.6, 250, 0.1, 0.4);
  haus.filtere([() => Filter.tief(950), () => Filter.tief(1700)]);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.9);
  b.addiere(haus, 0.95);
  // Schnee gibt kaum etwas zurück.
  b.addiere(Raum.neu(0.5, vor: 0.02, dumpf: 0.85, samen: 2324).hall(nah..addiere(weit, 0.5)), 0.2);
  return _fertig(b, -34);
}

/// Rohr vier hinter dem Klavier: ein Atemzug, ein Anstoßen, eine Pause. Es wartet
/// seit dreizehn Jahren und ist nicht beleidigt.
Bus quelleRohratem() {
  final n = _n(26), z = KlangZufall(2329), b = Bus(n);
  for (final (ab, bis) in const [(0.8, 3.2), (9.6, 2.7), (17.8, 3.4)]) {
    final p = Float64List(_n(6.2)), rohr = Filter.band(110, q: 11), ober = Filter.band(330, q: 9), luft = Filter.band(760, q: 0.9);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, x = z.rauschen();
      final h = s < bis ? math.pow(weich(s / bis), 1.5) : math.exp(-(s - bis) / 0.7);
      p[i] = h * (1.4 * rohr.schritt(x) + 0.7 * ober.schritt(x) + 0.12 * luft.schritt(x));
    }
    final q = Probe.mono(p);
    kanten(q, aus: 0.3);
    b.mische(q, _n(ab), g: 1.1);
    for (final (dt, a) in const [(0.0, 1.0), (0.21, 0.5), (0.36, 0.25)]) {
      b.mische(_schlag(0.6, const [(655, 1, 0.2), (1480, 0.5, 0.12), (230, 0.7, 0.07)]), _n(ab + bis + dt), g: 0.14 * a);
    }
    // Und eine Saite antwortet, weil sie nichts dafür kann.
    b.mische(_schlag(2.6, const [(110, 1, 1.9), (220, 0.4, 1.4), (330, 0.2, 1.0)]), _n(ab + bis + 0.02), g: 0.05);
  }
  b.addiere(Raum.neu(1.3, vor: 0.015, dumpf: 0.6, samen: 2330).hall(b), 0.35);
  return _inMono(b, -32);
}

/// Die Standuhr am Eingang. Sie geht elf Minuten nach, seit dreizehn Jahren, und
/// einmal in der Runde nimmt sie Anlauf und lässt es dann doch.
Bus quelleLahmuhr() {
  const takt = 1.2, mal = 20;
  final n = _n(takt * mal), z = KlangZufall(2333), b = Bus(n);
  for (var k = 0; k < mal; k++) {
    final h = k.isEven, a = 0.9 + 0.2 * z.naechste();
    b.mische(_schlag(0.3, [(h ? 505 : 440, 0.8, 0.045), (h ? 1460 : 1310, 0.5, 0.022), (132, 0.7, 0.09), (2900, 0.2, 0.01)]), _n(takt * k + 0.02), g: 0.24 * a);
    b.mische(_schlag(0.1, const [(1900, 0.5, 0.014)]), _n(takt * k + 0.09), g: 0.06 * a);
  }
  // Das Schlagwerk hebt den Hammer. Der Hammer sieht auf die Uhr.
  for (var k = 0; k < 9; k++) {
    b.mische(_schlag(0.08, [(1050 + 160 * z.naechste(), 1, 0.018), (2500, 0.5, 0.01)]), _n(13.3 + 0.075 * k), g: 0.07);
  }
  b.mische(_schlag(0.5, const [(210, 1, 0.12), (560, 0.4, 0.05)]), _n(14.1), g: 0.1);
  b.addiere(Raum.neu(1.6, vor: 0.018, dumpf: 0.5, samen: 2334).hall(b), 0.35);
  return _inMono(b, -33);
}

/// Zimmer neun: ein Eimer unter dem Fensterbrett. Zwei Tropfen, eine Pause und ein
/// dritter, wenn man gerade eingeschlafen wäre.
Bus quelleZimmerneun() {
  final n = _n(24), z = KlangZufall(2339), b = Bus(n);
  for (final ab in const [0.4, 6.3, 12.4, 18.3]) {
    _eimertropfen(b, z, ab, frequenz(69), 0.5, 0, blech: 1.4);
    _eimertropfen(b, z, ab + 0.95, frequenz(69), 0.42, 0, blech: 1.4);
    _eimertropfen(b, z, ab + 3.9 + 0.5 * z.naechste(), frequenz(66), 0.5, 0, blech: 1.4);
  }
  b.addiere(Raum.neu(0.9, vor: 0.012, dumpf: 0.6, samen: 2340).hall(b), 0.35);
  return _inMono(b, -33);
}
