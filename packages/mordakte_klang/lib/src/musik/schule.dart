part of 'atmosphaeren.dart';

// Die Schule am Lindenwall an einem Dienstag im September: eine Halle, hinter
// deren Türen gelernt wird, achtundzwanzig Kinder, die sehr laut nichts sagen, und
// ganz oben eine Kuppel aus Blech, in der seit achtunddreißig Jahren keiner war.

/// Ein Turnschuh auf Linoleum oder Parkett.
void _quietschschuh(Bus b, KlangZufall z, double ab, double g, double lage, {double hoch = 1}) {
  final lang = 0.07 + 0.07 * z.naechste(), f = (1500 + 900 * z.naechste()) * hoch, p = Float64List(_n(lang)), s = Schwinger(z.naechste()), form = Filter.band(1.9 * f, q: 1.6);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, x = s.saege(f * (1 + 0.28 * u + 0.03 * math.sin(zweiPi * 70 * u * lang))) + 0.15 * z.rauschen();
    p[i] = (0.3 * x + form.schritt(x)) * math.pow(math.sin(math.pi * u), 0.6);
  }
  b.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
}

/// Ein Stuhl mit vier Beinen aus Rohr rückt über den Boden, irgendwo.
void _stuhlrueckt(Bus b, KlangZufall z, double ab, double g, double lage, {double lang = 0.4}) {
  for (var t = 0.0; t < lang; t += 0.012 + 0.009 * z.naechste()) {
    b.mische(_schlag(0.09, [(270 + 60 * z.naechste(), 1, 0.05), (690 + 120 * z.naechste(), 0.6, 0.03), (1750, 0.25, 0.015)]), _n(ab + t), g: g * math.pow(math.sin(math.pi * (t + 0.02) / (lang + 0.04)), 0.5) * (0.6 + 0.4 * z.naechste()), lage: lage);
  }
}

/// Eine Klasse spricht im Chor nach: alle zusammen, alle ein bisschen verschieden.
void _imChor(Bus b, KlangZufall z, double ab, List<(double, double)> silben, double g, double lage, {int leute = 12}) {
  for (var k = 0; k < leute; k++) {
    final f = 235 + 130 * z.naechste();
    var t = ab + 0.07 * z.naechste();
    for (final (h, l) in silben) {
      b.mische(_silbe(z, f * h, l, 480 + 380 * z.naechste(), 1500 + 900 * z.naechste(), biege: -0.03, rau: 0.06), _n(t), g: g * (0.6 + 0.4 * z.naechste()), lage: lage + 0.15 * z.rauschen());
      t += l + 0.05;
    }
  }
}

/// Jemand übt im Musikraum vier Töne. Der letzte stimmt noch nicht.
void _uebtKlavier(Bus b, KlangZufall z, double ab, double g, double lage, List<(double, int)> toene) {
  for (final (t, m) in toene) {
    b.mische(filzklavier(frequenz(m), 0.55, 0.5, z), _n(ab + t), g: g, lage: lage);
  }
}

