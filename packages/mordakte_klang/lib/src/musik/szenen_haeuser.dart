part of 'szenen.dart';

// Die gespielten Anfänge der Akten ab Kapitel 2 (`lib/geschichte/ankunft/ravensmoor_….dart`, `nachtexpress_….dart`): Jedes
// Geräusch läuft im Takt des Bilds. Wer dort eine Zeit ändert, zieht hier mit.

/// Atem: [von] ist die Farbe am Anfang, [bis] am Ende.
void _atmet(Float64List p, KlangZufall z, double ab, double lang, double a, double von, double bis, {double ein = 0.3}) {
  final f1 = Filter.band(von, q: 1.1), f2 = Filter.band(2.6 * von, q: 0.8);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, x = z.rauschen();
    if (i & 63 == 0) {
      final f = von * math.pow(bis / von, u);
      f1.stimme(Filter.band(f.toDouble(), q: 1.1));
      f2.stimme(Filter.band(2.6 * f, q: 0.8));
    }
    p[_n(ab) + i] += a * weich(u / ein) * weich((1 - u) / (1 - ein)) * (f1.schritt(x) + 0.5 * f2.schritt(x));
  }
}

/// Ravensmoor 2: Das Haus ist auf einmal viel größer. Die Uhr tickt weiter, aber jeder Schlag steht in einem größeren Raum, und
/// weit oben fällt eine Tür zu, von der niemand wusste.
Bus _hauswaechst(KlangZufall z) {
  const lang = 8.2;
  final b = Bus(_n(lang), ring: false);
  for (var gruppe = 0; gruppe < 4; gruppe++) {
    final p = Float64List(_n(lang)), fern = gruppe / 3;
    for (var k = 0; k < 2; k++) {
      final t = 0.04 + 0.94 * (2 * gruppe + k), tief = k.isOdd ? 0.86 : 1.0;
      _stoss(p, z, t, 0.4, 0.0026, Filter.band(1700 * tief, q: 0.9));
      _moden(p, z, t, 0.4, [(312 * tief, 1, 0.07), (806 * tief, 0.6, 0.05), (1930 * tief, 0.3, 0.03)]);
    }
    if (gruppe == 2) {
      // Die Tür, ganz oben.
      _stoss(p, z, 4.42, 0.9, 0.02, Filter.tief(300));
      _moden(p, z, 4.42, 0.6, const [(71, 1, 0.3), (118, 0.8, 0.22), (204, 0.4, 0.14)]);
      _moden(p, z, 4.5, 0.08, const [(1240, 1, 0.05), (2210, 0.5, 0.03)]);
    }
    final dumpf = Filter.tief(6500 - 4600 * fern);
    for (var i = 0; i < p.length; i++) {
      p[i] = dumpf.schritt(p[i]);
    }
    final trocken = Bus(p.length, ring: false)..mische(Probe.mono(p), 0, lage: 0.3 * fern);
    b
      ..addiere(trocken, 1 - 0.72 * fern)
      ..addiere(Raum.neu(0.5 + 3.4 * fern, vor: 0.008 + 0.05 * fern, dumpf: 0.55, samen: 4750 + gruppe).hall(trocken), 0.16 + 0.95 * fern);
  }
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Ravensmoor 2: Seide auf der untersten Stufe. Lady Constance hat noch nie auf einer Treppe gesessen.
Bus _treppensitz(KlangZufall z) {
  final p = Float64List(_n(2.3));
  _wusch(p, z, 0.02, 0.86, 0.34, Filter.band(3300, q: 0.6), ein: 0.5);
  _knistert(p, z, 0.06, 0.8, 46, 0.24, hoch: 3900);
  _stoss(p, z, 0.86, 0.6, 0.024, Filter.tief(230));
  _moden(p, z, 0.86, 0.24, const [(96, 1, 0.16), (188, 0.6, 0.1), (410, 0.25, 0.06)]);
  _ruckt(p, z, 0.9, 0.44, 0.24, 66, 43, 330);
  _wusch(p, z, 1.28, 0.42, 0.14, Filter.band(2800, q: 0.6), ein: 0.3);
  _knistert(p, z, 1.3, 0.4, 26, 0.12, hoch: 3900);
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.5, samen: 4754), hall: 0.34, nach: 1.2);
}

