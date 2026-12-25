part of 'szenen.dart';

// Die freie Altstadt: das Lied vom Lichterfest, gepfiffen und gegeigt, sechsundvierzig Laternen,
// ein Rad in Fis und ein Tropfen auf dem A.

/// Zwischen den Häusern kommt alles einmal zurück.
Raum _gasse(int samen) => Raum.neu(1.1, vor: 0.028, dumpf: 0.7, samen: samen);

/// Eine gegeigte Zeile: (Schläge, Midi).
Probe _gegeigt(KlangZufall z, List<(double, int)> weise, double schlag, {double v = 0.55}) {
  var t = 0.03;
  return linie([
    for (final (lang, m) in weise)
      () {
        final ton = LinienTon(t, lang * schlag * 0.97, frequenz(m + 0.0), v);
        t += lang * schlag;
        return ton;
      }(),
  ], LinienArt.geige, z);
}

/// Gustl pfeift das Lied vom Lichterfest vor, langsam. Am Kiosk stimmt jemand ein, eine Terz tiefer.
Bus _festpfiff(KlangZufall z) {
  final eins = _gepfiffen(z, const [(79, 2), (76, 1), (74, 1), (72, 1), (74, 2), (67, 1), (72, 1), (74, 1), (76, 1), (74, 1), (72, 3)], 0.5);
  final zwei = _gepfiffen(z, const [(69, 1), (71, 1), (72, 1), (71, 1), (67, 3)], 0.5);
  final b = Bus(eins.length + _n(1.2), ring: false)
    ..mische(Probe.mono(eins), 0, g: 0.62, lage: -0.2)
    ..mische(Probe.mono(zwei), _n(4.03), g: 0.3, lage: 0.6);
  b.addiere(_gasse(5601).hall(b), 0.3);
  return b..blende(ein: 0.002, aus: 0.8);
}

/// Am Abend, vom Markt herüber: einer pfeift, und jemand pfeift die zweite Stimme.
Bus _abendpfiff(KlangZufall z) {
  final eins = _gepfiffen(z, const [(79, 2), (76, 1), (74, 1), (72, 1), (74, 2), (67, 1), (69, 1), (72, 1), (71, 1), (74, 1), (72, 3)], 0.44);
  final zwei = _gepfiffen(z, const [(76, 2), (72, 1), (71, 1), (69, 1), (71, 2), (64, 1), (65, 1), (69, 1), (67, 1), (71, 1), (64, 3)], 0.44);
  final b = Bus(eins.length + _n(1.8), ring: false)
    ..mische(Probe.mono(eins), 0, g: 0.5, lage: -0.35)
    ..mische(Probe.mono(zwei), _n(0.03), g: 0.36, lage: 0.4)
    ..filtere([() => Filter.tief(3200, q: 0.6), () => Filter.hoch(420)]);
  b.addiere(_gasse(5602).hall(b), 0.7);
  return b..blende(ein: 0.05, aus: 1.4);
}

/// Ilja in C-Dur. Es ist fast unanständig. Beim zweiten Mal stampft er mit dem Fuß.
Bus _festgeige(KlangZufall z) {
  const s = 0.4;
  final b = Bus(_n(16 * s + 1.8), ring: false);
  b.mische(_gegeigt(z, const [(2, 79), (1, 76), (1, 74), (1, 72), (2, 74), (1, 67)], s), 0, g: 0.8, lage: 0.1);
  b.mische(_gegeigt(z, const [(2, 79), (1, 76), (1, 74), (1, 72), (1, 74), (1, 71), (1.6, 72)], s, v: 0.7), _n(8 * s), g: 0.9, lage: 0.1);
  // Eine leere Saite nimmt er mit.
  b.mische(_gegeigt(z, const [(4, 67), (3.4, 67)], s, v: 0.35), _n(8 * s), g: 0.3, lage: 0.12);
  final p = Float64List(_n(16 * s + 0.5));
  for (var k = 8; k < 16; k += 2) {
    _moden(p, z, k * s, k == 14 ? 0.6 : 0.42, const [(74, 1, 0.09), (131, 0.5, 0.06), (212, 0.25, 0.04)]);
    _stoss(p, z, k * s, 0.22, 0.01, Filter.band(420, q: 0.7));
  }
  b.mische(Probe.mono(p), 0, lage: 0.05);
  b.addiere(_gasse(5603).hall(b), 0.32);
  return b..blende(ein: 0.002, aus: 1.2);
}

