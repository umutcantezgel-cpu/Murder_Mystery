part of 'geraeusche.dart';

// Noch mehr, was die Hände in den langen Kapiteln tun (`lib/handgriffe`). Bis hierher halfen dort ähnliche Klänge aus: Eine
// Kastanie klang wie eine Holzkiste, ein Kleiderbügel wie ein Weinglas. Jetzt klingt jedes Ding nach sich selbst.

final Map<String, (Bus Function(int v), double)> _handarbeit = {
  'hand_knarz': (_handKnarz, -26),
  'hand_nuss': (_handNuss, -27),
  'hand_stiefelaus': (_handStiefelaus, -22),
  'hand_schluerf': (_handSchluerf, -25),
  'hand_kastanie': (_handKastanie, -26.5),
  'hand_streichholzbein': (_handStreichholzbein, -31),
  'hand_buegel': (_handBuegel, -26),
  'hand_loewenzahn': (_handLoewenzahn, -26),
  'hand_schmatzt': (_handSchmatzt, -26),
  'hand_birnedreht': (_handBirnedreht, -29),
  'hand_birneraus': (_handBirneraus, -24.5),
  'hand_draht': (_handDraht, -27),
  'hand_haende': (_handHaende, -27),
  'hand_sicherung': (_handSicherung, -26),
  'hand_sicherungraus': (_handSicherungraus, -26.5),
  'hand_rolleauf': (_handRolleauf, -24.5),
  'hand_rollezu': (_handRollezu, -23),
  'hand_zucker': (_handZucker, -26),
  'hand_fluegel': (_handFluegel, -24),
  'hand_steckerrein': (_handSteckerrein, -23),
  'hand_steckerraus': (_handSteckerraus, -24),
  'hand_tropfen': (_handTropfen, -28),
  'hand_gewicht': (_handGewicht, -24),
  'hand_waagekippt': (_handWaagekippt, -26),
  'hand_briefschlitz': (_handBriefschlitz, -23.5),
  'hand_kristall': (_handKristall, -26),
  'hand_klemme': (_handKlemme, -25),
  'hand_zwerg': (_handZwerg, -26.5),
  'hand_torte': (_handTorte, -23.5),
  'hand_kannezurueck': (_handKannezurueck, -25),
  'hand_nadeln': (_handNadeln, -28),
  'hand_reihe': (_handReihe, -26.5),
  'hand_ribbeln': (_handRibbeln, -25.5),
  'hand_masche': (_handMasche, -26),
  'hand_sprechtaste': (_handSprechtaste, -24.5),
};

