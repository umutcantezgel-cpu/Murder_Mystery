part of 'szenen.dart';

// Der Nachtexpress fährt wieder: die letzte Nacht im Schnee, die Abfahrt und
// drei Tage später Paris. Dort singt jemand zum ersten Mal die zweite Strophe.

/// Dampfpfeife: mehrere Rohre auf einmal, die erst Luft holen müssen.
void _dampfpfiff(Float64List p, KlangZufall z, double ab, double dauer, double a, {List<double> rohre = const [698, 880, 1047]}) {
  final hauch = [for (final f in rohre) Filter.band(f, q: 5)], zisch = Filter.band(3600, q: 0.6), wand = Wanderer(z, 8);
  final ph = List<double>.filled(rohre.length, 0);
  for (var i = 0; i < _n(dauer + 0.4) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, nach = math.max(0.0, s - dauer), h = weich(s / 0.09) * math.exp(-nach / 0.07), w = z.rauschen();
    // Der Druck kommt später als der Ton und geht früher.
    final druck = 0.93 + 0.07 * weich(s / 0.16) - 0.05 * weich(nach / 0.2) + 0.002 * wand.schritt();
    var x = 0.05 * zisch.schritt(w);
    for (var k = 0; k < rohre.length; k++) {
      ph[k] += rohre[k] * druck / musikRate;
      x += (math.sin(zweiPi * ph[k]) + 0.28 * math.sin(2 * zweiPi * ph[k]) + 0.1 * math.sin(3 * zweiPi * ph[k]) + 0.9 * hauch[k].schritt(w)) / rohre.length;
    }
    p[_n(ab) + i] += a * h * x;
  }
}

/// Eine Handvoll Porzellan und Glas, das nebeneinander steht und sich berührt.
void _geschirr(Float64List p, KlangZufall z, double ab, double dauer, int zahl, double a) {
  for (var k = 0; k < zahl; k++) {
    final t = ab + dauer * z.naechste(), f = 2300 + 3100 * z.naechste(), g = a * (0.3 + 0.7 * z.naechste());
    if (_n(t) >= p.length - _n(0.2)) continue;
    mode(p, f, g, 0.16, ab: _n(t));
    mode(p, f * 1.72, 0.4 * g, 0.09, ab: _n(t));
    mode(p, f * 2.9, 0.15 * g, 0.04, ab: _n(t));
  }
}

/// Ein Auspuffstoß der Lokomotive.
void _schlot(Float64List p, KlangZufall z, double ab, double a, double dauer) {
  final tief = Filter.band(170, q: 0.8), rau = Filter.band(760, q: 0.6), n = math.min(p.length - _n(ab), _n(dauer * 3));
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, w = z.rauschen();
    p[_n(ab) + i] += a * weich(s / 0.018) * math.exp(-s / dauer) * (1.5 * tief.schritt(w) + 0.55 * rau.schritt(w));
  }
}

/// Zwei Achsen über einen Schienenstoß.
void _stossschiene(Float64List p, KlangZufall z, double t, double a, double abstand) {
  for (final d in [0.0, abstand]) {
    if (_n(t + d) >= p.length - _n(0.2)) continue;
    _stoss(p, z, t + d, a, 0.013, Filter.tief(700));
    _moden(p, z, t + d, 0.5 * a, const [(62, 1, 0.14), (131, 0.7, 0.09), (890, 0.12, 0.05)]);
  }
}

/// Eine Gräfin klatscht zweimal in die Hände, und zwar so, dass man aufsteht.
Bus _klatschen(KlangZufall z) {
  final p = Float64List(_n(1.0));
  for (final (ab, a, hohl) in const [(0.03, 0.85, 940.0), (0.44, 1.0, 1010.0)]) {
    // Zwei Hände treffen sich nie ganz gleichzeitig.
    for (final (dt, g) in const [(0.0, 0.5), (0.004, 1.0), (0.009, 0.6)]) {
      _stoss(p, z, ab + dt, a * g, 0.0045, Filter.band(hohl, q: 1.1));
      _stoss(p, z, ab + dt, 0.6 * a * g, 0.002, Filter.band(2700, q: 0.7));
    }
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.55, samen: 1040), hall: 0.3, nach: 0.6);
}

