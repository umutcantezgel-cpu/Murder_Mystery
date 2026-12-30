part of 'geraeusche.dart';

// Was die Hände in den langen Kapiteln tun (`lib/handgriffe`): eine Uhr zusammensetzen, ein Feuer machen, einem Ritter
// den Helm abnehmen, Zwiebeln schneiden. Jeder Klang ist ein einziger Griff und kurz genug, um oft vorzukommen.

final Map<String, (Bus Function(int v), double)> _hand = {
  'hand_pinsel': (_handPinsel, -26),
  'hand_streichen': (_handStreichen, -26),
  'hand_kratzen': (_handKratzen, -28),
  'hand_tuch': (_handTuch, -24),
  'hand_rad': (_handRad, -25),
  'hand_feder': (_handFeder, -24.5),
  'hand_blatt': (_handBlatt, -24),
  'hand_schraube': (_handSchraube, -27),
  'hand_krone': (_handKrone, -26),
  'hand_uhrdeckel': (_handUhrdeckel, -23),
  'hand_scheit': (_handScheit, -23),
  'hand_spaene': (_handSpaene, -25),
  'hand_feuer': (_handFeuer, -20),
  'hand_gurt': (_handGurt, -21),
  'hand_bremse': (_handBremse, -22.5),
  'hand_becher': (_handBecher, -23),
  'hand_kiste': (_handKiste, -22),
  'hand_porzellan': (_handPorzellan, -23),
  'hand_schellen': (_handSchellen, -23.5),
  'hand_buecher': (_handBuecher, -22),
  'hand_eisen': (_handEisen, -22),
  'hand_amboss': (_handAmboss, -19),
  'hand_oel': (_handOel, -26),
  'hand_beschlag': (_handBeschlag, -23.5),
  'hand_nagel': (_handNagel, -24),
  'hand_ruestung': (_handRuestung, -24),
  'hand_riemen': (_handRiemen, -24),
  'hand_schnalle': (_handSchnalle, -24),
  'hand_helm': (_handHelm, -21),
  'hand_messer': (_handMesser, -25),
  'hand_koerner': (_handKoerner, -28),
  'hand_platsch': (_handPlatsch, -22),
  'hand_zitrone': (_handZitrone, -26),
  'hand_topfdeckel': (_handTopfdeckel, -23),
  'hand_teig': (_handTeig, -24.5),
  'hand_zisch': (_handZisch, -24),
  'hand_band': (_handBand, -27),
  'hand_wuff': (_handWuff, -22),
  'hand_giesst': (_handGiesst, -25),
  'hand_ratsche': (_handRatsche, -26),
  'hand_herz': (_handHerz, -23),
  'hand_herzton': (_handHerzton, -24),
  'hand_atem': (_handAtem, -27),
  'hand_giemt': (_handGiemt, -26),
  'hand_magen': (_handMagen, -24),
};

/// Etwas streicht über etwas: [dauer] Sekunden Rauschen, das anschwillt und wieder geht, von [unruhe] durchzittert.
void _streift(Float64List p, KlangZufall z, double ab, double dauer, double a, List<Filter> filter, {double unruhe = 0.4, double rau = 60, double steil = 0.8}) {
  final w = Wanderer(z, rau), i0 = _n(ab), n = math.min(p.length - i0, _n(dauer));
  for (var i = 0; i < n; i++) {
    var x = z.rauschen();
    for (final f in filter) {
      x = f.schritt(x);
    }
    p[i0 + i] += x * a * math.pow(math.sin(math.pi * i / n), steil) * math.max(0, 1 + unruhe * w.schritt());
  }
}

/// Reibung, die hängenbleibt und losreißt: altes Holz, Leder, Eisen auf Eisen. Von [von] nach [bis] Rucken je Sekunde.
void _knarzt(Float64List p, KlangZufall z, double ab, double dauer, double a, double von, double bis, _Moden moden) {
  var t = 0.0;
  while (t < dauer) {
    final u = t / dauer, k = a * math.pow(math.sin(math.pi * (0.06 + 0.88 * u)), 0.7) * (0.55 + 0.45 * z.naechste());
    _koerper(p, z, ab + t, k.toDouble(), moden, streu: 0.012);
    t += (0.82 + 0.36 * z.naechste()) / (von * math.pow(bis / von, u));
  }
}

/// Eine Holzkiste kommt auf Bohlen auf: der Boden, die Bretter, und eine Ecke setzt nach.
void _kistenstoss(Float64List p, KlangZufall z, double ab, double a) {
  _stoss(p, z, ab, 0.9 * a, 0.007, [Filter.tief(1300), Filter.hoch(60)]);
  _koerper(p, z, ab, 1.0 * a, const [(74, 1, 0.13), (131, 0.9, 0.1), (218, 0.7, 0.075), (347, 0.45, 0.05), (612, 0.28, 0.032), (1080, 0.14, 0.02)], streu: 0.05);
  _stoss(p, z, ab + 0.052, 0.35 * a, 0.004, [Filter.tief(1900), Filter.hoch(120)]);
  _koerper(p, z, ab + 0.052, 0.36 * a, const [(164, 1, 0.07), (291, 0.7, 0.05), (488, 0.4, 0.035)], streu: 0.06);
}

/// Ein weicher Pinsel auf Messing.
Bus _handPinsel(int v) {
  final z = KlangZufall(9500 + v), p = Float64List(_n(0.3));
  _streift(p, z, 0.004, 0.2 + 0.03 * v, 0.8, [Filter.hoch(2600), Filter.tief(9000)], unruhe: 0.6, rau: 90);
  for (var k = 0; k < 7; k++) {
    _korn(p, z, 0.02 + 0.2 * z.naechste(), 0.03 * z.naechste(), 3600, 8200, 0.01);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.5);
}

