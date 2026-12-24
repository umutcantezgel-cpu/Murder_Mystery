part of 'szenen.dart';

// Heiligabend im Haus der Detektei. Alle haben dasselbe Lied im Kopf, jeder nur
// ein Stück davon: Marlies summt es beim Rühren, Frau Sommerfeld spielt vier
// Takte und wartet, und um neun singen es zwölf Leute. Einer singt etwas anderes.

/// „Ihr Kinderlein, kommet“ (Melodie: Johann Abraham Peter Schulz, 1794) in
/// Achteln, ohne den Auftakt. Der steht am Ende der Strophe davor.
const _kommet = [
  (79, 2), (76, 1), (79, 1), (79, 2), (76, 1), (79, 1), (77, 2), (74, 1), (77, 1), (76, 3), (79, 1), //
  (79, 2), (76, 1), (79, 1), (79, 2), (76, 1), (79, 1), (77, 2), (74, 1), (77, 1), (76, 3), (76, 1), //
  (74, 2), (74, 1), (74, 1), (77, 2), (77, 1), (77, 1), (76, 2), (76, 1), (76, 1), (81, 3), (81, 1), //
  (79, 2), (79, 1), (79, 1), (84, 2), (79, 1), (76, 1), (79, 2), (77, 1), (74, 1), (72, 3), (79, 1),
];

/// Bass und Griff je Takt.
const _kommetGriffe = [
  (48, [64, 67]), (48, [64, 67]), (43, [62, 65]), (48, [60, 64]), //
  (48, [64, 67]), (48, [64, 67]), (43, [62, 65]), (48, [60, 64]), //
  (43, [59, 65]), (43, [62, 65]), (48, [60, 64]), (41, [60, 65]), //
  (48, [60, 64]), (52, [60, 67]), (43, [59, 65]), (48, [60, 64]),
];

/// Vier Takte auf Frau Sommerfelds Klavier ab [ab]; gibt zurück, wann sie um sind.
double _vierTakte(Bus b, KlangZufall z, double ab, double achtel, double v, {double g = 0.3}) {
  b.mische(barklavier(_hz(79), achtel, v, z), _n(ab), g: g);
  var t = ab + achtel;
  for (var takt = 0; takt < 4; takt++) {
    final (bass, griff) = _kommetGriffe[takt];
    b.mische(barklavier(_hz(bass), 1.8 * achtel, v * 0.8, z), _n(t + takt * 4 * achtel), g: 0.8 * g);
    for (final m in griff) {
      b.mische(barklavier(_hz(m), 1.4 * achtel, v * 0.6, z), _n(t + (takt * 4 + 2) * achtel), g: 0.55 * g);
    }
  }
  for (final (midi, lang) in _kommet.take(10)) {
    b.mische(barklavier(_hz(midi), (lang == 3 ? 3.6 : lang * 0.98) * achtel, v * (0.94 + 0.12 * z.naechste()), z), _n(t + 0.008 * z.naechste()), g: g);
    t += lang * achtel;
  }
  return t;
}

/// Frau Sommerfeld spielt vier Takte und wartet. Beim zweiten Mal ist sie
/// langsamer, vielleicht war es ihm zu schnell. Dann schneller. Dann horcht sie.
Bus viertakt() {
  final n = _n(41), z = KlangZufall(5511), b = Bus(n);
  _vierTakte(b, z, 0.5, 0.30, 0.52);
  _vierTakte(b, z, 11.4, 0.37, 0.46);
  _vierTakte(b, z, 24.2, 0.27, 0.58);
  // In der letzten Pause drückt sie noch einmal auf den ersten Ton, nur zur Sicherheit.
  b.mische(barklavier(_hz(79), 1.6, 0.3, z), _n(35.2), g: 0.26);
  return _mono(b, -25);
}