/// Der Schluss vom langsamen Satz: einmal mit A, einmal mit dem Tropfen darauf, der ein B daraus macht.
Bus _tropfenton(KlangZufall z, {required bool nurFalsch}) {
  const s = 0.74;
  final b = Bus(_n(nurFalsch ? 7.6 : 9.8), ring: false);
  List<(double, int)> zeile(int ton) => [(0.5, 78), (0.5, 76), (0.5, 74), (0.5, 73), (1.6, ton), (0.5, 71), (nurFalsch ? 2.6 : 1.2, 71)];
  if (nurFalsch) {
    b.mische(_gegeigt(z, const [(0.5, 78), (0.5, 76), (0.5, 74), (0.5, 73), (1.8, 70)], s * 1.12, v: 0.42), 0, g: 0.85, lage: 0.1);
    // Genau so lang, wie ein Tropfen fällt.
    final p = Float64List(_n(0.4));
    var ph = 0.0;
    for (var i = 0; i < _n(0.09); i++) {
      final u = i / _n(0.09);
      ph += (900 + 700 * u) / musikRate;
      p[i] = 0.35 * math.sin(zweiPi * ph) * math.sin(math.pi * u) * (1 - u);
    }
    b.mische(Probe.mono(p), _n(3.8 * s * 1.12 + 0.42), g: 0.5, lage: 0.35);
    b.mische(_gegeigt(z, const [(0.6, 73), (1.9, 71)], s * 1.12, v: 0.4), _n(3.8 * s * 1.12 + 0.95), g: 0.8, lage: 0.1);
  } else {
    b.mische(_gegeigt(z, zeile(69), s, v: 0.55), 0, g: 0.85, lage: 0.1);
    b.mische(_gegeigt(z, zeile(70), s, v: 0.44), _n(5.5 * s + 0.35), g: 0.85, lage: 0.1);
  }
  b.addiere(_gasse(5604).hall(b), 0.36);
  return b..blende(ein: 0.002, aus: 1.4);
}

Bus _tropfenaufdema(KlangZufall z) => _tropfenton(z, nurFalsch: false);
Bus _tropfenpause(KlangZufall z) => _tropfenton(z, nurFalsch: true);

/// Ein Streichholz: kratzt, zischt auf, und dann brennt es sehr klein.
void _streicht(Float64List p, KlangZufall z, double ab, double a) {
  final kratz = Filter.band(3300, q: 0.7), zisch = Filter.band(5200, q: 0.5), bauch = Filter.band(900, q: 0.6), brennt = Filter.band(1500, q: 0.8);
  for (var i = 0; i < _n(2.1) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, r = z.rauschen();
    final reibt = weich(s / 0.02) * weich((0.24 - s) / 0.03) * (0.5 + 0.5 * z.naechste());
    final auf = s < 0.2 ? 0.0 : weich((s - 0.2) / 0.03) * math.exp(-(s - 0.2) / 0.22);
    final ruhig = weich((s - 0.35) / 0.3) * weich((2.1 - s) / 0.9);
    p[_n(ab) + i] += a * (0.5 * reibt * kratz.schritt(r) + auf * (0.95 * zisch.schritt(r) + 0.7 * bauch.schritt(r)) + 0.035 * ruhig * brennt.schritt(r));
  }
  _knistert(p, z, ab + 0.3, 1.5, 13, 0.2 * a, hoch: 2400);
}

Bus _streichholz(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _streicht(p, z, 0.03, 1);
  return _raum(p, raum: _draussen(), hall: 0.14, nach: 0.4);
}

