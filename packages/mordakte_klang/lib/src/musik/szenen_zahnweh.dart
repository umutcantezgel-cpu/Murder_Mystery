part of 'szenen.dart';

// „Mandelbruck gegen Kaspar Lohmann“: ein Gerichtssaal mit zwölf schwarzen Scheiben, ein Fensterputzer, der sehr viel Zeit
// hat, ein Staatsanwalt mit Zahnweh und jemand in der letzten Reihe, der einen Schal trägt.

/// Der Gerichtssaal von Mandelbruck: Holz bis unter die Decke, kalt, zu groß für das, was darin geschieht.
Raum _mandelsaal(int samen) => Raum.neu(1.15, vor: 0.018, dumpf: 0.55, samen: samen);

/// Ein nasser Lappen auf Glas, von drinnen gehört: ein Wisch, der gegen Ende zu quietschen anfängt.
void _lappt(Float64List p, KlangZufall z, double ab, double lang, double a, double f, {bool quietscht = true}) {
  final nass = Filter.band(1500, q: 0.6), glas = Filter.tief(3000), rau = Wanderer(z, 26);
  var ph = z.naechste();
  for (var i = 0, n = _n(lang); i < n && _n(ab) + i < p.length; i++) {
    final u = i / n, w = rau.schritt();
    ph += f * (0.86 + 0.34 * math.sin(math.pi * u) + 0.025 * w) / musikRate;
    final q = quietscht ? weich((u - 0.25) / 0.12) * weich((0.95 - u) / 0.1) * (0.75 + 0.35 * math.sin(zweiPi * 37 * i / musikRate)) : 0.0;
    final x = 0.34 * nass.schritt(z.rauschen()) * (0.8 + 0.4 * w) + 0.3 * q * (math.sin(zweiPi * ph) + 0.45 * math.sin(2 * zweiPi * ph) + 0.22 * math.sin(3 * zweiPi * ph));
    p[_n(ab) + i] += a * weich(u / 0.12) * weich((1 - u) / 0.12) * glas.schritt(x);
  }
}

/// Da quietscht es: vier Wische, und der Lappen kommt noch einmal in den Eimer.
Bus _lappen(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _lappt(p, z, 0.03, 0.52, 0.8, 1120);
  _lappt(p, z, 0.68, 0.44, 0.7, 960);
  _lappt(p, z, 1.24, 0.6, 0.9, 1240);
  _wusch(p, z, 2.3, 0.34, 0.3, Filter.band(1100, q: 1.2), ein: 0.3);
  _moden(p, z, 2.34, 0.14, const [(410, 1, 0.16), (1130, 0.6, 0.12), (2050, 0.3, 0.07)]);
  for (var k = 0; k < 4; k++) {
    _blubb(p, z, 2.7 + 0.13 * k + 0.04 * z.naechste(), 0.18, 520 + 260 * z.naechste(), 0.018);
  }
  _lappt(p, z, 3.5, 0.72, 0.9, 1080);
  return _raum(p, raum: _mandelsaal(4501), hall: 0.2, nach: 0.8);
}

/// Der Lappen hört kurz auf. Man merkt erst jetzt, dass er die ganze Zeit da war.
Bus _lappenhalt(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _lappt(p, z, 0.03, 0.5, 0.8, 1060);
  _lappt(p, z, 0.66, 0.46, 0.8, 1180);
  _lappt(p, z, 1.26, 0.24, 0.6, 1020);
  return _raum(p, raum: _mandelsaal(4502), hall: 0.22, nach: 0.9);
}

/// Es ist sehr still. Nur der Lappen.
Bus _nurlappen(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (final (t, l, f, a) in const [(0.2, 0.7, 980.0, 0.6), (1.35, 0.62, 1120.0, 0.6), (2.6, 0.74, 940.0, 0.52), (4.1, 0.86, 1060.0, 0.46)]) {
    _lappt(p, z, t, l, a, f);
  }
  return _raum(p, raum: _mandelsaal(4503), hall: 0.4, nach: 1.0);
}

