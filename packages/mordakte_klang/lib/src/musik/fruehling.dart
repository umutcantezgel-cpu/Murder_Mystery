part of 'atmosphaeren.dart';

// Das zweite Buch beginnt im Tauwetter: die Brückenstraße im März, in der alles
// tropft und jemand zu früh singt, und die Landungsbrücken im April.

/// Eine Amsel: erst drei geflötete Töne, dann das, was ihr dazu noch einfällt.
/// Heute flötet sie Grundton, kleine Terz, große Septime. Sie weiß nicht, woher
/// sie das hat.
void _amsel(Bus b, KlangZufall z, double ab, double grund, double g, double lage, {bool halb = false}) {
  final toene = halb ? const [1.0, 1.189] : const [1.0, 1.189, 1.888, 1.498];
  var t = ab;
  for (final (i, v) in toene.indexed) {
    final dauer = i == toene.length - 1 ? 0.34 : 0.19, f = grund * v;
    b.mische(_pfiff(dauer, f * 0.97, f * (i.isEven ? 1.01 : 0.985), a: 0.9), _n(t), g: g, lage: lage);
    t += dauer + 0.035;
  }
  if (halb) return;
  // Der Rest ist Geschwätz, hoch und leise.
  for (var k = 0; k < 6; k++) {
    final f = 3300 + 2600 * z.naechste();
    b.mische(_pfiff(0.045 + 0.03 * z.naechste(), f, f * (0.8 + 0.45 * z.naechste()), a: 0.6), _n(t + 0.03 + 0.075 * k), g: 0.42 * g, lage: lage);
  }
}

/// Ein Ruf vom Wasser: lang, und dann lachen alle.
void _moewe(Bus b, double ab, double g, double lage, {int lacher = 0, double hoch = 980}) {
  void ton(double t, double dauer, double f, double a) {
    final p = Float64List(_n(dauer)), f1 = Filter.band(1500, q: 1.4), f2 = Filter.band(3100, q: 1.6), s = Schwinger();
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(f * (0.78 + 0.34 * math.sin(math.pi * math.pow(u, 0.6)) - 0.12 * u));
      p[i] = (f1.schritt(x) + 0.7 * f2.schritt(x)) * math.pow(math.sin(math.pi * u), 0.6) * a;
    }
    b.mische(Probe.mono(p), _n(t), g: g, lage: lage);
  }

  ton(ab, 0.62, hoch, 1);
  for (var k = 0; k < lacher; k++) {
    ton(ab + 0.75 + 0.23 * k, 0.19, hoch * (1.08 - 0.022 * k), 0.8 - 0.06 * k);
  }
}

/// Niedrigwasser. Der Strom ist sehr weit weg, der Schlick knistert vor sich
/// hin, und zwischen den Speichern warten ein paar Krähen höflich.
Bus atmoHafenebbe() {
  final n = _n(52), z = KlangZufall(4111), wind = RingKurve(z, n, 9), weg = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(55)], gleich: 0.4, huelle: (i) => 0.075 * (0.5 + 0.6 * weg.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(1300, q: 0.5)], gleich: 0.2, huelle: (i) => 0.045 * math.pow(wind.bei(i), 1.6)));
  // Tausend winzige Türen im Schlick: Sie gehen auf, sobald das Wasser fort ist.
  final schlick = Bus(n), dichte = RingKurve(z, n, 12);
  _tropfen(schlick, z, jeSekunde: 34, fMin: 1900, fMax: 6200, staerke: 0.13, t60: 0.006, haerte: 5);
  for (var i = 0; i < n; i++) {
    final g = 0.25 + 0.75 * dichte.bei(i);
    schlick.l[i] *= g;
    schlick.r[i] *= g;
  }
  b.addiere(schlick, 0.9);
  final nah = Bus(n), weit = Bus(n);
  for (var t = 1.2; t < 50; t += 2.6 + 3.6 * z.naechste()) {
    nah.mische(_pfuetze(z), _n(t), g: 0.035 + 0.035 * z.naechste(), lage: 0.8 * z.rauschen());
  }
  // Der Ponton liegt schief, und die Brücke ist steil wie eine Leiter.
  for (final (ab, f, lage) in const [(6.8, 150.0, -0.4), (24.5, 135.0, 0.5), (41.2, 160.0, -0.5)]) {
    nah.mische(_knarren(z, 1.7, f), _n(ab), g: 0.075, lage: lage);
  }
  for (final (ab, g, lage, mal) in const [(10.4, 0.05, 0.5, 3), (19.6, 0.03, -0.7, 2), (33.0, 0.055, 0.35, 4), (46.3, 0.028, 0.7, 1)]) {
    _kraehe(weit, z, ab, g, lage, mal: mal);
  }
  _moewe(weit, 29.2, 0.02, -0.6);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(2.0, vor: 0.06, dumpf: 0.6, samen: 4112).hall(weit..addiere(nah, 0.2)), 0.6);
  return _fertig(b, -33);
}

