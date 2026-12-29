part of 'szenen.dart';

// „Dein Büro“: Was hereinkommt, macht Geräusche. Eine Geige mit einem einzigen Ton, ein Dackel,
// eine Dusche, die Regen spielt, und eine Eisenbahn mit einem Auftrag.

/// Dein Zimmer: Dielen, Akten, ein Ofen. Es hört gut zu und erzählt wenig weiter.
Raum _imBuero(int samen) => Raum.neu(0.7, vor: 0.009, dumpf: 0.62, samen: samen);

/// Tareks Ton. Er wird langsam wärmer, wie ein Zimmer.
Bus _geigewarm(KlangZufall z) {
  final p = Float64List(_n(6.2)), ton = linie([LinienTon(0.05, 4.6, frequenz(62), 0.5)], LinienArt.geige, z);
  final auf = Filter.tief(900, q: 0.6);
  for (var i = 0; i < math.min(p.length, ton.l.length); i++) {
    final u = klemme(i / _n(4.6), 0, 1);
    // Am Anfang ist nur der Bogen da, dann kommt das Holz dazu.
    if (i % 64 == 0) auf.stimme(Filter.tief(700 + 3300 * u * u, q: 0.6));
    p[i] = auf.schritt(ton.l[i]) * (0.35 + 0.65 * weich(u / 0.75));
  }
  final b = Bus(p.length, ring: false)..mische(Probe.mono(p), 0);
  // Innen halten sich alle fest: eine Quinte darunter, kaum zu hören.
  b.mische(linie([LinienTon(0, 2.9, frequenz(55), 0.3)], LinienArt.cello, z), _n(1.9), g: 0.24, lage: -0.2);
  b.addiere(_imBuero(4201).hall(b), 0.5);
  return b..blende(ein: 0.02, aus: 1.2);
}

/// Bis fünf hört man nur zwei Bleistifte. Sie warten aufeinander, ohne es zu merken.
Bus _zweibleistifte(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  for (final (lage, hoch, zuege) in const [
    (-0.45, 3100.0, [(0.1, 0.42), (0.6, 0.25), (0.92, 0.5), (2.55, 0.35), (2.98, 0.3), (4.1, 0.55)]),
    (0.5, 4300.0, [(1.55, 0.2), (1.8, 0.24), (2.1, 0.3), (3.4, 0.22), (3.68, 0.3), (4.55, 0.35)]),
  ]) {
    final p = Float64List(_n(5.2));
    for (final (ab, lang) in zuege) {
      _stoss(p, z, ab, 0.05, 0.002, Filter.band(1900, q: 0.8));
      _federzug(p, z, ab, lang, 0.5, hoch: hoch);
      _wusch(p, z, ab, lang, 0.02, Filter.band(700, q: 0.7));
    }
    b.mische(Probe.mono(p), 0, lage: lage);
  }
  b.addiere(_imBuero(4202).hall(b), 0.2);
  return b..blende(ein: 0.002, aus: 0.4);
}

/// Paragraf schnarcht. Für einen Dackel ist das eine ganze Menge.
Bus _dackelschnarcht(KlangZufall z) {
  final p = Float64List(_n(5.0));
  final gaumen = Filter.band(720, q: 1.4), nase = Filter.band(1650, q: 1.4), hauch = Filter.band(2300, q: 0.8), s1 = Schwinger(0), wand = Wanderer(z, 11);
  for (final (ab, a) in const [(0.1, 1.0), (1.9, 0.8), (3.5, 0.9)]) {
    for (var i = 0; i < _n(0.7); i++) {
      final u = i / _n(0.7), x = s1.saege(96 * (1 + 0.25 * u + 0.08 * wand.schritt()));
      p[_n(ab) + i] += a * math.pow(math.sin(math.pi * u), 1.3) * (0.7 * gaumen.schritt(x) + 0.5 * nase.schritt(z.rauschen() * (0.3 + 0.7 * x)));
    }
    for (var i = 0; i < _n(0.55); i++) {
      final u = i / _n(0.55);
      p[_n(ab + 0.78) + i] += 0.14 * a * math.pow(math.sin(math.pi * u), 0.8) * hauch.schritt(z.rauschen()) * (0.7 + 0.3 * math.sin(zweiPi * 21 * i / musikRate));
    }
  }
  // Im Traum läuft er noch ein bisschen: vier Krallen auf Korb.
  for (final t in const [3.02, 3.1, 3.2, 3.27]) {
    _stoss(p, z, t, 0.13, 0.003, Filter.band(2100, q: 0.9));
  }
  return _raum(p, raum: _imBuero(4203), hall: 0.22, nach: 0.6);
}