/// Marlies rührt und summt. Zwischendurch kostet sie, und dann fehlt genau der
/// Ton, bei dem sie den Löffel im Mund hatte.
Bus marliesSummt() {
  const achtel = 0.36;
  final n = _n(45.2), z = KlangZufall(5513), b = Bus(n);
  void summe(double ab, int von, int bis) {
    final p = _stimme(z, [for (final (midi, lang) in _kommet.sublist(von, bis)) (midi - 14, lang.toDouble(), 'm')], achtel, tuer: 1700);
    b.mische(Probe.mono(p), _n(ab), g: 0.55);
  }

  summe(1.0, 0, 21);
  // Sie kostet. Muskat.
  summe(16.4, 22, 32);
  summe(27.0, 0, 44);
  // Der Löffel geht am Topf entlang, immer rechtsherum.
  final p = Float64List(n), schab = Filter.band(1250, q: 1.6), dick = Filter.tief(420);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, runde = 0.5 + 0.5 * math.sin(zweiPi * s * (n / musikRate / 1.9).round() / (n / musikRate)), x = z.rauschen();
    p[i] = 0.10 * schab.schritt(x) * math.pow(runde, 3) + 0.10 * dick.schritt(x) * runde;
  }
  b.mische(Probe.mono(p), 0, g: 0.6);
  for (final t in const [15.0, 15.3, 26.2]) {
    final k = Float64List(_n(0.4));
    _moden(k, z, 0.002, 0.3, const [(890, 1, 0.12), (1730, 0.6, 0.08), (3010, 0.3, 0.05)]);
    b.mische(Probe.mono(k), _n(t), g: 0.35);
  }
  return _mono(b, -29);
}

/// Drei Hände, ein Akkordeon, und beim dritten Mal alle. [mal] zählt mit: Beim
/// ersten Mal traut sich nur das Klavier, beim zweiten summt jemand.
void _kommetStrophe(Bus b, KlangZufall z, double ab, double achtel, int mal) {
  for (final (takt, (bass, griff)) in _kommetGriffe.indexed) {
    final t = ab + takt * 4 * achtel;
    b.mische(barklavier(_hz(bass), 1.8 * achtel, 0.5, z), _n(t), g: 0.24, lage: -0.3);
    b.mische(barklavier(_hz(bass + 7), 1.5 * achtel, 0.36, z), _n(t + 2 * achtel), g: 0.16, lage: -0.3);
    // Die Mitte: Milo. Er zählt, das hört man.
    for (final k in const [1, 3]) {
      for (final m in griff) {
        b.mische(barklavier(_hz(m), 0.8 * achtel, 0.34 + 0.08 * z.naechste(), z), _n(t + k * achtel + 0.03 * z.naechste()), g: 0.13, lage: -0.05);
      }
    }
    // Herr Petersen atmet mit. In der ersten Strophe noch etwas spät.
    for (final m in griff) {
      b.mische(akkordeon(_hz(m), 3.8 * achtel, 0.3 + 0.06 * mal, z), _n(t + (mal == 1 ? 0.07 : 0.01)), g: mal == 1 ? 0.045 : 0.075, lage: 0.4);
    }
  }
  var t = ab;
  for (final (midi, lang) in _kommet) {
    b.mische(barklavier(_hz(midi), lang * achtel, 0.52 + 0.08 * z.naechste(), z), _n(t + 0.006 * z.naechste()), g: 0.26, lage: 0.1);
    if (mal == 3) b.mische(barklavier(_hz(midi + 12), lang * achtel, 0.34, z), _n(t + 0.01), g: 0.1, lage: 0.14);
    t += lang * achtel;
  }
  // Wer mitsingt: Umfang, Stärke, Platz am Tisch, wie weit daneben.
  final stimmen = switch (mal) {
    2 => const [(-14, 0.17, -0.5, 0.0, 'm'), (-24, 0.15, 0.6, 0.05, 'm')],
    3 => const [(-12, 0.30, -0.5, 0.0, 'a'), (-24, 0.30, 0.6, 0.06, 'o'), (-24, 0.22, 0.2, -0.12, 'a'), (-12, 0.20, 0.35, 0.1, 'o'), (0, 0.13, -0.2, 0.08, 'a')],
    _ => const <(int, double, double, double, String)>[],
  };
  for (final (um, g, lage, schief, vokal) in stimmen) {
    final ganz = um == -14 ? -12 : um;
    final p = _stimme(z, [for (final (k, (midi, lang)) in _kommet.take(43).indexed) (midi + ganz, lang.toDouble(), vokal == 'm' ? 'm' : (k % 3 == 1 ? 'e' : vokal))], achtel, tuer: 3000);
    if (schief != 0) {
      // Ein bisschen daneben und ein bisschen zu spät, wie an jedem Tisch.
      b.mische(Probe.mono(p), _n(ab + 0.02 + 0.3 * schief.abs()), g: g, lage: lage);
    } else {
      b.mische(Probe.mono(p), _n(ab), g: g, lage: lage);
    }
  }
  if (mal == 3) {
    // Can singt etwas anderes. Es passt erstaunlich gut.
    final p = _stimme(z, const [(64, 4, 'a'), (67, 4, 'o'), (65, 2, 'a'), (62, 2, 'a'), (64, 4, 'e'), (67, 4, 'a'), (72, 4, 'o'), (71, 2, 'a'), (67, 2, 'a'), (67, 4, 'o'), (71, 4, 'a'), (71, 4, 'e'), (72, 4, 'a'), (69, 4, 'o'), (72, 4, 'a'), (76, 4, 'a'), (71, 4, 'o'), (72, 3, 'a')], achtel, tuer: 2600);
    b.mische(Probe.mono(p), _n(ab + 0.05), g: 0.17, lage: -0.7);
  }
}