/// Eine Krähe, die nichts Eiliges zu sagen hat.
void _kraehe(Bus b, KlangZufall z, double ab, double g, double lage, {int mal = 3}) {
  for (var k = 0; k < mal; k++) {
    final p = Float64List(_n(0.38)), rachen = Filter.band(1150, q: 1.2), schnabel = Filter.band(2100, q: 1.8), s = Schwinger(z.naechste()), rau = Wanderer(z, 60);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(520 * (1.06 - 0.02 * k - 0.24 * u + 0.12 * rau.schritt())) * (0.55 + 0.45 * math.sin(zweiPi * 58 * i / musikRate)) + 0.4 * z.rauschen();
      p[i] = weich(u / 0.12) * weich((1 - u) / 0.35) * (rachen.schritt(x) + 0.6 * schnabel.schritt(x));
    }
    b.mische(Probe.mono(p), _n(ab + 0.62 * k + 0.05 * z.naechste()), g: g, lage: lage);
  }
}

/// Der Hafen am Abend: Die Flut ist da und redet leise unter den Brettern. Die
/// Taue haben wieder etwas zu halten, und drüben fährt eine Bahn nach Hause.
Bus atmoHafenabend() {
  final n = _n(58), z = KlangZufall(4117), welle = RingKurve(z, n, 17), wind = RingKurve(z, n, 5);
  final b = _bett(n, z, [() => Filter.tief(480), () => Filter.hoch(55)], gleich: 0.35, huelle: (i) => 0.095 * (0.45 + 0.7 * math.pow(welle.bei(i), 1.3)));
  b.addiere(_bett(n, z, [() => Filter.band(1200, q: 0.5)], gleich: 0.2, huelle: (i) => 0.03 * math.pow(wind.bei(i), 1.6)));
  final nah = Bus(n), weit = Bus(n);
  for (var t = 0.6; t < 56.5; t += 1.9 + 2.3 * z.naechste()) {
    final g = 0.035 + 0.055 * z.naechste(), lage = 0.8 * z.rauschen();
    nah.mische(_wisch(z, 0.7, Filter.band(430 + 320 * z.naechste(), q: 0.9), ein: 0.09, tau: 0.17), _n(t), g: g, lage: lage);
    for (var k = 0; k < 4; k++) {
      nah.mische(_pfuetze(z), _n(t + 0.1 + 0.4 * z.naechste()), g: 0.55 * g, lage: lage);
    }
    if (z.naechste() < 0.35) nah.mische(_schlag(0.8, const [(70, 0.9, 0.28), (124, 0.5, 0.2), (205, 0.2, 0.1)]), _n(t + 0.15), g: 0.7 * g, lage: lage * 0.6);
  }
  for (final (ab, f, lage) in const [(5.5, 185.0, 0.5), (14.2, 230.0, -0.4), (27.0, 170.0, 0.45), (38.8, 215.0, -0.5), (50.4, 180.0, 0.5)]) {
    nah.mische(_knarren(z, 1.5, f), _n(ab), g: 0.085, lage: lage);
  }
  // Die Bahn auf dem Viadukt: ein Summen, das kommt und geht, und zwei Weichen.
  final bahn = Float64List(_n(13)), schiene = Filter.band(310, q: 0.9), rad = Filter.band(1250, q: 1.2);
  for (var i = 0; i < bahn.length; i++) {
    final u = i / bahn.length, w = z.rauschen();
    bahn[i] = math.pow(math.sin(math.pi * u), 1.6) * (schiene.schritt(w) + 0.25 * rad.schritt(w) * (0.6 + 0.4 * math.sin(zweiPi * 9.5 * i / musikRate)));
  }
  weit.mische(Probe.mono(bahn), _n(18.5), g: 0.085, lage: 0.55);
  for (final t in const [24.1, 24.35, 25.0, 25.25]) {
    weit.mische(_schlag(0.3, const [(210, 0.8, 0.09), (560, 0.5, 0.06)]), _n(t), g: 0.03, lage: 0.5);
  }
  _moewe(weit, 9.0, 0.035, -0.5, lacher: 2);
  _moewe(weit, 44.0, 0.026, 0.7);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.85);
  b.addiere(Raum.neu(2.2, vor: 0.06, dumpf: 0.68, samen: 4118).hall(weit..addiere(nah, 0.25)), 0.5);
  return _fertig(b, -31);
}

