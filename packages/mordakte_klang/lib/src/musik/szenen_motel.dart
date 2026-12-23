part of 'szenen.dart';

// Blue Palm Motel, Florida, Juli 1986: ein Schild, dem zwei Buchstaben fehlen,
// ein Hurrikan mit einem Loch in der Mitte und eine Standuhr, die vorgeht.

/// Eine Neonröhre: 120 Hertz und alles, was darüber mitbrummt. [laut] über die Zeit.
void _neon(Float64List p, KlangZufall z, double ab, double dauer, double a, double Function(double s) laut, {double rau = 1}) {
  final i0 = _n(ab), wand = Wanderer(z, 3), blech = Filter.band(2300, q: 1.2);
  final toene = [for (final (f, g) in const [(120.0, 1.0), (240.0, 0.7), (360.0, 0.5), (480.0, 0.22), (600.0, 0.3), (840.0, 0.16), (1080.0, 0.12), (1560.0, 0.07)]) (f, g, z.naechste())];
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, h = a * laut(s) * (0.88 + 0.12 * wand.schritt());
    if (h <= 0) continue;
    var x = 0.0;
    for (final (f, g, ph) in toene) {
      x += g * math.sin(zweiPi * (f * s + ph));
    }
    // Das Knistern sitzt immer an derselben Stelle der Welle.
    final spitze = math.pow(0.5 + 0.5 * math.sin(zweiPi * 120 * s), 9).toDouble();
    p[i0 + i] += h * (0.4 * x + rau * 1.3 * spitze * blech.schritt(z.rauschen()));
  }
}

/// Eine Röhre zündet: ein gläsernes Klicken, dann ist sie da.
void _zuendet(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.5 * a, 0.0012, Filter.hoch(2600));
  _moden(p, z, t, 0.22 * a, [(2100 + 1500 * z.naechste(), 1.0, 0.09), (4700 + 900 * z.naechste(), 0.6, 0.05)]);
}

/// „Blue Pa“, sagt das Schild. Die letzten zwei versuchen es immer wieder.
Bus _schildbrummt(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _neon(p, z, 0, 4.2, 0.10, (s) => weich(s / 0.3) * weich((4.1 - s) / 0.8));
  for (final (ab, d) in const [(0.9, 0.09), (1.12, 0.05), (1.3, 0.22), (2.4, 0.07), (2.55, 0.34), (3.2, 0.05)]) {
    _zuendet(p, z, ab, 0.4);
    _neon(p, z, ab, d, 0.13, (s) => weich(s / 0.004) * weich((d - s) / 0.01), rau: 2.2);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.012, dumpf: 0.6, samen: 1120), hall: 0.1, nach: 0.3);
}

/// Alle neun Buchstaben: Der Hauptschalter fällt, dann springt einer nach dem
/// anderen an. [aus]: Nach drei Sekunden ist es wieder vorbei.
Bus _schildan(KlangZufall z, {double? aus}) {
  final dauer = aus == null ? 5.4 : aus + 1.6, p = Float64List(_n(dauer));
  _hebel(p, z, 0.05, 0.7);
  double ende(double s) => aus == null ? weich((dauer - 0.1 - s) / 1.4) : (s < aus ? 1 : 0);
  for (var k = 0; k < 8; k++) {
    final t = 0.32 + 0.085 * k + 0.02 * z.naechste();
    _zuendet(p, z, t, 0.7);
    _neon(p, z, t, dauer - t, 0.017, (s) => weich(s / 0.006) * (1 + 1.4 * math.exp(-s / 0.05)) * ende(s + t), rau: 0.7);
  }
  // Ein leiser heller Klang liegt darüber: So klingt es, wenn nichts fehlt.
  for (final (f, a) in const [(720.0, 1.0), (1080.0, 0.7), (1440.0, 0.4)]) {
    for (var i = _n(1.0); i < p.length; i++) {
      final s = i / musikRate;
      p[i] += 0.012 * a * math.sin(zweiPi * f * s) * weich((s - 1) / 0.5) * ende(s);
    }
  }
  if (aus != null) {
    _stoss(p, z, aus, 0.5, 0.003, Filter.band(1900, q: 0.8));
    _moden(p, z, aus, 0.2, const [(340, 1, 0.12), (1270, 0.6, 0.09), (2900, 0.4, 0.06)]);
    for (var k = 0; k < 5; k++) {
      _abkuehlen(p, z, aus + 0.2 + 0.16 * k * (1 + 0.4 * k) * (0.7 + 0.5 * z.naechste()), 0.05, 2200 + 1700 * z.naechste());
    }
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.012, dumpf: 0.6, samen: 1121), hall: 0.12, nach: 0.4);
}

/// Perikles stößt gegen die Glastür. Es klingt wie ein Gong.
Bus _flamingogong(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _stoss(p, z, 0.04, 0.5, 0.002, Filter.hoch(1800));
  _moden(p, z, 0.04, 0.34, const [(233, 1, 2.6), (237, 0.7, 2.3), (518, 0.75, 1.9), (841, 0.6, 1.4), (1213, 0.45, 1.0), (1719, 0.3, 0.7), (2390, 0.2, 0.45)]);
  // Die Scheibe zittert mit, dann scheppert sie im Rahmen.
  for (var k = 0; k < 9; k++) {
    final t = 0.06 + 0.055 * k + 0.012 * z.naechste();
    _moden(p, z, t, 0.10 * math.exp(-k / 3.5), [(1480 + 220 * z.naechste(), 1, 0.05), (3120, 0.6, 0.035)]);
  }
  _moden(p, z, 0.05, 0.3, const [(86, 1, 0.16), (131, 0.6, 0.12)]);
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.5, samen: 1122), hall: 0.3, nach: 1.2);
}

