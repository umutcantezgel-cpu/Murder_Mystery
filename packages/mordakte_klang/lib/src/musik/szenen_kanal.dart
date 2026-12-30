part of 'szenen.dart';

// Nachts am Kanal, von drinnen gehört („Letzter Tanz 1764“, Kapitel 3): Wer im Dunkeln liegt, bringt diese Geräusche in ihre Reihenfolge.

Raum _kanal(int samen) => Raum.neu(1.1, vor: 0.03, dumpf: 0.7, samen: samen);

/// Eine Spieluhr nebenan: Die Wand lässt die Töne durch und behält das Glitzern.
Bus _uhrdurchwand(KlangZufall z) {
  final b = Bus(_n(4.4), ring: false);
  var t = 0.04;
  for (final (midi, schlaege) in const [(69, 1), (72, 1), (76, 1), (80, 1), (81, 1), (76, 1), (72, 1), (71, 1), (69, 2)]) {
    b.mische(spieluhr(440 * math.pow(2, (midi - 69) / 12).toDouble(), 1.5, 0.7 + 0.1 * z.naechste(), z), _n(t));
    t += schlaege * 0.27 + 0.008 * z.naechste();
  }
  final wand = Filter.tief(1150, q: 0.6), noch = Filter.tief(1500, q: 0.6), kammer = Filter.band(410, q: 0.9), p = Float64List(b.l.length);
  for (var i = 0; i < p.length; i++) {
    final x = 0.5 * (b.l[i] + b.r[i]);
    p[i] = noch.schritt(wand.schritt(x)) + 0.5 * kammer.schritt(x);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.004, dumpf: 0.9, samen: 6101), hall: 0.3, nach: 0.5);
}

/// Drei Münzen, sehr langsam auf Holz gezählt. Der sie hergibt, seufzt.
Bus _dreimuenzen(KlangZufall z) {
  final p = Float64List(_n(3.3)), hauch = Filter.band(620, q: 1.1), luft = Filter.band(1700, q: 0.8);
  for (final (k, ab) in const [(0, 0.05), (1, 0.95), (2, 1.85)]) {
    final f = 1 + 0.05 * k;
    for (final (t, a) in const [(0.0, 1.0), (0.07, 0.35), (0.115, 0.2), (0.14, 0.1)]) {
      _moden(p, z, ab + t, 0.13 * a, [(4380 * f, 1, 0.14), (6910 * f, 0.6, 0.09), (2650 * f, 0.35, 0.07)]);
      _moden(p, z, ab + t, 0.1 * a, const [(310, 1, 0.05), (690, 0.6, 0.04)]);
    }
    final i0 = _n(ab + 0.28), n = _n(0.5 + 0.12 * k);
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final u = i / n, r = z.rauschen();
      if (i % 64 == 0) hauch.stimme(Filter.band(760 - 330 * u, q: 1.1));
      p[i0 + i] += (0.55 * hauch.schritt(r) + 0.05 * luft.schritt(r)) * (0.09 + 0.03 * k) * math.pow(math.sin(math.pi * math.pow(u, 0.6)), 1.4);
    }
  }
  return _raum(p, raum: _kanal(6102), hall: 0.12, nach: 0.5);
}

/// Einer rudert davon, schneller, als er gekommen ist: fünf hastige Schläge, jeder leiser und dumpfer.
Bus _rudertfort(KlangZufall z) {
  final p = Float64List(_n(3.4)), weg = Filter.tief(6000, q: 0.5), glucks = Filter.band(620, q: 1.2), zisch = Filter.band(2100, q: 0.7);
  for (var k = 0; k < 5; k++) {
    final ab = 0.04 + 0.62 * k, a = math.pow(0.74, k).toDouble();
    _knarzt(p, z, ab, 0.14, 95.0 + 8 * k, 0.16 * a, f: 900);
    _moden(p, z, ab + 0.02, 0.09 * a, const [(210, 1, 0.05), (480, 0.6, 0.04)]);
    final i0 = _n(ab + 0.16), n = _n(0.42);
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate, r = z.rauschen();
      p[i0 + i] += a * (0.8 * glucks.schritt(r) * weich(s / 0.02) * math.exp(-s / 0.09) + 0.3 * zisch.schritt(r) * weich(s / 0.03) * math.exp(-s / 0.12));
    }
    for (var j = 0; j < 4; j++) {
      _blase(p, z, ab + 0.3 + 0.24 * z.naechste(), 0.07 * a, 480 + 500 * z.naechste());
    }
  }
  for (var i = 0; i < p.length; i++) {
    if (i % 256 == 0) weg.stimme(Filter.tief(6000 - 4300 * i / p.length, q: 0.5));
    p[i] = weg.schritt(p[i]);
  }
  return _raum(p, raum: _kanal(6103), hall: 0.3, nach: 0.9);
}

