part of 'szenen.dart';

// Der elfte November im Haus am Hang: zwölf Stimmen, die vor dem letzten Ton stehen
// bleiben, vierzehn Büchsen, die ankommen, und eine, die dreizehn Jahre braucht.

/// Tagesraum, Flur und Pforte: Linoleum, Tapete, zu viele Sessel.
Raum _hanghaus(int samen) => Raum.neu(1.1, vor: 0.014, dumpf: 0.55, samen: samen);

/// Der Rohrkeller mit den vier Messingrohren.
Raum _rohrkeller(int samen) => Raum.neu(2.0, vor: 0.02, dumpf: 0.45, samen: samen);

/// „Klack“: eine Büchse aus Messing kommt an, wo sie hinsoll.
void _klackt(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.7 * a, 0.0035, Filter.band(1500, q: 0.6));
  _moden(p, z, t, 0.4 * a, [(690 * f, 1, 0.14), (1540 * f, 0.7, 0.1), (2870 * f, 0.4, 0.06), (245, 0.8, 0.05)]);
  _moden(p, z, t + 0.05, 0.14 * a, [(720 * f, 1, 0.12), (1610 * f, 0.6, 0.08)]);
}

/// Ein Schritt im frischen Schnee.
void _stapft(Float64List p, KlangZufall z, double t, double a) {
  _wusch(p, z, t, 0.26, 0.55 * a, Filter.band(520 + 90 * z.naechste(), q: 0.7), ein: 0.25);
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, t + 0.03 + 0.024 * k + 0.01 * z.naechste(), 0.3 * a, 0.004, Filter.band(1900 + 900 * z.naechste(), q: 1.1));
  }
}

/// Hausschuhe aus Filz. Sie bleiben am Boden.
void _schlurft(Float64List p, KlangZufall z, double t, double a, {double hell = 1150}) {
  _wusch(p, z, t, 0.34, 0.4 * a, Filter.band(hell * (0.9 + 0.2 * z.naechste()), q: 0.6), ein: 0.35);
  _stoss(p, z, t + 0.3, 0.3 * a, 0.02, Filter.tief(230));
}

/// Eine Tür im Haus am Hang. Sie haben alle Filz, seit jemand gemessen hat, wie laut sie sind.
void _filztuer(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.6 * a, 0.03, Filter.tief(260));
  _moden(p, z, t, 0.22 * a, const [(96, 1, 0.1), (210, 0.6, 0.06), (1450, 0.25, 0.03)]);
}

// Die zwölf aus dem Tagesraum. (Lage in Halbtönen, Verstimmung in Cent, Ort)
const _zwoelf = [(12, 6.0, -0.9), (0, -8.0, -0.7), (12, -14.0, -0.55), (0, 9.0, -0.4), (12, 18.0, -0.2), (0, -3.0, -0.05), (12, -6.0, 0.1), (0, 13.0, 0.25), (12, 9.0, 0.4), (-12, -4.0, 0.55), (12, -20.0, 0.75), (0, 62.0, 0.9)];

/// Alle zwölf singen [noten], elf davon ungefähr richtig. Ohne Worte, nur auf den
/// Selbstlauten: So kann niemand sagen, sie hätten etwas verraten.
Bus _tagesraumchor(KlangZufall z, List<(int, double, String)> noten, double schlag, {double tuer = 2100, double nach = 1.0, List<(int, double, double)> leute = _zwoelf}) {
  final lang = noten.fold(0.0, (a, t) => a + t.$2) * schlag, b = Bus(_n(lang + 0.4 + nach), ring: false);
  for (final (k, (lage, cent, ort)) in leute.indexed) {
    final p = _stimme(z, [for (final (m, l, v) in noten) (m + lage, l, v)], schlag * (1 + 0.004 * z.rauschen()), tuer: tuer * (0.8 + 0.3 * z.naechste()));
    final v = math.pow(2, cent / 1200).toDouble(), q = Float64List((p.length / v).floor() - 2);
    for (var i = 0; i < q.length; i++) {
      final x = i * v, j = x.floor();
      q[i] = p[j] + (p[j + 1] - p[j]) * (x - j);
    }
    b.mische(Probe.mono(q), _n(0.01 + 0.05 * z.naechste()), g: (k == 11 ? 0.2 : 0.15) * (0.8 + 0.4 * z.naechste()), lage: ort);
  }
  return b;
}

// „Ich geh mit meiner Laterne“, G-Dur, und dann „und meine Laterne mit“.
const _ichgeh = [(50, 1.0, 'i'), (55, 2.0, 'e'), (55, 1.0, 'i'), (59, 1.0, 'a'), (55, 1.0, 'e'), (59, 1.0, 'a'), (62, 3.0, 'e'), (59, 2.0, 'e')];
const _undmeine = [(55, 1.0, 'u'), (57, 1.0, 'a'), (57, 1.0, 'e'), (57, 1.0, 'a'), (57, 1.0, 'e'), (59, 1.0, 'e'), (57, 1.0, 'i')];

/// Der Bus wendet unter dem Haus. Nach ihm kommt nur noch Wetter.
Bus _busfort(KlangZufall z) {
  final p = Float64List(_n(7.6));
  // Die Falttür, dann Luft.
  _wusch(p, z, 0.02, 0.5, 0.5, Filter.band(1900, q: 0.6), ein: 0.08);
  _moden(p, z, 0.52, 0.3, const [(150, 1, 0.09), (420, 0.6, 0.06), (1100, 0.3, 0.04)]);
  final roll = Filter.band(520, q: 0.5), dumpf = Filter.tief(1800);
  final m = Float64List(_n(6.4)), s = Schwinger(), t = Schwinger(0.4);
  for (var i = 0; i < m.length; i++) {
    final x = i / musikRate, gang = x < 2.2 ? x / 2.2 : (x < 2.5 ? 0.55 : 0.55 + 0.45 * weich((x - 2.5) / 2)), f = 34 + 30 * gang, fern = math.exp(-math.max(0, x - 1.6) / 1.5);
    m[i] = dumpf.schritt((0.5 * s.saege(f) + 0.35 * t.saege(1.5 * f)) * (0.7 + 0.3 * math.sin(zweiPi * f * 0.5 * x)) + 0.9 * roll.schritt(z.rauschen()) * weich(x / 1.4)) * fern * weich(x / 0.3) * weich((6.4 - x) / 1.8);
  }
  for (var i = 0; i < m.length; i++) {
    p[_n(0.8) + i] += 0.55 * m[i];
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.6);
}

/// „Ich geh mit meiner Laterne“ hinter der Tür zum Tagesraum. Elf davon ungefähr richtig.
Bus _laternezwoelf(KlangZufall z) {
  final b = _tagesraumchor(z, const [..._ichgeh, ..._undmeine], 0.31, tuer: 950, nach: 0.4)..filtere([() => Filter.tief(1500)]);
  b.addiere(_hanghaus(4101).hall(b), 0.6);
  return b..blende(ein: 0.4, aus: 0.7);
}