/// Die Eingangshalle während der Stunde. Sie ist so groß, dass jeder Schritt sich
/// entschuldigt. Hinter vier Türen wird gelernt, hinter einer geübt.
Bus atmoSchule() {
  const dauer = 58.0;
  final n = _n(dauer), z = KlangZufall(4501), luft = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(340), () => Filter.hoch(45)], gleich: 0.35, huelle: (i) => 0.085 * (0.7 + 0.4 * luft.bei(i)));
  // Die Lampen in allen Klassen.
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, x = 0.0016 * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s) + 0.35 * math.sin(zweiPi * 400 * s));
    b.l[i] += x;
    b.r[i] += 0.8 * x;
  }
  final tueren = Bus(n), halle = Bus(n);
  // Hinter Tür eins erklärt jemand etwas, was er schon oft erklärt hat.
  for (final (ab, lang) in const [(0.6, 5.2), (7.4, 4.0), (13.0, 5.6), (21.2, 3.6), (27.0, 6.0), (36.5, 4.4), (43.0, 5.0), (51.0, 4.8)]) {
    tueren.mische(murmeln(z, lang, 128), _n(ab), g: 0.2, lage: -0.75);
  }
  // Hinter Tür zwei wird nachgesprochen.
  _imChor(tueren, z, 11.6, const [(1.0, 0.18), (1.0, 0.16), (1.12, 0.2), (0.94, 0.4)], 0.028, 0.8);
  _imChor(tueren, z, 19.2, const [(1.0, 0.18), (1.05, 0.16), (1.12, 0.2), (0.94, 0.4)], 0.028, 0.8);
  _imChor(tueren, z, 41.0, const [(1.0, 0.2), (1.12, 0.22), (0.92, 0.44)], 0.026, 0.8);
  for (var k = 0; k < 7; k++) {
    final lang = 2.0 + 2.6 * z.naechste();
    tueren.mische(murmeln(z, lang, 205 + 60 * z.naechste()), _n((dauer - 1 - lang) * z.naechste()), g: 0.12, lage: 0.7);
  }
  // Hinter Tür drei steht das Klavier.
  _uebtKlavier(tueren, z, 4.8, 0.42, 0.25, const [(0, 67), (0.55, 72), (1.1, 69), (1.75, 74)]);
  _uebtKlavier(tueren, z, 8.2, 0.42, 0.25, const [(0, 67), (0.5, 72), (1.0, 69), (1.6, 74), (2.0, 74)]);
  _uebtKlavier(tueren, z, 30.4, 0.42, 0.25, const [(0, 67), (0.45, 72), (0.9, 69), (1.35, 74), (1.8, 71), (2.4, 72)]);
  _uebtKlavier(tueren, z, 47.0, 0.42, 0.25, const [(0, 67), (0.45, 72), (0.9, 69), (1.4, 74)]);
  tueren.filtere([() => Filter.tief(760), () => Filter.tief(1300), () => Filter.hoch(110)]);
  // Oben rückt jemand den Stuhl. Er ist fertig.
  _stuhlrueckt(tueren, z, 16.8, 0.05, -0.3);
  _stuhlrueckt(tueren, z, 39.6, 0.04, 0.5, lang: 0.55);
  // Einer muss aufs Klo und hat es nicht eilig.
  for (var k = 0; k < 15; k++) {
    final u = k / 14, t = 22.0 + 0.62 * k + 0.04 * z.naechste();
    halle.mische(_schlag(0.14, [(150 + 20 * z.naechste(), 1, 0.05), (330, 0.4, 0.03)]), _n(t), g: 0.055 * (0.5 + 0.5 * math.sin(math.pi * u)), lage: -0.9 + 1.6 * u);
    if (k % 4 == 2) _quietschschuh(halle, z, t + 0.03, 0.018, -0.9 + 1.6 * u);
  }
  // Die Schwingtür zum Hof überlegt es sich dreimal.
  for (final (ab, a) in const [(32.4, 1.0), (33.3, 0.5), (34.0, 0.25)]) {
    halle.mische(_schlag(0.4, const [(92, 1, 0.12), (205, 0.6, 0.08), (640, 0.2, 0.04)]), _n(ab), g: 0.12 * a, lage: -0.8);
    halle.mische(_wisch(z, 0.5, Filter.band(620, q: 0.6), ein: 0.14, tau: 0.12), _n(ab - 0.18), g: 0.05 * a, lage: -0.8);
  }
  // Die große Uhr rückt jede Minute einmal weiter, und man merkt es jedes Mal.
  halle.mische(_schlag(0.35, const [(410, 1, 0.07), (1180, 0.6, 0.05), (2700, 0.3, 0.04)]), _n(54.6), g: 0.06, lage: 0.1);
  halle.mische(_schlag(0.35, const [(390, 1, 0.09), (1120, 0.5, 0.05)]), _n(54.78), g: 0.045, lage: 0.1);
  b.addiere(tueren, 0.8);
  b.addiere(halle, 0.9);
  b.addiere(Raum.neu(2.7, vor: 0.028, dumpf: 0.6, samen: 4502).hall(halle..addiere(tueren, 0.55)), 0.75);
  return _fertig(b, -33);
}