/// Der Handschuhweiter: zwei Holzbacken an einer Feder, die schon lange keiner mehr geölt hat.
Bus _handKnarz(int v) {
  final z = KlangZufall(9900 + v), p = Float64List(_n(0.75));
  _knarzt(p, z, 0.01, 0.44, 0.34, 26 + 6.0 * v, 92, const [(412, 1, 0.022), (780, 0.8, 0.016), (1460, 0.45, 0.01), (2350, 0.2, 0.006)]);
  _koerper(p, z, 0.5, 0.5, const [(520, 1, 0.03), (1130, 0.6, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.7);
}

/// Der Nussknacker denkt kurz nach. Dann kracht es, und die Schalen springen über den Tisch.
Bus _handNuss(int v) {
  final z = KlangZufall(9910 + v), p = Float64List(_n(1.0));
  _knarzt(p, z, 0.004, 0.2, 0.16, 40, 130, const [(690, 1, 0.012), (1540, 0.5, 0.008)]);
  _stoss(p, z, 0.23, 1.1, 0.006, [Filter.band(1500, q: 0.6)]);
  _koerper(p, z, 0.23, 0.9, const [(610, 1, 0.022), (1320, 0.8, 0.016), (2480, 0.5, 0.01)], streu: 0.06);
  for (var k = 0; k < 16; k++) {
    _korn(p, z, 0.232 + 0.05 * z.naechste(), 0.35 * z.naechste(), 1400, 5200, 0.006);
  }
  for (var k = 0; k < 7; k++) {
    final t = 0.36 + 0.5 * math.pow(z.naechste(), 1.3);
    _koerper(p, z, t.toDouble(), 0.2 * math.exp(-1.5 * (t - 0.36)) * (0.5 + 0.5 * z.naechste()), const [(980, 1, 0.014), (2050, 0.7, 0.009)], streu: 0.2);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.8);
}

/// Ein nasser Stiefel lässt los. Erst saugt er, dann nicht mehr.
Bus _handStiefelaus(int v) {
  final z = KlangZufall(9920 + v), p = Float64List(_n(1.05)), s = Schwinger();
  _streift(p, z, 0.004, 0.42, 0.5, [Filter.band(620 + 60.0 * v, q: 1.2), Filter.tief(2400)], unruhe: 1.1, rau: 34, steil: 0.6);
  // Das Plopp: Luft stürzt nach, die Tonhöhe schnellt hoch.
  for (var i = 0; i < _n(0.13); i++) {
    final u = i / _n(0.13);
    p[_n(0.41) + i] += 0.9 * s.sinus(150 + 420 * math.pow(u, 1.6).toDouble()) * weich(u / 0.06) * math.exp(-4.5 * u);
  }
  _stoss(p, z, 0.412, 0.7, 0.008, [Filter.tief(1700)]);
  for (var k = 0; k < 6; k++) {
    final t = 0.56 + 0.4 * z.naechste(), f = 620 + 900 * z.naechste();
    mode(p, f, 0.13, 0.03, ab: _n(t));
    mode(p, f * 1.25, 0.08, 0.022, ab: _n(t + 0.008));
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.8);
}

/// Tee, vorsichtig getrunken, damit der Bart trocken bleibt. Danach ist jemand zufrieden.
Bus _handSchluerf(int v) {
  final z = KlangZufall(9930 + v), p = Float64List(_n(1.25)), n = _n(0.5), bp = Filter.band(1500, q: 2.2), bq = Filter.band(3100, q: 1.6);
  final w = Wanderer(z, 26);
  for (var i = 0; i < n; i++) {
    final u = i / n;
    if (i % 32 == 0) {
      bp.stimme(Filter.band(900 + 1300 * u, q: 2.2));
      bq.stimme(Filter.band(2400 + 1500 * u, q: 1.6));
    }
    final r = z.rauschen(), blubber = 0.55 + 0.45 * math.sin(zweiPi * (34 + 18 * u) * i / musikRate + 2 * w.schritt());
    p[_n(0.01) + i] += (bp.schritt(r) + 0.5 * bq.schritt(r)) * 0.9 * blubber * weich(u / 0.15) * weich((1 - u) / 0.12);
  }
  _laut(p, z, 0.64, 0.5, 0.2, (u) => (v == 0 ? 172 : 205) * (1 - 0.16 * u), (u) => (740 - 160 * u, 1180 - 120 * u), hauch: 0.35, ein: 0.12, aus: 0.6);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.62);
}

/// Zwei Kastanien stoßen an: rund, dicht, mit einem kleinen Nachsatz.
Bus _handKastanie(int v) {
  final z = KlangZufall(9940 + v), p = Float64List(_n(0.4)), f = const [1.0, 1.12, 0.92, 1.24][v % 4];
  void tock(double t, double a) {
    _stoss(p, z, t, 0.5 * a, 0.0016, [Filter.tief(3000)]);
    _koerper(p, z, t, a, [(640 * f, 1, 0.026), (1180 * f, 0.7, 0.016), (2150 * f, 0.3, 0.008)], streu: 0.03);
  }

  tock(0.003, 0.9);
  tock(0.085 + 0.015 * z.naechste(), 0.34);
  tock(0.145 + 0.02 * z.naechste(), 0.15);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.12, ziel: 0.72);
}