/// Die ganze Tafel: dreimal dasselbe Lied, und jedes Mal ist einer mehr dabei.
Bus hauskonzert() {
  const achtel = 0.31, strophe = 64 * achtel;
  final n = _n(3 * strophe + 2.4), z = KlangZufall(5541), b = Bus(n);
  for (var mal = 1; mal <= 3; mal++) {
    _kommetStrophe(b, z, 1.2 + (mal - 1) * strophe, achtel, mal);
  }
  return _mono(b, -24);
}

Bus _mono(Bus b, double pegel) {
  for (var i = 0; i < b.n; i++) {
    b.l[i] = b.r[i] = 0.5 * (b.l[i] + b.r[i]);
  }
  return b..pegele(pegel, decke: 0.85);
}

// --- Augenblicke --------------------------------------------------------------------------

/// „Ping.“ Es klingt sehr zufrieden.
void _pingt(Float64List p, KlangZufall z, double t, double a) {
  _moden(p, z, t, a, const [(1318.5, 1, 1.5), (2637, 0.5, 0.9), (3990, 0.2, 0.4), (5310, 0.08, 0.2)]);
  _stoss(p, z, t, 0.12 * a, 0.0015, Filter.hoch(4200));
}

Bus _ping(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _pingt(p, z, 0.02, 0.5);
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.4, samen: 1601), hall: 0.45, nach: 1.4);
}

/// Der Fahrstuhl läuft: ein Ruck, ein Motor von neunzehnhundertvierundfünfzig,
/// eine Kette. [schwer]: Es steht ein Klavier darin, und die Saiten zittern mit.
Float64List _fahrstuhl(KlangZufall z, double lang, {bool schwer = false, bool ping = true}) {
  final p = Float64List(_n(lang + (ping ? 2.6 : 0.6))), rau = Filter.band(170, q: 0.8), kette = Filter.band(1650, q: 1.6);
  var ph = 0.0;
  _stoss(p, z, 0.03, 0.8, 0.02, Filter.tief(300));
  _moden(p, z, 0.03, 0.4, const [(66, 1, 0.3), (205, 0.5, 0.16), (890, 0.2, 0.06)]);
  for (var i = 0; i < _n(lang); i++) {
    final s = i / musikRate, an = weich(s / (schwer ? 1.6 : 0.8)) * weich((lang - s) / 0.6), f = (schwer ? 58 : 76) * (0.6 + 0.4 * an), x = z.rauschen();
    ph += f / musikRate;
    p[i] += an * (0.3 * math.sin(zweiPi * ph) + 0.16 * math.sin(2 * zweiPi * ph) + 0.09 * math.sin(3 * zweiPi * ph) + 0.42 * rau.schritt(x) + 0.13 * kette.schritt(x) * math.pow(0.5 + 0.5 * math.sin(zweiPi * (schwer ? 3.4 : 6.5) * s), 4));
  }
  if (schwer) {
    for (var t = 0.4; t < lang - 0.6; t += 0.5 + 0.5 * z.naechste()) {
      _moden(p, z, t, 0.05 * (0.5 + z.naechste()), [(130.8, 1, 1.6), (196, 0.8, 1.4), (329.6, 0.6, 1.2), (392 + 130 * z.naechste(), 0.3, 0.9)]);
    }
  }
  _stoss(p, z, lang - 0.1, 0.7, 0.02, Filter.tief(320));
  _moden(p, z, lang - 0.1, 0.35, const [(72, 1, 0.3), (220, 0.5, 0.16)]);
  if (ping) _pingt(p, z, lang + 0.35, 0.42);
  return p;
}

