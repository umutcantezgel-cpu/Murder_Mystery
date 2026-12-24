part of 'szenen.dart';

// Das Bild ohne Rand: ein Eimer mit Talent, neununddreißig Uhren, ein Lachen, das
// dreiundvierzig Jahre lang nicht benutzt wurde, und ein Hund mit einer Kette Würste.

/// Saal vier: Parkett, zwölf Klappstühle und oben ein Loch.
Raum _bildersaal(int samen) => Raum.neu(1.7, vor: 0.018, dumpf: 0.55, samen: samen);

/// Die Halle mit den Schachbrettfliesen.
Raum _museumshalle(int samen) => Raum.neu(2.5, vor: 0.028, dumpf: 0.5, samen: samen);

/// „Plitsch“ in einem Eimer, in dem schon etwas steht.
void _plitscht(Float64List p, KlangZufall z, double t, double f, double a) {
  var ph = 0.0;
  for (var i = 0; i < _n(0.4) && _n(t) + i < p.length; i++) {
    final s = i / musikRate;
    if (s < 0.004) p[_n(t) + i] += 0.35 * a * z.rauschen() * (1 - s / 0.004);
    if (s > 0.016) {
      final u = s - 0.016;
      ph += f * (1 + 0.5 * (1 - math.exp(-u / 0.028))) / musikRate;
      p[_n(t) + i] += a * math.sin(zweiPi * ph) * math.exp(-u / 0.07) * weich(u / 0.002);
    }
  }
  _moden(p, z, t + 0.02, 0.16 * a, [(1.5 * f, 1, 0.5), (2.76 * f, 0.6, 0.34), (5.4 * f, 0.3, 0.16)]);
}

/// Ein Blecheimer, der einen Stoß bekommt.
void _eimerblech(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.35 * a, 0.004, Filter.band(1900, q: 0.7));
  _moden(p, z, t, 0.36 * a, [(312 * f, 1, 0.22), (547 * f, 0.8, 0.28), (1130 * f, 0.6, 0.2), (2060 * f, 0.4, 0.13), (3480 * f, 0.2, 0.07)]);
}

/// Schuhe auf Parkett oder Fliesen, die jemand Bestimmtem gehören.
void _absaetze(Float64List p, KlangZufall z, double ab, int zahl, double takt, double a, {double f = 1250, double wird = 0}) {
  var t = ab;
  for (var k = 0; k < zahl; k++) {
    final h = a * (0.85 + 0.3 * z.naechste());
    _moden(p, z, t, 0.3 * h, [(158, 1, 0.06), (f, 0.55, 0.022), (2.3 * f, 0.25, 0.012)]);
    _stoss(p, z, t, 0.2 * h, 0.003, Filter.band(2100, q: 0.7));
    t += takt * (1 + wird * k / zahl) + 0.012 * z.rauschen();
  }
}

/// Eine Feder schreibt: [striche] kurze Züge über Papier.
void _federzug(Float64List p, KlangZufall z, double ab, double lang, double a, {double hoch = 3800}) {
  final f = Filter.band(hoch, q: 2.0), h = Filter.band(1500, q: 1.6), w = 6 + 4 * z.naechste(), korn = Filter.tief(900);
  for (var i = 0; i < _n(lang) && _n(ab) + i < p.length; i++) {
    // Papier hat Fasern: Die Spitze springt von einer zur nächsten.
    final s = i / musikRate, u = s / lang, x = z.rauschen() * (0.15 + 5 * korn.schritt(z.naechste() < 0.02 ? 6 : 0).abs());
    p[_n(ab) + i] += 1.5 * a * (f.schritt(x) + 0.5 * h.schritt(x)) * math.pow(math.sin(zweiPi * w * s).abs(), 1.5) * math.pow(math.sin(math.pi * u), 0.4);
  }
}

/// Ein Blatt vom Block, sauber abgerissen.
void _reisstab(Float64List p, KlangZufall z, double ab, double lang, double a) {
  final f = Filter.band(2900, q: 0.7);
  for (var i = 0; i < _n(lang) && _n(ab) + i < p.length; i++) {
    final u = i / _n(lang), x = z.rauschen() * (z.naechste() < 0.2 + 0.3 * u ? 2.2 : 0.25);
    p[_n(ab) + i] += a * f.schritt(x) * weich(u / 0.06) * weich((1 - u) / 0.05) * (0.6 + 0.6 * u);
  }
}

/// Das Dach lässt etwas fallen.
Bus _dachpfanne(KlangZufall z) {
  final p = Float64List(_n(3.6));
  // Erst rutscht sie, dann überlegt sie, dann fällt sie.
  for (var t = 0.05; t < 0.95; t += 0.018 + 0.02 * z.naechste()) {
    _moden(p, z, t, 0.1 * weich(t / 0.5), [(1240 + 200 * z.naechste(), 1, 0.03), (2600, 0.6, 0.02), (610, 0.5, 0.03)]);
  }
  _stoss(p, z, 1.62, 1.0, 0.014, Filter.band(700, q: 0.5));
  for (var k = 0; k < 11; k++) {
    final t = 1.62 + 0.7 * math.pow(z.naechste(), 2), f = 900 + 1900 * z.naechste();
    _moden(p, z, t, 0.3 * math.exp(-1.6 * (t - 1.62)), [(f, 1, 0.06), (2.3 * f, 0.5, 0.035), (0.5 * f, 0.4, 0.05)]);
  }
  _plitscht(p, z, 2.75, 587, 0.5);
  return _raum(p, raum: _bildersaal(4001), hall: 0.45, nach: 1.2);
}