/// Ein Streichholz als Bein, auf Pappe unterwegs.
Bus _handStreichholzbein(int v) {
  final z = KlangZufall(9950 + v), p = Float64List(_n(0.12));
  _stoss(p, z, 0.002, 0.5, 0.0009, [Filter.band(3400, q: 0.8)]);
  _koerper(p, z, 0.002, 0.6, [(1650.0 + 130 * v, 1, 0.012), (3300.0 + 210 * v, 0.6, 0.007), (420, 0.4, 0.014)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.08, ziel: 0.5);
}

/// Ein Bügel wandert über die Stange: Eisen schabt auf Eisen, dann stößt er an seinen Nachbarn.
Bus _handBuegel(int v) {
  final z = KlangZufall(9960 + v), p = Float64List(_n(0.75)), weg = 0.13 + 0.03 * v, f = 1 + 0.06 * (v - 1.5);
  _streift(p, z, 0.003, weg, 0.5, [Filter.band(4300 * f, q: 1.1), Filter.hoch(1800)], unruhe: 0.8, rau: 130, steil: 0.6);
  _knarzt(p, z, 0.006, weg, 0.05, 150, 230, [(2140 * f, 1, 0.03), (3870 * f, 0.7, 0.02)]);
  _koerper(p, z, weg + 0.01, 0.5, [(1720 * f, 1, 0.09), (2890 * f, 0.7, 0.07), (4610 * f, 0.45, 0.045), (7300 * f, 0.15, 0.02)]);
  _koerper(p, z, weg + 0.012, 0.5, [(470 * f, 1, 0.03), (930 * f, 0.6, 0.02)]);
  // Er pendelt noch zweimal.
  for (final (t, a) in const [(0.17, 0.16), (0.33, 0.07)]) {
    _koerper(p, z, weg + t, a, [(1720 * f, 1, 0.05), (2890 * f, 0.5, 0.03)]);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.62);
}

/// Löwenzahn wird hingelegt: saftige Blätter, sonst nichts.
Bus _handLoewenzahn(int v) {
  final z = KlangZufall(9970 + v), p = Float64List(_n(0.4));
  _papier(p, z, 0.002, 0.2, a: 0.5, knitter: 0.4, hoch: 2600, tief: 900);
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, 0.03 + 0.16 * z.naechste(), 0.16, 0.007, [Filter.band(900 + 700 * z.naechste(), q: 1.4)]);
  }
  _stoss(p, z, 0.19, 0.5, 0.012, [Filter.tief(800)]);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.6);
}

/// Jemand mit Panzer und ohne Zähne isst Salat. Es dauert.
Bus _handSchmatzt(int v) {
  final z = KlangZufall(9980 + v), p = Float64List(_n(1.5)), biss = 3 + v % 2;
  for (var b = 0; b < biss; b++) {
    final t = 0.02 + b * (0.36 + 0.05 * z.naechste());
    if (t > 1.2) break;
    // Knack durch die Rippe, dann mahlt es, dann gehen die Backen auf.
    for (var k = 0; k < 12; k++) {
      _korn(p, z, t + 0.05 * math.pow(z.naechste(), 1.4), 0.3 * z.naechste(), 900, 3600, 0.008);
    }
    _stoss(p, z, t, 0.35, 0.006, [Filter.band(1300, q: 0.8)]);
    _streift(p, z, t + 0.07, 0.13, 0.3, [Filter.band(760, q: 1.1), Filter.tief(2200)], unruhe: 1, rau: 60);
    mode(p, 520 + 160 * z.naechste(), 0.16, 0.028, ab: _n(t + 0.24));
    _stoss(p, z, t + 0.24, 0.16, 0.004, [Filter.band(1900, q: 1.2)]);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.12, ziel: 0.62);
}

