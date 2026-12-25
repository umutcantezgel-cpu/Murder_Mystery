part of 'szenen.dart';

// Acht Säle, in denen verhandelt wird: einer mit Ventilator, einer mit vier Eimern, einer
// ohne Heizung und einer im Keller unter einem Weihnachtsmarkt.

/// Ein Gerichtssaal: Holz an den Wänden, hohe Fenster, niemand hat an den Klang gedacht.
Raum _gericht(int samen) => Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: samen);

/// Zwölf Stühle, nacheinander und nicht ganz gleich eilig.
void _alleStuehle(Bus b, KlangZufall z, double ab, double dauer, {int zahl = 12, double g = 1}) {
  for (var k = 0; k < zahl; k++) {
    final p = Float64List(_n(0.6));
    _stuhlknarrt(p, z, 0.01, 0.10 + 0.12 * z.naechste(), 240 + 260 * z.naechste(), 0.3 + 0.25 * z.naechste());
    _stoss(p, z, 0.05 + 0.2 * z.naechste(), 0.3, 0.005, Filter.band(300 + 300 * z.naechste(), q: 0.8));
    b.mische(Probe.mono(p), _n(ab + dauer * (k + 0.8 * z.naechste()) / zahl), g: g, lage: 0.8 * z.rauschen());
  }
}

/// Jemand hustet: Erst springt die Kehle auf, dann ist fast nur noch Luft da.
Float64List _hustet(KlangZufall z, double f, double a) {
  final p = Float64List(_n(0.75));
  for (final (ab, dauer, h) in [(0.01, 0.17, 1.0), if (z.naechste() < 0.7) (0.3, 0.14, 0.7)]) {
    final s0 = Schwinger(z.naechste()), hals = [Filter.band(4.2 * f, q: 2.0), Filter.band(8.6 * f, q: 2.2)], rau = Wanderer(z, 120);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer;
      final q = 0.5 * s0.saege(f * (1 - 0.3 * u)) * (0.35 + 0.65 * rau.schritt().abs()) + z.rauschen() * (math.exp(-s / 0.018) + 0.5 * (1 - u));
      p[_n(ab) + i] += a * h * weich(s / 0.003) * weich((1 - u) / 0.3) * (hals[0].schritt(q) + 0.8 * hals[1].schritt(q));
    }
  }
  return p;
}

/// Der Ventilator dreht sich einmal ganz herum. Die Fliegen fahren mit.
Bus _ventilator(KlangZufall z) {
  const lang = 4.6, runde = 2.1;
  final p = Float64List(_n(lang)), luft = Filter.band(420, q: 0.8), brumm = Schwinger(0);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, blatt = math.pow(math.max(0, math.sin(zweiPi * 2 * s / runde)).toDouble(), 2.4), rand = weich(s / 0.5) * weich((lang - s) / 0.9);
    p[i] = rand * (luft.schritt(z.rauschen()) * (0.10 + 0.55 * blatt) + 0.004 * brumm.sinus(100));
  }
  for (var t = 0.72; t < lang - 0.8; t += runde) {
    // Das Lager war einmal geölt. Es erinnert sich daran.
    _angel(p, z, t, 0.42, 0.10, 610, 700, ruck: 21);
    _moden(p, z, t + 0.55, 0.08, const [(340, 1, 0.05), (905, 0.6, 0.03)]);
  }
  return _raum(p, raum: _gericht(4101), hall: 0.3, nach: 0.8);
}

/// Ein ganzer Verein klatscht, mit Handschuhen.
Bus _handschuhbeifall(KlangZufall z) {
  final b = Bus(_n(3.6), ring: false);
  for (var k = 0; k < 16; k++) {
    final p = Float64List(_n(3.4)), takt = 0.2 + 0.1 * z.naechste(), hoehe = 190 + 170 * z.naechste(), ende = 3.2 - 1.1 * z.naechste();
    for (var t = 0.02 + 0.5 * z.naechste(); t < ende; t += takt * (0.92 + 0.16 * z.naechste())) {
      final a = weich((ende - t) / 0.7);
      _stoss(p, z, t, 0.8 * a, 0.012, Filter.band(hoehe, q: 0.7));
      _wusch(p, z, t, 0.05, 0.05 * a, Filter.band(1500, q: 0.6), ein: 0.2);
    }
    b.mische(Probe.mono(p), 0, g: 0.5 * (0.4 + 0.6 * z.naechste()), lage: 0.9 * z.rauschen());
  }
  b.addiere(_gericht(4102).hall(b), 0.3);
  return b..blende(ein: 0.002, aus: 0.5);
}

