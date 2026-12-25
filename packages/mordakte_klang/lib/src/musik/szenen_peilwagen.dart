part of 'szenen.dart';

// Was im Peilwagen aus dem Kopfhörer kommt: Musik unter den Sendungen und
// Geräusche, die nur dort vorkommen. Diese Klänge liegen dem Spiel nicht einzeln
// bei. `werkstatt/peil.py` lässt sie backen und mischt daraus mit den Stimmen
// jede Sendung am Stück. Alles gerechnet, die Melodien eigene oder gemeinfrei.

/// Erzeuger und Lautheit (LUFS über 400 ms). Namen, die mit `peil_` anfangen
/// und unter einer Sendung liegen, laufen im Kreis.
final Map<String, (Bus Function(KlangZufall z), double)> _funkKatalog = {
  'peil_walzer': (_peilwalzer, -20),
  'peil_harmonium': (_peilharmonium, -21),
  'peil_heiligabend': (_peilheiligabend, -22),
  'peil_reklame': (_peilreklame, -20),
  'peil_summen': (_peilsummen, -30),
  'peil_traeger': (_peiltraeger, -22),
  'peil_schlaflied': (_peilschlaflied, -20),
  'peil_rinder': (_peilrinder, -22),
  'peil_schiffshorn': (_peilschiffshorn, -20),
  'peil_rettung': (_peilrettung, -21),
  'peil_papagei': (_peilpapagei, -20),
  'peil_gashahn': (_peilgashahn, -25),
  'peil_topf': (_peiltopf, -26),
  'peil_mehlsack': (_peilmehlsack, -20),
};

Iterable<String> get funkNamen => _funkKatalog.keys;

/// Wie [szenenKlang], nur für die Werkstatt.
Bus funkKlang(String name) {
  final (klang, pegel) = _funkKatalog[name]!;
  return klang(KlangZufall(8600 + 43 * _funkKatalog.keys.toList().indexOf(name)))
    ..obertoene()
    ..pegele(pegel, decke: 0.85);
}

/// Herr Kielmann gibt Tanzstunde für Leute mit einem Sessel: ein langsamer
/// Wiener Walzer, die Zwei ein wenig zu früh, sechzehn Takte und wieder von vorn.
Bus _peilwalzer(KlangZufall z) {
  const s = 0.40, takte = 16;
  final b = Bus(_n(3 * takte * s));
  const griffe = [
    (41, [57, 60, 65]), (48, [57, 60, 65]), (43, [58, 62, 67]), (36, [58, 60, 64]),
    (43, [58, 62, 67]), (36, [58, 60, 64]), (41, [57, 60, 65]), (48, [57, 60, 65]),
    (46, [58, 62, 65]), (46, [58, 61, 65]), (41, [57, 60, 65]), (38, [57, 60, 62]),
    (43, [58, 62, 67]), (36, [58, 60, 64]), (41, [57, 60, 65]), (41, [57, 60, 65]),
  ];
  for (final (i, (bass, griff)) in griffe.indexed) {
    final t = 3 * i * s;
    b.mische(kontrabass(_hz(bass), s * 1.3, 0.8, z), _n(t), g: 0.8);
    for (final schlag in const [1, 2]) {
      final ab = t + schlag * s - (schlag == 1 ? 0.035 : 0);
      for (final (k, m) in griff.indexed) {
        b.mische(akkordeon(_hz(m), s * 0.42, 0.42, z), _n(ab), g: 0.34, lage: -0.3 + 0.2 * k);
      }
    }
  }
  const melodie = [
    (0.0, 2.0, 72), (2.0, 1.0, 74), (3.0, 3.0, 77), (6.0, 1.0, 76), (7.0, 1.0, 74), (8.0, 1.0, 72), (9.0, 3.0, 70),
    (12.0, 2.0, 74), (14.0, 1.0, 76), (15.0, 2.0, 79), (17.0, 1.0, 77), (18.0, 5.0, 81),
    (24.0, 2.0, 82), (26.0, 1.0, 81), (27.0, 2.0, 82), (29.0, 1.0, 79), (30.0, 1.0, 81), (31.0, 1.0, 77), (32.0, 1.0, 72), (33.0, 3.0, 74),
    (36.0, 1.0, 74), (37.0, 1.0, 77), (38.0, 1.0, 76), (39.0, 2.0, 74), (41.0, 1.0, 70), (42.0, 5.0, 69),
  ];
  for (final (um, g) in const [(0, 0.85), (-12, 0.45)]) {
    b.mische(linie([for (final (ab, dauer, m) in melodie) LinienTon(ab * s + 0.01, dauer * s * 0.96, _hz(m + um), 0.8)], LinienArt.geige, z), 0, g: g, lage: 0.25);
  }
  return b;
}