/// Eine Viertelumdrehung: Das Gewinde quietscht ein wenig, das Glas singt mit.
Bus _handBirnedreht(int v) {
  final z = KlangZufall(9990 + v), p = Float64List(_n(0.35)), f = 1 + 0.07 * v;
  _knarzt(p, z, 0.004, 0.16, 0.16, 190, 320, [(2650 * f, 1, 0.012), (4100 * f, 0.6, 0.008)]);
  _streift(p, z, 0.004, 0.17, 0.2, [Filter.band(5200, q: 0.9)], unruhe: 0.7, rau: 90);
  _koerper(p, z, 0.165, 0.3, [(1880 * f, 1, 0.05), (3350 * f, 0.5, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.45);
}

/// Die Birne ist draußen. Pling, sagt der Draht darin, und die Fassung klackt.
Bus _handBirneraus(int v) {
  final z = KlangZufall(10010 + v), p = Float64List(_n(0.9)), f = 1 + 0.09 * v;
  _stoss(p, z, 0.003, 0.5, 0.0016, [Filter.band(2300, q: 0.7)]);
  _koerper(p, z, 0.003, 0.5, const [(730, 1, 0.03), (1490, 0.7, 0.02)]);
  _koerper(p, z, 0.05, 0.5, [(2093 * f, 1, 0.3), (5170 * f, 0.4, 0.14), (8420 * f, 0.12, 0.06)], streu: 0.004);
  // Der Glühfaden zittert.
  for (var k = 0; k < 9; k++) {
    _koerper(p, z, 0.09 + 0.026 * k, 0.12 * math.exp(-0.3 * k), [(6300 * f, 1, 0.02), (7900 * f, 0.6, 0.014)], streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.6);
}

/// Draht wird gebogen und federt nach.
Bus _handDraht(int v) {
  final z = KlangZufall(10020 + v), p = Float64List(_n(0.8)), s = Schwinger(), t = Schwinger(), f = const [196.0, 233.0, 175.0][v % 3];
  _knarzt(p, z, 0.003, 0.09, 0.12, 120, 260, const [(1900, 1, 0.012), (3600, 0.6, 0.008)]);
  for (var i = 0; i < _n(0.6); i++) {
    final u = i / _n(0.6), h = f * (1 + 0.34 * math.exp(-9 * u) + 0.03 * math.sin(zweiPi * 11 * i / musikRate) * (1 - u));
    p[_n(0.09) + i] += (0.5 * s.sinus(h) + 0.28 * t.sinus(h * 2.76)) * weich(u / 0.01) * math.exp(-5.2 * u);
  }
  _koerper(p, z, 0.09, 0.2, [(f * 5.4, 1, 0.16), (f * 8.93, 0.6, 0.1), (f * 13.3, 0.3, 0.06)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.18, ziel: 0.6);
}

/// Zwei Hände, die etwas sagen: eine streift die andere und bleibt liegen.
Bus _handHaende(int v) {
  final z = KlangZufall(10030 + v), p = Float64List(_n(0.3));
  _streift(p, z, 0.003, 0.09 + 0.02 * v, 0.32, [Filter.band(1500 + 200.0 * v, q: 0.7), Filter.tief(4200)], unruhe: 0.5, rau: 80);
  _stoss(p, z, 0.1 + 0.02 * v, 0.9, 0.005, [Filter.band(880 + 90.0 * v, q: 0.8)]);
  _koerper(p, z, 0.1 + 0.02 * v, 0.3, const [(310, 1, 0.022), (690, 0.6, 0.014)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.1, ziel: 0.58);
}

const _Moden _knopfporzellan = [(1160, 1, 0.045), (2240, 0.6, 0.03), (3650, 0.35, 0.018)];

/// Eine Schraubsicherung sitzt: Porzellan dreht sich ins Messing und stößt an.
Bus _handSicherung(int v) {
  final z = KlangZufall(10040 + v), p = Float64List(_n(0.6));
  for (var k = 0; k < 3; k++) {
    _knarzt(p, z, 0.004 + 0.1 * k, 0.07, 0.12, 110, 150, const [(1500, 1, 0.012), (2900, 0.6, 0.008)]);
  }
  _stoss(p, z, 0.32, 0.6, 0.0022, [Filter.tief(2600)]);
  _koerper(p, z, 0.32, 0.8, _knopfporzellan);
  _koerper(p, z, 0.322, 0.4, const [(240, 1, 0.05), (410, 0.7, 0.035)]);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.66);
}

/// Und wieder heraus. Ein Funke verabschiedet sich.
Bus _handSicherungraus(int v) {
  final z = KlangZufall(10050 + v), p = Float64List(_n(0.65));
  _koerper(p, z, 0.003, 0.6, _knopfporzellan);
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, 0.012 + 0.03 * math.pow(z.naechste(), 2), 0.4 * z.naechste(), 0.0008, [Filter.hoch(4200)]);
  }
  for (var k = 0; k < 3; k++) {
    _knarzt(p, z, 0.08 + 0.1 * k, 0.07, 0.12, 150, 110, const [(1620, 1, 0.012), (3050, 0.6, 0.008)]);
  }
  _koerper(p, z, 0.42, 0.4, _knopfporzellan);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.62);
}

/// Ein großer Plan geht auf. Er war dreißig Jahre lang zu und hat es sich gemerkt.
Bus _handRolleauf(int v) {
  final z = KlangZufall(10060 + v), p = Float64List(_n(1.1)), brumm = Filter.band(240, q: 1.2), w = Wanderer(z, 14);
  _papier(p, z, 0.004, 0.72, a: 0.9, knitter: 1.1, hoch: 3000, tief: 800);
  for (var i = 0; i < _n(0.72); i++) {
    final u = i / _n(0.72);
    p[_n(0.004) + i] += 0.8 * brumm.schritt(z.rauschen()) * math.sin(math.pi * u) * (0.6 + 0.6 * w.schritt());
  }
  _stoss(p, z, 0.74, 0.7, 0.014, [Filter.tief(700)]);
  _papier(p, z, 0.74, 0.16, a: 0.4, knitter: 1.5);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.7);
}