/// Tick, tick, dann ein Hüpfer. Das hat jemand mit guten Ohren gemacht.
Bus _tickhuepfer(KlangZufall z) {
  final p = Float64List(_n(4.0));
  void tick(double t, bool hoch) {
    _stoss(p, z, t, 0.5, 0.0014, Filter.band(hoch ? 3300 : 2600, q: 0.9));
    _moden(p, z, t, 0.3, [(hoch ? 1480 : 1190, 1, 0.035), (3100, 0.4, 0.018), (420, 0.5, 0.04)]);
  }

  for (var k = 0; k < 4; k++) {
    tick(0.35 + 0.5 * k, k.isEven);
  }
  // Hier fehlt etwas: Der nächste Schlag kommt zu früh, und es ist derselbe noch einmal.
  _stoss(p, z, 2.0, 0.18, 0.0008, Filter.band(1700, q: 0.8));
  for (var k = 0; k < 3; k++) {
    tick(2.08 + 0.5 * k, k.isOdd);
  }
  final eng = [Filter.hoch(300), Filter.tief(3900, q: 0.7)];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = eng[1].schritt(eng[0].schritt(p[i])) + 0.012 * z.rauschen() * weich(s / 0.05) * weich((3.9 - s) / 0.1) * (s > 1.995 && s < 2.004 ? 0 : 1);
  }
  _stoss(p, z, 0.01, 0.3, 0.003, Filter.band(1500, q: 0.8));
  _stoss(p, z, 3.88, 0.34, 0.003, Filter.band(1200, q: 0.8));
  return _raum(p, raum: _gericht(4103), hall: 0.16, nach: 0.6);
}

/// Der Richter klopft. Zweimal reicht.
Bus _richterklopft(KlangZufall z) {
  final p = Float64List(_n(1.4));
  _hammerschlag(p, z, 0.02, 1.0);
  _hammerschlag(p, z, 0.42, 1.2);
  return _raum(p, raum: _gericht(4104), hall: 0.4, nach: 1.3);
}

/// Sie klopft so leise, dass man es kaum hört.
Bus _hammerleise(KlangZufall z) {
  final p = Float64List(_n(1.0));
  _moden(p, z, 0.04, 0.3, const [(420, 1, 0.05), (980, 0.35, 0.03), (185, 0.8, 0.06)]);
  _stoffreibt(p, z, 0.4, 0.4, 0.05, f: 800);
  return _raum(p, raum: _gericht(4105), hall: 0.45, nach: 1.0);
}

/// Eine Mappe klappt zu, genau wie ein Hammer. Alle stehen auf.
Bus _mappezu(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _wusch(p, z, 0.02, 0.12, 0.12, Filter.band(1500, q: 0.6), ein: 0.8);
  _stoss(p, z, 0.14, 1.1, 0.006, Filter.band(620, q: 0.6));
  _moden(p, z, 0.14, 0.6, const [(210, 1, 0.07), (530, 0.7, 0.04), (1240, 0.4, 0.02)]);
  final b = Bus(_n(4.0), ring: false)..mische(Probe.mono(p), 0);
  _alleStuehle(b, z, 0.95, 1.7, g: 0.6);
  b.addiere(_gericht(4106).hall(b), 0.36);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Es regnet durchs Glasdach in vier Eimer. Grundton, Terz, große Septime, Quinte: Man kann es nicht überhören, wenn man es einmal gehört hat.
Bus _viereimer(KlangZufall z) {
  final p = Float64List(_n(5.2)), dach = Filter.band(2800, q: 0.5);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = 0.03 * dach.schritt(z.rauschen()) * weich(s / 0.6) * weich((5.2 - s) / 1.0);
  }
  for (final (k, f) in const [311.1, 370.0, 587.3, 466.2, 311.1, 370.0, 587.3].indexed) {
    _plitscht(p, z, 0.35 + 0.58 * k + 0.012 * z.rauschen(), f, k.isEven ? 0.5 : 0.42);
  }
  return _raum(p, raum: _gericht(4107), hall: 0.5, nach: 1.4);
}

