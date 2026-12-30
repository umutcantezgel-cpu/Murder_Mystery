part of 'geraeusche.dart';

// Was man mit eigenen Händen tut: pinseln, Schlösser öffnen, Schalter und
// Schubladen, und die Tasten des Tonbandgeräts.

final Map<String, (Bus Function(int v), double)> _griffe = {
  'pinsel': (_pinsel, -27),
  'folie': (_folie, -21),
  'rasten': (_rasten, -23),
  'stift': (_stift, -29),
  'stiftsitz': (_stiftsitz, -21.5),
  'stiftfall': (_stiftfall, -23),
  'schlossauf': (_schlossauf, -19),
  'rad': (_rad, -30),
  'radfall': (_radfall, -19.5),
  'tresorauf': (_tresorauf, -18),
  'ruettel': (_ruettel, -20),
  'riegel': (_riegel, -20.5),
  'schalter': (_schalter, -23),
  'schublade': (_schublade, -21.5),
  'figur': (_figur, -21.5),
  'bandtaste': (_bandtaste, -20),
  'bandstopp': (_bandstopp, -20.5),
  'spule': (_spule, -25),
  'morse_kurz': ((v) => _morse(0.09), -22),
  'morse_lang': ((v) => _morse(0.27), -22),
  'lampen_an': ((v) => _lampen(v, an: true), -23),
  'lampen_aus': ((v) => _lampen(v, an: false), -25),
  'tau': (_tau, -23),
  for (final m in tastenMitte) ...{
    'taste_klavier_$m': ((v) => _taste(barklavier, m, 1.9), -21),
    'taste_spieluhr_$m': ((v) => _taste(spieluhr, m, 1.7), -23),
  },
  for (final m in summtastenMitte) 'taste_summen_$m': ((v) => chorton(m), -23),
  for (final m in tastenMitte) 'taste_faden_$m': ((v) => _taste(zwirn, m, 1.1), -22),
  // Ein Rohr klingt eine Oktave tiefer, als seine Taste heißt: So hängt es im Treppenhaus.
  for (final m in tastenMitte) 'taste_rohr_$m': ((v) => _taste(heizrohr, m - 12, 1.6), -22),
  'taste_stumm': (_tasteStumm, -23),
  'nadelstich': (_nadelstich, -24),
  'zettel': (_zettel, -24),
  'faden_ab': (_fadenAb, -26),
  'faden_reisst': (_fadenReisst, -22),
  'karte_ab': (_karteAb, -21),
  'regung_stuhl': (_regungStuhl, -24),
  'regung_stoff': (_regungStoff, -26),
  'regung_finger': (_regungFinger, -25),
  'regung_ring': (_regungRing, -28),
  'regung_fuss': (_regungFuss, -25),
  'regung_glas': (_regungGlas, -25),
  'regung_uhr': (_regungUhr, -31),
  'regung_geschirr': (_regungGeschirr, -26),
  'regung_seide': (_regungSeide, -28),
  'regung_taste': (_regungTaste, -28),
  'regung_schere': (_regungSchere, -29),
  'regung_gans': (gansRegung, -27),
  'regung_summen': (heddaRegung, -25),
  'regung_stoppuhr': (vossRegung, -27),
  'muenze': (_muenzeBoden, -24),
  'aufhorchen': (_aufhorchen, -21),
  'stock': (_stock, -26),
  'diele': (_diele, -24),
  'glastuer': (_glastuer, -22),
  'gitter': (_gitter, -21),
  'vorhang': (_vorhang, -24),
  'stufe': (_stufe, -22.5),
};

/// Weiche Haare streichen über Papier oder Holz: ein Hauch, kein Schaben.
Bus _pinsel(int v) {
  final z = KlangZufall(5100 + v);
  final dauer = 0.2 + 0.08 * z.naechste(), hin = v.isOdd;
  final p = Float64List(_n(dauer + 0.05));
  final bp = Filter.band(3000, q: 0.6), hp = Filter.hoch(1200), w = Wanderer(z, 40);
  final n = _n(dauer);
  for (var i = 0; i < n; i++) {
    final x = i / n;
    if (i % 64 == 0) bp.stimme(Filter.band(hin ? 2400 + 2200 * x : 4600 - 2200 * x, q: 0.6));
    p[i] = hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * math.pow(x, 0.75)), 1.3) * (0.7 + 0.3 * w.schritt());
  }
  for (var k = 0; k < 22; k++) {
    _korn(p, z, dauer * z.naechste(), 0.05 * z.naechste(), 3500, 8500, 0.003);
  }
  return _raum(p, ziel: 0.4);
}

/// Klebefolie löst sich: Sie reißt in winzigen Rucken ab, immer schneller.
Bus _folie(int v) {
  final z = KlangZufall(5150 + v);
  final p = Float64List(_n(0.62));
  var t = 0.01;
  while (t < 0.42) {
    final x = t / 0.42, a = (0.25 + 0.75 * x) * (0.5 + 0.5 * z.naechste());
    _stoss(p, z, t, a * 0.6, 0.0016, [Filter.band(1900 + 2600 * x + 700 * z.rauschen(), q: 1.1)]);
    _koerper(p, z, t, a * 0.1, const [(760, 1, 0.01), (1450, 0.7, 0.008)], streu: 0.15);
    t += 0.0065 - 0.0042 * x + 0.003 * z.naechste();
  }
  // Ab ist sie: Das Ende schnalzt.
  _stoss(p, z, 0.43, 1, 0.003, [Filter.band(2600, q: 0.7)]);
  _koerper(p, z, 0.43, 0.2, const [(420, 1, 0.03), (1180, 0.6, 0.02)]);
  _papier(p, z, 0.44, 0.13, a: 0.4, hoch: 4800, knitter: 0.6);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.08, ziel: 0.6);
}

/// Zwei Papierkanten finden sich: ein weiches Schieben, ein kleiner Tupfer.
Bus _rasten(int v) {
  final z = KlangZufall(5200 + v);
  final p = Float64List(_n(0.28));
  _stoss(p, z, 0.0, 0.2, 0.03, [Filter.band(2700, q: 0.7), Filter.hoch(900)], an: 0.03);
  _stoss(p, z, 0.075, 0.8, 0.0035, [Filter.tief(3000), Filter.hoch(220)]);
  _koerper(p, z, 0.075, 0.5, const [(236, 1, 0.06), (472, 0.55, 0.045), (1010, 0.28, 0.025), (1620, 0.16, 0.016)], streu: 0.04);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.1, ziel: 0.55);
}

