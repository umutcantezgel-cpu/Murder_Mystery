part of 'szenen.dart';

// Die gespielten Anfänge der Kapitel 13 bis 24 und von „Zartbitter 1908“ (`lib/geschichte/ankunft/`): Jedes Geräusch beginnt
// mit dem Druck auf den Knopf und läuft im Takt des Bilds. Wer dort eine Zeit ändert, zieht hier mit.

/// Ein Tropfen auf etwas, das klingt.
void _tropft(Float64List p, KlangZufall z, double t, double a, List<(double, double, double)> koerper, {double dumpf = 2600, double platsch = 0.2}) {
  _stoss(p, z, t, platsch * a, 0.0025, Filter.band(dumpf, q: 0.8));
  _moden(p, z, t, a, koerper);
}

/// Schnee, der ins Rutschen kommt: leise, dann schneller, dann überall.
void _rutscht(Float64List p, KlangZufall z, double ab, double lang, double a, {double f = 900}) {
  final koernig = Filter.band(f, q: 0.5), tief = Filter.tief(260), wand = Wanderer(z, 34);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, x = z.rauschen();
    p[_n(ab) + i] += a * u * u * weich((1 - u) / 0.04) * (koernig.schritt(x) * (0.7 + 0.5 * wand.schritt()) + 1.4 * tief.schritt(x));
  }
}

/// Er kommt unten an, und alles, was locker war, kommt nach.
void _schneeauf(Float64List p, KlangZufall z, double t, double a, {int nach = 9, double breit = 0.9}) {
  _stoss(p, z, t, 1.5 * a, 0.055, Filter.tief(190));
  _stoss(p, z, t + 0.004, 0.8 * a, 0.03, Filter.band(620, q: 0.5));
  _stoss(p, z, t + 0.02, 0.26 * a, 0.14, Filter.band(2300, q: 0.4));
  for (var k = 0; k < nach; k++) {
    final g = a * (0.5 + 0.5 * z.naechste()) * (1 - 0.7 * k / nach), s = t + 0.12 + breit * (k + z.naechste()) / nach;
    _stoss(p, z, s, 0.4 * g, 0.014, Filter.tief(420 + 200 * z.naechste()));
    _stoss(p, z, s, 0.12 * g, 0.006, Filter.band(1700, q: 0.6));
  }
}

/// Kapitel 13: Beim dritten Tippen gibt der Baum auf. Die Kugeln stoßen aneinander, die Nadeln rieseln aufs Parkett, und eine
/// Kugel springt davon und bleibt ganz.
Bus _baumnadelt(KlangZufall z) {
  final p = Float64List(_n(3.1));
  _wusch(p, z, 0.01, 0.34, 0.3, Filter.band(2300, q: 0.5), ein: 0.15);
  for (var i = 0; i < 11; i++) {
    final f = 1450 + 1900 * z.naechste(), ab = 0.03 + 0.05 * i * z.naechste();
    for (var k = 0; k < 3; k++) {
      _moden(p, z, ab + 0.224 * k, 0.11 * math.exp(-0.8 * k) * (0.5 + 0.5 * z.naechste()), [(f, 1, 0.16), (f * 2.71, 0.5, 0.09), (f * 4.3, 0.2, 0.05)]);
    }
  }
  for (var k = 0; k < 420; k++) {
    final u = math.pow(z.naechste(), 0.8).toDouble(), t = 0.24 + 1.7 * u, g = math.sin(math.pi * math.min(1, 0.12 + u)) * (0.3 + 0.7 * z.naechste());
    _stoss(p, z, t, 0.4 * g, 0.0011, Filter.band(3600 + 3600 * z.naechste(), q: 1.4));
  }
  var t = 0.74, d = 0.36;
  for (var k = 0; k < 6; k++) {
    _moden(p, z, t, 0.3 * math.pow(0.66, k), const [(1960, 1, 0.1), (3340, 0.5, 0.06), (5210, 0.25, 0.04)]);
    _stoss(p, z, t, 0.3 * math.pow(0.6, k).toDouble(), 0.006, Filter.tief(520));
    t += d;
    d *= 0.66;
  }
  final rollt = Filter.band(1250, q: 1.4), ei = Schwinger(0);
  for (var i = 0, n = _n(0.95), ab = _n(1.9); i < n; i++) {
    final u = i / n;
    p[ab + i] += 0.13 * weich(u / 0.1) * (1 - u) * rollt.schritt(z.rauschen()) * (0.55 + 0.45 * ei.sinus(11 - 7 * u));
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 4701), hall: 0.2, nach: 0.6);
}

