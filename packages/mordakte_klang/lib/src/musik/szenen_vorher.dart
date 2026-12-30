part of 'szenen.dart';

// Die gespielten Anfänge von Abendfrieden, Siegel und Zartbitter ab Kapitel 2 (`lib/geschichte/ankunft/`): Jedes Geräusch läuft
// im Takt des Bilds. Wer dort eine Zeit ändert, zieht hier mit.

Raum _garten() => Raum.neu(0.9, vor: 0.02, dumpf: 0.75, samen: 5601);
Raum _heim() => Raum.neu(0.55, vor: 0.007, dumpf: 0.6, samen: 5602);
Raum _zelt() => Raum.neu(0.28, vor: 0.003, dumpf: 0.85, samen: 5603);
Raum _marmorsaal() => Raum.neu(1.7, vor: 0.018, dumpf: 0.4, samen: 5604);

// ---------- Abendfrieden ----------

/// Giselas Knöchel an der Glastür, einmal. Die Scheibe hat Spiel im Rahmen.
Bus _scheibeklopf(KlangZufall z) {
  final p = Float64List(_n(0.7));
  _anGlas(p, z, 0.004, 0.7, f: 0.86);
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, 0.03 + 0.024 * k, 0.12 * math.pow(0.7, k).toDouble(), 0.0016, Filter.band(2600, q: 0.8));
  }
  _moden(p, z, 0.004, 0.24, const [(164, 1, 0.08), (331, 0.5, 0.05)]);
  return _raum(p, raum: _garten(), hall: 0.12, nach: 0.5);
}

/// Gummistiefel auf nassem Rasen: ein Schmatz, ein Quietschen, sie sind noch neu.
Bus _stiefelquietscht(KlangZufall z) {
  final p = Float64List(_n(0.62));
  _wusch(p, z, 0.0, 0.14, 0.3, Filter.band(850, q: 0.6), ein: 0.3);
  _blase(p, z, 0.09, 0.3, 260);
  _quietscht(p, z, 0.12, 0.2, 0.2, 820, 1290);
  _quietscht(p, z, 0.36, 0.11, 0.1, 1180, 760);
  _blase(p, z, 0.45, 0.16, 420);
  return _raum(p, raum: _garten(), hall: 0.06, nach: 0.3);
}

/// Eine höfliche Auskunft, durch eine Wand aus guten Manieren gehört. Worte gibt es nicht, nur den Tonfall.
Bus _hoeflich(KlangZufall z, List<(int, double, String)> silben, {required bool raeuspert}) {
  final p = Float64List(_n(2.5));
  var ab = 0.02;
  if (raeuspert) {
    final h = _hustet(z, 210, 0.28);
    for (var i = 0; i < h.length && i < p.length; i++) {
      p[i] += h[i];
    }
    ab = 0.62;
  }
  final s = _stimme(z, silben, 0.2, tuer: 1500);
  for (var i = 0; i < s.length && _n(ab) + i < p.length; i++) {
    p[_n(ab) + i] += 0.95 * s[i];
  }
  return _raum(p, raum: _heim(), hall: 0.18, nach: 0.4);
}

/// Jemand dreht den Hahn zu: Es quietscht, es rauscht immer weniger, und als er zu ist, ist auch der Regen aus. Danach tropfen die Bäume.
Bus _hahnzu(KlangZufall z) {
  final p = Float64List(_n(5.2)), laub = Filter.band(3100, q: 0.4), dach = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(2.7); i++) {
    final s = i / musikRate, h = weich(s / 0.25) * math.pow(weich((2.66 - s) / 2.4), 0.8), x = z.rauschen();
    p[i] += 0.3 * h * (laub.schritt(x) + 0.6 * dach.schritt(x)) * (z.naechste() < 0.02 ? 1.9 : 1);
  }
  for (final (t, f) in const [(0.3, 640.0), (0.95, 720.0), (1.6, 810.0), (2.2, 930.0)]) {
    _angel(p, z, t, 0.36, 0.42, f, f * 1.14);
  }
  _moden(p, z, 2.66, 0.4, const [(520, 1, 0.05), (1190, 0.6, 0.035), (2480, 0.3, 0.02)]);
  for (final (t, f, a) in const [(3.1, 880.0, 0.3), (3.6, 1090.0, 0.2), (4.05, 760.0, 0.26), (4.62, 980.0, 0.14)]) {
    _plitscht(p, z, t, f, a);
  }
  return _raum(p, raum: _garten(), hall: 0.16, nach: 0.6);
}

/// Eine Lampe unter Wasser geht an: Es summt himmelblau, und eine Luftblase macht Platz.
Bus _beckenlampe(KlangZufall z) {
  final p = Float64List(_n(1.2)), wasser = Filter.tief(900);
  _stoss(p, z, 0.004, 0.4, 0.003, Filter.band(900, q: 0.8));
  for (var i = 0; i < _n(1.1); i++) {
    final s = i / musikRate, w = 1 + 0.004 * math.sin(zweiPi * 3.1 * s);
    p[i] += 0.16 * weich(s / 0.12) * weich((1.1 - s) / 0.8) * (math.sin(zweiPi * 392 * w * s) + 0.5 * math.sin(zweiPi * 589 * s) + 0.25 * math.sin(zweiPi * 100 * s));
  }
  _blase(p, z, 0.2, 0.34, 540);
  _blase(p, z, 0.33, 0.24, 760);
  wasser.lauf(p);
  return _raum(p, raum: _garten(), hall: 0.2, nach: 0.7);
}