/// Es taut. Jede Dachrinne hat ihren eigenen Ton und ihr eigenes Tempo, in der
/// Mitte läuft ein kleiner Bach, und einmal kommt ein ganzes Dach herunter.
Bus atmoBrueckenstrasse() {
  final n = _n(54), z = KlangZufall(3103), luft = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(700), () => Filter.hoch(90)], gleich: 0.3, huelle: (i) => 0.045 * (0.5 + 0.6 * luft.bei(i)));
  // Der Bach in der Straßenmitte: ein Band Wasser und lauter kleine Blasen darin.
  final bach = RingKurve(z, n, 40);
  b.addiere(_bett(n, z, [() => Filter.band(1250, q: 0.6), () => Filter.hoch(500)], gleich: 0.8, huelle: (i) => 0.045 * (0.6 + 0.7 * bach.bei(i))));
  for (var t = 0.05; t < 53.6; t += 0.06 + 0.16 * z.naechste()) {
    b.mische(_pfuetze(z), _n(t), g: 0.018 + 0.03 * math.pow(z.naechste(), 2), lage: 0.25 * z.rauschen());
  }
  final strasse = Bus(n), voegel = Bus(n);
  // Elf Rinnen, zusammen fast ein Lied. Sie gehen in Moll, wie das meiste hier.
  const rinnen = [(0.0, 0.71), (3, 1.03), (11, 1.31), (7, 0.87), (12, 1.63), (15, 2.1), (19, 1.19), (23, 2.7), (-5, 1.51), (24, 0.97), (27, 3.3)];
  for (final (nr, (halbton, takt)) in rinnen.indexed) {
    final f = 523.25 * math.pow(2, halbton / 12), lage = -0.9 + 1.8 * nr / 10, blech = nr % 3 == 1;
    for (var t = 0.3 * nr % takt; t < 53.4; t += takt * (0.97 + 0.06 * z.naechste())) {
      final g = 0.022 + 0.026 * z.naechste();
      strasse.mische(_schlag(0.35, blech ? [(f, 0.5, 0.11), (f * 2.76, 0.4, 0.07), (f * 5.4, 0.2, 0.03)] : [(f, 0.8, 0.09), (f * 2.02, 0.2, 0.04)]), _n(t), g: g, lage: lage);
      if (z.naechste() < 0.4) strasse.mische(_pfuetze(z), _n(t + 0.03), g: 0.7 * g, lage: lage);
    }
  }
  // Das Dach gegenüber gibt auf: Es rutscht, es ist kurz still, es kommt an.
  strasse.mische(_wisch(z, 1.5, Filter.band(900, q: 0.5), ein: 0.7, tau: 0.35), _n(20.4), g: 0.15, lage: 0.55);
  strasse.mische(_wisch(z, 0.7, Filter.tief(420), ein: 0.012, tau: 0.12), _n(22.2), g: 0.27, lage: 0.5);
  strasse.mische(_schlag(0.4, const [(58, 1, 0.14), (91, 0.6, 0.1)]), _n(22.2), g: 0.17, lage: 0.5);
  for (var k = 0; k < 14; k++) {
    strasse.mische(_wisch(z, 0.12, Filter.band(1500 + 900 * z.naechste(), q: 0.8), ein: 0.01, tau: 0.025), _n(22.3 + 1.2 * math.pow(z.naechste(), 2)), g: 0.06, lage: 0.4 + 0.3 * z.rauschen());
  }
  _flattern(voegel, z, 22.35, 0.05, -0.1);
  // Alle elf Klingeln funktionieren. Jemand probiert eine.
  _radglocke(strasse, z, 34.2, 0.028, -0.4);
  // Ein Fenster geht auf, und ein Tischtuch sagt dreimal Guten Morgen.
  strasse.mische(_knarren(z, 0.4, 420), _n(41.0), g: 0.05, lage: 0.7);
  for (var k = 0; k < 3; k++) {
    strasse.mische(_wisch(z, 0.22, Filter.band(1050, q: 0.6), ein: 0.012, tau: 0.045), _n(41.9 + 0.62 * k), g: 0.13 - 0.02 * k, lage: 0.7);
  }
  _gehen(strasse, z, ab: 9.0, zahl: 13, takt: 0.56, von: -0.8, bis: 0.5, g: 0.075, grund: 'nass');
  for (final (ab, zahl, lage) in const [(1.4, 5, -0.3), (6.2, 8, -0.35), (15.1, 4, 0.75), (27.0, 9, -0.3), (38.6, 5, 0.7), (47.5, 7, -0.35)]) {
    for (var k = 0; k < zahl; k++) {
      voegel.mische(_spatz(z, 3900 + 700 * z.naechste()), _n(ab + 0.17 * k + 0.09 * z.naechste()), g: 0.035 + 0.02 * z.naechste(), lage: lage + 0.1 * z.rauschen());
    }
  }
  _amsel(voegel, z, 4.0, 1864.7, 0.05, 0.35);
  _amsel(voegel, z, 12.2, 1864.7, 0.05, 0.35);
  _amsel(voegel, z, 25.0, 1864.7, 0.045, 0.35, halb: true);
  _amsel(voegel, z, 30.6, 1864.7, 0.05, 0.35);
  // Eine zweite, drei Straßen weiter, hat davon gehört.
  _amsel(voegel, z, 32.7, 1661.2, 0.016, -0.7);
  _amsel(voegel, z, 45.0, 1864.7, 0.05, 0.35);
  _amsel(voegel, z, 50.2, 1864.7, 0.05, 0.35, halb: true);
  b.addiere(strasse, 0.95);
  b.addiere(voegel, 0.95);
  b.addiere(Raum.neu(0.9, vor: 0.012, dumpf: 0.45, samen: 3104).hall(strasse..addiere(voegel, 0.8)), 0.3);
  return _fertig(b, -30);
}

