part of 'szenen.dart';

// Sendeschluss, zweite Hälfte: Druckmaschinen, vierundzwanzig Glühbirnen, eine
// Spieluhr vor vierzehn Millionen und sechs Wochen später das Tauwetter.

/// Ein Schrei, der nicht der berühmte ist: kürzer, und er hat Schluckauf.
Bus _schluckauf(KlangZufall z) {
  final p = Float64List(_n(2.3));
  void ton(double ab, double dauer, double von, double bis, double a) {
    final s0 = Schwinger(0), form = [Filter.band(1050, q: 2.4), Filter.band(1850, q: 3.4), Filter.band(3150, q: 3.4)], rau = Wanderer(z, 60);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer;
      final q = s0.saege((von + (bis - von) * weich(u / 0.5)) * (1 + 0.02 * rau.schritt() + 0.02 * math.sin(zweiPi * 6.5 * s))) + 0.35 * z.rauschen();
      p[_n(ab) + i] += a * weich(s / 0.03) * weich((dauer - s) / 0.07) * (0.7 * form[0].schritt(q) + form[1].schritt(q) + 0.7 * form[2].schritt(q));
    }
  }

  ton(0.05, 0.62, 520, 880, 0.55);
  // Ein Hickser: die Luft geht hinein, und die Kehle schlägt zu.
  ton(0.86, 0.09, 420, 760, 0.42);
  _stoss(p, z, 0.95, 0.4, 0.004, Filter.band(900, q: 1.2));
  ton(1.18, 0.3, 700, 560, 0.3);
  ton(1.62, 0.08, 400, 720, 0.34);
  _stoss(p, z, 1.7, 0.32, 0.004, Filter.band(880, q: 1.2));
  final wand = Filter.tief(2300, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] = wand.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.012, dumpf: 0.5, samen: 1201), hall: 0.35, nach: 0.9);
}

/// „Halt!“ Drei Druckmaschinen laufen, dann wird eine nach der anderen still.
/// Es kommt aus einem Telefonhörer.
Bus _pressen(KlangZufall z) {
  const ende = 8.6;
  final p = Float64List(_n(ende));
  for (final (takt, tief, a, halt) in const [(5.2, 96.0, 1.0, 2.6), (6.1, 128.0, 0.8, 4.3), (4.4, 74.0, 1.1, 6.0)]) {
    final papier = Filter.band(1500 + 5 * tief, q: 0.6), motor = Schwinger(z.naechste());
    var ph = z.naechste(), schlaege = 0;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, v = s < halt ? 1.0 : math.pow(math.max(0.0, 1 - (s - halt) / 1.7), 1.3).toDouble();
      if (v <= 0) break;
      if ((ph += takt * v / musikRate) >= 1) {
        ph -= 1;
        schlaege++;
        // Zylinder, Greifer, Falz.
        _moden(p, z, s, 0.2 * a * (0.5 + 0.5 * v), [(tief, 1, 0.09), (tief * 2.3, 0.7, 0.06), (tief * 5.1, 0.4, 0.04)]);
        _stoss(p, z, s, 0.16 * a, 0.004, Filter.band(schlaege.isEven ? 1900 : 1300, q: 0.9));
      }
      p[i] += a * v * (0.05 * papier.schritt(z.rauschen()) * (0.6 + 0.4 * math.sin(zweiPi * ph)) + 0.03 * motor.saege(48 + 50 * v));
    }
  }
  // Jemand ruft quer durch den Saal.
  final s0 = Schwinger(0), form = [Filter.band(780, q: 2.4), Filter.band(1250, q: 3), Filter.band(2600, q: 3)];
  for (var i = 0; i < _n(0.55); i++) {
    final s = i / musikRate, q = s0.saege(265 - 60 * s) + 0.4 * z.rauschen();
    p[_n(1.7) + i] += 0.5 * weich(s / 0.03) * weich((0.55 - s) / 0.12) * (form[0].schritt(q) + 0.8 * form[1].schritt(q) + 0.5 * form[2].schritt(q));
  }
  final hall = Raum.neu(1.6, vor: 0.02, dumpf: 0.4, samen: 1202).hall(Bus(p.length, ring: false)..mische(Probe.mono(Float64List.fromList(p)), 0));
  final eng = [Filter.hoch(330), Filter.tief(3000, q: 0.7), Filter.glocke(1400, 5, q: 0.9)];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, roh = 1.5 * (p[i] + 0.35 * hall.l[i]);
    p[i] = eng[2].schritt(eng[1].schritt(eng[0].schritt(roh / (1 + 0.7 * roh.abs())))) + 0.006 * z.rauschen() * weich(s / 0.05) * weich((ende - 0.1 - s) / 0.05);
  }
  _stoss(p, z, ende - 0.12, 0.2, 0.002, Filter.band(1700, q: 1));
  return _raum(p, raum: Raum.neu(0.3, vor: 0.003, dumpf: 0.5, samen: 1203), hall: 0.06, nach: 0.3);
}

