part of 'szenen.dart';

// Bahnhof Unterschartental: ein Triebwagen am Tag, eine Uhr, eine Gans im
// Kontrabasskasten und hinter der Tür „Strom“ ein Rad, höher als ein Mensch.

/// Eine kleine Glocke mit Klöppel, einmal angestoßen.
void _gloeckchen(Float64List p, KlangZufall z, double t, double a, {double f = 2480}) {
  if (_n(t) >= p.length - _n(0.3)) return;
  _moden(p, z, t, a, [(f, 1, 0.75), (f * 1.52, 0.5, 0.5), (f * 2.67, 0.42, 0.32), (f * 4.1, 0.2, 0.16)]);
  _stoss(p, z, t, 0.16 * a, 0.001, Filter.hoch(5200));
}

/// Der Zuggriff über der Tür: eine schwere Glocke, an der jemand mit Ruhe zieht.
void _zugglocke(Float64List p, KlangZufall z, double t, double a) {
  _moden(p, z, t, a, const [(784, 0.7, 1.9), (1176, 1, 1.5), (1880, 0.55, 0.9), (2650, 0.35, 0.6), (3920, 0.16, 0.3)]);
  _stoss(p, z, t, 0.3 * a, 0.003, Filter.band(2600, q: 0.8));
  _moden(p, z, t + 0.34, 0.12 * a, const [(310, 1, 0.05), (820, 0.6, 0.03)]);
}

/// Eine Gans. [f] ist die Tonhöhe in der Mitte, [bruch] wie weit die Stimme kippt.
Float64List _gansruf(KlangZufall z, double dauer, {double f = 430, double bruch = 1.5, double a = 0.8}) {
  final p = Float64List(_n(dauer + 0.12)), s = Schwinger(z.naechste()), rau = Wanderer(z, 60);
  final nase = [Filter.band(980, q: 3.2), Filter.band(1850, q: 3.6), Filter.band(3300, q: 3)], rohr = Filter.tief(5200);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, x = t / dauer;
    // Erst tief und kratzig, dann springt die Stimme nach oben und fällt wieder.
    final kippt = weich((x - 0.24) / 0.05) * weich((0.86 - x) / 0.1);
    final ton = f * (0.86 + (bruch - 1) * kippt - 0.1 * x) * (1 + 0.025 * rau.schritt());
    final q = s.saege(ton) * (0.72 + 0.28 * rau.schritt()) + 0.12 * z.rauschen();
    p[i] = rohr.schritt(1.5 * nase[0].schritt(q) + 1.1 * nase[1].schritt(q) + 0.5 * nase[2].schritt(q)) * a * weich(t / 0.018) * weich((dauer + 0.05 - t) / 0.07);
  }
  return p;
}

/// Dieselbe Gans, aber leise: Sie redet mit sich.
Float64List _gansmurmeln(KlangZufall z, int silben, double a) {
  final p = Float64List(_n(0.2 * silben + 0.4));
  for (var k = 0; k < silben; k++) {
    final q = _gansruf(z, 0.09 + 0.04 * z.naechste(), f: 235 + 50 * z.naechste(), bruch: 1.12, a: a * (0.6 + 0.4 * z.naechste())), ab = _n(0.19 * k + 0.05 * z.naechste());
    for (var i = 0; i < q.length && ab + i < p.length; i++) {
      p[ab + i] += q[i];
    }
  }
  return p;
}

/// Was im Kontrabass passiert, bringt den Kontrabass mit zum Klingen.
void _imKasten(Float64List p, KlangZufall z) {
  final holz = [Filter.glocke(104, 7, q: 2.4), Filter.glocke(212, 6, q: 2.6), Filter.glocke(395, 4, q: 2), Filter.tief(1150, q: 0.7)];
  for (final f in holz) {
    f.lauf(p);
  }
}

/// Stroh: viele trockene Halme, die sich aneinander vorbeischieben.
void _stroh(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  for (var t = 0.0; t < dauer; t += 0.008 + 0.016 * z.naechste()) {
    if (_n(ab + t) >= p.length - _n(0.05)) return;
    _stoss(p, z, ab + t, a * z.naechste() * math.sin(math.pi * (0.05 + 0.9 * t / dauer)), 0.0014 + 0.003 * z.naechste(), Filter.band(2400 + 3200 * z.naechste(), q: 1.2));
  }
}