/// Die Schneefräse: Erst zittern die Löffel, dann brummt der Boden, dann
/// schaufelt ein großes Rad den Schnee über den Wald, und oben pfeift jemand.
Bus _fraese(KlangZufall z) {
  final p = Float64List(_n(9.4));
  for (var t = 0.1; t < 7.4; t += 0.11 - 0.05 * weich(t / 6) + 0.05 * z.naechste()) {
    _geschirr(p, z, t, 0.05, 1 + (t > 3 ? 1 : 0), 0.05 * (0.35 + weich(t / 4)));
  }
  final r = RosaRauschen(z), grund = Filter.tief(105), mahl = Filter.band(430, q: 0.8), wurf = Filter.hoch(1700), dumpf = Filter.tief(5200), wand = Wanderer(z, 3);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, nah = math.pow(weich(s / 6.4), 1.6) * weich((9.4 - s) / 1.7), w = r.schritt(), x = z.rauschen();
    ph += (3.4 + 3.2 * weich(s / 6)) * (1 + 0.02 * wand.schritt()) / musikRate;
    final rad = math.pow(0.5 + 0.5 * math.sin(zweiPi * ph), 2);
    p[i] += nah * (2.2 * grund.schritt(w) + 0.9 * mahl.schritt(w) * (0.3 + rad) + 0.13 * dumpf.schritt(wurf.schritt(x)) * weich((s - 2.6) / 3) * (0.55 + 0.45 * rad));
  }
  for (var t = 1.6; t < 8.2; t += 0.42 - 0.18 * weich(t / 7)) {
    _schlot(p, z, t, 0.42 * weich(t / 6.5), 0.06);
  }
  _dampfpfiff(p, z, 5.6, 0.28, 0.2);
  _dampfpfiff(p, z, 6.15, 0.85, 0.22);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.03, dumpf: 0.6, samen: 1041), hall: 0.3, nach: 1.0);
}

/// Der Zug fährt an: Die Kupplungen straffen sich, Wagen für Wagen, die Tassen
/// melden sich, und die Lokomotive erinnert sich, wie es geht.
Bus _anfahrt(KlangZufall z) {
  final p = Float64List(_n(12.5));
  for (final (k, t) in const [0.25, 0.48, 0.68, 0.85, 1.0].indexed) {
    final g = math.pow(0.78, 4 - k).toDouble();
    _stoss(p, z, t, 0.55 * g, 0.016, Filter.tief(900));
    _moden(p, z, t, 0.4 * g, const [(74, 1, 0.18), (212, 0.6, 0.1), (690, 0.35, 0.08), (1540, 0.2, 0.09)]);
  }
  _geschirr(p, z, 1.0, 0.55, 20, 0.07);
  _geschirr(p, z, 1.6, 1.4, 8, 0.03);
  var t = 1.7, takt = 1.15;
  while (t < 12) {
    _schlot(p, z, t, 0.62 * weich((13 - t) / 3), 0.07 + 0.05 * takt);
    t += takt;
    takt = math.max(0.34, takt * 0.9);
  }
  t = 4.0;
  takt = 1.9;
  while (t < 12) {
    _stossschiene(p, z, t, 1.05 * weich((t - 2) / 4) * weich((12.8 - t) / 2), 0.1 + 0.12 * takt);
    t += takt;
    takt = math.max(0.95, takt * 0.84);
  }
  final r = RosaRauschen(z), roll = Filter.tief(150), sirr = Filter.band(640, q: 0.7), dampf = Filter.band(3000, q: 0.5);
  for (var i = _n(1.0); i < p.length; i++) {
    final s = i / musikRate, w = r.schritt(), v = weich((s - 1) / 9) * weich((12.5 - s) / 2);
    p[i] += v * (0.5 * roll.schritt(w) + 0.2 * sirr.schritt(w)) + 0.1 * dampf.schritt(z.rauschen()) * weich((s - 1.2) / 0.3) * math.exp(-math.max(0, s - 1.6) / 1.3);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.7, samen: 1042), hall: 0.2, nach: 0.5);
}

