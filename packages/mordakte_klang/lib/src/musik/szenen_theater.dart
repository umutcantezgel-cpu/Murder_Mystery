part of 'szenen.dart';

// Ein Abend in den Kammerspielen: hundertelf Leute, ein Vorhang, der zu früh
// fällt, ein Gong, ein Telefon, das wirklich hinausgeht, und ein Donner aus Blech.

/// Der Saal: roter Samt schluckt viel, die Decke gibt etwas zurück.
Bus _imSaal(Bus b, {double hall = 0.45, double aus = 1.2, int samen = 1640}) {
  final trocken = Bus(b.n, ring: false)..addiere(b);
  b.addiere(Raum.neu(1.3, vor: 0.022, dumpf: 0.6, samen: samen).hall(trocken), hall);
  return b..blende(ein: 0.001, aus: aus);
}

void _wusch(Float64List p, KlangZufall z, double ab, double lang, double a, Filter f, {double ein = 0.3}) {
  final i0 = _n(ab);
  for (var i = 0; i < _n(lang) && i0 + i < p.length; i++) {
    final u = i / _n(lang);
    p[i0 + i] += a * f.schritt(z.rauschen()) * weich(u / ein) * weich((1 - u) / (1 - ein));
  }
}

/// Marlies blättert um. Das Mikrofon liegt sehr nah. Hundertelf Leute
/// erschrecken, und dann lachen sie über sich.
Bus _blattlacht(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), p = Float64List(_n(1.6));
  _wusch(p, z, 0.02, 0.24, 0.5, Filter.band(2100, q: 0.5), ein: 0.4);
  _stoss(p, z, 0.17, 1.1, 0.004, Filter.band(1500, q: 0.5));
  _stoss(p, z, 0.2, 0.7, 0.012, Filter.hoch(2500));
  for (var t = 0.05; t < 0.42; t += 0.012 + 0.02 * z.naechste()) {
    _stoss(p, z, t, 0.28 * z.naechste(), 0.002, Filter.hoch(2900));
  }
  b.mische(Probe.mono(p), 0, g: 0.5);
  // Alle ziehen auf einmal Luft ein, und vierzig Sitze knarren.
  for (var k = 0; k < 40; k++) {
    final q = Float64List(_n(0.45));
    _wusch(q, z, 0, 0.3 + 0.12 * z.naechste(), 0.12, Filter.band(1000 + 1500 * z.naechste(), q: 1.1), ein: 0.7);
    b.mische(Probe.mono(q), _n(0.28 + 0.12 * z.naechste()), g: 0.6, lage: 0.95 * z.rauschen());
  }
  saalLacht(b, z, 1.05, 3.4, leute: 60);
  return _imSaal(b);
}

/// Der ganze Saal lacht, und es ist ein warmes Lachen.
Bus _saallacht(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false);
  saalLacht(b, z, 0.02, 4.0, leute: 76);
  return _imSaal(b, aus: 1.5, samen: 1641);
}

/// Einer lacht und hört sofort wieder auf.
Bus _einerlacht(KlangZufall z) {
  final b = Bus(_n(1.7), ring: false)..mische(gelaechter(z, 142, 2), _n(0.03), g: 0.5, lage: 0.35);
  return _imSaal(b, hall: 0.7, aus: 0.8, samen: 1642);
}