/// Mehrere Leben im Triebwagen: Der Motor unter dem Boden, die Schiene, ein
/// Fenster, das nie ganz zuging. Dann bremst er, und die Tür seufzt.
Bus _triebwagen(KlangZufall z) {
  const halt = 6.2;
  final p = Float64List(_n(8.6));
  _diesel(p, z, 0, 8.6, (s) => s < halt - 2.4 ? 1 : 0.62 + 0.38 * weich((halt - s) / 2.4), (s) => 0.55 * weich(s / 0.5) * weich((8.6 - s) / 0.8));
  final r = RosaRauschen(z), roll = Filter.tief(210), wind = Filter.band(1300, q: 0.6);
  for (var i = 0; i < _n(halt); i++) {
    final s = i / musikRate, w = r.schritt(), v = weich((halt - s) / 2.6);
    p[i] += weich(s / 0.5) * v * (0.42 * roll.schritt(w) + 0.09 * wind.schritt(w));
  }
  var t = 0.35, takt = 0.92;
  while (t < halt - 0.25) {
    _stossschiene(p, z, t, 0.62, 0.14);
    if (t > halt - 2.8) takt *= 1.32;
    t += takt;
  }
  _quietscht(p, z, halt - 1.7, 1.65, 0.05, 2480, 1720);
  _stoss(p, z, halt, 0.32, 0.03, Filter.tief(260));
  _tuerseufzer(p, z, halt + 0.75);
  return _raum(p, raum: Raum.neu(0.45, vor: 0.006, dumpf: 0.7, samen: 1060), hall: 0.18, nach: 0.5);
}

/// Ein kleiner Dieselmotor, [touren] und [laut] über die Zeit.
void _diesel(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) touren, double Function(double s) laut) {
  final tief = Filter.tief(190), topf = Filter.band(420, q: 0.9), wand = Wanderer(z, 5);
  var ph = 0.0, letzter = 0;
  var schlag = 0.0;
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate;
    ph += (21 + 13 * touren(s)) * (1 + 0.006 * wand.schritt()) / musikRate;
    if (ph.floor() != letzter) {
      letzter = ph.floor();
      schlag = 0.75 + 0.25 * z.naechste() + (letzter % 6 == 0 ? 0.2 : 0);
    }
    final w = z.rauschen(), x = schlag * math.exp(-(ph - letzter) * 4.2);
    p[_n(ab) + i] += laut(s) * (1.5 * tief.schritt(w * x + 0.5 * x) + 0.4 * topf.schritt(w * x) + 0.05 * math.sin(zweiPi * ph));
  }
}

/// Bremsen auf kaltem Eisen, von [f0] nach [f1].
void _quietscht(Float64List p, KlangZufall z, double ab, double dauer, double a, double f0, double f1) {
  final wackel = Wanderer(z, 7), reib = Filter.band((f0 + f1) / 2, q: 6);
  var ph = 0.0;
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final u = i / _n(dauer);
    ph += (f0 + (f1 - f0) * u + 30 * wackel.schritt()) / musikRate;
    p[_n(ab) + i] += a * weich(u / 0.3) * weich((1 - u) / 0.08) * (math.sin(zweiPi * ph) + 0.35 * math.sin(2.01 * zweiPi * ph) + 0.8 * reib.schritt(z.rauschen()));
  }
}

/// Druckluft lässt eine Falttür los.
void _tuerseufzer(Float64List p, KlangZufall z, double ab) {
  final luft = Filter.band(2700, q: 0.5);
  for (var i = 0; i < _n(0.8) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate;
    p[_n(ab) + i] += 0.2 * luft.schritt(z.rauschen()) * weich(s / 0.03) * math.exp(-s / 0.17);
  }
  _stoss(p, z, ab + 0.42, 0.22, 0.012, Filter.tief(700));
  _moden(p, z, ab + 0.42, 0.14, const [(96, 1, 0.1), (270, 0.6, 0.06)]);
  _stoss(p, z, ab + 0.63, 0.14, 0.008, Filter.tief(900));
}

/// Morgens um vier nach sechs: Er kommt um die Kurve, klein und pünktlich.
Bus _triebwagenAn(KlangZufall z) {
  const halt = 6.6;
  final p = Float64List(_n(9.6));
  double nah(double s) => math.pow(weich((s + 0.5) / halt), 2.2).toDouble();
  _diesel(p, z, 0, 9.6, (s) => s < halt - 2 ? 0.8 : 0.35 + 0.45 * weich((halt - s) / 2), (s) => 0.7 * nah(s) * weich((9.6 - s) / 1.3));
  final r = RosaRauschen(z), roll = Filter.tief(240), sing = Filter.band(3400, q: 5);
  for (var i = 0; i < _n(halt); i++) {
    final s = i / musikRate, w = r.schritt();
    // Die Schiene singt, bevor man den Zug hört.
    p[i] += 0.5 * nah(s) * roll.schritt(w) * weich((halt - s) / 1.2) + 0.07 * sing.schritt(z.rauschen()) * weich(s / 1.5) * weich((halt - s) / 3);
  }
  var t = 2.4, takt = 0.66;
  while (t < halt - 0.3) {
    _stossschiene(p, z, t, 0.75 * nah(t), 0.12);
    takt *= 1.17;
    t += takt;
  }
  _quietscht(p, z, halt - 2.3, 2.25, 0.06, 2300, 1500);
  _stoss(p, z, halt, 0.4, 0.03, Filter.tief(260));
  _tuerseufzer(p, z, halt + 0.7);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.03, dumpf: 0.7, samen: 1061), hall: 0.24, nach: 1.0);
}

