part of 'szenen.dart';

// „Nur für einen Abend“, die lange Geschichte zu „Letzter Tanz 1764“: was der Erzähler hört, während er erzählt.

Raum _palazzo(int samen) => Raum.neu(2.3, vor: 0.02, dumpf: 0.4, samen: samen);

/// Ein Stab mit Eisen unten und einem Ring am Knauf, auf Marmor.
void _hofstab(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.9 * a, 0.003, Filter.band(1900, q: 0.6));
  _moden(p, z, t, 0.7 * a, const [(118, 1, 0.09), (274, 0.8, 0.07), (655, 0.5, 0.045), (1480, 0.35, 0.03), (2900, 0.2, 0.014)]);
  _moden(p, z, t + 0.012, 0.07 * a, const [(3420, 1, 0.12), (5130, 0.6, 0.08)]);
}

/// Einmal, ganz leise, wie ein Ausrufezeichen, das sich schämt.
Bus _stabscheu(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _hofstab(p, z, 0.06, 0.5);
  _hofstab(p, z, 0.2, 0.09);
  return _raum(p, raum: _palazzo(6201), hall: 0.5, nach: 1.1);
}

/// Der Stab klopft einmal auf den Boden, ganz von selbst. Dann hält ihn wieder jemand fest.
Bus _stabvonselbst(KlangZufall z) {
  final p = Float64List(_n(1.2));
  _hofstab(p, z, 0.05, 1);
  _wusch(p, z, 0.42, 0.18, 0.1, Filter.band(1500, q: 0.7));
  _moden(p, z, 0.52, 0.03, const [(3420, 1, 0.1), (5130, 0.5, 0.06)]);
  return _raum(p, raum: _palazzo(6202), hall: 0.5, nach: 1.2);
}

/// Eine Saite, einmal gezupft. „Es hat geläutet!“
Bus _eineSaite(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 1; k <= 9; k++) {
    mode(p, 392 * k * (1 + 0.00025 * k * k), 0.42 / math.pow(k, 1.35) * (k.isEven ? 0.6 : 1), 1.9 / math.pow(k, 0.55), ab: _n(0.04), phase: 0.3 * z.naechste());
  }
  _stoss(p, z, 0.038, 0.16, 0.003, Filter.band(1800, q: 0.8));
  _moden(p, z, 0.04, 0.09, const [(128, 1, 0.12), (236, 0.7, 0.09)]);
  return _raum(p, raum: _palazzo(6203), hall: 0.4, nach: 1.3);
}

/// Unter einer silbernen Haube kratzt etwas. Dann klopft jemand darauf, und dann ist Ruhe.
Bus _haubekratzt(KlangZufall z) {
  final p = Float64List(_n(2.9));
  const silber = [(1240.0, 1.0, 0.5), (2110.0, 0.7, 0.42), (3380.0, 0.5, 0.3), (4920.0, 0.3, 0.2)];
  for (final (ab, zuege) in const [(0.05, 3), (0.72, 5), (1.42, 2)]) {
    for (var k = 0; k < zuege; k++) {
      final t = ab + 0.085 * k + 0.012 * z.naechste();
      _wusch(p, z, t, 0.05, 0.24, Filter.band(3300 + 500 * z.naechste(), q: 1.6), ein: 0.2);
      _moden(p, z, t, 0.011, silber);
    }
  }
  for (final (t, a) in const [(1.86, 1.0), (2.04, 0.75)]) {
    _stoss(p, z, t, 0.4 * a, 0.003, Filter.band(1500, q: 0.7));
    _moden(p, z, t, 0.17 * a, silber);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.008, dumpf: 0.5, samen: 6204), hall: 0.3, nach: 0.7);
}

/// Unter dir knackt ein Zweig. Es ist der einzige im ganzen Garten.
Bus _zweigverrat(KlangZufall z) {
  final p = Float64List(_n(0.7));
  for (final (t, a) in const [(0.05, 0.35), (0.085, 0.5), (0.16, 1.0), (0.19, 0.6), (0.31, 0.16)]) {
    _stoss(p, z, t, 0.95 * a, 0.0016, Filter.band(2500, q: 0.6));
    _moden(p, z, t, 0.26 * a, const [(720, 1, 0.03), (1390, 0.7, 0.022), (2600, 0.4, 0.014)]);
  }
  _wusch(p, z, 0.2, 0.3, 0.06, Filter.hoch(3600));
  return _raum(p, raum: Raum.neu(0.5, vor: 0.012, dumpf: 0.7, samen: 6205), hall: 0.16, nach: 0.5);
}