/// Drei Glühbirnen, aus der Fassung gedreht: Blech auf Glas, ein Knack, und das
/// Summen wird jedes Mal ein wenig dünner.
Bus _birnen(KlangZufall z) {
  final p = Float64List(_n(5.4));
  const aus = [1.0, 2.6, 4.1];
  for (final (k, t) in aus.indexed) {
    _lampensummen(p, z, 0, t, (s) => 0.024 * weich(s / 0.2) * (s < t - 0.05 ? 1 : math.exp(-(s - t + 0.05) / 0.012)) * (1 - 0.15 * k));
    for (var d = 0; d < 3; d++) {
      final ab = t - 0.78 + 0.24 * d, f = 1650.0 + 180 * d + 90 * k;
      final s0 = Schwinger(z.naechste()), hals = Filter.band(f * 1.6, q: 3), ruck = Wanderer(z, 40);
      for (var i = 0; i < _n(0.15); i++) {
        final s = i / musikRate, u = s / 0.15;
        p[_n(ab) + i] += 0.05 * math.sin(math.pi * u) * (0.3 + 0.7 * ruck.schritt().abs()) * hals.schritt(s0.saege(f * (0.9 + 0.2 * u) + 60 * ruck.schritt()));
      }
      _stoss(p, z, ab, 0.05, 0.002, Filter.band(3400, q: 1));
    }
    _stoss(p, z, t, 0.26, 0.0014, Filter.band(2600, q: 0.8));
    _moden(p, z, t, 0.10, [(3100.0 + 240 * k, 1, 0.16), (5200, 0.6, 0.1)]);
    // Der Glühfaden zittert nach, und die Birne wird auf den Tisch gelegt.
    _moden(p, z, t + 0.02, 0.03, const [(1240, 1, 0.5), (1262, 0.8, 0.5)]);
    _moden(p, z, t + 0.5, 0.05, [(2150.0 + 130 * k, 1, 0.09), (4100, 0.6, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.45, samen: 1204), hall: 0.2, nach: 0.6);
}

/// Das Siegel bricht „mit einem Geräusch, das Poldi sich merkt“.
Bus _siegelbruch(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (final (t, a) in const [(0.06, 0.35), (0.12, 1.0), (0.17, 0.5), (0.31, 0.25)]) {
    _stoss(p, z, t, 0.5 * a, 0.0016, Filter.band(2100, q: 0.9));
    _moden(p, z, t, 0.3 * a, const [(870, 1, 0.03), (1630, 0.8, 0.022), (3900, 0.5, 0.012)]);
  }
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.4 + 0.07 * k + 0.05 * z.naechste(), 0.08 * z.naechste(), 0.001, Filter.band(3600, q: 1.2));
  }
  // Ein einziges Blatt kommt aus dem Umschlag und wird auseinandergefaltet.
  final papier = Filter.band(3300, q: 0.7), h = Wanderer(z, 16);
  for (var i = 0; i < _n(1.3); i++) {
    final s = i / musikRate, u = s / 1.3;
    p[_n(0.95) + i] += 0.10 * math.sin(math.pi * u) * math.pow(h.schritt().abs(), 1.4) * papier.schritt(z.rauschen());
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.016, dumpf: 0.5, samen: 1205), hall: 0.3, nach: 1.1);
}

/// Karl geht durch den Salon von Schloss Dover. Die Tür ist aus Pappe, die
/// Sohlen sind aus Gummi, und es sind sieben Schritte. „Sie klingen nach ihm.“
Bus _siebenschritte(KlangZufall z) {
  final p = Float64List(_n(7.4));
  // Pappe auf einem Rahmen aus Latten.
  _moden(p, z, 0.06, 0.3, const [(118, 1, 0.12), (236, 0.7, 0.09), (402, 0.5, 0.06)]);
  for (var k = 0; k < 5; k++) {
    _moden(p, z, 0.2 + 0.11 * k, 0.10 * (1 - 0.15 * k), [(96.0 + 6 * k, 1, 0.1), (190, 0.5, 0.07)]);
  }
  for (var k = 0; k < 7; k++) {
    final t = 1.25 + 0.74 * k + 0.02 * z.rauschen(), a = 0.62 + 0.38 * k / 6;
    // Weich, schwer, und am Ende jedes Schritts klebt der Gummi ein wenig.
    _moden(p, z, t, 0.5 * a, const [(82, 1, 0.11), (164, 0.6, 0.08), (330, 0.3, 0.05)]);
    _stoss(p, z, t, 0.3 * a, 0.012, Filter.tief(420));
    final s0 = Schwinger(0), quietsch = Filter.band(1500 + 220 * z.naechste(), q: 4);
    for (var i = 0; i < _n(0.07); i++) {
      final s = i / musikRate;
      p[_n(t + 0.24) + i] += 0.045 * a * math.sin(math.pi * s / 0.07) * quietsch.schritt(s0.saege(900 + 2600 * s) + 0.5 * z.rauschen());
    }
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.018, dumpf: 0.5, samen: 1206), hall: 0.32, nach: 1.2);
}