/// Der Gong aus dem Lautsprecher ist eine Spieldose. Man hört den Trichter, man
/// hört das Laufwerk, und wer genau hinhört, kennt die vier Töne.
Bus _bahnhofsgong(KlangZufall z) {
  final dose = _vierToene(z, 0.62, 0.42, 1.5), p = Float64List(dose.l.length);
  final unten = Filter.hoch(430), oben = Filter.tief(3300, q: 0.9), blech = Filter.glocke(1250, 7, q: 1.7), rausch = Filter.band(2400, q: 0.5);
  _stoss(p, z, 0.06, 0.16, 0.004, Filter.band(1100, q: 1));
  for (var t = 0.2; t < 3.2; t += 0.081) {
    _stoss(p, z, t, 0.012, 0.0012, Filter.band(3600, q: 1.2));
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, an = weich((s - 0.05) / 0.02) * weich((p.length / musikRate - 0.25 - s) / 0.03), x = 1.7 * (dose.l[i] + dose.r[i]);
    p[i] = p[i] + blech.schritt(oben.schritt(unten.schritt(x / (1 + x.abs())))) * an + 0.012 * an * (rausch.schritt(z.rauschen()) + 0.7 * math.sin(zweiPi * 100 * s));
  }
  _stoss(p, z, p.length / musikRate - 0.24, 0.1, 0.004, Filter.band(900, q: 1));
  return _raum(p, raum: Raum.neu(1.7, vor: 0.045, dumpf: 0.55, samen: 1062), hall: 0.42, nach: 1.2);
}

/// Der Lautsprecher geht an: ein Knacken, ein Brummen, jemand holt Luft.
Bus _lautsprecher(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _stoss(p, z, 0.03, 0.42, 0.003, Filter.band(1300, q: 0.8));
  _moden(p, z, 0.03, 0.2, const [(410, 1, 0.05), (1190, 0.6, 0.04)]);
  final rausch = Filter.band(2300, q: 0.5), atem = Filter.band(1500, q: 1.1);
  for (var i = _n(0.05); i < p.length; i++) {
    final s = i / musikRate, an = weich((s - 0.05) / 0.05) * weich((1.5 - s) / 0.25);
    p[i] += an * (0.03 * math.sin(zweiPi * 100 * s) + 0.018 * math.sin(zweiPi * 200 * s) + 0.03 * rausch.schritt(z.rauschen()) + 0.12 * atem.schritt(z.rauschen()) * weich((s - 0.62) / 0.12) * weich((1.12 - s) / 0.1));
  }
  // Eine Rückkopplung überlegt es sich anders.
  for (var i = 0; i < _n(0.5); i++) {
    final s = i / musikRate;
    p[_n(0.12) + i] += 0.045 * math.sin(zweiPi * 1240 * s) * math.pow(math.sin(math.pi * s / 0.5), 2);
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.045, dumpf: 0.6, samen: 1063), hall: 0.35, nach: 0.9);
}

/// Halb neun, im Dunkeln: Es klingelt an einer Kiste, erst ganz nah, dann nicht
/// mehr so nah, dann über dem Dach, und dann nur noch im Kopf.
Bus _gloeckchenfort(KlangZufall z) {
  final p = Float64List(_n(7.2));
  var t = 0.1, takt = 0.34;
  while (t < 6.6) {
    final weg = t / 6.6;
    _gloeckchen(p, z, t, 0.5 * math.pow(1 - weg, 2.4) * (0.7 + 0.3 * z.naechste()), f: 2480 * (1 + 0.012 * z.rauschen()));
    if (z.naechste() < 0.6) _gloeckchen(p, z, t + takt * 0.42, 0.24 * math.pow(1 - weg, 2.6), f: 2505);
    t += takt * (0.8 + 0.4 * z.naechste());
    takt *= 1.04;
  }
  // Je weiter weg, desto weniger Höhen und desto mehr Berg.
  final fern = Filter.tief(9000);
  for (var i = 0; i < p.length; i++) {
    if (i % 128 == 0) fern.stimme(Filter.tief(9000 * math.pow(0.24, i / p.length).toDouble()));
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.05, dumpf: 0.4, samen: 1064), hall: 0.5, nach: 1.8);
}