const _feinMessing = [(2140.0, 1.0, 0.035), (3380.0, 0.7, 0.03), (4870.0, 0.45, 0.022), (6900.0, 0.22, 0.014)];
const _zylinder = [(410.0, 1.0, 0.05), (870.0, 0.7, 0.04), (1540.0, 0.45, 0.03)];

/// Der Haken streift einen losen Stift, die Feder gibt nach.
Bus _stift(int v) {
  final z = KlangZufall(5250 + v);
  final p = Float64List(_n(0.1));
  _stoss(p, z, 0.001, 0.35, 0.0009, [Filter.hoch(2600)]);
  _koerper(p, z, 0.001, 0.22, _feinMessing, streu: 0.09);
  // Die Feder schwirrt kurz.
  for (var k = 0; k < 6; k++) {
    _korn(p, z, 0.006 + 0.005 * k, 0.05 * math.exp(-k / 2.5), 3800, 5200, 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.05, ziel: 0.45);
}

/// Der Stift sitzt: zwei saubere Schläge, der Zylinder gibt ein Haar nach.
Bus _stiftsitz(int v) {
  final z = KlangZufall(5300 + v);
  final p = Float64List(_n(0.32));
  _stoss(p, z, 0.002, 0.7, 0.0011, [Filter.hoch(1800)]);
  _koerper(p, z, 0.002, 0.5, _feinMessing);
  final nach = 0.026 + 0.004 * z.naechste();
  _stoss(p, z, nach, 0.6, 0.0018, [Filter.band(1700, q: 0.7)]);
  _koerper(p, z, nach, 0.55, _zylinder);
  _koerper(p, z, nach, 0.2, _feinMessing, streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.7);
}

/// Zu weit gedrückt: Der Stift springt zurück, die Feder rasselt nach.
Bus _stiftfall(int v) {
  final z = KlangZufall(5350 + v);
  final p = Float64List(_n(0.3));
  for (var k = 0; k < 6; k++) {
    final t = 0.002 + 0.021 * k + 0.004 * z.naechste(), a = math.exp(-k / 2.2);
    _stoss(p, z, t, a * 0.55, 0.0012, [Filter.band(1500.0 + 200 * k, q: 0.7)]);
    _koerper(p, z, t, a * 0.4, _zylinder, streu: 0.12);
    _koerper(p, z, t, a * 0.18, _feinMessing, streu: 0.12);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.12, ziel: 0.65);
}

/// Der Zylinder dreht sich, der Riegel fährt zurück und schlägt an.
Bus _schlossauf(int v) {
  final z = KlangZufall(5400 + v);
  final p = Float64List(_n(0.95));
  _stoss(p, z, 0.002, 0.4, 0.0015, [Filter.hoch(1500)]);
  _koerper(p, z, 0.002, 0.3, _feinMessing);
  _angel(p, z, 0.03, 0.24, 0.1, 70, 130, const [(640, 1, 0.014), (1430, 0.7, 0.01), (2900, 0.35, 0.007)]);
  _stoss(p, z, 0.27, 0.16, 0.05, [Filter.band(1500, q: 0.6)], an: 0.03);
  const riegel = [(96.0, 1.0, 0.13), (188.0, 0.8, 0.11), (372.0, 0.6, 0.09), (905.0, 0.4, 0.07), (1690.0, 0.28, 0.05), (2840.0, 0.16, 0.035)];
  _stoss(p, z, 0.36, 1.2, 0.004, [Filter.tief(3600)]);
  _koerper(p, z, 0.36, 0.8, riegel);
  _koerper(p, z, 0.402, 0.28, riegel, streu: 0.05);
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.5, ziel: 0.8);
}

/// Eine Marke des Tresorrads geht vorbei: kaum mehr als ein Ticken im Stahl.
Bus _rad(int v) {
  final z = KlangZufall(5450 + v);
  final p = Float64List(_n(0.07));
  _stoss(p, z, 0.001, 0.4, 0.0008, [Filter.band(2300, q: 0.8)]);
  _koerper(p, z, 0.001, 0.25, const [(1260, 1, 0.014), (2450, 0.6, 0.011), (3900, 0.3, 0.008), (310, 0.5, 0.018)], streu: 0.07);
  return _raum(p, ziel: 0.4);
}

/// Die Kerbe: Tief in der Tür fällt etwas Schweres an seinen Platz.
Bus _radfall(int v) {
  final z = KlangZufall(5500 + v);
  final p = Float64List(_n(0.6));
  _stoss(p, z, 0.001, 0.3, 0.0009, [Filter.band(2300, q: 0.8)]);
  const scheiben = [(58.0, 1.0, 0.24), (103.0, 0.9, 0.2), (171.0, 0.6, 0.15), (344.0, 0.35, 0.1), (782.0, 0.2, 0.08), (1390.0, 0.14, 0.06)];
  _stoss(p, z, 0.012, 1.1, 0.007, [Filter.tief(900)]);
  _koerper(p, z, 0.012, 0.9, scheiben);
  _koerper(p, z, 0.058, 0.25, scheiben, streu: 0.05);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.8);
}

/// Der Griff dreht sich, vier Bolzen fahren ein, die schwere Tür schwingt auf.
Bus _tresorauf(int v) {
  final z = KlangZufall(5550 + v);
  final p = Float64List(_n(2.7));
  _angel(p, z, 0, 0.5, 0.12, 24, 60, const [(420, 1, 0.03), (910, 0.7, 0.024), (1980, 0.4, 0.015)]);
  const bolzen = [(72.0, 1.0, 0.2), (138.0, 0.9, 0.17), (276.0, 0.6, 0.13), (618.0, 0.42, 0.11), (1240.0, 0.3, 0.09), (2210.0, 0.18, 0.06)];
  for (final (t, a) in const [(0.5, 0.75), (0.56, 0.6), (0.61, 0.65), (0.69, 1.0)]) {
    _stoss(p, z, t, a, 0.004, [Filter.tief(2800)]);
    _koerper(p, z, t, a * 0.6, bolzen, streu: 0.05);
  }
  // Tonnen in Bewegung: ein tiefes Rollen, das Scharnier singt leise mit.
  final tief = Filter.tief(130), rosa = RosaRauschen(z);
  for (var i = _n(0.85); i < p.length; i++) {
    final x = (i / musikRate - 0.85) / 1.75;
    if (x >= 1) break;
    p[i] += tief.schritt(rosa.schritt()) * 1.5 * math.pow(math.sin(math.pi * math.pow(x, 0.6)), 1.4);
  }
  _angel(p, z, 0.95, 1.2, 0.05, 34, 62, const [(236, 1, 0.05), (497, 0.7, 0.04), (1105, 0.35, 0.025)]);
  return _raum(p, raum: _gang, hall: 0.24, nach: 0.8, ziel: 0.8);
}