/// Ravensmoor 3: Luft anhalten.
Bus _lufthalten(KlangZufall z) {
  final p = Float64List(_n(1.1));
  _atmet(p, z, 0.02, 0.82, 0.5, 900, 1750, ein: 0.7);
  // Der Mund geht zu.
  _stoss(p, z, 0.86, 0.12, 0.003, Filter.band(900, q: 1));
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4755), hall: 0.12, nach: 0.4);
}

/// Und wieder heraus damit.
Bus _luftraus(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.02, 0.1, 0.004, Filter.band(700, q: 1));
  _atmet(p, z, 0.03, 1.3, 0.6, 1500, 620, ein: 0.12);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4756), hall: 0.12, nach: 0.4);
}

/// Ravensmoor 4: Hinter der Tür pustet jemand, kurz und sehr geübt. Der Docht glimmt noch einen Moment.
Bus _kerzeweg(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _atmet(p, z, 0.02, 0.2, 1.0, 1300, 800, ein: 0.2);
  _wusch(p, z, 0.06, 0.16, 0.7, Filter.tief(240), ein: 0.3);
  _wusch(p, z, 0.2, 1.3, 0.05, Filter.hoch(4200), ein: 0.1);
  _knistert(p, z, 0.24, 1.1, 7, 0.16, hoch: 3400);
  // Es ist eine Tür dazwischen, die nur einen Spalt offen steht.
  final tuer = Filter.tief(2700);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuer.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.014, dumpf: 0.6, samen: 4757), hall: 0.3, nach: 0.7);
}

/// Ravensmoor 4: Lauter kleine Flaschen, die aneinanderstoßen, ein Deckel und zwei Schließen. Dann ist es ein Kasten, den
/// niemand angefasst hat.
Bus _chemiekasten(KlangZufall z) {
  final p = Float64List(_n(1.9));
  _geschirr(p, z, 0.04, 0.4, 13, 0.16);
  _moden(p, z, 0.12, 0.12, const [(2640, 1, 0.12), (5230, 0.4, 0.06)]);
  _stoffreibt(p, z, 0.1, 0.34, 0.12, f: 900);
  _stoss(p, z, 0.56, 0.9, 0.012, Filter.tief(620));
  _moden(p, z, 0.56, 0.46, const [(168, 1, 0.12), (342, 0.8, 0.09), (690, 0.4, 0.06)]);
  _geschirr(p, z, 0.57, 0.12, 6, 0.1);
  for (final (t, f) in const [(0.86, 1.0), (1.05, 1.09)]) {
    _stoss(p, z, t, 0.5, 0.0016, Filter.band(3100 * f, q: 0.8));
    _moden(p, z, t, 0.22, [(1480 * f, 1, 0.04), (3260 * f, 0.7, 0.035), (5400 * f, 0.3, 0.02)]);
  }
  final tuer = Filter.tief(3600);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuer.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.014, dumpf: 0.6, samen: 4758), hall: 0.26, nach: 0.7);
}

/// Ravensmoor 5: Mr Crane stellt eine Flasche hin. Sie ist halb leer, und das hört man auch.
Bus _flaschesteht(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _stoss(p, z, 0.02, 1.0, 0.009, Filter.tief(900));
  _moden(p, z, 0.02, 0.4, const [(148, 1, 0.12), (302, 0.6, 0.08)]);
  _moden(p, z, 0.022, 0.34, const [(1320, 1, 0.34), (2870, 0.6, 0.2), (4610, 0.3, 0.1)]);
  // Die Tropfen schwappen noch dreimal hin und her.
  for (final (t, a) in const [(0.12, 0.34), (0.36, 0.24), (0.61, 0.14), (0.88, 0.07)]) {
    _wusch(p, z, t, 0.2, 0.5 * a, Filter.band(1150, q: 1.4), ein: 0.4);
    _blubb(p, z, t + 0.05, a, 620 + 160 * z.naechste(), 0.03);
    _blubb(p, z, t + 0.1, 0.6 * a, 860 + 160 * z.naechste(), 0.022);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.018, dumpf: 0.5, samen: 4759), hall: 0.32, nach: 1.2);
}