/// Sechsundvierzig Laternen, eine an der anderen: erst Berta, dann Gustl, und dann geht es so schnell,
/// dass keiner mehr sagen kann, wer der Letzte war.
Bus _laternenkette(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false);
  const leiter = [60, 64, 67, 69, 72, 74, 76, 79, 81, 84];
  var t = 0.1, schritt = 0.85;
  for (var k = 0; k < 46; k++) {
    final p = Float64List(_n(0.5)), lage = 0.85 * math.sin(2.4 * k);
    // Der Docht nimmt die Flamme: ein kleines Fup.
    _wusch(p, z, 0.0, 0.16, 0.34, Filter.band(620 + 500 * z.naechste(), q: 0.8), ein: 0.12);
    b.mische(Probe.mono(p), _n(t), g: 0.5 * (k < 3 ? 1 : 0.55), lage: lage);
    b.mische(celesta(frequenz(leiter[math.min(leiter.length - 1, k * leiter.length ~/ 46)] + (k % 3 == 2 ? 12.0 : 0)), 0.8, k < 3 ? 0.5 : 0.3, z), _n(t + 0.05), g: 0.26, lage: lage);
    t += schritt * (0.85 + 0.3 * z.naechste());
    schritt = math.max(0.055, schritt * 0.74);
  }
  b.addiere(_gasse(5606).hall(b), 0.4);
  return b..blende(ein: 0.002, aus: 1.4);
}

/// Zum ersten Mal in zwanzig Jahren klatscht jemand. Dann klatschen alle.
Bus _marktklatscht(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false);
  saalKlatscht(b, z, 0.05, 5.0, leute: 1, g: 1.1, aus: 1.2);
  saalKlatscht(b, z, 1.5, 4.2, leute: 24, g: 0.8, an: 1.2, aus: 1.8);
  b.addiere(_gasse(5607).hall(b), 0.22);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Das dritte Rad quietscht in Fis. Bei jeder Umdrehung, und das Pflaster holpert dazu.
Bus _radinfis(KlangZufall z) {
  const lang = 5.4;
  final p = Float64List(_n(lang)), rollt = Filter.band(240, q: 0.6), kies = Filter.band(1300, q: 0.5), wand = Wanderer(z, 9);
  double da(double s) => weich(s / 0.4) * weich((lang - s) / 1.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, r = z.rauschen();
    p[i] = da(s) * (0.7 + 0.3 * wand.schritt()) * (0.2 * rollt.schritt(r) + 0.025 * kies.schritt(r));
  }
  for (var t = 0.05; t < lang - 0.4; t += 0.17 + 0.05 * z.naechste()) {
    _moden(p, z, t, 0.2 * da(t) * (0.5 + 0.5 * z.naechste()), const [(96, 1, 0.05), (310, 0.5, 0.03), (760, 0.2, 0.02)]);
  }
  final fis = frequenz(78);
  for (var t = 0.3; t < lang - 0.6; t += 1.02) {
    _angel(p, z, t, 0.36, 0.62 * da(t), fis * 0.985, fis, ruck: 60);
    _angel(p, z, t + 0.42, 0.16, 0.3 * da(t), fis * 0.99, fis * 0.995, ruck: 60);
  }
  return _raum(p, raum: _gasse(5608), hall: 0.26, nach: 0.6);
}

/// Um fünf Uhr früh: zwei Besen, nicht ganz im selben Takt.
Bus _zweibesen(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false);
  for (final (ab, takt, hell, lage, g) in const [(0.05, 0.92, 2300.0, -0.5, 1.0), (0.5, 0.99, 3100.0, 0.5, 0.8)]) {
    final p = Float64List(_n(5.8));
    for (var t = ab; t < 4.9; t += takt) {
      final lang = 0.5 + 0.06 * z.naechste();
      _wusch(p, z, t, lang, 0.42, Filter.band(hell, q: 0.45), ein: 0.35);
      _wusch(p, z, t, lang, 0.14, Filter.band(hell / 4, q: 0.6), ein: 0.35);
      for (var m = 0; m < 12; m++) {
        _stoss(p, z, t + lang * z.naechste(), 0.07 * z.naechste(), 0.001, Filter.hoch(3600));
      }
    }
    b.mische(Probe.mono(p), 0, g: g, lage: lage);
  }
  b.addiere(_gasse(5609).hall(b), 0.36);
  return b..blende(ein: 0.002, aus: 1.0);
}