Bus _fahrstuhlPing(KlangZufall z) => _raum(_fahrstuhl(z, 3.4), raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.45, samen: 1602), hall: 0.35, nach: 1.2);

/// Ein Klavier fährt Fahrstuhl.
Bus _klavierfaehrt(KlangZufall z) => _raum(_fahrstuhl(z, 5.6, schwer: true, ping: false), raum: Raum.neu(2.4, vor: 0.02, dumpf: 0.45, samen: 1603), hall: 0.4, nach: 1.4);

/// Der Schlüssel, der Strom, ein Licht, und unten „ping“.
Bus _fahrstuhlwacht(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _stoss(p, z, 0.03, 0.4, 0.003, Filter.band(2600, q: 1));
  _stoss(p, z, 0.18, 0.5, 0.004, Filter.band(1900, q: 1));
  for (var i = _n(0.5); i < p.length; i++) {
    final s = i / musikRate - 0.5;
    p[i] += 0.05 * weich(s / 0.5) * weich((2.9 - s) / 0.6) * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s) + 0.25 * math.sin(zweiPi * 300 * s));
  }
  for (final t in const [0.5, 0.58, 0.71]) {
    _stoss(p, z, t, 0.18, 0.002, Filter.hoch(3000));
  }
  _pingt(p, z, 1.55, 0.3);
  return _raum(p, raum: Raum.neu(2.6, vor: 0.05, dumpf: 0.45, samen: 1604), hall: 0.7, nach: 1.2);
}