/// Dieselbe Straße durch ein geschlossenes Fenster: Man hört das Tauen im Holz.
Bus atmoTaustube() {
  final n = _n(46), z = KlangZufall(3119);
  final b = _bett(n, z, [() => Filter.tief(320), () => Filter.hoch(45)], gleich: 0.5, huelle: (i) => 0.055);
  final innen = Bus(n), draussen = Bus(n);
  for (final (f, takt, lage) in const [(392.0, 0.94, -0.7), (466.2, 1.42, -0.55), (739.9, 2.3, 0.6)]) {
    for (var t = takt * z.naechste(); t < 45.4; t += takt * (0.96 + 0.08 * z.naechste())) {
      draussen.mische(_schlag(0.3, [(f, 0.8, 0.07), (f * 2.7, 0.15, 0.03)]), _n(t), g: 0.03 + 0.02 * z.naechste(), lage: lage);
    }
  }
  _amsel(draussen, z, 7.0, 1864.7, 0.05, -0.6);
  _amsel(draussen, z, 28.4, 1864.7, 0.05, -0.6);
  draussen.filtere([() => Filter.tief(1500)]);
  // Der Ofen hat beschlossen, dass es reicht. Er knackt beim Abkühlen.
  for (final t in _zeiten(z, 2, 44, 5.2, streuung: 0.8)) {
    innen.mische(_schlag(0.25, [(1900 + 900 * z.naechste(), 0.6, 0.04), (640, 0.4, 0.05)]), _n(t), g: 0.035, lage: 0.4);
  }
  for (final (ab, f) in const [(13.2, 170.0), (36.5, 205.0)]) {
    innen.mische(_knarren(z, 0.7, f), _n(ab), g: 0.05, lage: -0.2);
  }
  b.addiere(draussen, 0.9);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 3120).hall(innen..addiere(draussen, 0.4)), 0.25);
  return _fertig(b, -36);
}