/// Es tropft nur noch in einen Eimer.
Bus _eineimer(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _plitscht(p, z, 0.3, 466.2, 0.5);
  _plitscht(p, z, 1.9, 466.2, 0.42);
  return _raum(p, raum: _gericht(4108), hall: 0.55, nach: 1.4);
}

/// Der Regen ist auf einmal sehr laut.
Bus _regenlaut(KlangZufall z) {
  const lang = 4.4;
  final p = Float64List(_n(lang)), tief = Filter.band(900, q: 0.5), hoch = Filter.band(4200, q: 0.5);
  double guss(double s) => (0.25 + 0.75 * weich((s - 0.3) / 1.0)) * weich(s / 0.3) * weich((lang - s) / 1.2);
  for (var i = 0; i < p.length; i++) {
    final x = z.rauschen();
    p[i] = guss(i / musikRate) * (0.10 * tief.schritt(x) + 0.13 * hoch.schritt(x));
  }
  for (var k = 0; k < 700; k++) {
    final t = (lang - 0.2) * z.naechste(), f = 2100 + 3600 * z.naechste();
    _moden(p, z, t, 0.13 * guss(t) * math.pow(z.naechste(), 2), [(f, 1, 0.012), (f * 0.31, 0.6, 0.02)]);
  }
  return _raum(p, raum: _gericht(4109), hall: 0.4, nach: 1.0);
}

/// „Pling“, in vier Taschen gleichzeitig. Fast.
Bus _vierpling(KlangZufall z) {
  final b = Bus(_n(1.6), ring: false);
  for (final (ab, f, lage, dumpf) in const [(0.02, 1318.5, -0.6, 2600.0), (0.05, 1396.9, 0.5, 1700.0), (0.075, 1174.7, -0.15, 3600.0), (0.13, 1318.5, 0.8, 1300.0)]) {
    final p = Float64List(_n(1.0)), stoff = Filter.tief(dumpf, q: 0.6);
    _moden(p, z, 0.01, 0.3, [(f, 1, 0.3), (2 * f, 0.3, 0.16), (3 * f, 0.1, 0.08)]);
    _moden(p, z, 0.13, 0.34, [(1.5 * f, 1, 0.45), (3 * f, 0.24, 0.2)]);
    // Und eins davon brummt auf einem Schlüsselbund.
    for (var t = 0.0; lage > 0.7 && t < 0.4; t += 1 / 150) {
      _moden(p, z, 0.05 + t, 0.07, const [(300, 1, 0.006), (2900, 0.5, 0.004)]);
    }
    for (var i = 0; i < p.length; i++) {
      p[i] = stoff.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.8, lage: lage);
  }
  b.addiere(_gericht(4110).hall(b), 0.28);
  return b..blende(ein: 0.001, aus: 0.4);
}

/// „Pling“, in einem leeren Keller. Es ist niemand mehr da.
Bus _einpling(KlangZufall z) {
  final p = Float64List(_n(1.2)), weit = Filter.tief(2300, q: 0.6);
  _moden(p, z, 0.2, 0.3, const [(1318.5, 1, 0.32), (2637, 0.3, 0.16)]);
  _moden(p, z, 0.32, 0.34, const [(1975.5, 1, 0.5), (3951, 0.24, 0.2)]);
  for (var i = 0; i < p.length; i++) {
    p[i] = weit.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(3.0, vor: 0.05, dumpf: 0.6, samen: 4111), hall: 1.1, nach: 2.4);
}