/// Tee, der in eine Tasse läuft: Je voller sie wird, desto höher klingt sie.
void _giesst(Float64List p, KlangZufall z, double ab, double lang, double a, double von, double bis) {
  final strahl = Filter.band(von, q: 3.2), hell = Filter.band(2.3 * von, q: 1.4), wand = Wanderer(z, 17);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, x = z.rauschen();
    if (i & 63 == 0) {
      final f = von * math.pow(bis / von, u);
      strahl.stimme(Filter.band(f.toDouble(), q: 3.2));
      hell.stimme(Filter.band(2.3 * f, q: 1.4));
    }
    p[_n(ab) + i] += a * weich(u / 0.06) * weich((1 - u) / 0.1) * (0.75 + 0.35 * wand.schritt()) * (strahl.schritt(x) + 0.3 * hell.schritt(x));
    if (i % _n(0.045) == 0) _blubb(p, z, ab + i / musikRate, 0.18 * a * weich(u / 0.06) * weich((1 - u) / 0.1) * z.naechste(), (520 + 420 * z.naechste()) * (1 + 0.5 * u), 0.016);
  }
}

/// Ravensmoor 6: Pell gießt zwei Tassen Tee ein. Für zwei, wie immer.
Bus _teezweimal(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (ab, f) in const [(0.02, 1.0), (1.84, 1.06)]) {
    _giesst(p, z, ab, 1.26, 0.6, 620 * f, 1280 * f);
    // Die Kanne hebt sich, ein Tropfen fällt hinterher.
    _blubb(p, z, ab + 1.42, 0.3, 940 * f, 0.03);
    _moden(p, z, ab + 1.42, 0.03, [(2350 * f, 1, 0.1)]);
  }
  // Die Kanne wird abgestellt.
  _stoss(p, z, 3.62, 0.4, 0.01, Filter.tief(700));
  _moden(p, z, 3.62, 0.18, const [(880, 1, 0.2), (1730, 0.6, 0.14), (3120, 0.3, 0.08)]);
  _moden(p, z, 3.7, 0.08, const [(2140, 1, 0.12), (4300, 0.4, 0.06)]);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.018, dumpf: 0.5, samen: 4760), hall: 0.26, nach: 1.0);
}