/// Vier Takte, aus dem ersten Stock.
Bus _viertakt(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false);
  _vierTakte(b, z, 0.05, 0.30, 0.5, g: 0.5);
  b.filtere([() => Filter.tief(2300)]);
  b.addiere(Raum.neu(1.4, vor: 0.02, dumpf: 0.6, samen: 1605).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Drei Hände und ein Akkordeon, die erste halbe Strophe.
Bus _dreihaende(KlangZufall z) {
  final ganz = Bus(_n(22), ring: false);
  _kommetStrophe(ganz, z, 0.05, 0.31, 1);
  return _ausschnitt(ganz, 10.0, raum: 1606);
}

/// Alle.
Bus _allesingen(KlangZufall z) {
  final ganz = Bus(_n(23), ring: false);
  _kommetStrophe(ganz, z, 0.05, 0.31, 3);
  return _ausschnitt(ganz, 10.0, raum: 1607);
}

Bus _ausschnitt(Bus ganz, double lang, {required int raum}) {
  final b = Bus(_n(lang), ring: false);
  for (var i = 0; i < b.n; i++) {
    b.l[i] = ganz.l[i];
    b.r[i] = ganz.r[i];
  }
  b.addiere(Raum.neu(0.9, vor: 0.012, dumpf: 0.5, samen: raum).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 1.8);
}

/// Kurz vor elf: erst die kleine vom Gemeindehaus, dann die große vom Dom.
Bus _heiligabendglocken(KlangZufall z) {
  final p = Float64List(_n(9.0));
  void glocke(double t, double f, double a) => _moden(p, z, t, a, [(f * 0.5, 0.5, 5.5), (f, 0.8, 4.2), (f * 1.19, 0.6, 3.4), (f * 1.5, 0.35, 2.6), (f * 2, 0.7, 2.2), (f * 2.67, 0.25, 1.4), (f * 3.01, 0.2, 1.0)]);
  for (var k = 0; k < 9; k++) {
    glocke(0.05 + 0.86 * k, 587.3, 0.13 * (k == 0 ? 0.7 : 1) * (k > 5 ? 0.7 : 1));
  }
  for (final (t, a) in const [(3.1, 0.2), (4.95, 0.24), (6.8, 0.24)]) {
    glocke(t, 196, a);
  }
  final schnee = Filter.tief(2100);
  for (var i = 0; i < p.length; i++) {
    p[i] = schnee.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(3.6, vor: 0.09, dumpf: 0.7, samen: 1608), hall: 0.8, nach: 2.6);
}

/// Im Radio isst jemand Suppe. Einmal. Und noch einmal.
Bus _loeffelradio(KlangZufall z) {
  final p = Float64List(_n(4.4)), schmal = [Filter.hoch(300), Filter.tief(3400)];
  for (final t in const [0.12, 2.35]) {
    _moden(p, z, t, 0.4, const [(2280, 1, 0.16), (3610, 0.55, 0.1), (960, 0.4, 0.09)]);
    _stoss(p, z, t + 0.12, 0.14, 0.09, Filter.band(3100, q: 1.8));
    _moden(p, z, t + 0.9, 0.12, const [(2280, 1, 0.12), (3610, 0.5, 0.08)]);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.012 * z.rauschen();
    for (final f in schmal) {
      p[i] = f.schritt(p[i]);
    }
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.5, samen: 1609), hall: 0.15, nach: 0.4);
}

/// Es klingelt im Hörer, und im selben Augenblick klingelt es im Radio.
Bus _klingelradio(KlangZufall z) {
  final p = Float64List(_n(3.4)), radio = Float64List(_n(3.4)), schmal = [Filter.hoch(420), Filter.tief(2700)];
  for (var i = 0; i < _n(1.0); i++) {
    final s = i / musikRate;
    p[_n(0.05) + i] += 0.10 * math.sin(zweiPi * 425 * s) * weich(s / 0.01) * weich((1.0 - s) / 0.02);
  }
  for (var k = 0; k < 22; k++) {
    _moden(radio, z, 0.07 + 0.045 * k, 0.16, const [(1480, 1, 0.5), (1865, 0.8, 0.45), (3720, 0.4, 0.2)]);
  }
  for (var i = 0; i < p.length; i++) {
    var x = radio[i] + 0.01 * z.rauschen();
    for (final f in schmal) {
      x = f.schritt(x);
    }
    p[i] += x;
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 1610), hall: 0.2, nach: 0.6);
}

/// Zweiundachtzig Stufen in ungefähr neun Sprüngen, davor eine Kette.
Bus _milotreppe(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.03 + 0.055 * k + 0.02 * z.naechste(), 0.13, [(2700 + 1900 * z.naechste(), 1, 0.06), (4900 + 1500 * z.naechste(), 0.6, 0.04)]);
  }
  _stoss(p, z, 0.62, 0.3, 0.004, Filter.band(1500, q: 0.9));
  for (var k = 0; k < 9; k++) {
    final t = 1.0 + 0.36 * k * (1 - 0.012 * k), a = 0.25 + 0.075 * k;
    for (final d in const [0.0, 0.05]) {
      _stoss(p, z, t + d, 0.9 * a, 0.014, Filter.tief(520));
      _moden(p, z, t + d, 0.5 * a, [(92 + 12 * z.naechste(), 1, 0.12), (176, 0.6, 0.08), (410, 0.25, 0.04)]);
    }
  }
  return _raum(p, raum: Raum.neu(2.0, vor: 0.018, dumpf: 0.45, samen: 1611), hall: 0.5, nach: 1.2);
}