/// Jemand rüttelt an der Klinke. Es ist abgeschlossen.
Bus _ruettel(int v) {
  final z = KlangZufall(5600 + v);
  final p = Float64List(_n(0.62));
  for (final (t, a) in v == 1 ? const [(0.004, 0.8), (0.1, 1.0), (0.19, 0.7), (0.3, 0.45)] : const [(0.004, 1.0), (0.085, 0.6), (0.21, 0.9), (0.29, 0.5)]) {
    _stoss(p, z, t, a * 0.7, 0.003, [Filter.tief(3000), Filter.hoch(140)]);
    _koerper(p, z, t, a * 0.55, const [(112, 1, 0.09), (207, 0.8, 0.07), (420, 0.45, 0.05)], streu: 0.06);
    _koerper(p, z, t + 0.008, a * 0.22, const [(980, 1, 0.04), (1870, 0.7, 0.03), (3020, 0.4, 0.02)], streu: 0.1);
  }
  return _raum(p, raum: _gang, hall: 0.18, nach: 0.4, ziel: 0.75);
}

/// Der Schlüssel dreht einmal herum, der Riegel schnappt vor.
Bus _riegel(int v) {
  final z = KlangZufall(5650 + v);
  final p = Float64List(_n(0.5));
  _koerper(p, z, 0.002, 0.16, _feinMessing, streu: 0.08);
  _angel(p, z, 0.01, 0.13, 0.07, 80, 140, const [(720, 1, 0.012), (1650, 0.6, 0.009)]);
  _stoss(p, z, 0.15, 0.9, 0.0028, [Filter.tief(3800), Filter.hoch(120)]);
  _koerper(p, z, 0.15, 0.6, const [(132, 1, 0.09), (258, 0.8, 0.08), (640, 0.55, 0.06), (1290, 0.35, 0.045), (2430, 0.2, 0.03)], streu: 0.04);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.35, ziel: 0.75);
}

/// Kippschalter an der Wand. Fassung 1 und 3 gehen an, 2 geht aus.
Bus _schalter(int v) {
  final z = KlangZufall(5700 + v);
  final p = Float64List(_n(0.16));
  final hell = v.isOdd ? 1.0 : 0.82;
  _stoss(p, z, 0.001, 0.18, 0.004, [Filter.band(1200, q: 0.8)], an: 0.003);
  _stoss(p, z, 0.014, 0.9, 0.0012, [Filter.band(2900 * hell, q: 0.6)]);
  _koerper(p, z, 0.014, 0.5, [(340 * hell, 1.0, 0.03), (790 * hell, 0.8, 0.024), (1630 * hell, 0.6, 0.016), (3150 * hell, 0.3, 0.01)], streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.12, ziel: 0.65);
}

/// Holz auf Holz, innen klappert etwas, dann der Anschlag.
Bus _schublade(int v) {
  final z = KlangZufall(5750 + v);
  final p = Float64List(_n(0.85));
  final dauer = 0.36 + 0.08 * z.naechste();
  final bp = Filter.band(620, q: 0.7), hp = Filter.hoch(150), rosa = RosaRauschen(z), w = Wanderer(z, 30);
  for (var i = 0; i < _n(dauer); i++) {
    final x = i / _n(dauer);
    p[i] += hp.schritt(bp.schritt(rosa.schritt())) * 1.4 * math.pow(math.sin(math.pi * math.pow(x, 1.2)), 0.8) * (0.55 + 0.45 * w.schritt());
  }
  _angel(p, z, 0.02, dauer - 0.06, 0.05, 40, 95, const [(310, 1, 0.025), (590, 0.7, 0.02), (1220, 0.3, 0.012)]);
  for (var k = 0; k < 5; k++) {
    _koerper(p, z, 0.1 + 0.3 * z.naechste(), 0.05 * z.naechste(), const [(1900, 1, 0.03), (3300, 0.6, 0.02), (870, 0.6, 0.03)], streu: 0.3);
  }
  _stoss(p, z, dauer, 0.7, 0.005, [Filter.tief(1500)]);
  _koerper(p, z, dauer, 0.5, const [(108, 1, 0.1), (197, 0.8, 0.08), (356, 0.5, 0.055), (720, 0.25, 0.03)], streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.7);
}

/// Eine Holzfigur wird auf das Brett gestellt.
Bus _figur(int v) {
  final z = KlangZufall(5800 + v);
  final p = Float64List(_n(0.26));
  const holz = [(388.0, 1.0, 0.055), (702.0, 0.75, 0.045), (1190.0, 0.5, 0.032), (1960.0, 0.25, 0.018)];
  const brett = [(121.0, 1.0, 0.09), (233.0, 0.7, 0.07)];
  _stoss(p, z, 0.002, 0.6, 0.0016, [Filter.tief(4200), Filter.hoch(200)]);
  _koerper(p, z, 0.002, 0.45, holz);
  _koerper(p, z, 0.002, 0.45, brett);
  // Sie kippelt einmal nach.
  _koerper(p, z, 0.05 + 0.012 * z.naechste(), 0.13, holz, streu: 0.05);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.14, ziel: 0.7);
}

const _geraet = [(84.0, 1.0, 0.1), (163.0, 0.85, 0.08), (315.0, 0.5, 0.06), (840.0, 0.35, 0.045), (1710.0, 0.26, 0.035), (2960.0, 0.14, 0.022)];

/// Die große Taste des Bandgeräts rastet ein, die Andruckrolle klappt vor.
Bus _bandtaste(int v) {
  final z = KlangZufall(5850 + v);
  final p = Float64List(_n(0.5));
  _stoss(p, z, 0.002, 0.3, 0.004, [Filter.band(900, q: 0.7)], an: 0.004);
  _stoss(p, z, 0.045, 1, 0.0028, [Filter.tief(4200)]);
  _koerper(p, z, 0.045, 0.7, _geraet);
  final rolle = 0.1 + 0.015 * z.naechste();
  _stoss(p, z, rolle, 0.4, 0.004, [Filter.tief(1300)]);
  _koerper(p, z, rolle, 0.28, _geraet, streu: 0.06);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.18, ziel: 0.78);
}