/// Das große Rad dreht sich. Erst langsam, dann mit einem tiefen, zufriedenen Summen.
Bus _seilrad(KlangZufall z) {
  final p = Float64List(_n(9.5));
  _stoss(p, z, 0.1, 0.4, 0.006, Filter.band(900, q: 0.8));
  _moden(p, z, 0.1, 0.35, const [(142, 1, 0.16), (366, 0.7, 0.1), (1240, 0.25, 0.06)]);
  _seilsummen(p, z, 0.3, 9.2, (s) => weich(s / 6.5), (s) => weich(s / 1.4) * weich((9.2 - s) / 1.4));
  // Die Rolle am Schacht klackert über jeden Knoten im Seil.
  var t = 0.9, takt = 0.62;
  while (t < 8.6) {
    _stoss(p, z, t, 0.13, 0.004, Filter.band(700, q: 1));
    _moden(p, z, t, 0.12, const [(236, 1, 0.06), (590, 0.7, 0.05), (1730, 0.2, 0.03)]);
    takt = math.max(0.21, takt * 0.93);
    t += takt;
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.015, dumpf: 0.55, samen: 1065), hall: 0.28, nach: 1.0);
}

/// Motor, Rad und Seil: ein Ton, der sich zusammensetzt. [fahrt] geht von 0 bis 1.
void _seilsummen(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) fahrt, double Function(double s) laut) {
  final rad = Filter.tief(170), seil = Filter.band(1450, q: 2.2), wand = Wanderer(z, 2);
  var ph = 0.0, dreh = 0.0;
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, v = fahrt(s), l = laut(s), w = z.rauschen();
    ph += (31 + 42.4 * v) * (1 + 0.003 * wand.schritt()) / musikRate;
    dreh += (0.35 + 1.15 * v) / musikRate;
    final um = 0.8 + 0.2 * math.sin(zweiPi * dreh), x = zweiPi * ph;
    p[_n(ab) + i] += l * (um * (0.3 * math.sin(x) + 0.24 * math.sin(2 * x + 0.4) + 0.1 * math.sin(3 * x) + 0.07 * math.sin(4 * x + 1) + 0.03 * math.sin(6 * x)) + 0.35 * rad.schritt(w) + 0.06 * v * seil.schritt(w) * (0.6 + 0.4 * math.sin(3 * zweiPi * dreh)));
  }
}

/// Bei hundertzwölf: Bremse, Ruck, Glocke, und das Blechtor fährt nach oben.
Bus _seilhalt(KlangZufall z) {
  final p = Float64List(_n(6.4));
  _seilsummen(p, z, 0, 1.7, (s) => weich((1.7 - s) / 1.5), (s) => weich(s / 0.2) * weich((1.7 - s) / 0.25));
  final reib = Filter.band(620, q: 1.4);
  for (var i = 0; i < _n(1.3); i++) {
    final u = i / _n(1.3);
    p[_n(0.4) + i] += 0.3 * reib.schritt(z.rauschen()) * weich(u / 0.2) * weich((1 - u) / 0.05) * (0.7 + 0.3 * math.sin(zweiPi * 26 * u * (1.3 - 0.5 * u)));
  }
  for (final (t, a) in const [(1.72, 0.9), (1.98, 0.35), (2.17, 0.15)]) {
    _stoss(p, z, t, 0.5 * a, 0.02, Filter.tief(500));
    _moden(p, z, t, 0.5 * a, const [(71, 1, 0.22), (188, 0.6, 0.13), (905, 0.18, 0.12)]);
  }
  _zugglocke(p, z, 2.35, 0.34);
  // Vierzehn Lamellen aus Blech.
  for (var k = 0; k < 14; k++) {
    final t = 3.3 + 0.115 * k * (1 + 0.012 * k);
    _stoss(p, z, t, 0.2, 0.008, Filter.band(1500 + 40.0 * k, q: 0.7));
    _moden(p, z, t, 0.17, [(318 + 6.0 * k, 1, 0.09), (742 + 9.0 * k, 0.7, 0.08), (1960, 0.35, 0.06)]);
  }
  _stoss(p, z, 5.2, 0.42, 0.02, Filter.tief(1100));
  _moden(p, z, 5.2, 0.32, const [(176, 1, 0.3), (433, 0.7, 0.26), (1180, 0.3, 0.2)]);
  // Draußen schaukelt die Gondel nach.
  final wind = Filter.band(480, q: 0.7);
  for (var i = _n(3.6); i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.1 * wind.schritt(z.rauschen()) * weich((s - 3.6) / 1.6) * weich((6.4 - s) / 0.6);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.015, dumpf: 0.5, samen: 1066), hall: 0.3, nach: 1.1);
}