/// Ravensmoor 6: Das Fenster klemmt, dann läuft es hoch. Draußen ist ein Morgen, und zwei Brachvögel wissen es schon.
Bus _schiebefenster(KlangZufall z) {
  const lang = 5.6;
  final p = Float64List(_n(2.4)), b = Bus(_n(lang), ring: false), aussen = Float64List(_n(lang));
  _ruckt(p, z, 0.02, 0.16, 0.5, 90, 120, 420);
  _stoss(p, z, 0.18, 0.7, 0.012, Filter.tief(520));
  _ruckt(p, z, 0.2, 1.3, 0.16, 58, 132, 540);
  _wusch(p, z, 0.2, 1.3, 0.22, Filter.band(760, q: 0.6), ein: 0.3);
  // Die Gewichte im Rahmen.
  for (final t in const [0.42, 0.83, 1.17]) {
    _stoss(p, z, t, 0.22, 0.016, Filter.tief(330));
    _moden(p, z, t, 0.05, const [(410, 1, 0.06), (930, 0.4, 0.04)]);
  }
  _stoss(p, z, 1.52, 1.0, 0.012, Filter.tief(700));
  _moden(p, z, 1.52, 0.34, const [(134, 1, 0.14), (268, 0.7, 0.1), (1520, 0.15, 0.1), (2480, 0.1, 0.08)]);
  // Luft, wie frisch gewaschen, und die Dachrinne tropft noch.
  final luft = Filter.band(620, q: 0.4), hoch = Filter.hoch(2600), wand = Wanderer(z, 1.6);
  for (var i = 0; i < aussen.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    aussen[i] += weich((s - 0.25) / 1.4) * weich((lang - s) / 1.6) * (0.75 + 0.3 * wand.schritt()) * (0.055 * luft.schritt(x) + 0.012 * hoch.schritt(x));
  }
  for (final (t, f) in const [(1.9, 1640.0), (2.75, 1910.0), (4.05, 1700.0)]) {
    _tropft(aussen, z, t, 0.05, [(f, 1, 0.05), (2.2 * f, 0.4, 0.03)]);
  }
  void ruf(double ab, double a, double h, int triller) {
    var ph = 0.0;
    void ton(double t, double dauer, double von, double bis, double g) {
      for (var i = 0, n = _n(dauer); i < n && _n(t) + i < aussen.length; i++) {
        final u = i / n;
        ph += (von + (bis - von) * weich(u)) * h / musikRate;
        aussen[_n(t) + i] += a * g * math.pow(math.sin(math.pi * u), 0.8) * (math.sin(zweiPi * ph) + 0.12 * math.sin(2 * zweiPi * ph));
      }
    }

    ton(ab, 0.3, 1150, 1240, 0.7);
    ton(ab + 0.34, 0.36, 1300, 2050, 1);
    for (var k = 0; k < triller; k++) {
      ton(ab + 0.82 + 0.1 * k, 0.09, 1720 + 40.0 * k, 2080 + 20.0 * k, 0.8 - 0.07 * k);
    }
  }

  ruf(1.75, 0.075, 1, 7);
  final fern = Raum.neu(2.6, vor: 0.06, dumpf: 0.4, samen: 4762);
  ruf(3.35, 0.032, 1.06, 5);
  final a = Bus(_n(lang), ring: false)..mische(Probe.mono(aussen), 0, lage: 0.2);
  b
    ..mische(Probe.mono(p), 0)
    ..addiere(a, 1)
    ..addiere(fern.hall(a), 0.5)
    ..blende(ein: 0.001, aus: 0.9);
  return b;
}

/// Ravensmoor 7: Eine Tasse im Spülwasser: hinein, einmal herum, mit dem Daumen über den Rand, und auf das Brett.
Bus _tassespuelt(KlangZufall z) {
  final p = Float64List(_n(1.25));
  _stoss(p, z, 0.01, 0.4, 0.012, Filter.band(520, q: 0.8));
  _blubb(p, z, 0.03, 0.4, 330, 0.05);
  _blubb(p, z, 0.09, 0.24, 470, 0.035);
  _wusch(p, z, 0.06, 0.24, 0.34, Filter.band(1250, q: 0.8), ein: 0.4);
  _wusch(p, z, 0.26, 0.2, 0.26, Filter.band(1650, q: 0.8), ein: 0.4);
  _quietschsohle(p, z, 0.42, 0.13, f: 1480);
  for (final (t, f) in const [(0.52, 980.0), (0.6, 1210.0), (0.71, 1090.0)]) {
    _blubb(p, z, t, 0.16, f, 0.018);
  }
  _stoss(p, z, 0.8, 0.24, 0.007, Filter.tief(900));
  _moden(p, z, 0.8, 0.3, const [(2180, 1, 0.26), (4720, 0.5, 0.14), (7100, 0.2, 0.07)]);
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.35, samen: 4763), hall: 0.24, nach: 0.7);
}