/// Er rollt sich wieder ein, viel schneller, als er aufging: Frrrp, klapp.
Bus _handRollezu(int v) {
  final z = KlangZufall(10070 + v), p = Float64List(_n(0.75));
  var t = 0.004, k = 0;
  while (t < 0.34) {
    final u = t / 0.34;
    _stoss(p, z, t, 0.35 + 0.5 * u, 0.004, [Filter.band(900 + 1500 * u, q: 0.7)]);
    _papier(p, z, t, 0.05, a: 0.25 + 0.3 * u, knitter: 0.8);
    t += 0.05 * (1 - 0.72 * u);
    if (++k > 40) break;
  }
  _stoss(p, z, 0.35, 1, 0.009, [Filter.tief(1500)]);
  _koerper(p, z, 0.35, 0.45, const [(260, 1, 0.04), (540, 0.7, 0.026)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.76);
}

/// Ein Stück Zucker im Schnabel: knack, knack, krümel.
Bus _handZucker(int v) {
  final z = KlangZufall(10080 + v), p = Float64List(_n(0.8));
  for (final (t, a) in [(0.004, 0.8), (0.17 + 0.03 * v, 1.0), (0.33, 0.6), (0.45 + 0.02 * v, 0.4)]) {
    _stoss(p, z, t, 0.5 * a, 0.0018, [Filter.band(3300, q: 0.8)]);
    _koerper(p, z, t, 0.35 * a, const [(1240, 1, 0.012), (2600, 0.8, 0.008)], streu: 0.1);
    for (var k = 0; k < 10; k++) {
      _korn(p, z, t + 0.045 * math.pow(z.naechste(), 1.3), 0.26 * a * z.naechste(), 2600, 8200, 0.004);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.6);
}

/// Ein Papagei macht sich groß: fünf, sechs Flügelschläge, dann schüttelt er sich zurecht.
Bus _handFluegel(int v) {
  final z = KlangZufall(10090 + v), p = Float64List(_n(1.15)), n = 5 + v;
  for (var k = 0; k < n; k++) {
    final t = 0.004 + 0.105 * k + 0.008 * z.naechste(), a = 0.6 + 0.4 * math.sin(math.pi * (k + 0.5) / n);
    _streift(p, z, t, 0.085, 0.8 * a, [Filter.band(480 + 60 * (k % 2), q: 0.7), Filter.tief(2600)], unruhe: 0.5, rau: 40);
    _papier(p, z, t + 0.02, 0.06, a: 0.2 * a, knitter: 0.5, hoch: 3000, tief: 1500);
    _stoss(p, z, t + 0.05, 0.4 * a, 0.006, [Filter.tief(600)]);
  }
  _streift(p, z, 0.12 + 0.105 * n, 0.24, 0.3, [Filter.hoch(1700), Filter.tief(6500)], unruhe: 1.3, rau: 36);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.7);
}

const _Moden _bakelit = [(390, 1, 0.034), (820, 0.8, 0.024), (1640, 0.45, 0.014), (2900, 0.2, 0.008)];

/// Ein alter Stecker geht hinein: zwei Stifte suchen, finden und sitzen.
Bus _handSteckerrein(int v) {
  final z = KlangZufall(10100 + v), p = Float64List(_n(0.5));
  _korn(p, z, 0.004, 0.4, 2200, 4200, 0.012);
  _korn(p, z, 0.045, 0.3, 2200, 4200, 0.012);
  _streift(p, z, 0.06, 0.09, 0.42, [Filter.band(2300, q: 0.9)], unruhe: 0.7, rau: 120);
  _stoss(p, z, 0.155, 0.8, 0.004, [Filter.tief(1800)]);
  _koerper(p, z, 0.155, 0.95, _bakelit, streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.76);
}

/// Und heraus. Die Leiste gibt ihn ungern her.
Bus _handSteckerraus(int v) {
  final z = KlangZufall(10110 + v), p = Float64List(_n(0.42));
  _streift(p, z, 0.003, 0.08, 0.5, [Filter.band(2700, q: 0.9)], unruhe: 0.7, rau: 120);
  _stoss(p, z, 0.085, 0.6, 0.003, [Filter.band(1700, q: 0.7)]);
  _koerper(p, z, 0.085, 0.7, [for (final (f, a, d) in _bakelit) (f * 1.3, a, d * 0.8)], streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.12, ziel: 0.7);
}

/// Ein Tropfen fällt auf Stoff. Man hört ihn kaum, aber man sieht ihn noch lange.
Bus _handTropfen(int v) {
  final z = KlangZufall(10120 + v), p = Float64List(_n(0.3)), s = Schwinger(), f = const [620.0, 780.0, 540.0, 900.0][v % 4];
  _stoss(p, z, 0.003, 0.7, 0.006, [Filter.band(1100, q: 0.7)]);
  _stoss(p, z, 0.003, 0.5, 0.012, [Filter.tief(420)]);
  for (var i = 0; i < _n(0.06); i++) {
    final u = i / _n(0.06);
    p[_n(0.012) + i] += 0.3 * s.sinus(f * (1 + 0.7 * u)) * math.sin(math.pi * u);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.08, ziel: 0.52);
}

/// Ein Messinggewicht kommt auf die Waagschale, die Ketten klirren nach.
Bus _handGewicht(int v) {
  final z = KlangZufall(10130 + v), p = Float64List(_n(1.1)), f = 1 - 0.08 * v;
  _stoss(p, z, 0.003, 0.6, 0.003, [Filter.tief(2200)]);
  _koerper(p, z, 0.003, 0.75, [(930 * f, 1, 0.34), (1910 * f, 0.6, 0.24), (3170 * f, 0.4, 0.15), (4880 * f, 0.2, 0.08)], streu: 0.01);
  _koerper(p, z, 0.003, 0.4, [(260 * f, 1, 0.05), (480 * f, 0.6, 0.03)]);
  for (var k = 0; k < 14; k++) {
    final t = 0.05 + 0.55 * math.pow(z.naechste(), 1.4);
    _koerper(p, z, t.toDouble(), 0.13 * math.exp(-3 * t) * z.naechste(), const [(3900, 1, 0.03), (6100, 0.7, 0.02)], streu: 0.12);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.66);
}

/// Der Waagbalken kippt: ein kurzer Seufzer im Lager, dann setzt die leichte Schale oben an.
Bus _handWaagekippt(int v) {
  final z = KlangZufall(10140 + v), p = Float64List(_n(0.95));
  _angel(p, z, 0.004, 0.42, 0.2, 60, 120 + 20.0 * v, const [(1180, 1, 0.02), (2360, 0.6, 0.014), (3540, 0.3, 0.01)]);
  _koerper(p, z, 0.46, 0.55, const [(1240, 1, 0.22), (2580, 0.6, 0.15), (4300, 0.3, 0.08)], streu: 0.02);
  _koerper(p, z, 0.56, 0.2, const [(1240, 1, 0.14), (2580, 0.5, 0.09)], streu: 0.02);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.6);
}