/// Dreimal läuten. Das tut Enzo seit vierzig Jahren.
Bus _dreimal(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (k, t) in const [0.05, 0.95, 1.86].indexed) {
    _zugglocke(p, z, t, 0.5 - 0.02 * k);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.015, dumpf: 0.5, samen: 1067), hall: 0.3, nach: 1.2);
}

/// Und dann läutet es zurück, vierhundertfünfzig Meter weiter oben.
Bus _dreimalzurueck(KlangZufall z) {
  final p = Float64List(_n(6.4)), schnee = Filter.band(520, q: 0.5), wand = Wanderer(z, 0.8);
  for (final t in const [1.0, 2.35, 3.72]) {
    _zugglocke(p, z, t, 0.3);
  }
  final fern = [Filter.tief(1500, q: 0.6), Filter.hoch(420)];
  for (final f in fern) {
    f.lauf(p);
  }
  // Man hört nur den Schnee an der Wand, und dann das.
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = p[i] * 1.5 + 0.055 * schnee.schritt(z.rauschen()) * (0.7 + 0.4 * wand.schritt()) * weich(s / 0.6) * weich((6.4 - s) / 1.2);
  }
  return _raum(p, raum: Raum.neu(3.2, vor: 0.09, dumpf: 0.6, samen: 1068), hall: 0.75, nach: 2.2);
}

/// Das Streckentelefon: Es klingt, als würde jemand einen Wecker schütteln.
Bus _streckentelefon(KlangZufall z) {
  final p = Float64List(_n(3.1));
  for (final (ab, dauer) in const [(0.03, 0.75), (1.05, 0.38), (1.62, 0.95)]) {
    _weckerglocke(p, z, ab, dauer, 0.15);
    for (var t = ab; t < ab + dauer; t += 0.043) {
      _moden(p, z, t, 0.05, const [(540, 1, 0.03), (1310, 0.5, 0.02)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 1069), hall: 0.2, nach: 0.6);
}

/// Das ist kein Ton, den man auf einem Kontrabass spielen kann.
Bus _gansImKasten(KlangZufall z) {
  final p = Float64List(_n(3.5));
  void legt(Float64List q, double ab) {
    for (var i = 0; i < q.length && _n(ab) + i < p.length; i++) {
      p[_n(ab) + i] += q[i];
    }
  }

  _stroh(p, z, 0.05, 0.5, 0.5);
  legt(_gansmurmeln(z, 3, 0.7), 0.45);
  legt(_gansruf(z, 0.3, f: 390, bruch: 1.45), 1.35);
  _stroh(p, z, 1.7, 0.7, 0.4);
  // Ein Flügel streift eine Saite.
  final e = kontrabass(41.2, 1.2, 0.5, z);
  for (var i = 0; i < e.l.length && _n(1.78) + i < p.length; i++) {
    p[_n(1.78) + i] += 0.55 * e.l[i] * weich((1.6 - i / musikRate) / 0.9);
  }
  _imKasten(p, z);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.65, samen: 1070), hall: 0.18, nach: 0.5);
}

/// Ein Schnappschloss geht auf, und Berta sagt, was sie davon hält.
Bus _gans(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _stoss(p, z, 0.04, 0.4, 0.002, Filter.band(3100, q: 0.9));
  _moden(p, z, 0.04, 0.24, const [(1420, 1, 0.05), (2860, 0.6, 0.04), (390, 0.6, 0.05)]);
  _stroh(p, z, 0.2, 0.45, 0.22);
  for (final (ab, dauer, f, b, a) in const [(0.85, 0.27, 430.0, 1.5, 0.75), (1.28, 0.4, 415.0, 1.62, 0.95), (2.05, 0.16, 330.0, 1.2, 0.4)]) {
    final q = _gansruf(z, dauer, f: f, bruch: b, a: a);
    for (var i = 0; i < q.length && _n(ab) + i < p.length; i++) {
      p[_n(ab) + i] += q[i];
    }
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 1071), hall: 0.22, nach: 0.6);
}