/// Es regnet nicht. Marlies stellt die Dusche an und macht die Tür auf.
Bus _duscheregnet(KlangZufall z) {
  const lang = 7.6;
  final l = Float64List(_n(lang)), r = Float64List(_n(lang));
  for (final (nr, p) in [l, r].indexed) {
    final strahl = Filter.band(3400, q: 0.5), wanne = Filter.band(760, q: 0.7), tuer = Filter.tief(500, q: 0.6), wand = Wanderer(z, 5);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, offen = weich((s - 2.1) / 1.1), an = weich((s - 0.55) / 0.8);
      if (i % 64 == 0) tuer.stimme(Filter.tief(420 + 6200 * offen * offen, q: 0.6));
      p[i] = an * (0.45 + 0.55 * offen) * tuer.schritt((0.5 + 0.1 * wand.schritt()) * strahl.schritt(z.rauschen()) + 0.4 * wanne.schritt(z.rauschen()));
    }
    for (var t = 1.0 + 0.1 * nr; t < lang - 0.4; t += 0.02 + 0.09 * z.naechste()) {
      _stoss(p, z, t, 0.16 * z.naechste() * (t < 2.2 ? 0.25 : 1), 0.003, Filter.band(1500 + 2800 * z.naechste(), q: 1.4));
    }
    // Der Hahn, und die Angel der Tür.
    _angel(p, z, 0.1, 0.3, 0.09, 1200, 1500);
    _angel(p, z, 2.1, 0.8, 0.06, 430, 610, ruck: 17);
  }
  final b = Bus(_n(lang) + _n(0.6), ring: false)..mische(Probe(l, r), 0);
  b.addiere(_gekachelt(4204).hall(b), 0.45);
  return b..blende(ein: 0.002, aus: 1.6);
}

/// Das Haus steht einen halben Ton zu tief. Ein Kärtchen unter die Treppe, dann seufzt es, und
/// Kessel, Stufe und Uhr sind sich einig.
Bus _hausseufzt(KlangZufall z) {
  const lang = 7.0;
  final p = Float64List(_n(lang));
  _wusch(p, z, 0.02, 0.35, 0.16, Filter.band(2600, q: 0.7), ein: 0.6);
  _stoss(p, z, 0.4, 0.4, 0.006, Filter.band(380, q: 0.8));
  final ph = [0.0, 0.0, 0.0], luft = Filter.band(520, q: 1.1), wand = Wanderer(z, 2);
  for (var i = _n(0.6); i < p.length; i++) {
    final s = i / musikRate - 0.6, da = weich((s - 0.9) / 1.5), h = weich(s / 0.7) * weich((lang - 0.6 - s) / 2.4);
    for (final (k, (von, bis, a)) in const [(49.35, 50.0, 0.13), (71.2, 75.0, 0.10), (93.0, 100.0, 0.08)].indexed) {
      final f = 2 * (von + (bis - von) * da);
      ph[k] += f * (1 + 0.0015 * wand.schritt() * (1 - da)) / musikRate;
      p[i] += h * a * (math.sin(zweiPi * ph[k]) + 0.4 * math.sin(2 * zweiPi * ph[k]) + 0.16 * math.sin(3 * zweiPi * ph[k]));
    }
    // Der Seufzer selbst: alles Holz lässt gleichzeitig los.
    p[i] += 0.8 * luft.schritt(z.rauschen()) * math.pow(math.sin(math.pi * klemme(s / 1.9, 0, 1)), 1.6);
  }
  _knarzt(p, z, 0.7, 1.3, 26, 3.4, f: 300);
  // Und die Uhr tickt genau darin.
  for (var k = 0; k < 4; k++) {
    final t = 3.0 + 0.8 * k;
    _stoss(p, z, t, 0.16, 0.0015, Filter.band(2300, q: 1));
    _moden(p, z, t, 0.1, [(k.isEven ? 800 : 600, 1, 0.06), (1800, 0.3, 0.03)]);
  }
  return _raum(p, raum: _treppenhaus(), hall: 0.4, nach: 1.2);
}