/// Ein Salatkopf nach fünf Wochen Gießverbot. Er raschelt, wo er früher geknackt hat, und lässt sich sinken.
Bus _salatseufzt(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _papierzug(p, z, 0.02, 0.8, 0.3, hell: 2700);
  _knistert(p, z, 0.1, 1.2, 26, 0.14, hoch: 2300);
  _atmet(p, z, 0.5, 1.1, 0.26, 1500, 620, ein: 0.25);
  _stoss(p, z, 1.62, 0.2, 0.03, Filter.tief(700));
  return _raum(p, raum: _garten(), hall: 0.08, nach: 0.4);
}

// Acht Leute schlafen, und es klingt wie acht Kaffeemaschinen. Vier davon hört man einzeln.

/// Der Filter: Es röchelt, es tropft, am Ende spuckt es.
Bus _schnarchfilter(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _schnarcht(p, z, 0.02, 2.0, const []);
  for (var t = 0.5; t < 1.9; t += 0.05 + 0.07 * z.naechste()) {
    _blase(p, z, t, 0.14 + 0.12 * z.naechste(), 300 + 380 * z.naechste());
  }
  for (final t in const [2.0, 2.18, 2.42]) {
    _plitscht(p, z, t, 900, 0.14);
  }
  return _raum(p, raum: _heim(), hall: 0.14, nach: 0.4);
}

/// Die Mühle: Sie mahlt ein und lässt beim Ausatmen noch drei Bohnen durch.
Bus _schnarchmuehle(KlangZufall z) {
  final p = Float64List(_n(2.4)), koerper = Filter.band(420, q: 0.9), korn = Filter.band(2100, q: 0.8), s = Schwinger();
  for (var i = 0; i < _n(1.3); i++) {
    final u = i / _n(1.3), x = (s.saege(58 + 24 * math.sin(math.pi * u)) + 0.6 * z.rauschen()) * (0.55 + 0.45 * math.sin(zweiPi * 17 * i / musikRate));
    p[i] += math.pow(math.sin(math.pi * u), 0.8) * (0.62 * koerper.schritt(x) + 0.16 * korn.schritt(z.rauschen()));
  }
  for (final t in const [1.62, 1.75, 1.98]) {
    _knackt(p, z, t, 0.3, hell: 0.8, risse: 4);
  }
  return _raum(p, raum: _heim(), hall: 0.14, nach: 0.4);
}

/// Die Espressomaschine: Druck aufbauen, zischen, und ganz zuletzt ein Pfeifen, auf das sie stolz ist.
Bus _schnarchsieb(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _schnarcht(p, z, 0.02, 1.2, const []);
  _wusch(p, z, 1.05, 0.95, 0.3, Filter.band(3300, q: 0.5), ein: 0.12);
  var ph = 0.0;
  for (var i = 0; i < _n(0.7); i++) {
    final u = i / _n(0.7);
    ph += zweiPi * (1290 + 260 * u + 26 * math.sin(zweiPi * 6 * u)) / musikRate;
    p[_n(1.7) + i] += 0.09 * math.sin(math.pi * u) * (math.sin(ph) + 0.3 * math.sin(2 * ph));
  }
  return _raum(p, raum: _heim(), hall: 0.14, nach: 0.4);
}

/// Die kleine Kanne auf dem Herd: Sie blubbert, hebt den Deckel und legt ihn wieder hin.
Bus _schnarchkanne(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (var t = 0.04; t < 1.7; t += 0.075 + 0.05 * z.naechste()) {
    final u = t / 1.7;
    _blase(p, z, t, 0.3 * math.sin(math.pi * (0.15 + 0.8 * u)), 190 + 130 * u + 60 * z.naechste(), lang: 0.09);
  }
  _schnarcht(p, z, 0.3, 1.4, const []);
  for (final (t, a) in const [(1.76, 0.4), (1.86, 0.24), (1.93, 0.14), (1.98, 0.09)]) {
    _moden(p, z, t, a, const [(1240, 1, 0.09), (2710, 0.6, 0.06), (4300, 0.3, 0.035)]);
  }
  return _raum(p, raum: _heim(), hall: 0.14, nach: 0.4);
}

/// Ein Zacken auf dem Papier: Der Schreiber hat etwas gemerkt und beruhigt sich sofort wieder.
Bus _zacken(KlangZufall z) {
  final p = Float64List(_n(1.1));
  _wusch(p, z, 0.0, 1.0, 0.04, Filter.band(3600, q: 0.7), ein: 0.1);
  _stoss(p, z, 0.32, 0.6, 0.012, Filter.band(2700, q: 0.8));
  _stoss(p, z, 0.36, 0.5, 0.016, Filter.band(1900, q: 0.8));
  _moden(p, z, 0.32, 0.26, const [(1650, 1, 0.03), (3180, 0.6, 0.02)]);
  _moden(p, z, 0.41, 0.16, const [(1490, 1, 0.03), (2900, 0.6, 0.02)]);
  return _raum(p, raum: _heim(), hall: 0.1, nach: 0.3);
}

/// Der Schlag auf dem Band: kein Zacken, nur etwas Dumpfes, das durch den Boden kommt, und das Rauschen, in dem es liegt.
Bus _dumpferschlag(KlangZufall z) {
  final p = Float64List(_n(1.7)), band = Filter.band(3400, q: 0.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.05 * weich(s / 0.2) * weich((1.7 - s) / 0.3) * band.schritt(z.rauschen());
  }
  _moden(p, z, 0.5, 1.0, const [(52, 1, 0.22), (84, 0.7, 0.16), (139, 0.3, 0.08)]);
  _stoss(p, z, 0.5, 0.5, 0.03, Filter.tief(210));
  return _raum(p, raum: _garten(), hall: 0.18, nach: 0.5);
}