/// „Und meine Laterne mit …“ Dann zieht jemand den Stecker.
Bus _laternestopp(KlangZufall z) {
  final roh = _tagesraumchor(z, _undmeine, 0.33, tuer: 2300, nach: 0.1), b = Bus(_n(5.2), ring: false), ende = _n(7 * 0.33 - 0.03);
  for (var i = 0; i < ende; i++) {
    final h = weich((ende - i) / 500);
    b.l[i] = roh.l[i] * h;
    b.r[i] = roh.r[i] * h;
  }
  b.addiere(_hanghaus(4102).hall(b), 0.35);
  // Was danach übrig bleibt: ein Stuhl, und jemand schluckt.
  final p = Float64List(_n(2.4));
  _stuhlknarrt(p, z, 0.5, 0.4, 340, 0.05);
  _blase(p, z, 1.5, 0.06, 240, lang: 0.05);
  b.mische(Probe.mono(p), _n(2.4), g: 0.7, lage: 0.5);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Ganz leise weiter, mit geschlossenem Mund. Bei „mit mir“ hören sie auf.
Bus _laterneleise(KlangZufall z) {
  final b = _tagesraumchor(z, [for (final (m, l, _) in const [..._ichgeh, ..._undmeine]) (m, l, 'm')], 0.36, tuer: 800, nach: 0.2, leute: const [(12, 4.0, -0.5), (0, -7.0, -0.2), (12, -9.0, 0.1), (0, 5.0, 0.35), (0, 40.0, 0.6)]);
  b.filtere([() => Filter.tief(1100)]);
  b.addiere(_hanghaus(4103).hall(b), 0.7);
  return b..blende(ein: 0.6, aus: 0.4);
}

/// Die Haustür, und dahinter Schnee, soweit man sieht. Also bis zur Lampe.
Bus _schneetuer(KlangZufall z) {
  final p = Float64List(_n(4.4)), wind = Filter.band(420, q: 1.6), hell = Filter.band(2600, q: 0.5), zug = Wanderer(z, 1.4);
  _klackt(p, z, 0.02, 0.35, f: 0.6);
  _angel(p, z, 0.12, 0.7, 0.05, 190, 260);
  for (var i = 0; i < _n(3.1); i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich((s - 0.05) / 0.5) * (s > 2.7 ? weich((2.86 - s) / 0.12) : 1);
    p[_n(0.2) + i] += h * (0.9 * wind.schritt(x) * (0.8 + 0.4 * zug.schritt()) + 0.1 * hell.schritt(x));
  }
  // Zweimal abtreten, auf einer Matte, die das kennt.
  for (final t in const [1.3, 1.72]) {
    _stoss(p, z, t, 0.9, 0.03, Filter.tief(300));
    _stapft(p, z, t, 0.3);
  }
  _filztuer(p, z, 3.05, 1.1);
  return _raum(p, raum: _hanghaus(4104), hall: 0.3, nach: 0.8);
}

/// Jemand geht hinunter, um Hilfe zu holen. Sehr gerade.
Bus _stolzegeht(KlangZufall z) {
  final p = Float64List(_n(7.0));
  _filztuer(p, z, 0.04, 1.0);
  for (var k = 0; k < 11; k++) {
    _stapft(p, z, 0.75 + 0.52 * k + 0.03 * z.naechste(), 0.95 * math.exp(-0.24 * k));
  }
  final b = Bus(p.length, ring: false)..mische(Probe.mono(p), 0);
  b.addiere(_draussen().hall(b), 0.12);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Das große Licht ist aus. Jetzt reden die Rohre.
Bus _rohreknacken(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final (t, f, a) in const [(0.1, 1240.0, 1.0), (0.62, 1180.0, 0.5), (0.78, 1210.0, 0.35), (2.3, 1420.0, 0.8), (3.5, 1260.0, 0.6), (3.62, 1330.0, 0.3), (4.7, 1120.0, 0.45)]) {
    _stoss(p, z, t, 0.35 * a, 0.0015, Filter.hoch(1800));
    _moden(p, z, t, 0.26 * a, [(f, 1, 0.1), (2.31 * f, 0.5, 0.06), (0.31 * f, 0.7, 0.05)]);
  }
  _wusch(p, z, 1.1, 2.0, 0.6, Filter.band(147, q: 8), ein: 0.4);
  return _raum(p, raum: _hanghaus(4105), hall: 0.45, nach: 1.0);
}

/// Drei Paar Hausschuhe, so leise, wie man mit Hausschuhen schlurfen kann.
Bus _hausschuhe(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false);
  for (final (ab, takt, zahl, hell, von, nach, stock) in const [(0.9, 0.62, 9, 1150.0, -0.8, 0.5, false), (1.7, 0.74, 7, 900.0, -0.9, 0.4, true), (2.2, 0.5, 9, 1500.0, -0.8, 0.6, false)]) {
    for (var k = 0; k < zahl; k++) {
      final p = Float64List(_n(0.7));
      _schlurft(p, z, 0.02, 0.8, hell: hell);
      if (stock && k.isOdd) _moden(p, z, 0.3, 0.12, const [(230, 1, 0.05), (680, 0.5, 0.03)]);
      b.mische(Probe.mono(p), _n(ab + takt * k + 0.05 * z.naechste()), g: 0.8, lage: von + (nach - von) * k / zahl);
    }
  }
  final t = Float64List(_n(2.0));
  _filztuer(t, z, 0.02, 0.5);
  _filztuer(t, z, 0.95, 0.45);
  b
    ..mische(Probe.mono(t), 0, g: 0.8, lage: -0.8)
    ..addiere(_hanghaus(4106).hall(b), 0.35);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Der Rohrgang atmet. Ganz höflich, durch die Nase.
Bus _rohratmet(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final (ab, lang, aus) in const [(0.05, 2.4, false), (3.1, 2.9, true)]) {
    final tief = Filter.band(aus ? 98 : 131, q: 10), mitte = Filter.band(aus ? 294 : 393, q: 8), nase = Filter.band(aus ? 900 : 1350, q: 1.4);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen(), h = aus ? math.pow(weich(u / 0.16) * (1 - u), 0.9) : math.pow(math.sin(math.pi * u), 1.2);
      p[_n(ab) + i] += h * (1.5 * tief.schritt(x) + 0.8 * mitte.schritt(x) + 0.13 * nase.schritt(x));
    }
  }
  return _raum(p, raum: _rohrkeller(4107), hall: 0.6, nach: 1.2);
}

/// Drei Rohre klingen, wenn man die Hand darauflegt. Nummer vier nicht.
Bus _rohrstumpf(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (final (t, f) in const [(0.05, 392.0), (0.72, 440.0), (1.39, 523.0)]) {
    _stoss(p, z, t, 0.3, 0.012, Filter.band(500, q: 0.8));
    _moden(p, z, t, 0.3, [(f, 1, 0.9), (2.76 * f, 0.5, 0.5), (5.4 * f, 0.2, 0.25)]);
  }
  _stoss(p, z, 2.3, 0.6, 0.014, Filter.band(330, q: 0.9));
  _moden(p, z, 2.3, 0.35, const [(196, 1, 0.05), (410, 0.5, 0.03)]);
  return _raum(p, raum: _rohrkeller(4108), hall: 0.4, nach: 1.0);
}

/// Zwölf Leute dürfen wieder. Es dauert ungefähr eine Sekunde.
Bus _zwoelfreden(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false), p = Float64List(_n(0.8));
  _wusch(p, z, 0.02, 0.7, 0.4, Filter.band(1300, q: 0.7), ein: 0.7);
  b.mische(Probe.mono(p), 0, g: 0.7);
  saalRedet(b, z, 0.85, 4.8, leute: 24, g: 2.6, an: 0.35);
  for (final (t, f) in const [(2.2, 150.0), (3.3, 240.0), (4.1, 128.0)]) {
    b.mische(gelaechter(z, f, 4), _n(t), g: 0.22, lage: z.rauschen());
  }
  b.addiere(_hanghaus(4109).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.9);
}