/// Vier Töne aus einer Butterdose. „Dann noch einmal, ganz langsam.“ Beim
/// letzten steht die Walze fast still, und er kommt doch.
Bus _spieluhrlangsam(KlangZufall z) {
  final b = Bus(_n(12.6), ring: false);
  var t = 0.15;
  for (final (k, m) in pausenzeichen.indexed) {
    b.mische(spieluhr(440 * math.pow(2, (m - 69) / 12).toDouble(), 2.4, 0.62 - 0.03 * k, z), _n(t), lage: 0.05 * (k - 1.5));
    t += 0.62;
  }
  t += 0.7;
  for (final (k, m) in pausenzeichen.indexed) {
    b.mische(spieluhr(440 * math.pow(2, (m - 69) / 12).toDouble(), 3.2, 0.55 - 0.05 * k, z), _n(t), lage: 0.05 * (k - 1.5));
    t += const [1.05, 1.35, 1.9, 0.0][k];
  }
  // Die Kurbel und die Zähne auf der Walze.
  final p = Float64List(b.l.length);
  for (var s = 0.05; s < 8.0; s += s < 3.0 ? 0.078 : 0.078 + 0.045 * (s - 3.0)) {
    _stoss(p, z, s, 0.02 + 0.012 * z.naechste(), 0.0012, Filter.band(2700, q: 1.4));
  }
  b.mische(Probe.mono(p), 0);
  b.addiere(Raum.neu(1.7, vor: 0.018, dumpf: 0.45, samen: 1207).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 1.5);
}

/// „Dann ist das Bild weg.“ Ein Punkt in der Mitte, ein Knistern auf dem Glas,
/// und der hohe Ton, den man erst jetzt bemerkt, weil er fehlt.
Bus _bildweg(KlangZufall z) {
  final p = Float64List(_n(3.2));
  for (var i = 0; i < _n(0.9); i++) {
    final s = i / musikRate;
    p[i] += 0.012 * weich(s / 0.2) * (s < 0.7 ? 1 : math.exp(-(s - 0.7) / 0.05)) * math.sin(zweiPi * 11400 * s) + 0.02 * weich(s / 0.2) * (s < 0.7 ? 1 : math.exp(-(s - 0.7) / 0.03)) * math.sin(zweiPi * 100 * s);
  }
  _stoss(p, z, 0.7, 0.4, 0.004, Filter.band(700, q: 0.9));
  _moden(p, z, 0.7, 0.35, const [(64, 1, 0.3), (128, 0.5, 0.2)]);
  for (var i = 0; i < _n(0.35); i++) {
    final s = i / musikRate;
    p[_n(0.7) + i] += 0.05 * math.sin(zweiPi * (900 * s - 1100 * s * s)) * weich((0.35 - s) / 0.2);
  }
  for (var t = 0.75; t < 2.4; t += 0.012 + 0.09 * z.naechste() * (t - 0.6)) {
    _stoss(p, z, t, 0.10 * math.pow(z.naechste(), 2) * math.exp(-(t - 0.75) / 0.8), 0.0006, Filter.hoch(3800));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 1208), hall: 0.14, nach: 0.5);
}

/// „Irgendwo knirscht Kies. Das wird die Maus sein.“
Bus _kiesmaus(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (final (ab, zahl) in const [(0.1, 7), (1.1, 4)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + 0.075 * k;
      for (var i = 0; i < 4; i++) {
        _stoss(p, z, t + 0.012 * i, 0.10 * (0.4 + 0.6 * z.naechste()), 0.0012, Filter.band(2600 + 3000 * z.naechste(), q: 1.6));
      }
      if (k.isEven) _moden(p, z, t, 0.014, [(2870 * (0.95 + 0.1 * z.naechste()), 1, 0.4), (4500, 0.6, 0.3)]);
    }
  }
  return _raum(p, raum: Raum.neu(1.8, vor: 0.02, dumpf: 0.5, samen: 1209), hall: 0.4, nach: 1.1);
}