/// Ravensmoor 7: Die Katze putzt sich die Pfote und findet sich dabei sehr gut.
Bus _katzeputzt(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (var k = 0; k < 4; k++) {
    _wusch(p, z, 0.03 + 0.17 * k, 0.1, 0.34 - 0.03 * k, Filter.band(2500 + 180.0 * (k % 2), q: 1.1), ein: 0.35);
  }
  final brust = Filter.band(190, q: 0.9), nase = Filter.band(620, q: 0.8);
  for (var i = _n(0.55); i < p.length; i++) {
    final s = i / musikRate - 0.55, takt = (s * 25.5) % 1, x = z.rauschen(), h = weich(s / 0.3) * weich((1.42 - s) / 0.4) * (0.8 + 0.2 * math.sin(zweiPi * 0.9 * s));
    p[i] += h * math.exp(-takt * 6) * (0.9 * brust.schritt(x) + 0.35 * nase.schritt(x));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 4764), hall: 0.14, nach: 0.4);
}

/// Ravensmoor 8: Butter wird hart. Man hört drei Knackse, das Eis darunter tropft zweimal, und sonst hört man, wie still es ist.
Bus _butterhart(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (final (t, a) in const [(1.32, 0.6), (2.64, 0.8), (3.74, 1.0)]) {
    for (final (dt, g, f) in const [(0.0, 1.0, 1.0), (0.034, 0.45, 1.3), (0.052, 0.3, 1.7)]) {
      _stoss(p, z, t + dt, 0.5 * a * g, 0.0011, Filter.band(2400 * f, q: 1));
      _moden(p, z, t + dt, 0.3 * a * g, [(640 * f, 1, 0.026), (1480 * f, 0.6, 0.018)]);
    }
  }
  for (final (t, f) in const [(0.34, 1080.0), (2.02, 1230.0)]) {
    _tropft(p, z, t, 0.2, [(f, 1, 0.09), (2.4 * f, 0.3, 0.05)], platsch: 0.1);
    _blubb(p, z, t + 0.012, 0.14, f, 0.03);
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.45, samen: 4765), hall: 0.4, nach: 1.4);
}

/// Ravensmoor 9: Hinter der Mauer im Nebel fegt jemand, was schon gefegt ist.
Bus _fegtfern(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (var k = 0; k < 6; k++) {
    final t = 0.06 + 0.84 * k + 0.04 * z.naechste(), lang = 0.46 + 0.06 * z.naechste();
    _wusch(p, z, t, lang, 0.6, Filter.band(k.isEven ? 1500 : 1250, q: 0.5), ein: 0.35);
    _wusch(p, z, t, lang, 0.2, Filter.band(480, q: 0.6), ein: 0.35);
  }
  // Er klopft den Besen ab.
  for (final t in const [5.12, 5.27]) {
    _stoss(p, z, t, 0.5, 0.01, Filter.tief(800));
    _moden(p, z, t, 0.16, const [(390, 1, 0.06), (860, 0.5, 0.04)]);
  }
  final nebel = Filter.tief(1900);
  for (var i = 0; i < p.length; i++) {
    p[i] = nebel.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.05, dumpf: 0.6, samen: 4766), hall: 0.75, nach: 1.8);
}