/// Ein Junge schnarcht, sehr regelmäßig. Dann nicht mehr, und zwar mitten im Atemzug.
Bus _schnarchstopp(KlangZufall z) {
  final p = Float64List(_n(4.6));
  void zug(double ab, double lang, double bis) {
    final s = Schwinger(), gaumen = Filter.band(520, q: 1.4), nase = Filter.band(1500, q: 1.1), wand = Wanderer(z, 8);
    for (var i = 0; i < _n(lang * bis); i++) {
      final u = i / _n(lang), x = s.saege(31 + 8 * u + 2 * wand.schritt());
      p[_n(ab) + i] += 0.9 * math.pow(math.sin(math.pi * u), 0.8) * weich((lang * bis - i / musikRate) / 0.012) * (gaumen.schritt(x) + 0.35 * nase.schritt(z.rauschen() * (0.4 + x.abs())));
    }
  }

  zug(0.05, 1.05, 1);
  _wusch(p, z, 1.25, 0.6, 0.12, Filter.band(1700, q: 0.9), ein: 0.3);
  zug(2.1, 1.05, 1);
  _wusch(p, z, 3.3, 0.6, 0.12, Filter.band(1700, q: 0.9), ein: 0.3);
  zug(4.1, 1.05, 0.42);
  return _raum(p, raum: _stube(4110), hall: 0.18, nach: 1.2);
}

/// „Chrrr.“ Das heißt: Erzählen Sie später weiter.
Bus _chrrr(KlangZufall z) {
  final p = Float64List(_n(1.6)), s = Schwinger(), gaumen = Filter.band(560, q: 1.3), nase = Filter.band(1650, q: 1.1);
  for (var i = 0; i < _n(1.35); i++) {
    final u = i / _n(1.35), x = s.saege(28 + 14 * u * u);
    p[_n(0.03) + i] += math.pow(math.sin(math.pi * u), 0.6) * (gaumen.schritt(x) + 0.4 * nase.schritt(z.rauschen() * (0.3 + x.abs())));
  }
  return _raum(p, raum: _stube(4111), hall: 0.16, nach: 0.5);
}

/// Eine Papierlaterne dreht sich an ihrem Draht um. Hinten ist sie bemalt.
Bus _laternedreht(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _quietscht(p, z, 0.05, 0.36, 0.05, 1900, 2300);
  _knistert(p, z, 0.1, 0.7, 44, 0.32, hoch: 2300);
  _moden(p, z, 0.86, 0.12, const [(2350, 1, 0.16), (3900, 0.5, 0.1)]);
  // Sie pendelt noch.
  _quietscht(p, z, 1.15, 0.26, 0.026, 2250, 1950);
  _quietscht(p, z, 1.7, 0.24, 0.015, 1950, 2150);
  _knistert(p, z, 1.2, 0.8, 16, 0.12, hoch: 2300);
  return _raum(p, raum: _hanghaus(4112), hall: 0.3, nach: 0.7);
}

/// Klack. Klack. Klack. Drei Druckknöpfe, dreizehn Jahre alt.
Bus _druckknoepfe(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _stoffreibt(p, z, 0.02, 0.5, 0.3, f: 750);
  for (final (k, t) in const [0.62, 1.32, 2.02].indexed) {
    _stoss(p, z, t, 1.1, 0.0018, Filter.band(2400, q: 0.7));
    _moden(p, z, t, 0.34, [(1650 + 40.0 * k, 1, 0.03), (3300, 0.6, 0.02), (310, 0.9, 0.035)]);
    if (k < 2) _stoffreibt(p, z, t + 0.2, 0.34, 0.16, f: 750);
  }
  // Er reicht bis zum Boden.
  _wusch(p, z, 2.35, 0.7, 0.4, Filter.band(480, q: 0.6), ein: 0.5);
  return _raum(p, raum: _hanghaus(4113), hall: 0.28, nach: 0.6);
}

/// Socken auf Linoleum: hin, um die Kurve, und zurück, mit Gepäck.
Bus _sockenlauf(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false);
  void lauf(double ab, int zahl, double von, double nach, double a0, double a1, double takt) {
    for (var k = 0; k < zahl; k++) {
      final u = k / (zahl - 1), p = Float64List(_n(0.4));
      _stoss(p, z, 0.01, 0.9, 0.022, Filter.tief(280));
      _wusch(p, z, 0.03, 0.1, 0.12, Filter.band(1600, q: 0.7), ein: 0.2);
      b.mische(Probe.mono(p), _n(ab + takt * k), g: a0 + (a1 - a0) * u, lage: von + (nach - von) * u);
    }
  }

  lauf(0.02, 8, 0.0, 0.9, 0.9, 0.2, 0.2);
  final r = Float64List(_n(1.4));
  // Er rutscht in die Kurve. Es ist Absicht.
  _wusch(r, z, 0.02, 0.4, 0.4, Filter.band(1100, q: 0.8), ein: 0.2);
  _reissverschlussZug(r, z, 0.62, 0.32, 0.22);
  b.mische(Probe.mono(r), _n(1.62), g: 0.5, lage: 0.9);
  lauf(2.8, 9, 0.9, 0.0, 0.22, 1.0, 0.2);
  b.addiere(_hanghaus(4114).hall(b), 0.32);
  return b..blende(ein: 0.001, aus: 0.6);
}

void _reissverschlussZug(Float64List p, KlangZufall z, double ab, double lang, double a) {
  final f = Filter.band(3100, q: 1.6);
  for (var t = 0.0; t < lang; t += 0.0065 - 0.002 * t / lang) {
    _stoss(p, z, ab + t, a, 0.0012, f);
  }
}

/// Zehn Lämpchen blinken, und in den Leitungen pfeift der Schnee.
Bus _zehnleitungen(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (var k = 0; k < 10; k++) {
    final ab = 0.05 + 0.09 * k + 0.05 * z.naechste();
    for (var t = ab; t < 4.6; t += 0.62 + 0.05 * k) {
      _moden(p, z, t, 0.05, [(1800 + 130.0 * k, 1, 0.02), (3900, 0.4, 0.012)]);
    }
  }
  for (final (f0, f1, ab, lang) in const [(620.0, 900.0, 0.3, 2.6), (1500.0, 1120.0, 0.9, 2.2), (2300.0, 2650.0, 1.6, 2.4), (830.0, 520.0, 2.4, 2.6), (1900.0, 1780.0, 3.0, 1.9)]) {
    var ph = 0.0;
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, u = s / lang;
      ph += (f0 + (f1 - f0) * u + 60 * math.sin(zweiPi * 0.9 * s)) / musikRate;
      p[_n(ab) + i] += 0.07 * math.sin(zweiPi * ph) * math.pow(math.sin(math.pi * u), 1.3);
    }
  }
  _durchsRadio(p, z, rauschen: 0.03);
  return _raum(p, raum: _stube(4115), hall: 0.12, nach: 0.5);
}

/// Eine Diele, nur halb. Eine Klinke. Und dann geht die Tür auf, genau eine Handbreit.
Bus _handbreit(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _knarzt(p, z, 0.05, 0.3, 40, 0.8, f: 330);
  _moden(p, z, 1.5, 0.1, const [(1250, 1, 0.05), (2700, 0.5, 0.03), (410, 0.7, 0.05)]);
  _wusch(p, z, 1.52, 0.3, 0.05, Filter.band(1700, q: 0.9), ein: 0.4);
  _angel(p, z, 2.0, 0.55, 0.045, 260, 330, ruck: 26);
  _wusch(p, z, 2.1, 1.0, 0.12, Filter.band(500, q: 0.6), ein: 0.3);
  return _raum(p, raum: _hanghaus(4116), hall: 0.35, nach: 0.9);
}