/// In der Halle fällt ein Eimer um. Er nimmt sich Zeit dafür.
Bus _eimerfaellt(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _eimerblech(p, z, 0.04, 1.0);
  _platscht(p, z, 0.16, 0.7);
  _eimerblech(p, z, 0.34, 0.7, f: 1.05);
  // Er rollt im Kreis, und der Henkel zählt mit.
  var t = 0.7, takt = 0.34;
  for (var k = 0; k < 11; k++) {
    _eimerblech(p, z, t, 0.34 * math.exp(-0.1 * k), f: 1 + 0.04 * (k % 3));
    _moden(p, z, t + 0.07, 0.08, const [(2900, 1, 0.05), (4300, 0.6, 0.03)]);
    t += takt;
    takt *= 0.88;
  }
  _wusch(p, z, 0.3, 1.6, 0.2, Filter.band(1500, q: 0.5), ein: 0.15);
  return _raum(p, raum: _museumshalle(4002), hall: 0.55, nach: 1.6);
}

/// Neununddreißig Uhren. Man hört genau, wo die vierzigste wäre.
Bus _uhrenluecke(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (var u = 0; u < 15; u++) {
    final f = 480 * math.pow(4.2, z.naechste()).toDouble(), takt = const [1.0, 2.0, 2.5][u % 3], ab = z.naechste() / takt, a = 0.07 / math.sqrt(takt);
    for (var k = 0; ab + k / takt < 6.0; k++) {
      _moden(p, z, 0.05 + ab + k / takt, a, [(k.isEven ? f : 0.84 * f, 1, 0.03), (2.7 * f, 0.4, 0.014)]);
    }
  }
  // Die große, tiefe gibt den Takt an. Bis sie es nicht mehr tut.
  for (var k = 0; k < 3; k++) {
    final t = 0.3 + 1.0 * k;
    _stoss(p, z, t, 0.4, 0.004, Filter.band(700, q: 0.8));
    _moden(p, z, t, 0.5, [(k.isEven ? 212 : 188, 1, 0.09), (640, 0.5, 0.04)]);
  }
  return _raum(p, raum: _bildersaal(4003), hall: 0.35, nach: 1.0);
}

/// Renate Oswald geht durch zwei Säle und eine Halle, ohne einmal nach links zu sehen.
Bus _renateeilt(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _absaetze(p, z, 0.05, 6, 0.36, 0.9);
  _absaetze(p, z, 2.25, 6, 0.33, 1.1, f: 1700, wird: 0.3);
  return _raum(p, raum: _museumshalle(4004), hall: 0.5, nach: 1.6);
}

/// „Plitsch.“
Bus _plitsch(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _plitscht(p, z, 0.03, 587, 0.8);
  return _raum(p, raum: _bildersaal(4005), hall: 0.4, nach: 1.0);
}

/// „Plitsch“, sagt der andere.
Bus _plitschzwei(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _plitscht(p, z, 0.03, 440, 0.8);
  return _raum(p, raum: _bildersaal(4006), hall: 0.4, nach: 1.0);
}

/// Neununddreißig Uhren schlagen acht, und keine will die letzte sein.
Bus _achtuhren(KlangZufall z) {
  final b = Bus(_n(8.6), ring: false);
  const toene = [262.0, 294.0, 330.0, 392.0, 440.0, 523.0, 587.0, 659.0, 784.0, 988.0, 1175.0, 1568.0];
  for (final (i, f) in toene.indexed) {
    final p = Float64List(_n(8.4)), takt = 0.78 + 0.1 * z.naechste(), ab = 0.05 + 0.5 * z.naechste();
    for (var k = 0; k < 8; k++) {
      final t = ab + takt * k;
      _stoss(p, z, t, 0.08, 0.003, Filter.band(2200, q: 0.8));
      _moden(p, z, t, 0.2 * (0.6 + 0.4 * z.naechste()), [(f, 1, 1.0), (2.01 * f, 0.5, 0.7), (3.02 * f, 0.3, 0.4), (4.9 * f, 0.12, 0.2)]);
    }
    b.mische(Probe.mono(p), 0, g: 0.5 - 0.02 * i, lage: 0.95 * z.rauschen());
  }
  b.addiere(_bildersaal(4007).hall(b), 0.5);
  return b..blende(ein: 0.005, aus: 1.4);
}

/// Die Rathausuhr lässt sich Zeit. Man soll ruhig merken, dass sie krank war.
Bus _rathausacht(KlangZufall z) {
  final p = Float64List(_n(7.2));
  _stoss(p, z, 0.04, 0.3, 0.004, Filter.band(1300, q: 0.8));
  for (var k = 0; k < 4; k++) {
    final t = 0.6 + 1.62 * k;
    _stoss(p, z, t, 0.2, 0.005, Filter.band(900, q: 0.7));
    _moden(p, z, t, 0.42, const [(130.8, 1, 3.2), (131.6, 0.6, 2.8), (262, 0.6, 2.2), (392, 0.4, 1.6), (663, 0.24, 1.0), (1050, 0.12, 0.6)]);
    // Dazwischen räuspert sich das Räderwerk.
    _knarzt(p, z, t + 0.9, 0.24, 24, 0.09, f: 700);
  }
  return _raum(p, raum: _bildersaal(4008), hall: 0.45, nach: 2.0);
}