/// Spatzen baden in einer Pfütze, ohne Genehmigung.
Bus _spatzenbad(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (final (ab, zahl) in const [(0.03, 9), (0.72, 12)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + 0.036 * k;
      _stoss(p, z, t, 0.3 * math.sin(math.pi * (k + 1) / (zahl + 1)), 0.006, Filter.band(2300 + 900 * z.naechste(), q: 0.7));
      if (k.isEven) _blase(p, z, t, 0.12, 900 + 900 * z.naechste(), lang: 0.03);
    }
  }
  final b = _raum(p, raum: _garten(), hall: 0.06, nach: 0.4);
  _tschilpt(b, z, 0.38, 0.4, 0.5, -0.3);
  _tschilpt(b, z, 1.2, 0.6, 0.6, 0.35);
  return b;
}

/// Die Butterdose geht um den Tisch. Jeder schiebt sie einen Platz weiter, und der Deckel hat dazu jedes Mal ein kleines Wort.
Bus _butterreise(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (var k = 0; k < 5; k++) {
    final t = 0.1 + 0.8 * k;
    _wusch(p, z, t, 0.42, 0.16, Filter.band(700 + 60.0 * k, q: 0.7), ein: 0.3);
    _knarzt(p, z, t + 0.04, 0.3, 70, 0.05, f: 980);
    for (final (d, a) in const [(0.4, 0.42), (0.45, 0.24), (0.49, 0.14)]) {
      _moden(p, z, t + d, a, [(2180.0 + 45 * k, 1, 0.16), (3620, 0.6, 0.1), (5740, 0.3, 0.05)]);
    }
  }
  return _raum(p, raum: _garten(), hall: 0.08, nach: 0.4);
}

/// Ein Tomatenblatt wird angehoben, bleibt einen Augenblick aus Höflichkeit oben und fällt wieder.
Bus _tomateschlapp(KlangZufall z) {
  final p = Float64List(_n(2.3));
  _papierzug(p, z, 0.02, 0.5, 0.24, hell: 2100);
  _knarzt(p, z, 0.1, 0.5, 30, 0.07, f: 1500);
  _wusch(p, z, 1.5, 0.22, 0.2, Filter.band(1300, q: 0.6), ein: 0.4);
  for (final (t, a) in const [(1.7, 0.5), (1.84, 0.24), (1.93, 0.1)]) {
    _stoss(p, z, t, a, 0.012, Filter.band(620, q: 0.6));
  }
  return _raum(p, raum: _garten(), hall: 0.06, nach: 0.3);
}

/// Die kleinste Münze der Stadt, nach vierzig Minuten gefunden: Sie klingt, als wäre sie die ganze Zeit da gewesen.
Bus _kleinemuenze(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _wusch(p, z, 0.0, 0.34, 0.14, Filter.band(900, q: 0.5), ein: 0.3);
  for (final (t, a) in const [(0.4, 0.5), (0.62, 0.34), (0.76, 0.22), (0.85, 0.15), (0.91, 0.1), (0.95, 0.08), (0.98, 0.06)]) {
    _moden(p, z, t, a, const [(5230, 1, 0.24), (8410, 0.5, 0.14), (11900, 0.2, 0.07)]);
    _stoss(p, z, t, 0.2 * a, 0.0008, Filter.hoch(3000));
  }
  return _raum(p, raum: _marmorsaal(), hall: 0.14, nach: 0.8);
}

/// Ein Busch bekommt seinen Strickmantel zu: Wolle, Zweige, und ein Knopf, der sein Loch sucht und findet.
Bus _strickmantel(KlangZufall z) {
  final p = Float64List(_n(1.0));
  _wusch(p, z, 0.0, 0.42, 0.24, Filter.band(620, q: 0.5), ein: 0.35);
  _knistert(p, z, 0.06, 0.5, 30, 0.2, hoch: 1700);
  _stoss(p, z, 0.56, 0.3, 0.008, Filter.tief(1100));
  _moden(p, z, 0.56, 0.2, const [(640, 1, 0.03), (1420, 0.5, 0.02)]);
  _stoss(p, z, 0.68, 0.14, 0.03, Filter.band(2200, q: 0.5));
  return _raum(p, raum: _garten(), hall: 0.05, nach: 0.3);
}

// ---------- Siegel ----------

/// Der Sturm redet und redet. Dann geht irgendwo eine Tür auf, und er hört mitten im Wort auf.
Bus _sturmabbruch(KlangZufall z) {
  final p = Float64List(_n(5.1)), ende = 3.62;
  _bruell(p, z, 0, ende + 0.05, (s) => (0.42 + 0.3 * weich(s / 2.6) + 0.12 * math.sin(zweiPi * 0.7 * s)) * (s < ende ? 1 : 0));
  for (var t = 0.2; t < ende; t += 0.16 + 0.22 * z.naechste()) {
    _moden(p, z, t, 0.2 * z.naechste(), const [(190, 1, 0.07), (430, 0.6, 0.04), (1240, 0.3, 0.02)]);
  }
  for (var i = _n(ende - 0.012); i < _n(ende + 0.05); i++) {
    p[i] *= weich((ende + 0.012 - i / musikRate) / 0.024);
  }
  // Was noch in der Luft war, muss jetzt irgendwohin.
  _knistert(p, z, ende + 0.1, 0.9, 40, 0.1, hoch: 3000);
  _moden(p, z, ende + 0.62, 0.22, const [(1320, 1, 0.12), (2850, 0.5, 0.07)]);
  return _raum(p, raum: _zelt(), hall: 0.1, nach: 0.3);
}