/// Kapitel 14: Der zweite Biss trifft die Mitte. Die Marmelade macht einen Bogen und landet auf dem Hemd.
Bus _krapfenbiss(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _wusch(p, z, 0.01, 0.2, 0.36, Filter.band(720, q: 0.6), ein: 0.5);
  for (var k = 0; k < 14; k++) {
    _stoss(p, z, 0.02 + 0.15 * z.naechste(), 0.14 * z.naechste(), 0.002, Filter.band(2400 + 1500 * z.naechste(), q: 0.9));
  }
  // „Pfft“, und dann eine Weile nur Flug.
  final spritz = Filter.band(1500, q: 1.1), nass = Wanderer(z, 70);
  var ph = 0.0;
  for (var i = 0, n = _n(0.24), ab = _n(0.3); i < n; i++) {
    final u = i / n;
    ph += (150 + 210 * u) / musikRate;
    p[ab + i] += weich(u / 0.05) * math.pow(1 - u, 1.4) * (0.5 * spritz.schritt(z.rauschen()) * (0.5 + nass.schritt().abs()) + 0.12 * math.sin(zweiPi * ph));
  }
  _stoss(p, z, 1.0, 0.9, 0.012, Filter.tief(700));
  _stoss(p, z, 1.0, 0.4, 0.02, Filter.band(1250, q: 0.8));
  _blubb(p, z, 1.02, 0.14, 420, 0.03);
  _blubb(p, z, 1.3, 0.09, 360, 0.035);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.5, samen: 4702), hall: 0.14, nach: 0.5);
}

/// Kapitel 15: Es tropft aus sechs Dachrinnen, und jede hat ihren Takt. Darunter stehen ein Eimer, ein Briefkasten, eine
/// Schüssel, ein Regenschirm, eine Pfütze und eine Gießkanne. Takte und Anfänge stehen in `_rinnen` (geschichte_15.dart).
Bus _dachrinnen(KlangZufall z) {
  const lang = 8.9, takte = [0.9, 1.35, 0.6, 1.7, 1.1, 0.75], versatz = [0.7068, 0.6856, 0.5512, 0.0823, 0.9872, 0.2452];
  final b = Bus(_n(lang), ring: false);
  for (var i = 0; i < 6; i++) {
    final p = Float64List(_n(lang));
    for (var t = takte[i] * (1 - versatz[i]), k = 0; t < lang - 0.5; t += takte[i], k++) {
      final a = 0.7 + 0.3 * z.naechste();
      switch (i) {
        case 0:
          _tropft(p, z, t, 0.4 * a, const [(587, 1, 0.24), (1376, 0.5, 0.15), (2460, 0.25, 0.09)]);
          _blubb(p, z, t + 0.03, 0.09 * a, 540, 0.03);
        case 1:
          _tropft(p, z, t, 0.36 * a, const [(494, 1, 0.09), (1130, 0.7, 0.06), (2870, 0.35, 0.04)], platsch: 0.3);
        case 2:
          _tropft(p, z, t, 0.26 * a, const [(1480, 1, 0.34), (3110, 0.4, 0.2), (5300, 0.15, 0.1)], platsch: 0.12);
        case 3:
          _stoss(p, z, t, 0.55 * a, 0.012, Filter.band(300, q: 1.1));
          _stoss(p, z, t, 0.16 * a, 0.004, Filter.band(1500, q: 0.8));
        case 4:
          _blubb(p, z, t, 0.24 * a, k.isEven ? 880 : 740, 0.034);
          _stoss(p, z, t, 0.14 * a, 0.006, Filter.band(2100, q: 0.7));
        case 5:
          _tropft(p, z, t, 0.36 * a, const [(440, 1, 0.13), (905, 0.7, 0.1), (1790, 0.3, 0.06)], platsch: 0.16);
          _blubb(p, z, t + 0.05, 0.08 * a, 330, 0.045);
      }
    }
    b.mische(Probe.mono(p), 0, lage: -0.75 + 0.3 * i);
  }
  b.addiere(Raum.neu(1.0, vor: 0.02, dumpf: 0.45, samen: 4703).hall(b), 0.22);
  return b..blende(ein: 0.002, aus: 1.2);
}