/// Ein Hammerschlag auf einen Nagel in einem Laden. [tief] steigt, je tiefer der Nagel sitzt.
void _nagel(Float64List p, KlangZufall z, double t, double a, {double tief = 1}) {
  _stoss(p, z, t, 0.55 * a, 0.0015, Filter.band(3000, q: 0.7));
  _moden(p, z, t, 0.26 * a, [(1650 * tief, 1, 0.05), (2540 * tief, 0.7, 0.04), (3900 * tief, 0.4, 0.03)]);
  _moden(p, z, t, 0.5 * a, const [(118, 1, 0.12), (205, 0.8, 0.09), (390, 0.5, 0.06)]);
}

/// Frank schlägt Nägel ein. Jeder braucht genau zwei Schläge.
Bus _haemmern(KlangZufall z) {
  final p = Float64List(_n(6.0));
  for (var k = 0; k < 4; k++) {
    final t = 0.08 + 1.42 * k;
    _nagel(p, z, t, 0.85);
    _nagel(p, z, t + 0.44, 1, tief: 1.12);
  }
  final b = _raum(p, raum: Raum.neu(1.3, vor: 0.05, dumpf: 0.5, samen: 1123), hall: 0.3, nach: 1.0);
  // Es ist so still, dass das andere Ende vom Motel antwortet.
  final echo = Bus(b.l.length, ring: false)..mische(Probe.mono(p), _n(0.19), g: 0.16);
  return b..addiere(echo);
}

/// Zwei Schläge. Dann keiner mehr. Er legt den Hammer auf die Fensterbank.
Bus _letzternagel(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _nagel(p, z, 0.06, 0.85);
  _nagel(p, z, 0.5, 1, tief: 1.12);
  _moden(p, z, 2.5, 0.34, const [(210, 1, 0.09), (460, 0.7, 0.07), (980, 0.3, 0.04)]);
  _moden(p, z, 2.53, 0.14, const [(1890, 1, 0.16), (3240, 0.5, 0.1)]);
  _stoss(p, z, 2.56, 0.12, 0.05, Filter.band(700, q: 0.8));
  return _raum(p, raum: Raum.neu(1.3, vor: 0.05, dumpf: 0.5, samen: 1124), hall: 0.32, nach: 0.9);
}

/// Sol hämmert, Gus leuchtet, das Licht flackert dreimal, und hinter dem Pool
/// fällt etwas um. Alles in vier Sekunden, und niemand denkt sich etwas dabei.
Bus _dreimalflackern(KlangZufall z) {
  final p = Float64List(_n(5.6));
  final fern = Float64List(p.length);
  for (final (t, a) in const [(0.05, 0.8), (0.46, 0.95), (1.22, 0.85), (1.64, 1.0), (3.4, 0.5), (4.3, 0.9), (4.74, 1.0)]) {
    _nagel(p, z, t, 0.6 * a, tief: 0.95 + 0.15 * z.naechste());
  }
  // Der Daumen.
  _stoss(p, z, 2.42, 0.3, 0.012, Filter.tief(420));
  for (final t in const [2.2, 2.62, 3.04]) {
    _stoss(p, z, t, 0.3, 0.002, Filter.band(2400, q: 0.8));
    _neon(p, z, t, 0.2, 0.2, (s) => weich(s / 0.004) * weich((0.19 - s) / 0.03), rau: 1.8);
  }
  _moden(fern, z, 2.3, 1.0, const [(52, 1, 0.4), (83, 0.7, 0.3), (140, 0.4, 0.2)]);
  _stoss(fern, z, 2.3, 0.7, 0.05, Filter.tief(240));
  _bruell(p, z, 0, 5.6, (s) => 0.2 * weich(s / 0.5) * weich((5.5 - s) / 0.7));
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.8 * fern[i];
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.012, dumpf: 0.6, samen: 1125), hall: 0.18, nach: 0.4);
}

/// Der Sturm selbst: tiefes Rauschen, Heulen in den Ritzen, Regen, der wirft.
void _bruell(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) laut, {double regen = 1}) {
  final i0 = _n(ab), rosa = RosaRauschen(z), tief = Filter.tief(380), mitte = Filter.band(850, q: 0.5), zisch = Filter.band(3400, q: 0.4), boe = Wanderer(z, 1.1);
  final pfeif = [Filter.band(420, q: 12), Filter.band(655, q: 13)];
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, g = (0.85 + 0.4 * boe.schritt()).clamp(0.2, 1.4), h = laut(s) * g, w = rosa.schritt();
    if (i & 127 == 0) {
      for (final (k, f) in pfeif.indexed) {
        f.stimme(Filter.band((k == 0 ? 420 : 655) * (0.7 + 0.4 * g), q: 12));
      }
    }
    p[i0 + i] += h * (1.5 * tief.schritt(w) + 0.7 * mitte.schritt(w) * g + 1.1 * g * g * (pfeif[0].schritt(w) + 0.7 * pfeif[1].schritt(w)) + 0.16 * regen * zisch.schritt(z.rauschen()));
  }
}

