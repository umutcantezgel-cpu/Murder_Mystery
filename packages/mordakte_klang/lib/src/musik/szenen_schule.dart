part of 'szenen.dart';

// Klasse sieben b schweigt: ein Gong aus vier Tönen, ein Mädchen, das im falschen
// Moment lacht, und eine Kuppel, die achtunddreißig Jahre lang zu war.

/// Die Eingangshalle: Schachbrettfliesen, und jede gibt etwas zurück.
Raum _schulhalle(int samen) => Raum.neu(2.6, vor: 0.026, dumpf: 0.55, samen: samen);

/// Ein Klassenzimmer mit achtundzwanzig Jacken darin.
Raum _klassenzimmer(int samen) => Raum.neu(0.7, vor: 0.01, dumpf: 0.6, samen: samen);

/// Unter dem Blech der Kuppel.
Raum _kuppel(int samen) => Raum.neu(1.6, vor: 0.014, dumpf: 0.35, samen: samen);

/// Ein Turnschuh auf blankem Boden.
void _quietschsohle(Float64List p, KlangZufall z, double t, double a, {double f = 1700}) {
  final lang = 0.06 + 0.07 * z.naechste(), s = Schwinger(z.naechste()), form = Filter.band(1.9 * f, q: 1.6);
  for (var i = 0; i < _n(lang) && _n(t) + i < p.length; i++) {
    final u = i / _n(lang), x = s.saege(f * (1 + 0.26 * u + 0.03 * math.sin(zweiPi * 70 * u * lang))) + 0.15 * z.rauschen();
    p[_n(t) + i] += a * (0.25 * x + form.schritt(x)) * math.pow(math.sin(math.pi * u), 0.6);
  }
}

/// Stoff, der sich bewegt: Ärmel, Decken, Rücken.
void _stoffreibt(Float64List p, KlangZufall z, double t, double lang, double a, {double f = 1200}) => _wusch(p, z, t, lang, a, Filter.band(f, q: 0.5), ein: 0.4);

/// Einzelne kleine Knicke, wie sie nur Papier macht.
void _knistert(Float64List p, KlangZufall z, double ab, double lang, double dichte, double a, {double hoch = 2600}) {
  for (var t = 0.0; t < lang; t += (0.3 + 1.4 * z.naechste()) / dichte) {
    _stoss(p, z, ab + t, a * math.pow(math.sin(math.pi * (t + 0.01) / (lang + 0.02)), 0.6) * z.naechste(), 0.0018, Filter.hoch(hoch + 2200 * z.naechste()));
  }
}

/// Der Pausengong: G, C, A, D. Drei Minuten zu spät und einen Ton zu früh zu Ende.
Bus _schulgong(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (final (k, m) in const [67, 72, 69, 74].indexed) {
    final f = frequenz(m), t = 0.05 + 0.72 * k;
    _moden(p, z, t, 0.3, [(f, 1, 2.6), (2.0 * f, 0.4, 1.6), (3.01 * f, 0.26, 1.0), (4.2 * f, 0.14, 0.5), (0.5 * f, 0.2, 1.8)]);
    _stoss(p, z, t, 0.14, 0.004, Filter.band(1500, q: 0.7));
  }
  // Er kommt aus einem Lautsprecher, der älter ist als die Direktorin.
  final eng = Filter.hoch(240), hell = Filter.tief(4600);
  for (var i = 0; i < p.length; i++) {
    p[i] = math.atan(1.5 * hell.schritt(eng.schritt(p[i])));
  }
  return _raum(p, raum: _schulhalle(3901), hall: 0.55, nach: 1.8);
}

/// Carla hält sich den Mund zu. Es hilft nicht.
Bus _kichert(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (ab, zahl) in const [(0.05, 5), (1.02, 4)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + 0.125 * k, s = Schwinger(z.naechste()), nase = Filter.band(620 + 60 * z.naechste(), q: 3), hell = Filter.band(2300, q: 2), f = 470 * (1.12 - 0.03 * k);
      for (var i = 0; i < _n(0.1); i++) {
        final u = i / _n(0.1), x = s.saege(f * (1.05 - 0.2 * u)) + 0.7 * z.rauschen();
        p[_n(t) + i] += 0.34 * math.exp(-0.16 * k) * math.pow(math.sin(math.pi * u), 0.7) * (nase.schritt(x) + 0.16 * hell.schritt(x));
      }
    }
  }
  return _raum(p, raum: _klassenzimmer(3902), hall: 0.22, nach: 0.5);
}

/// Dann platzt es aus ihr heraus: ein Lachen wie ein umgekippter Eimer Murmeln.
Bus _eimermurmeln(KlangZufall z) {
  final b = Bus(_n(5.2), ring: false), p = Float64List(_n(5.0));
  b.mische(gelaechter(z, 430, 11), _n(0.02), g: 0.42, lage: 0.1);
  b.mische(gelaechter(z, 455, 8), _n(2.35), g: 0.26, lage: 0.1);
  // Die Murmeln denkt man sich dazu. Man denkt sie ziemlich laut.
  for (var k = 0; k < 60; k++) {
    final t = 0.35 + 2.9 * math.pow(z.naechste(), 1.5), f = 2300 + 2600 * z.naechste();
    var d = 0.11 + 0.08 * z.naechste(), a = 0.05 * (0.4 + 0.6 * z.naechste()), s = t;
    for (var h = 0; h < 5 && s < 4.7; h++) {
      _moden(p, z, s, a, [(f, 1, 0.03), (1.9 * f, 0.5, 0.018), (330, 0.4, 0.03)]);
      s += d;
      d *= 0.72;
      a *= 0.62;
    }
  }
  b.mische(Probe.mono(p), 0, g: 0.8, lage: -0.15);
  b.addiere(_klassenzimmer(3903).hall(b), 0.26);
  return b..blende(ein: 0.001, aus: 0.5);
}

/// Hinter der Glastür lacht jemand, dass die Scheibe beschlägt.
Bus _glaslacht(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false)
    ..mische(gelaechter(z, 440, 9), _n(0.02), g: 0.5)
    ..mische(gelaechter(z, 460, 4), _n(1.9), g: 0.24);
  b.filtere([() => Filter.tief(900), () => Filter.band(700, q: 0.6)]);
  b.addiere(_schulhalle(3904).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Die Schwingtür zum Hof. Sie überlegt es sich noch dreimal.
Bus _schwingtuer(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _angel(p, z, 0.03, 0.42, 0.13, 420, 610);
  _wusch(p, z, 0.05, 0.6, 0.3, Filter.band(520, q: 0.6), ein: 0.4);
  for (final (t, a) in const [(0.85, 1.0), (1.72, 0.6), (2.5, 0.34), (3.15, 0.17), (3.65, 0.08)]) {
    _stoss(p, z, t, 0.5 * a, 0.012, Filter.tief(420));
    _moden(p, z, t, 0.4 * a, const [(94, 1, 0.12), (208, 0.6, 0.08), (650, 0.22, 0.05)]);
    _wusch(p, z, t + 0.03, 0.55, 0.2 * a, Filter.band(610, q: 0.7), ein: 0.35);
    if (a < 0.9) _moden(p, z, t + 0.12, 0.05 * a, const [(1240, 1, 0.09), (2650, 0.5, 0.06)]);
  }
  return _raum(p, raum: _schulhalle(3905), hall: 0.45, nach: 1.4);
}

/// Fünf Kinder gehen sehr unauffällig durch eine Halle. Alle zehn Schuhe sind neu.
Bus _schleichfuenf(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  for (var k = 0; k < 5; k++) {
    final p = Float64List(_n(5.2)), takt = 0.5 + 0.09 * z.naechste(), hoch = 1350 + 260.0 * k;
    for (var t = 0.05 + 0.3 * k; t < 4.7; t += takt * (0.92 + 0.16 * z.naechste())) {
      _moden(p, z, t, 0.13, const [(142, 1, 0.05), (310, 0.4, 0.03)]);
      if (z.naechste() < 0.5) _quietschsohle(p, z, t + 0.05, 0.1, f: hoch * (0.95 + 0.1 * z.naechste()));
    }
    b.mische(Probe.mono(p), 0, g: 0.7, lage: -0.7 + 0.35 * k);
  }
  b.addiere(_schulhalle(3906).hall(b), 0.6);
  return b..blende(ein: 0.005, aus: 1.0);
}

/// Er bindet sich den Schuh. Es ist ein Schuh mit Klettverschluss.
Bus _klettverschluss(KlangZufall z) {
  final p = Float64List(_n(2.2));
  void ratsch(double ab, double lang, double a) {
    final f1 = Filter.band(2700, q: 0.7), f2 = Filter.band(5200, q: 0.8);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen() * (z.naechste() < 0.1 + 0.12 * u ? 4.2 : 0.12);
      p[_n(ab) + i] += a * weich(u / 0.05) * weich((1 - u) / 0.08) * (f1.schritt(x) + 0.7 * f2.schritt(x));
    }
  }

  ratsch(0.04, 0.42, 0.5);
  _stoffreibt(p, z, 0.6, 0.3, 0.14);
  _stoss(p, z, 1.0, 0.35, 0.012, Filter.band(700, q: 0.6));
  _knistert(p, z, 1.0, 0.2, 90, 0.3);
  ratsch(1.42, 0.26, 0.4);
  _stoss(p, z, 1.88, 0.35, 0.012, Filter.band(700, q: 0.6));
  return _raum(p, raum: _schulhalle(3907), hall: 0.3, nach: 0.9);
}