/// Die Uhr räuspert sich.
Bus _uhrraeuspert(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _knarzt(p, z, 0.05, 0.42, 40, 0.35, f: 420);
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.62 + 0.045 * k, 0.14, [(1500 + 60.0 * k, 1, 0.03), (3300, 0.5, 0.02)]);
  }
  _angel(p, z, 1.15, 0.4, 0.14, 210, 340, ruck: 26);
  _stoss(p, z, 1.72, 0.5, 0.006, Filter.band(620, q: 0.8));
  _moden(p, z, 1.72, 0.4, const [(196, 1, 0.12), (590, 0.5, 0.06)]);
  return _raum(p, raum: _bildersaal(4009), hall: 0.35, nach: 0.9);
}

/// Dann tickt sie weiter, als wäre nichts gewesen.
Bus _rathaustickt(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (var k = 0; k < 5; k++) {
    final t = 0.05 + 1.0 * k;
    _stoss(p, z, t, 0.45, 0.004, Filter.band(700, q: 0.8));
    _moden(p, z, t, 0.55, [(k.isEven ? 212 : 188, 1, 0.1), (640, 0.5, 0.05), (1500, 0.2, 0.02)]);
  }
  return _raum(p, raum: _bildersaal(4010), hall: 0.4, nach: 1.0);
}

/// Zwölf Köpfe drehen sich nach rechts, und die Stühle drehen sich mit.
Bus _zwoelfkoepfe(KlangZufall z) {
  final b = Bus(_n(2.2), ring: false);
  for (var k = 0; k < 12; k++) {
    final p = Float64List(_n(1.6)), t = 0.02 + 0.22 * z.naechste();
    _stoffreibt(p, z, t, 0.3 + 0.1 * z.naechste(), 0.13, f: 900 + 700 * z.naechste());
    if (k % 2 == 0) _stuhlknarrt(p, z, t + 0.08, 0.3 + 0.2 * z.naechste(), 300 + 260 * z.naechste(), 0.12);
    b.mische(Probe.mono(p), 0, g: 0.8, lage: -0.7 + 1.4 * k / 11);
  }
  b.addiere(_bildersaal(4011).hall(b), 0.4);
  return b..blende(ein: 0.005, aus: 0.7);
}

/// Die Staffelei kippt. Fatma ist schneller.
Bus _staffelei(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _knarzt(p, z, 0.04, 0.5, 20, 0.4, f: 360);
  _wusch(p, z, 0.4, 0.4, 0.2, Filter.band(600, q: 0.6), ein: 0.7);
  _absaetze(p, z, 0.3, 3, 0.16, 0.8, f: 900);
  // Zwei Hände an einem Rahmen.
  _stoss(p, z, 0.86, 0.8, 0.012, Filter.band(420, q: 0.6));
  _moden(p, z, 0.86, 0.4, const [(140, 1, 0.12), (310, 0.7, 0.08), (720, 0.3, 0.04)]);
  _moden(p, z, 1.1, 0.24, const [(230, 1, 0.08), (560, 0.6, 0.05)]);
  _moden(p, z, 1.24, 0.14, const [(250, 1, 0.07), (600, 0.6, 0.04)]);
  return _raum(p, raum: _bildersaal(4012), hall: 0.35, nach: 0.9);
}

/// Eine Bank für zwei bekommt einen.
Bus _bankknarrt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stoffreibt(p, z, 0.02, 0.5, 0.16, f: 800);
  _knarzt(p, z, 0.3, 0.6, 17, 0.42, f: 330);
  _moden(p, z, 0.62, 0.18, const [(118, 1, 0.1), (260, 0.5, 0.06)]);
  _knarzt(p, z, 1.3, 0.24, 14, 0.2, f: 390);
  _knistert(p, z, 1.7, 0.4, 40, 0.24, hoch: 2000);
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.5);
}

/// Leinwand, dreiundvierzig Jahre lang gerollt, kommt heraus wie eine Zunge.
Bus _rolleauf(KlangZufall z) {
  final p = Float64List(_n(3.8));
  // Aus der Pappröhre: erst ein hohler Ton.
  _wusch(p, z, 0.04, 0.7, 0.4, Filter.band(330, q: 3.0), ein: 0.6);
  _wusch(p, z, 0.04, 0.7, 0.16, Filter.band(1500, q: 0.6), ein: 0.6);
  _stoss(p, z, 0.76, 0.4, 0.008, Filter.band(360, q: 2.0));
  for (final (ab, lang) in const [(1.1, 0.7), (2.3, 0.9)]) {
    _wusch(p, z, ab, lang, 0.2, Filter.band(1250, q: 0.6), ein: 0.4);
    _knistert(p, z, ab, lang, 55, 0.4, hoch: 1600);
    _knarzt(p, z, ab + 0.1, lang - 0.2, 26, 0.1, f: 900);
  }
  return _raum(p, raum: _draussen(), hall: 0.18, nach: 0.5);
}

/// Zuerst klingt es wie ein Husten, dann wie ein rostiges Tor. Er lacht.
Bus _ansgarlacht(KlangZufall z) {
  final b = Bus(_n(8.4), ring: false), p = Float64List(_n(8.2));
  for (final (t, a) in const [(0.05, 0.8), (0.34, 1.0), (0.98, 0.7)]) {
    _wusch(p, z, t, 0.16, 0.7 * a, Filter.band(720, q: 1.2), ein: 0.08);
    _stoss(p, z, t, 0.4 * a, 0.012, Filter.band(300, q: 0.9));
  }
  // Das Tor. Es wurde lange nicht geölt.
  for (final (t, lang, f0, f1, a) in const [(1.6, 0.34, 150.0, 210.0, 0.26), (2.1, 0.3, 160.0, 235.0, 0.3), (2.54, 0.28, 165.0, 250.0, 0.32)]) {
    final s = Schwinger(z.naechste()), form = Filter.band(620, q: 3), hell = Filter.band(1500, q: 3.5);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = s.saege((f0 + (f1 - f0) * u) * (1 + 0.05 * math.sin(zweiPi * 27 * u * lang))) * (0.5 + 0.5 * z.naechste()) + 0.3 * z.rauschen();
      p[_n(t) + i] += a * (form.schritt(x) + 0.7 * hell.schritt(x)) * math.pow(math.sin(math.pi * u), 0.7);
    }
  }
  b
    ..mische(Probe.mono(p), 0, g: 0.8)
    // Und dann geht es auf.
    ..mische(gelaechter(z, 92, 5), _n(3.1), g: 0.42)
    ..mische(gelaechter(z, 98, 8), _n(4.35), g: 0.55)
    ..mische(gelaechter(z, 90, 5), _n(6.3), g: 0.36);
  b.addiere(_draussen().hall(b), 0.2);
  return b..blende(ein: 0.005, aus: 0.6);
}