/// Kapitel 15 und „Zartbitter“: Der Schnee auf dem Vordach hat auf diesen Tag gewartet. Nach 0,35 Sekunden löst er sich, bei
/// 0,9 ist er unten, und ein letztes Stück überlegt noch.
Bus _schneebrett(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _ruckt(p, z, 0.12, 0.3, 0.16, 46, 78, 330);
  _rutscht(p, z, 0.32, 0.6, 0.62);
  _schneeauf(p, z, 0.9, 0.9);
  _rutscht(p, z, 2.0, 0.26, 0.2, f: 1400);
  _stoss(p, z, 2.3, 0.7, 0.02, Filter.tief(380));
  _stoss(p, z, 2.3, 0.2, 0.012, Filter.band(1500, q: 0.6));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.016, dumpf: 0.7, samen: 4704), hall: 0.18, nach: 0.7);
}

/// Kapitel 16: Der Schaffner locht eine Fahrkarte von 1961, sehr langsam. Erst nach 0,8 Sekunden schließt sich die Zange, und
/// alle hören, wie der Schnipsel fällt.
Bus _lochtlangsam(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _ruckt(p, z, 0.02, 0.72, 0.2, 24, 62, 1350);
  _wusch(p, z, 0.3, 0.45, 0.07, Filter.band(2600, q: 0.7), ein: 0.8);
  _stoss(p, z, 0.79, 1.1, 0.0022, Filter.band(2400, q: 0.8));
  _moden(p, z, 0.79, 0.42, const [(1840, 1, 0.07), (3150, 0.8, 0.055), (4920, 0.5, 0.04), (760, 0.6, 0.05)]);
  _stoss(p, z, 0.8, 0.6, 0.01, Filter.tief(480));
  _moden(p, z, 1.04, 0.14, const [(2300, 1, 0.05), (4100, 0.6, 0.04)]);
  // Er ist aus Pappe und wiegt nichts.
  for (final (t, a) in const [(1.62, 0.2), (1.74, 0.11), (1.8, 0.06)]) {
    _stoss(p, z, t, a, 0.0016, Filter.band(3100, q: 1.1));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 4705), hall: 0.14, nach: 0.5);
}

/// Kapitel 19: Die Kasse stimmt. Die Lade springt auf und geht wieder zu, die Ziffern laufen, und dann bleiben alle drei an
/// derselben Stelle stehen, jeden Abend.
Bus _kassestimmt(KlangZufall z) {
  final p = Float64List(_n(2.3));
  _stoss(p, z, 0.01, 0.6, 0.004, Filter.band(1300, q: 0.8));
  _moden(p, z, 0.05, 0.3, const [(2093, 1, 0.5), (5230, 0.4, 0.3), (8100, 0.15, 0.15)]);
  _wusch(p, z, 0.03, 0.14, 0.4, Filter.band(700, q: 0.7), ein: 0.7);
  _stoss(p, z, 0.16, 0.8, 0.012, Filter.tief(420));
  for (var k = 0; k < 26; k++) {
    final f = 2700 + 3600 * z.naechste();
    _moden(p, z, 0.17 + 0.26 * math.pow(z.naechste(), 1.6), 0.1 * z.naechste(), [(f, 1, 0.06), (f * 1.52, 0.6, 0.04)]);
  }
  _wusch(p, z, 0.62, 0.15, 0.36, Filter.band(620, q: 0.7), ein: 0.8);
  _stoss(p, z, 0.78, 1.0, 0.014, Filter.tief(380));
  _moden(p, z, 0.78, 0.2, const [(310, 1, 0.08), (930, 0.6, 0.05)]);
  for (var t = 0.84, k = 0; t < 1.42; t += 0.026 + 0.001 * k, k++) {
    _stoss(p, z, t, 0.14, 0.0012, Filter.band(2100 + 500 * (k % 3), q: 1.2));
  }
  for (final (t, f) in const [(1.46, 1180.0), (1.6, 1180.0), (1.74, 1180.0)]) {
    _stoss(p, z, t, 0.5, 0.003, Filter.band(1500, q: 0.9));
    _moden(p, z, t, 0.2, [(f, 1, 0.05), (f * 2.4, 0.5, 0.035)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 4706), hall: 0.14, nach: 0.5);
}

/// Kapitel 20: Ein Stern fällt, anderthalb Sekunden lang. Man hört ihn natürlich nicht. Aber wenn, dann so.
Bus _sternschnuppe(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  const stufen = [98, 95, 93, 90, 88, 86, 83, 81, 78, 76, 74, 71];
  for (final (k, m) in stufen.indexed) {
    final u = k / (stufen.length - 1);
    b.mische(celesta(_hz(m), 1.1, 0.34 * (1 - 0.72 * u), z), _n(1.35 * math.pow(u, 0.8)), g: 0.6, lage: 0.7 - 1.3 * u);
  }
  final p = Float64List(_n(1.7)), luft = Filter.band(5200, q: 1.3);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    p[i] = 0.05 * weich(u / 0.1) * math.pow(1 - u, 1.6) * luft.schritt(z.rauschen());
  }
  b.mische(Probe.mono(p), 0, lage: 0.2);
  b.addiere(Raum.neu(2.6, vor: 0.03, dumpf: 0.3, samen: 4707).hall(b), 0.5);
  return b..blende(ein: 0.002, aus: 1.4);
}