/// Der Vorhang fällt: Ringe, viel Samt, eine Eisenkette im Saum. Und davor dreht
/// jemand an einer Kurbel, und es schneit Papier.
Bus _vorhangschnee(KlangZufall z) {
  final p = Float64List(_n(6.8));
  for (var t = 0.03; t < 1.15; t += 0.03 + 0.03 * z.naechste()) {
    _moden(p, z, t, 0.07 * (0.4 + 0.6 * z.naechste()), [(1900 + 700 * z.naechste(), 1, 0.03), (3900 + 900 * z.naechste(), 0.5, 0.02)]);
  }
  _wusch(p, z, 0.05, 1.5, 0.8, Filter.band(330, q: 0.4), ein: 0.72);
  _wusch(p, z, 0.2, 1.4, 0.35, Filter.band(1100, q: 0.4), ein: 0.8);
  _stoss(p, z, 1.24, 1.6, 0.06, Filter.tief(190));
  _moden(p, z, 1.24, 0.5, const [(54, 1, 0.4), (92, 0.6, 0.25), (171, 0.3, 0.14)]);
  _wusch(p, z, 1.3, 1.2, 0.22, Filter.band(700, q: 0.4), ein: 0.06);
  // Die Kurbel, und bei jeder Runde quietscht sie an derselben Stelle.
  for (var k = 0; k < 6; k++) {
    final t = 2.1 + 0.74 * k;
    for (var i = 0; i < _n(0.2); i++) {
      final s = i / musikRate;
      p[_n(t) + i] += 0.035 * math.sin(zweiPi * (1040 + 260 * s / 0.2) * s) * math.sin(math.pi * s / 0.2);
    }
    _moden(p, z, t + 0.36, 0.06, const [(310, 1, 0.05), (870, 0.6, 0.03)]);
  }
  for (var t = 2.2; t < 6.5; t += 0.006 + 0.018 * z.naechste()) {
    _stoss(p, z, t, 0.05 * z.naechste() * weich((t - 2.2) / 0.8) * weich((6.6 - t) / 1.2), 0.0016, Filter.hoch(3200));
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.022, dumpf: 0.6, samen: 1643), hall: 0.35, nach: 1.2);
}

/// Einer fängt an, und eine halbe Sekunde später reden alle.
Bus _saalredet(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false)..mische(gelaechter(z, 190, 1), _n(0.02), g: 0.16, lage: -0.3);
  saalRedet(b, z, 0.05, 5.8, leute: 90, g: 1.1, an: 1.5);
  return _imSaal(b, aus: 1.8, samen: 1644);
}

/// Ihr Weg, als der Vorhang unten war, von einem Gerät am Bühnenrand gehört:
/// Holz, Schnee, eine Tür und Teppich, Stein, eine Stiege, Sand. Ein Seufzer.
Bus _marliesweg(KlangZufall z) {
  final p = Float64List(_n(9.4));
  var t = 0.1;
  void fern(double a, void Function(double t, double a) schritt, int zahl, double takt) {
    for (var k = 0; k < zahl; k++) {
      schritt(t, a * (0.85 + 0.3 * z.naechste()));
      t += takt * (0.95 + 0.1 * z.naechste());
    }
  }

  void holz(double t, double a) {
    _stoss(p, z, t, 0.5 * a, 0.004, Filter.band(900, q: 0.8));
    _moden(p, z, t, 0.4 * a, const [(118, 1, 0.09), (262, 0.6, 0.06), (540, 0.3, 0.03)]);
  }

  void schnee(double t, double a) {
    for (var j = 0; j < 40; j++) {
      _stoss(p, z, t + 0.2 * math.pow(z.naechste(), 0.8), 0.2 * a * z.naechste(), 0.002, Filter.hoch(2600));
    }
    _stoss(p, z, t, 0.2 * a, 0.03, Filter.band(420, q: 0.8));
  }

  void teppich(double t, double a) => _stoss(p, z, t, 0.55 * a, 0.022, Filter.tief(260));
  void stein(double t, double a) {
    _stoss(p, z, t, 0.4 * a, 0.0025, Filter.band(2300, q: 0.9));
    _moden(p, z, t, 0.2 * a, const [(430, 1, 0.03), (1260, 0.5, 0.02)]);
  }

  void sand(double t, double a) => _wusch(p, z, t, 0.34, 0.24 * a, Filter.band(3300, q: 0.6), ein: 0.3);

  fern(1.0, holz, 2, 0.42);
  fern(0.95, schnee, 3, 0.44);
  // Die schmale Tür: anheben und dabei wollen.
  _moden(p, z, t, 0.2, const [(240, 1, 0.08), (690, 0.6, 0.05)]);
  _stoss(p, z, t + 0.16, 0.3, 0.01, Filter.band(500, q: 0.8));
  t += 0.5;
  fern(0.8, teppich, 2, 0.42);
  fern(0.62, stein, 4, 0.36);
  t += 0.15;
  fern(0.55, sand, 3, 0.76);
  _wusch(p, z, t - 0.1, 1.1, 0.16, Filter.band(840, q: 1.0), ein: 0.35);
  final geraet = [Filter.hoch(170), Filter.tief(5200)];
  for (var i = 0; i < p.length; i++) {
    var x = p[i] + 0.0035 * z.rauschen();
    for (final f in geraet) {
      x = f.schritt(x);
    }
    p[i] = x;
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.015, dumpf: 0.6, samen: 1645), hall: 0.3, nach: 0.8);
}