/// Der Schulhof, während drinnen alle sitzen: eine alte Linde, Spatzen im
/// Fahrradständer und eine Klasse, die hinter dem Haus im Kreis läuft.
Bus atmoSchulhof() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(4507), wind = RingKurve(z, n, 9), blatt = RingKurve(z, n, 46);
  final b = _bett(n, z, [() => Filter.band(520, q: 0.35), () => Filter.hoch(70)], gleich: 0.3, huelle: (i) => 0.06 * (0.6 + 0.5 * wind.bei(i)));
  // Die ersten trockenen Blätter reden anders als die im Mai.
  b.addiere(_bett(n, z, [() => Filter.band(2700, q: 0.4), () => Filter.tief(7200)], gleich: 0.15, huelle: (i) => 0.095 * math.pow(wind.bei(i), 1.5) * (0.5 + 0.5 * blatt.bei(i))));
  final nah = Bus(n), weit = Bus(n);
  for (final (ab, lang, lage) in const [(1.4, 3.8, -0.6), (12.0, 2.6, -0.5), (20.3, 4.6, 0.3), (33.8, 3.0, -0.65), (46.1, 4.2, 0.1)]) {
    _spatzen(nah, z, ab, lang, 0.045, lage);
  }
  // Drei Blätter laufen über den Asphalt, zwei kommen an.
  for (final (ab, von) in const [(8.4, -0.4), (27.9, 0.5), (42.0, -0.1)]) {
    for (var k = 0; k < 9; k++) {
      nah.mische(_wisch(z, 0.05, Filter.band(3300 + 900 * z.naechste(), q: 1.1), ein: 0.002, tau: 0.01), _n(ab + 0.11 * k + 0.05 * z.naechste()), g: 0.05 * (1 - 0.08 * k), lage: von + 0.07 * k);
    }
  }
  // Ein Seil am Fahnenmast, ein Schutzblech, ein Tor.
  for (final ab in const [5.2, 6.0, 24.6, 40.2, 41.1, 52.7]) {
    weit.mische(_schlag(0.9, const [(720, 0.7, 0.4), (1830, 0.5, 0.3), (3200, 0.2, 0.15)]), _n(ab), g: 0.013, lage: 0.75);
  }
  // Hinter dem Haus: Dauerlauf. Jemand zählt, alle keuchen.
  for (final ab in const [3.0, 17.0, 31.0, 45.0]) {
    for (var k = 0; k < 9; k++) {
      weit.mische(_wisch(z, 0.09, Filter.band(700 + 300 * z.naechste(), q: 0.8), ein: 0.004, tau: 0.02), _n(ab + 0.34 * k), g: 0.028, lage: 0.4 + 0.05 * k);
    }
    _badruf(weit, z, ab + 1.0, 180, 0.03, 0.6, art: 3);
  }
  for (final (ab, f, art) in const [(9.8, 420.0, 0), (22.5, 470.0, 3), (36.6, 390.0, 2), (49.4, 440.0, 1)]) {
    _badruf(weit, z, ab, f, 0.028, 0.7, art: art);
  }
  _lachen(weit, z, 37.4, 400, 0.03, 0.65);
  // Durch ein offenes Fenster kommt das Klavier bis hierher.
  final fenster = Bus(n);
  _uebtKlavier(fenster, z, 14.4, 0.2, -0.3, const [(0, 67), (0.5, 72), (1.0, 69), (1.6, 74)]);
  _uebtKlavier(fenster, z, 29.6, 0.2, -0.3, const [(0, 67), (0.45, 72), (0.9, 69), (1.35, 74), (1.8, 71), (2.3, 72)]);
  fenster.filtere([() => Filter.tief(1500), () => Filter.hoch(200)]);
  weit.addiere(fenster, 0.55);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.3, vor: 0.06, dumpf: 0.7, samen: 4508).hall(weit..addiere(nah, 0.35)), 0.5);
  return _fertig(b, -32);
}