/// Der Hofrat a. D. liest seinen Roman vor und begleitet sich mit dem Fuß: ein
/// Harmonium, das alles ein wenig zu ernst nimmt.
Bus _peilharmonium(KlangZufall z) {
  const s = 2.6;
  const griffe = [
    [36, 55, 60, 63], [35, 55, 59, 62], [34, 55, 58, 62], [33, 54, 57, 60],
    [32, 56, 60, 63], [31, 55, 60, 63], [31, 55, 59, 65], [36, 55, 60, 63],
  ];
  final b = Bus(_n(griffe.length * s));
  for (final (i, griff) in griffe.indexed) {
    for (final (k, m) in griff.indexed) {
      // Er tritt den Balg, und jeder Akkord kommt ein wenig nach und nach.
      b.mische(harmonium(_hz(m + (k == 0 ? 12 : 0)), s * 1.02, 0.7, z), _n(i * s + 0.05 * k), g: 0.42, lage: -0.3 + 0.2 * k);
    }
  }
  const oben = [(0.0, 1.5, 72), (1.5, 0.5, 74), (2.0, 1.0, 75), (3.0, 1.0, 74), (4.0, 1.5, 70), (5.5, 0.5, 69), (6.0, 2.0, 69), (8.0, 1.5, 68), (9.5, 0.5, 67), (10.0, 2.0, 67), (12.0, 1.0, 65), (13.0, 1.0, 62), (14.0, 2.0, 63)];
  for (final (ab, dauer, m) in oben) {
    b.mische(harmonium(_hz(m), dauer * s / 2, 0.8, z), _n(ab * s / 2 + 0.1), g: 0.5, lage: 0.3);
  }
  return b;
}

/// Heiligabend im Fernamt: „Stille Nacht“ (Franz Xaver Gruber, 1818, gemeinfrei),
/// gesummt von allen, die abgehoben haben.
Bus _peilheiligabend(KlangZufall z) {
  // In Achteln zu sechst, B-Dur.
  const lied = [
    (65, 1.5), (67, 0.5), (65, 1.0), (62, 3.0), (65, 1.5), (67, 0.5), (65, 1.0), (62, 3.0),
    (72, 2.0), (72, 1.0), (69, 3.0), (70, 2.0), (70, 1.0), (65, 3.0),
    (67, 2.0), (67, 1.0), (70, 1.5), (69, 0.5), (67, 1.0), (65, 1.5), (67, 0.5), (65, 1.0), (62, 3.0),
    (67, 2.0), (67, 1.0), (70, 1.5), (69, 0.5), (67, 1.0), (65, 1.5), (67, 0.5), (65, 1.0), (62, 3.0),
    (72, 2.0), (72, 1.0), (75, 1.5), (72, 0.5), (69, 1.0), (70, 3.0), (74, 3.0),
    (70, 1.0), (65, 1.0), (62, 1.0), (65, 1.5), (63, 0.5), (60, 1.0), (58, 4.5), (58, 1.5),
  ];
  const s = 0.62;
  final schlaege = lied.fold(0.0, (x, t) => x + t.$2), b = Bus(_n(schlaege * s + 1.8), ring: false);
  // Zwölf Leute an zwölf Apparaten. Keiner hört genau, wo die anderen sind.
  for (var k = 0; k < 12; k++) {
    final um = const [0, 0, -12, -12, 0, -12, 0, -12, -24, 0, -12, -12][k], schief = 0.12 * z.rauschen();
    final noten = [for (final (i, (m, d)) in lied.indexed) (m + um, d, i == lied.length - 1 ? '' : 'm')];
    final p = _stimme(z, noten, s * (1 + 0.0015 * z.rauschen()), tuer: 1500);
    b.mische(Probe.mono(p), math.max(0, _n(0.1 + 0.09 * z.naechste() + 0.1 * schief)), g: 0.24 + 0.1 * z.naechste(), lage: -0.8 + 0.145 * k);
  }
  var t = 0.1;
  const baesse = {0: 46, 6: 46, 12: 41, 15: 41, 18: 46, 21: 46, 24: 39, 27: 39, 30: 46, 33: 46, 36: 39, 39: 39, 42: 46, 45: 46, 48: 41, 51: 41, 54: 46, 57: 46, 60: 46, 63: 41, 66: 46};
  for (final MapEntry(key: ab, value: m) in baesse.entries) {
    b.mische(harmonium(_hz(m + 12), 3 * s, 0.5, z), _n(0.1 + ab * s), g: 0.16);
  }
  for (final (m, d) in lied) {
    if (d >= 1) b.mische(celesta(_hz(m + 12), 2, 0.4, z), _n(t), g: 0.14, lage: 0.3);
    t += d * s;
  }
  b.addiere(_bildersaal(4301).hall(b), 0.4);
  return b..blende(ein: 0.05, aus: 1.6);
}