/// Sie geht wieder zu. Und jemand atmet aus, vom Scheitel bis zu den Hausschuhen.
Bus _handbreitzu(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _angel(p, z, 0.05, 0.45, 0.04, 330, 250, ruck: 26);
  _filztuer(p, z, 0.56, 0.45);
  _moden(p, z, 0.72, 0.08, const [(1150, 1, 0.05), (2500, 0.5, 0.03)]);
  final a = Filter.band(1150, q: 0.9), b = Filter.band(520, q: 1.2);
  for (var i = 0; i < _n(2.6); i++) {
    final u = i / _n(2.6), x = z.rauschen();
    p[_n(1.9) + i] += 0.34 * weich(u / 0.12) * math.pow(1 - u, 1.3) * (a.schritt(x) + 0.7 * b.schritt(x));
  }
  return _raum(p, raum: _hanghaus(4117), hall: 0.25, nach: 0.8);
}

/// Das tiefe A. [klirrt]: Hinter dem Klavier zittert eine Büchse mit.
Bus _tiefesaton(KlangZufall z, {required bool klirrt, double v = 0.62, double lang = 4.6}) {
  final b = Bus(_n(lang + 1.2), ring: false)..mische(barklavier(110, lang, v, z), _n(0.02), g: 0.8);
  if (klirrt) {
    final p = Float64List(_n(lang)), hell = Filter.band(2900, q: 1.1), mitte = Filter.band(1500, q: 1.6);
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate, w = math.max(0.0, math.sin(zweiPi * 110 * s));
      p[i] = 0.5 * math.pow(w, 10) * z.rauschen() * math.exp(-s / 0.85) * weich(s / 0.03);
      p[i] = hell.schritt(p[i]) + 0.8 * mitte.schritt(p[i]);
    }
    for (final (t, a) in const [(1.7, 0.2), (1.95, 0.12), (2.3, 0.06)]) {
      _moden(p, z, t, 0.3 * a, const [(690, 1, 0.12), (1540, 0.6, 0.09), (2870, 0.4, 0.05)]);
    }
    b.mische(Probe.mono(p), 0, g: 1.3, lage: 0.12);
  }
  b.addiere(_hanghaus(4118).hall(b), 0.32);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Eine Klappe aus Messing, kaum größer als ein Brot. Zwanzig Jahre Tapete darüber.
Bus _messingklappe(KlangZufall z) {
  final p = Float64List(_n(3.2));
  _wusch(p, z, 0.03, 0.4, 0.3, Filter.band(1900, q: 0.6), ein: 0.5);
  _quietscht(p, z, 0.62, 0.5, 0.09, 720, 1050);
  _klackt(p, z, 1.2, 0.8, f: 0.75);
  _moden(p, z, 1.2, 0.2, const [(392, 1, 0.8), (1080, 0.4, 0.4)]);
  // Dahinter ist es hohl.
  _wusch(p, z, 1.4, 1.3, 0.5, Filter.band(180, q: 5), ein: 0.35);
  return _raum(p, raum: _hanghaus(4119), hall: 0.35, nach: 1.0);
}

/// Die Standuhr rasselt und schlägt zwei. Es ist ein A, und es ist elf Minuten zu spät genau richtig.
Bus _standuhrzwei(KlangZufall z) {
  final p = Float64List(_n(7.4)), rad = Filter.band(2100, q: 1.4);
  for (var k = 0; k < 15; k++) {
    _moden(p, z, 0.05 + 0.055 * k, 0.09, [(1050 + 180 * z.naechste(), 1, 0.02), (2500, 0.6, 0.012)]);
  }
  for (var i = 0; i < _n(0.95); i++) {
    p[_n(0.04) + i] += 0.07 * rad.schritt(z.rauschen()) * weich((0.95 - i / musikRate) / 0.1);
  }
  for (final t in const [1.35, 3.1]) {
    _stoss(p, z, t, 0.18, 0.005, Filter.band(1100, q: 0.7));
    _moden(p, z, t, 0.34, const [(220, 1, 3.4), (220.9, 0.6, 2.9), (440, 0.6, 2.4), (660, 0.4, 1.7), (1117, 0.22, 1.0), (1780, 0.1, 0.5), (110, 0.4, 1.6)]);
  }
  return _raum(p, raum: _hanghaus(4120), hall: 0.4, nach: 1.4);
}

/// Ein Zollstock geht auf, Glied für Glied. Sie hat ihn schon bereitgehalten.
Bus _zollstock(KlangZufall z) {
  final p = Float64List(_n(2.4));
  var t = 0.04;
  for (var k = 0; k < 8; k++) {
    _wusch(p, z, t, 0.08, 0.14, Filter.band(1700, q: 0.8), ein: 0.4);
    _stoss(p, z, t + 0.08, 0.7, 0.002, Filter.band(1900 + 120.0 * k, q: 0.7));
    _moden(p, z, t + 0.08, 0.24, [(740 + 35.0 * k, 1, 0.035), (1820 + 60.0 * k, 0.6, 0.02)]);
    t += 0.17 - 0.006 * k;
  }
  // Einmal aufgesetzt, neben den Socken.
  _moden(p, z, t + 0.35, 0.3, const [(310, 1, 0.05), (880, 0.6, 0.03)]);
  return _raum(p, raum: _hanghaus(4121), hall: 0.25, nach: 0.6);
}