/// Achtundzwanzig Kinder, die beschlossen haben, nichts zu sagen. Man hört jeden
/// Stuhl, ein Butterbrotpapier und die Uhr. Gisela wächst.
Bus atmoKlasse() {
  const dauer = 48.0;
  final n = _n(dauer), z = KlangZufall(4513), luft = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(45)], gleich: 0.5, huelle: (i) => 0.06 * (0.7 + 0.4 * luft.bei(i)));
  saalAtmet(b, z, 0, dauer - 0.5, leute: 14, g: 0.5);
  for (var k = 0; k < 48; k++) {
    b.mische(_schlag(0.06, [(k.isEven ? 1850 : 1620, 1, 0.022), (4100, 0.35, 0.01)]), _n(k + 0.02), g: 0.014, lage: 0.2);
  }
  for (final (ab, f, lage) in const [(3.6, 310.0, -0.5), (11.2, 420.0, 0.3), (18.4, 270.0, 0.6), (26.9, 380.0, -0.2), (34.3, 330.0, 0.4), (43.0, 290.0, -0.6)]) {
    b.mische(_knarren(z, 0.55, f), _n(ab), g: 0.04, lage: lage);
  }
  // Butterbrotpapier. Es ist die lauteste Sache der Welt, wenn man leise ist.
  for (final (ab, zahl) in const [(7.0, 16), (22.6, 24), (38.2, 14)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_wisch(z, 0.03, Filter.band(2600 + 2600 * z.naechste(), q: 1.0), ein: 0.001, tau: 0.006), _n(ab + 0.09 * k * (0.7 + 0.6 * z.naechste())), g: 0.055 * z.naechste(), lage: 0.5);
    }
  }
  // Ein Stift schreibt mit, was keiner sagt.
  for (final (ab, zahl) in const [(14.0, 9), (30.0, 12)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_wisch(z, 0.12, Filter.band(3400 + 700 * z.naechste(), q: 1.3), ein: 0.02, tau: 0.035), _n(ab + 0.17 * k + 0.03 * z.naechste()), g: 0.03, lage: -0.3);
    }
  }
  // Beinahe hätte jemand gelacht.
  b.mische(_wisch(z, 0.16, Filter.band(1700, q: 1.2), ein: 0.02, tau: 0.04), _n(28.6), g: 0.06, lage: 0.4);
  b.mische(_wisch(z, 0.12, Filter.band(1500, q: 1.2), ein: 0.02, tau: 0.03), _n(28.84), g: 0.04, lage: 0.4);
  final fenster = Bus(n);
  _spatzen(fenster, z, 9.4, 2.4, 0.05, -0.8);
  _spatzen(fenster, z, 40.4, 3.2, 0.05, -0.8);
  fenster.filtere([() => Filter.tief(2600)]);
  b.addiere(fenster, 0.7);
  b.addiere(Raum.neu(0.75, vor: 0.012, dumpf: 0.6, samen: 4514).hall(b), 0.3);
  return _inMono(b, -36);
}