/// Mittwochs tanzt man Tango: vier Takte aus dem offenen Fenster, und jemand in Gelb klatscht den Takt mit.
Bus _mittwochstango(KlangZufall z) {
  const s = 0.44;
  final b = Bus(_n(17 * s + 1.4), ring: false);
  const griffe = [(45, [57, 60, 64]), (40, [56, 59, 62]), (45, [57, 60, 64]), (40, [56, 59, 64])];
  for (final (t, (bass, griff)) in griffe.indexed) {
    for (final (k, laut) in const [(0.0, 1.0), (1.5, 0.6), (2.0, 0.8), (3.0, 0.7)]) {
      b.mische(pizzicato(frequenz((k == 2 ? bass + 7 : bass) + 0.0), s, 0.6 * laut, z), _n((4 * t + k) * s), g: 0.5, lage: -0.1);
      for (final m in griff) {
        b.mische(akkordeon(frequenz(m + 0.0), s * 0.3, 0.42 * laut, z), _n((4 * t + k) * s), g: 0.2, lage: -0.25);
      }
    }
  }
  b.mische(
    linie([
      for (final (ab, d, m) in const [(0.0, 1.4, 76), (1.5, 0.45, 77), (2.0, 0.9, 76), (3.0, 0.9, 72), (4.0, 1.4, 74), (5.5, 0.45, 76), (6.0, 1.7, 71), (8.0, 1.4, 72), (9.5, 0.45, 74), (10.0, 0.9, 72), (11.0, 0.9, 69), (12.0, 0.9, 71), (13.0, 0.9, 68), (14.0, 0.45, 71), (14.5, 0.45, 68), (15.0, 1.0, 69)])
        LinienTon(ab * s + 0.01, d * s, frequenz(m + 0.0), 0.6),
    ], LinienArt.geige, z),
    0,
    g: 0.42,
    lage: 0.2,
  );
  // Der letzte Akkord, kurz und mit Kinn.
  for (final m in const [45, 57, 60, 64]) {
    b.mische(akkordeon(frequenz(m + 0.0), s * 0.35, 0.6, z), _n(16 * s), g: 0.24, lage: -0.2);
  }
  for (var k = 4; k < 16; k += 2) {
    final p = Float64List(_n(0.12));
    _stoss(p, z, 0.002 + 0.012 * z.naechste(), 0.6, 0.009, Filter.band(1500, q: 1.1));
    b.mische(Probe.mono(p), _n(k * s), g: 0.45, lage: 0.7);
  }
  b.addiere(_gasse(5610).hall(b), 0.3);
  return b..blende(ein: 0.002, aus: 1.0);
}

/// Elf Kinder, und das Krokodil verhaftet jemanden.
Bus _kinderjubel(KlangZufall z) {
  final b = Bus(_n(4.6), ring: false);
  for (var k = 0; k < 11; k++) {
    final f = 360 + 210 * z.naechste(), lage = -0.8 + 1.6 * k / 10;
    var t = 0.03 + 0.22 * z.naechste();
    for (var m = 0; m < 3; m++) {
      final lang = 0.35 + 0.6 * z.naechste();
      b.mische(_hurra(z, f * (1.15 + 0.3 * z.naechste()), lang, mund: 960 + 260 * z.naechste()), _n(t), g: 0.15 * (1 - 0.2 * m), lage: lage);
      t += lang + 0.1 + 0.3 * z.naechste();
      if (t > 3.4) break;
    }
  }
  saalKlatscht(b, z, 0.3, 3.2, leute: 6, g: 0.4, an: 0.5, aus: 1.2);
  b.addiere(_draussen().hall(b), 0.16);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Eine Blechdose mit Hundekuchen, zweimal geschüttelt. In drei Straßen drehen sich Hunde um.
Bus _futterdose(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (ab, zahl) in const [(0.04, 7), (0.62, 9)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + 0.42 * k / zahl + 0.02 * z.naechste();
      _moden(p, z, t, 0.3 * (0.5 + 0.5 * z.naechste()), [(1450 + 300 * z.naechste(), 1, 0.05), (2900, 0.6, 0.035), (4700, 0.3, 0.02), (520, 0.5, 0.04)]);
      _stoss(p, z, t, 0.22, 0.003, Filter.band(1900, q: 0.8));
    }
  }
  // Und weit weg antwortet einer. Man hat ihn nicht einmal gesehen.
  final s = Schwinger(0), mund = Filter.band(780, q: 1.6), weit = Filter.tief(1500, q: 0.6);
  for (final (ab, f) in const [(1.75, 330.0), (2.05, 350.0)]) {
    for (var i = 0; i < _n(0.13); i++) {
      final u = i / _n(0.13);
      p[_n(ab) + i] += 0.16 * math.sin(math.pi * u) * weit.schritt(mund.schritt(s.saege(f * (1.2 - 0.45 * u)) + 0.5 * z.rauschen()));
    }
  }
  return _raum(p, raum: _gasse(5612), hall: 0.24, nach: 0.7);
}