/// Sprosse für Sprosse herunter, falsch herum.
Bus _sprossenab(KlangZufall z) {
  final p = Float64List(_n(4.2));
  for (var k = 0; k < 7; k++) {
    final t = 0.08 + 0.46 * k + 0.05 * z.rauschen();
    _moden(p, z, t, 0.26, [(236 * math.pow(2, -k / 24).toDouble(), 1, 0.09), (520, 0.7, 0.06), (1130, 0.4, 0.035)]);
    _stoss(p, z, t, 0.14, 0.006, Filter.band(900, q: 0.7));
    if (k.isOdd) _knarzt(p, z, t + 0.08, 0.2, 26, 0.16, f: 480);
  }
  _stoss(p, z, 3.42, 0.8, 0.03, Filter.tief(300));
  _moden(p, z, 3.42, 0.4, const [(92, 1, 0.12), (190, 0.6, 0.08)]);
  _quietschsohle(p, z, 3.5, 0.13);
  return _raum(p, raum: Raum.neu(3.0, vor: 0.034, dumpf: 0.5, samen: 3908), hall: 0.5, nach: 1.6);
}

/// Eine halbe Kugel aus Blech, die gerade merkt, dass jemand da ist.
Bus _kuppelknackt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (t, f, a) in const [(0.1, 720.0, 1.0), (0.95, 1090.0, 0.6), (1.5, 610.0, 0.8), (2.6, 860.0, 0.4)]) {
    _stoss(p, z, t, 0.2 * a, 0.002, Filter.band(2400, q: 0.7));
    _moden(p, z, t, 0.22 * a, [(f, 1, 0.5), (2.3 * f, 0.6, 0.34), (4.1 * f, 0.3, 0.16), (0.42 * f, 0.4, 0.6)]);
  }
  _wusch(p, z, 0.2, 2.8, 0.08, Filter.band(430, q: 1.4), ein: 0.5);
  return _raum(p, raum: _kuppel(3909), hall: 0.6, nach: 1.4);
}

/// Das kleinste Rad vom Fahrradständer, und darauf Walter.
Bus _kinderrad(KlangZufall z) {
  final p = Float64List(_n(6.0));
  _moden(p, z, 0.05, 0.3, const [(840, 1, 0.12), (1730, 0.7, 0.09), (3100, 0.4, 0.06)]);
  _knarzt(p, z, 0.4, 0.5, 30, 0.3, f: 900);
  var ph = 0.0, letzter = -1;
  for (var i = 0; i < _n(5.0); i++) {
    final s = i / musikRate, fort = math.exp(-s / 2.1);
    ph += (1.1 + 0.7 * weich(s / 2.5)) / musikRate;
    if ((2 * ph).floor() != letzter) {
      letzter = (2 * ph).floor();
      // Jeder Tritt klappert am Schutzblech, und das Knie stößt an den Lenker.
      _moden(p, z, 0.9 + s, 0.17 * fort, [(980 + 120 * z.naechste(), 1, 0.07), (2240, 0.6, 0.05), (330, 0.5, 0.05)]);
      if (letzter % 2 == 0) _angel(p, z, 0.92 + s, 0.2, 0.12 * fort, 1150, 1500, ruck: 30);
    }
  }
  _wusch(p, z, 0.9, 4.8, 0.045, Filter.band(1500, q: 0.5), ein: 0.15);
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.6);
}

/// Den ganzen Berg runter, ohne Bremse. Er hat geklingelt.
Bus _kinderklingel(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), l = Float64List(_n(5.4));
  for (var t = 0.1; t < 4.2; t += 0.062 + 0.02 * z.naechste()) {
    final nah = math.exp(-math.pow((t - 2.3) / 1.15, 2)), hoch = 1 + 0.045 * (2.3 - t) / 2.3, a = 0.34 * (0.15 + 0.85 * nah);
    if ((t % 1.05) < 0.72) _moden(l, z, t, a, [(2320 * hoch, 1, 0.2), (2385 * hoch, 0.6, 0.18), (5600 * hoch, 0.3, 0.08)]);
  }
  for (var i = 0; i < l.length; i++) {
    final s = i / musikRate;
    if (s > 5.2) l[i] *= weich((5.4 - s) / 0.2);
  }
  final q = Float64List(l.length), f = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(4.6); i++) {
    final s = i / musikRate;
    q[i] = 0.13 * f.schritt(z.rauschen()) * math.exp(-math.pow((s - 2.4) / 0.9, 2));
  }
  // Die Bremse ist eine Hecke.
  _wusch(q, z, 4.1, 0.9, 0.34, Filter.band(2300, q: 0.4), ein: 0.12);
  _stoss(q, z, 4.12, 0.5, 0.03, Filter.tief(360));
  for (var i = 0; i < l.length; i++) {
    final lage = -0.8 + 1.5 * weich(i / musikRate / 4.4), x = l[i] + q[i];
    b.l[i] += x * math.sqrt(0.5 - 0.48 * lage);
    b.r[i] += x * math.sqrt(0.5 + 0.48 * lage);
  }
  b.addiere(_draussen().hall(b), 0.2);
  return b..blende(ein: 0.01, aus: 0.5);
}

/// Ein Kochlöffel klopft an vier Türen. Jede ist eine andere Tonart.
Bus _vierloeffel(KlangZufall z) {
  final p = Float64List(_n(6.0));
  for (final (k, f) in const [182.0, 236.0, 158.0, 208.0].indexed) {
    for (final (d, a) in const [(0.0, 0.8), (0.17, 1.0), (0.34, 0.9)]) {
      final t = 0.06 + 1.35 * k + d;
      _stoss(p, z, t, 0.4 * a, 0.003, Filter.band(1500, q: 0.8));
      _moden(p, z, t, 0.4 * a, [(f, 1, 0.09), (2.4 * f, 0.7, 0.06), (5.6 * f, 0.4, 0.03)]);
    }
    _quietschsohle(p, z, 0.06 + 1.35 * k + 0.85, 0.05, f: 1250);
  }
  return _raum(p, raum: _schulhalle(3910), hall: 0.5, nach: 1.4);
}