/// Die Wählscheibe schnurrt, vier Mal, und der Saal zählt mit, ohne es zu merken.
Bus _saalwaehlt(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false), p = Float64List(_n(7.2));
  var t = 0.05;
  for (final ziffer in const [4, 2, 6, 3]) {
    // Aufziehen …
    for (var k = 0; k < ziffer + 2; k++) {
      _stoss(p, z, t + 0.035 * k, 0.12, 0.002, Filter.band(2600, q: 1));
    }
    t += 0.035 * (ziffer + 2) + 0.07;
    _moden(p, z, t, 0.16, const [(980, 1, 0.02), (2400, 0.5, 0.012)]);
    t += 0.05;
    // … und zurückschnurren, zehn Ziffern in der Sekunde.
    final ab = t;
    for (var k = 0; k < ziffer; k++) {
      _moden(p, z, t, 0.22, const [(620, 1, 0.016), (1730, 0.6, 0.012), (3300, 0.3, 0.007)]);
      _stoss(p, z, t + 0.05, 0.12, 0.002, Filter.band(1500, q: 1));
      t += 0.1;
    }
    _moden(p, z, t + 0.03, 0.2, const [(410, 1, 0.03), (1100, 0.5, 0.02)]);
    for (var i = _n(ab); i < _n(t); i++) {
      p[i] += 0.02 * math.sin(zweiPi * 148 * i / musikRate) * (1 + math.sin(zweiPi * 20 * i / musikRate));
    }
    // Fünfzig Lippen sagen eine Zahl, keine davon laut.
    for (var k = 0; k < 34; k++) {
      final q = Float64List(_n(0.34));
      _wusch(q, z, 0, 0.2 + 0.1 * z.naechste(), 0.1, Filter.band(1300 + 2300 * z.naechste(), q: 1.5), ein: 0.25);
      b.mische(Probe.mono(q), _n(t + 0.08 + 0.12 * z.naechste()), g: 0.5, lage: 0.95 * z.rauschen());
    }
    t += 0.5;
  }
  b.mische(Probe.mono(p), 0, g: 0.8);
  return _imSaal(b, aus: 0.9, samen: 1646);
}

/// Es tutet, einmal. Dann nimmt jemand ab.
Bus _tutet(KlangZufall z) {
  final p = Float64List(_n(2.3)), schmal = [Filter.hoch(330), Filter.tief(2800)];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = 0.3 * math.sin(zweiPi * 425 * s) * weich((s - 0.03) / 0.01) * weich((1.03 - s) / 0.01) + 0.012 * z.rauschen();
  }
  _stoss(p, z, 1.5, 0.7, 0.004, Filter.band(1300, q: 0.8));
  _stoss(p, z, 1.58, 0.4, 0.006, Filter.band(900, q: 0.8));
  for (var i = 0; i < p.length; i++) {
    for (final f in schmal) {
      p[i] = f.schritt(p[i]);
    }
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.022, dumpf: 0.6, samen: 1647), hall: 0.4, nach: 0.7);
}