/// Mit dem Spachtel an einer schwierigen Stelle. Dann ein Ohr an der Scheibe.
Bus _scheibekratzt(KlangZufall z) {
  final p = Float64List(_n(3.4)), glas = Filter.tief(3600);
  for (final (t, l, a) in const [(0.03, 0.2, 0.8), (0.3, 0.18, 0.9), (0.55, 0.2, 0.8), (0.86, 0.16, 1.0), (1.1, 0.16, 0.9), (1.33, 0.34, 1.0)]) {
    final k = Filter.band(2700 + 500 * z.naechste(), q: 1.6), rau = Wanderer(z, 60);
    for (var i = 0, n = _n(l); i < n; i++) {
      final u = i / n;
      p[_n(t) + i] += 0.5 * a * weich(u / 0.1) * weich((1 - u) / 0.15) * (0.4 + rau.schritt().abs()) * k.schritt(z.rauschen());
    }
  }
  for (var i = 0; i < p.length; i++) {
    p[i] = glas.schritt(p[i]);
  }
  _stoss(p, z, 2.35, 0.4, 0.02, Filter.tief(320));
  _moden(p, z, 2.35, 0.1, const [(214, 1, 0.12), (533, 0.5, 0.08)]);
  return _raum(p, raum: _mandelsaal(4504), hall: 0.2, nach: 0.8);
}

/// Ziemlich laut, aus der letzten Reihe. Es ist die Heizung.
Bus _heizunggrunzt(KlangZufall z) {
  final p = Float64List(_n(1.4));
  _grunzt(p, z, 0.03, 0.26, 86, 1.0);
  _grunzt(p, z, 0.44, 0.62, 74, 1.1);
  return _raum(p, raum: _mandelsaal(4505), hall: 0.45, nach: 1.1);
}

/// Leise und von hinten: Zustimmung.
Bus _grunztleise(KlangZufall z) {
  final p = Float64List(_n(0.8)), schal = Filter.tief(900);
  _grunzt(p, z, 0.03, 0.42, 78, 0.8);
  for (var i = 0; i < p.length; i++) {
    p[i] = schal.schritt(p[i]);
  }
  return _raum(p, raum: _mandelsaal(4506), hall: 0.5, nach: 0.9);
}

/// Der Zeuge antwortet auf die Frage: kurz, kurz, lang.
Bus _zeugegrunzt(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _grunzt(p, z, 0.03, 0.17, 98, 0.8);
  _grunzt(p, z, 0.34, 0.17, 94, 0.8);
  _grunzt(p, z, 0.72, 0.74, 79, 1.0);
  _wusch(p, z, 1.58, 0.2, 0.2, Filter.band(1300, q: 0.8), ein: 0.3);
  return _raum(p, raum: _mandelsaal(4507), hall: 0.2, nach: 0.7);
}

/// Empört. Es geht hinauf am Ende, wie bei jemandem, der seinen Namen gehört hat. Dann lachen alle.
Bus _grunztempoert(KlangZufall z) {
  final p = Float64List(_n(1.6)), s = Schwinger(), kehle = Filter.band(520, q: 1.2), nase = Filter.band(1500, q: 1.5), rau = Wanderer(z, 50);
  _grunzt(p, z, 0.03, 0.18, 104, 0.9);
  for (var i = 0, n = _n(0.42); i < n; i++) {
    final u = i / n, x = s.saege((112 + 250 * u * u) * (1 + 0.05 * rau.schritt())) * (0.7 + 0.3 * math.sin(zweiPi * 31 * i / musikRate)) + 0.2 * z.rauschen();
    p[_n(0.3) + i] += 0.9 * weich(u / 0.1) * weich((1 - u) / 0.12) * (kehle.schritt(x) + 0.6 * nase.schritt(x));
  }
  final b = Bus(_n(4.4), ring: false)..mische(Probe.mono(p), 0, g: 0.6, lage: 0.35);
  saalLacht(b, z, 0.95, 2.4, leute: 34);
  b.addiere(_mandelsaal(4508).hall(b), 0.35);
  return b..blende(ein: 0.002, aus: 1.0);
}