/// Stopp: Die Taste springt heraus, das Band strafft sich.
Bus _bandstopp(int v) {
  final z = KlangZufall(5900 + v);
  final p = Float64List(_n(0.42));
  _stoss(p, z, 0.002, 0.8, 0.0022, [Filter.hoch(300), Filter.tief(6000)]);
  _koerper(p, z, 0.002, 0.6, _geraet, streu: 0.03);
  _koerper(p, z, 0.034, 0.3, _geraet, streu: 0.07);
  _stoss(p, z, 0.05, 0.12, 0.03, [Filter.band(1900, q: 0.8)], an: 0.02);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.75);
}

/// Umspulen, zwei Sekunden: Der Motor zieht an, das Band sirrt vorbei.
Bus _spule(int v) {
  final z = KlangZufall(5950 + v);
  const dauer = 2.0;
  final p = Float64List(_n(dauer + 0.1));
  final band = Filter.band(4200, q: 1.1), luft = Filter.band(1500, q: 0.6);
  var ph = 0.0, um = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final s = i / musikRate, tempo = weich(s / 0.5) * (1 - 0.7 * weich((s - 1.65) / 0.35));
    if (i % 64 == 0) {
      band.stimme(Filter.band(1800 + 3400 * tempo, q: 1.1));
      luft.stimme(Filter.band(700 + 1100 * tempo, q: 0.6));
    }
    ph += zweiPi * (90 + 330 * tempo) / musikRate;
    um += zweiPi * (3 + 13 * tempo) / musikRate;
    final r = z.rauschen(), h = tempo * weich((dauer - s) / 0.12);
    // Die Spule eiert: Einmal je Umdrehung streift das Band den Rand.
    p[i] = h * (band.schritt(r) * 0.3 * (0.75 + 0.25 * math.sin(um)) + luft.schritt(r) * 0.22 + 0.05 * math.sin(ph) + 0.03 * math.sin(2 * ph + 0.6) + 0.015 * math.sin(3 * ph));
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.1, ziel: 0.45);
}

/// Eine Taste, einmal angeschlagen und gehalten. Zwischen den Aufnahmen
/// verstimmt die App um höchstens drei Halbtöne.
Bus _taste(Instrument art, int midi, double dauer) {
  final p = art(440 * math.pow(2, (midi - 69) / 12).toDouble(), dauer, 0.72, KlangZufall(6000 + midi));
  final b = Bus(_n(dauer + 0.5), ring: false)..mische(p, 0);
  b.addiere(Raum.zimmer().hall(b), 0.14);
  return _fertig(b, 0.7, aus: 0.35);
}

// --- Die Wand mit den roten Fäden ---

/// Eine Reißzwecke geht durch Papier in Kork: erst ein Knistern, dann sitzt sie.
Bus _nadelstich(int v) {
  final z = KlangZufall(6120 + v), p = Float64List(_n(0.3));
  _stich(p, z, 0.004);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.15, ziel: 0.6);
}

void _stich(Float64List p, KlangZufall z, double t) {
  for (var k = 0; k < 5; k++) {
    _korn(p, z, t + 0.007 * k + 0.003 * z.naechste(), 0.12 + 0.1 * z.naechste(), 2600, 6200, 0.0022);
  }
  final d = t + 0.045 + 0.008 * z.naechste();
  _stoss(p, z, d, 0.55, 0.0035, [Filter.band(1250, q: 0.7)]);
  _koerper(p, z, d, 0.5, const [(148, 1, 0.035), (331, 0.55, 0.022), (905, 0.2, 0.012)], streu: 0.08);
}

/// Ein Zettel wird an die Wand gehalten, glattgestrichen und festgesteckt.
Bus _zettel(int v) {
  final z = KlangZufall(6130 + v), p = Float64List(_n(0.62));
  final bp = Filter.band(2700 + 500.0 * v, q: 0.6), hp = Filter.hoch(900), w = Wanderer(z, 55), n = _n(0.24);
  for (var i = 0; i < n; i++) {
    final x = i / n;
    p[i] = hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * math.pow(x, 0.6)), 1.6) * 0.3 * (0.55 + 0.45 * w.schritt());
  }
  for (var k = 0; k < 16; k++) {
    _korn(p, z, 0.22 * z.naechste(), 0.08 * z.naechste(), 2200, 7000, 0.003);
  }
  _stich(p, z, 0.25);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.6);
}

/// Von der Rolle läuft ein Stück Faden ab: die Rolle klackert, die Wolle streicht.
Bus _fadenAb(int v) {
  final z = KlangZufall(6140 + v), p = Float64List(_n(0.5));
  _stich(p, z, 0.002);
  final bp = Filter.band(1700, q: 0.7), w = Wanderer(z, 90), n = _n(0.3), ab = _n(0.09);
  for (var i = 0; i < n; i++) {
    p[ab + i] += bp.schritt(z.rauschen()) * 0.16 * math.sin(math.pi * i / n) * (0.5 + 0.5 * w.schritt());
  }
  for (var t = 0.1; t < 0.36; t += 0.036 + 0.012 * z.naechste()) {
    _koerper(p, z, t, 0.13, const [(620, 1, 0.012), (1480, 0.5, 0.007)], streu: 0.1);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.5);
}

/// Der Faden hält nicht: Er schnellt zurück, schlägt gegen die Wand und trudelt aus.
Bus _fadenReisst(int v) {
  final z = KlangZufall(6150 + v), p = Float64List(_n(0.85));
  _stoss(p, z, 0.003, 0.75, 0.0016, [Filter.hoch(1800)]);
  var phase = 0.0;
  final n = _n(0.42), f0 = v.isOdd ? 330.0 : 294.0;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    phase += zweiPi * f0 * math.pow(2, -t * 3.4) / musikRate;
    p[i] += (math.sin(phase) + 0.4 * math.sin(2 * phase) + 0.2 * math.sin(3.02 * phase)) * 0.3 * math.exp(-t / 0.085) * weich(t / 0.002);
  }
  for (final (t, a) in const [(0.13, 0.4), (0.235, 0.2), (0.31, 0.1)]) {
    _stoss(p, z, t, a, 0.004, [Filter.band(900, q: 0.7)]);
    _koerper(p, z, t, a * 0.6, const [(205, 1, 0.03), (468, 0.5, 0.018)], streu: 0.1);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.7);
}