/// Die Turnhalle. Fünf Leute laufen, und es klingt nach dreißig. Oben schaukeln
/// die Ringe an ihren Ketten.
Bus atmoTurnhalle() {
  const dauer = 46.0;
  final n = _n(dauer), z = KlangZufall(4519), luft = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(50)], gleich: 0.5, huelle: (i) => 0.08 * (0.75 + 0.35 * luft.bei(i)));
  final h = Bus(n);
  for (final (ab, zahl, takt) in const [(2.0, 7, 0.42), (10.5, 11, 0.31), (21.4, 5, 0.6), (31.0, 9, 0.36), (40.0, 6, 0.44)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + takt * k + 0.03 * z.naechste();
      h.mische(_schlag(0.2, [(105 + 15 * z.naechste(), 1, 0.08), (236, 0.5, 0.05)]), _n(t), g: 0.06);
      if (z.naechste() < 0.45) _quietschschuh(h, z, t + 0.04, 0.03, 0);
    }
  }
  // Ein Ball, der nicht mehr gebraucht wird.
  var t = 16.0, abstand = 0.62, a = 1.0;
  while (abstand > 0.07) {
    h.mische(_schlag(0.35, const [(96, 1, 0.12), (212, 0.6, 0.07), (1240, 0.12, 0.05)]), _n(t), g: 0.12 * a);
    t += abstand;
    abstand *= 0.84;
    a *= 0.84;
  }
  for (final ab in const [6.4, 7.5, 27.2, 28.4, 37.0]) {
    h.mische(_schlag(0.5, const [(1420, 0.6, 0.14), (2960, 0.5, 0.1), (5200, 0.25, 0.06)]), _n(ab), g: 0.018);
    h.mische(_knarren(z, 0.5, 520), _n(ab + 0.1), g: 0.02);
  }
  b.addiere(h, 0.7);
  b.addiere(Raum.neu(3.1, vor: 0.035, dumpf: 0.5, samen: 4520).hall(h), 1.1);
  return _inMono(b, -34);
}

/// Unter der Kuppel am Tag: Blech, das warm wird und davon erzählt, ein Blatt, das
/// oben liegt, und zwei Tauben, die seit Jahren glauben, das sei ihr Haus.
Bus atmoSternwarte() {
  const dauer = 50.0;
  final n = _n(dauer), z = KlangZufall(4523), wind = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.band(260, q: 0.9), () => Filter.hoch(45)], gleich: 0.6, huelle: (i) => 0.1 * (0.35 + 0.8 * wind.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(690, q: 5)], gleich: 0.6, huelle: (i) => 0.05 * math.pow(wind.bei(i), 2)));
  final kuppel = Bus(n);
  for (final t in _zeiten(z, 1.0, dauer - 1.5, 4.6, streuung: 0.7)) {
    final f = 640 + 520 * z.naechste();
    kuppel.mische(_schlag(0.9, [(f, 1, 0.3), (2.3 * f, 0.6, 0.2), (4.1 * f, 0.25, 0.1)]), _n(t), g: 0.03 + 0.03 * z.naechste());
  }
  // Krallen auf Blech, und dann ein Gurren.
  for (final ab in const [12.2, 33.4]) {
    for (var k = 0; k < 8; k++) {
      kuppel.mische(_schlag(0.12, [(1900 + 500 * z.naechste(), 1, 0.03), (520, 0.5, 0.06)]), _n(ab + 0.21 * k + 0.06 * z.naechste()), g: 0.028);
    }
    for (var k = 0; k < 3; k++) {
      kuppel.mische(_silbe(z, 205.0 + 12 * k, 0.5, 420, 860, biege: k.isOdd ? 0.12 : -0.08, rau: 0.1), _n(ab + 2.4 + 0.62 * k), g: 0.05);
    }
  }
  // Oben rutscht ein Blatt ein Stück weiter.
  for (final ab in const [20.0, 43.5]) {
    kuppel.mische(_wisch(z, 0.7, Filter.band(2400, q: 0.8), ein: 0.2, tau: 0.16), _n(ab), g: 0.05);
  }
  // Tief unten hat jemand Pause.
  final hof = Bus(n);
  _badruf(hof, z, 7.0, 430, 0.1, 0);
  _badruf(hof, z, 28.2, 390, 0.09, 0, art: 3);
  _lachen(hof, z, 29.4, 420, 0.08, 0);
  hof.filtere([() => Filter.tief(900)]);
  b.addiere(hof, 0.5);
  b.addiere(kuppel, 0.8);
  b.addiere(Raum.neu(1.7, vor: 0.014, dumpf: 0.35, samen: 4524).hall(kuppel..addiere(hof, 0.3)), 0.7);
  return _inMono(b, -35);
}