/// Eine Tür geht auf, und der ganze Hurrikan steht im Zimmer. Dann ist sie zu.
Bus _sturmtuer(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _moden(p, z, 0.04, 0.3, const [(320, 1, 0.06), (890, 0.6, 0.05), (1900, 0.4, 0.03)]);
  _bruell(p, z, 0.06, 2.5, (s) => 0.75 * weich(s / 0.22) * (s < 2.3 ? 1 : math.exp(-(s - 2.3) / 0.03)));
  _bruell(p, z, 2.4, 1.9, (s) => 0.07 * weich((1.8 - s) / 0.9), regen: 0.2);
  _moden(p, z, 2.36, 1.0, const [(64, 1, 0.3), (103, 0.8, 0.24), (188, 0.5, 0.15), (410, 0.25, 0.08)]);
  _stoss(p, z, 2.36, 0.7, 0.012, Filter.tief(1500));
  _moden(p, z, 2.42, 0.18, const [(1240, 1, 0.08), (2380, 0.5, 0.05)]);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.01, dumpf: 0.55, samen: 1126), hall: 0.24, nach: 0.6);
}

/// Die Seitentür schlägt, irgendwo hinter der Bühne, zweimal.
Bus _seitentuer(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.05, 1.0), (0.92, 0.42), (1.38, 0.2)]) {
    _moden(p, z, t, 0.8 * a, const [(72, 1, 0.26), (118, 0.8, 0.2), (236, 0.5, 0.12), (520, 0.25, 0.07)]);
    _stoss(p, z, t, 0.5 * a, 0.01, Filter.tief(1700));
    _moden(p, z, t + 0.03, 0.12 * a, const [(1510, 1, 0.1), (2620, 0.5, 0.06)]);
  }
  _bruell(p, z, 0, 2.6, (s) => 0.16 * weich(s / 0.05) * weich((2.5 - s) / 0.8));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.015, dumpf: 0.6, samen: 1127), hall: 0.3, nach: 0.7);
}

/// Der Abfluss ist frei: Es gluckert, es schmatzt, dann ist die Waschküche leer.
Bus _abfluss(KlangZufall z) {
  final p = Float64List(_n(5.0));
  var t = 0.08;
  while (t < 3.7) {
    // Eine Blase steigt, und das Rohr antwortet.
    final u = t / 3.7, f = (150 + 210 * u) * (0.75 + 0.6 * z.naechste()), d = 0.05 + 0.07 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(d); i++) {
      final s = i / _n(d);
      ph += f * (1 + 0.9 * s * s) / musikRate;
      p[_n(t) + i] += (0.3 + 0.3 * z.naechste() * u) * math.sin(zweiPi * ph) * math.sin(math.pi * math.pow(s, 0.5));
    }
    _stoss(p, z, t + d, 0.10, 0.006, Filter.band(f * 3.2, q: 2));
    t += (0.17 - 0.10 * u) * (0.5 + z.naechste());
  }
  // Der Schmatzer: Luft und Wasser wollen beide zuerst.
  final schlund = Filter.band(420, q: 3.5), zisch = Filter.band(1900, q: 1.2);
  var ph = 0.0;
  for (var i = 0; i < _n(1.25); i++) {
    final s = i / musikRate, u = s / 1.25, h = weich(s / 0.1) * weich((1.22 - s) / 0.12);
    if (i & 63 == 0) schlund.stimme(Filter.band(330 + 900 * u * u, q: 3.5));
    ph += (24 + 46 * u) / musikRate;
    final tor = 0.35 + 0.65 * math.pow(0.5 + 0.5 * math.sin(zweiPi * ph), 2);
    final r = z.rauschen();
    p[_n(3.55) + i] += h * tor * (1.5 * schlund.schritt(r) + 0.22 * zisch.schritt(r));
  }
  _stoss(p, z, 4.79, 0.3, 0.004, Filter.band(1300, q: 1.4));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.008, dumpf: 0.35, samen: 1128), hall: 0.3, nach: 0.7);
}

/// Dottie wringt einen Schwan aus und setzt ihn auf den Trockner.
Bus _nasserschwan(KlangZufall z) {
  final p = Float64List(_n(2.7));
  final tuch = Filter.band(520, q: 0.9);
  for (var i = 0; i < _n(0.9); i++) {
    final s = i / musikRate;
    p[_n(0.05) + i] += 0.12 * tuch.schritt(z.rauschen()) * math.sin(math.pi * s / 0.9) * (0.6 + 0.4 * math.sin(zweiPi * 13 * s));
  }
  for (var k = 0; k < 46; k++) {
    final u = z.naechste(), t = 0.4 + 0.9 * u, f = 700 + 1300 * z.naechste();
    _moden(p, z, t, 0.11 * (1 - 0.6 * u), [(f, 1.0, 0.03), (f * 1.7, 0.5, 0.018)]);
  }
  _stoss(p, z, 1.95, 0.8, 0.028, Filter.tief(520));
  _moden(p, z, 1.95, 0.4, const [(74, 1, 0.22), (149, 0.6, 0.14)]);
  _stoss(p, z, 1.96, 0.16, 0.02, Filter.band(1700, q: 0.8));
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.45, samen: 1129), hall: 0.2, nach: 0.4);
}

/// Helena läuft: ein Einzylinder, der alles gibt. [dreht] Umdrehungen je Sekunde, 0 ist aus.
void _helena(Float64List p, KlangZufall z, double ab, double dauer, double a, double Function(double s) dreht) {
  final i0 = _n(ab), bauch = Filter.band(76, q: 1.3), topf = Filter.band(310, q: 1.6), blech = Filter.band(1250, q: 1.1);
  var ph = 0.0, druck = 0.0;
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, r = dreht(s);
    if (r > 0 && (ph += r / musikRate) >= 1) {
      ph -= 1;
      druck = 0.75 + 0.5 * z.naechste();
    }
    druck *= math.exp(-1 / (musikRate * 0.0075));
    final n = druck * (0.65 + 0.7 * z.rauschen());
    p[i0 + i] += a * (1.7 * bauch.schritt(n) + topf.schritt(n) + 0.5 * blech.schritt(n));
  }
}