/// Kapitel 20: Das Schiff heißt „Geduld“, und so tutet es auch. Erst Luft, dann lange nichts, dann ein kleiner, höflicher Ton,
/// und der See sagt ihn noch einmal.
Bus _geduldhorn(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _wusch(p, z, 0.02, 0.42, 0.16, Filter.band(1500, q: 0.6), ein: 0.7);
  void horn(double ab, double lang, double a, double grenze) {
    final toene = [Schwinger(0.1), Schwinger(0.45), Schwinger(0.7)], luft = Filter.band(1050, q: 0.6), dumpf = Filter.tief(grenze, q: 0.8), bebt = Wanderer(z, 7);
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, h = weich(s / 0.14) * weich((lang - s) / 0.3), f = 1 - 0.09 * math.exp(-s / 0.1) + 0.004 * bebt.schritt() - 0.03 * weich((s - lang + 0.3) / 0.3);
      final q = toene[0].saege(233.1 * f) + 0.7 * toene[1].saege(293.7 * f) + 0.25 * toene[2].saege(466.2 * f);
      p[_n(ab) + i] += a * h * (dumpf.schritt(q) + 0.16 * luft.schritt(z.rauschen()));
    }
  }

  horn(0.55, 0.22, 0.12, 700);
  horn(0.95, 1.5, 0.4, 1350);
  horn(2.95, 1.4, 0.05, 520);
  return _raum(p, raum: Raum.neu(3.0, vor: 0.07, dumpf: 0.6, samen: 4708), hall: 0.42, nach: 1.4);
}