/// Um halb fünf fährt der erste Brief durch. Die Lokomotive passt in eine Tasse.
Bus _modellbahn(KlangZufall z) {
  const lang = 6.4;
  final b = Bus(_n(lang) + _n(0.6), ring: false);
  double nah(double s) => math.exp(-math.pow((s - 3.0) / 1.7, 2));
  final p = Float64List(_n(lang)), l = Schwinger(0), motor = Filter.band(1300, q: 1.5), gleis = Filter.band(3000, q: 0.8);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = nah(s) * weich(s / 0.4) * weich((lang - s) / 0.6);
    p[i] = h * (0.16 * motor.schritt(l.saege(176 + 9 * nah(s))) + 0.05 * gleis.schritt(z.rauschen()));
  }
  // Drei Wagen, zwei Achsen, ein Schienenstoß nach dem anderen.
  for (var t = 0.25; t < lang - 0.4; t += 0.62) {
    for (final (k, d) in const [0.0, 0.07, 0.19, 0.26, 0.38, 0.45].indexed) {
      _moden(p, z, t + d, 0.32 * nah(t + d) * (k.isEven ? 1 : 0.75), const [(2650, 1, 0.022), (4300, 0.5, 0.012), (1150, 0.6, 0.02)]);
    }
  }
  _dampfpfiff(p, z, 1.5, 0.16, 0.16, rohre: const [1975, 2349]);
  _dampfpfiff(p, z, 1.78, 0.34, 0.18, rohre: const [1975, 2349]);
  // Sie fährt einmal quer über den Tisch.
  for (var k = 0; k < 24; k++) {
    final ab = _n(lang * k / 24), n = _n(lang / 24 + 0.02), q = Float64List(n);
    for (var i = 0; i < n && ab + i < p.length; i++) {
      final s = i / musikRate, rand = weich(s / 0.02) * weich((lang / 24 + 0.02 - s) / 0.02);
      q[i] = p[ab + i] * (k == 0 && s < 0.02 ? 1 : rand);
    }
    b.mische(Probe.mono(q), ab, lage: -0.75 + 1.5 * k / 23);
  }
  b.addiere(_imBuero(4206).hall(b), 0.25);
  return b..blende(ein: 0.002, aus: 0.6);
}