/// Ein Topfdeckel als Gong. Es klingt sehr feierlich.
Bus _deckelgong(KlangZufall z) {
  final p = Float64List(_n(3.2));
  const blech = [(214.0, 1.0, 1.5), (397.0, 0.9, 1.3), (571.0, 0.75, 1.1), (842.0, 0.6, 0.8), (1310.0, 0.45, 0.55), (2140.0, 0.3, 0.35), (3560.0, 0.2, 0.2)];
  for (final (t, a) in const [(0.05, 0.8), (0.98, 1.0)]) {
    _stoss(p, z, t, 0.5 * a, 0.003, Filter.band(2200, q: 0.6));
    _moden(p, z, t, 0.2 * a, blech);
    _moden(p, z, t, 0.12 * a, [for (final (f, g, d) in blech) (f * 1.013, g, d * 0.9)]);
  }
  return _raum(p, raum: _palazzo(6206), hall: 0.34, nach: 1.2);
}

/// Er klopft auf das kleine rote Buch, bis es still ist. Nach dem vierten Mal ist es still.
Bus _buechleinklopft(KlangZufall z) {
  final p = Float64List(_n(2.5));
  for (final (k, t) in const [0.05, 0.46, 0.87, 1.4].indexed) {
    final a = const [1.0, 0.9, 0.8, 0.55][k];
    _stoss(p, z, t, 0.7 * a, 0.006, Filter.band(620, q: 0.7));
    _moden(p, z, t, 0.4 * a, const [(168, 1, 0.055), (331, 0.7, 0.04), (702, 0.3, 0.025)]);
    _stoss(p, z, t + 0.02, 0.12 * a, 0.012, Filter.hoch(3000));
  }
  // Am Tisch reden noch drei, dann noch einer.
  for (var k = 0; k < 26; k++) {
    final t = 0.02 + 1.5 * math.pow(z.naechste(), 1.6);
    _wusch(p, z, t, 0.12 + 0.1 * z.naechste(), 0.09 * (1.7 - t), Filter.band(330 + 500 * z.naechste(), q: 2.4), ein: 0.4);
  }
  return _raum(p, raum: _palazzo(6207), hall: 0.3, nach: 0.8);
}

/// Ein Kissen, das sehr hart ist. Es klingt, als klopfte jemand an eine Tür.
Bus _hartkissen(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (final (t, a) in const [(0.05, 0.9), (0.33, 0.8), (0.61, 1.0)]) {
    _moden(p, z, t, 0.55 * a, const [(142, 1, 0.09), (287, 0.9, 0.07), (520, 0.6, 0.05), (1080, 0.3, 0.03)]);
    _stoss(p, z, t, 0.3 * a, 0.004, Filter.band(900, q: 0.7));
    _wusch(p, z, t, 0.11, 0.14 * a, Filter.tief(1500));
  }
  _wusch(p, z, 0.98, 0.34, 0.1, Filter.band(2600, q: 0.5));
  return _raum(p, raum: _palazzo(6208), hall: 0.24, nach: 0.8);
}

/// Die Walze ist zu Ende. Klack.
Bus _walzenende(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false), p = Float64List(_n(2.4));
  var t = 0.04;
  for (final (midi, s) in const [(74, 0.34), (70, 0.4), (69, 0.5), (67, 0.0)]) {
    b.mische(spieluhr(frequenz(midi + 12), 1.5, 0.66, z), _n(t), lage: 0.1);
    t += s;
  }
  _stoss(p, z, t + 0.55, 0.8, 0.003, Filter.band(1700, q: 0.7));
  _moden(p, z, t + 0.55, 0.32, const [(310, 1, 0.06), (840, 0.7, 0.05), (2250, 0.5, 0.05), (3900, 0.3, 0.04)]);
  b.mische(Probe.mono(p), 0, g: 0.6);
  return _imSaal(b, hall: 0.4, aus: 0.7, samen: 6209);
}

/// Dreimal klein, und einmal mit dem Ellbogen.
Bus _ellbogenklopft(KlangZufall z) {
  final p = Float64List(_n(1.7));
  void holz(double t, double a, double tief) {
    _stoss(p, z, t, 0.35 * a, 0.002, Filter.band(1700 * tief, q: 0.8));
    _moden(p, z, t, 0.5 * a, [(196 * tief, 1, 0.07), (412 * tief, 0.8, 0.055), (890 * tief, 0.5, 0.035), (1730 * tief, 0.25, 0.02)]);
  }

  holz(0.05, 0.42, 1.25);
  holz(0.21, 0.4, 1.27);
  holz(0.37, 0.46, 1.24);
  holz(0.88, 1, 0.72);
  // Auf dem Tablett rutscht eine Tasse.
  _moden(p, z, 0.93, 0.04, const [(2890, 1, 0.12), (4610, 0.6, 0.09)]);
  _moden(p, z, 1.0, 0.025, const [(2890, 1, 0.12), (4610, 0.6, 0.09)]);
  return _raum(p, raum: _palazzo(6210), hall: 0.24, nach: 0.8);
}