/// Drei Hühner und eine Gans sehen einander an. Es wird eine längere Besprechung.
Bus _huehner(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false);
  void gack(double ab, double f, double lage, int kurz, bool lang) {
    var t = ab;
    for (var k = 0; k < kurz + (lang ? 1 : 0); k++) {
      final zieht = k == kurz, dauer = zieht ? 0.42 : 0.075 + 0.03 * z.naechste();
      final p = Float64List(_n(dauer + 0.06)), s = Schwinger(z.naechste()), f1 = Filter.band(1150, q: 2.6), f2 = Filter.band(2700, q: 2.6), rau = Wanderer(z, 40);
      for (var i = 0; i < p.length; i++) {
        final u = i / _n(dauer), h = f * (zieht ? 1 + 0.75 * weich(u / 0.35) - 0.35 * weich((u - 0.6) / 0.4) : 1.08 - 0.2 * u) * (1 + 0.02 * rau.schritt());
        final q = s.saege(h);
        p[i] = (1.4 * f1.schritt(q) + f2.schritt(q)) * weich(u / 0.12) * weich((1.05 - u) / 0.2);
      }
      b.mische(Probe.mono(p), _n(t), g: 0.3 * (zieht ? 1 : 0.6), lage: lage);
      t += dauer + 0.07 + 0.08 * z.naechste();
    }
  }

  gack(0.05, 410, -0.5, 3, false);
  gack(0.95, 470, -0.15, 2, false);
  gack(1.6, 440, -0.65, 3, true);
  b.mische(Probe.mono(_gansruf(z, 0.24, f: 380, bruch: 1.35)), _n(3.05), g: 0.3, lage: 0.55);
  gack(3.7, 455, -0.3, 4, true);
  b.addiere(Raum.neu(0.9, vor: 0.03, dumpf: 0.75, samen: 1072).hall(b), 0.12);
  return b..blende(ein: 0.001, aus: 0.4);
}

/// Es ist so still, dass man das Scheit im Ofen rutschen hört.
Bus _scheit(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (final (t, a) in const [(0.3, 0.35), (0.41, 0.6), (0.62, 0.22)]) {
    _stoss(p, z, t, 0.4 * a, 0.012, Filter.band(520, q: 0.7));
    _moden(p, z, t, 0.5 * a, const [(164, 1, 0.07), (352, 0.7, 0.05), (790, 0.3, 0.03), (1240, 0.3, 0.14)]);
  }
  for (var k = 0; k < 26; k++) {
    _stoss(p, z, 0.4 + 1.6 * math.pow(z.naechste(), 1.8), 0.16 * z.naechste(), 0.0016, Filter.band(1500 + 3200 * z.naechste(), q: 0.9));
  }
  final glut = Filter.tief(260);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.12 * glut.schritt(z.rauschen()) * weich(s / 0.2) * weich((2.3 - s) / 0.6);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.01, dumpf: 0.65, samen: 1073), hall: 0.2, nach: 0.6);
}

/// Zwanzig Uhr dreißig: ein Schütz fällt ab, und alles, was brummt, hört auf
/// einmal auf. Der Getränkeautomat braucht am längsten.
Bus _finster(KlangZufall z) {
  final p = Float64List(_n(3.4));
  final rausch = Filter.tief(900);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, lampen = weich(s / 0.15) * weich((0.72 - s) / 0.006), x = zweiPi * 100 * s;
    p[i] = lampen * (0.05 * math.sin(x) + 0.05 * math.sin(2 * x + 1) + 0.03 * math.sin(3 * x) + 0.02 * math.sin(6 * x) + 0.05 * rausch.schritt(z.rauschen()));
  }
  // Der Automat läuft aus: Sein Motor wird tiefer und bleibt stehen.
  var ph = 0.0;
  for (var i = 0; i < _n(2.4); i++) {
    final s = i / musikRate, v = s < 0.72 ? 1.0 : weich((2.2 - s) / 1.4);
    ph += 49 * (0.25 + 0.75 * v) / musikRate;
    p[i] += 0.13 * weich(s / 0.15) * v * (math.sin(zweiPi * ph) + 0.6 * math.sin(2 * zweiPi * ph) + 0.4 * math.sin(4 * zweiPi * ph + 1) + 0.25 * math.sin(6 * zweiPi * ph));
  }
  _stoss(p, z, 0.72, 0.7, 0.012, Filter.tief(1300));
  _moden(p, z, 0.72, 0.55, const [(118, 1, 0.13), (305, 0.7, 0.08), (870, 0.4, 0.05), (2100, 0.2, 0.03)]);
  _moden(p, z, 2.12, 0.12, const [(92, 1, 0.09), (340, 0.7, 0.05), (1250, 0.3, 0.04)]);
  return _raum(p, raum: Raum.neu(1.3, vor: 0.02, dumpf: 0.6, samen: 1074), hall: 0.3, nach: 1.0);
}