/// Du pfeifst. Der Pfiff kommt von den Bergen zurück, und dann noch einmal.
Bus _bergpfiff(KlangZufall z) {
  final nah = Float64List(_n(2.4));
  _dampfpfiff(nah, z, 0.05, 0.22, 0.6);
  _dampfpfiff(nah, z, 0.42, 0.95, 0.7);
  final b = Bus(_n(9.5), ring: false)..mische(Probe.mono(nah), 0, g: 0.8, lage: -0.1);
  // Jeder Berg behält ein paar Höhen für sich.
  for (final (ab, g, grenze, lage) in const [(2.5, 0.36, 1500.0, 0.65), (4.9, 0.19, 1000.0, -0.7)]) {
    final f = Filter.tief(grenze), echo = Float64List.fromList(nah);
    f.lauf(echo);
    b.mische(Probe.mono(echo), _n(ab), g: g, lage: lage);
  }
  b.addiere(Raum.neu(2.0, vor: 0.09, dumpf: 0.75, samen: 1043).hall(b), 0.13);
  return b..blende(ein: 0.001, aus: 1.6);
}

/// Der Zug fährt unter ein Glasdach, so groß wie der Himmel, seufzt und steht.
Bus _einfahrt(KlangZufall z) {
  const halt = 6.0;
  final p = Float64List(_n(10));
  final r = RosaRauschen(z), roll = Filter.tief(170), sirr = Filter.band(700, q: 0.7);
  for (var i = 0; i < _n(halt); i++) {
    final s = i / musikRate, w = r.schritt(), v = 1 - s / halt;
    p[i] += (0.5 * roll.schritt(w) + 0.2 * v * sirr.schritt(w)) * math.pow(v, 0.7) * weich(s / 0.5);
  }
  var t = 0.3, takt = 0.85;
  while (t < halt - 0.3) {
    final v = 1 - t / (halt + 0.8);
    _stossschiene(p, z, t, 1.2 * (0.35 + 0.65 * v), 0.13 / math.max(0.3, v));
    t += takt;
    takt *= 1.2;
  }
  final brems = Filter.band(2350, q: 7), wackel = Wanderer(z, 6);
  var ph = 0.0;
  for (var i = 0; i < _n(2.9); i++) {
    final u = i / _n(2.9);
    ph += (1960 - 520 * u + 26 * wackel.schritt()) / musikRate;
    p[_n(halt - 2.95) + i] += 0.075 * weich(u / 0.35) * weich((1 - u) / 0.1) * (math.sin(zweiPi * ph) + 0.9 * brems.schritt(z.rauschen()));
  }
  _stoss(p, z, halt, 0.5, 0.03, Filter.tief(240));
  _moden(p, z, halt, 0.3, const [(58, 1, 0.3), (141, 0.6, 0.18), (520, 0.2, 0.09)]);
  _geschirr(p, z, halt + 0.03, 0.35, 7, 0.03);
  // Der Seufzer.
  final dampf = Filter.band(2300, q: 0.45), brust = Filter.band(420, q: 0.7);
  for (var i = 0; i < _n(3.4); i++) {
    final s = i / musikRate, w = z.rauschen();
    p[_n(halt + 0.45) + i] += (0.15 * dampf.schritt(w) + 0.32 * brust.schritt(w)) * weich(s / 0.4) * math.exp(-s / 0.8);
  }
  // Mit jedem Meter unter dem Dach wird der Raum größer.
  final trocken = Bus(_n(12), ring: false), halle = Bus(_n(12), ring: false), h = Float64List.fromList(p);
  final hoch = Filter.hoch(38);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(p[i]);
    h[i] = p[i] * weich((i / musikRate - 1.6) / 2.6);
  }
  trocken.mische(Probe.mono(p), 0);
  halle.mische(Probe.mono(h), 0);
  trocken.addiere(Raum.neu(3.8, vor: 0.05, dumpf: 0.55, samen: 1044).hall(halle), 0.75);
  return trocken..blende(ein: 0.02, aus: 1.8);
}