/// Mit dem Löffel an die Kanne, bis es wieder still ist. Auch die Tauben sehen her.
Bus _loeffelkanne(KlangZufall z) {
  final b = Bus(_n(3.6), ring: false), p = Float64List(_n(3.0));
  const kanne = [(1630.0, 1.0, 0.7), (2710.0, 0.7, 0.5), (4080.0, 0.5, 0.35), (6350.0, 0.25, 0.2)];
  for (var k = 0; k < 9; k++) {
    final t = 0.04 + 0.17 * k + (k > 6 ? 0.16 * (k - 6) : 0) + 0.008 * z.naechste();
    _moden(p, z, t, 0.13 * (0.8 + 0.2 * z.naechste()), kanne);
    _stoss(p, z, t, 0.12, 0.001, Filter.hoch(4200));
  }
  // Eine gurrt noch, merkt es und lässt es.
  final gurr = Float64List(_n(0.5));
  var ph = 0.0;
  for (var i = 0; i < gurr.length; i++) {
    final s = i / musikRate;
    ph += (392 + 46 * math.sin(zweiPi * 21 * s) - 90 * s) / musikRate;
    gurr[i] = 0.2 * math.sin(zweiPi * ph) * weich(s / 0.05) * weich((0.42 - s) / 0.12) * (0.55 + 0.45 * math.sin(zweiPi * 21 * s));
  }
  b.mische(Probe.mono(p), 0, lage: -0.1);
  b.mische(Probe.mono(gurr), _n(2.35), g: 0.7, lage: 0.5);
  return _imSaal(b, hall: 0.3, aus: 0.8, samen: 6211);
}

/// Ein eiserner Riegel, lange nicht bewegt. Dahinter wird es heller.
Bus _riegelzurueck(KlangZufall z) {
  final p = Float64List(_n(1.9)), rost = Filter.band(980, q: 2.6), hell = Filter.band(2900, q: 1.4), wand = Wanderer(z, 38);
  for (var i = 0; i < _n(0.95); i++) {
    final s = i / musikRate, x = z.rauschen(), ruck = math.pow(math.max(0, wand.schritt()), 0.6).toDouble();
    p[_n(0.06) + i] += weich(s / 0.05) * weich((0.95 - s) / 0.1) * (0.2 + 0.8 * ruck) * (0.6 * rost.schritt(x) + 0.22 * hell.schritt(x));
  }
  _stoss(p, z, 1.02, 0.9, 0.004, Filter.band(1300, q: 0.6));
  _moden(p, z, 1.02, 0.4, const [(262, 1, 0.12), (610, 0.8, 0.1), (1480, 0.6, 0.12), (2730, 0.4, 0.1), (4300, 0.2, 0.06)]);
  _moden(p, z, 1.13, 0.1, const [(610, 0.8, 0.1), (1480, 0.6, 0.12)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.6, samen: 6212), hall: 0.3, nach: 0.8);
}

/// Die Spieluhr wird langsamer und bleibt mitten in einem Bogen stehen.
Bus _bogenbricht(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false);
  var t = 0.04;
  for (final (k, (midi, s)) in const [(67, 1.0), (70, 0.5), (72, 0.5), (74, 1.0), (77, 1.0), (75, 0.5), (74, 0.5)].indexed) {
    b.mische(spieluhr(frequenz(midi + 12), 1.8, 0.7 - 0.03 * k, z), _n(t), lage: 0.12);
    t += s * (0.42 + 0.0125 * k * k) + 0.01 * z.naechste();
  }
  final p = Float64List(_n(6.0));
  for (var k = 0; k < 4; k++) {
    _moden(p, z, t + 0.12 + 0.22 * k + 0.07 * k * k, 0.05 / (k + 1), const [(2300, 1, 0.03), (4100, 0.6, 0.02)]);
  }
  b.mische(Probe.mono(p), 0);
  return _imSaal(b, hall: 0.4, aus: 1.0, samen: 6213);
}