/// Dreizehn Kerzen, ein Atemzug. Jemand misst, wie weit.
Bus _dreizehnaus(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false), p = Float64List(_n(3.4));
  _wusch(p, z, 0.03, 0.75, 0.4, Filter.band(1500, q: 0.8), ein: 0.75);
  final a = Filter.band(1000, q: 0.6), c = Filter.tief(260);
  for (var i = 0; i < _n(1.7); i++) {
    final u = i / _n(1.7), x = z.rauschen();
    p[_n(0.95) + i] += weich(u / 0.05) * math.pow(1 - u, 0.6) * (0.75 * a.schritt(x) + 1.3 * c.schritt(x));
  }
  for (var k = 0; k < 13; k++) {
    _stoss(p, z, 1.08 + 0.1 * k + 0.03 * z.naechste(), 0.3, 0.012, Filter.band(600, q: 0.8));
  }
  b.mische(Probe.mono(p), 0, g: 0.9);
  saalKlatscht(b, z, 2.8, 2.8, leute: 22, g: 0.62, an: 0.4, aus: 1.4);
  b.addiere(_hanghaus(4122).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Durch vier Meter Wand. Eine sehr kleine Tasse, in Papier gewickelt.
Bus _tasserohr(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _rohrfahrt(p, z, 0.02, 1.15, 0.8);
  _klackt(p, z, 1.2, 0.9);
  _moden(p, z, 1.24, 0.12, const [(2650, 1, 0.12), (4900, 0.6, 0.07)]);
  _knistert(p, z, 1.75, 0.7, 40, 0.3);
  // Henkel an Untersetzer.
  _moden(p, z, 2.75, 0.24, const [(2480, 1, 0.3), (4650, 0.6, 0.18), (7100, 0.25, 0.1)]);
  return _raum(p, raum: _hanghaus(4123), hall: 0.3, nach: 0.8);
}

/// Der Deckel klemmt. Er dreht, bis er rote Ohren hat, und dann macht es ein ganz kleines Plopp.
Bus _deckelplopp(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (final (ab, lang, f0, f1) in const [(0.05, 0.42, 480.0, 520.0), (0.75, 0.5, 500.0, 590.0), (1.6, 0.9, 520.0, 720.0)]) {
    _quietscht(p, z, ab, lang, 0.07, f0, f1);
    _wusch(p, z, ab, lang, 0.12, Filter.band(1500, q: 0.8), ein: 0.4);
  }
  // Er hält die Luft an.
  var ph = 0.0;
  for (var i = 0; i < _n(0.06); i++) {
    final s = i / musikRate;
    ph += (420 + 4200 * s) / musikRate;
    p[_n(3.1) + i] += 0.4 * math.sin(zweiPi * ph) * weich(s / 0.001) * math.exp(-s / 0.014);
  }
  _moden(p, z, 3.12, 0.05, const [(690, 1, 0.3), (1540, 0.5, 0.2)]);
  // Drinnen rutscht etwas, sehr dünn.
  _wusch(p, z, 3.8, 0.3, 0.12, Filter.band(3400, q: 0.8), ein: 0.4);
  return _raum(p, raum: _hanghaus(4124), hall: 0.22, nach: 0.8);
}

/// Sie lacht, und diesmal hört sie nicht damit auf, bloß weil es laut ist.
Bus _sonjalacht(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), p = Float64List(_n(0.7));
  _wusch(p, z, 0.02, 0.4, 0.25, Filter.band(1700, q: 1.0), ein: 0.6);
  b
    ..mische(Probe.mono(p), 0, g: 0.6)
    ..mische(gelaechter(z, 262, 3), _n(0.4), g: 0.34)
    ..mische(gelaechter(z, 290, 6), _n(1.15), g: 0.52)
    ..mische(gelaechter(z, 278, 7), _n(2.5), g: 0.56)
    ..mische(gelaechter(z, 246, 4), _n(4.0), g: 0.34)
    // Der daneben kann nicht anders.
    ..mische(gelaechter(z, 380, 5), _n(2.9), g: 0.24, lage: 0.4);
  b.addiere(_hanghaus(4125).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Eine leere Seite wird glatt gestrichen, als läge schon jemand darin.
Bus _seiteglatt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _knarzt(p, z, 0.04, 0.3, 30, 0.25, f: 700);
  _wusch(p, z, 0.4, 0.34, 0.24, Filter.band(2700, q: 0.6), ein: 0.35);
  _wusch(p, z, 1.05, 1.1, 0.3, Filter.band(1700, q: 0.6), ein: 0.35);
  return _raum(p, raum: _stube(4126), hall: 0.16, nach: 0.4);
}

/// Ein Name mit Schwung. Das letzte O bekommt ein Radio.
Bus _namenszug(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _federzug(p, z, 0.05, 0.62, 0.32, hoch: 2900);
  _federzug(p, z, 0.86, 0.9, 0.34, hoch: 2700);
  _federzug(p, z, 1.95, 0.3, 0.32, hoch: 3000);
  for (final t in const [2.5, 2.72, 2.96, 3.1]) {
    _federzug(p, z, t, 0.12, 0.28, hoch: 3200);
  }
  _stoss(p, z, 3.6, 0.4, 0.002, Filter.band(2200, q: 0.8));
  return _raum(p, raum: _stube(4127), hall: 0.14, nach: 0.4);
}

/// Halb fünf. Herr Wachsmuth klopft mit seinem Stift auf den Tresen.
Bus _stiftklopft(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (final (t, a) in const [(0.03, 0.8), (0.3, 0.9), (0.57, 1.0), (1.2, 0.35), (1.28, 0.2)]) {
    _stoss(p, z, t, 0.6 * a, 0.0018, Filter.band(2300, q: 0.7));
    _moden(p, z, t, 0.42 * a, const [(620, 1, 0.045), (1380, 0.6, 0.03), (240, 0.8, 0.06)]);
  }
  return _raum(p, raum: _hanghaus(4128), hall: 0.32, nach: 0.7);
}

/// Es brummt tief unten am Berg, kommt herauf und hupt. Sehr höflich.
Bus _schneepflug(KlangZufall z) {
  final p = Float64List(_n(8.6)), s = Schwinger(), t = Schwinger(0.3), dumpf = Filter.tief(900), schar = Filter.band(1300, q: 0.5), kratz = Wanderer(z, 12);
  for (var i = 0; i < _n(8.2); i++) {
    final x = i / musikRate, nah = math.pow(weich(x / 5.8), 1.8), gas = 1 + 0.12 * math.sin(zweiPi * 0.33 * x), f = 29 * gas;
    final m = 0.6 * s.saege(f) + 0.45 * t.saege(2.02 * f);
    final h = (0.12 + 0.88 * nah) * (x > 7.2 ? weich((8.2 - x) / 1.0) : 1);
    p[i] += h * (0.75 * dumpf.schritt(m * (0.6 + 0.4 * math.sin(zweiPi * f * x))) + 0.34 * nah * schar.schritt(z.rauschen()) * (0.6 + 0.4 * kratz.schritt()) * weich((6.4 - x) / 0.4));
  }
  // „Verzeihung, ist da jemand?“
  for (final (ab, lang) in const [(6.55, 0.16), (6.86, 0.24)]) {
    final f = Schwinger(), g = Schwinger(), form = Filter.band(900, q: 1.1);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / musikRate;
      p[_n(ab) + i] += 0.5 * form.schritt(f.saege(392) + g.saege(494)) * weich(u / 0.012) * weich((lang - u) / 0.03);
    }
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.09, dumpf: 0.75, samen: 4129), hall: 0.2, nach: 0.8);
}

/// An der Mappe hängen Eiszapfen, und jeder hat einen anderen Ton.
Bus _eiszapfen(KlangZufall z) {
  final p = Float64List(_n(2.8));
  for (var k = 0; k < 14; k++) {
    final t = 0.03 + 1.5 * math.pow(z.naechste(), 1.6), f = 2100 + 2600 * z.naechste();
    _moden(p, z, t, 0.13 * (0.5 + 0.5 * z.naechste()), [(f, 1, 0.14), (2.4 * f, 0.4, 0.06)]);
  }
  // Einer fällt ab.
  _moden(p, z, 1.9, 0.26, const [(1900, 1, 0.08), (4300, 0.6, 0.05)]);
  for (var k = 0; k < 6; k++) {
    _moden(p, z, 1.98 + 0.3 * z.naechste(), 0.1, [(3000 + 2600 * z.naechste(), 1, 0.05)]);
  }
  return _raum(p, raum: _hanghaus(4130), hall: 0.28, nach: 0.6);
}

/// Sie setzt sich auf das Besuchersofa, mitsamt dem Schnee.
Bus _sofaschnee(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _wusch(p, z, 0.03, 0.3, 0.3, Filter.band(600, q: 0.6), ein: 0.5);
  _stoss(p, z, 0.32, 1.3, 0.05, Filter.tief(240));
  for (final (t, f, a) in const [(0.4, 210.0, 0.12), (0.52, 262.0, 0.09), (0.7, 235.0, 0.06)]) {
    _quietscht(p, z, t, 0.34, a, 2.2 * f, 1.7 * f);
  }
  _wusch(p, z, 0.55, 1.1, 0.28, Filter.band(2100, q: 0.5), ein: 0.15);
  _stoss(p, z, 1.5, 0.5, 0.04, Filter.tief(320));
  _stoss(p, z, 1.85, 0.3, 0.03, Filter.tief(380));
  return _raum(p, raum: _hanghaus(4131), hall: 0.22, nach: 0.6);
}

/// Neun Streifen Klebeband, einer nach dem anderen. Niemand hilft ihr.
Bus _neunstreifen(KlangZufall z) {
  final p = Float64List(_n(10));
  var t = 0.04;
  for (var k = 0; k < 9; k++) {
    final lang = 0.3 + 0.12 * z.naechste() + (k == 8 ? 0.35 : 0), f1 = Filter.band(1900 + 90.0 * k, q: 0.7), f2 = Filter.band(850, q: 1.2);
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, u = s / lang, x = z.rauschen();
      p[_n(t) + i] += (0.5 * f1.schritt(x) + 0.3 * f2.schritt(x)) * (0.55 + 0.45 * math.sin(zweiPi * (58 + 60 * u) * s)) * weich(u / 0.1) * weich((1 - u) / 0.06);
    }
    _stoss(p, z, t + lang, 0.4, 0.003, Filter.band(2700, q: 0.7));
    t += lang + 0.34 + 0.14 * z.naechste() + (k == 7 ? 0.5 : 0);
  }
  // Das Papier rollt sich von selbst zusammen.
  _knistert(p, z, t, 0.6, 50, 0.3);
  return _raum(Float64List.sublistView(p, 0, _n(t + 0.8)), raum: _hanghaus(4132), hall: 0.25, nach: 0.6);
}