/// Draußen fliegt ein Bahnhof vorbei: eine Reihe Lampen, eine Glocke, weg.
Bus _vorbei(KlangZufall z) {
  final p = Float64List(_n(5.2));
  final r = RosaRauschen(z), roll = Filter.tief(170), wand = Filter.band(900, q: 0.6), hell = Filter.band(2600, q: 0.6);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, w = r.schritt(), da = weich((s - 0.9) / 0.35) * weich((4.0 - s) / 0.4);
    // Pfosten für Pfosten kommt das eigene Geräusch zurück.
    ph += 5.6 / musikRate;
    final pfosten = math.pow(0.5 + 0.5 * math.cos(zweiPi * ph), 4);
    p[i] += weich(s / 0.4) * weich((5.2 - s) / 0.7) * 0.6 * roll.schritt(w) + da * (0.35 + 0.65 * pfosten) * (0.75 * wand.schritt(w) + 0.3 * hell.schritt(w));
  }
  for (var t = 0.2; t < 5; t += 0.62) {
    _stossschiene(p, z, t, 0.42, 0.13);
  }
  // Die Bahnhofsglocke, erst zu hoch und dann zu tief.
  for (var k = 0; k < 9; k++) {
    final t = 1.15 + 0.3 * k, nah = math.exp(-math.pow((t - 2.4) / 0.7, 2)), f = 1190 * (1 - 0.06 * (2 / (1 + math.exp(-(t - 2.4) / 0.12)) - 1));
    mode(p, f, 0.13 * nah, 0.4, ab: _n(t));
    mode(p, f * 2.61, 0.06 * nah, 0.2, ab: _n(t));
  }
  return _raum(p, raum: Raum.zimmer(), hall: 0.18, nach: 0.4);
}

/// Achtundvierzig Uhren schlagen sechs, alle auf einmal, irgendwo im Zug.
Bus _uhrensechs(KlangZufall z) {
  final p = Float64List(_n(6));
  final uhren = [for (var k = 0; k < 26; k++) (f: 1500 + 2300 * z.naechste(), a: 0.4 + 0.6 * z.naechste(), d: 0.012 * z.naechste())];
  for (var schlag = 0; schlag < 6; schlag++) {
    final t = 0.1 + 0.72 * schlag;
    for (final u in uhren) {
      final ab = _n(t + u.d + 0.004 * z.naechste());
      mode(p, u.f, 0.055 * u.a, 0.8, ab: ab, phase: z.naechste());
      mode(p, u.f * 2.76, 0.022 * u.a, 0.3, ab: ab, phase: z.naechste());
    }
    // Die eine große, die sich für eine Turmuhr hält.
    _moden(p, z, t + 0.02, 0.11, const [(622, 1, 1.6), (1254, 0.5, 1.0), (1872, 0.4, 0.7)]);
  }
  Filter.tief(4300).lauf(p);
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.6, samen: 1045), hall: 0.4, nach: 1.1);
}