/// Zweimal reißt Gus an der Schnur, beim dritten Mal ist sie wach. Es ist das
/// Lauteste, was heute Nacht noch gefehlt hat.
Bus _helenaan(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final (t, n) in const [(0.05, 5), (1.05, 6), (2.05, 6)]) {
    _seilzug(p, z, t, 0.42);
    _helena(p, z, t + 0.06, 0.5, 0.3, (s) => 13 * math.exp(-s * (8 - n) / 2));
  }
  _helena(p, z, 2.4, 4.0, 0.62, (s) => 12 + 21 * weich(s / 0.7) + 1.4 * math.sin(zweiPi * 1.7 * s));
  final aus = _n(1.5);
  for (var i = 0; i < aus; i++) {
    p[p.length - 1 - i] *= weich(i / aus);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.012, dumpf: 0.6, samen: 1130), hall: 0.22, nach: 0.5);
}

void _seilzug(Float64List p, KlangZufall z, double ab, double dauer) {
  final f = Filter.band(1500, q: 1.4);
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer);
    if (i & 127 == 0) f.stimme(Filter.band(900 + 1900 * math.sin(math.pi * u), q: 1.4));
    p[_n(ab) + i] += 0.22 * f.schritt(z.rauschen()) * math.sin(math.pi * u);
  }
}

/// In der Ferne hustet etwas. Dann wird es dunkel, dann wieder hell.
Bus _helenahustet(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _helena(p, z, 0, 4.6, 0.5, (s) => s < 1.1 ? 31 : s < 1.35 ? 9 : s < 1.7 ? 24 : s < 2.5 ? math.max(0, 14 - 17 * (s - 1.7)).toDouble() : 10 + 21 * weich((s - 2.5) / 0.9));
  for (final (t, a) in const [(1.16, 0.8), (1.76, 1.0), (2.46, 0.5)]) {
    _stoss(p, z, t, 0.8 * a, 0.024, Filter.band(170, q: 0.7));
    _stoss(p, z, t, 0.3 * a, 0.014, Filter.band(800, q: 0.6));
  }
  Filter.tief(900).lauf(p);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.4) * weich((4.5 - s) / 0.9);
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.02, dumpf: 0.75, samen: 1131), hall: 0.35, nach: 0.7);
}

/// Mitten in einer Bö hört der Wind auf. Einfach so. Man hört einen Tropfen
/// fallen. Man hört ihn landen.
Bus _auge(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _bruell(p, z, 0, 3.4, (s) => (0.5 + 0.5 * weich((s - 0.6) / 1.6)) * weich(s / 0.25) * (s < 2.75 ? 1 : math.exp(-(s - 2.75) / 0.11)));
  // Was der Wind gehalten hat, fällt jetzt herunter: ein Laden, ein Blatt.
  _moden(p, z, 3.25, 0.13, const [(410, 1, 0.07), (930, 0.5, 0.05)]);
  _stoss(p, z, 3.95, 0.02, 0.05, Filter.band(2600, q: 0.7));
  // Der Tropfen. Er lässt sich Zeit.
  final t = 5.35;
  _stoss(p, z, t, 0.05, 0.002, Filter.hoch(3000));
  var ph = 0.0;
  for (var i = 0; i < _n(0.16); i++) {
    final s = i / musikRate;
    ph += 880 * (1 + 2.6 * s) / musikRate;
    p[_n(t + 0.03) + i] += 0.34 * math.sin(zweiPi * ph) * math.min(1, s / 0.002) * math.exp(-s / 0.028);
  }
  return _raum(p, raum: Raum.neu(2.0, vor: 0.03, dumpf: 0.4, samen: 1132), hall: 0.32, nach: 1.6);
}

/// Es fängt nicht an. Es ist auf einmal da. Der Wagen steht einen Schritt weiter links.
Bus _wandzurueck(KlangZufall z) {
  final p = Float64List(_n(5.4));
  // Die Wand aus Regen auf dem Dach des Wagens: tausend Finger auf Blech.
  final blech = Filter.band(640, q: 0.8), glas = Filter.band(2600, q: 0.5);
  double da(double s) => s < 0.5 ? 0.02 * weich(s / 0.5) : weich((s - 0.5) / 0.09) * weich((5.3 - s) / 1.5);
  for (var i = 0; i < p.length; i++) {
    final h = da(i / musikRate), r = z.rauschen();
    p[i] += h * (0.75 * blech.schritt(r) + 0.22 * glas.schritt(r));
  }
  for (var k = 0; k < 900; k++) {
    final t = 0.5 + 4.6 * z.naechste(), f = 480 + 900 * z.naechste();
    _moden(p, z, t, 0.17 * da(t) * math.pow(z.naechste(), 2), [(f, 1, 0.012), (f * 2.3, 0.5, 0.006)]);
  }
  _bruell(p, z, 0.45, 4.9, (s) => 0.8 * weich(s / 0.12) * weich((4.8 - s) / 1.5), regen: 0.4);
  // Der Schlag gegen die Seite, und die Federn, die nachgeben.
  _moden(p, z, 0.56, 1.0, const [(41, 1, 0.5), (67, 0.8, 0.35), (128, 0.4, 0.2)]);
  for (final (t, d, f) in const [(0.7, 0.42, 690.0), (1.22, 0.36, 610.0), (1.7, 0.3, 640.0)]) {
    var ph = 0.0;
    for (var i = 0; i < _n(d); i++) {
      final u = i / _n(d);
      ph += f * (1 + 0.14 * math.sin(math.pi * u)) / musikRate;
      p[_n(t) + i] += 0.05 * math.sin(math.pi * u) * (((ph % 1) * 2 - 1) + 0.6 * math.sin(zweiPi * 2.02 * ph));
    }
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.6, samen: 1133), hall: 0.14, nach: 0.4);
}