/// Eine Reißzwecke geht in Kork. Es braucht nur einen Daumen.
Bus _reisszwecke(KlangZufall z) {
  final p = Float64List(_n(1.3));
  _knistert(p, z, 0.02, 0.3, 70, 0.3);
  _knarzt(p, z, 0.42, 0.16, 90, 0.5, f: 1300);
  _stoss(p, z, 0.6, 0.7, 0.005, Filter.band(620, q: 0.8));
  _moden(p, z, 0.6, 0.3, const [(190, 1, 0.06), (430, 0.6, 0.04), (3700, 0.12, 0.03)]);
  return _raum(p, raum: _schulhalle(3911), hall: 0.3, nach: 0.8);
}

/// Jemand in Weinrot räuspert sich.
Bus _raeuspern(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (ab, lang, f) in const [(0.04, 0.26, 205.0), (0.42, 0.42, 188.0)]) {
    final s = Schwinger(), a1 = Filter.band(560, q: 3), a2 = Filter.band(1500, q: 3), rau = Wanderer(z, 55);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = s.saege(f * (1.05 - 0.14 * u) * (1 + 0.05 * rau.schritt())) * 0.6 + 0.9 * z.rauschen() * (0.6 + 0.4 * rau.schritt());
      p[_n(ab) + i] += 0.5 * weich(u / 0.1) * weich((1 - u) / 0.3) * (a1.schritt(x) + 0.5 * a2.schritt(x));
    }
  }
  return _raum(p, raum: _schulhalle(3912), hall: 0.45, nach: 1.2);
}

/// Es ist so still, dass man Gisela wachsen hört.
Bus _giselawaechst(KlangZufall z) {
  final p = Float64List(_n(3.2));
  for (var k = 0; k < 3; k++) {
    _moden(p, z, 0.1 + k.toDouble(), 0.05, const [(1850, 1, 0.022), (4100, 0.35, 0.01)]);
  }
  final s = Schwinger(), f = Filter.band(2100, q: 5);
  for (var i = 0; i < _n(1.0); i++) {
    final u = i / _n(1.0);
    p[_n(1.35) + i] += 0.05 * f.schritt(s.saege(150 + 170 * u * u) * (0.4 + 0.6 * z.naechste())) * math.pow(math.sin(math.pi * u), 1.4);
  }
  _stoss(p, z, 2.42, 0.18, 0.002, Filter.band(1300, q: 1));
  _moden(p, z, 2.42, 0.06, const [(880, 1, 0.05), (2050, 0.5, 0.03)]);
  return _raum(p, raum: _klassenzimmer(3913), hall: 0.2, nach: 0.5);
}

/// Ein sehr dickes Heft geht zu.
Bus _heftzu(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _wusch(p, z, 0.02, 0.2, 0.2, Filter.band(1900, q: 0.5), ein: 0.8);
  _stoss(p, z, 0.21, 0.9, 0.011, Filter.band(420, q: 0.6));
  _stoss(p, z, 0.215, 0.5, 0.004, Filter.band(1700, q: 0.6));
  _moden(p, z, 0.21, 0.24, const [(130, 1, 0.07), (260, 0.6, 0.05)]);
  _wusch(p, z, 0.24, 0.16, 0.1, Filter.band(1100, q: 0.6), ein: 0.1);
  return _raum(p, raum: _klassenzimmer(3914), hall: 0.24, nach: 0.5);
}

/// Drei Stufen bis zum Pult. Zum ersten Mal zählt niemand mit.
Bus _dreistufen(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (final (k, t) in const [0.1, 1.15, 2.2].indexed) {
    _moden(p, z, t, 0.42, [(112 + 9.0 * k, 1, 0.12), (228, 0.7, 0.08), (610, 0.3, 0.04)]);
    _stoss(p, z, t, 0.3, 0.008, Filter.tief(700));
    _knarzt(p, z, t + 0.12, 0.34, 22, 0.2, f: 380 + 50.0 * k);
    _moden(p, z, t + 0.5, 0.16, const [(120, 1, 0.09), (240, 0.6, 0.06)]);
  }
  // Oben ist das Pult. Die Hand findet es.
  _stoss(p, z, 3.5, 0.24, 0.01, Filter.band(500, q: 0.7));
  _moden(p, z, 3.5, 0.14, const [(210, 1, 0.07), (480, 0.5, 0.04)]);
  return _raum(p, raum: _klassenzimmer(3915), hall: 0.34, nach: 0.8);
}

/// Er holt Luft wie jemand, der vom Beckenrand springt.
Bus _tiefluft(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _wusch(p, z, 0.04, 0.95, 0.4, Filter.band(1300, q: 0.8), ein: 0.75);
  _wusch(p, z, 0.04, 0.95, 0.24, Filter.band(520, q: 1.0), ein: 0.75);
  _stoffreibt(p, z, 0.5, 0.5, 0.1);
  return _raum(p, raum: _klassenzimmer(3916), hall: 0.2, nach: 0.5);
}

/// Achtundzwanzig Hände gehen hoch. Das kann er nicht sehen, aber hören.
Bus _haendehoch(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  for (var k = 0; k < 28; k++) {
    final p = Float64List(_n(1.2)), t = k == 0 ? 0.05 : 0.2 + 1.5 * math.pow(z.naechste(), 1.4);
    _stoffreibt(p, z, 0.02, 0.32 + 0.2 * z.naechste(), 0.15, f: 1000 + 900 * z.naechste());
    if (k % 6 == 3) _knarzt(p, z, 0.2, 0.3, 24, 0.25, f: 420);
    if (k % 9 == 4) _stoss(p, z, 0.4, 0.2, 0.008, Filter.band(600, q: 0.7));
    b.mische(Probe.mono(p), _n(t), g: 0.4 + 0.4 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  b.addiere(_klassenzimmer(3917).hall(b), 0.35);
  return b..blende(ein: 0.005, aus: 0.7);
}

/// Zwei Hälften, die achtunddreißig Jahre lang nicht nebeneinanderlagen.
Bus _haelftenknistern(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _knistert(p, z, 0.05, 1.0, 60, 0.34);
  _knistert(p, z, 1.3, 1.1, 34, 0.26, hoch: 2000);
  _wusch(p, z, 1.3, 1.0, 0.04, Filter.band(2400, q: 0.7), ein: 0.6);
  // Kante an Kante.
  _stoss(p, z, 2.5, 0.35, 0.003, Filter.band(2100, q: 0.8));
  _knistert(p, z, 2.7, 0.5, 26, 0.14);
  return _raum(p, raum: _klassenzimmer(3918), hall: 0.26, nach: 0.7);
}

/// Achtundzwanzig Köpfe legen sich auf Arme, wie in der ersten Klasse beim Vorlesen.
Bus _koepfearme(KlangZufall z) {
  final b = Bus(_n(4.2), ring: false);
  for (var k = 0; k < 28; k++) {
    final p = Float64List(_n(1.3)), t = k == 0 ? 0.04 : 0.7 + 1.7 * math.pow(z.naechste(), 1.2);
    _stoffreibt(p, z, 0.02, 0.45, 0.09, f: 800 + 600 * z.naechste());
    _stoss(p, z, 0.42, 0.3, 0.02, Filter.tief(380));
    _moden(p, z, 0.42, 0.1, [(150 + 50 * z.naechste(), 1, 0.06), (330, 0.4, 0.04)]);
    if (k % 7 == 2) _knarzt(p, z, 0.5, 0.35, 20, 0.22, f: 360);
    b.mische(Probe.mono(p), _n(t), g: 0.35 + 0.4 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  b.addiere(_klassenzimmer(3919).hall(b), 0.35);
  return b..blende(ein: 0.005, aus: 0.8);
}

/// Zwei Stockwerke weiter oben läuft im Aquarium die Pumpe.
Bus _aquariumfern(KlangZufall z) {
  final p = Float64List(_n(5.0));
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.02 * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s));
  }
  for (var t = 0.1; t < 4.8; t += 0.05 + 0.16 * z.naechste()) {
    _blase(p, z, t, 0.05 + 0.07 * z.naechste(), 330 + 520 * z.naechste(), lang: 0.05);
  }
  final decke = Filter.tief(700), decke2 = Filter.tief(900);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = decke2.schritt(decke.schritt(p[i])) * weich(s / 0.9) * weich((5.0 - s) / 1.2);
  }
  return _raum(p, raum: _schulhalle(3920), hall: 0.35, nach: 0.8);
}