/// Jemand klopft den Takt an die Heizung. Dann noch jemand, zwei Stockwerke
/// tiefer, und der weiß, wo die Synkope hingehört.
Bus _heizrohr(KlangZufall z) {
  const schlag = 0.6;
  final p = Float64List(_n(10 * schlag + 0.9)), fern = Float64List(p.length);
  for (var k = 0; k < 10; k++) {
    final a = k.isEven ? 0.4 : 0.28;
    _stoss(p, z, 0.05 + k * schlag, a, 0.0016, Filter.band(2600, q: 0.8));
    _moden(p, z, 0.05 + k * schlag, a, const [(396, 0.9, 0.42), (1012, 0.8, 0.3), (1874, 0.45, 0.2), (3050, 0.2, 0.12)]);
  }
  for (final s in const [3.0, 3.5, 4.5, 5.0, 6.0, 6.5, 7.5, 8.0, 9.0]) {
    _moden(fern, z, 0.06 + s * schlag, 0.4, const [(331, 1, 0.5), (842, 0.6, 0.32), (1560, 0.25, 0.2)]);
    _stoss(fern, z, 0.06 + s * schlag, 0.2, 0.002, Filter.band(1500, q: 0.8));
  }
  Filter.tief(1300).lauf(fern);
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.8 * fern[i];
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.55, samen: 1046), hall: 0.45, nach: 1.3);
}

/// Die Glocke über einer Glastür: Klinke, Feder, Scheibe, und die Tür fällt zu.
Bus _ladentuer(KlangZufall z) {
  final p = Float64List(_n(3.2));
  _stoss(p, z, 0.02, 0.35, 0.004, Filter.band(1400, q: 0.9));
  _moden(p, z, 0.02, 0.14, const [(410, 1, 0.05), (1260, 0.6, 0.04)]);
  for (final (t, a) in const [(0.20, 1.0), (0.33, 0.65), (0.45, 0.85), (0.60, 0.5), (0.73, 0.55), (0.93, 0.3), (1.14, 0.22), (1.42, 0.12)]) {
    _stoss(p, z, t, 0.05 * a, 0.001, Filter.hoch(5000));
    _moden(p, z, t, 0.16 * a, const [(2093, 1, 0.75), (2790, 0.35, 0.4), (4710, 0.5, 0.35), (7300, 0.2, 0.16)]);
  }
  // Luft von der Straße.
  final luft = Filter.band(700, q: 0.4);
  for (var i = 0; i < _n(2.1); i++) {
    final u = i / _n(2.1);
    p[_n(0.15) + i] += 0.05 * luft.schritt(z.rauschen()) * math.pow(math.sin(math.pi * math.pow(u, 0.6)), 1.2);
  }
  _stoss(p, z, 2.25, 0.4, 0.01, Filter.tief(800));
  _moden(p, z, 2.25, 0.2, const [(96, 1, 0.1), (240, 0.6, 0.08), (1830, 0.2, 0.07), (2920, 0.14, 0.06)]);
  _moden(p, z, 2.29, 0.05, const [(2093, 1, 0.5), (4710, 0.4, 0.2)]);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.5, samen: 1047), hall: 0.26, nach: 0.6);
}

/// Ein Mann kratzt zwei goldene Buchstaben vom Glas und pfeift dabei. Er hat
/// das Lied von der Straße, wie alle hier.
Bus _schriftkratzen(KlangZufall z) {
  final weise = _gepfiffen(z, const [(77, 1), (81, 1), (84, 1), (86, 2), (84, 1), (81, 1), (77, 2.4)], 0.36);
  final p = Float64List(math.max(weise.length, _n(4.6)));
  for (var i = 0; i < weise.length; i++) {
    p[i] = 0.55 * weise[i];
  }
  final klinge = Filter.band(4300, q: 1.6), glas = Filter.band(2500, q: 5);
  for (final (ab, dauer) in const [(0.3, 0.26), (0.68, 0.2), (0.98, 0.3), (1.75, 0.24), (2.1, 0.34), (2.95, 0.22), (3.25, 0.2), (3.55, 0.36)]) {
    for (var i = 0; i < _n(dauer); i++) {
      final u = i / _n(dauer), w = z.rauschen();
      p[_n(ab) + i] += 0.17 * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.8) * (klinge.schritt(w) + 0.7 * glas.schritt(w)) * (0.7 + 0.3 * math.sin(zweiPi * 61 * i / musikRate));
    }
  }
  return _raum(p, raum: Raum.neu(2.1, vor: 0.02, dumpf: 0.45, samen: 1048), hall: 0.42, nach: 1.4);
}