/// Landungsbrücken, ein Morgen im April: Das Wasser klatscht unter den Ponton,
/// Taue knarren, und Möwen sind anderer Meinung. Schiffe fahren vorbei, aber
/// keines sagt etwas: Wer sie grüßt, wartet hier seit 23 Jahren auf Antwort.
Bus atmoHafen() {
  final n = _n(64), z = KlangZufall(4104), welle = RingKurve(z, n, 21), wind = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.tief(560), () => Filter.hoch(60)], gleich: 0.3, huelle: (i) => 0.12 * (0.4 + 0.8 * math.pow(welle.bei(i), 1.4)));
  b.addiere(_bett(n, z, [() => Filter.band(1500, q: 0.5)], gleich: 0.2, huelle: (i) => 0.05 * math.pow(wind.bei(i), 1.7)));
  // Aprilregen, der sich nicht festlegt.
  final schauer = RingKurve(z, n, 3);
  final regen = Bus(n);
  _tropfen(regen, z, jeSekunde: 120, fMin: 1600, fMax: 5800, staerke: 0.12, t60: 0.011, haerte: 3);
  for (var i = 0; i < n; i++) {
    final g = weich((schauer.bei(i) - 0.35) / 0.4);
    regen.l[i] *= g;
    regen.r[i] *= g;
  }
  b.addiere(regen, 0.8);
  final nah = Bus(n), weit = Bus(n);
  // Unter dem Ponton: Klatschen, und der hohle Kasten darüber antwortet.
  for (var t = 0.5; t < 62.8; t += 1.3 + 1.9 * z.naechste()) {
    final g = 0.05 + 0.08 * z.naechste(), lage = 0.8 * z.rauschen();
    nah.mische(_wisch(z, 0.6, Filter.band(520 + 500 * z.naechste(), q: 0.8), ein: 0.06, tau: 0.13), _n(t), g: g, lage: lage);
    for (var k = 0; k < 4; k++) {
      nah.mische(_pfuetze(z), _n(t + 0.08 + 0.25 * z.naechste()), g: 0.5 * g, lage: lage);
    }
    if (z.naechste() < 0.45) nah.mische(_schlag(0.7, const [(74, 0.9, 0.24), (131, 0.5, 0.17), (212, 0.25, 0.1)]), _n(t + 0.12), g: 0.9 * g, lage: lage * 0.6);
  }
  for (final (ab, f, lage) in const [(4.6, 190.0, -0.5), (17.2, 240.0, 0.6), (29.8, 175.0, -0.45), (43.0, 225.0, 0.55), (55.1, 185.0, -0.5)]) {
    nah.mische(_knarren(z, 1.2, f), _n(ab), g: 0.10, lage: lage);
  }
  // Eine Leine am Mast, sie zählt mit.
  for (final t in _zeiten(z, 1, 62, 2.4, streuung: 0.7)) {
    if (wind.bei(_n(t)) > 0.4) nah.mische(_schlag(0.9, const [(1320, 0.5, 0.7), (2930, 0.35, 0.45), (4600, 0.2, 0.25)]), _n(t), g: 0.018, lage: -0.75);
  }
  // Eine Barkasse fährt vorbei, von links nach rechts, mit vierzig Leuten und einem Witz.
  final motor = Float64List(_n(17));
  _hafendiesel(motor, z);
  final fahrt = Bus(n)..mische(Probe.mono(motor), _n(31), g: 0.3);
  for (var i = _n(31); i < _n(48) && i < n; i++) {
    final u = (i - _n(31)) / _n(17), nah = 1.5 * math.pow(math.sin(math.pi * u), 1.3);
    fahrt.l[i] *= nah * math.cos(0.5 * math.pi * u);
    fahrt.r[i] *= nah * math.sin(0.5 * math.pi * u);
  }
  weit.addiere(fahrt, 0.26);
  for (var k = 0; k < 9; k++) {
    nah.mische(_wisch(z, 0.9, Filter.band(700, q: 0.7), ein: 0.12, tau: 0.2), _n(44.0 + 0.9 * k), g: 0.13 * math.pow(0.82, k).toDouble(), lage: -0.6 + 0.15 * k);
  }
  for (final (ab, g, lage, lacher) in const [(1.8, 0.075, -0.6, 6), (8.9, 0.03, 0.7, 0), (13.4, 0.055, 0.15, 3), (22.0, 0.035, -0.8, 7), (27.1, 0.07, 0.4, 0), (28.3, 0.05, -0.2, 5), (39.7, 0.04, 0.8, 4), (50.6, 0.075, -0.35, 8), (58.8, 0.035, 0.5, 0)]) {
    _moewe(nah, ab, g, lage, lacher: lacher, hoch: 900 + 160 * z.naechste());
  }
  // Drüben auf der Werft: Eisen auf Eisen, immer vier und eine Pause.
  for (final ab in const [10.6, 36.2, 53.0]) {
    for (var k = 0; k < 4; k++) {
      weit.mische(_schlag(1.2, const [(410, 0.6, 0.6), (1093, 0.5, 0.5), (1830, 0.3, 0.32), (2710, 0.15, 0.2)]), _n(ab + 0.74 * k), g: 0.022, lage: 0.65);
    }
  }
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.8);
  b.addiere(Raum.neu(2.1, vor: 0.05, dumpf: 0.65, samen: 4105).hall(weit..addiere(nah, 0.25)), 0.5);
  return _fertig(b, -28);
}