/// Der Igel hört zu und lacht nicht.
Bus _igel(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 8; k++) {
    _wusch(p, z, 0.04 + 0.24 * k + 0.04 * z.naechste(), 0.12, 0.34 * (k == 5 ? 0.2 : 1), Filter.band(1450 + 600 * z.naechste(), q: 1.8), ein: 0.4);
  }
  _knistert(p, z, 0.5, 2.2, 22, 0.36, hoch: 1800);
  _wusch(p, z, 2.35, 0.3, 0.3, Filter.band(1100, q: 1.5), ein: 0.2);
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.4);
}

/// Der Haufen atmet.
Bus _igelschlaf(KlangZufall z) {
  final p = Float64List(_n(5.0));
  for (final t in const [0.05, 2.5]) {
    _wusch(p, z, t, 0.9, 0.24, Filter.band(900, q: 1.6), ein: 0.6);
    _knistert(p, z, t + 0.1, 0.8, 14, 0.3, hoch: 1700);
    _wusch(p, z, t + 1.15, 1.0, 0.18, Filter.band(640, q: 1.4), ein: 0.25);
  }
  return _raum(p, raum: _draussen(), hall: 0.14, nach: 0.4);
}

/// Eine einzige Zeile. Diesmal streicht er nichts durch.
Bus _zeilereisst(KlangZufall z) {
  final p = Float64List(_n(4.0));
  for (var k = 0; k < 7; k++) {
    _federzug(p, z, 0.05 + 0.3 * k, 0.22 + 0.06 * z.naechste(), 0.3, hoch: 2600);
  }
  _stoss(p, z, 2.3, 0.34, 0.004, Filter.band(1300, q: 0.9));
  _reisstab(p, z, 2.8, 0.42, 0.5);
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.4);
}

/// Er schreibt zwei Worte, reißt das Blatt ab und steckt es ein.
Bus _blockzettel(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 4; k++) {
    _federzug(p, z, 0.04 + 0.24 * k, 0.18 + 0.05 * z.naechste(), 0.3, hoch: 2600);
  }
  _reisstab(p, z, 1.2, 0.3, 0.45);
  _stoffreibt(p, z, 1.75, 0.35, 0.14, f: 1000);
  return _raum(p, raum: _bildersaal(4013), hall: 0.22, nach: 0.6);
}

/// Er streicht das Nicht durch. Dann streicht er alles durch.
Bus _durchgestrichen(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _federzug(p, z, 0.04, 0.34, 0.4, hoch: 2400);
  for (var k = 0; k < 4; k++) {
    _federzug(p, z, 1.05 + 0.3 * k, 0.26, 0.5, hoch: 2200 + 120.0 * k);
  }
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.4);
}

/// Frau Direktorin Blank unterschreibt. Das B ist sehr schwungvoll.
Bus _unterschrift(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _federzug(p, z, 0.03, 0.26, 0.4);
  _federzug(p, z, 0.34, 0.55, 0.44, hoch: 4200);
  _federzug(p, z, 0.98, 0.2, 0.36);
  _stoss(p, z, 1.26, 0.4, 0.003, Filter.band(2100, q: 0.9));
  return _raum(p, raum: _stube(4014), hall: 0.16, nach: 0.4);
}

/// Sie liest vorher. Darum dauert es.
Bus _unterschriftlangsam(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _wusch(p, z, 0.04, 0.4, 0.14, Filter.band(2600, q: 0.5), ein: 0.4);
  _federzug(p, z, 1.2, 0.5, 0.34);
  _federzug(p, z, 1.95, 1.1, 0.36, hoch: 4000);
  _federzug(p, z, 3.3, 0.34, 0.3);
  _stoss(p, z, 3.92, 0.4, 0.003, Filter.band(2100, q: 0.9));
  return _raum(p, raum: _stube(4015), hall: 0.16, nach: 0.5);
}

/// Renate lacht genau wie auf dem Bild.
Bus _renatelacht(KlangZufall z) {
  final b = Bus(_n(4.6), ring: false)
    ..mische(gelaechter(z, 268, 6), _n(0.02), g: 0.44)
    ..mische(gelaechter(z, 282, 9), _n(1.35), g: 0.56)
    ..mische(gelaechter(z, 256, 4), _n(3.4), g: 0.3);
  b.addiere(_bildersaal(4016).hall(b), 0.4);
  return b..blende(ein: 0.005, aus: 0.9);
}