/// Ein Auge voll Sand geht auf. Man hört es nur selbst.
Bus _sandlid(KlangZufall z) {
  final p = Float64List(_n(0.8));
  _knistert(p, z, 0.01, 0.34, 90, 0.24, hoch: 3300);
  _wusch(p, z, 0.02, 0.3, 0.1, Filter.band(2300, q: 0.6), ein: 0.4);
  _blase(p, z, 0.4, 0.14, 1250, lang: 0.03);
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.46 + 0.03 * k, 0.07, 0.002, Filter.band(3900, q: 0.8));
  }
  return _raum(p, raum: _zelt(), hall: 0.03, nach: 0.2);
}

/// Ein Kamel hat eine Beschwerde. [f] ist seine Größe.
Bus _kamelklagt(KlangZufall z, double f, double lang) {
  final p = Float64List(_n(lang + 0.5)), s = Schwinger(), kehle = Filter.band(f * 4.6, q: 1.2), nase = Filter.band(f * 9.5, q: 1.5), w = Wanderer(z, 16);
  for (var i = 0; i < _n(lang); i++) {
    final u = i / _n(lang), t = i / musikRate, h = f * (0.86 + 0.34 * math.sin(math.pi * math.pow(u, 0.7)) - 0.16 * u);
    // Es gurgelt, weil es dabei weiterkaut.
    final gurgel = 0.45 + 0.55 * math.pow(0.5 + 0.5 * math.sin(zweiPi * (13 + 5 * u) * t), 1.6);
    final x = s.saege(h * (1 + 0.03 * w.schritt())) + 0.35 * z.rauschen();
    p[i] += 0.8 * weich(u / 0.12) * weich((1 - u) / 0.3) * gurgel * (kehle.schritt(x) + 0.6 * nase.schritt(x));
  }
  _wusch(p, z, lang + 0.02, 0.34, 0.2, Filter.band(700, q: 0.6), ein: 0.2);
  return _raum(p, raum: Raum.neu(1.4, vor: 0.05, dumpf: 0.8, samen: 5605), hall: 0.16, nach: 0.8);
}

/// Vanille, mitten in der Wüste: süß, weich und vollkommen unschuldig. Darunter ein Ton, der nicht dazugehört.
Bus _vanille(KlangZufall z) {
  final b = Bus(_n(3.4), ring: false);
  for (final (i, m) in const [76, 80, 83, 87, 92].indexed) {
    b.mische(celesta(frequenz(m), 1.2, 0.42, z), _n(0.05 + 0.17 * i), g: 0.5, lage: -0.4 + 0.2 * i);
  }
  final p = Float64List(_n(3.2));
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.9) * weich((3.2 - s) / 1.4);
    p[i] += 0.05 * h * (math.sin(zweiPi * 329.6 * s) + math.sin(zweiPi * 415.3 * s) + 0.8 * math.sin(zweiPi * 493.9 * s) * (1 + 0.2 * math.sin(zweiPi * 4 * s)));
    p[i] += 0.045 * weich((s - 1.5) / 0.7) * weich((3.2 - s) / 0.9) * math.sin(zweiPi * 233.1 * s * (1 + 0.0004 * math.sin(zweiPi * 0.8 * s)));
  }
  b.mische(Probe.mono(p), 0, g: 0.8);
  b.addiere(Raum.neu(1.8, vor: 0.02, dumpf: 0.5, samen: 5606).hall(b), 0.3);
  b.blende(ein: 0.002, aus: 0.4);
  return b;
}

/// Sterne, die zusammengehören: Einer nach dem anderen geht an, und dann ist es eine Königin.
Bus _sternkoenigin(KlangZufall z) {
  final b = Bus(_n(4.2), ring: false);
  for (final (i, (t, m)) in const [(0.05, 81), (0.36, 88), (0.62, 85), (0.98, 93), (1.22, 90), (1.62, 97)].indexed) {
    b.mische(celesta(frequenz(m), 0.9, 0.3 + 0.04 * i, z), _n(t), g: 0.4, lage: 0.7 * math.sin(1.9 * i));
  }
  for (final m in const [57, 64, 69, 73]) {
    b.mische(vibraphon(frequenz(m), 1.8, 0.4, z), _n(2.05), g: 0.4);
  }
  b.addiere(Raum.neu(2.4, vor: 0.03, dumpf: 0.45, samen: 5607).hall(b), 0.4);
  b.blende(ein: 0.002, aus: 0.7);
  return b;
}

/// Ein Knopf sieht dich an. Er hat vier Löcher und blinzelt mit zweien.
Bus _knopfblick(KlangZufall z) {
  final p = Float64List(_n(0.5));
  for (final (t, f) in const [(0.004, 1.0), (0.13, 1.19)]) {
    _moden(p, z, t, 0.4, [(1160 * f, 1, 0.05), (2540 * f, 0.6, 0.03), (4300 * f, 0.2, 0.014)]);
    _stoss(p, z, t, 0.16, 0.0012, Filter.hoch(1800));
  }
  return _raum(p, raum: _zelt(), hall: 0.12, nach: 0.3);
}