/// Die flache Hand auf Frottee.
Bus _handStreichen(int v) {
  final z = KlangZufall(9510 + v), p = Float64List(_n(0.36));
  _streift(p, z, 0.004, 0.27 + 0.03 * z.naechste(), 0.9, [Filter.band(900 + 180.0 * v, q: 0.5), Filter.tief(4200)], unruhe: 0.5, rau: 40);
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.1, ziel: 0.5);
}

/// Hartes Wachs, mit dem Spatel aus dem Holz gekratzt.
Bus _handKratzen(int v) {
  final z = KlangZufall(9520 + v), p = Float64List(_n(0.28)), lang = 0.17 + 0.02 * v;
  _streift(p, z, 0.003, lang, 0.55, [Filter.band(2700 + 300.0 * v, q: 1.1)], unruhe: 0.9, rau: 160, steil: 0.6);
  _knarzt(p, z, 0.003, lang, 0.2, 150, 230 + 30.0 * v, const [(410, 1, 0.012), (980, 0.8, 0.009), (2150, 0.6, 0.006)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.55);
}

/// Ein schweres Handtuch wird umgeschlagen.
Bus _handTuch(int v) {
  final z = KlangZufall(9530 + v), p = Float64List(_n(0.6)), auf = 0.17 + 0.03 * z.naechste();
  _streift(p, z, 0.004, auf + 0.05, 0.5, [Filter.band(620, q: 0.5), Filter.tief(2600)], unruhe: 0.5, rau: 25);
  _stoss(p, z, auf, 1.0, 0.028, [Filter.tief(760), Filter.hoch(70)], an: 0.01, rosa: true);
  _stoss(p, z, auf + 0.006, 0.28, 0.05, [Filter.band(1500, q: 0.5)], an: 0.012);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.14, ziel: 0.65);
}

const _Moden _messing = [(2310, 1, 0.16), (3870, 0.7, 0.11), (5640, 0.45, 0.07), (8150, 0.2, 0.04)];