/// Ein Blatt geht von Tisch zu Tisch, von links nach rechts.
Bus _blattwandert(KlangZufall z) {
  final b = Bus(_n(4.0), ring: false);
  for (var k = 0; k < 5; k++) {
    final p = Float64List(_n(0.7));
    _wusch(p, z, 0.02, 0.24, 0.1, Filter.band(2300 + 400 * z.naechste(), q: 0.6), ein: 0.5);
    _knistert(p, z, 0.04, 0.4, 44, 0.5);
    if (k.isOdd) _stoffreibt(p, z, 0.2, 0.3, 0.12);
    b.mische(Probe.mono(p), _n(0.04 + 0.68 * k + 0.08 * z.naechste()), g: 0.8, lage: -0.8 + 0.4 * k);
  }
  b.addiere(_klassenzimmer(3921).hall(b), 0.28);
  return b..blende(ein: 0.005, aus: 0.5);
}

/// Alle drehen sich um. Das sind siebenundzwanzig Stühle und einer, der stehen bleibt.
Bus _klassedreht(KlangZufall z) {
  final b = Bus(_n(2.8), ring: false);
  for (var k = 0; k < 27; k++) {
    final p = Float64List(_n(0.9)), t = 0.04 + 0.7 * math.pow(z.naechste(), 1.3);
    _stoffreibt(p, z, 0.02, 0.34, 0.1, f: 900 + 800 * z.naechste());
    if (k % 3 == 1) _knarzt(p, z, 0.06, 0.4, 26, 0.3, f: 300 + 260 * z.naechste());
    if (k % 5 == 2) _moden(p, z, 0.22, 0.16, [(280 + 40 * z.naechste(), 1, 0.05), (720, 0.5, 0.03)]);
    b.mische(Probe.mono(p), _n(t), g: 0.35 + 0.35 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  b.addiere(_klassenzimmer(3922).hall(b), 0.35);
  return b..blende(ein: 0.005, aus: 0.7);
}

/// Eine Kündigung in sehr großen Buchstaben, einmal längs und einmal quer.
Bus _zerreisst(KlangZufall z) {
  final p = Float64List(_n(3.0));
  void riss(double ab, double lang, double a) {
    final f1 = Filter.band(2400, q: 0.5), f2 = Filter.band(4800, q: 0.7);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen() * (z.naechste() < 0.22 ? 1.9 : 0.55);
      p[_n(ab) + i] += a * weich(u / 0.1) * weich((1 - u) / 0.05) * (0.6 + 0.6 * u) * (f1.schritt(x) + 0.6 * f2.schritt(x));
    }
    _stoss(p, z, ab + lang, 0.5 * a, 0.003, Filter.band(1900, q: 0.7));
  }

  riss(0.05, 0.95, 0.5);
  _knistert(p, z, 1.1, 0.35, 60, 0.3);
  riss(1.55, 0.6, 0.6);
  _knistert(p, z, 2.25, 0.5, 34, 0.24);
  return _raum(p, raum: _klassenzimmer(3923), hall: 0.3, nach: 0.7);
}

/// Ein Stück Kuchen in drei Bissen.
Bus _dreibissen(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (var k = 0; k < 3; k++) {
    final t = 0.05 + 0.92 * k;
    for (var j = 0; j < 9; j++) {
      _stoss(p, z, t + 0.1 * z.naechste(), 0.24 * z.naechste(), 0.004, Filter.band(1100 + 1500 * z.naechste(), q: 0.9));
    }
    for (var j = 0; j < 3; j++) {
      _wusch(p, z, t + 0.24 + 0.19 * j, 0.12, 0.17, Filter.band(620, q: 1.1), ein: 0.4);
    }
  }
  return _raum(p, raum: _klassenzimmer(3924), hall: 0.12, nach: 0.3);
}

/// Es hat noch keine Minute gehangen, da klebten achtundzwanzig Zettel darum herum.
Bus _zettelregen(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false);
  for (var k = 0; k < 28; k++) {
    final p = Float64List(_n(0.6)), t = 0.05 + 3.9 * math.pow(k / 28, 0.62) + 0.05 * z.naechste();
    _knistert(p, z, 0.01, 0.12, 60, 0.3);
    _stoss(p, z, 0.14, 0.6, 0.005, Filter.band(560 + 200 * z.naechste(), q: 0.8));
    _moden(p, z, 0.14, 0.24, [(170 + 60 * z.naechste(), 1, 0.05), (400, 0.5, 0.03)]);
    b.mische(Probe.mono(p), _n(t), g: 0.45 + 0.35 * z.naechste(), lage: 0.7 * z.rauschen());
  }
  b.addiere(_schulhalle(3925).hall(b), 0.4);
  return b..blende(ein: 0.005, aus: 1.0);
}

/// Das Rohr wird eingestellt, bis jemand „halt“ sagt.
Bus _rohrdreht(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (final (ab, lang, dichte) in const [(0.05, 1.3, 42.0), (1.55, 0.7, 26.0), (2.45, 0.35, 16.0)]) {
    for (var t = 0.0; t < lang; t += 1 / dichte) {
      _stoss(p, z, ab + t, 0.2, 0.0012, Filter.band(2600, q: 1));
      _moden(p, z, ab + t, 0.1, const [(1450, 1, 0.02), (3100, 0.5, 0.012)]);
    }
    _wusch(p, z, ab, lang, 0.06, Filter.band(700, q: 1.2), ein: 0.2);
  }
  _moden(p, z, 3.0, 0.16, const [(640, 1, 0.1), (1480, 0.6, 0.07)]);
  return _raum(p, raum: _kuppel(3926), hall: 0.35, nach: 0.9);
}

/// Herr Prange singt, leise und sehr falsch. Er zielt auf jeden Ton, und er trifft
/// jedes Mal den Nachbarn.
Bus _prangesingt(KlangZufall z) {
  const weise = [(43.35, 1.0, 'm'), (47.55, 1.0, 'a'), (45.6, 1.0, 'm'), (49.3, 1.4, 'o'), (47.4, 0.6, 'm'), (46.4, 0.6, 'm'), (44.7, 0.6, 'a'), (43.5, 0.6, 'm'), (39.6, 2.2, 'm')];
  final lang = weise.fold(0.0, (s, n) => s + n.$2) * 0.62, p = Float64List(_n(lang + 0.6));
  // [_stimme] kennt nur ganze Halbtöne. Er nicht.
  final grund = _stimme(z, [for (final (m, d, v) in weise) (m.round(), d, v)], 0.62, tuer: 1300);
  var x = 0.0, t = 0.0, k = 0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    while (k < weise.length - 1 && s > t + weise[k].$2 * 0.62) {
      t += weise[k].$2 * 0.62;
      k++;
    }
    final daneben = weise[k].$1 - weise[k].$1.round() + 0.22 * math.sin(zweiPi * 0.7 * s);
    x += math.pow(2, daneben / 12);
    final j = x.floor();
    if (j + 1 >= grund.length) break;
    p[i] = grund[j] + (grund[j + 1] - grund[j]) * (x - j);
  }
  return _raum(p, raum: _kuppel(3927), hall: 0.5, nach: 1.2);
}