/// Der Regler geht herunter, das Licht hört auf zu singen, und dann hört man
/// hundertelf Leute atmen und irgendwo ein Tuch.
Bus _saaldunkel(KlangZufall z) {
  final b = Bus(_n(8.2), ring: false), p = Float64List(_n(3.4));
  for (var t = 0.03; t < 1.5; t += 0.045 + 0.02 * z.naechste()) {
    _stoss(p, z, t, 0.10, 0.004, Filter.band(1800, q: 0.7));
  }
  _moden(p, z, 1.56, 0.3, const [(330, 1, 0.04), (960, 0.5, 0.025)]);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, a = 0.05 * weich(s / 0.05) * weich((1.8 - s) / 1.7);
    p[i] += a * (math.sin(zweiPi * 100 * s) + 0.6 * math.sin(zweiPi * 300 * s) + 0.3 * math.sin(zweiPi * 700 * s));
  }
  b.mische(Probe.mono(p), 0, g: 0.6, lage: 0.2);
  saalAtmet(b, z, 1.4, 6.6, leute: 60, g: 3.4);
  final tuch = Float64List(_n(1.2));
  _wusch(tuch, z, 0, 0.4, 0.16, Filter.band(2200, q: 0.6));
  _wusch(tuch, z, 0.5, 0.24, 0.3, Filter.band(620, q: 1.6), ein: 0.2);
  b.mische(Probe.mono(tuch), _n(5.3), g: 0.6, lage: -0.45);
  return _imSaal(b, hall: 0.3, aus: 1.6, samen: 1648);
}

/// Erst klatscht einer, dann stehen alle, und hundertelf Sitze klappen hoch.
Bus _saalsteht(KlangZufall z) {
  final b = Bus(_n(9.6), ring: false);
  saalKlatscht(b, z, 0.02, 8.8, leute: 90, g: 0.9, an: 1.6, aus: 3.4);
  final p = Float64List(_n(3.2));
  for (var k = 0; k < 60; k++) {
    final t = 1.1 + 1.7 * math.pow(z.naechste(), 0.8);
    _moden(p, z, t, 0.05 + 0.07 * z.naechste(), [(102 + 30 * z.naechste(), 1, 0.06), (260, 0.4, 0.04), (640, 0.2, 0.02)]);
  }
  b.mische(Probe.mono(p), 0, g: 0.8);
  return _imSaal(b, hall: 0.55, aus: 2.6, samen: 1649);
}

/// Die Uhr im Foyer holt aus. Es kommt nur ein Husten, und noch einer.
Bus _huestuhr(KlangZufall z) {
  final p = Float64List(_n(2.5));
  for (var t = 0.03; t < 0.85; t += 0.05) {
    _moden(p, z, t, 0.10 + 0.06 * t, [(1350 + 200 * z.naechste(), 1, 0.012), (430, 0.6, 0.012)]);
  }
  for (final (t, a) in const [(1.0, 1.0), (1.38, 0.7)]) {
    _stoss(p, z, t, 0.9 * a, 0.045, Filter.band(720, q: 1.1));
    _moden(p, z, t, 0.3 * a, const [(196, 1, 0.12), (311, 0.7, 0.16), (740, 0.3, 0.08), (1660, 0.15, 0.06)]);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.018, dumpf: 0.5, samen: 1650), hall: 0.35, nach: 1.0);
}