/// Die Kuppel ist offen. Siebenunddreißig Leute unter Decken, die nichts sagen, und
/// diesmal ist es schön. Es zieht ein bisschen nach September.
Bus atmoSternnacht() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(4529), hauch = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(55)], gleich: 0.3, huelle: (i) => 0.05 * (0.45 + 0.7 * hauch.bei(i)));
  // Die letzten beiden Grillen des Jahres.
  _grillen(b, z, dauer, const [(4180.0, 1.15, -0.8, 0.0045), (4420.0, 1.4, 0.7, 0.003)]);
  saalAtmet(b, z, 0, dauer - 0.5, leute: 20, g: 0.65);
  final nah = Bus(n), weit = Bus(n);
  // Decken, Knie, ein Becher.
  for (final t in _zeiten(z, 1.2, dauer - 1.5, 4.8, streuung: 0.7)) {
    nah.mische(_wisch(z, 0.6, Filter.band(900 + 700 * z.naechste(), q: 0.5), ein: 0.16, tau: 0.13), _n(t), g: 0.035, lage: 0.9 * z.rauschen());
  }
  for (final (ab, f, lage) in const [(8.8, 240.0, -0.6), (25.0, 320.0, 0.5), (39.4, 210.0, -0.3)]) {
    nah.mische(_knarren(z, 0.6, f), _n(ab), g: 0.028, lage: lage);
  }
  for (final (ab, f) in const [(15.6, 1500.0), (44.7, 1720.0)]) {
    nah.mische(_schlag(0.4, [(f, 1, 0.12), (2.6 * f, 0.4, 0.07)]), _n(ab), g: 0.016, lage: 0.6);
  }
  // Zwei flüstern sich etwas zu, das alle hören dürften.
  for (final (ab, silben, lage) in const [(19.4, 6, -0.7), (21.2, 4, -0.55), (47.8, 5, 0.75)]) {
    var t = ab;
    for (var k = 0; k < silben; k++) {
      nah.mische(_wisch(z, 0.16, Filter.band(1900 + 1900 * z.naechste(), q: 1.1), ein: 0.04, tau: 0.04), _n(t), g: 0.02, lage: lage);
      t += 0.14 + 0.07 * z.naechste();
    }
  }
  // Das Uhrwerk am Fernrohr geht mit dem Himmel mit.
  for (var k = 0; k < 112; k++) {
    nah.mische(_schlag(0.03, [(k.isEven ? 2300 : 2050, 1, 0.009), (4800, 0.4, 0.005)]), _n(0.5 * k + 0.05), g: 0.011, lage: 0.1);
  }
  // Unten in der Stadt fährt die letzte Vier.
  weit.mische(_wisch(z, 6.0, Filter.band(330, q: 0.8), ein: 2.4, tau: 1.3), _n(29.5), g: 0.05, lage: 0.5);
  weit.mische(_schlag(1.4, const [(1320, 1, 0.7), (2710, 0.4, 0.4)]), _n(33.0), g: 0.008, lage: 0.6);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.95);
  b.addiere(Raum.neu(1.1, vor: 0.02, dumpf: 0.55, samen: 4530).hall(nah..addiere(weit, 0.5)), 0.4);
  return _fertig(b, -37);
}