/// Eine Minute später: derselbe Schütz, und die Röhren überlegen es sich.
Bus _lichtan(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _stoss(p, z, 0.04, 0.6, 0.01, Filter.tief(1500));
  _moden(p, z, 0.04, 0.5, const [(131, 1, 0.12), (330, 0.7, 0.08), (930, 0.4, 0.05)]);
  final rausch = Filter.band(1900, q: 0.6);
  const an = [(0.22, 0.27), (0.38, 0.41), (0.55, 0.66), (0.74, 9.0)];
  for (final (ab, _) in an) {
    _moden(p, z, ab, 0.1, const [(1650, 1, 0.03), (3420, 0.7, 0.02), (620, 0.5, 0.03)]);
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    if (!an.any((a) => s >= a.$1 && s < a.$2)) continue;
    final x = zweiPi * 100 * s;
    p[i] += weich((2.4 - s) / 1.1) * (0.05 * math.sin(x) + 0.05 * math.sin(2 * x + 1) + 0.03 * math.sin(3 * x) + 0.025 * math.sin(6 * x) + 0.05 * rausch.schritt(z.rauschen()));
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.02, dumpf: 0.6, samen: 1075), hall: 0.28, nach: 0.9);
}

/// Die Uhr, nach der sich früher das ganze Tal gerichtet hat, macht einen Ruck.
Bus _uhrruck(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _moden(p, z, 0.05, 0.12, const [(1480, 1, 0.03), (3100, 0.5, 0.02)]);
  _stoss(p, z, 0.24, 0.5, 0.005, Filter.band(950, q: 0.8));
  _moden(p, z, 0.24, 0.6, const [(176, 1, 0.16), (428, 0.7, 0.12), (1190, 0.4, 0.09), (2650, 0.15, 0.06)]);
  _stoss(p, z, 0.37, 0.2, 0.003, Filter.band(1500, q: 0.9));
  _moden(p, z, 0.37, 0.16, const [(205, 1, 0.08), (690, 0.5, 0.05)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.014, dumpf: 0.6, samen: 1076), hall: 0.3, nach: 0.8);
}

/// Jemand putzt sich die Nase, sehr nah am Hörer.
Bus _schneuzen(KlangZufall z) {
  final p = Float64List(_n(2.0)), o = Schwinger(z.naechste()), rau = Wanderer(z, 45);
  final nase = [Filter.band(560, q: 2.2), Filter.band(1350, q: 2.6)], luft = Filter.band(2100, q: 0.6), stoff = Filter.hoch(2600);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = 0.05 * stoff.schritt(z.rauschen()) * (math.exp(-math.pow((s - 0.16) / 0.09, 2)) + math.exp(-math.pow((s - 1.72) / 0.1, 2)));
    for (final (ab, dauer, f, a) in const [(0.34, 0.42, 205.0, 1.0), (0.98, 0.55, 178.0, 0.8)]) {
      final x = (s - ab) / dauer;
      if (x < 0 || x > 1) continue;
      final h = weich(x / 0.08) * weich((1 - x) / 0.35), q = o.saege(f * (1 + 0.22 * x + 0.06 * rau.schritt()));
      p[i] += a * h * (0.55 * nase[0].schritt(q) + 0.4 * nase[1].schritt(q) + 0.35 * luft.schritt(z.rauschen()) * (0.6 + 0.4 * math.sin(zweiPi * 31 * s)));
    }
  }
  // Durch vierhundert Kilometer Draht.
  for (final f in [Filter.hoch(420), Filter.tief(2900, q: 0.8), Filter.glocke(1100, 5, q: 1.4)]) {
    f.lauf(p);
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.8, samen: 1077), hall: 0.06, nach: 0.3);
}

/// Was die Gans in 22 Sekunden zu sagen hat, wenn sie sich allein glaubt.
Bus gansImKasten() {
  final z = KlangZufall(5240), b = Bus(_n(22));
  for (final (ab, was) in const [(1.2, 0), (2.4, 1), (7.8, 1), (9.1, 0), (14.6, 2), (15.3, 0), (19.2, 1)]) {
    final p = Float64List(_n(1.6));
    switch (was) {
      case 0:
        _stroh(p, z, 0.02, 0.6 + 0.4 * z.naechste(), 0.55);
      case 1:
        final q = _gansmurmeln(z, 2 + (3 * z.naechste()).floor(), 0.8);
        p.setRange(0, math.min(q.length, p.length), q);
      default:
        final q = _gansruf(z, 0.22, f: 350, bruch: 1.3, a: 0.75);
        p.setRange(0, q.length, q);
    }
    _imKasten(p, z);
    final q = Probe.mono(p);
    kanten(q, ein: 0.002, aus: 0.05);
    b.mische(q, _n(ab), g: 0.8);
  }
  return b..pegele(-29, decke: 0.7);
}