/// Der Kopierer zieht ein Blatt ein, obwohl keiner etwas von ihm will.
Bus _kopierzug(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.03 * weich(s / 0.3) * weich((4.4 - s) / 0.5) * (math.sin(zweiPi * 100 * s) + 0.6 * math.sin(zweiPi * 200 * s) + 0.3 * math.sin(zweiPi * 300 * s));
  }
  _moden(p, z, 0.25, 0.3, const [(240, 1, 0.07), (910, 0.5, 0.05)]);
  _wusch(p, z, 0.5, 1.2, 0.3, Filter.band(1300, q: 1.6), ein: 0.3);
  _wusch(p, z, 1.8, 0.8, 0.26, Filter.band(1900, q: 1.8), ein: 0.2);
  for (var k = 0; k < 16; k++) {
    _moden(p, z, 2.7 + 0.042 * k, 0.12, const [(1500, 1, 0.012), (3200, 0.5, 0.007)]);
  }
  _wusch(p, z, 3.3, 0.35, 0.34, Filter.band(3000, q: 0.6), ein: 0.5);
  _stoss(p, z, 3.62, 0.3, 0.005, Filter.band(1200, q: 0.7));
  return _raum(p, raum: _stube(3928), hall: 0.18, nach: 0.4);
}

/// Ein Lineal, das über die Tischkante hinaussieht. Jeder weiß, was jetzt kommt.
Bus _linealtwang(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.03, 0.5, 0.003, Filter.band(900, q: 0.7));
  final f1 = Filter.band(420, q: 1.2), f2 = Filter.band(1300, q: 1);
  var ph = 0.0;
  for (var i = 0; i < _n(1.1); i++) {
    final s = i / musikRate, hz = 62 + 78 * weich(s / 0.9);
    ph += hz / musikRate;
    final schlag = math.exp(-(ph % 1) * 9);
    p[_n(0.04) + i] += 0.6 * math.exp(-s / 0.4) * (0.6 * math.sin(zweiPi * ph) + f1.schritt(schlag) + 0.7 * f2.schritt(schlag * z.rauschen() + 0.4 * schlag));
  }
  return _raum(p, raum: _klassenzimmer(3929), hall: 0.2, nach: 0.4);
}

/// Tischtennis gegen sich selbst. Sie liegt knapp hinten.
Bus _pingpong(KlangZufall z) {
  final p = Float64List(_n(5.4));
  void ball(double t, double a, bool schlaeger) {
    _stoss(p, z, t, 0.3 * a, 0.0012, Filter.hoch(2500));
    _moden(p, z, t, 0.4 * a, schlaeger ? const [(1080, 1, 0.024), (2300, 0.5, 0.014), (430, 0.4, 0.02)] : const [(1720, 1, 0.03), (3500, 0.4, 0.014)]);
  }

  for (var k = 0; k < 5; k++) {
    final t = 0.05 + 0.9 * k;
    ball(t, 1, true);
    ball(t + 0.24, 0.8, false);
    ball(t + 0.6, 0.6, false);
    for (var s = 0; s < 4; s++) {
      _moden(p, z, t + 0.12 + 0.17 * s, 0.12, const [(158, 1, 0.05), (820, 0.2, 0.02)]);
    }
  }
  _wusch(p, z, 4.5, 0.4, 0.2, Filter.band(800, q: 0.6), ein: 0.5);
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.4);
}

/// Der Ball springt ihr vom Schläger, rollt über den Hof und bleibt an der Tonne
/// liegen. Es war ein sehr genauer Ball.
Bus _ballrollt(KlangZufall z) {
  final p = Float64List(_n(5.2));
  var t = 0.05, d = 0.46, a = 1.0;
  while (d > 0.028) {
    _stoss(p, z, t, 0.25 * a, 0.0012, Filter.hoch(2500));
    _moden(p, z, t, 0.4 * a, const [(1720, 1, 0.03), (3500, 0.4, 0.014), (240, 0.3, 0.02)]);
    t += d;
    d *= 0.78;
    a *= 0.85;
  }
  final roll = Filter.band(1750, q: 2.2);
  for (var i = 0; i < _n(2.4); i++) {
    final s = i / musikRate;
    if (_n(t) + i >= p.length) break;
    p[_n(t) + i] += 0.16 * roll.schritt(z.rauschen()) * (0.7 + 0.3 * math.sin(zweiPi * (11 - 3 * s) * s)) * weich((2.4 - s) / 1.4);
  }
  // Die Tonne ist aus Blech.
  _moden(p, z, t + 2.1, 0.12, const [(310, 1, 0.3), (720, 0.7, 0.22), (1720, 0.5, 0.05)]);
  return _raum(p, raum: _draussen(), hall: 0.18, nach: 0.5);
}

/// Elfmal hintereinander. Danach gibt man auf.
Bus _elfhickser(KlangZufall z) {
  final p = Float64List(_n(6.6));
  for (var k = 0; k < 11; k++) {
    final t = 0.05 + 0.55 * k + 0.05 * z.naechste(), s = Schwinger(), f0 = 330 + 60 * z.naechste();
    final f1 = Filter.band(640, q: 3), f2 = Filter.band(1750, q: 3.5);
    for (var i = 0; i < _n(0.085); i++) {
      final u = i / _n(0.085), x = s.saege(f0 * (1 + 0.75 * u)) + 0.5 * z.rauschen();
      p[_n(t) + i] += 0.5 * weich(u / 0.3) * weich((1 - u) / 0.06) * (f1.schritt(x) + 0.6 * f2.schritt(x));
    }
    _stoss(p, z, t + 0.086, 0.4, 0.004, Filter.band(700, q: 1.2));
    _stoffreibt(p, z, t + 0.05, 0.14, 0.05);
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Butterbrotpapier. Es raschelt sehr gut.
Bus _brotpapier(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (ab, lang, dichte, a) in const [(0.05, 0.8, 130.0, 0.6), (1.05, 0.5, 90.0, 0.5), (1.75, 1.0, 150.0, 0.55)]) {
    _knistert(p, z, ab, lang, dichte, a, hoch: 2000);
    _wusch(p, z, ab, lang, 0.02, Filter.band(3200, q: 0.5), ein: 0.4);
  }
  return _raum(p, raum: _stube(3930), hall: 0.12, nach: 0.3);
}

/// Die Brotdose: Deckel ab, noch zwei drin und ein Apfel.
Bus _brotdose(KlangZufall z) {
  final p = Float64List(_n(1.8));
  _stoss(p, z, 0.04, 0.6, 0.004, Filter.band(1100, q: 0.8));
  _moden(p, z, 0.04, 0.3, const [(520, 1, 0.05), (1340, 0.7, 0.04), (2700, 0.3, 0.02)]);
  _knarzt(p, z, 0.12, 0.2, 60, 0.4, f: 900);
  for (final (t, f) in const [(0.6, 190.0), (0.78, 230.0), (1.0, 205.0)]) {
    _moden(p, z, t, 0.3, [(f, 1, 0.06), (2.6 * f, 0.6, 0.04)]);
    _stoss(p, z, t, 0.12, 0.006, Filter.band(800, q: 0.6));
  }
  return _raum(p, raum: _stube(3931), hall: 0.14, nach: 0.3);
}

/// Er richtet die Kreide aus, Stück für Stück, mit den Fingerspitzen.
Bus _kreideordnen(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 4; k++) {
    final t = 0.06 + 0.58 * k;
    _wusch(p, z, t, 0.16, 0.14, Filter.band(2400, q: 1), ein: 0.4);
    _moden(p, z, t + 0.17, 0.26, [(1850 + 130.0 * k, 1, 0.035), (3600, 0.5, 0.02), (420, 0.3, 0.03)]);
    _stoss(p, z, t + 0.17, 0.12, 0.0015, Filter.band(2900, q: 0.8));
  }
  return _raum(p, raum: _klassenzimmer(3932), hall: 0.2, nach: 0.4);
}