/// Es rumpelt. Dann brummt es, tief und zufrieden, bis unters Dach.
Bus _kesselzufrieden(KlangZufall z) {
  const lang = 6.6;
  final p = Float64List(_n(lang));
  for (var k = 0; k < 9; k++) {
    final t = 0.05 + 0.16 * k * (0.8 + 0.3 * z.naechste());
    _stoss(p, z, t, 2.2 * (1 - 0.07 * k), 0.02, Filter.band(130 + 90 * z.naechste(), q: 0.9));
    _moden(p, z, t, 0.5, [(170 + 90 * z.naechste(), 1, 0.16), (430, 0.5, 0.09)]);
  }
  final ph = List<double>.filled(4, 0), wand = Wanderer(z, 1.3), feuer = Filter.band(240, q: 0.7);
  for (var i = _n(1.2); i < p.length; i++) {
    final s = i / musikRate - 1.2, h = weich(s / 1.3) * weich((lang - 1.2 - s) / 1.8), w = wand.schritt();
    for (final (k, (f, a)) in const [(98.0, 0.2), (147.0, 0.12), (196.0, 0.09), (294.0, 0.05)].indexed) {
      // Zufrieden heißt: Er schaukelt ein bisschen.
      ph[k] += f * (1 + 0.002 * w) / musikRate;
      p[i] += h * a * (0.86 + 0.14 * math.sin(zweiPi * 0.9 * s)) * math.sin(zweiPi * ph[k]);
    }
    p[i] += h * 0.5 * feuer.schritt(z.rauschen());
  }
  return _raum(p, raum: _rohrkeller(4207), hall: 0.35, nach: 1.0);
}

/// Es rumpelt. Dann wird das Rohr warm und streckt sich.
Bus _rohrwird(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 5; k++) {
    final t = 0.05 + 0.2 * k * (0.8 + 0.4 * z.naechste());
    _stoss(p, z, t, 1.7 * (1 - 0.1 * k), 0.018, Filter.band(140 + 80 * z.naechste(), q: 0.9));
  }
  _wusch(p, z, 0.9, 2.6, 0.1, Filter.band(520, q: 1.2), ein: 0.4);
  for (final (t, f) in const [(1.7, 1310.0), (2.25, 1480.0), (2.6, 1390.0), (3.3, 1660.0), (3.45, 1570.0)]) {
    _rohrton(p, z, t, f / 2.2, 0.24);
  }
  return _raum(p, raum: _rohrkeller(4208), hall: 0.3, nach: 0.9);
}

/// Drei Durchschläge, drei Stempel. Beim dritten freut er sich schon.
Bus _dreistempel(KlangZufall z) {
  final p = Float64List(_n(2.8));
  for (final (k, t) in const [0.05, 0.85, 1.6].indexed) {
    _stoss(p, z, t, 0.3, 0.012, Filter.band(520, q: 0.7));
    _moden(p, z, t, 0.2, const [(205, 1, 0.05), (610, 0.4, 0.03)]);
    _stoss(p, z, t + 0.2, 0.7 + 0.12 * k, 0.018, Filter.band(300, q: 0.7));
    _moden(p, z, t + 0.2, 0.5 + 0.08 * k, const [(104, 1, 0.1), (250, 0.6, 0.06), (700, 0.2, 0.03)]);
    if (k < 2) _wusch(p, z, t + 0.42, 0.26, 0.14, Filter.band(2500, q: 0.7), ein: 0.5);
  }
  return _raum(p, raum: _imBuero(4209), hall: 0.22, nach: 0.6);
}

/// Sie beißt in die Birne. Die Birne war reif.
Bus _birnenbiss(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var j = 0; j < 14; j++) {
    final t = 0.05 + 0.011 * j + 0.006 * z.naechste();
    _stoss(p, z, t, 0.5 * (1 - 0.05 * j), 0.004, Filter.band(1300 + 1700 * z.naechste(), q: 0.9));
  }
  _wusch(p, z, 0.18, 0.16, 0.3, Filter.band(2100, q: 0.9), ein: 0.2);
  for (var k = 0; k < 6; k++) {
    final t = 0.62 + 0.3 * k;
    _wusch(p, z, t, 0.13, 0.16 * (1 - 0.1 * k), Filter.band(700, q: 1.1), ein: 0.4);
    _stoss(p, z, t + 0.03, 0.09, 0.004, Filter.band(1900, q: 1));
  }
  return _raum(p, raum: _imBuero(4210), hall: 0.14, nach: 0.4);
}