/// Eine Eintrittskarte wird an der Lochreihe abgerissen: Loch für Loch, immer schneller, dann ist der Abschnitt ab und flattert.
Bus _karteAb(int v) {
  final z = KlangZufall(6170 + v), p = Float64List(_n(0.62));
  const loecher = 17;
  final f = Filter.band(3300, q: 0.7), lang = 0.21 + 0.03 * z.naechste();
  for (var i = 0; i < loecher; i++) {
    final x = i / (loecher - 1), t = 0.012 + lang * math.pow(x, 0.72) + 0.002 * z.naechste();
    _stoss(p, z, t, (0.45 + 0.5 * x) * (0.75 + 0.4 * z.naechste()), 0.0014, [Filter.band(2100 + 1500 * x + 300 * z.rauschen(), q: 0.9)]);
    _koerper(p, z, t, 0.16 + 0.1 * x, const [(540, 1, 0.012), (1220, 0.7, 0.009)], streu: 0.12);
    // Zwischen zwei Löchern reißt der Steg.
    for (var k = 0; k < _n(0.009); k++) {
      final o = _n(t) + k;
      if (o < p.length) p[o] += f.schritt(z.rauschen()) * 0.5 * (0.4 + 0.6 * x) * math.sin(math.pi * k / _n(0.009));
    }
  }
  final ab = 0.012 + lang;
  _stoss(p, z, ab + 0.006, 1, 0.0026, [Filter.band(2500, q: 0.6)]);
  _koerper(p, z, ab + 0.006, 0.35, const [(310, 1, 0.03), (760, 0.6, 0.02)]);
  _papier(p, z, ab + 0.03, 0.17, a: 0.34, hoch: 4200, knitter: 0.5);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.65);
}

/// Eine Taste, unter der etwas klemmt: Holz auf Filz, kein Ton.
Bus _tasteStumm(int v) {
  final z = KlangZufall(6100 + v);
  final p = Float64List(_n(0.4));
  _stoss(p, z, 0.002, 0.7, 0.005, [Filter.tief(900)]);
  _koerper(p, z, 0.002, 0.5, const [(118, 1, 0.08), (262, 0.6, 0.05), (540, 0.25, 0.03)]);
  _stoss(p, z, 0.052, 0.25, 0.008, [Filter.band(1700, q: 0.8)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.7);
}

/// Ein Morsezeichen aus dem Kopfhörer: ein runder Ton, eng gefiltert, ein
/// Hauch vom Rauschen drum herum.
Bus _morse(double dauer) {
  final z = KlangZufall(dauer > 0.2 ? 5991 : 5990);
  final p = Float64List(_n(dauer + 0.05)), eng = Filter.band(700, q: 1.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, w = zweiPi * 700 * s;
    p[i] = eng.schritt((math.sin(w) + 0.12 * math.sin(3 * w) + 0.03 * z.rauschen()) * weich(s / 0.006) * weich((dauer - s) / 0.008));
  }
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.06, ziel: 0.5);
}

/// Achtundzwanzig Kinder schieben achtundzwanzig Lampen auf, alle zugleich, beinahe.
Bus _lampen(int v, {required bool an}) {
  final z = KlangZufall(5940 + v + (an ? 0 : 7));
  final p = Float64List(_n(0.34)), f = an ? 1.0 : 0.82;
  for (var k = 0; k < 28; k++) {
    // Einer ist immer ein bisschen später dran.
    final t = 0.004 + 0.05 * z.naechste() + (k == 9 + v ? 0.07 : 0), a = 0.4 + 0.6 * z.naechste(), h = f * (0.9 + 0.2 * z.naechste());
    _stoss(p, z, t, 0.16 * a, 0.002, [Filter.band(3300 * h, q: 0.8)], an: 0.0006);
    _koerper(p, z, t + 0.001, 0.13 * a, [(760 * h, 1, 0.012), (1840 * h, 0.7, 0.009), (3150 * h, 0.35, 0.006)]);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.16, ziel: 0.5);
}

/// Nasses Tau, das sich festzieht: Es knarzt, und dann hält es.
Bus _tau(int v) {
  final z = KlangZufall(5960 + v);
  final dauer = 0.5 + 0.12 * v, f = 236.0 - 24 * v;
  final p = Float64List(_n(dauer + 0.4));
  _stoss(p, z, 0.0, 0.09, 0.2, [Filter.band(1700, q: 0.5)], an: 0.12, rosa: true);
  _angel(p, z, 0.05, dauer, 0.2, 58, 22, [(f, 1, 0.02), (f * 2.3, 0.6, 0.014), (f * 4.1, 0.3, 0.009), (f * 7.7, 0.12, 0.005)]);
  _stoss(p, z, dauer + 0.05, 0.3, 0.02, [Filter.tief(420)], an: 0.004);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.2, ziel: 0.5);
}

// --- Regungen im Verhör: Womit sich jemand verrät. Leise, aber jede für sich zu erkennen. ---