/// Porzellan von Pokorny: vier Takte, zwei davon mit dem Löffel auf der Tasse.
Bus _peilreklame(KlangZufall z) {
  const s = 0.27;
  final b = Bus(_n(32 * s));
  const melodie = [(0, 79), (1, 76), (2, 79), (3, 84), (5, 83), (6, 84), (8, 81), (9, 77), (10, 81), (11, 86), (13, 84), (14, 86), (16, 83), (17, 79), (18, 83), (19, 86), (21, 84), (22, 83), (24, 84), (26, 79), (28, 72)];
  for (final (ab, m) in melodie) {
    b.mische(celesta(_hz(m), 1.2, 0.8, z), _n(ab * s), g: 0.8);
    b.mische(celesta(_hz(m - 12), 1.0, 0.5, z), _n(ab * s + 0.012), g: 0.3);
  }
  for (final (i, (bass, griff)) in const [(48, [64, 67]), (43, [64, 67]), (41, [65, 69]), (48, [65, 69]), (43, [65, 71]), (38, [65, 71]), (48, [64, 67]), (43, [64, 67])].indexed) {
    b.mische(pizzicato(_hz(bass), 0.5, 0.8, z), _n(4 * i * s), g: 0.9);
    for (final m in griff) {
      b.mische(pizzicato(_hz(m), 0.3, 0.6, z), _n((4 * i + 2) * s), g: 0.5);
    }
  }
  // Zum Schluss klingt die Ware selbst.
  final p = Float64List(_n(1.4));
  _moden(p, z, 0.0, 0.5, const [(2140, 1, 0.34), (3380, 0.6, 0.22), (5210, 0.3, 0.1)]);
  _moden(p, z, 0.27, 0.6, const [(2380, 1, 0.4), (3720, 0.6, 0.24), (5630, 0.3, 0.1)]);
  b.mische(Probe.mono(p), _n(28 * s), g: 0.7);
  return b;
}

/// Zwischen dem Leutnant und der Welt: ein Netzteil, hundert Hertz und was dazugehört.
Bus _peilsummen(KlangZufall z) {
  const dauer = 12;
  final b = Bus(_n(dauer.toDouble())), p = Float64List(b.n);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, w = 0.8 + 0.2 * math.sin(zweiPi * t / 6);
    p[i] = w * (0.5 * math.sin(zweiPi * 100 * t) + 0.35 * math.sin(zweiPi * 300 * t + 0.4) + 0.2 * math.sin(zweiPi * 500 * t) + 0.12 * math.sin(zweiPi * 700 * t + 1)) * 0.2;
  }
  return b..mische(Probe.mono(p), 0);
}