/// Es dauert. Es hat Tasten.
Bus _tastentelefon(KlangZufall z) {
  final p = Float64List(_n(3.4));
  var t = 0.05;
  for (final zahl in const [2, 1, 3, 3, 1, 4, 2]) {
    for (var k = 0; k < zahl; k++) {
      _stoss(p, z, t, 0.5, 0.0016, Filter.band(2100, q: 0.9));
      _moden(p, z, t + 0.002, 0.2, const [(640, 1, 0.012), (1720, 0.6, 0.008)]);
      _stoss(p, z, t + 0.055, 0.22, 0.0012, Filter.band(3000, q: 0.9));
      t += 0.115 + 0.02 * z.naechste();
    }
    t += 0.13 + 0.14 * z.naechste();
  }
  return _raum(p, raum: _gericht(4112), hall: 0.12, nach: 0.5);
}

/// Im Flur klingelt leise ein Telefon. Beim zweiten Mal geht jemand hin.
Bus _flurtelefon(KlangZufall z) {
  final p = Float64List(_n(3.8)), tuer = [Filter.tief(1500, q: 0.6), Filter.tief(2100, q: 0.6)];
  _weckerglocke(p, z, 0.05, 0.9, 0.2);
  _weckerglocke(p, z, 1.75, 0.55, 0.2);
  _moden(p, z, 2.42, 0.6, const [(520, 1, 0.03), (1340, 0.6, 0.02)]);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuer[1].schritt(tuer[0].schritt(p[i]));
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.04, dumpf: 0.6, samen: 4113), hall: 0.8, nach: 1.2);
}

/// Hundert Leute hören auf zu husten.
Bus _hustenweg(KlangZufall z) {
  final b = Bus(_n(4.4), ring: false);
  saalRedet(b, z, 0, 1.9, leute: 12, g: 0.7);
  for (var k = 0; k < 26; k++) {
    b.mische(Probe.mono(_hustet(z, z.naechste() < 0.5 ? 130 + 40 * z.naechste() : 210 + 70 * z.naechste(), 1)), _n(0.05 + 1.75 * z.naechste()), g: 0.12 + 0.3 * math.pow(z.naechste(), 2), lage: 0.95 * z.rauschen());
  }
  // Einer hat es nicht gleich gemerkt.
  b.mische(Probe.mono(_hustet(z, 150, 0.8)), _n(2.75), g: 0.2, lage: -0.6);
  b.addiere(_gericht(4114).hall(b), 0.4);
  return b..blende(ein: 0.25, aus: 0.7);
}

/// Hinten hustet jemand. Es ist keine Krankheit.
Bus _einerhustet(KlangZufall z) {
  final b = Bus(_n(1.3), ring: false)..mische(Probe.mono(_hustet(z, 138, 1)), _n(0.03), g: 0.6, lage: -0.5);
  return _imSaal(b, hall: 0.7, aus: 0.9, samen: 4115);
}

/// Eine Eichentür, sechshundert Jahre alt, frisch in den Angeln. Ganz am Schluss quietscht sie, weil sie es so gewohnt ist.
Bus _eichentuer(KlangZufall z) {
  final p = Float64List(_n(3.8));
  _knarzt(p, z, 0.05, 1.9, 22, 0.42, f: 230);
  _wusch(p, z, 0.2, 2.2, 0.10, Filter.band(520, q: 0.5), ein: 0.6);
  _angel(p, z, 2.35, 0.5, 0.42, 720, 1090, ruck: 30);
  _stoss(p, z, 2.95, 0.6, 0.012, Filter.tief(420));
  _moden(p, z, 2.95, 0.3, const [(92, 1, 0.14), (188, 0.6, 0.08)]);
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.55, samen: 4116), hall: 0.4, nach: 1.2);
}

/// Sie summt einen Ton, ohne es zu merken. Es ist der, der im Chor immer fehlt.
Bus _einensumm(KlangZufall z) => _raum(_stimme(z, const [(66, 4.0, 'm')], 0.55, tuer: 1700), raum: _gericht(4117), hall: 0.45, nach: 1.2);