/// Nachtexpress 2: Ein Zug im Schnee hat hundert Geräusche. Hier sind sie, jedes für sich, links, rechts und unter dem Sitz. Und
/// du bist zu müde für alle hundert: Die letzten kommen schon aus dem Schlaf.
Bus _hundertgeraeusche(KlangZufall z) {
  const lang = 7.4;
  final b = Bus(_n(lang), ring: false);
  for (var k = 0; k < 100; k++) {
    final u = k / 99, t = 0.03 + 6.2 * math.pow(u, 1.15) + 0.05 * z.naechste(), p = Float64List(_n(0.9)), nah = z.naechste(), a = (0.25 + 0.75 * nah * nah) * (1 - 0.55 * u), h = 0.8 + 0.4 * z.naechste();
    switch (k * 7 % 12) {
      case 0 || 6:
        // Holz arbeitet.
        _stoss(p, z, 0.004, 0.5, 0.0016, Filter.band(1200 * h, q: 0.9));
        _moden(p, z, 0.004, 0.4, [(430 * h, 1, 0.05), (990 * h, 0.5, 0.03)]);
      case 1 || 7:
        // Eisen wird kalt.
        _moden(p, z, 0.004, 0.22, [(1720 * h, 1, 0.16), (2810 * h, 0.7, 0.11), (4680 * h, 0.4, 0.06)]);
        _stoss(p, z, 0.004, 0.3, 0.001, Filter.hoch(2600));
      case 2:
        // Eine Feder unter dem Polster.
        _moden(p, z, 0.004, 0.2, [(240 * h, 1, 0.24), (377 * h, 0.7, 0.2), (611 * h, 0.4, 0.14)]);
      case 3:
        _tropft(p, z, 0.004, 0.3, [(1350 * h, 1, 0.05)]);
        _blubb(p, z, 0.014, 0.24, 900 * h, 0.022);
      case 4:
        _ruckt(p, z, 0.004, 0.22 + 0.1 * z.naechste(), 0.3, 46 * h, 70 * h, 380 * h);
      case 5:
        // Gläser in der Bordküche.
        _geschirr(p, z, 0.004, 0.09, 2, 0.24);
      case 8:
        // Schnee rutscht vom Dach.
        _rutscht(p, z, 0.004, 0.4, 0.3, f: 700 * h);
      case 9:
        // Die Heizung.
        _wusch(p, z, 0.004, 0.3, 0.16, Filter.hoch(3300), ein: 0.2);
      case 10:
        // Jemand dreht sich um, nebenan.
        _stoffreibt(p, z, 0.004, 0.32, 0.22, f: 800 * h);
      default:
        // Weit unten, ein Puffer.
        _stoss(p, z, 0.004, 0.8, 0.022, Filter.tief(170 * h));
        _moden(p, z, 0.004, 0.24, [(84 * h, 1, 0.2), (133 * h, 0.6, 0.16)]);
    }
    final dumpf = Filter.tief(1500 + 5200 * nah * (1 - 0.7 * u));
    for (var i = 0; i < p.length; i++) {
      p[i] = dumpf.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(t), g: a, lage: -0.9 + 1.8 * z.naechste());
  }
  b.addiere(Raum.neu(0.7, vor: 0.01, dumpf: 0.7, samen: 4767).hall(b), 0.24);
  return b..blende(ein: 0.001, aus: 1.8);
}

/// Nachtexpress 3: Eine Heizung, die seufzt. Sie hat ihre Gründe.
Bus _heizungseufzt(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _moden(p, z, 0.02, 0.16, const [(930, 1, 0.14), (2240, 0.6, 0.09)]);
  _stoss(p, z, 0.02, 0.3, 0.002, Filter.band(2600, q: 0.8));
  // Dampf, der durch ein enges Ventil will und es dann lässt.
  _atmet(p, z, 0.1, 1.5, 0.55, 760, 330, ein: 0.16);
  _wusch(p, z, 0.1, 1.4, 0.07, Filter.hoch(3600), ein: 0.12);
  final rohr = Filter.band(196, q: 9), rohr2 = Filter.band(294, q: 9);
  for (var i = 0, n = _n(1.5); i < n; i++) {
    final u = i / n, x = z.rauschen();
    if (i & 127 == 0) {
      rohr.stimme(Filter.band(220 - 60 * u, q: 9));
      rohr2.stimme(Filter.band(330 - 92 * u, q: 9));
    }
    p[_n(0.12) + i] += 2.7 * weich(u / 0.15) * weich((1 - u) / 0.7) * (rohr.schritt(x) + 0.6 * rohr2.schritt(x));
  }
  for (final (t, a) in const [(1.78, 1.0), (2.02, 0.6), (2.4, 0.35)]) {
    _moden(p, z, t, 0.16 * a, const [(870, 1, 0.12), (2110, 0.6, 0.08), (3900, 0.3, 0.04)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.007, dumpf: 0.65, samen: 4768), hall: 0.16, nach: 0.5);
}

/// Nachtexpress 4: Einmal über einen sehr sauberen Teller. Er quietscht vor Sauberkeit.
Bus _tellerquietscht(KlangZufall z) {
  final p = Float64List(_n(0.75)), s = Schwinger(0), form = Filter.band(2900, q: 2.4), form2 = Filter.band(4700, q: 2);
  _wusch(p, z, 0.01, 0.5, 0.18, Filter.band(1500, q: 0.6), ein: 0.4);
  for (var i = 0, n = _n(0.34); i < n; i++) {
    final u = i / n, x = s.saege(1120 * (1 + 0.42 * math.pow(u, 1.4) + 0.012 * math.sin(zweiPi * 46 * u))) + 0.1 * z.rauschen();
    p[_n(0.1) + i] += 0.2 * math.pow(math.sin(math.pi * u), 0.7) * (0.12 * x + form.schritt(x) + 0.5 * form2.schritt(x));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 4769), hall: 0.16, nach: 0.4);
}