/// Ein Zettel fällt durch den Briefschlitz. Er kündigt sich nicht an.
Bus _briefschlitz(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _moden(p, z, 0.04, 0.22, const [(720, 1, 0.07), (1690, 0.7, 0.05), (3240, 0.4, 0.03)]);
  _stoss(p, z, 0.12, 0.3, 0.05, Filter.band(3600, q: 0.7));
  _moden(p, z, 0.42, 0.34, const [(690, 1, 0.09), (1610, 0.7, 0.06), (3120, 0.4, 0.04)]);
  _stoss(p, z, 0.86, 0.12, 0.03, Filter.band(2400, q: 0.6));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.5, samen: 1612), hall: 0.3, nach: 0.8);
}

/// In Florida klappert ein Vogel mit dem Schnabel, durchs Telefon.
Bus _schnabel(KlangZufall z) {
  final p = Float64List(_n(2.3)), schmal = [Filter.hoch(380), Filter.tief(3200)];
  for (final (ab, zahl, takt) in const [(0.05, 9, 0.062), (1.05, 13, 0.05)]) {
    for (var k = 0; k < zahl; k++) {
      final t = ab + takt * k, a = 0.5 * (0.6 + 0.4 * math.sin(math.pi * k / zahl));
      _moden(p, z, t, a, [(1180 + 90 * z.naechste(), 1, 0.022), (2250, 0.6, 0.014), (560, 0.4, 0.02)]);
      _stoss(p, z, t, 0.3 * a, 0.002, Filter.band(2000, q: 0.8));
    }
  }
  for (var i = 0; i < p.length; i++) {
    for (final f in schmal) {
      p[i] = f.schritt(p[i]);
    }
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 1613), hall: 0.12, nach: 0.4);
}

/// Der Bus hält, macht die Tür auf, wartet, macht sie zu und fährt weiter, ein
/// wenig gekränkt.
Bus _bushalt(KlangZufall z) {
  final p = Float64List(_n(8.4)), rau = Filter.tief(240), luft = Filter.band(3600, q: 0.6);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    final nah = s < 5.6 ? weich((s + 0.5) / 1.8) : math.exp(-(s - 5.6) / 1.5) * (1 + 0.5 * weich((s - 5.6) / 0.5));
    final f = s < 1.6 ? 44 - 14 * weich(s / 1.6) : (s < 5.6 ? 30.0 : 30 + 26 * weich((s - 5.6) / 1.9));
    ph += f / musikRate;
    p[i] = nah * (0.2 * math.sin(zweiPi * ph) + 0.16 * math.sin(2 * zweiPi * ph) + 0.12 * math.sin(3 * zweiPi * ph) + 0.08 * math.sin(5 * zweiPi * ph) + 0.35 * rau.schritt(x)) * (0.85 + 0.15 * math.sin(zweiPi * 7.5 * s));
    // Türen: auf, zu.
    for (final t in const [2.1, 4.7]) {
      if (s > t && s < t + 0.8) p[i] += 0.22 * luft.schritt(x) * weich((s - t) / 0.02) * weich((t + 0.8 - s) / 0.5);
    }
  }
  for (final t in const [2.75, 5.35]) {
    _stoss(p, z, t, 0.3, 0.02, Filter.tief(420));
  }
  // Die Bremse sagt etwas.
  for (var i = 0; i < _n(0.8); i++) {
    final s = i / musikRate;
    p[_n(1.0) + i] += 0.05 * math.sin(zweiPi * (1900 - 160 * s) * s) * math.sin(math.pi * s / 0.8);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.02, dumpf: 0.85, samen: 1614), hall: 0.16, nach: 0.6);
}

/// Zwölf Löffel, und einer schabt.
Bus _vieleloeffel(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 26; k++) {
    final f = 2000 + 1700 * z.naechste(), t = 0.03 + 4.2 * z.naechste();
    _moden(p, z, t, 0.05 + 0.13 * z.naechste(), [(f, 1, 0.13), (f * 1.58, 0.6, 0.08), (f * 0.42, 0.5, 0.07)]);
    if (k % 7 == 0) _stoss(p, z, t + 0.06, 0.10, 0.07, Filter.band(3100, q: 2));
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.5, samen: 1615), hall: 0.3, nach: 0.8);
}