/// Ein Zahnrad rutscht auf seine Welle: ein Tippen, und die Zähne finden sich.
Bus _handRad(int v) {
  final z = KlangZufall(9540 + v), p = Float64List(_n(0.42)), f = const [0.72, 0.94, 1.22][(v - 1) % 3];
  _stoss(p, z, 0.002, 0.5, 0.0009, [Filter.hoch(2600)]);
  _koerper(p, z, 0.002, 0.5, [for (final (h, a, t) in _messing) (h * f, a, t)], streu: 0.01);
  for (var k = 0; k < 3; k++) {
    final t = 0.05 + 0.032 * k + 0.008 * z.naechste();
    _stoss(p, z, t, 0.34 - 0.07 * k, 0.0008, [Filter.hoch(3000)]);
    _koerper(p, z, t, 0.2 - 0.04 * k, [for (final (h, a, d) in _messing) (h * f * 1.02, a, d * 0.6)], streu: 0.02);
  }
  _koerper(p, z, 0.1, 0.3, const [(520, 1, 0.03), (870, 0.6, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.6);
}

/// Das Federhaus: schwer für seine Größe, und innen schwingt die Feder nach.
Bus _handFeder(int v) {
  final z = KlangZufall(9550 + v), p = Float64List(_n(0.9));
  _stoss(p, z, 0.002, 0.8, 0.0014, [Filter.band(2100, q: 0.6)]);
  _koerper(p, z, 0.002, 0.8, const [(610, 1, 0.06), (1190, 0.8, 0.05), (2480, 0.6, 0.06), (4100, 0.3, 0.04)]);
  final s = Schwinger();
  for (var i = 0; i < _n(0.75); i++) {
    final t = i / musikRate, f = 196 * (1 + 0.018 * math.sin(zweiPi * 11 * t) * math.exp(-t * 3));
    p[_n(0.012) + i] += 0.1 * s.saege(f) * weich(t / 0.004) * math.exp(-t * 6.5) + 0.05 * math.sin(zweiPi * f * 3.01 * t) * math.exp(-t * 5);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.68);
}

/// Ein Zifferblatt aus Emaille auf vier Pfeilern.
Bus _handBlatt(int v) {
  final z = KlangZufall(9560 + v), p = Float64List(_n(0.75));
  for (final (t, a) in const [(0.002, 1.0), (0.034, 0.45), (0.055, 0.3)]) {
    _stoss(p, z, t, 0.5 * a, 0.0009, [Filter.hoch(2000)]);
    _koerper(p, z, t, 0.42 * a, const [(1460, 1, 0.34), (2980, 0.6, 0.24), (4730, 0.4, 0.15), (7020, 0.2, 0.08)], streu: 0.004);
  }
  _koerper(p, z, 0.002, 0.3, const [(390, 1, 0.03), (710, 0.6, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.6);
}

/// Eine sehr kleine Schraube dreht sich ein Stück.
Bus _handSchraube(int v) {
  final z = KlangZufall(9570 + v), p = Float64List(_n(0.3));
  _knarzt(p, z, 0.004, 0.13 + 0.02 * v, 0.3, 90, 140, const [(1720, 1, 0.012), (2940, 0.8, 0.009), (5200, 0.4, 0.006)]);
  _stoss(p, z, 0.17 + 0.02 * v, 0.5, 0.0008, [Filter.hoch(2400)]);
  _koerper(p, z, 0.17 + 0.02 * v, 0.3, const [(1980, 1, 0.03), (3350, 0.7, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.55);
}

/// Die Krone einer Taschenuhr rastet eine Stufe weiter heraus.
Bus _handKrone(int v) {
  final z = KlangZufall(9580 + v), p = Float64List(_n(0.24));
  for (final (t, a) in const [(0.002, 0.45), (0.04, 1.0)]) {
    _stoss(p, z, t, 0.7 * a, 0.0009, [Filter.hoch(1900)]);
    _koerper(p, z, t, 0.4 * a, const [(1340, 1, 0.02), (2620, 0.8, 0.018), (4550, 0.5, 0.014)]);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.58);
}

/// Der hintere Deckel springt auf.
Bus _handUhrdeckel(int v) {
  final z = KlangZufall(9590 + v), p = Float64List(_n(0.6));
  _knarzt(p, z, 0.003, 0.05, 0.18, 120, 160, const [(2200, 1, 0.008), (3900, 0.6, 0.006)]);
  _stoss(p, z, 0.062, 0.9, 0.0012, [Filter.band(2900, q: 0.6)]);
  _koerper(p, z, 0.062, 0.55, const [(1870, 1, 0.22), (3120, 0.8, 0.17), (4980, 0.5, 0.11), (7300, 0.25, 0.06)], streu: 0.006);
  _koerper(p, z, 0.062, 0.25, const [(640, 1, 0.03)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.62);
}

/// Ein trockenes Scheit auf Scheite. Trockenes Holz klingt, nasses nicht.
Bus _handScheit(int v) {
  final z = KlangZufall(9600 + v), p = Float64List(_n(0.5)), f = const [0.86, 1.0, 1.17][(v - 1) % 3];
  for (final (t, a) in [(0.002, 1.0), (0.07 + 0.02 * z.naechste(), 0.5), (0.13 + 0.03 * z.naechste(), 0.22)]) {
    _stoss(p, z, t, 0.8 * a, 0.003, [Filter.tief(2800), Filter.hoch(150)]);
    _koerper(p, z, t, 0.95 * a, [(312 * f, 1, 0.075), (655 * f, 0.8, 0.055), (1130 * f, 0.5, 0.036), (1890 * f, 0.25, 0.022)], streu: 0.03);
    _koerper(p, z, t, 0.4 * a, const [(118, 1, 0.06)]);
  }
  // Rinde bröselt.
  for (var k = 0; k < 8; k++) {
    _korn(p, z, 0.05 + 0.3 * z.naechste(), 0.05 * z.naechste(), 1800, 5200, 0.007);
  }
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.76);
}

/// Eine Handvoll Späne, dazwischengesteckt.
Bus _handSpaene(int v) {
  final z = KlangZufall(9610 + v), p = Float64List(_n(0.6));
  for (var k = 0; k < 22; k++) {
    final t = 0.003 + 0.45 * math.pow(z.naechste(), 1.2), a = 0.3 + 0.7 * z.naechste(), f = 1100 + 1500 * z.naechste();
    _stoss(p, z, t.toDouble(), 0.3 * a, 0.0012, [Filter.hoch(1500)]);
    _koerper(p, z, t.toDouble(), 0.3 * a, [(f, 1, 0.018), (f * 1.9, 0.6, 0.012), (f * 2.9, 0.3, 0.008)]);
  }
  return _raum(p, raum: _gang, hall: 0.08, nach: 0.25, ziel: 0.6);
}

/// Das Feuer greift: ein tiefes Wuff im Kamin, dann knackt es.
Bus _handFeuer(int v) {
  final z = KlangZufall(9620 + v), p = Float64List(_n(2.0));
  _streift(p, z, 0.01, 0.75, 1.5, [Filter.tief(260), Filter.hoch(45)], unruhe: 0.35, rau: 14, steil: 0.7);
  _streift(p, z, 0.06, 1.5, 0.3, [Filter.band(620, q: 0.4), Filter.tief(1800)], unruhe: 0.7, rau: 18);
  for (var k = 0; k < 26; k++) {
    final t = 0.25 + 1.6 * z.naechste(), a = math.pow(z.naechste(), 2).toDouble();
    _stoss(p, z, t, 0.7 * a, 0.0012, [Filter.band(1300 + 2800 * z.naechste(), q: 0.9)]);
    _koerper(p, z, t, 0.3 * a, const [(530, 1, 0.012), (1240, 0.6, 0.008)], streu: 0.2);
  }
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.6, ziel: 0.76);
}

/// Ein Spanngurt: Das Band ratscht durch, die Schnalle packt zu.
Bus _handGurt(int v) {
  final z = KlangZufall(9630 + v), p = Float64List(_n(0.75)), lang = 0.34 + 0.04 * v;
  _streift(p, z, 0.004, lang, 0.7, [Filter.band(1900, q: 0.6)], unruhe: 0.8, rau: 200, steil: 0.5);
  _knarzt(p, z, 0.004, lang, 0.16, 70, 120, const [(760, 1, 0.01), (1500, 0.7, 0.008)]);
  _stoss(p, z, lang + 0.03, 1.0, 0.002, [Filter.band(2000, q: 0.6)]);
  _koerper(p, z, lang + 0.03, 0.7, const [(890, 1, 0.05), (1760, 0.8, 0.045), (3280, 0.5, 0.03)]);
  _koerper(p, z, lang + 0.03, 0.4, const [(170, 1, 0.05), (310, 0.6, 0.04)]);
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.3, ziel: 0.74);
}

/// Eine schwere Bremse gibt nach: Eisen löst sich von Eisen, dann entweicht Luft.
Bus _handBremse(int v) {
  final z = KlangZufall(9640 + v), p = Float64List(_n(1.15));
  _stoss(p, z, 0.002, 1.0, 0.004, [Filter.tief(2400), Filter.hoch(90)]);
  _koerper(p, z, 0.002, 1.0, const [(128, 1, 0.16), (271, 0.8, 0.13), (524, 0.6, 0.1), (1130, 0.35, 0.07), (2270, 0.2, 0.04)], streu: 0.02);
  final i0 = _n(0.07), hell = Filter.hoch(1600), weg = Filter.tief(7800 - 600.0 * v);
  for (var i = 0; i < _n(0.95); i++) {
    final t = i / musikRate;
    p[i0 + i] += 0.42 * weg.schritt(hell.schritt(z.rauschen())) * weich(t / 0.03) * math.exp(-t * (3.6 + 0.5 * v));
  }
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.5, ziel: 0.78);
}

const _Moden _steingut = [(1420, 1, 0.11), (2650, 0.7, 0.08), (4380, 0.45, 0.05), (6900, 0.18, 0.03)];

/// Ein Tablett voller Becher wird abgesetzt.
Bus _handBecher(int v) {
  final z = KlangZufall(9650 + v), p = Float64List(_n(0.7));
  _koerper(p, z, 0.002, 0.7, const [(142, 1, 0.08), (263, 0.8, 0.06), (471, 0.4, 0.04)]);
  _stoss(p, z, 0.002, 0.5, 0.003, [Filter.tief(2000), Filter.hoch(100)]);
  for (var k = 0; k < 9; k++) {
    final t = 0.004 + 0.24 * math.pow(z.naechste(), 1.6), a = (0.35 + 0.65 * z.naechste()) * math.exp(-t * 5), f = 0.78 + 0.6 * z.naechste();
    _stoss(p, z, t.toDouble(), 0.3 * a, 0.0009, [Filter.hoch(2400)]);
    _koerper(p, z, t.toDouble(), 0.34 * a, [for (final (h, g, d) in _steingut) (h * f, g, d)], streu: 0.02);
  }
  return _raum(p, raum: _gang, hall: 0.12, nach: 0.35, ziel: 0.72);
}

/// Eine Holzkiste kommt auf den Stapel.
Bus _handKiste(int v) {
  final z = KlangZufall(9660 + v), p = Float64List(_n(0.5));
  _kistenstoss(p, z, 0.002, 1);
  _knarzt(p, z, 0.1, 0.12, 0.1, 60, 40, const [(380, 1, 0.02), (720, 0.7, 0.014)]);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.18, ziel: 0.8);
}

/// Darin ist Porzellan. Noch.
Bus _handPorzellan(int v) {
  final z = KlangZufall(9670 + v), p = Float64List(_n(0.9));
  _kistenstoss(p, z, 0.002, 0.7);
  for (var k = 0; k < 16; k++) {
    final t = 0.01 + 0.5 * math.pow(z.naechste(), 1.5), a = (0.3 + 0.7 * z.naechste()) * math.exp(-t * 4), f = 1.1 + 0.9 * z.naechste();
    _koerper(p, z, t.toDouble(), 0.3 * a, [for (final (h, g, d) in _steingut) (h * f, g, d * 1.3)], streu: 0.02);
    _stoss(p, z, t.toDouble(), 0.2 * a, 0.0007, [Filter.hoch(3200)]);
  }
  return _raum(p, raum: _kammer, hall: 0.18, nach: 0.2, ziel: 0.74);
}

/// Darin sind Schellen. Jede hat etwas zu sagen.
Bus _handSchellen(int v) {
  final z = KlangZufall(9680 + v), p = Float64List(_n(1.3));
  _kistenstoss(p, z, 0.002, 0.6);
  for (var k = 0; k < 20; k++) {
    final t = 0.008 + 0.55 * math.pow(z.naechste(), 1.4), a = (0.25 + 0.75 * z.naechste()) * math.exp(-t * 3), f = const [1568.0, 1760.0, 2093.0, 2349.0, 2637.0][(5 * z.naechste()).floor()];
    for (final (m, g, t60) in const [(1.0, 1.0, 0.5), (2.41, 0.5, 0.3), (3.9, 0.3, 0.16)]) {
      mode(p, f * m, 0.13 * a * g, t60 * (0.7 + 0.5 * z.naechste()), ab: _n(t), phase: 6.28 * z.naechste());
    }
  }
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.25, ziel: 0.7);
}

/// Bücher wiegen mehr, als man denkt, und klingen nach nichts.
Bus _handBuecher(int v) {
  final z = KlangZufall(9690 + v), p = Float64List(_n(0.5));
  _kistenstoss(p, z, 0.002, 0.8);
  _stoss(p, z, 0.004, 1.2, 0.03, [Filter.tief(320), Filter.hoch(45)], an: 0.004, rosa: true);
  _stoss(p, z, 0.075, 0.4, 0.018, [Filter.tief(900), Filter.hoch(90)], an: 0.006);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.8);
}