/// Der Briefschlitz: Die Klappe quietscht hoch und fällt wieder zu, mit allem, was sie hat.
Bus _handBriefschlitz(int v) {
  final z = KlangZufall(10150 + v), p = Float64List(_n(0.95));
  const blech = <(double, double, double)>[(760, 1, 0.1), (1430, 0.8, 0.075), (2350, 0.55, 0.05), (3820, 0.3, 0.03)];
  _angel(p, z, 0.004, 0.24, 0.16, 90, 190, const [(1900, 1, 0.014), (3300, 0.6, 0.01)]);
  _stoss(p, z, 0.36, 0.7, 0.003, [Filter.band(1800, q: 0.6)]);
  _koerper(p, z, 0.36, 0.8, blech, streu: 0.02);
  _koerper(p, z, 0.44, 0.34, blech, streu: 0.02);
  _koerper(p, z, 0.49, 0.15, blech, streu: 0.02);
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.3, ziel: 0.74);
}

/// Die Nadel sucht auf dem Kristall: Kratzen, Pfeifen, für einen Augenblick fast ein Sender.
Bus _handKristall(int v) {
  final z = KlangZufall(10160 + v), p = Float64List(_n(0.75)), s = Schwinger(), w = Wanderer(z, 9), bp = Filter.band(2400, q: 0.8);
  for (var i = 0; i < _n(0.62); i++) {
    final u = i / _n(0.62), huelle = weich(u / 0.05) * weich((1 - u) / 0.25);
    final h = v == 0 ? 2600 - 1900 * math.pow(u, 0.7) : 600 + 1500 * math.pow(u, 1.5);
    p[_n(0.004) + i] += huelle * (0.17 * s.sinus(h * (1 + 0.04 * w.schritt())) + 0.4 * bp.schritt(z.rauschen()) * (0.5 + 0.5 * w.schritt()));
  }
  for (var k = 0; k < 11; k++) {
    _stoss(p, z, 0.02 + 0.56 * z.naechste(), 0.5 * z.naechste(), 0.0009, [Filter.band(2800, q: 0.8)]);
  }
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.08, ziel: 0.55);
}