/// Einen Knopf aus dem Sand heben und zu den anderen in die Hand legen.
Bus _knopfheben(KlangZufall z) {
  final p = Float64List(_n(0.7));
  _knistert(p, z, 0.0, 0.2, 60, 0.2, hoch: 2600);
  for (final (t, f) in const [(0.3, 1.0), (0.34, 1.32), (0.39, 0.84)]) {
    _moden(p, z, t, 0.3, [(1480 * f, 1, 0.03), (3050 * f, 0.5, 0.02)]);
  }
  return _raum(p, raum: _zelt(), hall: 0.05, nach: 0.2);
}

/// Etwas wird in den Teig gedrückt, das ihn zeichnet: Er gibt nach, und beim Herausziehen macht er ein Geräusch, für das er nichts kann.
Bus _stempelteig(KlangZufall z) {
  final p = Float64List(_n(0.6));
  _stoss(p, z, 0.004, 0.5, 0.026, Filter.tief(420));
  _wusch(p, z, 0.02, 0.16, 0.16, Filter.band(760, q: 0.7), ein: 0.4);
  _blase(p, z, 0.3, 0.34, 330, lang: 0.05);
  _knistert(p, z, 0.32, 0.1, 40, 0.08, hoch: 2300);
  return _raum(p, raum: _zelt(), hall: 0.05, nach: 0.2);
}

/// Die Laternen am langen Seil fangen an zu nicken, erst eine, dann alle, von links nach rechts.
Bus _laternenseil(KlangZufall z) {
  final b = Bus(_n(4.6), ring: false);
  final wind = Float64List(_n(4.4));
  _hoehenwind(wind, z, 0, 4.3, 0.12);
  b.mische(Probe.mono(wind), 0, g: 0.6);
  for (var k = 0; k < 9; k++) {
    final p = Float64List(_n(2.4)), ab = 0.4 + 0.27 * k;
    for (var m = 0; m < 5; m++) {
      _moden(p, z, 0.42 * m + 0.03 * z.naechste(), 0.24 * math.pow(0.8, m), [(1750.0 + 130 * (k % 4), 1, 0.12), (3310, 0.6, 0.08), (5200, 0.2, 0.04)]);
      _knarzt(p, z, 0.42 * m + 0.2, 0.09, 40, 0.07, f: 740 + 40.0 * k);
    }
    b.mische(Probe.mono(p), _n(ab), g: 0.4, lage: -0.8 + 0.2 * k);
  }
  b.addiere(_garten().hall(b), 0.12);
  b.blende(ein: 0.01, aus: 0.7);
  return b;
}

/// Ein Sonnenbrand geht ab, in einem Streifen, wie ein alter Fahrplan. Es tut nicht weh. Es klingt nur so.
Bus _sonnenbrand(KlangZufall z) {
  final p = Float64List(_n(0.95));
  _wusch(p, z, 0.02, 0.6, 0.12, Filter.band(3500, q: 0.6), ein: 0.5);
  for (var t = 0.03; t < 0.6; t += 0.009 + 0.01 * z.naechste()) {
    _stoss(p, z, t, 0.09 + 0.14 * t, 0.0016, Filter.band(2500 + 1900 * t, q: 0.9));
  }
  _stoss(p, z, 0.63, 0.3, 0.004, Filter.band(1900, q: 0.7));
  _atmet(p, z, 0.7, 0.2, 0.12, 1700, 2100, ein: 0.4);
  return _raum(p, raum: _zelt(), hall: 0.03, nach: 0.2);
}

/// Ein Bleistift unterstreicht einen Satz, zum zweiten Mal, und hält am Ende an, weil er davon nicht wahrer wird.
Bus _unterstreicht(KlangZufall z) {
  final p = Float64List(_n(0.95)), papier = Filter.band(2400, q: 0.6), brett = Filter.band(520, q: 0.8), w = Wanderer(z, 50);
  for (var i = 0; i < _n(0.62); i++) {
    final u = i / _n(0.62), x = z.rauschen() * (0.7 + 0.5 * w.schritt());
    p[i] += 0.32 * weich(u / 0.06) * weich((1 - u) / 0.03) * (0.6 + 0.5 * u) * (papier.schritt(x) + 0.5 * brett.schritt(x));
  }
  _moden(p, z, 0.63, 0.3, const [(880, 1, 0.02), (2100, 0.5, 0.012), (210, 0.6, 0.04)]);
  return _raum(p, raum: _zelt(), hall: 0.06, nach: 0.25);
}

/// Vier Federn schreiben nebeneinanderher. Dann schlägt eine Tür zu, mitten im Satz, und keine schreibt weiter.
Bus _satzzu(KlangZufall z) {
  final p = Float64List(_n(6.2)), ende = 4.0;
  for (final (f, a) in const [(3100.0, 0.16), (3700.0, 0.12), (2600.0, 0.14), (4200.0, 0.1)]) {
    for (var t = 0.05 + 0.2 * z.naechste(); t < ende - 0.5; t += 0.55 + 0.25 * z.naechste()) {
      _federzug(p, z, t, 0.4, a, hoch: f);
    }
  }
  for (var i = _n(ende - 0.01); i < p.length; i++) {
    p[i] = 0;
  }
  _moden(p, z, ende, 1.0, const [(63, 1, 0.3), (108, 0.8, 0.22), (187, 0.5, 0.13), (420, 0.3, 0.07)]);
  _stoss(p, z, ende, 0.8, 0.014, Filter.tief(1400));
  _stoss(p, z, ende + 0.02, 0.3, 0.12, Filter.band(500, q: 0.5));
  // Vier Blätter merken es auch.
  _papierzug(p, z, ende + 0.12, 0.6, 0.2);
  return _raum(p, raum: _marmorsaal(), hall: 0.2, nach: 1.0);
}