/// Eine Kiste mit einer Nähmaschine darin: Gusseisen, und irgendwo dreht sich ein Rad weiter.
Bus _handEisen(int v) {
  final z = KlangZufall(9700 + v), p = Float64List(_n(0.95));
  _kistenstoss(p, z, 0.002, 1);
  _koerper(p, z, 0.006, 0.55, const [(342, 1, 0.22), (713, 0.8, 0.18), (1246, 0.55, 0.13), (2380, 0.3, 0.08)], streu: 0.02);
  for (var k = 0; k < 7; k++) {
    final t = 0.14 + 0.075 * k * (1 + 0.12 * k);
    if (t > 0.85) break;
    _stoss(p, z, t, 0.26 * math.exp(-0.32 * k), 0.0009, [Filter.hoch(2300)]);
    _koerper(p, z, t, 0.14 * math.exp(-0.32 * k), const [(1580, 1, 0.03), (2930, 0.7, 0.02)]);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.82);
}

/// Der Amboss. Der ganze Wagen weiß jetzt Bescheid.
Bus _handAmboss(int v) {
  final z = KlangZufall(9710 + v), p = Float64List(_n(1.7));
  _stoss(p, z, 0.003, 1.6, 0.012, [Filter.tief(900), Filter.hoch(32)]);
  _koerper(p, z, 0.003, 1.7, const [(47, 1, 0.34), (69, 0.9, 0.26), (112, 0.7, 0.17), (187, 0.5, 0.11), (322, 0.3, 0.07)], streu: 0.02);
  _koerper(p, z, 0.004, 0.3, const [(1187, 1, 0.9), (2764, 0.7, 0.7), (4390, 0.4, 0.4), (6120, 0.2, 0.2)], streu: 0.004);
  // Alles andere im Wagen antwortet.
  for (var k = 0; k < 16; k++) {
    final t = 0.05 + 0.5 * z.naechste(), a = 0.16 * math.exp(-t * 4) * (0.3 + 0.7 * z.naechste());
    _koerper(p, z, t, a, [(700 + 1700 * z.naechste(), 1, 0.04), (260 + 200 * z.naechste(), 0.8, 0.04)]);
  }
  _saettige(p, 1.2);
  return _raum(p, raum: _gang, hall: 0.16, nach: 0.6, ziel: 0.88);
}