/// Der Zahlensender: fünf Töne aus einer Spieluhr, immer gleich, und dazwischen
/// nur die Trägerwelle. Die Töne sind das Motiv des Spiels rückwärts.
Bus _peiltraeger(KlangZufall z) {
  const dauer = 16;
  final b = Bus(_n(dauer.toDouble()));
  for (final (k, m) in const [79, 83, 75, 72, 72].indexed) {
    b.mische(spieluhr(_hz(m), 1.8, 0.9, z), _n(0.3 + 0.52 * k), g: 0.9);
  }
  final p = Float64List(b.n);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, w = 0.6 + 0.4 * math.sin(zweiPi * t / 8);
    p[i] = 0.018 * w * (math.sin(zweiPi * 1000 * t) + 0.25 * math.sin(zweiPi * 2000 * t));
  }
  return b..mische(Probe.mono(p), 0);
}

/// „Guten Abend, gut Nacht“ (Johannes Brahms, 1868, gemeinfrei), bis dahin, wo
/// sie es noch kann. Beim letzten Ton merkt sie, dass sie den nächsten nicht weiß.
Bus _peilschlaflied(KlangZufall z) {
  const lied = [
    (64, 0.5, 'm'), (64, 0.5, 'm'), (67, 1.5, 'm'), (64, 0.5, 'm'), (64, 1.0, 'm'), (67, 2.0, 'm'),
    (64, 0.5, 'm'), (67, 0.5, 'm'), (72, 1.0, 'm'), (71, 1.0, 'm'), (69, 1.0, 'm'), (69, 1.0, 'm'), (67, 2.6, 'm'),
  ];
  return _raum(_stimme(z, lied, 0.66, tuer: 2300), raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4302), hall: 0.18, nach: 0.5);
}

/// Rinder in St. Marx, zwei Straßen weiter: eines fragt, eines antwortet.
Bus _peilrinder(KlangZufall z) {
  final p = Float64List(_n(6.2));
  void muh(double ab, double dauer, double f, double a) {
    final s0 = Schwinger(0), s1 = Schwinger(0.3), rau = Wanderer(z, 24), form = [Filter.band(320, q: 2.2), Filter.band(720, q: 2.6), Filter.band(1650, q: 3)];
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer;
      // Das Maul geht erst langsam auf, dann rutscht die Stimme hinauf und wieder herunter.
      if (i % 64 == 0) {
        form[0].stimme(Filter.band(290 + 260 * math.sin(math.pi * math.min(1, u * 1.15)), q: 2.2));
        form[1].stimme(Filter.band(640 + 420 * weich((u - 0.15) / 0.35), q: 2.6));
      }
      final h = f * (0.82 + 0.3 * math.sin(math.pi * math.pow(u, 0.8)) + 0.012 * rau.schritt());
      final q = s0.saege(h) + 0.35 * s1.saege(h * 0.5) + 0.12 * z.rauschen();
      p[_n(ab) + i] += a * weich(s / 0.14) * weich((dauer - s) / 0.35) * (form[0].schritt(q) + 0.7 * form[1].schritt(q) + 0.18 * form[2].schritt(q));
    }
  }

  muh(0.1, 1.9, 118, 0.6);
  muh(2.5, 1.5, 152, 0.36);
  muh(3.9, 2.0, 96, 0.5);
  final fern = Filter.tief(1900, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.4, vor: 0.05, dumpf: 0.6, samen: 4303), hall: 0.5, nach: 1.2);
}