// --- Die zweite Strophe ------------------------------------------------------------

/// Eine Zunge des Harmoniums ab Sekunde [ab].
void _zunge(Float64List p, KlangZufall z, double ab, double dauer, double f0, double a) {
  final q = harmonium(f0, dauer, 0.6, z).l, i0 = _n(ab);
  for (var i = 0; i < q.length && i0 + i < p.length; i++) {
    p[i0 + i] += 1.3 * a * q[i];
  }
}

/// Die Pedale: ein Brett, ein Riemen, Luft.
void _pedal(Float64List p, KlangZufall z, double ab, double a) {
  _stoss(p, z, ab, 0.3 * a, 0.012, Filter.tief(300));
  _moden(p, z, ab, 0.12 * a, const [(118, 1, 0.09), (287, 0.5, 0.06), (740, 0.2, 0.04)]);
  final luft = Filter.band(900, q: 0.5);
  for (var i = 0; i < _n(0.7) && _n(ab) + i < p.length; i++) {
    p[_n(ab) + i] += 0.05 * a * luft.schritt(z.rauschen()) * math.sin(math.pi * i / _n(0.7));
  }
}

/// Du trittst in die Pedale, und es seufzt, als hätte ihm endlich jemand einen
/// Stuhl angeboten.
Bus _harmonium(KlangZufall z) {
  final p = Float64List(_n(6.2));
  for (final (k, t) in const [0.05, 0.62, 1.2, 1.95, 2.7, 3.45].indexed) {
    _pedal(p, z, t, k.isEven ? 1 : 0.8);
  }
  final seufz = Filter.band(520, q: 0.8);
  for (var i = 0; i < _n(1.7); i++) {
    final u = i / _n(1.7);
    p[_n(0.35) + i] += 0.3 * seufz.schritt(z.rauschen()) * math.pow(math.sin(math.pi * u), 1.5);
  }
  for (final (ab, midi, a) in const [(1.05, 41, 0.7), (1.35, 53, 0.8), (1.7, 57, 0.7), (2.05, 60, 0.7), (2.5, 65, 0.8)]) {
    _zunge(p, z, ab, 4.6 - ab, frequenz(midi) * (1 - 0.012 * math.exp(-(ab - 1.0))), a);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.012, dumpf: 0.55, samen: 1049), hall: 0.34, nach: 1.1);
}

/// „Und nennt mich einer bei meinem Namen, dann dreh ich mich um und bleib.“
/// Unten fängt es an wie Rubys Lied, und dann geht es weiter hinauf, bis zum
/// hohen C. Leere Vokale sind Pausen.
const _strophe = [
  (65, 0.5, 'u'), (65, 0.5, 'e'), (69, 1.0, 'i'), (72, 0.5, 'a'), (72, 0.5, 'e'), (74, 1.5, 'a'), (74, 0.5, 'a'), (72, 1.0, 'e'), (69, 1.0, 'a'), (65, 1.6, 'e'), (65, 0.4, ''), //
  (69, 0.5, 'a'), (69, 0.5, 'e'), (72, 0.5, 'i'), (72, 0.5, 'i'), (77, 1.0, 'u'), (84, 4.0, 'a'),
];

/// Ruth singt im Besuchszimmer, und das alte Harmonium geht mit ihr mit.
Bus _zweitestrophe(KlangZufall z) {
  const s = 0.74, vor = 1.3;
  final stimme = _stimme(z, _strophe, s, tuer: 5200);
  final p = Float64List(_n(vor) + stimme.length + _n(1.2));
  for (var i = 0; i < stimme.length; i++) {
    p[_n(vor) + i] = 1.15 * stimme[i];
  }
  for (final (ab, dauer, toene) in const [
    (0.0, 4.0, [41, 53, 57, 60]), (4.0, 2.0, [46, 53, 58, 62]), (6.0, 1.0, [45, 53, 57, 60]), (7.0, 2.2, [38, 50, 57, 65]), //
    (9.2, 1.4, [36, 52, 58, 60]), (10.6, 1.0, [43, 53, 58, 62]), (11.6, 4.4, [41, 53, 57, 60, 65]),
  ]) {
    for (final m in toene) {
      _zunge(p, z, vor - 0.12 + ab * s, dauer * s - 0.05, frequenz(m), m < 50 ? 0.62 : 0.4);
    }
  }
  for (var k = 0; k < 17; k++) {
    _pedal(p, z, 0.2 + k * s, 0.45);
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.018, dumpf: 0.5, samen: 1050), hall: 0.5, nach: 2.0);
}