/// Eine Hochzeit in einem Dorf an der Straße: Trommeln, Schellen, viele Hände, und jemand auf dem Rücken eines Esels ist eingeladen.
Bus _wuestenhochzeit(KlangZufall z) {
  final p = Float64List(_n(5.0));
  // Dum tak a tak, dum a tak a.
  const takt = [(0.0, true), (0.25, false), (0.5, false), (0.75, true), (1.0, true), (1.25, false), (1.5, false), (1.75, false)];
  for (var k = 0; k < 3; k++) {
    for (final (s, tief) in takt) {
      final t = 0.05 + 1.44 * k + 0.72 * s;
      if (tief) {
        _moden(p, z, t, 0.7, const [(82, 1, 0.16), (131, 0.5, 0.1), (214, 0.3, 0.05)]);
      } else {
        _moden(p, z, t, 0.3, const [(410, 1, 0.05), (880, 0.7, 0.035), (1720, 0.4, 0.02)]);
      }
      _moden(p, z, t + 0.004, 0.05, const [(5200, 1, 0.07), (7100, 0.7, 0.05)]);
    }
    for (final s in const [0.5, 1.5]) {
      for (var h = 0; h < 9; h++) {
        _stoss(p, z, 0.05 + 1.44 * k + 0.72 * s + 0.035 * z.naechste(), 0.1, 0.005, Filter.band(1300 + 800 * z.naechste(), q: 0.8));
      }
    }
  }
  // Drei Tanten jubeln, so hoch sie können.
  for (final (ab, f) in const [(1.3, 1180.0), (1.42, 1320.0), (1.6, 1050.0)]) {
    var ph = 0.0;
    for (var i = 0; i < _n(1.6); i++) {
      final u = i / _n(1.6), s = i / musikRate;
      ph += zweiPi * f * (1 + 0.13 * math.sin(zweiPi * 8.5 * s)) / musikRate;
      p[_n(ab) + i] += 0.045 * math.sin(math.pi * u) * (math.sin(ph) + 0.4 * math.sin(2 * ph) + 0.2 * math.sin(3 * ph));
    }
  }
  final weg = Filter.tief(2600);
  weg.lauf(p);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.04, dumpf: 0.7, samen: 5608), hall: 0.3, nach: 0.8);
}

/// Drinnen singt jemand beim Wischen: eine Zeile, zwei Züge mit dem Lappen, und der Eimer hört zu. [k] ist die wievielte.
Bus _wischlied(KlangZufall z, int k) {
  const zeilen = [
    [(57, 1.0, 'a'), (60, 0.5, 'a'), (62, 0.5, 'o'), (63, 1.0, 'a'), (62, 1.6, 'a')],
    [(62, 1.0, 'a'), (63, 0.5, 'e'), (65, 0.5, 'a'), (63, 0.5, 'o'), (62, 0.5, 'a'), (60, 1.6, 'o')],
    [(60, 0.5, 'a'), (62, 0.5, 'a'), (60, 0.5, 'e'), (58, 0.5, 'o'), (57, 2.4, 'a')],
  ];
  final p = Float64List(_n(3.1)), s = _stimme(z, [for (final (m, d, v) in zeilen[k]) (m, d, v)], 0.42, tuer: 1700);
  for (var i = 0; i < s.length && i < p.length; i++) {
    p[i] += 1.0 * s[i];
  }
  _wusch(p, z, 0.2, 0.8, 0.13, Filter.band(1100, q: 0.5), ein: 0.4);
  _wusch(p, z, 1.3, 0.8, 0.13, Filter.band(950, q: 0.5), ein: 0.4);
  if (k == 2) {
    _eimerblech(p, z, 2.5, 0.3);
    _plitscht(p, z, 2.62, 620, 0.3);
  }
  return _raum(p, raum: _marmorsaal(), hall: 0.4, nach: 1.1);
}

// ---------- Zartbitter ----------

/// Der letzte Riegel vom Tor, so groß wie ein Klavier. Als er einrastet, klingt auch eines mit.
Bus _torklavier(KlangZufall z) {
  final b = Bus(_n(4.8), ring: false), p = Float64List(_n(4.4));
  _angel(p, z, 0.0, 0.4, 0.2, 120, 86);
  _moden(p, z, 0.42, 1.2, const [(46, 1, 0.5), (71, 0.8, 0.36), (118, 0.6, 0.24), (236, 0.4, 0.13), (512, 0.25, 0.08)]);
  _stoss(p, z, 0.42, 0.9, 0.02, Filter.tief(1200));
  for (var k = 0; k < 6; k++) {
    _moden(p, z, 0.56 + 0.07 * k, 0.24 * math.pow(0.72, k), const [(760, 1, 0.05), (1830, 0.6, 0.03)]);
  }
  b.mische(Probe.mono(p), 0, g: 0.9);
  for (final (i, m) in const [33, 40, 45, 52, 57, 61, 64].indexed) {
    b.mische(barklavier(frequenz(m), 2.4, 0.22, z), _n(0.44 + 0.004 * i), g: 0.42, lage: -0.5 + 0.16 * i);
  }
  b.addiere(Raum.neu(2.2, vor: 0.02, dumpf: 0.55, samen: 5609).hall(b), 0.34);
  b.blende(ein: 0.001, aus: 0.9);
  return b;
}