/// Ihre Hand zittert so sehr, dass es läutet: Tasse auf Untertasse.
Bus _tassezittert(KlangZufall z) {
  final p = Float64List(_n(2.4));
  var t = 0.05;
  while (t < 1.55) {
    final a = 0.4 + 0.6 * z.naechste();
    _moden(p, z, t, 0.13 * a * weich((1.7 - t) / 0.6), [(2150 + 90 * z.naechste(), 1.0, 0.16), (3480 + 120 * z.naechste(), 0.8, 0.12), (5230, 0.45, 0.07)]);
    t += 0.062 * (0.6 + 0.9 * z.naechste());
  }
  _moden(p, z, 1.7, 0.3, const [(196, 1, 0.07), (1340, 0.6, 0.12), (2160, 0.7, 0.2)]);
  _stoss(p, z, 1.7, 0.2, 0.004, Filter.tief(1500));
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.45, samen: 1134), hall: 0.2, nach: 0.5);
}

/// Das Band ist zu Ende. Die Spule dreht sich weiter und schlägt mit dem losen
/// Ende gegen das Gehäuse.
Bus _spuleflattert(KlangZufall z) {
  final p = Float64List(_n(5.2));
  final motor = Filter.tief(210), wand = Wanderer(z, 2);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += (0.05 * motor.schritt(z.rauschen()) * 3 + 0.018 * math.sin(zweiPi * 50 * s) + 0.010 * math.sin(zweiPi * 100 * s)) * (0.8 + 0.2 * wand.schritt()) * weich((5.1 - s) / 0.6);
  }
  for (var k = 0; k < 15; k++) {
    final t = 0.06 + 0.335 * k + 0.008 * z.naechste();
    if (t > 4.95) break;
    _stoss(p, z, t, 0.42, 0.0022, Filter.band(2100, q: 0.6));
    _stoss(p, z, t + 0.012, 0.2, 0.012, Filter.band(900, q: 0.8));
    _moden(p, z, t, 0.10, const [(540, 1, 0.05), (1230, 0.6, 0.035)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.5, samen: 1135), hall: 0.2, nach: 0.4);
}

/// Der Pelikan klappert beleidigt mit dem Schnabel und macht sich breit.
Bus _pelikan(KlangZufall z) {
  final p = Float64List(_n(2.6));
  var t = 0.05;
  for (var k = 0; k < 9; k++) {
    final a = k.isEven ? 1.0 : 0.65;
    _moden(p, z, t, 0.34 * a, [(610 + 60 * z.naechste(), 1.0, 0.05), (1120 + 90 * z.naechste(), 0.8, 0.04), (1980, 0.4, 0.025)]);
    _stoss(p, z, t, 0.3 * a, 0.002, Filter.band(1700, q: 0.8));
    t += k == 4 ? 0.34 : 0.085 + 0.02 * z.naechste();
  }
  final feder = Filter.band(420, q: 0.6);
  for (final (ab, d) in const [(1.5, 0.26), (1.86, 0.24), (2.16, 0.22)]) {
    for (var i = 0; i < _n(d); i++) {
      p[_n(ab) + i] += 0.3 * feder.schritt(z.rauschen()) * math.pow(math.sin(math.pi * i / _n(d)), 1.6);
    }
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.02, dumpf: 0.6, samen: 1136), hall: 0.12, nach: 0.4);
}

/// Delia, die Möwe: Sie hat das Beste schon gegessen und sagt es weiter.
Bus _moewe(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (ab, d, h, a) in const [(0.05, 0.62, 1.0, 1.0), (0.86, 0.3, 1.12, 0.8), (1.24, 0.28, 1.1, 0.75), (1.6, 0.27, 1.07, 0.7), (1.95, 0.26, 1.04, 0.6), (2.28, 0.34, 0.98, 0.5)]) {
    final nase = Filter.band(2500, q: 2.2), schnabel = Filter.band(1500, q: 1.8);
    var ph = 0.0;
    for (var i = 0; i < _n(d); i++) {
      final s = i / musikRate, u = i / _n(d);
      // Erst hinauf, dann kippt sie.
      final f = h * (760 + 420 * math.sin(math.pi * math.pow(u, 0.6)) - 160 * u) * (1 + 0.02 * math.sin(zweiPi * 27 * s));
      ph += f / musikRate;
      final x = ((ph % 1) * 2 - 1) + 0.5 * z.rauschen() * u;
      p[_n(ab) + i] += 0.34 * a * weich(u / 0.08) * weich((1 - u) / 0.25) * (nase.schritt(x) + 0.8 * schnabel.schritt(x));
    }
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.05, dumpf: 0.5, samen: 1137), hall: 0.3, nach: 1.0);
}