/// Im Keller legt jemand den großen Hebel um, und im ganzen Haus macht es Klack.
Bus _hausklack(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  void klack(double t, double g, double lage, double f, double tuer) {
    final p = Float64List(_n(0.6)), dumpf = Filter.tief(tuer);
    _klackt(p, z, 0.01, 1, f: f);
    for (var i = 0; i < p.length; i++) {
      p[i] = dumpf.schritt(p[i]);
    }
    b.mische(Probe.mono(p), _n(t), g: g, lage: lage);
  }

  final p = Float64List(_n(3.6));
  _hebel(p, z, 0.05, 0.6);
  _wusch(p, z, 0.2, 2.6, 0.5, Filter.band(170, q: 4), ein: 0.3);
  b.mische(Probe.mono(p), 0, g: 0.7);
  for (final (t, g, lage, f, tuer) in const [(1.1, 0.25, -0.9, 0.8, 900.0), (1.42, 0.32, 0.8, 0.95, 1300.0), (1.7, 0.45, -0.5, 1.05, 2200.0), (1.95, 0.4, 0.3, 0.88, 1700.0), (2.3, 1.0, 0.0, 1.0, 9000.0), (2.75, 0.22, -0.8, 1.1, 1100.0), (3.0, 0.15, 0.9, 0.9, 800.0)]) {
    klack(t, g, lage, f, tuer);
  }
  b.addiere(_rohrkeller(4133).hall(b), 0.45);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Drinnen fällt etwas um. Dann fliegt die Tür auf, und jemand steht im Schnee, in viel zu großen Stiefeln.
Bus _gummistiefel(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _stoss(p, z, 0.04, 0.8, 0.02, Filter.tief(500));
  for (final (t, f) in const [(0.05, 640.0), (0.2, 520.0), (0.31, 710.0), (0.46, 590.0)]) {
    _moden(p, z, t, 0.2, [(f, 1, 0.07), (2.4 * f, 0.5, 0.04)]);
  }
  _moden(p, z, 1.05, 0.25, const [(1250, 1, 0.05), (420, 0.8, 0.05)]);
  _wusch(p, z, 1.08, 0.4, 0.5, Filter.band(600, q: 0.6), ein: 0.3);
  _stoss(p, z, 1.38, 1.1, 0.03, Filter.tief(360));
  for (var k = 0; k < 6; k++) {
    final t = 1.75 + 0.36 * k;
    _stapft(p, z, t, 0.8);
    // Der Stiefel kommt immer etwas später als der Fuß.
    _wusch(p, z, t + 0.16, 0.1, 0.3, Filter.band(420, q: 2.2), ein: 0.3);
    _stoss(p, z, t + 0.24, 0.4, 0.008, Filter.band(300, q: 1.2));
  }
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.6);
}

/// Oben geht ein Fenster auf. Der Schnee vom Sims geht auch.
Bus _fensterauf(KlangZufall z) {
  final p = Float64List(_n(3.2));
  _moden(p, z, 0.03, 0.2, const [(980, 1, 0.05), (2300, 0.5, 0.03), (330, 0.8, 0.05)]);
  _stoss(p, z, 0.3, 0.5, 0.01, Filter.band(700, q: 0.7));
  _angel(p, z, 0.34, 0.5, 0.05, 420, 560, ruck: 28);
  _anGlas(p, z, 0.36, 0.25);
  _wusch(p, z, 0.75, 0.6, 0.25, Filter.band(1800, q: 0.5), ein: 0.3);
  _stoss(p, z, 1.75, 1.0, 0.05, Filter.tief(300));
  _stoss(p, z, 1.9, 0.4, 0.03, Filter.band(900, q: 0.5));
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.5);
}

/// Ein tiefes A, und es klirrt nicht. Unten am Berg fährt der erste Bus.
Bus _ersterbus(KlangZufall z) {
  final a = _tiefesaton(z, klirrt: false, v: 0.5, lang: 5.0)..filtere([() => Filter.tief(1500)]), b = Bus(_n(9.0), ring: false)..mische(Probe(a.l, a.r), 0, g: 0.8);
  final p = Float64List(_n(6.4)), s = Schwinger(), t = Schwinger(0.4), dumpf = Filter.tief(420), roll = Filter.band(380, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    final x = i / musikRate, u = x / 6.4, gang = u < 0.4 ? u / 0.4 : 0.5 + 0.5 * (u - 0.4) / 0.6, f = 30 + 26 * gang;
    p[i] = math.pow(math.sin(math.pi * u), 1.4) * (dumpf.schritt(0.5 * s.saege(f) + 0.35 * t.saege(1.5 * f)) + 0.5 * roll.schritt(z.rauschen()));
  }
  b.mische(Probe.mono(p), _n(2.5), g: 0.32, lage: 0.5);
  b.addiere(Raum.neu(1.2, vor: 0.1, dumpf: 0.8, samen: 4134).hall(b), 0.16);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Hinter der Pforte fällt ein Bleistift herunter. Er rollt bis zur Schnur.
Bus _stiftfaellt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.03, 1.0), (0.21, 0.6), (0.32, 0.35), (0.39, 0.2)]) {
    _stoss(p, z, t, 0.4 * a, 0.0015, Filter.band(3000, q: 0.7));
    _moden(p, z, t, 0.34 * a, [(1240 + 220 * z.naechste(), 1, 0.05), (2900, 0.6, 0.03), (520, 0.4, 0.03)]);
  }
  for (var t = 0.48; t < 1.5; t += 0.05 + 0.05 * (t - 0.48)) {
    _moden(p, z, t, 0.07 * (1.6 - t), [(1900 + 200 * z.naechste(), 1, 0.012), (820, 0.6, 0.016)]);
  }
  return _raum(p, raum: _hanghaus(4135), hall: 0.3, nach: 0.7);
}

/// Sie streicht ihren eigenen Aushang glatt, von oben nach unten. Es ändert nichts am Text.
Bus _aushangglatt(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _wusch(p, z, 0.04, 0.8, 0.32, Filter.band(1900, q: 0.6), ein: 0.3);
  _wusch(p, z, 1.05, 0.65, 0.26, Filter.band(1700, q: 0.6), ein: 0.3);
  _stoss(p, z, 1.72, 0.3, 0.012, Filter.band(800, q: 0.8));
  return _raum(p, raum: _hanghaus(4136), hall: 0.25, nach: 0.5);
}

/// Das Fernrohr dreht sich ein kleines Stück. Es war vorher schon scharf.
Bus _fernrohrdreht(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _quietscht(p, z, 0.04, 0.5, 0.035, 1250, 1420);
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.08 + 0.062 * k, 0.1, const [(2300, 1, 0.02), (4100, 0.5, 0.012)]);
  }
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 1.05 + 0.07 * k, 0.08, const [(2150, 1, 0.02), (3900, 0.5, 0.012)]);
  }
  return _raum(p, raum: _hanghaus(4137), hall: 0.22, nach: 0.5);
}