/// Das Tau ist bis auf einen Faden durch. Dann reißt der Faden: kurz und hell, und das Ende klatscht ins Wasser.
Bus _taureisst(KlangZufall z) {
  final p = Float64List(_n(2.2));
  for (var t = 0.03; t < 0.62; t += 0.035 + 0.05 * z.naechste()) {
    _stoss(p, z, t, 0.10 + 0.28 * t, 0.0022, Filter.band(1500 + 2200 * t, q: 1.2));
  }
  for (final (f, a, t60) in const [(1318.0, 0.34, 0.5), (2651.0, 0.2, 0.32), (4010.0, 0.12, 0.2), (5420.0, 0.06, 0.12)]) {
    // Beim Reißen fällt die Spannung, der Ton rutscht ein Stück nach unten.
    final i0 = _n(0.7), n = _n(t60 * 1.4);
    var ph = 0.0;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      ph += zweiPi * f * (0.93 + 0.07 * math.exp(-s / 0.05)) / musikRate;
      p[i0 + i] += a * math.min(1, i / 12) * math.exp(-6.9 * s / t60) * math.sin(ph);
    }
  }
  _stoss(p, z, 0.7, 0.7, 0.0016, Filter.band(3600, q: 0.6));
  _wusch(p, z, 0.74, 0.22, 0.22, Filter.band(1800, q: 0.7), ein: 0.2);
  _platscht(p, z, 1.08, 0.5);
  return _raum(p, raum: _kanal(6104), hall: 0.25, nach: 0.8);
}

/// Ein Boot, das keiner lenkt: ein dumpfes Rumms am Pfahl, dann noch eins, weiter weg. Dazwischen lacht das Wasser darunter.
Bus _ohnelenker(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (ab, a, f) in const [(0.05, 1.0, 1.0), (1.55, 0.42, 1.12)]) {
    _stoss(p, z, ab, 0.9 * a, 0.012, Filter.tief(260, q: 0.7));
    _moden(p, z, ab, 0.55 * a, [(74 * f, 1, 0.3), (131 * f, 0.7, 0.22), (243 * f, 0.4, 0.13), (418 * f, 0.18, 0.07)]);
    _knarzt(p, z, ab + 0.16, 0.42, 58, 0.2 * a, f: 620);
    for (var j = 0; j < 5; j++) {
      _blase(p, z, ab + 0.35 + 0.7 * z.naechste(), 0.12 * a, 240 + 300 * z.naechste());
    }
  }
  return _raum(p, raum: _kanal(6105), hall: 0.3, nach: 0.9);
}

/// Eine Ente, der man die Vorfahrt genommen hat: drei Sätze, beim zweiten schlägt sie mit den Flügeln aufs Wasser, der dritte ist nur noch für sie selbst.
Bus _entevorfahrt(KlangZufall z) {
  final p = Float64List(_n(2.9));
  void quak(double t, double lang, double f, double a) {
    final f1 = Filter.band(1080, q: 2.4), f2 = Filter.band(2250, q: 2.2), f3 = Filter.band(3300, q: 2.5), s = Schwinger();
    for (var i = 0; i < _n(lang) && _n(t) + i < p.length; i++) {
      final u = i / _n(lang), x = s.saege(f * (1.1 - 0.22 * u)) * (0.75 + 0.25 * math.sin(zweiPi * 62 * i / musikRate)) + 0.12 * z.rauschen();
      p[_n(t) + i] += a * (f1.schritt(x) + 0.75 * f2.schritt(x) + 0.3 * f3.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.7);
    }
  }

  quak(0.04, 0.36, 285, 0.7);
  quak(0.46, 0.14, 270, 0.6);
  quak(0.64, 0.14, 265, 0.6);
  quak(0.82, 0.3, 292, 0.7);
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, 1.12 + 0.075 * k, 0.4 - 0.03 * k, 0.014, Filter.band(1300 + 500 * z.naechste(), q: 0.6));
    _blase(p, z, 1.15 + 0.08 * k, 0.09, 500 + 400 * z.naechste());
  }
  quak(1.9, 0.12, 238, 0.3);
  quak(2.08, 0.12, 232, 0.24);
  quak(2.3, 0.2, 226, 0.2);
  return _raum(p, raum: _kanal(6106), hall: 0.28, nach: 0.9);
}