/// Alle lachen, sogar die Direktorin.
Bus _zehnlachen(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false);
  for (final (k, f) in const [268.0, 92.0, 118.0, 310.0, 132.0, 224.0, 205.0, 126.0, 290.0, 330.0, 236.0, 112.0].indexed) {
    b.mische(gelaechter(z, f, 6 + k % 5), _n(0.02 + 0.13 * k + 0.2 * z.naechste()), g: 0.32, lage: -0.8 + 1.6 * ((k * 5) % 12) / 11);
    if (k % 2 == 0) b.mische(gelaechter(z, 1.04 * f, 4 + k % 3), _n(2.2 + 0.24 * k * z.naechste()), g: 0.26, lage: -0.8 + 1.6 * ((k * 5) % 12) / 11);
  }
  b.addiere(_bildersaal(4017).hall(b), 0.42);
  return b..blende(ein: 0.005, aus: 1.2);
}

/// Dreihundertzwölf Seiten fallen vom Schoß.
Bus _buchplumps(KlangZufall z) {
  final p = Float64List(_n(1.8));
  _stoffreibt(p, z, 0.02, 0.24, 0.14);
  _stoss(p, z, 0.42, 1.0, 0.016, Filter.tief(520));
  _moden(p, z, 0.42, 0.6, const [(88, 1, 0.13), (176, 0.7, 0.09), (420, 0.3, 0.05)]);
  _wusch(p, z, 0.44, 0.5, 0.24, Filter.band(2100, q: 0.5), ein: 0.1);
  return _raum(p, raum: _bildersaal(4018), hall: 0.4, nach: 1.1);
}

/// Es sind genau zehn Schritte.
Bus _zehnschritte(KlangZufall z) {
  final p = Float64List(_n(7.0));
  for (var k = 0; k < 10; k++) {
    _parkett(p, z, 0.05 + 0.62 * k + (k > 7 ? 0.12 * (k - 7) : 0), 0.7);
  }
  return _raum(p, raum: _bildersaal(4019), hall: 0.36, nach: 1.0);
}

/// Tante Edda summt „Das Reh am Bach“.
const _rehsumm = [(67, 1.5, 'm'), (69, 0.5, 'm'), (67, 1.0, 'm'), (64, 2.0, 'm'), (60, 1.0, 'm'), (62, 1.5, 'm'), (64, 0.5, 'm'), (65, 1.0, 'm'), (64, 3.0, 'm')];

Bus _eddasummt(KlangZufall z) => _raum(_stimme(z, _rehsumm, 0.46, tuer: 1900), raum: _bildersaal(4020), hall: 0.4, nach: 1.4);

/// Bei der dritten Strophe summen alle mit.
Bus _saalsummt(KlangZufall z) {
  const zweite = [(67, 1.5, 'm'), (69, 0.5, 'm'), (71, 1.0, 'm'), (72, 2.0, 'm'), (69, 1.0, 'm'), (67, 1.0, 'm'), (65, 1.0, 'm'), (62, 1.0, 'm'), (60, 3.0, 'm')];
  const terz = [(64, 1.5, 'm'), (65, 0.5, 'm'), (67, 1.0, 'm'), (69, 2.0, 'm'), (65, 1.0, 'm'), (64, 1.0, 'm'), (62, 1.0, 'm'), (59, 1.0, 'm'), (60, 3.0, 'm')];
  const schlag = 0.46;
  final b = Bus(_n(24 * schlag + 2.4), ring: false);
  List<(int, double, String)> um(List<(int, double, String)> n, int h) => [for (final (m, d, v) in n) (m + h, d, v)];
  for (var k = 0; k < 11; k++) {
    // Drei oben, vier in der Mitte, vier unten. Einer trifft die Töne nur ungefähr.
    final h = const [0, 0, 0, -12, -12, -12, -12, -24, -24, -12, 0][k], zweit = k % 3 == 2;
    final noten = [...um(_rehsumm, h), ...um(zweit ? terz : zweite, h)];
    b.mische(Probe.mono(_stimme(z, noten, schlag * (1 + 0.004 * z.rauschen()), tuer: 1500)), _n(0.02 + 0.09 * z.naechste()), g: 0.3, lage: -0.8 + 1.6 * ((k * 4) % 11) / 10);
  }
  b.addiere(_bildersaal(4021).hall(b), 0.5);
  return b..blende(ein: 0.02, aus: 1.4);
}

/// Dreiundvierzig Äpfel in einer Viertelstunde.
Bus _apfelauktion(KlangZufall z) {
  final p = Float64List(_n(5.4));
  var t = 0.05, takt = 0.62;
  for (var k = 0; k < 14; k++) {
    _hammerschlag(p, z, t, 0.55 + 0.1 * z.naechste());
    t += takt;
    takt = math.max(0.2, takt * 0.88);
  }
  _hammerschlag(p, z, t + 0.35, 1.0);
  final b = _raum(p, raum: _bildersaal(4022), hall: 0.36, nach: 1.0);
  saalRedet(b, z, 0.1, 4.8, leute: 9, g: 0.9, an: 0.6);
  return b;
}

/// Ein kleiner Hammer auf einem kleinen Klotz.
void _hammerschlag(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.8 * a, 0.0025, Filter.band(1700, q: 0.7));
  _moden(p, z, t, 0.6 * a, const [(420, 1, 0.08), (980, 0.7, 0.05), (2150, 0.35, 0.025), (165, 0.5, 0.09)]);
}

/// Der Hammer fällt. Zwölf Leute atmen aus, und einer lässt den Arm sinken.
Bus _hammerfaellt(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _hammerschlag(p, z, 0.05, 1.3);
  _moden(p, z, 0.17, 0.16, const [(420, 1, 0.06), (980, 0.6, 0.04)]);
  for (var k = 0; k < 6; k++) {
    _wusch(p, z, 0.75 + 0.12 * z.naechste(), 0.9 + 0.3 * z.naechste(), 0.1, Filter.band(700 + 700 * z.naechste(), q: 0.9), ein: 0.2);
  }
  _stoffreibt(p, z, 1.7, 0.5, 0.12, f: 800);
  return _raum(p, raum: _bildersaal(4023), hall: 0.45, nach: 1.4);
}