/// Die Sirene der Zugbrücke, weit draußen über dem Wasser: die Stöße in [toene]
/// (Beginn, Dauer), danach die Brücke selbst, wenn sie sich bewegt.
Bus _brueckensirene(KlangZufall z, List<(double, double)> toene, {double bewegt = 0}) {
  final ende = toene.last.$1 + toene.last.$2, p = Float64List(_n(ende + bewegt + 0.5));
  for (final (ab, d) in toene) {
    for (final (f, a) in const [(311.0, 1.0), (370.0, 0.8)]) {
      final s = Schwinger(z.naechste());
      final mund = Filter.band(980, q: 0.9);
      for (var i = 0; i < _n(d); i++) {
        final t = i / musikRate, h = weich(t / 0.12) * weich((d - t) / 0.18);
        p[_n(ab) + i] += 0.2 * a * h * mund.schritt(s.saege(f * (0.93 + 0.07 * weich(t / 0.2))));
      }
    }
  }
  if (bewegt > 0) {
    // Zahnräder, so groß wie ein Tisch, dann legt sich die Fahrbahn hin.
    final gang = Filter.band(140, q: 1.4);
    var ph = 0.0;
    for (var i = 0; i < _n(bewegt); i++) {
      final t = i / musikRate, h = weich(t / 0.5) * weich((bewegt - 0.35 - t) / 0.2);
      if ((ph += 9 / musikRate) >= 1) ph -= 1;
      p[_n(ende) + i] += 0.5 * h * gang.schritt(z.rauschen() * (0.5 + math.exp(-ph * 9)));
    }
    _moden(p, z, ende + bewegt - 0.35, 0.9, const [(47, 1, 0.7), (78, 0.7, 0.5), (161, 0.4, 0.4), (333, 0.2, 0.5)]);
  }
  Filter.tief(1500).lauf(p);
  return _raum(p, raum: Raum.neu(3.0, vor: 0.09, dumpf: 0.65, samen: 1138), hall: 0.55, nach: 2.0);
}

/// Die Standuhr im Büro. Sie geht vor, aber nicht viel.
Bus _standuhr(KlangZufall z, int schlaege) {
  const abstand = 1.22;
  final p = Float64List(_n(0.75 + schlaege * abstand + 1.2));
  // Erst holt sie Luft: Das Schlagwerk löst aus.
  _stoss(p, z, 0.05, 0.2, 0.003, Filter.band(1500, q: 0.8));
  final rad = Filter.band(2300, q: 1.6);
  for (var i = 0; i < _n(0.5); i++) {
    final s = i / musikRate;
    p[_n(0.08) + i] += 0.05 * rad.schritt(z.rauschen()) * (0.4 + 0.6 * math.exp(-(s * 26 % 1) * 5)) * weich((0.5 - s) / 0.1);
  }
  for (var k = 0; k < schlaege; k++) {
    final t = 0.68 + abstand * k;
    _stoss(p, z, t, 0.14, 0.004, Filter.band(1200, q: 0.7));
    _moden(p, z, t, 0.3, const [(174.6, 1, 2.6), (175.4, 0.6, 2.2), (349, 0.55, 1.8), (523, 0.4, 1.4), (886, 0.25, 0.9), (1410, 0.12, 0.5)]);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.015, dumpf: 0.55, samen: 1139), hall: 0.3, nach: 1.2);
}

/// Ein Fax, 1986: Zwei Geräte pfeifen sich an, dann druckt das eine, was das
/// andere meint. [abgerissen]: mitten im Satz ist Schluss.
Bus _fax(KlangZufall z, {bool abgerissen = false}) {
  final p = Float64List(_n(abgerissen ? 5.2 : 5.6));
  void ton(double ab, double d, double Function(double s) f, double a) {
    var ph = 0.0;
    for (var i = 0; i < _n(d); i++) {
      final s = i / musikRate;
      ph += f(s) / musikRate;
      p[_n(ab) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.006) * weich((d - s) / 0.01);
    }
  }

  ton(0.05, 0.62, (_) => 2100, 0.11);
  // Die Begrüßung: jeder sagt, wie schnell er kann.
  final kippt = [for (var k = 0; k < 220; k++) z.naechste() < 0.5];
  ton(0.76, 0.6, (s) => kippt[(s * 300).floor() % 220] ? 1650 : 1850, 0.10);
  final daten = Filter.band(1750, q: 1.1);
  for (var i = 0; i < _n(0.7); i++) {
    final s = i / musikRate;
    p[_n(1.42) + i] += 0.2 * daten.schritt(z.rauschen()) * weich(s / 0.01) * weich((0.69 - s) / 0.02) * (0.8 + 0.2 * math.sin(zweiPi * 40 * s));
  }
  // Das Papier kommt, Zeile für Zeile.
  final walze = Filter.band(980, q: 1.3), ende = abgerissen ? 4.2 : 5.0;
  for (var t = 2.25; t < ende; t += 0.0385) {
    final leer = (t * 2.7).floor() % 5 == 4;
    _stoss(p, z, t, leer ? 0.05 : 0.13, 0.006, Filter.band(620 + 160 * z.naechste(), q: 2.2));
  }
  for (var i = _n(2.2); i < _n(ende); i++) {
    p[i] += 0.035 * walze.schritt(z.rauschen()) + 0.004 * math.sin(zweiPi * 208 * i / musikRate);
  }
  if (abgerissen) {
    final riss = Filter.band(3100, q: 0.6);
    for (var i = 0; i < _n(0.42); i++) {
      final u = i / _n(0.42);
      p[_n(4.45) + i] += 0.5 * riss.schritt(z.rauschen()) * math.sin(math.pi * math.pow(u, 0.7)) * (0.5 + 0.5 * z.naechste());
    }
  } else {
    ton(5.12, 0.24, (_) => 1480, 0.10);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.55, samen: 1140), hall: 0.12, nach: 0.3);
}