/// Kapitel 22: Das Museum lässt einen Teil von seinem Dach fallen. Erst einen Ziegel, dann die fünfzehn, die sich an ihm
/// festgehalten haben.
Bus _dachziegel(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _ruckt(p, z, 0.01, 0.26, 0.24, 60, 120, 900);
  for (var i = 0; i < 16; i++) {
    final t = 0.7 + 0.05 * i + 0.018 * z.naechste(), a = i == 0 ? 1.0 : 0.45 + 0.4 * z.naechste(), f = 640 + 420 * z.naechste();
    if (i < 10) _stoss(p, z, 0.06 + 0.05 * i, 0.16, 0.004, Filter.band(1900 + 700 * z.naechste(), q: 1));
    _stoss(p, z, t, 0.8 * a, 0.004, Filter.band(1700, q: 0.7));
    _stoss(p, z, t, 0.7 * a, 0.016, Filter.tief(360));
    _moden(p, z, t, 0.3 * a, [(f, 1, 0.045), (f * 2.3, 0.7, 0.03), (f * 4.1, 0.35, 0.02)]);
    for (var k = 0; k < 3; k++) {
      _moden(p, z, t + 0.03 + 0.3 * z.naechste(), 0.1 * a * z.naechste(), [(1500 + 2600 * z.naechste(), 1, 0.02)]);
    }
  }
  // Staub. Und einer dreht sich noch.
  _wusch(p, z, 1.3, 1.3, 0.1, Filter.band(900, q: 0.4), ein: 0.25);
  for (var t = 1.95, d = 0.17, k = 0; k < 9; t += d, d *= 0.8, k++) {
    _moden(p, z, t, 0.13 * math.pow(0.86, k), const [(910, 1, 0.03), (2150, 0.6, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.02, dumpf: 0.5, samen: 4709), hall: 0.24, nach: 0.9);
}

/// Ein Bus: Diesel im Leerlauf oder am Berg, dazu Kasten und Scheiben, die mitbrummen. [zug] ist die Drehzahl, [nah] die Nähe.
void _bus(Float64List p, KlangZufall z, double ab, double lang, double a, {required double Function(double s) zug, required double Function(double s) nah}) {
  final motor = Schwinger(0.3), halb = Schwinger(0.1), rau = Wanderer(z, 13), kasten = Filter.tief(330, q: 0.9), blech = Filter.band(780, q: 0.8), reifen = Filter.band(1050, q: 0.4);
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, r = zug(s), g = nah(s), f = 25 + 46 * r + 0.9 * rau.schritt(), q = motor.saege(2 * f) + 0.7 * halb.saege(f);
    p[_n(ab) + i] += a * g * (0.6 * kasten.schritt(q) + (0.1 + 0.16 * r) * blech.schritt(q) + 0.05 * r * reifen.schritt(z.rauschen()));
  }
}

/// Kapitel 23: Der Bus hält unter dem Haus. Bremse, Druckluft, Tür.
Bus _bushaelt(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _bus(p, z, 0, 4.4, 0.6, zug: (s) => 0.55 * weich((1.4 - s) / 1.3), nah: (s) => weich((s + 0.35) / 1.2) * weich((4.4 - s) / 1.3) * (s > 1.6 ? 0.62 : 1));
  final f = Schwinger(0), rau = Wanderer(z, 40);
  for (var i = 0, n = _n(0.62), ab = _n(0.85); i < n; i++) {
    final u = i / n;
    p[ab + i] += 0.05 * weich(u / 0.3) * weich((1 - u) / 0.12) * f.sinus(1960 - 170 * u + 26 * rau.schritt());
  }
  _wusch(p, z, 1.62, 0.5, 0.34, Filter.band(3100, q: 0.5), ein: 0.08);
  _wusch(p, z, 2.25, 0.34, 0.24, Filter.band(2400, q: 0.5), ein: 0.1);
  _stoss(p, z, 2.56, 0.6, 0.014, Filter.tief(420));
  _moden(p, z, 2.56, 0.16, const [(240, 1, 0.09), (690, 0.6, 0.06), (1500, 0.3, 0.04)]);
  return _raum(p, raum: Raum.neu(1.2, vor: 0.02, dumpf: 0.7, samen: 4710), hall: 0.16, nach: 0.8);
}

/// Kapitel 23: „Nach mir kommt nur noch Wetter.“ Das Licht im Gang geht aus, die Tür geht zu, und dann ist er weg.
Bus _busfaehrt(KlangZufall z) {
  final p = Float64List(_n(7.0));
  _stoss(p, z, 1.0, 0.4, 0.002, Filter.band(2300, q: 0.9));
  _moden(p, z, 1.0, 0.12, const [(1300, 1, 0.03), (3100, 0.5, 0.02)]);
  _wusch(p, z, 1.22, 0.3, 0.24, Filter.band(2500, q: 0.5), ein: 0.1);
  _stoss(p, z, 1.5, 0.7, 0.014, Filter.tief(400));
  _bus(p, z, 0, 6.9, 0.6,
      zug: (s) => s < 1.7 ? 0 : (s < 3.3 ? 0.62 * weich((s - 1.7) / 1.5) : 0.34 + 0.5 * weich((s - 3.3) / 1.9)), nah: (s) => weich(s / 0.5) * (0.55 + 0.45 * weich((s - 1.7) / 0.5)) * (1 - 0.97 * weich((s - 2.7) / 4.1)) * weich((6.9 - s) / 1.6));
  _wusch(p, z, 1.7, 1.6, 0.09, Filter.band(700, q: 0.5), ein: 0.4);
  return _raum(p, raum: Raum.neu(1.6, vor: 0.03, dumpf: 0.7, samen: 4711), hall: 0.22, nach: 1.0);
}

/// Kapitel 24: Beim Zähneputzen, an einem Montag. Nach anderthalb Sekunden hört die Bürste mitten im Strich auf. Es tropft.
Bus _zaehneputzen(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var t = 0.42, k = 0; t < 1.46; t += 0.125, k++) {
    final f = Filter.band(k.isEven ? 3300 : 2500, q: 0.9);
    _wusch(p, z, t, t > 1.36 ? 0.06 : 0.115, 0.4, f, ein: 0.4);
    _wusch(p, z, t, 0.1, 0.12, Filter.band(700, q: 0.8), ein: 0.4);
  }
  // Das Wort ist da.
  _moden(p, z, 1.53, 0.16, const [(1568, 1, 0.9), (3950, 0.3, 0.4), (6900, 0.1, 0.2)]);
  for (final (t, a) in const [(2.12, 1.0), (2.72, 0.7)]) {
    _stoss(p, z, t, 0.2 * a, 0.004, Filter.band(2300, q: 0.8));
    _blubb(p, z, t + 0.01, 0.22 * a, 690, 0.03);
    _moden(p, z, t, 0.06 * a, const [(930, 1, 0.2), (2140, 0.5, 0.12)]);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.15, samen: 4712), hall: 0.34, nach: 0.8);
}