/// „Meine Damen und Herren.“ Der Saal wird leise, von vorn nach hinten.
Bus _saalruhig(KlangZufall z) {
  final b = Bus(_n(5.2), ring: false);
  saalRedet(b, z, 0, 2.6, leute: 14, g: 1.2);
  final p = Float64List(_n(5.0));
  _stuhlknarrt(p, z, 1.9, 0.4, 330, 0.16);
  _wusch(p, z, 2.5, 0.16, 0.24, Filter.band(780, q: 1.1), ein: 0.08);
  _wusch(p, z, 3.2, 0.3, 0.08, Filter.band(2700, q: 0.5), ein: 0.4);
  _plitscht(p, z, 4.0, 587, 0.34);
  b.mische(Probe.mono(p), 0);
  b.addiere(_bildersaal(4024).hall(b), 0.4);
  return b..blende(ein: 0.3, aus: 0.8);
}

/// Über euch lässt der Ahorn ein Blatt los. Es nimmt sich Zeit.
Bus _blattfaellt(KlangZufall z) {
  final b = Bus(_n(5.2), ring: false);
  void leg(Float64List p, double lage) => b.mische(Probe.mono(p), 0, lage: lage);
  final ast = Float64List(_n(0.4));
  _stoss(ast, z, 0.05, 0.4, 0.002, Filter.band(2700, q: 0.9));
  leg(ast, -0.1);
  // Es schaukelt hin und her und wird mit jedem Mal etwas leiser.
  for (var k = 0; k < 5; k++) {
    final p = Float64List(_n(5.0));
    _wusch(p, z, 0.3 + 0.72 * k, 0.6, 0.13 - 0.015 * k, Filter.band(2300 + 300.0 * (k % 2), q: 2.2), ein: 0.55);
    leg(p, k.isEven ? 0.5 : -0.5);
  }
  final unten = Float64List(_n(5.0));
  _knistert(unten, z, 4.0, 0.28, 60, 0.5, hoch: 1900);
  leg(unten, 0.1);
  b.addiere(_draussen().hall(b), 0.2);
  return b..blende(ein: 0.01, aus: 0.4);
}

/// Die Handtasche geht auf.
Bus _handtascheauf(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _stoss(p, z, 0.04, 0.6, 0.002, Filter.band(2600, q: 0.8));
  _moden(p, z, 0.04, 0.3, const [(1750, 1, 0.05), (3900, 0.5, 0.03), (680, 0.4, 0.04)]);
  _knarzt(p, z, 0.12, 0.22, 34, 0.14, f: 760);
  return _raum(p, raum: _bildersaal(4025), hall: 0.22, nach: 0.6);
}

/// Und wieder zu.
Bus _handtaschezu(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _knarzt(p, z, 0.03, 0.18, 34, 0.12, f: 700);
  _stoss(p, z, 0.3, 0.9, 0.0025, Filter.band(2100, q: 0.8));
  _moden(p, z, 0.3, 0.42, const [(1480, 1, 0.06), (3400, 0.5, 0.03), (520, 0.5, 0.05)]);
  return _raum(p, raum: _bildersaal(4026), hall: 0.22, nach: 0.6);
}

/// Tante Edda fächelt sich Luft zu. Im Saal sind es zwölf Grad.
Bus _faecher(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (var k = 0; k < 9; k++) {
    _knistert(p, z, 0.04 + 0.018 * k, 0.03, 120, 0.4, hoch: 2400);
  }
  for (var k = 0; k < 8; k++) {
    _wusch(p, z, 0.4 + 0.29 * k, 0.26, 0.3, Filter.band(k.isEven ? 1050 : 1300, q: 0.6), ein: 0.5);
  }
  return _raum(p, raum: _bildersaal(4027), hall: 0.2, nach: 0.5);
}

/// Der Fächer klappt zu.
Bus _faecherzu(KlangZufall z) {
  final p = Float64List(_n(0.9));
  for (var k = 0; k < 12; k++) {
    _stoss(p, z, 0.04 + 0.014 * k, 0.24 + 0.03 * k, 0.0012, Filter.band(2500 + 90.0 * k, q: 1.0));
  }
  _moden(p, z, 0.21, 0.36, const [(740, 1, 0.05), (1650, 0.6, 0.03)]);
  return _raum(p, raum: _bildersaal(4028), hall: 0.26, nach: 0.7);
}

/// Aus dem Hörer redet jemand über eine Badewanne.
Bus _wannentelefon(KlangZufall z) {
  final b = Bus(_n(3.2), ring: false);
  b.mische(murmeln(z, 1.3, 232), _n(0.04), g: 0.6);
  b.mische(murmeln(z, 1.2, 268), _n(1.6), g: 0.7);
  b.filtere([() => Filter.hoch(700), () => Filter.band(1900, q: 0.8), () => Filter.tief(3400)]);
  b.addiere(_bildersaal(4029).hall(b), 0.2);
  return b..blende(ein: 0.01, aus: 0.3);
}

/// Dann klingelt das Telefon. Es ist die Schadensabteilung.
Bus _zobeltelefon(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final ab in const [0.04, 1.44]) {
    for (var k = 0; k < 18; k++) {
      final f = k.isEven ? 1318.0 : 1568.0;
      _moden(p, z, ab + 0.052 * k, 0.16, [(f, 1, 0.06), (2 * f, 0.4, 0.04), (3 * f, 0.2, 0.03)]);
    }
  }
  return _raum(p, raum: _bildersaal(4030), hall: 0.25, nach: 0.7);
}