/// Herr Prange rührt seinen Tee im Takt. Vier Viertel, sehr diszipliniert.
Bus _teetakt(KlangZufall z) {
  final p = Float64List(_n(4.2));
  for (var k = 0; k < 8; k++) {
    final t = 0.05 + 0.44 * k, a = k % 4 == 0 ? 1.0 : 0.6;
    _moden(p, z, t, 0.2 * a, [(2150 + 60 * z.naechste(), 1, 0.16), (3720, 0.6, 0.1), (5900, 0.3, 0.06)]);
    _wusch(p, z, t + 0.02, 0.36, 0.06, Filter.band(900, q: 1.4), ein: 0.4);
  }
  _moden(p, z, 3.65, 0.2, const [(1720, 1, 0.24), (3100, 0.6, 0.14), (5200, 0.3, 0.08)]);
  return _raum(p, raum: _stube(3933), hall: 0.16, nach: 0.4);
}

/// Klick. Auf der anderen Seite springt eine weg.
Bus _kugelklick(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 7; k++) {
    final t = 0.05 + 0.6 * k, a = math.exp(-k / 5);
    _stoss(p, z, t, 0.35 * a, 0.0008, Filter.hoch(3800));
    _moden(p, z, t, 0.36 * a, const [(2380, 1, 0.09), (3870, 0.7, 0.07), (6100, 0.4, 0.05), (890, 0.2, 0.03)]);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.014, dumpf: 0.5, samen: 3934), hall: 0.26, nach: 0.7);
}

/// Der Leimpinsel an einem Stuhlbein, erst ruhig, dann schneller.
Bus _leimpinsel(KlangZufall z) {
  final p = Float64List(_n(3.6));
  var t = 0.05;
  for (var k = 0; k < 11; k++) {
    final lang = k < 4 ? 0.4 : 0.2;
    _wusch(p, z, t, lang, 0.34, Filter.band(620 + 160.0 * (k % 2), q: 1.2), ein: 0.35);
    _wusch(p, z, t, lang, 0.1, Filter.band(2300, q: 0.7), ein: 0.35);
    if (k % 3 == 1) _blase(p, z, t + 0.1, 0.08, 300 + 160 * z.naechste(), lang: 0.04);
    t += lang + (k < 4 ? 0.12 : 0.05);
  }
  return _raum(p, raum: _stube(3935), hall: 0.16, nach: 0.4);
}

/// Er hämmert. Es ist kein Nagel da, aber er hämmert.
Bus _hammerluft(KlangZufall z) {
  final p = Float64List(_n(3.2));
  for (var k = 0; k < 6; k++) {
    final t = 0.05 + 0.45 * k + 0.03 * z.naechste();
    _stoss(p, z, t, 0.7, 0.008, Filter.band(420, q: 0.6));
    _moden(p, z, t, 0.5, [(168 + 10 * z.naechste(), 1, 0.08), (396, 0.7, 0.06), (980, 0.4, 0.035)]);
    // Die Dose mit den Nägeln freut sich mit.
    _moden(p, z, t + 0.02, 0.05, [(3100 + 900 * z.naechste(), 1, 0.05), (5300, 0.6, 0.03)]);
  }
  return _raum(p, raum: _stube(3936), hall: 0.22, nach: 0.5);
}

/// Er legt den Pinsel weg, und zwar in den Leim.
Bus _leimplumps(KlangZufall z) {
  final p = Float64List(_n(1.8));
  _moden(p, z, 0.05, 0.2, const [(1250, 1, 0.06), (2600, 0.5, 0.04)]);
  _stoss(p, z, 0.3, 0.7, 0.03, Filter.tief(420));
  _blase(p, z, 0.32, 0.5, 170, lang: 0.16);
  _wusch(p, z, 0.3, 0.4, 0.26, Filter.band(520, q: 1), ein: 0.15);
  _blase(p, z, 0.95, 0.2, 210, lang: 0.12);
  _blase(p, z, 1.3, 0.12, 260, lang: 0.1);
  return _raum(p, raum: _stube(3937), hall: 0.16, nach: 0.4);
}

/// Sie zieht den Topf sofort vom Herd.
Bus _topfzieht(KlangZufall z) {
  final p = Float64List(_n(2.6));
  final f = Filter.band(740, q: 2.2), g = Filter.band(1900, q: 1.6);
  for (var i = 0; i < _n(0.6); i++) {
    final u = i / _n(0.6), x = z.rauschen() * (0.5 + 0.5 * math.sin(zweiPi * 46 * u * 0.6));
    p[_n(0.04) + i] += 0.5 * math.pow(math.sin(math.pi * u), 0.5) * (f.schritt(x) + 0.5 * g.schritt(x));
  }
  _stoss(p, z, 0.66, 0.8, 0.012, Filter.tief(500));
  _moden(p, z, 0.66, 0.4, const [(146, 1, 0.3), (410, 0.8, 0.34), (870, 0.5, 0.26), (1690, 0.3, 0.16)]);
  for (var k = 0; k < 7; k++) {
    _blase(p, z, 0.8 + 0.2 * k + 0.08 * z.naechste(), 0.14 * math.exp(-k / 4), 150 + 110 * z.naechste(), lang: 0.1);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.014, dumpf: 0.45, samen: 3938), hall: 0.26, nach: 0.7);
}

/// Eine Teedose, in die noch nie ein Cent gekommen ist: Sie wird geschüttelt, und es
/// raschelt nur.
Bus _dosestill(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (var k = 0; k < 4; k++) {
    final t = 0.05 + 0.3 * k;
    _knistert(p, z, t, 0.2, 70, 0.4, hoch: 1700);
    _moden(p, z, t + 0.04, 0.1, const [(610, 1, 0.07), (1470, 0.6, 0.05)]);
  }
  _moden(p, z, 1.45, 0.2, const [(420, 1, 0.07), (980, 0.7, 0.06), (2300, 0.3, 0.04)]);
  return _raum(p, raum: _stube(3939), hall: 0.16, nach: 0.4);
}

/// Sie nimmt die Brille ab und stößt sofort ihren Becher um.
Bus _becherkippt(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _moden(p, z, 0.05, 0.1, const [(2900, 1, 0.04), (4700, 0.5, 0.02)]);
  _stoss(p, z, 0.5, 0.6, 0.008, Filter.band(700, q: 0.8));
  _moden(p, z, 0.5, 0.35, const [(380, 1, 0.07), (930, 0.7, 0.05), (2100, 0.3, 0.03)]);
  _wusch(p, z, 0.55, 0.5, 0.4, Filter.band(900, q: 0.5), ein: 0.1);
  // Er rollt im Halbkreis, und der Saft hat es eilig.
  for (var t = 0.75; t < 1.7; t += 0.09) {
    _moden(p, z, t, 0.13 * (1.8 - t), const [(410, 1, 0.05), (1010, 0.6, 0.03)]);
  }
  for (var k = 0; k < 12; k++) {
    _blase(p, z, 0.9 + 1.7 * z.naechste(), 0.14 * z.naechste(), 700 + 700 * z.naechste(), lang: 0.04);
  }
  return _raum(p, raum: _klassenzimmer(3940), hall: 0.2, nach: 0.4);
}