/// Das Rad hinter der Wand, als Schleife von zwölf Sekunden: Es summt, Donnerstag oder nicht.
Bus seilradSummt() {
  final z = KlangZufall(5241), b = Bus(_n(12));
  final rausch = RosaRauschen(z), tief = Filter.tief(160);
  // 73,5 Hz und 1,5 Umdrehungen je Sekunde gehen in zwölf Sekunden genau auf.
  for (var i = 0; i < b.n; i++) {
    final s = i / musikRate, x = zweiPi * 73.5 * s, um = 0.8 + 0.2 * math.sin(zweiPi * 1.5 * s);
    final y = um * (0.3 * math.sin(x) + 0.24 * math.sin(2 * x + 0.4) + 0.1 * math.sin(3 * x) + 0.07 * math.sin(4 * x + 1) + 0.03 * math.sin(6 * x));
    b.l[i] = y;
    b.r[i] = y;
  }
  final luft = Bus(b.n);
  for (var i = -_n(0.5); i < b.n; i++) {
    final w = tief.schritt(rausch.schritt());
    if (i >= 0) luft.l[i] = luft.r[i] = 0.5 * w * weich(i / _n(0.4)) * weich((b.n - i) / _n(0.4));
  }
  b.addiere(luft, 1);
  for (var k = 0; k < 24; k++) {
    final p = Float64List(_n(0.2));
    _stoss(p, z, 0.001, 0.1, 0.004, Filter.band(700, q: 1));
    _moden(p, z, 0.001, 0.09, const [(236, 1, 0.06), (590, 0.7, 0.05)]);
    b.mische(Probe.mono(p), _n(0.5 * k + 0.02 * z.naechste()), g: 0.8);
  }
  return b..pegele(-29, decke: 0.6);
}

/// Die Bahnhofsuhr: Sie geht leise, und zu jeder vollen Minute macht sie einen Ruck.
Bus bahnhofsuhr() {
  final z = KlangZufall(5242), b = Bus(_n(30));
  for (var s = 0; s < 30; s++) {
    final p = Float64List(_n(0.12));
    _stoss(p, z, 0.001, 0.16, 0.0014, Filter.band(s.isEven ? 2100 : 1850, q: 1.1));
    _moden(p, z, 0.001, 0.08, const [(720, 1, 0.02), (1980, 0.5, 0.012)]);
    b.mische(Probe.mono(p), _n(s + 0.1), g: 0.55);
  }
  final ruck = Float64List(_n(0.7));
  _stoss(ruck, z, 0.002, 0.42, 0.004, Filter.band(980, q: 0.8));
  _moden(ruck, z, 0.002, 0.5, const [(212, 1, 0.09), (505, 0.7, 0.07), (1430, 0.4, 0.05)]);
  _stoss(ruck, z, 0.12, 0.16, 0.003, Filter.band(1500, q: 0.9));
  b.mische(Probe.mono(ruck), _n(26.55), g: 0.9);
  return b..pegele(-31, decke: 0.8);
}

/// Der Kontrabass hat dazu eine Meinung: einmal Stroh, einmal Murmeln, einmal ein Wort.
Bus gansRegung(int v) {
  final z = KlangZufall(6400 + v), p = Float64List(_n(1.3));
  _stroh(p, z, 0.02, v == 1 ? 0.7 : 0.25, 0.5);
  final q = v == 3 ? _gansruf(z, 0.2, f: 360, bruch: 1.35, a: 0.7) : _gansmurmeln(z, v == 1 ? 1 : 3, 0.7), ab = _n(v == 1 ? 0.6 : 0.24);
  for (var i = 0; i < q.length && ab + i < p.length; i++) {
    p[ab + i] += q[i];
  }
  _imKasten(p, z);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.65, samen: 1078), hall: 0.16, nach: 0.3);
}

/// Ein Stück Gans als Instrument, für ein Verhör.
Probe gansinstrument(double f0, double dauer, double v, KlangZufall z) {
  final p = _gansruf(z, math.min(dauer, 0.3), f: f0, bruch: 1.4, a: 0.4 + 0.4 * v);
  if (v < 0.5) _imKasten(p, z);
  return Probe.mono(p);
}