/// Der Eimer hier hat Talent. Immer auf die Zwei.
Bus _aufdiezwei(KlangZufall z) {
  final p = Float64List(_n(5.4));
  const schlag = 0.41;
  // Cosima klopft die Eins mit dem Pinselstiel, und die Drei denkt sie sich.
  for (var takt = 0; takt < 4; takt++) {
    final t = 0.05 + 3 * schlag * takt;
    _moden(p, z, t, 0.24, const [(690, 1, 0.03), (1600, 0.5, 0.018)]);
    _plitscht(p, z, t + schlag, takt == 3 ? 523 : 587, 0.7);
    _moden(p, z, t + 2 * schlag, 0.12, const [(760, 1, 0.025), (1750, 0.5, 0.015)]);
  }
  return _raum(p, raum: _museumshalle(4031), hall: 0.45, nach: 1.3);
}

/// Er zieht die weißen Handschuhe aus. Erst den linken, dann den rechten.
Bus _handschuhe(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final ab in const [0.04, 1.4]) {
    for (var k = 0; k < 5; k++) {
      _stoffreibt(p, z, ab + 0.13 * k, 0.13, 0.17, f: 1900);
    }
    _wusch(p, z, ab + 0.72, 0.26, 0.3, Filter.band(1500, q: 0.6), ein: 0.7);
  }
  return _raum(p, raum: _bildersaal(4032), hall: 0.16, nach: 0.5);
}

/// Ein Buch wie eine Türschwelle geht auf.
Bus _dickesbuch(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _knarzt(p, z, 0.04, 0.5, 26, 0.26, f: 540);
  _wusch(p, z, 0.3, 0.4, 0.2, Filter.band(1300, q: 0.5), ein: 0.7);
  _stoss(p, z, 0.76, 1.0, 0.013, Filter.tief(480));
  _moden(p, z, 0.76, 0.5, const [(104, 1, 0.11), (214, 0.6, 0.07)]);
  _wusch(p, z, 1.2, 0.5, 0.18, Filter.band(2300, q: 0.5), ein: 0.5);
  _wusch(p, z, 1.78, 0.4, 0.15, Filter.band(2500, q: 0.5), ein: 0.5);
  return _raum(p, raum: _stube(4033), hall: 0.2, nach: 0.5);
}

/// Pappröhren in einem Korb, wie lange Brote. Eine fehlt.
Bus _roehrenkorb(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (k, f) in const [212.0, 236.0, 188.0, 258.0, 224.0].indexed) {
    final t = 0.05 + 0.3 * k + (k > 2 ? 0.45 : 0);
    _stoss(p, z, t, 0.4, 0.007, Filter.band(f * 2, q: 1.6));
    _moden(p, z, t, 0.5, [(f, 1, 0.09), (2.0 * f, 0.6, 0.06), (3.1 * f, 0.3, 0.04)]);
  }
  _knarzt(p, z, 1.0, 0.3, 40, 0.14, f: 1100);
  return _raum(p, raum: _stube(4034), hall: 0.24, nach: 0.6);
}

/// Das Tonband: Schritte. Sie fangen weit rechts an.
Bus _bandschritte(KlangZufall z) {
  final b = Bus(_n(6.6), ring: false);
  for (var k = 0; k < 9; k++) {
    final p = Float64List(_n(0.5));
    _parkett(p, z, 0.02, 0.7);
    b.mische(Probe.mono(p), _n(0.7 + 0.6 * k), g: 0.35 + 0.05 * k, lage: 0.95 - 0.09 * k);
  }
  b.addiere(_bildersaal(4035).hall(b), 0.8);
  b.filtere([() => Filter.hoch(220), () => Filter.tief(3000)]);
  // Bandrauschen, ein bisschen Gleichlauf, ein Klick am Anfang.
  final r = Float64List(_n(6.5)), f = Filter.band(3000, q: 0.4);
  for (var i = 0; i < r.length; i++) {
    r[i] = 0.055 * f.schritt(z.rauschen()) * (1 + 0.15 * math.sin(zweiPi * 0.9 * i / musikRate));
  }
  _hebel(r, z, 0.05, 0.5);
  b.mische(Probe.mono(r), 0, g: 0.8);
  return b..blende(ein: 0.005, aus: 0.5);
}

/// Packstroh. Obenauf liegt etwas, das kein Stroh ist.
Bus _packstroh(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stroh(p, z, 0.04, 1.4, 0.6);
  _knistert(p, z, 1.6, 0.5, 50, 0.4);
  return _raum(p, raum: _stube(4036), hall: 0.16, nach: 0.4);
}

/// Sie reibt den Apfel am Mantel. Er wird sehr sauber.
Bus _apfelreibt(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (var k = 0; k < 6; k++) {
    _wusch(p, z, 0.04 + 0.24 * k, 0.2, 0.3, Filter.band(k.isEven ? 1300 : 1600, q: 0.8), ein: 0.5);
  }
  // Am Schluss quietscht er.
  _quietschsohle(p, z, 1.62, 0.1, f: 1900);
  _quietschsohle(p, z, 1.86, 0.12, f: 2150);
  return _raum(p, raum: _museumshalle(4037), hall: 0.24, nach: 0.8);
}