/// Jemand rutscht auf dem Stuhl: Die Lehne knarrt, ein Bein setzt nach.
Bus _regungStuhl(int v) {
  final z = KlangZufall(6200 + v);
  final dauer = v == 1 ? 0.42 : 0.55;
  final p = Float64List(_n(dauer + 0.35));
  final f = v == 1 ? 390.0 : 310.0;
  _stoss(p, z, 0.0, 0.05, 0.12, [Filter.band(900, q: 0.6)], an: 0.08, rosa: true);
  _angel(p, z, 0.04, dauer, 0.24, 34, v == 1 ? 120 : 88, [(f, 1, 0.024), (f * 1.93, 0.7, 0.018), (f * 3.1, 0.4, 0.013), (f * 4.9, 0.16, 0.008)]);
  _stoss(p, z, dauer + 0.07, 0.35, 0.008, [Filter.tief(700)], an: 0.002);
  _koerper(p, z, dauer + 0.07, 0.3, const [(142, 1, 0.07), (268, 0.6, 0.05), (590, 0.25, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.5);
}

/// Der Ärmel wird glatt gestrichen, zweimal.
Bus _regungStoff(int v) {
  final z = KlangZufall(6210 + v);
  final p = Float64List(_n(0.75));
  for (final (ab, a, tau) in v == 1 ? const [(0.01, 0.8, 0.07), (0.27, 1.0, 0.1)] : const [(0.01, 1.0, 0.11), (0.33, 0.65, 0.06)]) {
    _stoss(p, z, ab, a * 0.7, tau, [Filter.band(1500 + 500 * z.naechste(), q: 0.7), Filter.tief(4200)], an: 0.07, rosa: true);
    _stoss(p, z, ab + 0.02, a * 0.2, tau * 0.7, [Filter.band(4300, q: 0.8)], an: 0.05);
    for (var k = 0; k < 9; k++) {
      _korn(p, z, ab + 0.03 + 0.14 * z.naechste(), 0.05 * a, 1400, 3800, 0.004);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.4);
}

/// Vier Finger trommeln einmal auf die Tischplatte, vom kleinen zum Zeigefinger.
Bus _regungFinger(int v) {
  final z = KlangZufall(6220 + v);
  final p = Float64List(_n(0.95));
  for (var lauf = 0; lauf < v; lauf++) {
    for (var k = 0; k < 4; k++) {
      final ab = 0.01 + lauf * 0.4 + k * 0.066 * (0.94 + 0.12 * z.naechste()), a = 0.55 + 0.15 * k;
      _stoss(p, z, ab, 0.3 * a, 0.0028, [Filter.band(2300, q: 0.8)]);
      _koerper(p, z, ab, 0.42 * a, const [(168, 1, 0.055), (322, 0.7, 0.04), (640, 0.35, 0.025), (1280, 0.15, 0.014)], streu: 0.06);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.15, ziel: 0.55);
}

/// Ein Ring schlägt an die Tischkante und dreht sich einmal.
Bus _regungRing(int v) {
  final z = KlangZufall(6230 + v);
  final p = Float64List(_n(0.8));
  const ring = [(3120.0, 1.0, 0.05), (4870.0, 0.7, 0.04), (7350.0, 0.35, 0.025)];
  for (final (ab, a) in v == 1 ? const [(0.005, 1.0), (0.19, 0.45)] : const [(0.005, 0.8), (0.12, 1.0), (0.24, 0.4)]) {
    _stoss(p, z, ab, 0.25 * a, 0.0016, [Filter.band(2600, q: 0.7)]);
    _koerper(p, z, ab, 0.22 * a, ring);
    _koerper(p, z, ab, 0.3 * a, const [(210, 1, 0.05), (430, 0.6, 0.035)]);
  }
  _stoss(p, z, 0.3, 0.08, 0.09, [Filter.band(3600, q: 1.6)], an: 0.09);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.18, ziel: 0.5);
}

/// Ein Schuh scharrt unter dem Tisch.
Bus _regungFuss(int v) {
  final z = KlangZufall(6240 + v);
  final p = Float64List(_n(0.7));
  final lang = v == 1 ? 0.09 : 0.14;
  _stoss(p, z, 0.0, 0.75, lang, [Filter.band(850, q: 0.7), Filter.tief(2600)], an: 0.05, rosa: true);
  _stoss(p, z, 0.02, 0.16, lang * 0.8, [Filter.band(2400, q: 0.9)], an: 0.05);
  final ab = 0.12 + 2.1 * lang;
  _stoss(p, z, ab, 0.4, 0.009, [Filter.tief(500)], an: 0.002);
  _koerper(p, z, ab, 0.36, const [(96, 1, 0.09), (171, 0.7, 0.06), (330, 0.3, 0.04)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.18, ziel: 0.5);
}

/// Das Wasserglas wird einen Fingerbreit verschoben.
Bus _regungGlas(int v) {
  final z = KlangZufall(6250 + v);
  final p = Float64List(_n(0.85));
  const glas = [(1780.0, 1.0, 0.2), (2960.0, 0.55, 0.14), (4730.0, 0.3, 0.09)];
  _stoss(p, z, 0.0, 0.2, 0.08, [Filter.band(1300, q: 1.1)], an: 0.06, rosa: true);
  final ab = v == 1 ? 0.2 : 0.27;
  for (final (d, a) in const [(0.0, 1.0), (0.045, 0.5), (0.075, 0.25)]) {
    _stoss(p, z, ab + d, 0.22 * a, 0.0014, [Filter.band(3000, q: 0.8)]);
    _koerper(p, z, ab + d, 0.16 * a, glas, streu: 0.004);
    _koerper(p, z, ab + d, 0.25 * a, const [(190, 1, 0.05), (380, 0.5, 0.03)]);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.25, ziel: 0.5);
}

/// Jemand zieht die Taschenuhr und lässt den Deckel aufspringen: Es tickt schneller, als man denkt.
Bus _regungUhr(int v) {
  final z = KlangZufall(6260 + v);
  final p = Float64List(_n(1.35));
  _stoss(p, z, 0.01, 0.3, 0.0016, [Filter.band(3400, q: 0.9)]);
  _koerper(p, z, 0.01, 0.16, const [(2380, 1, 0.09), (4120, 0.6, 0.06), (6650, 0.3, 0.04)]);
  for (var k = 0; k < (v == 1 ? 5 : 4); k++) {
    final ab = 0.2 + k * 0.2, a = k.isEven ? 0.75 : 0.55;
    _stoss(p, z, ab, 0.24 * a, 0.0011, [Filter.band(5200, q: 1.1)]);
    _koerper(p, z, ab, 0.2 * a, [(k.isEven ? 3900 : 3450, 1, 0.012), (6900, 0.5, 0.008), (1250, 0.4, 0.014)], streu: 0.01);
  }
  if (v == 2) {
    _stoss(p, z, 1.06, 0.4, 0.002, [Filter.band(2600, q: 0.8)]);
    _koerper(p, z, 1.06, 0.2, const [(1980, 1, 0.05), (3700, 0.6, 0.03)]);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.18, ziel: 0.45);
}

/// Eine Tasse klappert auf der Untertasse, weil die Hand nicht stillhält.
Bus _regungGeschirr(int v) {
  final z = KlangZufall(6270 + v);
  final p = Float64List(_n(1.0));
  const tasse = [(2140.0, 1.0, 0.09), (3380.0, 0.7, 0.07), (5260.0, 0.4, 0.045), (7900.0, 0.18, 0.025)];
  var t = 0.01;
  final n = v == 1 ? 7 : 5;
  for (var k = 0; k < n; k++) {
    final a = (k == 0 ? 0.8 : 1 - 0.12 * k) * (0.75 + 0.25 * z.naechste());
    _stoss(p, z, t, 0.2 * a, 0.0012, [Filter.band(3600, q: 0.8)]);
    _koerper(p, z, t, 0.2 * a, tasse, streu: 0.012);
    t += 0.062 + 0.022 * z.naechste();
  }
  _koerper(p, z, t + 0.05, 0.12, const [(1490, 1, 0.16), (2870, 0.5, 0.1)]);
  _koerper(p, z, t + 0.05, 0.2, const [(240, 1, 0.05), (510, 0.5, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.45);
}

/// Seide rauscht: heller und glatter als ein Ärmel, mit feinem Knistern.
Bus _regungSeide(int v) {
  final z = KlangZufall(6280 + v);
  final dauer = v == 1 ? 0.6 : 0.78;
  final p = Float64List(_n(dauer + 0.1));
  final bp = Filter.band(4800, q: 0.7), hp = Filter.hoch(2200), w = Wanderer(z, 26);
  final n = _n(dauer);
  for (var i = 0; i < n; i++) {
    final x = i / n;
    if (i % 64 == 0) bp.stimme(Filter.band(3600 + 3000 * math.sin(math.pi * x), q: 0.7));
    p[i] = hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * math.pow(x, v == 1 ? 0.6 : 1.3)), 1.5) * (0.65 + 0.35 * w.schritt());
  }
  for (var k = 0; k < 40; k++) {
    _korn(p, z, dauer * (0.1 + 0.8 * z.naechste()), 0.05 * z.naechste(), 4200, 9500, 0.002);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.35);
}

/// Eine Taste der Schreibmaschine rastet ein: halb gedrückt, dann doch angeschlagen.
Bus _regungTaste(int v) {
  final z = KlangZufall(6290 + v);
  final p = Float64List(_n(0.62));
  void anschlag(double ab, double a) {
    _stoss(p, z, ab, 0.12 * a, 0.004, [Filter.band(700, q: 0.8)]);
    _stoss(p, z, ab + 0.022, 0.75 * a, 0.0022, [Filter.band(2500, q: 0.6)]);
    _koerper(p, z, ab + 0.022, 0.22 * a, const [(310, 1, 0.03), (870, 0.8, 0.022), (2140, 0.6, 0.016), (4100, 0.35, 0.01)]);
  }

  _stoss(p, z, 0.01, 0.14, 0.006, [Filter.band(900, q: 0.8)]);
  _koerper(p, z, 0.01, 0.07, const [(620, 1, 0.02), (1500, 0.6, 0.012)]);
  anschlag(v == 1 ? 0.17 : 0.24, 1);
  if (v == 2) anschlag(0.37, 0.55);
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.5);
}

/// Eine sehr kleine Schere in einer Handtasche klappt auf und wieder zu. In
/// der zweiten Fassung schneidet sie dabei etwas ab, das niemand vermisst.
Bus _regungSchere(int v) {
  final z = KlangZufall(7611 + v);
  final p = Float64List(_n(0.8));
  void klinge(double ab, double dauer, double a) {
    final f = Filter.band(5200, q: 1.3), i0 = _n(ab), n = _n(dauer);
    for (var i = 0; i < n; i++) {
      final u = i / n;
      p[i0 + i] += a * f.schritt(z.rauschen()) * math.pow(u, 1.5) * (0.7 + 0.3 * math.sin(2 * math.pi * 190 * i / musikRate));
    }
    _stoss(p, z, ab + dauer, 0.4 * a, 0.0012, [Filter.band(4200, q: 0.8)]);
    _koerper(p, z, ab + dauer, 0.3 * a, const [(2890, 1, 0.06), (4730, 0.8, 0.05), (7100, 0.4, 0.03), (980, 0.3, 0.02)]);
  }

  klinge(0.05, 0.16, 0.3);
  klinge(0.36, v == 1 ? 0.1 : 0.22, 0.5);
  return _raum(p, raum: _kammer, hall: 0.13, nach: 0.16, ziel: 0.5);
}

// --- Unterwegs bei Nacht ---

/// Eine Münze landet auf Stein, springt ein paarmal und kreiselt aus.
Bus _muenzeBoden(int v) {
  final z = KlangZufall(6300 + v);
  final p = Float64List(_n(1.7));
  final hoch = const [1.0, 1.07, 0.94][(v - 1) % 3];
  final muenze = [(4180.0 * hoch, 1.0, 0.22), (6720.0 * hoch, 0.65, 0.15), (9350.0 * hoch, 0.3, 0.09), (2650.0 * hoch, 0.35, 0.1)];
  var t = 0.004, a = 1.0, pause = const [0.21, 0.17, 0.25][(v - 1) % 3];
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, t, 0.3 * a, 0.0012, [Filter.band(3300, q: 0.7)]);
    _koerper(p, z, t, 0.2 * a, muenze, streu: 0.004);
    _koerper(p, z, t, 0.12 * a, const [(520, 1, 0.03), (1130, 0.6, 0.02)]);
    t += pause;
    a *= 0.68;
    pause *= 0.68;
  }
  // Auf dem Rand: Es wird schneller und tiefer, dann liegt sie.
  var rate = 17.0;
  while (rate < 62) {
    _koerper(p, z, t, 0.05 * (0.6 + 0.4 * z.naechste()) * (1 - (rate - 17) / 60), muenze, streu: 0.01);
    t += 1 / rate;
    rate *= 1.055;
  }
  return _raum(p, raum: _gang, hall: 0.2, nach: 0.7, ziel: 0.55);
}

/// Jemand horcht auf: zwei gezupfte Töne nach oben, und die Frage bleibt stehen.
Bus _aufhorchen(int v) {
  final p = Partitur(tempo: 126, zaehler: 4, takte: 1, raum: Raum.saal, ring: false, nachklang: 0.9, samen: 4110 + v);
  p.stimme('pizz', klang: pizzicato, pegel: -20, hall: 0.25, lage: -0.1).spiele(v == 1 ? 'D3:.25 G#3:.5 r:3.25 |' : 'F3:.25 C#4:.5 r:3.25 |', v: 0.75);
  p.stimme('vibraphon', klang: vibraphon, pegel: -25, hall: 0.4, lage: 0.2).spiele(v == 1 ? 'r:.25 D5+G#5:1.75 r:2 |' : 'r:.25 C#5+G5:1.75 r:2 |', v: 0.45);
  final b = p.mischen(ziel: -18)['basis']!;
  return _fertig(b, 0.5, aus: 0.9);
}

/// Ein Gehstock setzt auf: hart, hohl, mit Gummi oder ohne.
Bus _stock(int v) {
  final z = KlangZufall(6320 + v);
  final p = Float64List(_n(0.36));
  final f = const [1.0, 1.05, 0.95][(v - 1) % 3];
  _stoss(p, z, 0.002, 0.7, 0.0022, [Filter.band(1900, q: 0.6)]);
  _koerper(p, z, 0.002, 0.5, [(318 * f, 1, 0.05), (702 * f, 0.8, 0.038), (1290 * f, 0.5, 0.026), (2280 * f, 0.25, 0.015)], streu: 0.02);
  _koerper(p, z, 0.002, 0.25, const [(118, 1, 0.07)]);
  return _raum(p, raum: _gang, hall: 0.13, nach: 0.4, ziel: 0.65);
}

/// Die eine Diele, die immer knarrt.
Bus _diele(int v) {
  final z = KlangZufall(6330 + v);
  final dauer = v == 1 ? 0.5 : 0.66, f = v == 1 ? 470.0 : 405.0;
  final p = Float64List(_n(dauer + 0.3));
  _stoss(p, z, 0.002, 0.4, 0.006, [Filter.tief(900)]);
  _koerper(p, z, 0.002, 0.35, const [(104, 1, 0.1), (190, 0.6, 0.07)]);
  _angel(p, z, 0.05, dauer, 0.3, 26, v == 1 ? 74 : 58, [(f, 1, 0.034), (f * 1.71, 0.7, 0.026), (f * 2.9, 0.45, 0.016), (f * 4.6, 0.18, 0.009)]);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.45, ziel: 0.55);
}