/// Die Ilonka grüßt: ein Schiffshorn, kurz, und das andere Ufer sagt es noch einmal.
Bus _peilschiffshorn(KlangZufall z) {
  final p = Float64List(_n(4.6));
  void horn(double ab, double a, double grenze) {
    final toene = [Schwinger(0.1), Schwinger(0.4), Schwinger(0.7)], luft = Filter.band(900, q: 0.6), dumpf = Filter.tief(grenze, q: 0.7), bebt = Wanderer(z, 9);
    for (var i = 0; i < _n(1.7); i++) {
      final s = i / musikRate, h = weich(s / 0.09) * weich((1.35 - s) / 0.22), f = 1 - 0.04 * math.exp(-s / 0.06) + 0.002 * bebt.schritt();
      final q = toene[0].saege(146.8 * f) + 0.8 * toene[1].saege(185.0 * f) + 0.6 * toene[2].saege(220.0 * f);
      p[_n(ab) + i] += a * h * (dumpf.schritt(q) + 0.1 * luft.schritt(z.rauschen()));
    }
  }

  horn(0.05, 0.4, 1500);
  horn(1.45, 0.07, 700);
  return _raum(p, raum: Raum.neu(3.2, vor: 0.06, dumpf: 0.55, samen: 4304), hall: 0.45, nach: 1.6);
}

/// Der Rettungswagen fährt aus dem Hof: Motor, ein Gang, dann zwei Töne, die um die Ecke verschwinden.
Bus _peilrettung(KlangZufall z) {
  final p = Float64List(_n(8.0));
  final motor = Schwinger(0.2), rau = Wanderer(z, 14), kasten = Filter.tief(420, q: 0.8), reifen = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(7.4); i++) {
    final s = i / musikRate, gang = s < 1.4 ? 0.0 : (s < 3.1 ? (s - 1.4) / 1.7 : 0.35 + 0.65 * weich((s - 3.1) / 2.4)), weg = 1 - 0.86 * weich((s - 2.6) / 4.2);
    final q = motor.saege(34 + 44 * gang + 1.6 * rau.schritt());
    p[i] += weg * weich(s / 0.4) * weich((7.4 - s) / 1.4) * (0.42 * kasten.schritt(q) + 0.05 * gang * reifen.schritt(z.rauschen()));
  }
  final a = Schwinger(0), form = Filter.band(1250, q: 0.8);
  for (var i = 0; i < _n(5.0); i++) {
    final s = i / musikRate, ton = (s / 0.62).floor(), innen = s - ton * 0.62, weg = 1 - 0.9 * weich((s - 0.6) / 4.2);
    // Je weiter er weg ist, desto dumpfer; beim Abbiegen rutscht der Ton ein wenig ab.
    final f = (ton.isEven ? 435.0 : 580.0) * (1 - 0.018 * weich((s - 1.2) / 2));
    p[_n(2.3) + i] += 0.34 * weg * weich(innen / 0.02) * weich((0.62 - innen) / 0.03) * weich((5.0 - s) / 0.6) * form.schritt(a.saege(f));
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.03, dumpf: 0.5, samen: 4305), hall: 0.35, nach: 1.0);
}

/// Koko. Genauer gesagt die Frau, die Koko sucht, und wie sie glaubt, dass er klingt.
Bus _peilpapagei(KlangZufall z) {
  final p = Float64List(_n(3.0));
  void kraechz(double ab, double dauer, double von, double bis, double a) {
    final s0 = Schwinger(0), rau = Wanderer(z, 90), form = [Filter.band(1300, q: 2.6), Filter.band(2300, q: 3.2), Filter.band(3400, q: 3)];
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer, h = von + (bis - von) * u + 60 * math.sin(math.pi * u);
      final q = s0.saege(h * (1 + 0.05 * rau.schritt())) * (0.6 + 0.4 * math.sin(zweiPi * 42 * s)) + 0.45 * z.rauschen();
      p[_n(ab) + i] += a * weich(s / 0.015) * weich((dauer - s) / 0.05) * (form[0].schritt(q) + 0.9 * form[1].schritt(q) + 0.5 * form[2].schritt(q));
    }
  }

  kraechz(0.05, 0.34, 620, 470, 0.5);
  // „Ko-ko!“
  kraechz(0.62, 0.13, 540, 610, 0.42);
  kraechz(0.84, 0.26, 700, 430, 0.5);
  _stimmpfiff(p, z, 1.45, 0.5, 1500, 2700, 0.16);
  _stimmpfiff(p, z, 1.98, 0.42, 2600, 1250, 0.14);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 4306), hall: 0.16, nach: 0.4);
}