/// Draußen im Wagen hört das Summen auf, mitten im dritten Ton.
Bus _summtab(KlangZufall z) {
  final p = _stimme(z, const [(60, 1.4, 'm'), (69, 1.4, 'm'), (65, 2.0, 'm')], 0.42, tuer: 1100), ab = _n(1.55);
  for (var i = ab; i < p.length; i++) {
    p[i] *= weich(1 - (i - ab) / _n(0.05));
  }
  return _raum(p, raum: _gericht(4118), hall: 0.35, nach: 0.8);
}

/// Der Wagen fährt ab. Jemand summt darin, und es sind vier Töne.
Bus _wagensummt(KlangZufall z) {
  final p = Float64List(_n(6.4)), stimme = _stimme(z, const [(60, 1.3, 'm'), (69, 1.3, 'm'), (65, 1.3, 'm'), (64, 3.0, 'm')], 0.44, tuer: 1200);
  _diesel(p, z, 0.05, 6.2, (s) => 11 + 9 * weich((s - 0.8) / 3.5), (s) => 1.3 * weich(s / 0.3) * (1 - 0.85 * weich((s - 2.2) / 3.8)));
  for (var i = 0; i < stimme.length && _n(1.0) + i < p.length; i++) {
    p[_n(1.0) + i] += 0.8 * stimme[i] * (1 - 0.7 * weich(i / _n(3.6)));
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.03, dumpf: 0.6, samen: 4119), hall: 0.25, nach: 0.8);
}

/// Zwölf Gläser Tee auf einem Tablett, das kurz stehen bleibt.
Bus _teeglaeser(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (var k = 0; k < 26; k++) {
    final t = 0.04 + 1.7 * math.pow(z.naechste(), 1.6), f = 2300 + 1500 * z.naechste(), a = 0.24 * (1 - t / 2.1);
    _moden(p, z, t, a, [(f, 1, 0.09), (f * 2.63, 0.5, 0.05), (f * 4.4, 0.2, 0.03)]);
  }
  _moden(p, z, 0.03, 0.2, const [(760, 1, 0.2), (1530, 0.6, 0.16), (2870, 0.3, 0.1)]);
  return _raum(p, raum: _gericht(4120), hall: 0.3, nach: 0.8);
}

/// Karteikarten, eine nach der anderen, und dann noch einmal von vorn.
Bus _kartenblaettern(KlangZufall z) {
  final p = Float64List(_n(3.0));
  var t = 0.05;
  for (var k = 0; k < 13; k++) {
    _wusch(p, z, t, 0.05, 0.3, Filter.band(2700 + 700 * z.naechste(), q: 0.7), ein: 0.7);
    _stoss(p, z, t + 0.05, 0.32, 0.0025, Filter.band(1300 + 500 * z.naechste(), q: 0.8));
    t += k == 8 ? 0.55 : 0.12 + 0.07 * z.naechste();
  }
  return _raum(p, raum: _gericht(4121), hall: 0.18, nach: 0.5);
}

/// Er blättert lange. Es ist wirklich nicht verboten.
Bus _langeblaettern(KlangZufall z) {
  final p = Float64List(_n(5.6));
  _stoss(p, z, 0.04, 0.8, 0.013, Filter.tief(480));
  for (final t in const [0.5, 1.15, 1.6, 2.35, 3.0, 3.35, 4.3]) {
    _wusch(p, z, t, 0.34 + 0.12 * z.naechste(), 0.22, Filter.band(1900 + 900 * z.naechste(), q: 0.5), ein: 0.6);
    _knistert(p, z, t + 0.05, 0.3, 40, 0.12);
  }
  return _raum(p, raum: _gericht(4122), hall: 0.26, nach: 0.7);
}