/// Eine Glastür: Die Klinke klickt, die Scheiben zittern im Rahmen, und noch einmal, wenn sie zufällt.
Bus _glastuer(int v) {
  final z = KlangZufall(6340 + v);
  final p = Float64List(_n(1.5));
  const scheibe = [(980.0, 1.0, 0.07), (1720.0, 0.8, 0.06), (2890.0, 0.6, 0.045), (4350.0, 0.3, 0.03)];
  void zittern(double ab, double a, int n) {
    var t = ab;
    for (var k = 0; k < n; k++) {
      _stoss(p, z, t, 0.16 * a, 0.0016, [Filter.band(2600, q: 0.8)]);
      _koerper(p, z, t, 0.13 * a, scheibe, streu: 0.05);
      t += 0.026 + 0.014 * z.naechste();
      a *= 0.8;
    }
  }

  _stoss(p, z, 0.004, 0.45, 0.0025, [Filter.band(2100, q: 0.8)]);
  _koerper(p, z, 0.004, 0.2, const [(1480, 1, 0.03), (2950, 0.6, 0.02)]);
  zittern(0.06, 0.7, 6);
  _stoss(p, z, 0.2, 0.1, 0.16, [Filter.band(700, q: 0.6)], an: 0.12, rosa: true);
  final zu = v == 1 ? 0.78 : 0.9;
  _stoss(p, z, zu, 0.6, 0.009, [Filter.tief(1100)]);
  _koerper(p, z, zu, 0.4, const [(136, 1, 0.1), (244, 0.7, 0.07), (430, 0.4, 0.05)]);
  zittern(zu + 0.004, 1.2, 9);
  return _raum(p, raum: _gang, hall: 0.13, nach: 0.45, ziel: 0.7);
}