/// Man hört den Ofen. Man hört die Uhr. Sonst hört man nichts, und das ist viel.
Bus _ofenuhr(KlangZufall z) => _ofenstille(z, 7.0, uhr: true);

/// Der Ofen in der Nacht, als keiner etwas sagt.
Bus _ofenglut(KlangZufall z) => _ofenstille(z, 6.4, uhr: false);

Bus _ofenstille(KlangZufall z, double lang, {required bool uhr}) {
  final p = Float64List(_n(lang)), zug = Filter.tief(260, q: 0.7), hell = Filter.band(1500, q: 0.6), wand = Wanderer(z, 3);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen(), h = weich(s / 0.8) * weich((lang - s) / 1.6);
    p[i] = h * (0.7 + 0.3 * wand.schritt()) * (0.42 * zug.schritt(n) + 0.02 * hell.schritt(n));
  }
  for (var t = 0.4; t < lang - 0.9; t += 0.05 + 0.6 * math.pow(z.naechste(), 2)) {
    _stoss(p, z, t, 0.3 * math.pow(z.naechste(), 2) * weich((lang - t) / 1.5), 0.0016, Filter.band(1600 + 3600 * z.naechste(), q: 0.9));
  }
  // Ein Scheit rutscht nach.
  _stoss(p, z, lang * 0.55, 0.32, 0.012, Filter.band(340, q: 0.8));
  _moden(p, z, lang * 0.55 + 0.05, 0.12, const [(520, 1, 0.05), (1240, 0.4, 0.03)]);
  if (uhr) {
    for (var k = 0; k < 7; k++) {
      final t = 1.3 + 0.75 * k;
      _stoss(p, z, t, 0.13, 0.0015, Filter.band(k.isEven ? 2300 : 1900, q: 1));
      _moden(p, z, t, 0.11, [(k.isEven ? 720 : 590, 1, 0.055), (1700, 0.3, 0.03)]);
    }
  }
  return _raum(p, raum: _imBuero(uhr ? 4211 : 4212), hall: 0.25, nach: 0.7);
}

/// Adnan dreht die Birne heraus, sieht sie an und dreht sie wieder hinein. Die Lampe brennt.
Bus _birnedreht(KlangZufall z) {
  final p = Float64List(_n(5.6));
  void dreht(double ab, int mal, double f0, double df) {
    for (var d = 0; d < mal; d++) {
      final f = f0 + df * d, s0 = Schwinger(z.naechste()), hals = Filter.band(f * 1.6, q: 3), ruck = Wanderer(z, 40);
      for (var i = 0; i < _n(0.17); i++) {
        final u = i / _n(0.17);
        p[_n(ab + 0.25 * d) + i] += 0.12 * math.sin(math.pi * u) * weich(ruck.schritt() + 0.6) * hals.schritt(s0.saege(f * (1 + 0.12 * u)));
      }
    }
  }

  dreht(0.05, 4, 1900, -90);
  _moden(p, z, 1.12, 0.16, const [(3100, 1, 0.09), (5200, 0.4, 0.05)]);
  // Der Faden innen: ein winziges Klingeln, als er sie gegen das Licht hält.
  for (final t in const [1.62, 1.74, 1.83]) {
    _moden(p, z, t, 0.05, const [(6400, 1, 0.05), (8100, 0.5, 0.03)]);
  }
  dreht(2.4, 4, 1600, 110);
  _stoss(p, z, 3.45, 0.4, 0.002, Filter.band(1800, q: 0.8));
  _lampensummen(p, z, 3.46, 2.0, (s) => 0.028 * (0.6 + 0.4 * weich(s / 0.05)) * weich((2.0 - s) / 0.9));
  return _raum(p, raum: _stube(4213), hall: 0.22, nach: 0.6);
}