/// Ein kleiner, alter Schiffsmotor: Er klopft langsamer, als man denkt, und das
/// Wasser im Auspuff klopft mit.
void _hafendiesel(Float64List p, KlangZufall z, {double touren = 7.4}) {
  final tief = Filter.tief(170), topf = Filter.band(360, q: 0.9), nass = Filter.band(1150, q: 0.8);
  var ph = 0.0, letzter = -1, schlag = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    ph += touren * (1 + 0.02 * math.sin(zweiPi * 3 * u)) / musikRate;
    if (ph.floor() != letzter) {
      letzter = ph.floor();
      schlag = 0.7 + 0.3 * z.naechste() + (letzter % 4 == 0 ? 0.25 : 0);
    }
    final v = ph - letzter, w = z.rauschen(), x = schlag * math.exp(-v * 7) * weich(v / 0.02);
    p[i] = 1.6 * tief.schritt(0.6 * w * x + x) + 0.55 * topf.schritt(w * x) + 0.2 * nass.schritt(w * schlag * math.exp(-v * 3.2));
  }
}

/// In einem Schiff, das am Ponton liegt: Das Wasser redet direkt hinter der Wand.
Bus atmoUnterDeck() {
  final n = _n(44), z = KlangZufall(4127), welle = RingKurve(z, n, 15);
  final b = _bett(n, z, [() => Filter.tief(240), () => Filter.hoch(38)], gleich: 0.6, huelle: (i) => 0.24 * (0.4 + 0.8 * welle.bei(i)));
  final wand = Bus(n), innen = Bus(n);
  for (var t = 0.4; t < 43; t += 0.9 + 1.5 * z.naechste()) {
    final g = 0.05 + 0.08 * z.naechste(), lage = z.naechste() < 0.5 ? -0.6 : 0.6;
    wand.mische(_wisch(z, 0.5, Filter.band(430 + 260 * z.naechste(), q: 1.1), ein: 0.05, tau: 0.1), _n(t), g: g, lage: lage);
    for (var k = 0; k < 5; k++) {
      wand.mische(_pfuetze(z), _n(t + 0.05 + 0.3 * z.naechste()), g: 0.6 * g, lage: lage);
    }
  }
  for (final (ab, f) in const [(5.2, 130.0), (16.0, 155.0), (27.3, 120.0), (37.4, 145.0)]) {
    innen.mische(_knarren(z, 1.5, f), _n(ab), g: 0.12, lage: 0.4 * z.rauschen());
  }
  for (final ab in const [9.4, 31.1]) {
    innen.mische(_schlag(0.9, const [(66, 1, 0.3), (118, 0.5, 0.2), (240, 0.2, 0.1)]), _n(ab), g: 0.16);
  }
  // Tassen im Regal, sie nicken.
  for (final t in _zeiten(z, 1, 42, 3.6, streuung: 0.7)) {
    innen.mische(_schlag(0.3, [(2300 + 700 * z.naechste(), 0.5, 0.12), (5100, 0.2, 0.05)]), _n(t), g: 0.012, lage: 0.7);
  }
  _moewe(wand, 12.6, 0.03, 0.2, lacher: 4);
  _moewe(wand, 34.0, 0.025, -0.4);
  wand.filtere([() => Filter.tief(1700)]);
  b.addiere(wand, 0.9);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(0.35, vor: 0.004, dumpf: 0.7, samen: 4128).hall(innen..addiere(wand, 0.5)), 0.25);
  return _fertig(b, -33);
}