/// Ein Eisengitter: Es kreischt in der Angel und schlägt gegen den Anschlag.
Bus _gitter(int v) {
  final z = KlangZufall(6350 + v);
  final dauer = v == 1 ? 0.62 : 0.8, f = v == 1 ? 760.0 : 640.0;
  final p = Float64List(_n(dauer + 1.5));
  _stoss(p, z, 0.003, 0.35, 0.002, [Filter.band(2400, q: 0.8)]);
  _angel(p, z, 0.05, dauer, 0.17, 70, v == 1 ? 210 : 170, [(f, 1, 0.03), (f * 2.02, 0.8, 0.024), (f * 3.05, 0.5, 0.018), (f * 5.1, 0.2, 0.01)]);
  final zu = dauer + 0.14;
  _stoss(p, z, zu, 0.7, 0.003, [Filter.band(1700, q: 0.5)]);
  _koerper(p, z, zu, 0.26, const [(312, 1, 0.7), (538, 0.8, 0.55), (871, 0.6, 0.45), (1433, 0.45, 0.3), (2310, 0.3, 0.2), (3720, 0.15, 0.12)], streu: 0.01);
  _koerper(p, z, zu + 0.09, 0.09, const [(312, 1, 0.5), (871, 0.6, 0.35), (1433, 0.5, 0.25)], streu: 0.01);
  return _raum(p, raum: _gang, hall: 0.18, nach: 0.8, ziel: 0.7);
}

/// Ein schwerer Vorhang: Ringe laufen über die Stange, der Stoff fällt zurück.
Bus _vorhang(int v) {
  final z = KlangZufall(6360 + v);
  final p = Float64List(_n(0.95));
  final dauer = v == 1 ? 0.34 : 0.44;
  for (var k = 0; k < 11; k++) {
    final t = 0.01 + dauer * math.pow(k / 11, 0.85).toDouble() + 0.008 * z.naechste();
    _stoss(p, z, t, 0.12, 0.0012, [Filter.band(3900, q: 0.9)]);
    _koerper(p, z, t, 0.2 * (0.6 + 0.4 * z.naechste()), const [(2650, 1, 0.03), (4380, 0.7, 0.022), (6900, 0.3, 0.012)], streu: 0.05);
  }
  _stoss(p, z, 0.0, 0.75, 0.13, [Filter.band(1100, q: 0.6), Filter.tief(3200)], an: dauer * 0.7, rosa: true);
  _stoss(p, z, dauer + 0.12, 0.5, 0.07, [Filter.band(600, q: 0.6)], an: 0.05, rosa: true);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.5);
}

/// Ein Schritt auf einer Holztreppe: hohler als auf dem Boden, jede vierte Stufe knarrt.
Bus _stufe(int v) {
  final z = KlangZufall(6370 + v);
  final p = Float64List(_n(v == 4 ? 0.62 : 0.42));
  const kasten = [(82.0, 1.0, 0.17), (131.0, 0.9, 0.15), (207.0, 0.6, 0.1), (352.0, 0.4, 0.07), (610.0, 0.2, 0.04)];
  _stoss(p, z, 0.002, 0.7, 0.005, [Filter.tief(1900), Filter.hoch(60)]);
  _koerper(p, z, 0.002, 0.75, kasten, streu: 0.06);
  final ballen = 0.075 + 0.02 * z.naechste();
  _stoss(p, z, ballen, 0.28, 0.006, [Filter.tief(1500)]);
  _koerper(p, z, ballen, 0.3, kasten, streu: 0.08);
  if (v == 4) _angel(p, z, 0.12, 0.36, 0.2, 28, 66, const [(430, 1, 0.045), (742, 0.7, 0.03), (1310, 0.4, 0.018)]);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.35, ziel: 0.75);
}