/// „Frag mich nicht“, aus dem Lautsprecher am Hafen, für ein Ruderboot gepfiffen. Ziemlich falsch.
Bus _ruderhymne(KlangZufall z) {
  final weise = _gepfiffen(z, const [(65, 1), (69, 1), (71, 1), (74, 1.6), (72, 0.8), (68, 1), (65, 2.2)], 0.48);
  final p = Float64List(weise.length + _n(0.3));
  for (var i = 0; i < weise.length; i++) {
    p[i + _n(0.15)] = weise[i];
  }
  _durchsRadio(p, z, rauschen: 0.01);
  _stoss(p, z, 0.02, 0.3, 0.003, Filter.band(1300, q: 0.8));
  final b = Bus(p.length + _n(1.6), ring: false)
    ..mische(Probe.mono(p), 0, g: 0.8)
    // Die Lagerhalle gegenüber pfeift mit, etwas später.
    ..mische(Probe.mono(p), _n(0.34), g: 0.22, lage: 0.6);
  b.addiere(_amKai().hall(b), 0.5);
  // Zwei Möwen haben eine Meinung dazu: Sie sagen nichts.
  return b..blende(ein: 0.002, aus: 1.2);
}

/// Drei Walzer lang beschweren sie sich. Hier ist es eine Zeile, durch zwei Stockwerke, mit guten Schuhen.
Bus _beschwerdewalzer(KlangZufall z) {
  const schlag = 0.4, takte = 6;
  final b = Bus(_n(schlag * 3 * takte + 2.4), ring: false), musik = Bus(b.l.length, ring: false);
  const bass = [53, 48, 53, 46, 48, 53], griff = [[57, 60, 65], [58, 60, 64], [57, 60, 65], [58, 62, 65], [58, 60, 64], [57, 60, 65]];
  for (var t = 0; t < takte; t++) {
    final ab = schlag * 3 * t;
    musik.mische(barklavier(frequenz(bass[t] - 12), schlag * 1.1, 0.5, z), _n(ab), g: 0.7);
    for (final k in const [1, 2]) {
      for (final m in griff[t]) {
        musik.mische(barklavier(frequenz(m + 0.0), schlag * 0.45, 0.3, z), _n(ab + schlag * k), g: 0.32);
      }
    }
  }
  musik.mische(
    linie([
      for (final (s, d, m) in const [(0.0, 2.0, 77), (2.0, 1.0, 76), (3.0, 2.0, 74), (5.0, 1.0, 72), (6.0, 1.5, 69), (7.5, 0.5, 71), (8.0, 1.0, 72), (9.0, 2.6, 74), (12.0, 1.0, 70), (13.0, 1.0, 72), (14.0, 1.0, 76), (15.0, 2.6, 77)])
        LinienTon(schlag * s, schlag * d * 0.96, frequenz(m + 0.0), 0.6),
    ], LinienArt.geige, z),
    0,
    g: 0.5,
  );
  // Die Platte liegt einen Stock tiefer.
  musik.filtere([() => Filter.hoch(190), () => Filter.tief(2300, q: 0.6)]);
  b.addiere(musik, 0.9);
  // Herr Petersen führt, Frau Sommerfeld korrigiert.
  for (var t = 0; t < takte; t++) {
    for (var k = 0; k < 3; k++) {
      final p = Float64List(_n(0.4)), ab = schlag * (3 * t + k);
      _stoss(p, z, 0.03, k == 0 ? 0.5 : 0.24, 0.007, Filter.band(k == 0 ? 210 : 330, q: 0.8));
      _wusch(p, z, 0.04, 0.2, 0.1, Filter.band(1500, q: 0.7), ein: 0.3);
      b.mische(Probe.mono(p), _n(ab), g: 0.7, lage: 0.4 * math.sin(math.pi * t / 3));
      if (t == 3 && k == 1) b.mische(Probe.mono(p), _n(ab + 0.14), g: 0.55, lage: 0.3);
    }
  }
  b.addiere(_imBuero(4215).hall(b), 0.3);
  return b..blende(ein: 0.002, aus: 1.5);
}