/// Blanker Draht unter der Klemme: Es knistert, dann hält es.
Bus _handKlemme(int v) {
  final z = KlangZufall(10170 + v), p = Float64List(_n(0.5));
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.004 + 0.1 * math.pow(z.naechste(), 1.2), 0.45 * z.naechste(), 0.0007, [Filter.hoch(3600)]);
  }
  _knarzt(p, z, 0.06, 0.1, 0.2, 90, 60, const [(1350, 1, 0.014), (2700, 0.7, 0.01)]);
  _koerper(p, z, 0.2, 0.7, const [(860, 1, 0.03), (1920, 0.8, 0.022), (3700, 0.4, 0.014)], streu: 0.04);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.12, ziel: 0.66);
}

/// Ein Gartenzwerg bekommt sein Schild: Gips, hohl, mit Würde.
Bus _handZwerg(int v) {
  final z = KlangZufall(10180 + v), p = Float64List(_n(0.65)), f = const [1.0, 1.16, 0.88][v % 3];
  _stoss(p, z, 0.003, 0.6, 0.003, [Filter.tief(1900)]);
  _koerper(p, z, 0.003, 0.95, [(355 * f, 1, 0.075), (742 * f, 0.75, 0.05), (1310 * f, 0.4, 0.03), (2260 * f, 0.18, 0.016)], streu: 0.02);
  // Das Schild schwingt an seinem Draht und klopft zweimal auf den Bauch.
  for (final (t, a) in const [(0.17, 0.35), (0.29, 0.2), (0.38, 0.1)]) {
    _koerper(p, z, t, a, [(355 * f, 0.7, 0.05), (1580, 0.6, 0.014), (2600, 0.4, 0.009)], streu: 0.03);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.18, ziel: 0.74);
}

/// Drei Stockwerke Sahne kommen ins Rutschen, und zwei Leute halten die Luft an.
Bus _handTorte(int v) {
  final z = KlangZufall(10190 + v), p = Float64List(_n(1.1));
  for (var k = 0; k < 6; k++) {
    final t = 0.004 + 0.085 * k + 0.012 * z.naechste(), a = math.exp(-0.35 * k);
    _koerper(p, z, t, 0.36 * a, [for (final (h, g, d) in _steingut) (h * (0.72 + 0.03 * (k % 2)), g, d * 1.2)], streu: 0.03);
    _stoss(p, z, t, 0.6 * a, 0.012, [Filter.tief(480)]);
  }
  _streift(p, z, 0.05, 0.45, 0.34, [Filter.band(420, q: 0.9)], unruhe: 1, rau: 18);
  // Einatmen, erschrocken.
  final luft = Filter.band(1500, q: 1.1);
  for (var i = 0; i < _n(0.3); i++) {
    final u = i / _n(0.3);
    if (i % 32 == 0) luft.stimme(Filter.band(1300 + 900 * u, q: 1.1));
    p[_n(0.5) + i] += 0.6 * luft.schritt(z.rauschen()) * math.pow(math.sin(math.pi * math.pow(u, 1.7)), 1.2);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.7);
}

/// Die Kanne wird abgestellt, der Deckel klappert nach.
Bus _handKannezurueck(int v) {
  final z = KlangZufall(10200 + v), p = Float64List(_n(0.6));
  _stoss(p, z, 0.003, 0.7, 0.005, [Filter.tief(1100)]);
  _koerper(p, z, 0.003, 0.6, const [(300, 1, 0.05), (640, 0.8, 0.04), (1390, 0.6, 0.05), (2540, 0.35, 0.035)], streu: 0.05);
  for (final (t, a) in const [(0.09, 0.4), (0.15, 0.24), (0.195, 0.14), (0.225, 0.08)]) {
    _koerper(p, z, t, a, _steingut, streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.66);
}

const _Moden _stricknadel = [(1720, 1, 0.016), (3180, 0.55, 0.011), (5240, 0.28, 0.007)];

/// Zwei Stricknadeln treffen sich: klick, und der Faden rutscht hinterher.
Bus _handNadeln(int v) {
  final z = KlangZufall(10310 + v), p = Float64List(_n(0.2)), f = 1 + 0.05 * v;
  _stoss(p, z, 0.003, 0.35, 0.0012, [Filter.band(2600 * f, q: 0.8)]);
  _koerper(p, z, 0.003, 0.7, [for (final (h, a, d) in _stricknadel) (h * f, a, d)], streu: 0.02);
  _koerper(p, z, 0.034 + 0.006 * v, 0.34, [for (final (h, a, d) in _stricknadel) (h * f * 0.86, a, d)], streu: 0.03);
  _streift(p, z, 0.04, 0.06, 0.12, [Filter.band(2400, q: 0.6), Filter.tief(5200)], unruhe: 0.5, rau: 70);
  return _raum(p, raum: _kammer, hall: 0.09, nach: 0.08, ziel: 0.44);
}

/// Die Reihe ist zu Ende: Das Gestrick dreht sich um, und die Nadel steckt sich neu hinein.
Bus _handReihe(int v) {
  final z = KlangZufall(10320 + v), p = Float64List(_n(0.55));
  _streift(p, z, 0.004, 0.2, 0.42, [Filter.band(900 + 120.0 * v, q: 0.6), Filter.tief(3200)], unruhe: 0.6, rau: 40);
  _stoss(p, z, 0.2, 0.5, 0.009, [Filter.tief(620)]);
  _koerper(p, z, 0.27, 0.6, _stricknadel, streu: 0.03);
  _koerper(p, z, 0.33 + 0.02 * v, 0.42, [for (final (h, a, d) in _stricknadel) (h * 0.88, a, d)], streu: 0.03);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.56);
}