/// Achtundzwanzig Antworten kommen auf einmal.
Bus _durcheinander(KlangZufall z) {
  final b = Bus(_n(4.8), ring: false);
  for (var k = 0; k < 28; k++) {
    final ab = k == 0 ? 0.02 : 0.1 + 0.8 * z.naechste(), lang = 1.4 + 1.9 * z.naechste();
    b.mische(murmeln(z, lang, 225 + 150 * z.naechste()), _n(ab), g: 0.16 + 0.16 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  for (final (ab, f, lage) in const [(0.6, 430.0, -0.4), (1.7, 390.0, 0.6), (2.6, 460.0, 0.1)]) {
    b.mische(gelaechter(z, f, 4), _n(ab), g: 0.12, lage: lage);
    b.mische(_hurra(z, 1.2 * f, 0.4, mund: 860), _n(ab + 0.4), g: 0.1, lage: -lage);
  }
  b.addiere(_klassenzimmer(3941).hall(b), 0.35);
  return b..blende(ein: 0.005, aus: 1.2);
}

/// Er pfeift ab und läuft eine Runde um die Halle.
Bus _pfeifrunde(KlangZufall z) {
  final p = Float64List(_n(7.0)), luft = Filter.band(2900, q: 0.8);
  var a1 = 0.0, erbse = 0.0;
  for (final (ab, lang) in const [(0.03, 0.22), (0.34, 0.8)]) {
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, u = weich(s / 0.02) * weich((lang - s) / 0.05);
      erbse += (30 + 14 * weich(s / 0.2)) / musikRate;
      final trill = 0.62 + 0.38 * math.sin(zweiPi * erbse);
      a1 += (2850 + 130 * trill) / musikRate;
      p[_n(ab) + i] += 0.3 * u * trill * (math.sin(zweiPi * a1) + 0.3 * math.sin(zweiPi * 1.063 * a1) + 0.2 * luft.schritt(z.rauschen()));
    }
  }
  // Einmal herum. In der Kurve quietscht er.
  for (var k = 0; k < 15; k++) {
    final t = 1.45 + 0.34 * k, nah = 0.35 + 0.65 * math.pow(math.cos(math.pi * k / 14), 2);
    _moden(p, z, t, 0.4 * nah, const [(108, 1, 0.08), (236, 0.5, 0.05)]);
    _stoss(p, z, t, 0.16 * nah, 0.008, Filter.band(700, q: 0.7));
    if (k == 4 || k == 5 || k == 10) _quietschsohle(p, z, t + 0.04, 0.16 * nah, f: 1500);
  }
  return _raum(p, raum: _schulhalle(3942), hall: 0.5, nach: 1.4);
}

/// Beim Schreiben ist die Kreide abgebrochen. Eine Acht hat links ein Stück verloren.
Bus _kreidebricht(KlangZufall z) {
  final p = Float64List(_n(2.2)), rau = Filter.band(2900, q: 1.0), wand = Filter.band(640, q: 1.2);
  var ph = 0.0;
  for (var i = 0; i < _n(0.62); i++) {
    final u = i / _n(0.62);
    ph += (120 + 50 * math.sin(zweiPi * u)) / musikRate;
    final x = z.rauschen() * (0.6 + 0.4 * math.sin(zweiPi * ph));
    p[_n(0.05) + i] += 0.8 * weich(u / 0.08) * (0.42 * rau.schritt(x) + 0.35 * wand.schritt(x));
  }
  _stoss(p, z, 0.67, 1.0, 0.0018, Filter.band(2300, q: 0.7));
  _moden(p, z, 0.67, 0.4, const [(1950, 1, 0.03), (3900, 0.6, 0.02)]);
  for (final (t, a) in const [(1.08, 1.0), (1.22, 0.55), (1.31, 0.3), (1.37, 0.16)]) {
    _moden(p, z, t, 0.3 * a, const [(2300, 1, 0.025), (980, 0.5, 0.03), (4300, 0.4, 0.014)]);
  }
  return _raum(p, raum: _klassenzimmer(3943), hall: 0.24, nach: 0.5);
}

/// Hinter der Linse steckt ein gerolltes Blatt.
Bus _rohrblatt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _angel(p, z, 0.04, 0.4, 0.08, 900, 1300, ruck: 40);
  _moden(p, z, 0.46, 0.2, const [(760, 1, 0.24), (1740, 0.6, 0.16), (3300, 0.3, 0.08)]);
  // Aus dem Rohr heraus, dann aufgerollt.
  final hohl = Filter.band(520, q: 3);
  for (var i = 0; i < _n(0.8); i++) {
    final u = i / _n(0.8);
    p[_n(0.8) + i] += 0.5 * hohl.schritt(z.rauschen()) * math.pow(math.sin(math.pi * u), 0.7);
  }
  _knistert(p, z, 0.85, 0.7, 50, 0.3);
  _knistert(p, z, 1.9, 1.1, 40, 0.4, hoch: 2000);
  _wusch(p, z, 1.9, 1.0, 0.14, Filter.band(1900, q: 0.6), ein: 0.4);
  return _raum(p, raum: _kuppel(3944), hall: 0.35, nach: 0.9);
}

/// Die Kurbel. Erst ächzt es.
Bus _kuppelaechzt(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _moden(p, z, 0.05, 0.3, const [(210, 1, 0.16), (540, 0.6, 0.12), (1300, 0.3, 0.07)]);
  _angel(p, z, 0.2, 1.3, 0.34, 130, 190, ruck: 12);
  _knarzt(p, z, 0.3, 1.2, 18, 0.5, f: 260);
  _angel(p, z, 1.9, 1.9, 0.4, 150, 320, ruck: 16);
  _knarzt(p, z, 2.0, 1.8, 28, 0.4, f: 340);
  _wusch(p, z, 1.9, 2.2, 0.3, Filter.band(190, q: 0.8), ein: 0.6);
  _stoss(p, z, 4.0, 0.9, 0.03, Filter.tief(300));
  _moden(p, z, 4.0, 0.5, const [(74, 1, 0.5), (131, 0.7, 0.4), (290, 0.5, 0.3), (640, 0.3, 0.2)]);
  return _raum(p, raum: _kuppel(3945), hall: 0.55, nach: 1.4);
}

/// Ein Blatt fällt herunter. Und dann geht der Himmel auf, einen Spalt breit, von
/// unten nach oben, wie ein Vorhang.
Bus _kuppelauf(KlangZufall z) {
  final b = Bus(_n(9.6), ring: false), p = Float64List(_n(9.4));
  _wusch(p, z, 0.05, 0.9, 0.1, Filter.band(2600, q: 0.7), ein: 0.5);
  _knistert(p, z, 0.9, 0.2, 40, 0.24);
  // Zahn um Zahn, und jeder klingt ein bisschen weniger nach Rost.
  for (var k = 0; k < 24; k++) {
    final t = 1.4 + 0.23 * k, u = k / 23;
    _moden(p, z, t, 0.26 * (1 - 0.6 * u), [(310 + 130 * u, 1, 0.09), (820 + 200 * u, 0.6, 0.07), (1900, 0.25, 0.04)]);
  }
  final roll = Filter.tief(150), blechern = Filter.band(480, q: 2.5);
  for (var i = 0; i < _n(5.6); i++) {
    final u = i / _n(5.6), x = z.rauschen();
    p[_n(1.4) + i] += weich(u / 0.15) * weich((1 - u) / 0.5) * (0.42 * roll.schritt(x) + 0.16 * blechern.schritt(x));
  }
  b.mische(Probe.mono(p), 0, g: 0.8);
  // Die Nacht kommt herein: erst kühl, dann weit.
  final nacht = Filter.band(900, q: 0.4), hoch = Filter.band(4200, q: 6);
  for (var i = 0; i < _n(6.6); i++) {
    final u = i / _n(6.6), x = z.rauschen(), y = z.rauschen(), h = math.pow(weich(u / 0.75), 1.4) * weich((1 - u) / 0.16);
    b.l[_n(2.6) + i] += 0.05 * h * nacht.schritt(x);
    b.r[_n(2.6) + i] += 0.05 * h * (0.6 * nacht.schritt(y) + 0.1 * hoch.schritt(y));
  }
  // Man hört die Sterne nicht. Man hört, dass sie da sind.
  for (final (k, m) in const [67, 72, 76, 79, 84, 88].indexed) {
    final q = Float64List(_n(4.2));
    _moden(q, z, 0.02, 0.05, [(frequenz(m), 1, 3.0), (2.0 * frequenz(m), 0.3, 1.8), (4.1 * frequenz(m), 0.08, 0.8)]);
    b.mische(Probe.mono(q), _n(4.4 + 0.42 * k), g: 0.7, lage: -0.7 + 0.28 * k);
  }
  b.addiere(_kuppel(3946).hall(b), 0.45);
  return b..blende(ein: 0.005, aus: 1.8);
}