/// Das Ölkännchen: Der Boden gibt nach, der Boden kommt zurück, ein Tropfen fällt.
Bus _handOel(int v) {
  final z = KlangZufall(9720 + v), p = Float64List(_n(0.75));
  for (final (t, a, f) in const [(0.003, 1.0, 1.0), (0.16, 0.8, 1.13)]) {
    _stoss(p, z, t, 0.6 * a, 0.0013, [Filter.band(1700, q: 0.7)]);
    _koerper(p, z, t, 0.55 * a, [(486 * f, 1, 0.05), (1012 * f, 0.8, 0.045), (1840 * f, 0.5, 0.03), (3350 * f, 0.25, 0.02)]);
  }
  var ph = 0.0;
  final i0 = _n(0.4 + 0.03 * v);
  for (var i = 0; i < _n(0.12); i++) {
    final t = i / musikRate;
    ph += zweiPi * (620 + 60.0 * v) * (1 + 3.5 * t) / musikRate;
    p[i0 + i] += 0.3 * math.sin(ph) * weich(t / 0.003) * math.exp(-t / 0.022);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.16, ziel: 0.6);
}

/// Schmiedeeisen legt sich an Eichenholz.
Bus _handBeschlag(int v) {
  final z = KlangZufall(9730 + v), p = Float64List(_n(0.85));
  for (final (t, a) in [(0.002, 1.0), (0.085 + 0.02 * z.naechste(), 0.45)]) {
    _stoss(p, z, t, 0.7 * a, 0.0018, [Filter.band(1900, q: 0.6)]);
    _koerper(p, z, t, 0.6 * a, const [(472, 1, 0.26), (1034, 0.8, 0.22), (1893, 0.6, 0.15), (3150, 0.35, 0.09)], streu: 0.008);
    _koerper(p, z, t, 0.7 * a, const [(96, 1, 0.11), (178, 0.8, 0.08), (307, 0.5, 0.06)], streu: 0.04);
  }
  return _raum(p, raum: _fels, hall: 0.12, nach: 0.7, ziel: 0.74);
}

/// Ein alter Nagel findet mit dem Daumen in sein altes Loch. Das Holz murrt.
Bus _handNagel(int v) {
  final z = KlangZufall(9740 + v), p = Float64List(_n(0.75)), lang = 0.4 + 0.05 * v;
  _knarzt(p, z, 0.004, lang, 0.5, 46 + 8.0 * v, 118, const [(236, 1, 0.022), (521, 0.9, 0.017), (1090, 0.6, 0.012), (2060, 0.35, 0.008)]);
  _stoss(p, z, lang + 0.02, 0.6, 0.003, [Filter.tief(1800), Filter.hoch(100)]);
  _koerper(p, z, lang + 0.02, 0.6, const [(138, 1, 0.07), (254, 0.8, 0.055), (902, 0.3, 0.05)]);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.35, ziel: 0.7);
}

/// Zweimal höflich auf einen Brustpanzer. Es ist niemand darin.
Bus _handRuestung(int v) {
  final z = KlangZufall(9750 + v), p = Float64List(_n(1.0));
  _stoss(p, z, 0.002, 0.7, 0.0022, [Filter.tief(3000), Filter.hoch(200)]);
  _koerper(p, z, 0.002, 0.75, const [(183, 1, 0.3), (297, 0.9, 0.34), (468, 0.7, 0.28), (731, 0.55, 0.22), (1240, 0.35, 0.15), (2170, 0.18, 0.09)], streu: 0.012);
  for (var k = 0; k < 4; k++) {
    _koerper(p, z, 0.03 + 0.1 * z.naechste(), 0.08, const [(1900, 1, 0.04), (3300, 0.6, 0.03)], streu: 0.1);
  }
  return _raum(p, raum: _fels, hall: 0.14, nach: 0.8, ziel: 0.74);
}