/// Drei Uhren werden umgedreht. Jetzt ticken sie in den Tisch hinein.
Bus _dreiuhrenum(KlangZufall z) {
  final p = Float64List(_n(4.0));
  for (var k = 0; k < 3; k++) {
    final um = 0.7 + 0.55 * k, takt = const [0.2, 0.25, 0.1667][k], f = const [2300.0, 1900.0, 2800.0][k];
    for (var t = 0.03 + 0.05 * k; t < 3.7; t += takt) {
      final a = t < um ? 0.16 : 0.10 * weich((3.8 - t) / 1.2);
      t < um
          ? _moden(p, z, t, a, [(f, 1, 0.02), (2.2 * f, 0.5, 0.01)])
          : _moden(p, z, t, a, [(f * 0.36, 1, 0.022), (240, 0.8, 0.03)]);
    }
    _moden(p, z, um, 0.3, const [(480, 1, 0.035), (1350, 0.7, 0.025), (3300, 0.4, 0.015)]);
  }
  return _raum(p, raum: _gericht(4123), hall: 0.2, nach: 0.6);
}

/// Einmal mit den Knöcheln gegen die Kamera. „Doch.“
Bus _kameraklopft(KlangZufall z) {
  final p = Float64List(_n(0.8));
  _stoss(p, z, 0.03, 0.6, 0.003, Filter.band(1100, q: 0.7));
  _moden(p, z, 0.03, 0.5, const [(260, 1, 0.09), (690, 0.7, 0.12), (1480, 0.35, 0.08), (2950, 0.15, 0.05)]);
  return _raum(p, raum: _gericht(4124), hall: 0.3, nach: 0.9);
}

/// Hinter der Glasscheibe rücken Stühle.
Bus _zwoelfstuehle(KlangZufall z) {
  final b = Bus(_n(2.8), ring: false);
  _alleStuehle(b, z, 0.02, 2.0);
  final scheibe = [Filter.tief(1900, q: 0.6), Filter.tief(1900, q: 0.6)];
  for (var i = 0; i < b.n; i++) {
    b.l[i] = scheibe[0].schritt(b.l[i]);
    b.r[i] = scheibe[1].schritt(b.r[i]);
  }
  b.addiere(_gericht(4125).hall(b), 0.36);
  return b..blende(ein: 0.002, aus: 0.6);
}

/// Aus Verlegenheit klatschen ein paar und hören gleich wieder auf.
Bus _kurzbeifall(KlangZufall z) {
  final b = Bus(_n(2.2), ring: false);
  saalKlatscht(b, z, 0.02, 1.5, leute: 5, g: 1.3, an: 0.5, aus: 0.9);
  return _imSaal(b, hall: 0.6, aus: 0.8, samen: 4126);
}

/// Es knistert, eine Uhr tickt, irgendwo ist Winter. Und dann holt jemand Luft, so tief, wie man es mit sieben kann.
Bus _wintertonband(KlangZufall z) {
  final p = Float64List(_n(4.4)), mund = [Filter.band(1900, q: 1.1), Filter.band(3300, q: 1.0)];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = (s - 3.0) / 1.15;
    p[i] = 0.010 * z.rauschen() * weich(s / 0.05) * weich((4.35 - s) / 0.1);
    if (u > 0 && u < 1) {
      final x = z.rauschen();
      p[i] += 0.5 * (mund[0].schritt(x) + 0.7 * mund[1].schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 1.5)), 1.2);
    }
  }
  _stoss(p, z, 0.01, 0.4, 0.003, Filter.band(1500, q: 0.8));
  _knistert(p, z, 0.05, 4.2, 9, 0.16);
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 0.45 + 0.5 * k, 0.09, [(k.isEven ? 1750 : 1460, 1, 0.03), (520, 0.8, 0.05)]);
  }
  final eng = [Filter.hoch(260), Filter.tief(3600, q: 0.7)];
  for (var i = 0; i < p.length; i++) {
    p[i] = eng[1].schritt(eng[0].schritt(p[i]));
  }
  return _raum(p, raum: _gericht(4127), hall: 0.12, nach: 0.4);
}

/// Der Gerichtsdiener summt das Lied aus dem Zug und hört auf, als alle ihn ansehen: genau auf dem Ton vor dem Ende.
Bus _dienersummt(KlangZufall z) => _raum(_stimme(z, const [(52, 1, 'm'), (55, 1, 'm'), (63, 1.7, 'm')], 0.56, tuer: 1500), raum: _gericht(4128), hall: 0.45, nach: 1.0);