/// Ein Blech, so groß wie eine Tür, kräftig gerüttelt.
Float64List _blechdonner(KlangZufall z, double lang) {
  final p = Float64List(_n(lang + 1.6)), wand = Wanderer(z, 9), tief = Filter.tief(210), mitte = Filter.band(480, q: 0.6), blech = Filter.band(1700, q: 0.8);
  final eigen = [for (var k = 0; k < 14; k++) (38 + 21.0 * k * (1 + 0.035 * k) + 6 * z.rauschen(), 1 / (1 + 0.35 * k), z.naechste())];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen(), biegen = 1 + 0.06 * math.sin(zweiPi * 3.1 * s) + 0.03 * wand.schritt();
    // Jeder Ruck läuft durch das Blech, und zwei Sekunden lang wird es mehr.
    final ruck = math.pow(0.5 + 0.5 * math.sin(zweiPi * 3.1 * s - 1.2), 2), h = weich(s / 0.5) * math.exp(-math.max(0, s - lang * 0.55) / 0.8) * (0.45 + 0.55 * ruck);
    var toene = 0.0;
    for (final (f, a, ph) in eigen) {
      toene += a * math.sin(zweiPi * (f * s + ph) + 3.4 * biegen * math.sin(zweiPi * 3.1 * s + ph));
    }
    p[i] = h * (0.16 * toene + 1.5 * tief.schritt(x) + 0.7 * mitte.schritt(x) + 0.16 * blech.schritt(x) * ruck);
  }
  return p;
}

Bus _donnerblech(KlangZufall z) => _raum(_blechdonner(z, 4.4), raum: Raum.neu(2.6, vor: 0.03, dumpf: 0.55, samen: 1651), hall: 0.55, nach: 1.8);

/// Dasselbe, fünf Sekunden später, durch ein Telefon in einem kleinen Radio.
Bus _donnerfunk(KlangZufall z) {
  final p = _blechdonner(z, 3.6), schmal = [Filter.hoch(380), Filter.tief(2700), Filter.glocke(900, 6, q: 1)];
  for (var i = 0; i < p.length; i++) {
    var x = 1.6 * p[i] + 0.012 * z.rauschen();
    for (final f in schmal) {
      x = f.schritt(x);
    }
    p[i] = x / (1 + x.abs());
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.5, samen: 1652), hall: 0.2, nach: 0.8);
}

/// Ein Hörer schwingt an einer Wand, langsam und immer langsamer.
Bus _hoererschwingt(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _moden(p, z, 0.04, 0.2, const [(520, 1, 0.06), (1340, 0.6, 0.04), (170, 0.7, 0.08)]);
  var t = 0.62, takt = 0.74, a = 0.6;
  while (t < 6.8) {
    _moden(p, z, t, 0.32 * a, const [(500, 1, 0.06), (1290, 0.5, 0.04), (165, 0.7, 0.08)]);
    if (a > 0.35) _moden(p, z, t + 0.11, 0.12 * a, const [(540, 1, 0.03), (1400, 0.5, 0.02)]);
    t += takt;
    takt *= 1.13;
    a *= 0.8;
  }
  final schmal = [Filter.hoch(300), Filter.tief(3300)];
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.0025 * z.rauschen();
    for (final f in schmal) {
      p[i] = f.schritt(p[i]);
    }
  }
  return _raum(p, raum: Raum.neu(2.4, vor: 0.04, dumpf: 0.45, samen: 1653), hall: 0.5, nach: 1.2);
}

/// Papierschnee rutscht vom Dach des Brunnens. Wer das hört, ist sehr still.
Bus _papierrutscht(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (var t = 0.05; t < 3.3; t += 0.004 + 0.03 * z.naechste()) {
    final h = math.pow(math.sin(math.pi * math.min(1, t / 3.3)), 1.3);
    _stoss(p, z, t, 0.12 * h * z.naechste(), 0.0022, Filter.hoch(2400 + 2000 * z.naechste()));
  }
  _wusch(p, z, 0.5, 2.2, 0.05, Filter.band(2600, q: 0.5), ein: 0.5);
  return _raum(p, raum: Raum.neu(1.8, vor: 0.024, dumpf: 0.5, samen: 1654), hall: 0.35, nach: 1.0);
}