/// Steifes Leder, durch eine Schlaufe gezogen.
Bus _handRiemen(int v) {
  final z = KlangZufall(9760 + v), p = Float64List(_n(0.65)), lang = 0.36 + 0.04 * v;
  _knarzt(p, z, 0.004, lang, 0.35, 70, 38, const [(330, 1, 0.024), (690, 0.8, 0.017), (1340, 0.45, 0.01)]);
  _streift(p, z, 0.004, lang, 0.4, [Filter.band(1500, q: 0.6)], unruhe: 0.6, rau: 70);
  _stoss(p, z, lang + 0.03, 0.6, 0.008, [Filter.tief(1600), Filter.hoch(120)], an: 0.002);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.35, ziel: 0.66);
}

/// Der Dorn springt aus dem Loch, die Schnalle fällt gegen das Blech.
Bus _handSchnalle(int v) {
  final z = KlangZufall(9770 + v), p = Float64List(_n(0.7));
  for (final (t, a, f) in [(0.002, 0.8, 1.0), (0.075 + 0.015 * z.naechste(), 1.0, 0.87), (0.14 + 0.02 * z.naechste(), 0.4, 0.9), (0.185 + 0.02 * z.naechste(), 0.2, 0.92)]) {
    _stoss(p, z, t, 0.55 * a, 0.001, [Filter.hoch(2100)]);
    _koerper(p, z, t, 0.45 * a, [(1510 * f, 1, 0.11), (2760 * f, 0.8, 0.09), (4420 * f, 0.5, 0.06), (6500 * f, 0.2, 0.03)], streu: 0.01);
  }
  _koerper(p, z, 0.078, 0.25, const [(297, 1, 0.16), (468, 0.7, 0.13)]);
  return _raum(p, raum: _fels, hall: 0.1, nach: 0.6, ziel: 0.64);
}

/// Der Helm dreht sich im Kragen: Eisen auf Eisen, seit vierhundert Jahren ungeölt.
Bus _handHelm(int v) {
  final z = KlangZufall(9780 + v), p = Float64List(_n(1.25)), lang = 0.55 + 0.08 * v;
  _knarzt(p, z, 0.004, lang, 0.3, 62 + 10.0 * v, 96, const [(585, 1, 0.05), (1270, 0.9, 0.045), (2390, 0.6, 0.03), (3870, 0.35, 0.02)]);
  _streift(p, z, 0.004, lang, 0.3, [Filter.band(3100, q: 0.8)], unruhe: 0.8, rau: 90);
  _stoss(p, z, lang + 0.03, 0.8, 0.002, [Filter.band(1700, q: 0.6)]);
  _koerper(p, z, lang + 0.03, 0.7, const [(326, 1, 0.34), (597, 0.9, 0.36), (1043, 0.7, 0.28), (1764, 0.45, 0.18), (2890, 0.25, 0.1)], streu: 0.008);
  return _raum(p, raum: _fels, hall: 0.14, nach: 0.8, ziel: 0.76);
}

/// Einmal durch die Zwiebel: Es knirscht nass, dann kommt das Brett.
Bus _handMesser(int v) {
  final z = KlangZufall(9790 + v), p = Float64List(_n(0.34)), auf = 0.045 + 0.008 * v;
  for (var k = 0; k < 14; k++) {
    _stoss(p, z, 0.003 + auf * k / 14, 0.3 * (0.4 + 0.6 * z.naechste()), 0.0014, [Filter.band(1700 + 2100 * z.naechste(), q: 0.9)]);
  }
  _stoss(p, z, auf, 0.9, 0.0022, [Filter.tief(3400), Filter.hoch(140)]);
  _koerper(p, z, auf, 0.95, const [(214, 1, 0.055), (398, 0.8, 0.042), (742, 0.5, 0.028), (1350, 0.25, 0.016)], streu: 0.03);
  _koerper(p, z, auf, 0.1, const [(4300, 1, 0.09), (6800, 0.5, 0.06)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.74);
}

/// Körner rieseln in den Topf.
Bus _handKoerner(int v) {
  final z = KlangZufall(9800 + v), p = Float64List(_n(0.42));
  for (var k = 0; k < 46; k++) {
    final t = 0.003 + 0.32 * z.naechste(), a = math.sin(math.pi * (t / 0.34).clamp(0, 1)) * (0.2 + 0.8 * z.naechste());
    _korn(p, z, t, 0.13 * a, 1700, 6400, 0.006);
    if (k % 3 == 0) _stoss(p, z, t, 0.16 * a, 0.0007, [Filter.hoch(2600)]);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.5);
}

/// Etwas fällt in den vollen Topf.
Bus _handPlatsch(int v) {
  final z = KlangZufall(9810 + v), p = Float64List(_n(0.65));
  _stoss(p, z, 0.003, 0.7, 0.02, [Filter.tief(2300), Filter.hoch(200)], an: 0.004);
  _koerper(p, z, 0.003, 0.35, const [(196, 1, 0.07), (342, 0.6, 0.05)]);
  for (var k = 0; k < 12; k++) {
    final ab = 0.02 + 0.32 * math.pow(z.naechste(), 1.5), tau = 0.008 + 0.02 * z.naechste(), a = (k == 0 ? 0.6 : 0.26 * z.naechste()), f0 = (k == 0 ? 300 : 480 + 900 * z.naechste());
    var ph = 0.0;
    final i0 = _n(ab.toDouble()), n = math.min(p.length - i0, _n(tau * 6));
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      ph += zweiPi * f0 * (1 + 1.5 * t / (tau * 6)) / musikRate;
      p[i0 + i] += a * math.sin(ph) * weich(t / 0.002) * math.exp(-t / tau);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.72);
}

/// Eine halbe Zitrone gibt nach.
Bus _handZitrone(int v) {
  final z = KlangZufall(9820 + v), p = Float64List(_n(0.5));
  for (var k = 0; k < 30; k++) {
    final t = 0.004 + 0.32 * z.naechste(), a = math.sin(math.pi * (t / 0.34).clamp(0, 1)) * (0.3 + 0.7 * z.naechste());
    _stoss(p, z, t, 0.4 * a, 0.004, [Filter.band(700 + 1500 * z.naechste(), q: 1.8)], an: 0.001);
  }
  _streift(p, z, 0.004, 0.34, 0.25, [Filter.band(1300, q: 0.7)], unruhe: 0.9, rau: 50);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.6);
}