/// Mehr Leute lachen, als sie wollten. Valentin am längsten.
Bus _valentinlacht(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  saalLacht(b, z, 0.02, 2.3, leute: 38);
  b.mische(gelaechter(z, 128, 6), _n(0.9), g: 0.5, lage: -0.3);
  b.mische(gelaechter(z, 122, 5), _n(2.35), g: 0.55, lage: -0.3);
  b.mische(gelaechter(z, 118, 2), _n(3.75), g: 0.4, lage: -0.3);
  b.addiere(_mandelsaal(4509).hall(b), 0.35);
  return b..blende(ein: 0.002, aus: 0.9);
}

/// Herr Bellini klatscht. Beim dritten Mal merkt er es.
Bus _dreiklatscht(KlangZufall z) {
  final p = Float64List(_n(1.9));
  for (final (t, a) in const [(0.03, 0.8), (0.46, 1.0), (0.92, 0.45)]) {
    _stoss(p, z, t, 0.9 * a, 0.0055, Filter.band(1250, q: 0.9));
    _stoss(p, z, t + 0.004, 0.5 * a, 0.003, Filter.band(2600, q: 0.8));
    _stoss(p, z, t, 0.3 * a, 0.012, Filter.band(420, q: 1));
  }
  return _raum(p, raum: _mandelsaal(4510), hall: 0.4, nach: 1.0);
}

/// Zwölf Leute gehen auf Zehenspitzen hinaus, die Tür schließt sehr vorsichtig, und ein Faden wird ein kleines bisschen straff.
Bus _zahnfaden(KlangZufall z) {
  final b = Bus(_n(7.0), ring: false);
  for (var k = 0; k < 22; k++) {
    final p = Float64List(_n(0.3)), u = k / 21;
    _stoss(p, z, 0.004, 0.3, 0.012, Filter.tief(340));
    _stoss(p, z, 0.03, 0.12, 0.003, Filter.band(1500 + 700 * z.naechste(), q: 0.9));
    if (k % 6 == 4) _ruckt(p, z, 0.02, 0.2, 0.16, 70, 90, 480);
    b.mische(Probe.mono(p), _n(0.05 + 3.3 * u + 0.08 * z.naechste()), g: 0.7 * (1 - 0.5 * u), lage: -0.2 + 0.9 * u);
  }
  final tuer = Float64List(_n(3.0));
  _ruckt(tuer, z, 0.02, 1.0, 0.16, 52, 38, 600);
  _stoss(tuer, z, 1.25, 0.5, 0.012, Filter.tief(300));
  _moden(tuer, z, 1.25, 0.2, const [(128, 1, 0.1), (310, 0.6, 0.07)]);
  _stoss(tuer, z, 1.42, 0.3, 0.002, Filter.band(2600, q: 1.1));
  b.mische(Probe.mono(tuer), _n(3.5), g: 0.8, lage: 0.7);
  // Bindfaden, von einem Zahn zu einer Klinke.
  b.mische(pizzicato(_hz(57), 1.2, 0.4, z), _n(5.35), g: 0.4, lage: 0.35);
  b.mische(pizzicato(_hz(64), 1.2, 0.3, z), _n(5.8), g: 0.36, lage: 0.35);
  b.addiere(_mandelsaal(4511).hall(b), 0.28);
  return b..blende(ein: 0.002, aus: 0.8);
}