/// Ein Staubtuch auf Messing, das schon glänzt.
Bus _poliert(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (var k = 0; k < 7; k++) {
    final t = 0.03 + 0.34 * k;
    _wusch(p, z, t, 0.26, 0.26, Filter.band(k.isEven ? 1500 : 1250, q: 0.8), ein: 0.4);
    if (k == 2 || k == 5) _quietscht(p, z, t + 0.06, 0.13, 0.03, 1700, 1950);
  }
  _moden(p, z, 2.55, 0.12, const [(690, 1, 0.5), (1540, 0.5, 0.3)]);
  return _raum(p, raum: _rohrkeller(4138), hall: 0.28, nach: 0.7);
}

/// Ein Kissen kommt mit der Rohrpost. In fünf Teilen.
Bus _kissenrohr(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _rohrfahrt(p, z, 0.02, 0.9, 0.5);
  for (final (k, t) in const [0.95, 1.5, 2.0, 2.45, 3.3].indexed) {
    _stoss(p, z, t, 0.9 - 0.08 * k, 0.045, Filter.tief(300));
    _wusch(p, z, t - 0.12, 0.3, 0.3, Filter.band(700, q: 0.6), ein: 0.4);
  }
  // Eine Feder. Man hört sie nicht, aber alle sehen hin.
  _wusch(p, z, 3.6, 0.6, 0.03, Filter.band(5200, q: 0.8), ein: 0.5);
  return _raum(p, raum: _hanghaus(4139), hall: 0.28, nach: 0.6);
}

/// Sie summt. Es ist ein Fis, und es ist genau richtig.
Bus _fissummt(KlangZufall z) {
  final p = _stimme(z, const [(66, 1.4, 'm'), (66, 2.4, 'm')], 0.9, tuer: 1500);
  return _raum(p, raum: _hanghaus(4140), hall: 0.4, nach: 1.0);
}

/// Vierhundertvierzig Schwingungen. Alle fangen damit an.
Bus _stimmgabel(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _stoss(p, z, 0.03, 0.3, 0.006, Filter.band(700, q: 0.8));
  _moden(p, z, 0.03, 0.05, const [(2756, 1, 0.5)]);
  for (var i = 0; i < _n(4.8); i++) {
    final s = i / musikRate;
    // Erst in der Luft, dann auf dem Holz: Da wird sie auf einmal ein ganzes Klavier.
    final fuss = s < 1.1 ? 0.22 : 0.22 + 0.78 * weich((s - 1.1) / 0.03);
    p[_n(0.04) + i] += 0.32 * fuss * math.exp(-s / 2.6) * (math.sin(zweiPi * 440 * s) + (s < 1.1 ? 0 : 0.22) * math.sin(zweiPi * 880 * s)) * weich(s / 0.01) * weich((4.8 - s) / 1.2);
  }
  _stoss(p, z, 1.14, 0.2, 0.01, Filter.band(420, q: 0.9));
  return _raum(p, raum: _hanghaus(4141), hall: 0.25, nach: 1.2);
}

/// Ein Rad lehnt sich an eine Bank, mit zwei Torten in den Speichen.
Bus _radlehnt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.03 + 0.055 * k * (1 + 0.09 * k), 0.09, const [(3100, 1, 0.012), (1700, 0.6, 0.016)]);
  }
  _stoss(p, z, 1.05, 0.5, 0.008, Filter.band(700, q: 0.7));
  _moden(p, z, 1.05, 0.22, const [(410, 1, 0.12), (1130, 0.6, 0.09), (2400, 0.3, 0.06)]);
  _gloeckchenHaucht(p, z, 1.09);
  for (final (t, a) in const [(1.55, 1.0), (1.8, 0.7), (2.1, 0.4)]) {
    _stoss(p, z, t, a, 0.045, Filter.tief(330));
    _wusch(p, z, t - 0.05, 0.2, 0.2 * a, Filter.band(1500, q: 0.6), ein: 0.3);
  }
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.5);
}

/// Die Klingel sagt etwas, ohne gefragt zu sein.
void _gloeckchenHaucht(Float64List p, KlangZufall z, double t) => _moden(p, z, t, 0.07, const [(2350, 1, 0.7), (3720, 0.6, 0.45), (6100, 0.25, 0.2)]);

/// Dreimal die Klingel, wie nur einer klingelt: kurz, kurz, und dann vergisst er den Daumen.
Bus _walterklingelt(KlangZufall z) {
  final p = Float64List(_n(3.6));
  void dreht(double ab, int mal) {
    for (var k = 0; k < mal; k++) {
      _moden(p, z, ab + 0.052 * k, 0.17, const [(2350, 1, 0.6), (3720, 0.7, 0.4), (6100, 0.3, 0.18)]);
      _stoss(p, z, ab + 0.052 * k, 0.12, 0.001, Filter.hoch(3000));
    }
  }

  dreht(0.03, 4);
  dreht(0.55, 4);
  dreht(1.1, 13);
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.9);
}

/// Einmal ans Rohr geklopft. Kein Ja. Mehr.
Bus _rohreinmal(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _stoss(p, z, 0.04, 0.5, 0.003, Filter.band(1500, q: 0.7));
  _moden(p, z, 0.04, 0.5, const [(196, 1, 1.5), (541, 0.6, 0.9), (1061, 0.4, 0.5), (1750, 0.2, 0.25)]);
  return _raum(p, raum: _rohrkeller(4142), hall: 0.6, nach: 1.6);
}

/// Einunddreißig alte Leute summen ein Geburtstagslied. Eine davon bleibt auf dem Fis.
Bus _einunddreissig(KlangZufall z) {
  // „Happy Birthday“, D-Dur, vom tiefen A aus. Worte singt niemand, sonst wüsste man, welche.
  const lied = [
    (45, 0.75, 'm'), (45, 0.25, 'm'), (47, 1.0, 'm'), (45, 1.0, 'm'), (50, 1.0, 'm'), (49, 2.0, 'm'), //
    (45, 0.75, 'm'), (45, 0.25, 'm'), (47, 1.0, 'm'), (45, 1.0, 'm'), (52, 1.0, 'm'), (50, 2.0, 'm'),
    (45, 0.75, 'm'), (45, 0.25, 'm'), (57, 1.0, 'm'), (54, 1.0, 'm'), (50, 1.0, 'm'), (49, 1.0, 'm'), (47, 1.4, 'm'),
    (55, 0.75, 'm'), (55, 0.25, 'm'), (54, 1.0, 'm'), (50, 1.0, 'm'), (52, 1.0, 'm'), (50, 2.6, 'm'),
  ];
  const schlag = 0.52;
  final b = _tagesraumchor(z, lied, schlag, tuer: 1700, nach: 1.2, leute: [for (final (lage, cent, ort) in _zwoelf) (math.max(0, lage), cent, ort), (12, -30.0, -0.8), (0, 24.0, -0.3), (12, 11.0, 0.6)]);
  final fis = _stimme(z, const [(66, 4.2, 'm')], schlag, tuer: 1500), ende = lied.fold(0.0, (a, t) => a + t.$2) * schlag;
  b.mische(Probe.mono(fis), _n(ende - 4.2 * schlag + 0.6), g: 0.26, lage: 0.35);
  b.addiere(_hanghaus(4143).hall(b), 0.4);
  return b..blende(ein: 0.02, aus: 1.0);
}