/// Sie hat ihre Tasse abstellen wollen und die Untertasse verfehlt.
Bus _untertasse(KlangZufall z) {
  final p = Float64List(_n(2.7));
  _stoss(p, z, 0.03, 0.2, 0.001, Filter.hoch(5200));
  _moden(p, z, 0.03, 0.4, const [(2120, 1, 0.2), (3480, 0.6, 0.14), (5560, 0.3, 0.08), (410, 0.4, 0.05)]);
  _moden(p, z, 0.17, 0.35, const [(196, 1, 0.07), (520, 0.6, 0.04), (1650, 0.4, 0.06)]);
  // Die Untertasse kreiselt und braucht eine Weile, bis sie sich beruhigt.
  var t = 0.3, takt = 0.17, a = 0.24;
  while (t < 1.7) {
    _moden(p, z, t, a, [(2480 + 90 * z.naechste(), 1, 0.05), (3900, 0.5, 0.03)]);
    t += takt;
    takt *= 0.9;
    a *= 0.93;
    if (takt < 0.03) break;
  }
  for (final tr in const [1.75, 2.02, 2.38]) {
    _moden(p, z, tr, 0.06, const [(1150, 1, 0.05), (2050, 0.4, 0.03)]);
  }
  return _raum(p, raum: Raum.neu(1.8, vor: 0.024, dumpf: 0.5, samen: 1655), hall: 0.3, nach: 0.8);
}

/// Eine Scheibe aus Bronze, so groß wie ein Wagenrad.
Bus _theatergong(KlangZufall z) {
  final p = Float64List(_n(4.8));
  _stoss(p, z, 0.02, 0.5, 0.03, Filter.tief(340));
  for (final (f, a, t60, spaet) in const [(87.3, 0.9, 5.2, 0.0), (131.4, 0.6, 4.4, 0.02), (174.9, 0.7, 4.0, 0.03), (221.0, 0.45, 3.6, 0.06), (297.0, 0.4, 3.0, 0.1), (381.0, 0.34, 2.6, 0.16), (512.0, 0.26, 2.1, 0.22), (694.0, 0.2, 1.7, 0.3), (931.0, 0.13, 1.3, 0.36), (1270.0, 0.08, 1.0, 0.4)]) {
    // Die hohen Töne kommen später als der Schlag, das macht einen Gong aus.
    for (final verstimmt in const [0.9985, 1.0015]) {
      final i0 = _n(0.02), ph = z.naechste();
      for (var i = 0; i0 + i < p.length; i++) {
        final s = i / musikRate;
        p[i0 + i] += 0.16 * a * math.sin(zweiPi * (f * verstimmt * s + ph)) * weich(s / (0.006 + spaet)) * math.exp(-6.9 * s / t60);
      }
    }
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.5, samen: 1656), hall: 0.3, nach: 1.4);
}

/// Rot auf Rot. Dann der Hörer, und es tutet, tief und geduldig.
Bus _freizeichen(KlangZufall z) {
  final p = Float64List(_n(4.3)), schmal = [Filter.hoch(280), Filter.tief(2600)];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = 0.2 * (math.sin(zweiPi * 425 * s) + 0.1 * math.sin(zweiPi * 850 * s)) * weich((s - 1.25) / 0.02) * weich((4.1 - s) / 0.4);
    for (final f in schmal) {
      p[i] = f.schritt(p[i]);
    }
  }
  _moden(p, z, 0.03, 0.4, const [(720, 1, 0.03), (1890, 0.7, 0.02), (260, 0.5, 0.04)]);
  _stoss(p, z, 0.1, 0.4, 0.002, Filter.band(2400, q: 1));
  _moden(p, z, 0.82, 0.3, const [(340, 1, 0.05), (890, 0.7, 0.04), (2100, 0.3, 0.02)]);
  _moden(p, z, 0.84, 0.05, const [(1480, 1, 0.6), (1870, 0.8, 0.5)]);
  return _raum(p, raum: Raum.neu(1.3, vor: 0.022, dumpf: 0.6, samen: 1657), hall: 0.25, nach: 0.6);
}