/// Eine große Glocke mit ihrem Unterton, der länger bleibt als alles andere.
void _grosseglocke(Float64List p, KlangZufall z, double t, double a, double f, {double hell = 1, double lang = 1}) {
  _moden(p, z, t, a, [
    (f * 0.5, 0.5, 4.2 * lang),
    (f, 0.9, 2.6 * lang),
    (f * 1.19, 0.8, 2.1 * lang),
    (f * 1.5, 0.35, 1.5 * lang),
    (f * 2.0, 0.8 * hell, 1.5 * lang),
    (f * 2.51, 0.35 * hell, 0.9 * lang),
    (f * 3.02, 0.35 * hell, 0.7 * lang),
    (f * 4.18, 0.22 * hell, 0.4 * lang),
  ]);
  _stoss(p, z, t, 0.3 * a * hell, 0.006, Filter.band(1500, q: 0.7));
}

/// Kapitel 24: sechs Uhr an den Landungsbrücken. Der Turm schlägt, und ein sehr großes Schiff sagt sehr langsam Guten Abend. Ein
/// kleines antwortet.
Bus _landungsbruecken(KlangZufall z) {
  final p = Float64List(_n(8.2)), turm = Float64List(_n(8.2));
  for (var k = 0; k < 6; k++) {
    _grosseglocke(turm, z, 0.05 + 1.05 * k, 0.2 * (1 + 0.1 * z.rauschen()), 415, hell: 0.5, lang: 0.6);
  }
  void horn(double ab, double lang, double a, List<double> toene, double grenze) {
    final s1 = [for (var k = 0; k < toene.length; k++) Schwinger(0.23 * k)], luft = Filter.band(500, q: 0.6), dumpf = Filter.tief(grenze, q: 0.7), bebt = Wanderer(z, 6);
    for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, h = weich(s / 0.35) * weich((lang - s) / 0.7), f = 1 - 0.05 * math.exp(-s / 0.18) + 0.0016 * bebt.schritt();
      var q = 0.0;
      for (final (k, t) in toene.indexed) {
        q += (1 - 0.2 * k) * s1[k].saege(t * f);
      }
      p[_n(ab) + i] += a * h * (dumpf.schritt(q) + 0.1 * luft.schritt(z.rauschen()));
    }
  }

  horn(1.3, 2.9, 0.42, const [73.4, 110.0, 74.1], 620);
  horn(5.1, 0.5, 0.09, const [349.2, 440.0], 1500);
  horn(5.75, 0.9, 0.09, const [349.2, 440.0], 1500);
  final b = Bus(p.length, ring: false)
    ..mische(Probe.mono(turm), 0, g: 0.9, lage: -0.45)
    ..mische(Probe.mono(p), 0, lage: 0.3);
  b.addiere(Raum.neu(3.4, vor: 0.09, dumpf: 0.55, samen: 4713).hall(b), 0.4);
  return b..blende(ein: 0.002, aus: 1.6);
}

/// „Zartbitter“: Der Schnee fällt so dicht, dass man die Kirche nur noch hört. Sie schwingt mit dem Druck los und wird leiser,
/// und zwischen den Schlägen hört man, wie viel Schnee dazwischen ist.
Bus _schneeglocke(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (var k = 0; k < 5; k++) {
    final t = 0.06 + 0.604 * k;
    _grosseglocke(p, z, t, 0.5 * math.exp(-0.62 * t), k.isEven ? 196 : 195.2, hell: 0.45 * math.exp(-0.5 * t));
    _ruckt(p, z, t + 0.16, 0.2, 0.012, 34, 50, 420);
  }
  final watte = Filter.tief(1500, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] = watte.schritt(p[i]);
  }
  final b = _raum(p, raum: Raum.neu(2.2, vor: 0.05, dumpf: 0.8, samen: 4714), hall: 0.3, nach: 1.2);
  return b..blende(ein: 0.001, aus: 2.4);
}