/// Ein Holzhammer auf Leder. Das Leder hat aufgegeben. Sie noch nicht.
Bus _lederhammer(KlangZufall z) {
  final p = Float64List(_n(2.5));
  for (final (t, a) in const [(0.05, 0.9), (0.4, 1.0), (0.74, 0.95), (1.1, 1.0), (1.62, 0.7)]) {
    _stoss(p, z, t, 0.8 * a, 0.007, Filter.band(480, q: 0.6));
    _moden(p, z, t, 0.55 * a, const [(96, 1, 0.07), (188, 0.8, 0.055), (402, 0.4, 0.03)]);
    _stoss(p, z, t, 0.22 * a, 0.002, Filter.band(2100, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.6, samen: 6214), hall: 0.2, nach: 0.6);
}

/// Eine Diele knarrt. Es ist deine.
Bus _dielemeine(KlangZufall z) {
  final p = Float64List(_n(1.7)), holz = Filter.band(560, q: 3.4), hell = Filter.band(1240, q: 3.8);
  var naechster = 0.05, t = 0.05;
  while (t < 1.1) {
    final u = (t - 0.05) / 1.05, a = weich(u / 0.2) * weich((1 - u) / 0.25);
    _stoss(p, z, t, 0.95 * a * (0.7 + 0.3 * z.naechste()), 0.004, u < 0.6 ? holz : hell);
    naechster = 0.011 + 0.017 * (1 - u) + 0.006 * z.naechste();
    t += naechster;
  }
  _moden(p, z, 1.17, 0.12, const [(148, 1, 0.07), (322, 0.6, 0.05)]);
  return _raum(p, raum: _palazzo(6215), hall: 0.3, nach: 0.9);
}

/// Das hohe C: Es kommt ganz leise, geht auf und kommt aus sieben Spiegeln zurück.
Bus _hohesc(KlangZufall z) {
  const dauer = 4.7, f0 = 1046.5;
  final stimme = Float64List(_n(dauer + 0.3)), hauch = Filter.band(2700, q: 0.9), zittern = Wanderer(z, 5);
  final ph = List.filled(7, 0.0);
  for (var i = 0; i < stimme.length; i++) {
    final s = i / musikRate, u = s / dauer;
    // Erst gerade, dann beginnt der Ton zu leben.
    final leben = weich((s - 0.7) / 1.3), f = f0 * math.pow(2, (46 * leben * math.sin(zweiPi * (5.7 * s + 0.08 * math.sin(zweiPi * 0.4 * s))) + 5 * zittern.schritt() - 24 * weich((0.16 - s) / 0.16)) / 1200);
    final laut = weich(s / 0.5) * (0.16 + 0.84 * math.pow(weich(u / 0.72), 1.5)) * weich((dauer - s) / 0.75), glanz = math.pow(laut, 0.7).toDouble();
    var y = 0.0;
    for (var k = 1; k <= 6; k++) {
      ph[k] += f * k / musikRate;
      // In dieser Höhe singt fast nur der Grundton. Der Rest macht, dass man ihn bis zum Gangende hört.
      final g = switch (k) { 1 => 1.0, 2 => 0.2 + 0.13 * glanz, 3 => 0.05 + 0.2 * glanz, 4 => 0.07 * glanz, 5 => 0.025 * glanz, _ => 0.012 * glanz };
      y += g * math.sin(zweiPi * ph[k]);
    }
    stimme[i] = laut * (0.5 * y * (1 + 0.1 * leben * math.sin(zweiPi * (5.7 * s + 0.2))) + 0.035 * hauch.schritt(z.rauschen()));
  }
  final b = Bus(_n(8.6), ring: false)..mische(Probe.mono(stimme), 0, g: 0.8, lage: 0.35);
  for (var k = 0; k < 7; k++) {
    final wand = Filter.tief(3400.0 - 330 * k), glas = Float64List(stimme.length);
    for (var i = 0; i < glas.length; i++) {
      glas[i] = wand.schritt(stimme[i]);
    }
    b.mische(Probe.mono(glas), _n(0.19 + 0.23 * k + 0.02 * z.naechste()), g: 0.2 * math.pow(0.8, k).toDouble(), lage: (k.isEven ? -1 : 1) * (0.25 + 0.1 * k));
  }
  return _imSaal(b, hall: 0.6, aus: 1.6, samen: 6216);
}

/// Eine sehr große Glocke, weit draußen über dem Wasser.
void _wasserglocke(Float64List p, KlangZufall z, double t, double a) => _moden(p, z, t, 0.3 * a, const [(98, 0.7, 4.2), (196, 1, 3.4), (233, 0.75, 2.8), (294, 0.5, 2.2), (392, 0.6, 1.8), (587, 0.3, 1.1), (784, 0.2, 0.8)]);

/// Der Stab und die große Glocke. Beim vierten Schlag sind sie sich einig.
Bus _stabundglocke(KlangZufall z) {
  final nah = Float64List(_n(6.4)), weit = Float64List(_n(6.4));
  for (final (k, spaet) in const [0.31, 0.17, 0.06, 0.0].indexed) {
    _hofstab(nah, z, 0.05 + 1.25 * k, 0.6);
    _wasserglocke(weit, z, 0.05 + 1.25 * k + spaet, 0.9 + 0.03 * k);
  }
  final b = _raum(nah, raum: _palazzo(6217), hall: 0.45, nach: 2.0);
  return b..addiere(_raum(weit, raum: Raum.neu(3.2, vor: 0.08, dumpf: 0.75, samen: 6218), hall: 1.0, nach: 2.0), 0.9);
}

/// Elf. Zwölf. Danach hört man noch eine Weile, wie groß die Glocke ist.
Bus _elfzwoelf(KlangZufall z) {
  final nah = Float64List(_n(5.2)), weit = Float64List(_n(5.2));
  for (final t in const [0.05, 1.3]) {
    _hofstab(nah, z, t, 0.6);
    _wasserglocke(weit, z, t, 1);
  }
  final b = _raum(nah, raum: _palazzo(6217), hall: 0.45, nach: 2.4);
  return b..addiere(_raum(weit, raum: Raum.neu(3.2, vor: 0.08, dumpf: 0.75, samen: 6218), hall: 1.0, nach: 2.4), 0.9);
}

/// Eine Tür klappt, ein Luftzug läuft den Gang hinunter, und Kerze um Kerze geht aus. Zwölf Stück. Eine bleibt.
Bus _kerzumkerz(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false), tuer = Float64List(_n(1.2));
  _stoss(tuer, z, 0.04, 1, 0.012, Filter.tief(700));
  _moden(tuer, z, 0.04, 0.6, const [(82, 1, 0.16), (163, 0.8, 0.12), (377, 0.4, 0.07)]);
  _stoss(tuer, z, 0.1, 0.3, 0.004, Filter.band(1400, q: 0.7));
  b.mische(Probe.mono(tuer), 0, g: 0.7, lage: 0.85);
  // Der Luftzug kommt von rechts und nimmt die Vorhänge mit.
  for (var k = 0; k < 9; k++) {
    final p = Float64List(_n(1.3));
    _wusch(p, z, 0, 1.25, 0.3, Filter.band(420 + 120 * z.naechste(), q: 0.8), ein: 0.4);
    b.mische(Probe.mono(p), _n(0.35 + 0.5 * k), g: 0.9 - 0.04 * k, lage: 0.85 - 0.19 * k);
  }
  for (var k = 0; k < 12; k++) {
    final p = Float64List(_n(0.5));
    _wusch(p, z, 0.01, 0.09, 0.8, Filter.band(1150, q: 0.8), ein: 0.25);
    _wusch(p, z, 0.08, 0.32, 0.09, Filter.hoch(3800), ein: 0.1);
    b.mische(Probe.mono(p), _n(0.75 + 0.42 * k - 0.007 * k * k + 0.05 * z.naechste()), g: 0.62 + 0.2 * z.naechste(), lage: 0.85 - 0.15 * k);
  }
  return _imSaal(b, hall: 0.4, aus: 1.3, samen: 6219);
}

/// Erst klatscht einer nach links. Dann noch einer. Dann der ganze Gang.
Bus _nachlinks(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false);
  for (final (k, (ab, g, f)) in const [(0.05, 0.6, 980.0), (1.5, 0.5, 1240.0), (2.2, 0.44, 1420.0), (2.75, 0.8, 900.0), (3.1, 0.42, 1130.0), (3.25, 0.45, 1330.0), (3.5, 0.5, 1040.0)].indexed) {
    final takt = 0.36 - 0.016 * k + 0.01 * z.naechste(), lage = 0.7 - 0.2 * k;
    for (var t = ab; t < 5.3; t += takt * (0.95 + 0.1 * z.naechste())) {
      final p = Float64List(_n(0.1));
      _stoss(p, z, 0.001, 1, 0.005, Filter.band(f, q: 0.9));
      _stoss(p, z, 0.001, 0.4, 0.0013, Filter.hoch(2400));
      b.mische(Probe.mono(p), _n(t), g: g * weich((5.6 - t) / 1.2) * (0.85 + 0.15 * z.naechste()), lage: lage);
    }
  }
  return _imSaal(b, hall: 0.5, aus: 0.9, samen: 6220);
}