// --- Was an einem Fleck klingt ----------------------------------------------------

/// Eine Rinne, die ihren Takt gefunden hat: tropf, tropf, tropf-tropf.
Bus quelleDachrinne() {
  final n = _n(16.8), z = KlangZufall(3137), b = Bus(n);
  for (var k = 0; k < 21; k++) {
    final t = 0.8 * k;
    for (final (v, g) in [(0.0, 0.3), if (k % 3 == 2) (0.27, 0.2)]) {
      final f = 640 * (0.97 + 0.06 * z.naechste());
      b.mische(_schlag(0.4, [(f, 0.8, 0.12), (f * 2.7, 0.3, 0.06), (f * 5.2, 0.15, 0.03)]), _n(t + v), g: g);
      b.mische(_pfuetze(z), _n(t + v + 0.02), g: 0.8 * g);
    }
  }
  return _inMono(b, -31);
}

/// Die Anzeigetafel in der Wartehalle: Alle paar Augenblicke überlegt sie es sich
/// anders, Buchstabe für Buchstabe.
Bus quelleKlapptafel() {
  final n = _n(31), z = KlangZufall(4133), b = Bus(n);
  for (final (ab, zahl) in const [(1.5, 46), (12.6, 24), (20.2, 70)]) {
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      final u = k / zahl;
      b.mische(_schlag(0.09, [(1500 + 900 * z.naechste(), 0.6, 0.018), (3900, 0.3, 0.008), (520, 0.5, 0.022)]), _n(t), g: 0.22 * (0.6 + 0.4 * z.naechste()) * (1 - 0.3 * u));
      b.mische(_wisch(z, 0.03, Filter.hoch(2600), ein: 0.001, tau: 0.006), _n(t), g: 0.12);
      // Am Ende fehlt noch einer, und auf den warten alle.
      t += u < 0.85 ? 0.026 + 0.022 * z.naechste() : 0.07 + 0.09 * z.naechste();
    }
  }
  return _inMono(b, -30);
}

/// Hering in Butter. Fragen Sie nicht.
Bus quelleBratpfanne() {
  final n = _n(24), z = KlangZufall(4153), hitze = RingKurve(z, n, 13);
  final b = _bett(n, z, [() => Filter.hoch(3000), () => Filter.tief(9500)], gleich: 1, rosa: false, huelle: (i) => 0.05 * (0.5 + 0.8 * hitze.bei(i)));
  _tropfen(b, z, jeSekunde: 60, fMin: 1800, fMax: 7000, staerke: 0.2, t60: 0.008, haerte: 4);
  for (final ab in const [6.3, 17.8]) {
    // Einmal wenden: Der Heber kratzt, und dann ist die andere Seite dran.
    b.mische(_wisch(z, 0.35, Filter.band(2600, q: 2), ein: 0.05, tau: 0.09), _n(ab), g: 0.16);
    b.mische(_wisch(z, 1.6, Filter.hoch(2400), ein: 0.02, tau: 0.5), _n(ab + 0.5), g: 0.2);
    b.mische(_schlag(0.35, const [(870, 0.5, 0.14), (2230, 0.35, 0.09), (3900, 0.2, 0.05)]), _n(ab + 0.46), g: 0.12);
  }
  return _inMono(b, -30);
}

/// Barkasse Frieda im Leerlauf. Sie wartet lieber mit laufendem Motor.
Bus quelleBarkasse() {
  // Eine ganze Zahl von Takten, damit die Schleife keine Naht hat.
  final n = _n(20 / 7.4 * 7.4), z = KlangZufall(4157), p = Float64List(n);
  _hafendiesel(p, z, touren: 148 / 20);
  final b = Bus(n)..mische(Probe.mono(p), 0, g: 0.5);
  for (var t = 0.6; t < 19; t += 0.7 + 0.9 * z.naechste()) {
    b.mische(_pfuetze(z), _n(t), g: 0.10);
  }
  return _inMono(b, -29);
}