/// Der Messton zum Testbild.
Bus _testton(KlangZufall z) {
  final p = Float64List(_n(3.0)), leier = Wanderer(z, 0.9);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    ph += 1000 * (1 + 0.0012 * leier.schritt()) / musikRate;
    p[i] = 0.3 * math.sin(zweiPi * ph) * weich((s - 0.08) / 0.004) * weich((2.6 - s) / 0.01) + 0.004 * z.rauschen() * weich((2.9 - s) / 0.1);
  }
  _stoss(p, z, 0.05, 0.25, 0.003, Filter.band(1400, q: 0.9));
  _stoss(p, z, 2.6, 0.3, 0.003, Filter.band(1300, q: 0.9));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 1210), hall: 0.18, nach: 0.6);
}

/// „Also singt ihr. Falsch, aber laut. Bruno auch.“ Die Melodie ist von 1893
/// und gehört allen. Sieben Leute um sechs Uhr früh, jeder fängt an, wo er will.
Bus _geburtstag(KlangZufall z) {
  const lied = [(55, 0.75, 'u'), (55, 0.25, 'e'), (57, 1.0, 'u'), (55, 1.0, 'a'), (60, 1.0, 'i'), (59, 2.0, 'u'), (55, 0.75, 'u'), (55, 0.25, 'e'), (57, 1.0, 'u'), (55, 1.0, 'a'), (62, 1.0, 'i'), (60, 2.4, 'u')];
  const schlag = 0.56;
  final b = Bus(_n(9.4), ring: false);
  for (final (k, (lage, schief, seite, g)) in const [(0, 0.1, -0.5, 1.0), (12, -0.25, 0.4, 0.8), (12, 0.35, -0.1, 0.75), (0, -0.4, 0.7, 0.85), (7, 0.0, -0.8, 0.5), (0, 0.55, 0.15, 0.7), (-12, -0.6, 0.0, 1.25)].indexed) {
    final eigen = KlangZufall(6100 + 17 * k);
    final p = _stimme(eigen, [for (final (m, d, v) in lied) (m + lage, d, v)], schlag * (1 + 0.012 * eigen.rauschen()), tuer: k == 6 ? 1500 : 3800);
    // Wer falsch singt, singt überall gleich falsch: Das Band läuft um so viel schneller.
    final q = Probe.mono(p), v = math.pow(2, schief / 12).toDouble(), aus = Float64List((p.length / v).floor() - 2);
    for (var i = 0; i < aus.length; i++) {
      final x = i * v, j = x.floor();
      aus[i] = q.l[j] + (q.l[j + 1] - q.l[j]) * (x - j);
    }
    b.mische(Probe.mono(aus), _n(0.05 + 0.13 * eigen.naechste() + (k == 6 ? 0.22 : 0)), g: g, lage: seite);
  }
  b.addiere(Raum.neu(1.6, vor: 0.016, dumpf: 0.5, samen: 1211).hall(b), 0.35);
  return b..blende(ein: 0.01, aus: 0.8);
}