/// Nachtexpress 4: Und zum Schluss blitzt er.
Bus _tellerblitzt(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _stoss(p, z, 0.01, 0.16, 0.002, Filter.hoch(3000));
  _moden(p, z, 0.01, 0.4, const [(2093, 1, 0.9), (4186, 0.35, 0.5), (5870, 0.2, 0.34), (8300, 0.1, 0.2)]);
  for (final (k, f) in const [3136.0, 3951.0, 4699.0, 6272.0].indexed) {
    _moden(p, z, 0.09 + 0.055 * k, 0.09, [(f, 1, 0.5)]);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.3, samen: 4770), hall: 0.3, nach: 0.9);
}

/// Nachtexpress 5: Der Zug schläft nicht, er tut nur so. Links schnarcht jemand, rechts wird geflüstert, dann macht jemand „Psst!“,
/// das Licht geht aus, ein Bett verrät sich, und das Schnarchen fängt wieder an, ein bisschen zu laut.
Bus _zugtutso(KlangZufall z) {
  final b = Bus(_n(6.6), ring: false);
  void teil(double ab, double lang, double lage, double dumpf, void Function(Float64List p) mach) {
    final p = Float64List(_n(lang)), f = Filter.tief(dumpf);
    mach(p);
    for (var i = 0; i < p.length; i++) {
      p[i] = f.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(ab), lage: lage);
  }

  teil(0.02, 1.7, -0.6, 900, (p) => _schnarcht(p, z, 0.0, 1.6, const []));
  // Geflüster: lauter kleine Silben ohne Stimme.
  teil(1.0, 1.2, 0.6, 2600, (p) {
    for (final (t, d, f) in const [(0.02, 0.09, 1700.0), (0.14, 0.12, 1250.0), (0.31, 0.08, 2300.0), (0.42, 0.15, 1500.0), (0.68, 0.09, 1900.0), (0.8, 0.2, 1100.0)]) {
      _wusch(p, z, t, d, 0.34, Filter.band(f, q: 1.4), ein: 0.25);
      _wusch(p, z, t, 0.04, 0.16, Filter.hoch(3600), ein: 0.2);
    }
  });
  teil(2.12, 0.6, 0.65, 5200, (p) {
    _stoss(p, z, 0.01, 0.4, 0.004, Filter.band(1300, q: 0.8));
    _wusch(p, z, 0.03, 0.42, 0.42, Filter.band(4300, q: 0.9), ein: 0.12);
  });
  teil(2.86, 0.3, 0.2, 3200, (p) {
    _stoss(p, z, 0.01, 0.7, 0.002, Filter.band(2100, q: 0.9));
    _moden(p, z, 0.01, 0.3, const [(690, 1, 0.03), (1730, 0.6, 0.02)]);
  });
  teil(3.2, 0.9, -0.55, 1500, (p) {
    _ruckt(p, z, 0.02, 0.36, 0.5, 88, 60, 460);
    _moden(p, z, 0.4, 0.2, const [(236, 1, 0.3), (371, 0.7, 0.24), (598, 0.4, 0.16)]);
  });
  teil(4.15, 2.0, -0.6, 1250, (p) {
    _schnarcht(p, z, 0.0, 1.8, const []);
    for (var i = 0; i < p.length; i++) {
      p[i] *= 1.35;
    }
  });
  b.addiere(Raum.neu(0.6, vor: 0.01, dumpf: 0.7, samen: 4771).hall(b), 0.24);
  return b..blende(ein: 0.001, aus: 0.6);
}