/// Alles wieder auf: Masche um Masche springt heraus, immer schneller, und der Faden kringelt sich.
Bus _handRibbeln(int v) {
  final z = KlangZufall(10330 + v), p = Float64List(_n(1.0));
  var t = 0.006;
  while (t < 0.78) {
    final u = t / 0.78;
    _stoss(p, z, t, (0.4 + 0.4 * z.naechste()) * (1 - 0.4 * u), 0.0035, [Filter.band(1300 + 900 * u + 260 * z.naechste(), q: 0.9)]);
    _streift(p, z, t, 0.018, 0.2, [Filter.band(3000, q: 0.7), Filter.tief(6000)], unruhe: 0.4, rau: 120);
    t += 0.052 * (1 - 0.6 * u) * (0.85 + 0.3 * z.naechste());
  }
  _streift(p, z, 0.76, 0.12, 0.22, [Filter.band(1800, q: 0.6), Filter.tief(4200)], unruhe: 0.6, rau: 40);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.6);
}

/// Eine Masche fällt. Man hört sie kaum, aber man hört, dass jemand die Luft anhält.
Bus _handMasche(int v) {
  final z = KlangZufall(10340 + v), p = Float64List(_n(0.6)), s = Schwinger();
  _koerper(p, z, 0.003, 0.4, _stricknadel, streu: 0.04);
  // Sie rutscht drei Reihen tief.
  for (var k = 0; k < 4; k++) {
    final t = 0.06 + 0.075 * k;
    _stoss(p, z, t, 0.6 - 0.1 * k, 0.004, [Filter.band(1700 - 230.0 * k, q: 1.1)]);
    _streift(p, z, t, 0.03, 0.2, [Filter.band(2600 - 300.0 * k, q: 0.8)], unruhe: 0.3, rau: 90);
  }
  for (var i = 0; i < _n(0.3); i++) {
    final u = i / _n(0.3);
    p[_n(0.05) + i] += 0.16 * s.sinus(880 * math.pow(0.5, u * 1.1).toDouble()) * weich(u / 0.05) * math.exp(-3 * u);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.52);
}

/// Die Sprechtaste der Hafendurchsage: klack, der Verstärker holt Luft, und über dem Wasser knackt ein Trichter.
Bus _handSprechtaste(int v) {
  final z = KlangZufall(10350 + v), p = Float64List(_n(0.85)), brumm = Schwinger(), ober = Schwinger(), rausch = Filter.band(1500, q: 0.7);
  _stoss(p, z, 0.003, 0.6, 0.002, [Filter.tief(3400)]);
  _koerper(p, z, 0.003, 0.7, const [(420, 1, 0.028), (980, 0.7, 0.018), (1870, 0.4, 0.01)]);
  _stoss(p, z, 0.06, 0.8, 0.004, [Filter.band(900, q: 1)]);
  for (var i = 0; i < _n(0.7); i++) {
    final u = i / _n(0.7), a = weich(u / 0.12) * weich((1 - u) / 0.35);
    p[_n(0.06) + i] += a * (0.1 * brumm.sinus(100) + 0.06 * ober.sinus(300) + 0.2 * rausch.schritt(z.rauschen()));
  }
  return _raum(p, raum: _gang, hall: 0.3, nach: 0.3, ziel: 0.6);
}