/// Fritzi spielt Tischtennis gegen sich selbst: klick, klack, vier schnelle
/// Schritte um die Platte. Sie liegt knapp hinten.
Bus quelleTischtennis() {
  final n = _n(32), z = KlangZufall(4541), b = Bus(n);
  void ball(double t, double a, {bool schlaeger = false}) {
    b.mische(_schlag(0.09, schlaeger ? const [(1080, 1, 0.024), (2300, 0.5, 0.014), (430, 0.4, 0.02)] : const [(1720, 1, 0.03), (3500, 0.4, 0.014)]), _n(t), g: 0.3 * a);
    b.mische(_wisch(z, 0.02, Filter.hoch(2500), ein: 0.0008, tau: 0.003), _n(t), g: 0.1 * a);
  }

  void ballwechsel(double ab, int zahl) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      ball(t, 1, schlaeger: true);
      ball(t + 0.24, 0.8);
      ball(t + 0.62, 0.6);
      for (var s = 0; s < 4; s++) {
        final u = t + 0.12 + 0.17 * s;
        b.mische(_schlag(0.1, [(150 + 25 * z.naechste(), 0.8, 0.05), (820, 0.2, 0.02)]), _n(u), g: 0.13);
        b.mische(_wisch(z, 0.08, Filter.band(1700, q: 0.6), ein: 0.003, tau: 0.014), _n(u), g: 0.1);
      }
      t += 0.92;
    }
    // Vorbei. Er springt noch ein bisschen weiter, dann rollt er.
    var d = 0.42, a = 0.7;
    while (d > 0.03) {
      ball(t, a);
      t += d;
      d *= 0.76;
      a *= 0.82;
    }
    b.mische(_wisch(z, 0.7, Filter.band(1900, q: 1.4), ein: 0.05, tau: 0.22), _n(t), g: 0.05);
  }

  ballwechsel(0.6, 7);
  ballwechsel(12.4, 4);
  ballwechsel(20.6, 6);
  return _inMono(b, -29);
}

/// Fünf Kugeln an Fäden. Die mittleren tun so, als wäre nichts.
Bus quelleKugelstoss() {
  final n = _n(24), z = KlangZufall(4547), b = Bus(n);
  // Das Pendel braucht genau eine Schwingung je Klickpaar, und die Schleife geht auf.
  for (var k = 0; k < 40; k++) {
    final t = 0.6 * k + 0.05, a = 0.55 + 0.45 * math.exp(-(k % 20) / 9.0);
    b.mische(_schlag(0.35, const [(2380, 1, 0.09), (3870, 0.7, 0.07), (6100, 0.4, 0.05), (890, 0.2, 0.03)]), _n(t), g: 0.2 * a);
    b.mische(_wisch(z, 0.015, Filter.hoch(3800), ein: 0.0005, tau: 0.002), _n(t), g: 0.12 * a);
    b.mische(_knarren(z, 0.18, 900), _n(t + 0.26), g: 0.01);
  }
  return _inMono(b, -31);
}

/// Der Kopierer. Er brummt, als hätte er schlecht geschlafen, und zieht im Traum
/// ein Blatt ein.
Bus quelleKopierer() {
  final n = _n(26), z = KlangZufall(4549), last = RingKurve(z, n, 6), p = Float64List(n), luft = Filter.band(900, q: 0.4);
  double ganz(double f) => (f * n / musikRate).round() * musikRate / n;
  for (final (f, a) in const [(100.0, 1.0), (200.0, 0.55), (300.0, 0.3), (400.0, 0.18), (618.0, 0.12)]) {
    final g = ganz(f);
    for (var i = 0; i < n; i++) {
      p[i] += 0.035 * a * math.sin(zweiPi * g * i / musikRate);
    }
  }
  for (var i = 0; i < n; i++) {
    p[i] = p[i] * (0.8 + 0.3 * last.bei(i)) + 0.07 * luft.schritt(z.rauschen());
  }
  final b = Bus(n)..mische(Probe.mono(p), 0);
  for (final ab in const [6.0, 17.5]) {
    // Einzug, Schlitten hin, Schlitten zurück, Blatt heraus.
    b.mische(_schlag(0.3, const [(240, 1, 0.07), (910, 0.5, 0.05)]), _n(ab), g: 0.2);
    b.mische(_wisch(z, 1.3, Filter.band(1300, q: 1.6), ein: 0.35, tau: 0.35), _n(ab + 0.3), g: 0.16);
    b.mische(_wisch(z, 0.8, Filter.band(1900, q: 1.8), ein: 0.2, tau: 0.22), _n(ab + 1.6), g: 0.14);
    for (var k = 0; k < 14; k++) {
      b.mische(_schlag(0.04, const [(1500, 1, 0.01), (3200, 0.5, 0.006)]), _n(ab + 2.5 + 0.045 * k), g: 0.08);
    }
    b.mische(_wisch(z, 0.3, Filter.band(3000, q: 0.6), ein: 0.1, tau: 0.06), _n(ab + 3.1), g: 0.16);
  }
  return _inMono(b, -32);
}