/// Die Präsidentin nickt, und er summt zu Ende.
Bus _dienerzuende(KlangZufall z) =>
    _raum(_stimme(z, const [(63, 1.0, 'm'), (64, 0.6, 'm'), (59, 2.6, 'm'), (52, 3.4, 'm')], 0.56, tuer: 1500), raum: _gericht(4129), hall: 0.45, nach: 1.4);

/// Auf der Treppe draußen singen sie alle. Der Hund auch.
Bus _treppensingt(KlangZufall z) {
  final b = Bus(_n(8.4), ring: false);
  const lied = [(64, 1.0, 'a'), (67, 1.0, 'o'), (75, 1.5, 'a'), (76, 0.5, 'a'), (71, 3.0, 'o'), (72, 0.5, 'a'), (71, 0.5, 'a'), (69, 0.5, 'o'), (67, 0.5, 'a'), (66, 1.0, 'a'), (69, 1.0, 'o'), (64, 3.6, 'a')];
  for (final (hoch, lage, g, ab) in const [(-12, -0.6, 0.9, 0.0), (-12, 0.35, 0.8, 0.05), (0, 0.7, 0.55, 0.03), (0, -0.2, 0.5, 0.08), (-24, 0.1, 0.8, 0.06)]) {
    b.mische(Probe.mono(_stimme(z, [for (final (m, d, v) in lied) (m + hoch, d, v)], 0.5, tuer: 2300)), _n(0.03 + ab), g: g, lage: lage);
  }
  final hund = Float64List(_n(2.0));
  _hundelaut(hund, z, 0.05, 1.5, 0.5, (u) => 420 + 190 * math.sin(math.pi * math.min(1, u * 1.2)), rau: 0.15, mund: 900);
  b.mische(Probe.mono(hund), _n(5.6), g: 0.5, lage: 0.5);
  b.addiere(Raum.neu(0.9, vor: 0.04, dumpf: 0.5, samen: 4130).hall(b), 0.3);
  return b..blende(ein: 0.005, aus: 1.2);
}

/// Eine kleine Münze fällt auf Dielen, rollt unter eine Bank und überlegt es sich dort noch lange.
Bus _muenzerollt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  void klang(double t, double a) {
    _moden(p, z, t, 0.3 * a, const [(4150, 1, 0.12), (6420, 0.7, 0.08), (9100, 0.4, 0.05)]);
    _moden(p, z, t, 0.2 * a, const [(310, 1, 0.03), (720, 0.6, 0.02)]);
  }

  for (final (t, a) in const [(0.02, 1.0), (0.24, 0.6), (0.38, 0.4)]) {
    klang(t, a);
  }
  final roll = Filter.band(2600, q: 1.4);
  for (var i = _n(0.45); i < _n(1.95); i++) {
    final s = i / musikRate - 0.45;
    p[i] += 0.10 * roll.schritt(z.rauschen()) * weich(s / 0.05) * weich((1.5 - s) / 0.4) * (0.6 + 0.4 * math.sin(zweiPi * (9 - 2.5 * s) * s));
  }
  var t = 1.9;
  for (var schritt = 0.1; schritt > 0.016 && t < 3.3; schritt *= 0.94) {
    klang(t, 0.2 * (0.7 + 0.3 * z.naechste()));
    t += schritt;
  }
  return _raum(p, raum: _gericht(4131), hall: 0.3, nach: 0.7);
}

/// Er legt eine Münze auf den Tisch und schiebt sie ein Stück.
Bus _muenzelegt(KlangZufall z) {
  final p = Float64List(_n(1.1));
  _moden(p, z, 0.03, 0.34, const [(3900, 1, 0.06), (6100, 0.6, 0.04), (420, 0.9, 0.04)]);
  _moden(p, z, 0.10, 0.12, const [(3900, 1, 0.04), (420, 0.8, 0.03)]);
  _wusch(p, z, 0.42, 0.4, 0.14, Filter.band(3100, q: 1.2), ein: 0.4);
  return _raum(p, raum: _gericht(4132), hall: 0.24, nach: 0.6);
}