/// Etwas Schweres fällt ins tiefe Ende. Bei diesem Regen hört man es nicht.
Bus _insbecken(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _bruell(p, z, 0, 4.4, (s) => 0.24 * weich(s / 0.5) * weich((4.3 - s) / 0.9));
  final wasser = Filter.band(720, q: 0.5), gischt = Filter.hoch(2400);
  for (var i = 0; i < _n(1.3); i++) {
    final s = i / musikRate, r = z.rauschen();
    p[_n(1.0) + i] += (1.0 * wasser.schritt(r) * math.exp(-s / 0.16) + 0.22 * gischt.schritt(r) * weich((s - 0.05) / 0.1) * math.exp(-s / 0.35)) * weich(s / 0.006);
  }
  _moden(p, z, 1.0, 0.9, const [(58, 1, 0.3), (96, 0.6, 0.2)]);
  for (var k = 0; k < 26; k++) {
    final t = 1.25 + 1.7 * math.pow(k / 26, 1.3), f = 260 + 340 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(0.07); i++) {
      final u = i / _n(0.07);
      ph += f * (1 + 0.8 * u) / musikRate;
      p[_n(t.toDouble()) + i] += 0.16 * (1 - k / 30) * math.sin(zweiPi * ph) * math.sin(math.pi * math.sqrt(u));
    }
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.02, dumpf: 0.55, samen: 1141), hall: 0.2, nach: 0.6);
}

/// Vivs eigene Melodie auf dem alten Klavier: Der vierte Ton ist ein
/// Dominostein. [stumm]: Man hört nur das Holz.
Bus _vivsklavier(KlangZufall z, {bool stumm = true}) {
  const schlag = 60 / 88;
  final b = Bus(_n(12 * schlag + 1), ring: false);
  final holz = Float64List(b.l.length);
  for (final (s, d, m) in const [(0.0, 1.0, 72), (1.0, 1.0, 76), (2.0, 1.0, 79), (3.0, 2.0, 81), (5.0, 1.0, 79), (6.0, 1.0, 76), (7.0, 1.0, 74), (8.0, 3.0, 72)]) {
    final t = 0.06 + s * schlag + 0.02 * z.naechste();
    if (stumm && m == 81) {
      _moden(holz, z, t, 0.3, const [(176, 1, 0.05), (420, 0.7, 0.04), (1130, 0.35, 0.02)]);
      _stoss(holz, z, t, 0.14, 0.003, Filter.band(1600, q: 0.8));
      continue;
    }
    for (final (cent, g) in const [(-6.0, 0.6), (8.0, 0.44)]) {
      b.mische(barklavier(frequenz(m + cent / 100), d * schlag * 1.2, 0.42, z), _n(t), g: g);
    }
  }
  b
    ..mische(Probe.mono(holz), 0, g: 0.8)
    ..addiere(Raum.neu(1.0, vor: 0.012, dumpf: 0.55, samen: 1142).hall(b), 0.26)
    ..blende(ein: 0.001, aus: 0.8);
  return b;
}

/// Viv summt, was niemand kennt. Sie sagt nicht, von wem es ist.
Bus _vivsummt(KlangZufall z) => _singt(z, const [(60, 1, 'm'), (64, 1, 'm'), (67, 1, 'm'), (69, 2, 'm'), (67, 1, 'm'), (64, 1, 'm'), (62, 1, 'm'), (60, 3, 'm')], 60 / 88, tuer: 1700);

/// Die Tür eines Wagens, der zwei Tonnen wiegt.
void _wagentuer(Float64List p, KlangZufall z, double t, double a) {
  _moden(p, z, t, 0.9 * a, const [(61, 1, 0.2), (94, 0.8, 0.16), (172, 0.5, 0.1), (330, 0.25, 0.06)]);
  _stoss(p, z, t, 0.6 * a, 0.009, Filter.tief(1200));
  _moden(p, z, t + 0.022, 0.16 * a, const [(880, 1, 0.05), (1930, 0.7, 0.04), (3100, 0.3, 0.025)]);
}

Bus _wagentuerzu(KlangZufall z) {
  final p = Float64List(_n(1.6));
  _wagentuer(p, z, 0.05, 1);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.03, dumpf: 0.6, samen: 1143), hall: 0.18, nach: 0.6);
}

/// Reifen auf nassem Kies und darüber ein Achtzylinder, der nichts eilig hat.
void _rollt(Float64List p, KlangZufall z, double ab, double dauer, double a, double Function(double s) nah, {double motor = 1}) {
  final i0 = _n(ab), nass = Filter.band(1900, q: 0.5), v8 = Filter.band(88, q: 1.6), rohr = Filter.band(190, q: 1.3);
  var ph = 0.0, druck = 0.0;
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, h = a * nah(s);
    if ((ph += 34 / musikRate) >= 1) {
      ph -= 1;
      druck = 0.7 + 0.5 * z.naechste();
    }
    druck *= math.exp(-1 / (musikRate * 0.006));
    final n = druck * (0.8 + 0.4 * z.rauschen());
    p[i0 + i] += h * (0.12 * nass.schritt(z.rauschen()) + motor * (0.8 * v8.schritt(n) + 0.4 * rohr.schritt(n)));
  }
  for (var k = 0; k < dauer * 26; k++) {
    final t = dauer * z.naechste();
    _stoss(p, z, ab + t, 0.16 * a * nah(t) * z.naechste(), 0.003, Filter.band(1300 + 2300 * z.naechste(), q: 1.2));
  }
}

/// Zwei Wagen rollen über die Brücke auf den Hof, langsam, ohne Sirene.
Bus _zweiwagen(KlangZufall z) {
  final p = Float64List(_n(8.2));
  _rollt(p, z, 0, 5.2, 0.9, (s) => 0.15 + 0.85 * weich(s / 3.6) * weich((5.1 - s) / 0.25));
  _rollt(p, z, 1.3, 5.0, 0.7, (s) => 0.1 + 0.85 * weich(s / 3.6) * weich((4.9 - s) / 0.25));
  _wagentuer(p, z, 6.0, 0.7);
  _wagentuer(p, z, 7.0, 0.6);
  for (var i = 0; i < _n(0.5); i++) {
    p[i] *= weich(i / _n(0.5));
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.03, dumpf: 0.6, samen: 1144), hall: 0.14, nach: 0.6);
}