/// Der größte Topf der Schule: Gulasch, aus dem Gedächtnis. Es blubbert langsam,
/// darüber läuft der Abzug, und ein Kochlöffel fragt am Rand nach.
Bus quelleGulasch() {
  final n = _n(30), z = KlangZufall(4561), hitze = RingKurve(z, n, 8);
  final b = _bett(n, z, [() => Filter.band(420, q: 0.5)], gleich: 1, huelle: (i) => 0.16);
  for (final t in _zeiten(z, 0.1, 29.4, 0.2, streuung: 0.8)) {
    final p = Float64List(_n(0.14)), f = 120 + 160 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      ph += f * (1 + 4 * s) / musikRate;
      p[i] = math.sin(zweiPi * ph) * math.exp(-s / 0.03) * weich(s / 0.004);
    }
    b.mische(Probe.mono(p), _n(t), g: (0.1 + 0.16 * z.naechste()) * (0.6 + 0.6 * hitze.bei(_n(t))));
  }
  for (final (ab, zahl) in const [(5.0, 6), (18.2, 8)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_wisch(z, 0.42, Filter.band(520 + 160 * (k % 2), q: 1.1), ein: 0.12, tau: 0.12), _n(ab + 0.62 * k), g: 0.2);
    }
    // Abgeklopft, zweimal.
    for (final d in const [0.0, 0.28]) {
      b.mische(_schlag(0.5, const [(410, 1, 0.2), (1060, 0.7, 0.16), (2210, 0.4, 0.1)]), _n(ab + 0.62 * zahl + 0.2 + d), g: 0.13);
    }
  }
  for (final (ab, f) in const [(13.0, 1650.0), (13.3, 2100.0), (26.4, 1850.0)]) {
    b.mische(_schlag(0.5, [(f, 1, 0.16), (2.7 * f, 0.4, 0.08)]), _n(ab), g: 0.05);
  }
  return _inMono(b, -30);
}

/// Die Werkstatt: ein Hobel, ein Leimpinsel und ein Hammer. Es ist kein Nagel da.
Bus quelleWerkstatt() {
  final n = _n(34), z = KlangZufall(4567);
  final b = _bett(n, z, [() => Filter.tief(500)], gleich: 1, huelle: (i) => 0.02);
  for (var i = 0; i < n; i++) {
    final x = 0.004 * (math.sin(zweiPi * 100 * i / musikRate) + 0.6 * math.sin(zweiPi * 300 * i / musikRate));
    b.l[i] += x;
    b.r[i] += x;
  }
  for (var k = 0; k < 7; k++) {
    // Hobeln: hin mit Druck, zurück ohne.
    final t = 0.8 + 1.15 * k;
    b.mische(_wisch(z, 0.55, Filter.band(1500 + 200 * z.naechste(), q: 0.9), ein: 0.12, tau: 0.13), _n(t), g: 0.34);
    b.mische(_wisch(z, 0.35, Filter.band(900, q: 0.8), ein: 0.1, tau: 0.08), _n(t + 0.62), g: 0.07);
  }
  for (var k = 0; k < 9; k++) {
    b.mische(_wisch(z, 0.32, Filter.band(700 + 200 * (k % 2), q: 1.2), ein: 0.08, tau: 0.07), _n(11.6 + 0.42 * k), g: 0.12);
  }
  // Dann hämmert er. Sicherheitshalber.
  for (final (ab, zahl) in const [(17.4, 5), (22.2, 3), (28.6, 6)]) {
    for (var k = 0; k < zahl; k++) {
      b.mische(_schlag(0.3, [(168 + 10 * z.naechste(), 1, 0.08), (396, 0.7, 0.06), (980, 0.4, 0.035)]), _n(ab + 0.46 * k + 0.03 * z.naechste()), g: 0.3);
    }
  }
  b.mische(_knarren(z, 0.5, 380), _n(25.6), g: 0.1);
  return _inMono(b, -30);
}