/// Balduin unterhält zwei Schutzleute, und zwar durchs Schlüsselloch. [k] ist die wievielte Geschichte.
Bus _schluessellochplausch(KlangZufall z, int k) {
  final p = Float64List(_n(2.4)), hell = Filter.hoch(520), eng = Filter.band(1300, q: 0.9);
  const reden = [
    [(55, 0.6, 'a'), (57, 0.5, 'o'), (55, 0.5, 'a'), (52, 0.9, 'a')],
    [(52, 0.5, 'o'), (55, 0.5, 'a'), (59, 0.7, 'a'), (57, 0.4, 'e'), (52, 0.8, 'o')],
    [(57, 0.4, 'e'), (57, 0.4, 'a'), (60, 0.9, 'o'), (50, 1.0, 'a')],
  ];
  final s = _stimme(z, [for (final (m, d, v) in reden[k]) (m, d, v)], 0.36, tuer: 2300);
  for (var i = 0; i < s.length && i < p.length; i++) {
    p[i] += 1.5 * eng.schritt(hell.schritt(s[i]));
  }
  // Draußen lacht jemand, der eigentlich im Dienst ist, und stampft sich dabei die Füße warm.
  for (var h = 0; h < 3 + k; h++) {
    final s = Schwinger(), offen = Filter.band(640, q: 1.4), weit = Filter.band(1150, q: 1.6), f = (112 + 14 * k) * (1 - 0.04 * h);
    for (var i = 0; i < _n(0.13); i++) {
      final u = i / _n(0.13), x = s.saege(f * (1.12 - 0.2 * u)) + 0.5 * z.rauschen();
      p[_n(1.24 + 0.17 * h) + i] += 0.55 * math.exp(-h / 3.5) * weich(u / 0.12) * weich((1 - u) / 0.45) * (offen.schritt(x) + 0.7 * weit.schritt(x));
    }
  }
  _stoss(p, z, 1.5, 0.16, 0.04, Filter.band(1800, q: 0.5));
  _stoss(p, z, 1.86, 0.14, 0.04, Filter.band(1700, q: 0.5));
  return _raum(p, raum: _garten(), hall: 0.1, nach: 0.4);
}

/// Es schlägt eins, und die Glocke am Tor tut es ganz leise, als wüsste sie Bescheid.
Bus _toreins(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _angel(p, z, 0.0, 0.3, 0.05, 260, 300);
  _turm(p, z, 0.4, 349.2, 0.4, lang: 0.8);
  // Der Klöppel bleibt vorsichtshalber gleich liegen.
  _stoss(p, z, 0.4, 0.12, 0.004, Filter.tief(1600));
  _moden(p, z, 0.52, 0.06, const [(690, 1, 0.05), (1410, 0.6, 0.03)]);
  return _raum(p, raum: Raum.neu(1.8, vor: 0.03, dumpf: 0.7, samen: 5610), hall: 0.3, nach: 1.2);
}

/// Wie es wäre, von Valentin auf ein Regal gestellt zu werden: hoch, höher, ab. Die Hasen rücken zusammen.
Bus _insregal(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false), p = Float64List(_n(5.0));
  for (final (i, m) in const [48, 52, 55, 60, 64, 67, 72, 76].indexed) {
    b.mische(pizzicato(frequenz(m), 0.2, 0.55 + 0.03 * i, z), _n(1.15 + 0.2 * i), g: 0.7, lage: -0.3 + 0.08 * i);
  }
  _wusch(p, z, 0.9, 1.9, 0.16, Filter.band(520, q: 0.7), ein: 0.6);
  _moden(p, z, 3.0, 0.5, const [(118, 1, 0.1), (246, 0.6, 0.06), (530, 0.3, 0.03)]);
  // Hohle Schokolade klackt leise und nie zweimal gleich.
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 3.08 + 0.09 * k + 0.03 * z.naechste(), 0.2 * math.pow(0.86, k), [(980.0 + 160 * z.naechste(), 1, 0.03), (2100, 0.4, 0.018)]);
  }
  b.mische(Probe.mono(p), 0, g: 0.9);
  b.mische(celesta(frequenz(84), 0.6, 0.4, z), _n(3.9), g: 0.4, lage: 0.4);
  b.addiere(_marmorsaal().hall(b), 0.24);
  b.blende(ein: 0.002, aus: 0.5);
  return b;
}

/// Eine Feder taucht in ein Tintenfass, in dem die ganze Nacht ist. Der letzte Tropfen überlegt es sich.
Bus _nachttinte(KlangZufall z) {
  final p = Float64List(_n(1.3));
  _moden(p, z, 0.004, 0.24, const [(2730, 1, 0.1), (4410, 0.5, 0.06), (6900, 0.2, 0.03)]);
  _blase(p, z, 0.12, 0.44, 300, lang: 0.09);
  _blase(p, z, 0.24, 0.2, 420);
  _moden(p, z, 0.46, 0.14, const [(2690, 1, 0.09), (4350, 0.5, 0.05)]);
  _plitscht(p, z, 0.86, 980, 0.3);
  return _raum(p, raum: _heim(), hall: 0.12, nach: 0.4);
}