/// Der Deckel kommt auf den Topf und braucht einen Augenblick, bis er sitzt.
Bus _handTopfdeckel(int v) {
  final z = KlangZufall(9830 + v), p = Float64List(_n(1.0));
  var t = 0.002, a = 1.0;
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, t, 0.5 * a, 0.0014, [Filter.band(2300, q: 0.6)]);
    _koerper(p, z, t, 0.5 * a, const [(418, 1, 0.24), (893, 0.9, 0.24), (1562, 0.7, 0.19), (2540, 0.45, 0.13), (4070, 0.25, 0.08)], streu: 0.006);
    t += 0.088 * math.pow(0.7, k) + 0.012;
    a *= 0.55;
  }
  _koerper(p, z, 0.002, 0.5, const [(152, 1, 0.08), (268, 0.6, 0.06)]);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.76);
}

/// Teig auf dem Tisch, mit beiden Handballen.
Bus _handTeig(int v) {
  final z = KlangZufall(9840 + v), p = Float64List(_n(0.5));
  _stoss(p, z, 0.004, 1.0, 0.02, [Filter.tief(620), Filter.hoch(60)], an: 0.006, rosa: true);
  _koerper(p, z, 0.006, 0.5, const [(92, 1, 0.08), (161, 0.7, 0.06)]);
  _streift(p, z, 0.05, 0.26, 0.45, [Filter.band(780 + 130.0 * v, q: 0.8), Filter.tief(2400)], unruhe: 0.9, rau: 45);
  for (var k = 0; k < 5; k++) {
    _stoss(p, z, 0.2 + 0.14 * z.naechste(), 0.2 * z.naechste(), 0.004, [Filter.band(1200, q: 1.5)], an: 0.001);
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.7);
}

/// Feuchter Teig auf heißem Eisen.
Bus _handZisch(int v) {
  final z = KlangZufall(9850 + v), p = Float64List(_n(1.2));
  _stoss(p, z, 0.003, 0.5, 0.01, [Filter.tief(1100), Filter.hoch(90)], an: 0.002);
  final i0 = _n(0.012), hell = Filter.hoch(2300), weg = Filter.tief(9500), w = Wanderer(z, 60);
  for (var i = 0; i < _n(1.1); i++) {
    final t = i / musikRate;
    p[i0 + i] += 0.4 * weg.schritt(hell.schritt(z.rauschen())) * weich(t / 0.02) * weich((1.1 - t) / 0.4) * math.exp(-t * (2.6 + 0.4 * v)) * math.max(0.1, 1 + 0.7 * w.schritt());
  }
  for (var k = 0; k < 24; k++) {
    final t = 0.03 + 0.9 * z.naechste();
    _stoss(p, z, t, 0.3 * math.exp(-2 * t) * z.naechste(), 0.0009, [Filter.hoch(1700)]);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.14, ziel: 0.62);
}

/// Tonband, ein Stück von der Spule gezogen: Es knistert und flattert.
Bus _handBand(int v) {
  final z = KlangZufall(9860 + v), p = Float64List(_n(0.6));
  _papier(p, z, 0.01, 0.4, a: 0.35, knitter: 0.5);
  _streift(p, z, 0.004, 0.45, 0.35, [Filter.band(3600, q: 0.7)], unruhe: 0.9, rau: 34);
  _koerper(p, z, 0.02, 0.18, const [(640, 1, 0.03), (1180, 0.6, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.12, ziel: 0.55);
}

/// Ein kleiner Hund sagt genau einmal, was er denkt.
Bus _handWuff(int v) {
  final z = KlangZufall(9870 + v), p = Float64List(_n(0.36)), grund = const [430.0, 470.0, 395.0][(v - 1) % 3], n = _n(0.17 + 0.012 * v);
  final f1 = Filter.band(1000, q: 2.2), f2 = Filter.band(2100, q: 2.6), brust = Filter.band(460, q: 1.6), s = Schwinger(z.naechste());
  for (var i = 0; i < n; i++) {
    final u = i / n, f = grund * (1 + 0.55 * math.sin(math.pi * math.min(1, 1.5 * u)) - 0.25 * u);
    final x = s.saege(f * (1 + 0.03 * z.rauschen())) + 0.6 * z.rauschen();
    p[_n(0.004) + i] += weich(u / 0.05) * math.pow(1 - u, 0.8) * (f1.schritt(x) + 0.6 * f2.schritt(x) + 0.5 * brust.schritt(x));
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.72);
}

/// Aus einer kleinen Kanne auf Blumenerde: Es gluckst im Hals der Kanne, die Erde trinkt leise mit.
Bus _handGiesst(int v) {
  final z = KlangZufall(9880 + v), p = Float64List(_n(1.1));
  _streift(p, z, 0.02, 0.95, 0.32, [Filter.hoch(900), Filter.tief(4200)], unruhe: 0.7, rau: 26, steil: 0.6);
  for (var k = 0; k < 7; k++) {
    final ab = 0.03 + 0.13 * k + 0.03 * z.naechste(), f0 = 420 + 40.0 * v + 28 * k + 60 * z.naechste(), tau = 0.018 + 0.01 * z.naechste();
    var ph = 0.0;
    final i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 6));
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      ph += zweiPi * f0 * (1 + 1.2 * t / (tau * 6)) / musikRate;
      p[i0 + i] += 0.34 * math.sin(ph) * weich(t / 0.003) * math.exp(-t / tau);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.14, ziel: 0.6);
}