/// Herr Petersen sagt „Guten Abend“, und am anderen Ende vom Flur klappert ein Skelett.
Bus _skelett(KlangZufall z) {
  final p = Float64List(_n(1.6));
  for (final (t, a) in const [(0.04, 1.0), (0.11, 0.8), (0.16, 0.5), (0.27, 0.9), (0.36, 0.5), (0.41, 0.4), (0.62, 0.35), (0.68, 0.25)]) {
    _moden(p, z, t, 0.4 * a, [(1050 + 600 * z.naechste(), 1, 0.05), (2300 + 900 * z.naechste(), 0.6, 0.03), (430 + 90 * z.naechste(), 0.5, 0.05)]);
  }
  final fern = Filter.tief(2600);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.0, vor: 0.05, dumpf: 0.5, samen: 1616), hall: 0.9, nach: 1.2);
}

/// Drei Leute schieben ein Klavier über alte Dielen. Bei jeder Fuge sagen alle
/// Saiten etwas dazu.
Bus _klavierrollt(KlangZufall z) {
  const lang = 3.6;
  final p = Float64List(_n(lang + 0.8)), rolle = Filter.band(145, q: 0.7), eisen = Filter.band(760, q: 1.4), ruck = Wanderer(z, 3);
  for (var i = 0; i < _n(lang); i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich(s / 0.4) * weich((lang - s) / 0.2) * (0.6 + 0.4 * ruck.schritt());
    p[i] = h * (0.9 * rolle.schritt(x) + 0.12 * eisen.schritt(x) * math.pow(0.5 + 0.5 * math.sin(zweiPi * 9 * s), 3));
  }
  for (final t in const [0.5, 1.15, 1.75, 2.5, 3.1, 3.58]) {
    _stoss(p, z, t, 0.5, 0.014, Filter.tief(260));
    _moden(p, z, t, 0.05, [(98, 1, 1.8), (146.8, 0.8, 1.6), (220 + 30 * z.naechste(), 0.6, 1.4), (370 + 90 * z.naechste(), 0.4, 1.1), (587, 0.25, 0.8)]);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.016, dumpf: 0.5, samen: 1610), hall: 0.3, nach: 1.0);
}

/// Sechs Leute rennen eine Treppe hinunter und versuchen, vor einem Fahrstuhl da zu sein.
Bus _allerennen(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (var wer = 0; wer < 6; wer++) {
    final takt = 0.17 + 0.05 * z.naechste(), hoch = 0.85 + 0.4 * z.naechste(), ende = 3.0 + 0.9 * z.naechste();
    for (var t = 0.03 + 0.14 * wer; t < ende; t += takt * (0.88 + 0.24 * z.naechste())) {
      final a = (0.5 + 0.5 * z.naechste()) * (1 - 0.55 * t / ende);
      _moden(p, z, t, 0.16 * a, [(104 * hoch, 1, 0.08), (236 * hoch, 0.7, 0.05), (610 * hoch, 0.3, 0.03)]);
      _stoss(p, z, t, 0.18 * a, 0.004, Filter.band(1300 * hoch, q: 0.8));
    }
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.45, samen: 1611), hall: 0.45, nach: 1.2);
}

/// Das Metronom tickt weiter, gekränkt, aber genau.
Bus _metronom(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (var k = 0; k < 5; k++) {
    final t = 0.04 + 0.58 * k, h = k.isEven ? 1.0 : 0.88;
    _moden(p, z, t, 0.3, [(1180 * h, 1, 0.035), (2650 * h, 0.5, 0.02), (520 * h, 0.5, 0.045)]);
    _stoss(p, z, t, 0.2, 0.0012, Filter.hoch(2500));
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 1612), hall: 0.2, nach: 0.6);
}