/// Draußen raschelt es. Ein Lieferwagen geht auf und wieder zu.
Bus _lieferwagen(KlangZufall z) {
  final p = Float64List(_n(4.8));
  _knistert(p, z, 0.04, 1.0, 50, 1.6, hoch: 1300);
  _moden(p, z, 1.3, 0.2, const [(620, 1, 0.05), (1500, 0.6, 0.04)]);
  // Eine Schiebetür auf Rollen, die mal rund waren.
  for (var t = 1.45; t < 2.2; t += 0.024 + 0.012 * z.naechste()) {
    _moden(p, z, t, 0.13 * math.sin(math.pi * (t - 1.4) / 0.85), [(230 + 50 * z.naechste(), 1, 0.05), (690, 0.5, 0.03)]);
  }
  _wagentuer(p, z, 2.24, 0.5);
  for (var t = 3.0; t < 3.5; t += 0.022 + 0.01 * z.naechste()) {
    _moden(p, z, t, 0.14, [(250 + 50 * z.naechste(), 1, 0.05), (720, 0.5, 0.03)]);
  }
  _wagentuer(p, z, 3.55, 0.9);
  Filter.tief(2600).lauf(p);
  return _raum(p, raum: _draussen(), hall: 0.26, nach: 0.7);
}

/// Er rückt einen Eimer gerade. Im Vorbeigehen, mit dem Fuß.
Bus _eimerrueckt(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (var t = 0.04; t < 0.55; t += 0.015 + 0.012 * z.naechste()) {
    _moden(p, z, t, 0.12 * math.sin(math.pi * (t + 0.01) / 0.58), [(330 + 40 * z.naechste(), 1, 0.05), (1180, 0.6, 0.04), (2300, 0.3, 0.02)]);
  }
  _eimerblech(p, z, 0.62, 0.3);
  _wusch(p, z, 0.62, 0.5, 0.12, Filter.band(800, q: 1.4), ein: 0.3);
  return _raum(p, raum: _museumshalle(4038), hall: 0.45, nach: 1.2);
}

/// Schorschs Hund, mit der ganzen Kette Würste, zweimal links herum um den Flieder.
Bus _hundkette(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false);
  const runde = 2.35;
  for (var k = 0; k < 42; k++) {
    final t = 0.05 + 0.112 * k + 0.03 * (k % 4 == 1 ? 1 : 0), w = zweiPi * t / runde, lage = 0.85 * math.cos(w), nah = 0.62 + 0.38 * math.sin(w);
    if (t > 5.0) break;
    final p = Float64List(_n(0.5));
    // Vier Pfoten im Gras.
    _stoss(p, z, 0.02, 0.5, 0.006, Filter.band(500 + 200 * z.naechste(), q: 0.7));
    _knistert(p, z, 0.03, 0.06, 90, 0.4, hoch: 2000);
    // Und hinterher die Würste. Es sind viele, und jede hüpft.
    if (k % 2 == 1) _pappt(p, z, 0.09 + 0.03 * z.naechste(), 0.5);
    b.mische(Probe.mono(p), _n(t), g: 0.75 * nah, lage: lage);
  }
  // Er hechelt vor Glück.
  for (var k = 0; k < 20; k++) {
    final t = 0.1 + 0.24 * k, w = zweiPi * t / runde, p = Float64List(_n(0.3));
    _wusch(p, z, 0.01, 0.13, 0.4, Filter.band(k.isEven ? 1500 : 1050, q: 1.4), ein: 0.4);
    b.mische(Probe.mono(p), _n(t), g: 0.5 * (0.62 + 0.38 * math.sin(w)), lage: 0.85 * math.cos(w));
  }
  final bellt = Float64List(_n(0.6));
  _hundelaut(bellt, z, 0.02, 0.17, 0.5, (u) => 330 * (1 + 0.5 * math.sin(math.pi * math.min(1, 1.5 * u)) - 0.25 * u), rau: 0.6);
  b.mische(Probe.mono(bellt), _n(4.85), g: 0.5, lage: -0.6);
  b.addiere(_draussen().hall(b), 0.16);
  return b..blende(ein: 0.005, aus: 0.5);
}

/// Er sieht sehr glücklich aus. Der Schwanz klopft ans Tischbein.
Bus _hundfroh(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 11; k++) {
    final t = 0.05 + 0.2 * k;
    _stoss(p, z, t, 0.4, 0.01, Filter.band(260, q: 0.8));
    _moden(p, z, t, 0.3, const [(172, 1, 0.06), (390, 0.5, 0.04)]);
  }
  for (var k = 0; k < 10; k++) {
    _wusch(p, z, 0.12 + 0.25 * k, 0.14, 0.26, Filter.band(k.isEven ? 1500 : 1050, q: 1.4), ein: 0.4);
  }
  _pappt(p, z, 2.7, 0.7);
  return _raum(p, raum: _draussen(), hall: 0.18, nach: 0.5);
}

/// Ein Finger malt ein Gesicht in den Staub auf einem Lieferwagen.
Bus _staubfinger(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (ab, lang, f) in const [(0.04, 1.0, 900.0), (1.25, 0.2, 1100.0), (1.6, 0.2, 1150.0)]) {
    final s = Schwinger(), form = Filter.band(f, q: 5), luft = Filter.band(2400, q: 0.7);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang);
      p[_n(ab) + i] += (0.16 * form.schritt(s.saege(150 + 60 * math.sin(math.pi * u)) * (0.4 + 0.6 * z.naechste())) + 0.1 * luft.schritt(z.rauschen())) * math.pow(math.sin(math.pi * u), 0.6);
    }
  }
  _moden(p, z, 2.05, 0.2, const [(210, 1, 0.12), (460, 0.5, 0.08)]);
  return _raum(p, raum: _draussen(), hall: 0.18, nach: 0.5);
}