/// Der Gong unten an der Station schlägt sieben.
Bus _gongsieben(KlangZufall z) {
  final p = Float64List(_n(10.5));
  for (var k = 0; k < 7; k++) {
    final t = 0.1 + 1.12 * k;
    _moden(p, z, t, 0.34, const [(392, 1, 1.5), (393.4, 0.8, 1.5), (787, 0.45, 0.9), (1184, 0.4, 0.6), (2110, 0.2, 0.3)]);
    _stoss(p, z, t, 0.14, 0.003, Filter.band(1200, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(2.0, vor: 0.03, dumpf: 0.5, samen: 1212), hall: 0.4, nach: 1.6);
}

/// Ein Stück Schnee rutscht vom Dach. „Sie wartet, bis es unten ist.“
Bus _dachschnee(KlangZufall z) {
  final p = Float64List(_n(3.6)), r = RosaRauschen(z), f = Filter.band(420, q: 0.7);
  for (var i = 0; i < _n(1.5); i++) {
    final s = i / musikRate, u = s / 1.5;
    if (i % 64 == 0) f.stimme(Filter.band(300 + 900 * u, q: 0.7));
    p[_n(0.1) + i] += 0.4 * math.pow(u, 1.5) * weich((1 - u) / 0.05) * f.schritt(r.schritt());
  }
  // Einen Atemzug lang nichts. Dann liegt es unten, nass und schwer.
  _moden(p, z, 2.2, 0.7, const [(58, 1, 0.14), (104, 0.6, 0.1)]);
  for (var k = 0; k < 40; k++) {
    final x = math.pow(z.naechste(), 2).toDouble();
    _stoss(p, z, 2.2 + 0.4 * x, 0.35 * (1 - x) * (0.4 + 0.6 * z.naechste()), 0.008, Filter.band(500 + 900 * z.naechste(), q: 0.8));
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.6, samen: 1213), hall: 0.16, nach: 0.7);
}

/// Die Kaffeemaschine zischt genau dann, wenn Enzo etwas sagt. Sie gurgelt,
/// holt Luft und lässt fünf Sekunden lang alles heraus.
Bus _kaffeemaschine(KlangZufall z) {
  const ende = 7.2;
  final p = Float64List(_n(ende));
  final zisch = [Filter.band(3600, q: 0.6), Filter.band(1700, q: 1.3), Filter.band(6200, q: 0.7)], ruck = Wanderer(z, 9);
  for (var i = 0; i < _n(ende - 0.3); i++) {
    final s = i / musikRate, h = 0.25 * weich(s / 0.3) + 0.75 * weich((s - 0.9) / 0.5);
    final aus = weich((ende - 0.5 - s) / 0.5), x = z.rauschen();
    p[i] = h * aus * (0.8 + 0.2 * ruck.schritt()) * (0.42 * zisch[0].schritt(x) + 0.34 * zisch[1].schritt(x) + 0.2 * zisch[2].schritt(x));
  }
  for (var t = 0.05; t < ende - 0.6; t += 0.05 + 0.13 * z.naechste()) {
    _moden(p, z, t, 0.12 * (0.4 + 0.6 * z.naechste()), [(180 + 240 * z.naechste(), 1, 0.05)]);
  }
  for (final t in const [0.02, ende - 0.55]) {
    _moden(p, z, t, 0.2, const [(640, 1, 0.05), (1480, 0.6, 0.04)]);
    _stoss(p, z, t, 0.2, 0.002, Filter.band(2400, q: 0.9));
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.45, samen: 1214), hall: 0.18, nach: 0.6);
}

/// Ein Lastwagen fährt durch die größte Pfütze der Straße.
Bus _lasterpfuetze(KlangZufall z) {
  final p = Float64List(_n(5.6));
  double nah(double s) => math.exp(-math.pow((s - 2.3) / 0.95, 2)) + 0.12 * math.exp(-math.pow((s - 2.6) / 2, 2));
  _rollt(p, z, 0, 5.4, 0.8, nah, motor: 1.3);
  final wasser = [Filter.band(900, q: 0.5), Filter.band(3100, q: 0.5)];
  for (final (ab, a) in const [(2.05, 1.0), (2.42, 0.7)]) {
    for (var i = 0; i < _n(1.1); i++) {
      final s = i / musikRate, x = z.rauschen(), h = weich(s / 0.03) * math.exp(-s / 0.24);
      p[_n(ab) + i] += 0.55 * a * h * (wasser[0].schritt(x) + 0.8 * wasser[1].schritt(x));
    }
    for (var k = 0; k < 40; k++) {
      final x = 0.25 + 0.9 * z.naechste();
      _moden(p, z, ab + x, 0.05 * a * (1.2 - x) * z.naechste(), [(900 + 1900 * z.naechste(), 1, 0.02)]);
    }
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.55, samen: 1215), hall: 0.18, nach: 0.8);
}

/// Vier Tassen unter einer Dachrinne: das Pausenzeichen, rückwärts.
Bus _viertassen(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (var runde = 0; runde < 2; runde++) {
    for (final (k, m) in const [64, 65, 69, 60].indexed) {
      final t = 0.12 + 2.9 * runde + 0.62 * k + 0.02 * z.rauschen(), f = 440 * math.pow(2, (m + 12 - 69) / 12).toDouble();
      // Der Tropfen fällt, die Tasse antwortet, und das Wasser biegt den Ton.
      _stoss(p, z, t, 0.12, 0.0012, Filter.band(4200, q: 0.9));
      _moden(p, z, t + 0.002, 0.24, [(f, 1, 0.55), (f * 2.74, 0.35, 0.22), (f * 5.2, 0.15, 0.1)]);
      _moden(p, z, t + 0.03, 0.09, [(f * 1.5 + 300, 1, 0.03)]);
    }
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.014, dumpf: 0.5, samen: 1216), hall: 0.3, nach: 1.0);
}