/// „Zartbitter“: Beim dritten Freudensprung trifft der Hut nach 0,55 Sekunden die Lampe. Nach einer Sekunde ist Vale wieder
/// unten, und alle Schubladen gehen auf. Eine überlegt noch.
Bus _schubladenhopp(KlangZufall z) {
  final p = Float64List(_n(4.0));
  _wusch(p, z, 0.02, 0.4, 0.2, Filter.band(620, q: 0.5), ein: 0.4);
  _stoss(p, z, 0.01, 0.5, 0.016, Filter.tief(300));
  _stoss(p, z, 0.55, 0.4, 0.004, Filter.band(900, q: 0.7));
  _moden(p, z, 0.55, 0.42, const [(392, 1, 0.8), (1010, 0.7, 0.5), (1890, 0.4, 0.3), (3260, 0.2, 0.16)]);
  for (var k = 0; k < 5; k++) {
    _ruckt(p, z, 0.72 + 0.524 * k, 0.16, 0.05 * math.exp(-0.3 * k), 90, 130, 2300);
  }
  _stoss(p, z, 1.0, 1.4, 0.03, Filter.tief(170));
  _stoss(p, z, 1.0, 0.7, 0.008, Filter.band(520, q: 0.7));
  for (var k = 0; k < 12; k++) {
    final t = 1.02 + 0.19 * (k + z.naechste()) / 12, f = 150 + 110 * z.naechste();
    _wusch(p, z, t, 0.08, 0.2, Filter.band(800 + 400 * z.naechste(), q: 0.8), ein: 0.6);
    _stoss(p, z, t + 0.08, 0.5, 0.006, Filter.tief(700));
    _moden(p, z, t + 0.08, 0.2, [(f, 1, 0.07), (f * 2.6, 0.7, 0.045), (f * 5.2, 0.4, 0.03)]);
  }
  _papierzug(p, z, 1.25, 1.1, 0.4);
  _ruckt(p, z, 2.55, 0.34, 0.16, 70, 130, 640);
  _stoss(p, z, 2.93, 0.5, 0.007, Filter.tief(600));
  _moden(p, z, 2.93, 0.24, const [(172, 1, 0.08), (450, 0.7, 0.05), (980, 0.3, 0.03)]);
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 4715), hall: 0.2, nach: 0.8);
}

/// „Zartbitter“: Der Schneehaufen am Tor bricht nach 1,4 Sekunden auf. Darunter war die ganze Zeit jemand, mit Laterne. Bei 2,2
/// sagt er Grüß Gott.
Bus _schneehaufen(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _stoffreibt(p, z, 0.05, 0.4, 0.14);
  for (final (t, a) in const [(0.82, 0.3), (1.08, 0.5), (1.24, 0.7)]) {
    _stoss(p, z, t, 0.4 * a, 0.02, Filter.tief(420));
    _stoss(p, z, t, 0.3 * a, 0.02, Filter.band(1900, q: 0.5));
  }
  _schneeauf(p, z, 1.4, 0.7, nach: 12, breit: 0.6);
  // Er schüttelt sich wie ein Hund.
  for (var k = 0; k < 7; k++) {
    _wusch(p, z, 1.82 + 0.068 * k, 0.07, 0.3 * (1 - 0.09 * k), Filter.band(k.isEven ? 900 : 1300, q: 0.6), ein: 0.4);
  }
  // Die Laterne pendelt in ihrem Bügel.
  for (var k = 0; k < 4; k++) {
    _moden(p, z, 1.7 + 0.42 * k, 0.12 * math.exp(-0.5 * k), const [(1720, 1, 0.12), (2890, 0.6, 0.08), (4650, 0.3, 0.05)]);
    _ruckt(p, z, 1.76 + 0.42 * k, 0.12, 0.05 * math.exp(-0.5 * k), 140, 190, 2600);
  }
  _stoss(p, z, 2.9, 0.3, 0.018, Filter.tief(400));
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.8, samen: 4716), hall: 0.12, nach: 0.6);
}