/// Der Brunnen plätschert im Dreivierteltakt. Fast.
Bus _brunnenwalzer(KlangZufall z) {
  const s = 0.4;
  final p = Float64List(_n(6.0)), fliesst = Filter.band(1700, q: 0.5), tief = Filter.band(480, q: 0.7);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, r = z.rauschen();
    p[i] = weich(t / 0.5) * weich((6.0 - t) / 1.2) * (0.05 * fliesst.schritt(r) + 0.05 * tief.schritt(r));
  }
  for (var k = 0; k < 12; k++) {
    // Im dritten Takt verzählt er sich ein wenig.
    final t = 0.25 + k * s + (k == 8 ? 0.13 : 0), eins = k % 3 == 0;
    for (var m = 0; m < (eins ? 7 : 3); m++) {
      final f = (eins ? 420 : 900) + 700 * z.naechste(), ab = t + 0.05 * z.naechste();
      var ph = 0.0;
      for (var i = 0; i < _n(0.06); i++) {
        final u = i / _n(0.06);
        ph += f * (1 + 0.5 * u) / musikRate;
        p[_n(ab) + i] += (eins ? 0.12 : 0.07) * math.sin(zweiPi * ph) * math.sin(math.pi * u) * (1 - u);
      }
    }
    _stoss(p, z, t, eins ? 0.3 : 0.12, eins ? 0.03 : 0.014, Filter.band(eins ? 900 : 2100, q: 0.6));
  }
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.5);
}

/// Um die Ecke läutet eine Bahn, die es nicht gibt: ein Fahrer mit einer Glocke in der Hand.
Bus _handglocke(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (t, a) in const [(0.03, 0.4), (0.17, 0.12)]) {
    _moden(p, z, t, a, const [(1568, 1, 1.9), (3180, 0.6, 1.1), (4790, 0.4, 0.7), (6900, 0.2, 0.4), (786, 0.25, 1.5), (1574, 0.6, 1.8)]);
    _stoss(p, z, t, 0.5 * a, 0.0014, Filter.band(4200, q: 0.7));
  }
  return _raum(p, raum: _gasse(5613), hall: 0.34, nach: 1.2);
}

/// Der größte Stempel, sehr langsam: Kissen, Luft, Papier, Tisch.
Bus _abgeholt(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _stoss(p, z, 0.05, 0.3, 0.012, Filter.band(700, q: 0.7));
  _wusch(p, z, 0.12, 0.16, 0.12, Filter.band(1500, q: 0.8), ein: 0.2);
  _moden(p, z, 1.0, 0.8, const [(88, 1, 0.12), (176, 0.6, 0.08), (430, 0.3, 0.04)]);
  _stoss(p, z, 1.0, 0.55, 0.012, Filter.band(520, q: 0.6));
  _knarzt(p, z, 1.08, 0.4, 14, 1.2, f: 260);
  _wusch(p, z, 1.62, 0.14, 0.2, Filter.band(2300, q: 0.8), ein: 0.1);
  return _raum(p, raum: _stube(5614), hall: 0.2, nach: 0.5);
}