/// Der Wagen fährt an, wird leiser und singt über den Rost der Brücke davon.
Bus _wagenfort(KlangZufall z) {
  final p = Float64List(_n(8.4));
  _wagentuer(p, z, 0.05, 0.8);
  _rollt(p, z, 0.9, 5.2, 0.9, (s) => weich(s / 0.3) * math.exp(-math.max(0, s - 1.2) / 1.5) * weich((5.1 - s) / 1.4));
  // Der Gitterrost: ein Ton, der fällt, solange der Wagen darüberfährt.
  final s1 = Schwinger(0.2), s2 = Schwinger(0.7), rost = Filter.band(640, q: 1.4);
  for (var i = 0; i < _n(2.9); i++) {
    final s = i / musikRate, f = 236 - 16 * s;
    p[_n(5.0) + i] += 0.10 * math.sin(math.pi * s / 2.9) * rost.schritt(s1.saege(f) + 0.8 * s2.saege(f * 1.503) + 0.6 * z.rauschen());
  }
  return _raum(p, raum: Raum.neu(1.8, vor: 0.06, dumpf: 0.65, samen: 1145), hall: 0.25, nach: 1.2);
}

/// Die alte Messingkasse: vier Tasten, eine Glocke, und die Schublade kommt.
Bus _registrierkasse(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 4; k++) {
    final t = 0.05 + 0.13 * k + 0.02 * z.naechste();
    _stoss(p, z, t, 0.3, 0.003, Filter.band(1500, q: 0.8));
    _moden(p, z, t, 0.2, const [(290, 1, 0.05), (760, 0.7, 0.05), (1840, 0.4, 0.04)]);
  }
  _moden(p, z, 0.72, 0.34, const [(2093, 1, 1.5), (4260, 0.5, 0.8), (6900, 0.25, 0.4)]);
  final rolle = Filter.band(480, q: 0.9);
  for (var i = 0; i < _n(0.26); i++) {
    p[_n(0.78) + i] += 0.5 * rolle.schritt(z.rauschen()) * weich(i / 400);
  }
  _moden(p, z, 1.04, 0.6, const [(108, 1, 0.14), (243, 0.7, 0.1), (520, 0.4, 0.07)]);
  for (var k = 0; k < 14; k++) {
    _moden(p, z, 1.04 + 0.22 * z.naechste() * z.naechste(), 0.05, [(3100 + 2600 * z.naechste(), 1.0, 0.09)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.45, samen: 1146), hall: 0.2, nach: 0.5);
}

/// Der erste Tropfen fällt in den Kaffee.
Bus _indenkaffee(KlangZufall z) {
  final p = Float64List(_n(1.6));
  _stoss(p, z, 0.3, 0.04, 0.002, Filter.hoch(2800));
  for (final (ab, f, a) in const [(0.33, 720.0, 0.5), (0.42, 960.0, 0.16)]) {
    var ph = 0.0;
    for (var i = 0; i < _n(0.12); i++) {
      final s = i / musikRate;
      ph += f * (1 + 2.0 * s) / musikRate;
      p[_n(ab) + i] += a * math.sin(zweiPi * ph) * math.min(1, s / 0.002) * math.exp(-s / 0.026);
    }
  }
  // Die Tasse klingt ein klein wenig mit.
  _moden(p, z, 0.33, 0.05, const [(1980, 1, 0.22), (3260, 0.6, 0.14)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.45, samen: 1147), hall: 0.16, nach: 0.4);
}

/// Er haut vor Lachen auf die Theke, dass die Löffel springen.
Bus _loeffelspringen(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (final (t, a) in const [(0.05, 1.0), (0.46, 0.8), (0.86, 0.9)]) {
    _moden(p, z, t, 0.8 * a, const [(82, 1, 0.16), (149, 0.8, 0.12), (310, 0.4, 0.07)]);
    _stoss(p, z, t, 0.5 * a, 0.007, Filter.tief(1300));
    for (var k = 0; k < 9; k++) {
      final f = 2300 + 2900 * z.naechste();
      _moden(p, z, t + 0.02 + 0.19 * z.naechste(), 0.09 * a * (0.4 + 0.6 * z.naechste()), [(f, 1.0, 0.22), (f * 1.62, 0.5, 0.12)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.45, samen: 1148), hall: 0.2, nach: 0.5);
}

/// Franks Schloss: Er legt den Schalter um, und das Licht im Wagen ist aus.
/// Man merkt erst jetzt, wie müde es war.
Bus _wagenlichtaus(KlangZufall z) {
  final p = Float64List(_n(2.0));
  final i1 = _n(0.6);
  for (var i = 0; i < i1; i++) {
    final s = i / musikRate;
    p[i] += 0.012 * (math.sin(zweiPi * 1240 * s) + 0.6 * math.sin(zweiPi * 620 * s)) * weich(s / 0.2);
  }
  _stoss(p, z, 0.6, 0.5, 0.0016, Filter.band(2300, q: 0.9));
  _moden(p, z, 0.6, 0.3, const [(610, 1, 0.04), (1490, 0.8, 0.035), (2750, 0.4, 0.02)]);
  _abkuehlen(p, z, 1.12, 0.03, 3300);
  _abkuehlen(p, z, 1.62, 0.02, 3000);
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.7, samen: 1149), hall: 0.12, nach: 0.3);
}