/// Sechs Zähne einer Ratsche, dann sitzt der Schlüssel.
Bus _handRatsche(int v) {
  final z = KlangZufall(9890 + v), p = Float64List(_n(0.62));
  for (var k = 0; k < 6 + v; k++) {
    final t = 0.004 + 0.052 * k + 0.006 * z.naechste();
    _stoss(p, z, t, 0.55, 0.0009, [Filter.hoch(2200)]);
    _koerper(p, z, t, 0.4, const [(1480, 1, 0.012), (2690, 0.8, 0.01), (4350, 0.5, 0.007)], streu: 0.03);
  }
  _koerper(p, z, 0.42 + 0.05 * v, 0.6, const [(720, 1, 0.03), (1310, 0.7, 0.024)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.6);
}

/// Ein Herzton, wie er durchs Hörrohr kommt: tief und rund, mit einem Rest Rauschen vom Hemd.
void _herzton(Float64List p, KlangZufall z, double ab, double a, double f0, double dauer) {
  final i0 = _n(ab), n = math.min(p.length - i0, _n(dauer * 5)), hemd = Filter.band(240, q: 0.7);
  var ph = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    ph += zweiPi * f0 * (1 + 0.5 * math.exp(-t / 0.018)) / musikRate;
    final e = weich(t / 0.006) * math.exp(-t / dauer);
    p[i0 + i] += a * e * (math.sin(ph) + 0.6 * math.sin(2 * ph) + 0.42 * math.sin(3 * ph) + 0.35 * hemd.schritt(z.rauschen()));
  }
}

/// Bumm, bumm: ein ganzer Schlag.
Bus _handHerz(int v) {
  final z = KlangZufall(9900 + v), p = Float64List(_n(0.55));
  _herzton(p, z, 0.004, 1, 92, 0.045);
  _herzton(p, z, 0.23, 0.72, 118, 0.032);
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.1, ziel: 0.8);
}

/// Bumm: ein halber Schlag, für Herzen, die stolpern oder galoppieren.
Bus _handHerzton(int v) {
  final z = KlangZufall(9910 + v), p = Float64List(_n(0.32));
  _herzton(p, z, 0.004, 1, 98, 0.042);
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.1, ziel: 0.76);
}

/// Ein Atemzug durchs Hörrohr, ein und aus.
void _atemzug(Float64List p, KlangZufall z, double a) {
  _streift(p, z, 0.02, 0.85, a, [Filter.band(520, q: 0.6), Filter.tief(1500)], unruhe: 0.35, rau: 18, steil: 1.1);
  _streift(p, z, 1.0, 1.05, 0.8 * a, [Filter.band(380, q: 0.6), Filter.tief(1100)], unruhe: 0.35, rau: 14, steil: 1.1);
}

/// Die Lunge ist frei.
Bus _handAtem(int v) {
  final z = KlangZufall(9920 + v), p = Float64List(_n(2.15));
  _atemzug(p, z, 0.9);
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.12, ziel: 0.5);
}

/// Die Lunge pfeift beim Ausatmen zwei Töne, die nicht zusammenpassen.
Bus _handGiemt(int v) {
  final z = KlangZufall(9930 + v), p = Float64List(_n(2.15));
  _atemzug(p, z, 0.6);
  for (final (f, a, ab, dauer) in [(618.0 + 20 * v, 0.2, 1.04, 0.85), (871.0 + 14 * v, 0.13, 1.2, 0.6), (704.0, 0.07, 0.2, 0.5)]) {
    final w = Wanderer(z, 5), i0 = _n(ab), n = _n(dauer);
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final u = i / n;
      ph += zweiPi * f * (1 + 0.02 * w.schritt() - 0.05 * u) / musikRate;
      p[i0 + i] += a * math.sin(ph) * math.pow(math.sin(math.pi * u), 0.7);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.12, ziel: 0.55);
}

/// Ein Magen führt Selbstgespräche.
Bus _handMagen(int v) {
  final z = KlangZufall(9940 + v), p = Float64List(_n(1.3));
  for (var k = 0; k < 11; k++) {
    final ab = 0.02 + 0.095 * k + 0.05 * z.naechste(), f0 = 105 + 130 * z.naechste() + (v == 1 ? 9.0 * k : 90 - 8.0 * k), tau = 0.03 + 0.03 * z.naechste();
    var ph = 0.0;
    final i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 5));
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      ph += zweiPi * f0 * (1 + 0.9 * t / (tau * 5)) / musikRate;
      p[i0 + i] += (0.3 + 0.4 * z.naechste() * 0.5) * (math.sin(ph) + 0.35 * math.sin(2.02 * ph)) * weich(t / 0.006) * math.exp(-t / tau);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.12, ziel: 0.66);
}