/// Dieselbe Strophe durch eine kleine Klappe im zweiten Stock, über eine
/// Straße voll Schnee. Sonst ist es überall still.
Bus _strophefern(KlangZufall z) {
  final stimme = _stimme(z, _strophe, 0.76, tuer: 2600), b = Bus(stimme.length + _n(2.6), ring: false);
  final p = Float64List(stimme.length);
  for (var i = 0; i < p.length; i++) {
    p[i] = stimme[i];
  }
  Filter.hoch(260).lauf(p);
  b.mische(Probe.mono(p), 0, g: 0.8, lage: 0.12);
  // Die Hauswand gegenüber gibt sie einmal zurück; der Schnee schluckt den Rest.
  final echo = Float64List.fromList(p);
  Filter.tief(1100).lauf(echo);
  b.mische(Probe.mono(echo), _n(0.19), g: 0.24, lage: -0.7);
  b.addiere(Raum.neu(1.4, vor: 0.05, dumpf: 0.75, samen: 1051).hall(b), 0.32);
  return b..blende(ein: 0.01, aus: 1.8);
}

/// Die erste Strophe können alle, seit Freitag: acht Leute auf einer Straße,
/// jeder in seiner eigenen Tonart, und einer davon singt mit sehr viel Gefühl.
Bus _strassenchor(KlangZufall z) {
  const erste = [
    (65, 1.0, 'a'), (69, 1.0, 'i'), (72, 1.0, 'i'), (74, 2.0, 'o'), (72, 1.0, 'e'), (69, 1.0, 'i'), (65, 1.0, 'o'), //
    (67, 1.0, 'a'), (70, 1.0, 'i'), (74, 1.0, 'o'), (76, 2.0, 'o'), (74, 1.0, 'e'), (70, 1.0, 'i'), (67, 2.4, 'e'),
  ];
  const s = 0.5;
  final b = Bus(_n(17 * s + 2.6), ring: false);
  void singt(int um, double cent, double spaet, double g, double lage, double tuer) {
    final p = _stimme(z, [for (final (m, d, v) in erste) (m + um, d, v)], s * (1 + 0.004 * z.rauschen()), tuer: tuer);
    // Verstimmt heißt hier: ein wenig schneller oder langsamer abgespielt.
    final v = math.pow(2, cent / 1200).toDouble(), q = Float64List((p.length / v).floor() - 2);
    for (var i = 0; i < q.length; i++) {
      final x = i * v, k = x.floor();
      q[i] = p[k] + (p[k + 1] - p[k]) * (x - k);
    }
    b.mische(Probe.mono(q), _n(0.03 + spaet), g: g, lage: lage);
  }

  singt(0, 0, 0, 0.5, 0.15, 2600); // Ruth, von oben
  singt(-12, -14, 0.05, 0.42, -0.45, 1500);
  singt(-12, 19, 0.09, 0.36, 0.5, 1300);
  singt(-12, 6, 0.02, 0.3, -0.15, 1100);
  singt(-24, -8, 0.07, 0.34, -0.65, 900);
  singt(0, 26, 0.06, 0.26, -0.3, 2300); // die Gräfin, mit sehr viel Gefühl
  b.addiere(Raum.neu(1.2, vor: 0.03, dumpf: 0.75, samen: 1052).hall(b), 0.3);
  return b..blende(ein: 0.005, aus: 1.4);
}