void _stimmpfiff(Float64List p, KlangZufall z, double ab, double dauer, double von, double bis, double a) {
  final s0 = Schwinger(0), luft = Filter.band((von + bis) / 2, q: 2);
  for (var i = 0; i < _n(dauer); i++) {
    final s = i / musikRate, u = s / dauer;
    p[_n(ab) + i] += a * math.sin(math.pi * math.sqrt(u)) * (s0.sinus(von + (bis - von) * weich(u)) + 0.2 * luft.schritt(z.rauschen()));
  }
}

/// Im Gaswerk dreht einer am Hahn: Es zischt, dann brummt der Kessel, und der
/// Leutnant wohnt daneben.
Bus _peilgashahn(KlangZufall z) {
  final p = Float64List(_n(5.6)), zisch = Filter.band(2700, q: 0.7), rohr = Filter.band(410, q: 2), brumm = [Schwinger(0), Schwinger(0.5)], w = Wanderer(z, 5);
  _moden(p, z, 0.05, 0.12, const [(740, 1, 0.12), (1310, 0.6, 0.08)]);
  for (var i = 0; i < _n(5.4); i++) {
    final s = i / musikRate, q = z.rauschen(), auf = weich((s - 0.12) / 0.3) * weich((5.4 - s) / 0.7);
    p[i] += auf * (0.2 * math.exp(-s / 1.2) * zisch.schritt(q) + 0.1 * rohr.schritt(q) + 0.13 * weich((s - 0.5) / 0.9) * (1 + 0.1 * w.schritt()) * (brumm[0].saege(96) + 0.6 * brumm[1].saege(97.3)) * 0.5);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.5, samen: 4307), hall: 0.24, nach: 0.5);
}

/// Ein kleiner Topf, das Wasser sprudelt, und das Ei klopft gegen den Rand.
Bus _peiltopf(KlangZufall z) {
  const dauer = 6.4;
  final p = Float64List(_n(dauer));
  for (var t = 0.0; t < dauer - 0.2; t += 0.012 + 0.03 * z.naechste()) {
    final f = 420 + 900 * z.naechste();
    _moden(p, z, t, 0.035 + 0.05 * z.naechste(), [(f, 1, 0.012 + 0.02 * z.naechste()), (f * 1.7, 0.3, 0.01)]);
  }
  for (final t in const [0.9, 1.7, 1.86, 3.1, 4.0, 4.14, 4.3, 5.3]) {
    _moden(p, z, t, 0.22, const [(1580, 1, 0.03), (2760, 0.7, 0.05), (4120, 0.3, 0.03)]);
  }
  final deckel = Filter.tief(3600, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = deckel.schritt(p[i]) * weich(s / 0.5) * weich((dauer - s) / 0.7);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 4308), hall: 0.14, nach: 0.3);
}

/// Vierzig Kilo Roggenmehl fallen auf einen Tisch, und dann fällt noch das Mehl.
Bus _peilmehlsack(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _moden(p, z, 0.05, 0.9, const [(58, 1, 0.16), (96, 0.8, 0.12), (171, 0.5, 0.07), (330, 0.25, 0.04)]);
  _stoss(p, z, 0.05, 0.7, 0.05, Filter.tief(700));
  for (var k = 0; k < 4; k++) {
    _moden(p, z, 0.16 + 0.07 * k, 0.16 / (k + 1), const [(240, 1, 0.05), (610, 0.5, 0.03)]);
  }
  final staub = Filter.band(3000, q: 0.5);
  for (var i = 0; i < _n(1.6); i++) {
    final s = i / musikRate;
    p[_n(0.1) + i] += 0.10 * weich(s / 0.05) * math.exp(-s / 0.45) * staub.schritt(z.rauschen());
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.008, dumpf: 0.5, samen: 4309), hall: 0.2, nach: 0.5);
}