/// Hundert Zettel an einer Wand, wenn jemand vorbeigeht.
Bus _hundertzettel(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false);
  for (var k = 0; k < 46; k++) {
    final u = k / 45, p = Float64List(_n(0.3));
    _wusch(p, z, 0.01, 0.16, 0.5, Filter.band(2600 + 1800 * z.naechste(), q: 0.8), ein: 0.25);
    b.mische(Probe.mono(p), _n(0.03 + 1.9 * u + 0.12 * z.naechste()), g: 0.24 * (0.4 + 0.6 * z.naechste()) * math.sin(math.pi * (0.1 + 0.85 * u)), lage: -0.8 + 1.6 * u);
  }
  b.addiere(_stube(4144).hall(b), 0.2);
  return b..blende(ein: 0.001, aus: 0.5);
}

/// Eine Glashaube wird angehoben und sehr schnell wieder hingestellt.
Bus _glashaube(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _moden(p, z, 0.04, 0.24, const [(1130, 1, 1.0), (2710, 0.6, 0.7), (4900, 0.3, 0.35)]);
  _wusch(p, z, 0.08, 0.3, 0.06, Filter.band(3200, q: 0.8), ein: 0.4);
  _moden(p, z, 1.5, 0.3, const [(1080, 1, 0.8), (2600, 0.6, 0.5), (4700, 0.35, 0.3), (330, 0.6, 0.08)]);
  _moden(p, z, 1.62, 0.12, const [(1130, 1, 0.9), (2710, 0.6, 0.6)]);
  return _raum(p, raum: _stube(4145), hall: 0.2, nach: 0.8);
}

/// Dreizehn Novemberblätter an einem Nagel, hochgeklappt wie ein Kalender.
Bus _blaetternagel(KlangZufall z) {
  final p = Float64List(_n(3.8));
  var t = 0.03;
  for (var k = 0; k < 12; k++) {
    _wusch(p, z, t, 0.16, 0.24, Filter.band(2300 + 500 * z.naechste(), q: 0.7), ein: 0.4);
    _stoss(p, z, t + 0.15, 0.22, 0.004, Filter.band(1500, q: 0.8));
    t += 0.2 + (k > 8 ? 0.1 * (k - 8) : 0);
  }
  return _raum(p, raum: _stube(4146), hall: 0.16, nach: 0.4);
}

/// Ein Hebel mit rotem Griff, eine Weiche, und die Luft nimmt die Büchse mit.
Bus _hebelzug(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _hebel(p, z, 0.05, 0.75);
  _klackt(p, z, 0.62, 0.7, f: 0.8);
  _wusch(p, z, 0.75, 0.8, 0.5, Filter.band(1100, q: 0.7), ein: 0.1);
  _rohrfahrt(p, z, 0.95, 2.8, 0.7, weg: true);
  return _raum(p, raum: _rohrkeller(4147), hall: 0.35, nach: 1.0);
}

/// Klack hinunter. Klack zurück.
Bus _zweiklack(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _klackt(p, z, 0.04, 0.9);
  _wusch(p, z, 0.12, 0.7, 0.25, Filter.band(900, q: 0.7), ein: 0.12);
  _wusch(p, z, 1.0, 0.75, 0.25, Filter.band(700, q: 0.7), ein: 0.8);
  _klackt(p, z, 1.8, 1.0, f: 1.04);
  return _raum(p, raum: _hanghaus(4148), hall: 0.32, nach: 0.8);
}

/// Das Fenster der Pforte geht zu. Dann geht es wieder auf, weil es allein zu still ist.
Bus _pfortenfenster(KlangZufall z) {
  final p = Float64List(_n(4.0));
  void schiebt(double ab, double lang, double a) {
    final f = Filter.band(520, q: 0.8), g = Filter.band(1700, q: 1.2);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen();
      p[_n(ab) + i] += a * math.pow(math.sin(math.pi * u), 0.5) * (f.schritt(x) + 0.35 * g.schritt(x)) * (0.7 + 0.3 * math.sin(zweiPi * 31 * u * lang));
    }
    _anGlas(p, z, ab + lang, 0.5 * a);
    _stoss(p, z, ab + lang, 1.0 * a, 0.01, Filter.band(480, q: 0.8));
  }

  schiebt(0.04, 0.42, 0.7);
  schiebt(2.3, 0.6, 0.45);
  return _raum(p, raum: _hanghaus(4149), hall: 0.28, nach: 0.7);
}

/// Vier Knöpfe einer Uniformjacke, und innen knistert ein Blatt, das es nicht gibt.
Bus _uniformjacke(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (var k = 0; k < 4; k++) {
    final t = 0.05 + 0.42 * k;
    _stoffreibt(p, z, t, 0.24, 0.24, f: 900);
    _stoss(p, z, t + 0.22, 0.3, 0.003, Filter.band(1500, q: 0.8));
  }
  _stoffreibt(p, z, 1.85, 0.4, 0.3, f: 700);
  _knistert(p, z, 2.3, 0.9, 26, 0.34, hoch: 1900);
  return _raum(p, raum: _stube(4150), hall: 0.16, nach: 0.4);
}

/// Einmal gepustet. Dreizehn Jahre Staub, ordentlich in Schichten.
Bus _staubpusten(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _wusch(p, z, 0.03, 0.4, 0.2, Filter.band(1500, q: 0.8), ein: 0.7);
  _wusch(p, z, 0.55, 0.8, 0.8, Filter.band(1050, q: 0.6), ein: 0.1);
  _wusch(p, z, 0.9, 1.2, 0.14, Filter.band(4200, q: 0.5), ein: 0.4);
  // Drei husten. Einer davon höflich.
  for (final (t, f, a) in const [(1.75, 520.0, 0.7), (1.98, 480.0, 0.5), (2.5, 800.0, 0.35), (2.85, 610.0, 0.5)]) {
    _stoss(p, z, t, a, 0.035, Filter.band(f, q: 1.1));
    _stoss(p, z, t, 0.6 * a, 0.02, Filter.band(2.4 * f, q: 1.0));
  }
  return _raum(p, raum: _hanghaus(4151), hall: 0.26, nach: 0.6);
}

/// Der Sessel dreht sich um. Das hat er lange nicht getan.
Bus _sesseldreht(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _knarzt(p, z, 0.04, 1.3, 26, 0.9, f: 250);
  _quietscht(p, z, 0.3, 0.8, 0.03, 520, 440);
  _stoffreibt(p, z, 0.5, 0.9, 0.16, f: 800);
  _stoss(p, z, 1.5, 0.5, 0.02, Filter.tief(300));
  return _raum(p, raum: _stube(4152), hall: 0.2, nach: 0.5);
}

/// In der Büchse rutscht etwas hin und her, sehr dünn. Einmal hin. Einmal her.
Bus _buechserutscht(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _klackt(p, z, 0.03, 0.3);
  for (final t in const [0.55, 1.35]) {
    _wusch(p, z, t, 0.3, 0.26, Filter.band(3300, q: 0.8), ein: 0.5);
    _stoss(p, z, t + 0.3, 0.4, 0.004, Filter.band(2400, q: 0.9));
    _moden(p, z, t + 0.3, 0.07, const [(690, 1, 0.35), (1540, 0.6, 0.22)]);
  }
  return _raum(p, raum: _hanghaus(4153), hall: 0.25, nach: 0.7);
}

/// Sie lacht, und dann hört sie damit auf, weil es zu laut ist. Noch.
Bus _sonjastopp(KlangZufall z) {
  final b = Bus(_n(2.8), ring: false), p = Float64List(_n(0.6));
  _wusch(p, z, 0.02, 0.4, 0.22, Filter.band(1700, q: 1.0), ein: 0.12);
  b
    ..mische(gelaechter(z, 268, 3), _n(0.02), g: 0.5)
    // Die Hand vor dem Mund.
    ..mische(Probe.mono(p), _n(0.62), g: 0.5);
  b.addiere(_hanghaus(4154).hall(b), 0.25);
  return b..blende(ein: 0.001, aus: 0.8);
}