/// Carla lacht so laut, dass es von den Ringen zurückkommt.
Bus _hallenlacht(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false)..mische(gelaechter(z, 440, 8), _n(0.02), g: 0.6);
  b.addiere(Raum.neu(3.4, vor: 0.09, dumpf: 0.4, samen: 3947).hall(b), 1.0);
  final p = Float64List(_n(3.0));
  for (final t in const [1.7, 2.3, 2.75]) {
    _moden(p, z, t, 0.05, const [(1420, 1, 0.2), (2960, 0.7, 0.14)]);
  }
  b.mische(Probe.mono(p), 0, lage: 0.4);
  return b..blende(ein: 0.001, aus: 1.8);
}

/// Alle fünf machen eine Kniebeuge.
Bus _kniebeuge(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  for (var k = 0; k < 5; k++) {
    final p = Float64List(_n(2.0)), t = 0.04 + 0.16 * z.naechste();
    _stoffreibt(p, z, 0.02, 0.5, 0.08, f: 900 + 500 * z.naechste());
    _quietschsohle(p, z, 0.3 + 0.1 * z.naechste(), 0.14, f: 1300 + 220.0 * k);
    _stoss(p, z, 0.5, 0.12, 0.002, Filter.band(1600, q: 1.2));
    _stoffreibt(p, z, 0.95, 0.5, 0.07, f: 900 + 500 * z.naechste());
    _quietschsohle(p, z, 1.3 + 0.12 * z.naechste(), 0.1, f: 1500 + 200.0 * k);
    b.mische(Probe.mono(p), _n(t), g: 0.7, lage: -0.8 + 0.4 * k);
  }
  b.addiere(Raum.neu(3.0, vor: 0.034, dumpf: 0.5, samen: 3948).hall(b), 0.6);
  return b..blende(ein: 0.005, aus: 1.2);
}

/// Ein rundes, schweres Schloss, das seit achtunddreißig Jahren geölt wird.
Bus _schlossrund(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _moden(p, z, 0.05, 0.16, const [(1900, 1, 0.05), (3300, 0.6, 0.03)]);
  _wusch(p, z, 0.1, 0.3, 0.06, Filter.band(1500, q: 1.2), ein: 0.4);
  _stoss(p, z, 0.55, 0.9, 0.004, Filter.band(900, q: 0.8));
  _moden(p, z, 0.55, 0.5, const [(340, 1, 0.12), (890, 0.8, 0.1), (2100, 0.5, 0.08), (3900, 0.25, 0.05)]);
  _moden(p, z, 1.05, 0.2, const [(520, 1, 0.14), (1260, 0.7, 0.1), (2700, 0.4, 0.07)]);
  for (var k = 0; k < 4; k++) {
    _moden(p, z, 1.3 + 0.14 * k, 0.1 * math.pow(0.6, k).toDouble(), const [(610, 1, 0.09), (1480, 0.6, 0.06)]);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.014, dumpf: 0.5, samen: 3949), hall: 0.26, nach: 0.7);
}

/// Unten rutscht ein Fuß von der Leiter.
Bus _fussrutscht(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _quietschsohle(p, z, 0.04, 0.2, f: 900);
  _stoss(p, z, 0.2, 0.9, 0.02, Filter.tief(420));
  _moden(p, z, 0.2, 0.4, const [(118, 1, 0.12), (260, 0.7, 0.09), (590, 0.4, 0.06)]);
  for (final (t, a) in const [(0.45, 0.5), (0.62, 0.3), (0.76, 0.16)]) {
    _moden(p, z, t, 0.3 * a, const [(310, 1, 0.09), (740, 0.7, 0.07), (1650, 0.4, 0.05)]);
  }
  final unten = Filter.tief(1700);
  for (var i = 0; i < p.length; i++) {
    p[i] = unten.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.03, dumpf: 0.55, samen: 3950), hall: 0.4, nach: 0.9);
}

/// Zehn Pokale. Der größte ist für den letzten Platz, und er wackelt am längsten.
Bus _pokalwackelt(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _moden(p, z, 0.04, 0.24, const [(1180, 1, 0.7), (2510, 0.6, 0.45), (4070, 0.3, 0.2)]);
  var t = 0.2, d = 0.21, a = 0.3;
  while (d > 0.03) {
    _moden(p, z, t, a, const [(410, 1, 0.06), (930, 0.6, 0.05), (1180, 0.3, 0.2)]);
    _stoss(p, z, t, 0.3 * a, 0.003, Filter.band(900, q: 0.7));
    t += d;
    d *= 0.84;
    a *= 0.88;
  }
  return _raum(p, raum: _schulhalle(3951), hall: 0.3, nach: 0.9);
}

/// Fußbälle, Handbälle und ein Brotlaib. Der Brotlaib springt am besten.
Bus _brotspringt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  var t = 0.05, d = 0.62, a = 1.0;
  while (d > 0.05) {
    _stoss(p, z, t, 0.8 * a, 0.016, Filter.tief(460));
    _moden(p, z, t, 0.4 * a, [(94 + 30 * (1 - a), 1, 0.09), (188, 0.6, 0.06), (420, 0.3, 0.03)]);
    // Es ist eben doch ein Brot: Die Kruste knuspert mit.
    _knistert(p, z, t, 0.05, 160, 0.4 * a, hoch: 1600);
    t += d;
    d *= 0.8;
    a *= 0.84;
  }
  return _raum(p, raum: Raum.neu(3.0, vor: 0.034, dumpf: 0.5, samen: 3952), hall: 0.45, nach: 1.4);
}

/// Der Globus dreht sich, bis die Schule am Meer liegt.
Bus _globusdreht(KlangZufall z) {
  final p = Float64List(_n(4.4)), rausch = Filter.band(1500, q: 1.1);
  var ph = 0.0, letzter = 0;
  for (var i = 0; i < _n(4.0); i++) {
    final s = i / musikRate, tempo = 3.4 * math.exp(-s / 1.7);
    ph += tempo / musikRate;
    p[_n(0.05) + i] += 0.05 * math.sqrt(tempo) * rausch.schritt(z.rauschen()) * (0.7 + 0.3 * math.sin(zweiPi * ph)) * weich((4.0 - s) / 0.6);
    // Einmal je Umdrehung kratzt der Äquator am Messing.
    if (ph.floor() != letzter) {
      letzter = ph.floor();
      _moden(p, z, 0.05 + s, 0.16, const [(1240, 1, 0.05), (2900, 0.5, 0.03)]);
      _angel(p, z, 0.06 + s, 0.12, 0.08, 900, 1150);
    }
  }
  return _raum(p, raum: _klassenzimmer(3953), hall: 0.2, nach: 0.4);
}

/// Siebenhundertvierzig Kinder in einer Schublade. Jemand blättert sie durch.
Bus _karteischub(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _wusch(p, z, 0.04, 0.7, 0.4, Filter.band(330, q: 0.9), ein: 0.6);
  _knarzt(p, z, 0.06, 0.62, 44, 0.14, f: 700);
  _stoss(p, z, 0.76, 0.8, 0.014, Filter.tief(520));
  _moden(p, z, 0.76, 0.34, const [(172, 1, 0.12), (460, 0.7, 0.09), (1130, 0.4, 0.06)]);
  var t = 1.1;
  for (var k = 0; k < 22; k++) {
    final a = 0.3 + 0.2 * z.naechste();
    _stoss(p, z, t, a, 0.004, Filter.band(1500 + 500 * z.naechste(), q: 0.8));
    _stoss(p, z, t + 0.004, 0.5 * a, 0.0016, Filter.hoch(3000));
    t += k < 16 ? 0.052 + 0.02 * z.naechste() : 0.08 + 0.012 * (k - 16);
  }
  return _raum(p, raum: _stube(3954), hall: 0.18, nach: 0.4);
}