/// Die Tür fliegt auf, und zwölf Leute wollen gleichzeitig herein.
Bus _tuerfliegt(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false), p = Float64List(_n(1.0));
  _stoss(p, z, 0.02, 0.4, 0.003, Filter.band(1800, q: 0.8));
  _wusch(p, z, 0.02, 0.14, 0.3, Filter.band(700, q: 0.5), ein: 0.5);
  _stoss(p, z, 0.16, 1.3, 0.03, Filter.tief(280));
  _moden(p, z, 0.16, 0.7, const [(92, 1, 0.24), (187, 0.7, 0.18), (455, 0.35, 0.1), (980, 0.15, 0.05)]);
  b.mische(Probe.mono(p), 0, g: 0.9, lage: 0.6);
  for (var k = 0; k < 26; k++) {
    final q = Float64List(_n(0.25));
    _stoss(q, z, 0.004, 0.7, 0.012, Filter.tief(420));
    _stoss(q, z, 0.012, 0.3, 0.003, Filter.band(1700 + 900 * z.naechste(), q: 0.9));
    b.mische(Probe.mono(q), _n(0.3 + 1.3 * math.pow(z.naechste(), 1.3)), g: 0.3 + 0.3 * z.naechste(), lage: 0.6 - 0.7 * z.naechste());
  }
  b.addiere(_mandelsaal(4512).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// „Plopp.“ Der Faden schnurrt weg, und etwas sehr Kleines hüpft über die Dielen.
Bus _zahnplopp(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _blubb(p, z, 0.03, 1.0, 420, 0.028);
  _stoss(p, z, 0.03, 0.5, 0.0025, Filter.band(900, q: 0.8));
  _wusch(p, z, 0.06, 0.3, 0.1, Filter.band(3200, q: 1.0), ein: 0.1);
  var t = 0.55;
  for (var k = 0; k < 9; k++) {
    final a = math.pow(0.76, k).toDouble();
    _stoss(p, z, t, 0.4 * a, 0.0012, Filter.band(3300, q: 1.0));
    _moden(p, z, t, 0.26 * a, [(1860 + 40.0 * k, 1, 0.022), (640, 0.5, 0.03)]);
    t += 0.24 * math.pow(0.77, k);
  }
  return _raum(p, raum: _mandelsaal(4513), hall: 0.3, nach: 0.9);
}

/// Der letzte Streifen Ruß läuft die letzte Scheibe hinunter, und auf einmal ist der Saal voller Sonne.
Bus _letztescheibe(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false), p = Float64List(_n(3.0));
  _lappt(p, z, 0.03, 0.95, 0.8, 1010);
  _rinnt(p, z, 0.9, 1.7, 0.3, f: 1.5);
  b.mische(Probe.mono(p), 0, g: 0.8, lage: -0.3);
  // Licht hat keinen Ton. Es klingt aber so.
  for (final (k, (t, m)) in const [(1.5, 62), (1.62, 69), (1.74, 74), (1.88, 78), (2.04, 81), (2.24, 86), (2.5, 90)].indexed) {
    b.mische(celesta(_hz(m), 2.8, 0.42 - 0.02 * k, z), _n(t), g: 0.4, lage: -0.6 + 0.2 * k);
    if (k < 4) b.mische(gedaempfteStreicher(_hz(m), 3.4, 0.34, z), _n(1.5 + 0.06 * k), g: 0.3, lage: -0.3 + 0.2 * k);
  }
  b.addiere(_mandelsaal(4514).hall(b), 0.4);
  return b..blende(ein: 0.002, aus: 1.4);
}

/// Der Faden wird straff: Er knarzt an der Klinke, wird höher, und dann schwingt er. Niemand im Saal sagt etwas.
Bus _fadenstraff(KlangZufall z) {
  final p = Float64List(_n(1.5));
  final harz = Filter.band(620, q: 2.2), holz = Filter.tief(1500);
  var ph = 0.0;
  for (var i = 0, n = _n(0.62); i < n; i++) {
    final u = i / n, f = 38 + 74 * u * u;
    ph += f / musikRate;
    final zahn = ph - ph.floorToDouble();
    p[_n(0.02) + i] += 0.5 * holz.schritt(harz.schritt((zahn < 0.12 ? 1 - zahn / 0.12 : 0) + 0.12 * z.rauschen())) * weich(u / 0.1) * weich((1 - u) / 0.08) * (0.5 + 0.5 * u);
  }
  final b = Bus(p.length, ring: false)..mische(Probe.mono(p), 0, lage: 0.2);
  b.mische(pizzicato(_hz(76), 0.9, 0.5, z), _n(0.63), g: 0.5, lage: 0.25);
  b.mische(pizzicato(_hz(83), 0.8, 0.25, z), _n(0.66), g: 0.24, lage: 0.3);
  b.addiere(_mandelsaal(4515).hall(b), 0.22);
  return b..blende(ein: 0.002, aus: 0.4);
}