/// Unter der Bühne klopft es an ein Rohr: drei Mal, Pause, drei Mal.
Bus _rohrdreimal(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (ab, a) in const [(0.04, 1.0), (2.3, 0.9)]) {
    for (var k = 0; k < 3; k++) {
      final t = ab + 0.44 * k;
      _moden(p, z, t, 0.3 * a, const [(412, 1, 0.5), (1090, 0.7, 0.34), (2050, 0.36, 0.2), (3340, 0.16, 0.1)]);
      _stoss(p, z, t, 0.4 * a, 0.004, Filter.band(700, q: 0.8));
    }
  }
  final decke = Filter.tief(2600);
  for (var i = 0; i < p.length; i++) {
    p[i] = decke.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.018, dumpf: 0.55, samen: 1658), hall: 0.5, nach: 1.0);
}

/// Der mittlere Regler geht hoch, ganz langsam, und hält kurz vor dem Ende an:
/// Ein Nachmittag im September ist fast eine Quinte.
Bus _reglerhoch(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (var t = 0.05; t < 2.5; t += 0.06 + 0.03 * z.naechste()) {
    _stoss(p, z, t, 0.09, 0.005, Filter.band(1500, q: 0.7));
  }
  _moden(p, z, 2.56, 0.16, const [(300, 1, 0.04), (870, 0.5, 0.02)]);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, a = 0.05 * weich(s / 2.5) * weich((4.7 - s) / 1.4), hell = weich((s - 0.6) / 1.9);
    p[i] += a * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s) + hell * (0.5 * math.sin(zweiPi * 300 * s) + 0.28 * math.sin(zweiPi * 600 * s) + 0.12 * math.sin(zweiPi * 900 * s)));
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.5, samen: 1659), hall: 0.22, nach: 0.6);
}

/// Der Vorhang geht auf: Ringe, ein Seil über einer Rolle, und der Saal hält die Luft an.
Bus _vorhangauf(KlangZufall z) {
  final p = Float64List(_n(3.2));
  for (var t = 0.05; t < 2.3; t += 0.05 + 0.03 * z.naechste()) {
    _moden(p, z, t, 0.05 * (0.4 + 0.6 * z.naechste()) * weich((2.5 - t) / 0.6), [(1750 + 600 * z.naechste(), 1, 0.03), (3700 + 900 * z.naechste(), 0.5, 0.02)]);
  }
  _wusch(p, z, 0.05, 2.4, 0.5, Filter.band(420, q: 0.4), ein: 0.4);
  _wusch(p, z, 0.1, 2.3, 0.2, Filter.band(1300, q: 0.4), ein: 0.35);
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.12 + 0.26 * k, 0.07, [(520.0 + 14 * k, 1, 0.03), (1240.0 + 25 * k, 0.5, 0.02)]);
  }
  _stoss(p, z, 2.48, 0.5, 0.03, Filter.tief(240));
  return _raum(p, raum: Raum.neu(1.3, vor: 0.022, dumpf: 0.6, samen: 1660), hall: 0.35, nach: 0.8);
}

/// Die kleine Lampe rutscht ihr aus der Hand und bleibt heil.
Bus _lampefaellt(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (t, a) in const [(0.03, 1.0), (0.27, 0.6), (0.41, 0.4), (0.5, 0.25)]) {
    _moden(p, z, t, 0.35 * a, const [(640, 1, 0.09), (1490, 0.8, 0.07), (2870, 0.5, 0.05), (190, 0.5, 0.05)]);
    _stoss(p, z, t, 0.3 * a, 0.003, Filter.band(1700, q: 0.8));
  }
  for (var k = 0; k < 8; k++) {
    _moden(p, z, 0.62 + 0.07 * k, 0.05 * (1 - 0.1 * k), const [(980, 1, 0.02), (2100, 0.5, 0.014)]);
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.6, samen: 1661), hall: 0.25, nach: 0.6);
}