/// Nachtexpress 9: Auf deinem Balkon steht jemand anderes. Die Läden gehen auf, unten bimmelt die Straßenbahn, und oben wird in
/// einer Tasse gerührt, dreimal, und sehr zufrieden getrunken.
Bus _fremderbalkon(KlangZufall z) {
  const lang = 5.4;
  final b = Bus(_n(lang), ring: false), nah = Float64List(_n(lang)), fern = Float64List(_n(lang));
  for (final (t, f) in const [(0.02, 1.0), (0.2, 1.12)]) {
    _ruckt(nah, z, t, 0.34, 0.22, 120 * f, 210 * f, 900 * f);
    _stoss(nah, z, t + 0.4, 0.6, 0.008, Filter.band(620 * f, q: 0.7));
    _moden(nah, z, t + 0.4, 0.16, [(330 * f, 1, 0.07), (760 * f, 0.5, 0.05)]);
  }
  // Der Löffel.
  for (var k = 0; k < 9; k++) {
    final f = k.isEven ? 1.0 : 1.05;
    _moden(nah, z, 1.36 + 0.115 * k, 0.09 + 0.04 * z.naechste(), [(2460 * f, 1, 0.07), (5200 * f, 0.4, 0.04)]);
  }
  _moden(nah, z, 2.52, 0.2, const [(2710, 1, 0.24), (5640, 0.4, 0.12)]);
  // Der Schluck.
  _wusch(nah, z, 2.95, 0.3, 0.2, Filter.band(2300, q: 1.8), ein: 0.7);
  for (var k = 0; k < 6; k++) {
    _blubb(nah, z, 2.99 + 0.042 * k, 0.09, 760 + 60.0 * k, 0.014);
  }
  _atmet(nah, z, 3.42, 0.62, 0.17, 1150, 700, ein: 0.18);
  _stoss(nah, z, 4.12, 0.2, 0.004, Filter.band(1500, q: 0.8));
  _moden(nah, z, 4.12, 0.24, const [(2050, 1, 0.22), (4480, 0.5, 0.12)]);
  // Die Straßenbahn, zwei Straßen weiter.
  for (final t in const [0.9, 1.14]) {
    _moden(fern, z, t, 0.22, const [(1174, 1, 0.8), (2380, 0.6, 0.5), (3490, 0.3, 0.3)]);
  }
  final rollt = Filter.band(240, q: 0.7), schleift = Filter.band(1900, q: 6), weit = Filter.tief(2400);
  for (var i = 0; i < fern.length; i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich((s - 0.4) / 1.2) * weich((lang - s) / 2.4);
    fern[i] = weit.schritt(fern[i] + h * (0.16 * rollt.schritt(x) + 0.012 * schleift.schritt(x)));
  }
  b.mische(Probe.mono(nah), 0, lage: 0.2);
  final f = Bus(_n(lang), ring: false)..mische(Probe.mono(fern), 0, lage: -0.5);
  b
    ..addiere(f, 0.7)
    ..addiere(Raum.neu(1.8, vor: 0.05, dumpf: 0.6, samen: 4772).hall(f), 0.6)
    ..addiere(Raum.neu(0.6, vor: 0.012, dumpf: 0.6, samen: 4773).hall(b), 0.12);
  return b..blende(ein: 0.001, aus: 0.9);
}