/// Die Wächteruhr hat etwas zu sagen. Sie tickt, holt Luft, tickt schneller, und dann traut sie sich doch nicht.
Bus _waechteruhr(KlangZufall z) {
  final p = Float64List(_n(2.9));
  void tick(double t, double a, double f) {
    _moden(p, z, t, 0.4 * a, [(1650 * f, 1, 0.03), (3240 * f, 0.6, 0.018), (460, 0.5, 0.03)]);
    _stoss(p, z, t, 0.2 * a, 0.0012, Filter.hoch(2200));
  }

  for (final (t, a, f) in const [(0.02, 0.8, 1.0), (0.52, 0.8, 0.9), (1.02, 0.9, 1.0), (1.2, 0.7, 1.12), (1.32, 0.8, 1.18), (1.42, 0.9, 1.24), (1.5, 1.0, 1.3), (2.5, 0.6, 0.9)]) {
    tick(t, a, f);
  }
  // Das Schnarrwerk, das vor dem Klingeln kommt. Es kommt nur bis hierhin.
  for (var t = 1.56; t < 1.9; t += 0.022) {
    _stoss(p, z, t, 0.16, 0.003, Filter.band(1500, q: 0.9));
  }
  _moden(p, z, 1.92, 0.16, const [(2210, 1, 0.3), (4480, 0.4, 0.14)]);
  return _raum(p, raum: _heim(), hall: 0.12, nach: 0.4);
}

/// Eine Schneeflocke landet und geht auf Zehenspitzen weiter. [hoch] ist, welche.
Bus _flockenfuss(KlangZufall z, int hoch) {
  final b = Bus(_n(1.1), ring: false), p = Float64List(_n(0.6));
  _wusch(p, z, 0.0, 0.16, 0.05, Filter.band(5200, q: 0.6), ein: 0.4);
  b.mische(celesta(frequenz(hoch), 0.5, 0.26, z), _n(0.15), g: 0.5);
  for (final (i, t) in const [0.34, 0.45, 0.56].indexed) {
    _stoss(p, z, t, 0.06, 0.006, Filter.band(3300, q: 0.7));
    b.mische(celesta(frequenz(hoch + const [5, 3, 7][i]), 0.12, 0.12, z), _n(t), g: 0.3);
  }
  b.mische(Probe.mono(p), 0, g: 1);
  b.addiere(Raum.neu(1.1, vor: 0.02, dumpf: 0.5, samen: 5611).hall(b), 0.3);
  b.blende(ein: 0.002, aus: 0.3);
  return b;
}

/// Unter der Schokoladendecke schläft eine Maus. Sie schnarcht, so gut sie kann.
Bus _mausschlaeft(KlangZufall z) {
  final p = Float64List(_n(4.0));
  // Die Decke löst sich vom Marmor.
  _knarzt(p, z, 0.0, 0.9, 26, 0.1, f: 1100);
  _knackt(p, z, 0.95, 0.24, hell: 0.9);
  for (final ab in const [1.3, 2.6]) {
    for (var i = 0; i < _n(0.5); i++) {
      final u = i / _n(0.5), s = i / musikRate;
      p[_n(ab) + i] += 0.05 * math.sin(math.pi * u) * z.rauschen() * (0.4 + 0.6 * math.pow(0.5 + 0.5 * math.sin(zweiPi * 46 * s), 2));
    }
    var ph = 0.0;
    for (var i = 0; i < _n(0.42); i++) {
      final u = i / _n(0.42);
      ph += zweiPi * (3150 - 620 * u) / musikRate;
      p[_n(ab + 0.62) + i] += 0.05 * math.sin(math.pi * u) * math.sin(ph);
    }
  }
  return _raum(p, raum: _heim(), hall: 0.12, nach: 0.4);
}

/// Sechzig kleine Handabdrücke an einer warmen Wand, einer nach dem anderen gezählt. Sieben Sekunden, die letzten zögern.
Bus _handabdruecke(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false);
  for (var k = 0; k < 60; k++) {
    final p = Float64List(_n(0.2)), f = 0.85 + 0.5 * z.naechste();
    _stoss(p, z, 0.002, 0.3, 0.012, Filter.band(780 * f, q: 0.7));
    _moden(p, z, 0.002, 0.2, [(210 * f, 1, 0.04), (430 * f, 0.4, 0.02)]);
    b.mische(Probe.mono(p), _n(0.05 + 6.7 * math.pow(k / 59, 1.12)), g: 0.7, lage: -0.8 + 1.6 * (k % 20) / 19);
  }
  // Bei zwanzig, vierzig und sechzig ist eine Reihe voll.
  for (final (k, m) in const [(19, 79), (39, 83), (59, 86)]) {
    b.mische(celesta(frequenz(m), 0.6, 0.4, z), _n(0.07 + 6.7 * math.pow(k / 59, 1.12)), g: 0.45);
  }
  b.addiere(_heim().hall(b), 0.16);
  b.blende(ein: 0.002, aus: 0.3);
  return b;
}

/// Der Schornstein ohne seine Wolke. Er holt dreimal Luft, und dreimal kommt nichts.
Bus _schornsteinleer(KlangZufall z) {
  final p = Float64List(_n(6.4));
  _hoehenwind(p, z, 0, 6.2, 0.16);
  for (final (t, a) in const [(0.5, 0.5), (2.3, 0.36), (4.1, 0.22)]) {
    _moden(p, z, t, a, const [(58, 1, 0.5), (87, 0.5, 0.36), (131, 0.2, 0.2)]);
    _atmet(p, z, t, 1.1, 0.26 * a / 0.5, 260, 180, ein: 0.3);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.04, dumpf: 0.8, samen: 5612), hall: 0.34, nach: 1.0);
}
