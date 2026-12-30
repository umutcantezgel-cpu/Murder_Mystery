part of 'szenen.dart';

// Eine Augustnacht auf der „Geduld“: Herr Müller hört auf, fünf Herren fangen an
// zu summen, und auf einem alten Tonband singt eine Amsel im Mai.

/// Mitten auf dem See. Es kommt fast nichts zurück, und das sehr spät.
Raum _aufDemSee(int samen) => Raum.neu(1.9, vor: 0.11, dumpf: 0.66, samen: samen);

/// Herr Müller: zwei Zylinder, die sich abwechseln. [touren] je Sekunde, [laut] von null bis eins.
void _mueller(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) touren, double Function(double s) laut) {
  final tief = Filter.tief(180), topf = Filter.band(370, q: 0.9), nass = Filter.band(1200, q: 0.8), blech = Filter.band(760, q: 3);
  var ph = 0.0, letzter = -1, schlag = 0.0;
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate;
    ph += touren(s) / musikRate;
    if (ph.floor() != letzter) {
      letzter = ph.floor();
      schlag = 0.7 + 0.3 * z.naechste() + (letzter.isEven ? 0.2 : 0);
    }
    final v = ph - letzter, w = z.rauschen(), x = schlag * math.exp(-v * 7) * weich(v / 0.02);
    p[_n(ab) + i] += 0.5 * laut(s) * (1.7 * tief.schritt(0.6 * w * x + x) + 0.6 * topf.schritt(w * x) + 0.22 * nass.schritt(w * schlag * math.exp(-v * 3.2)) + 0.4 * blech.schritt(w * x));
  }
}

/// Ein Satz für den Liederkranz: (Schläge, erster Tenor, zweiter Tenor, erster Bass, zweiter Bass, Vokal).
typedef _Satz = List<(double, int, int, int, int, String)>;

// Fünf alte Volkslieder, nur die erste Zeile. Die Sätze sind für dieses Spiel gesetzt.
const _Satz _sternlein = [
  (0.5, 55, 50, 47, 43, 'a'), (0.5, 57, 54, 48, 42, 'u'), //
  (1, 59, 55, 50, 43, 'i'), (1, 59, 55, 50, 43, 'i'), (0.5, 60, 57, 48, 42, 'e'), (0.5, 57, 54, 48, 42, 'a'),
  (0.5, 64, 60, 52, 43, 'e'), (0.5, 62, 59, 50, 43, 'e'), (1, 62, 59, 50, 43, 'e'), (0.5, 59, 56, 53, 44, 'a'), (0.5, 62, 59, 53, 44, 'e'),
  (0.5, 62, 57, 52, 45, 'a'), (0.5, 60, 57, 52, 45, 'a'), (1, 60, 57, 52, 45, 'e'), (0.5, 62, 57, 48, 42, 'i'), (0.5, 60, 54, 48, 38, 'e'),
  (2, 59, 55, 50, 43, 'e'),
];
const _Satz _sternleinZweite = [
  (0.5, 62, 59, 50, 43, 'o'), (0.5, 59, 55, 50, 43, 'e'), //
  (0.5, 59, 55, 50, 38, 'e'), (0.5, 57, 54, 48, 38, 'e'), (1, 57, 54, 48, 42, 'a'), (0.5, 64, 60, 54, 45, 'e'), (0.5, 60, 57, 54, 42, 'e'),
  (0.5, 60, 57, 50, 43, 'e'), (0.5, 59, 55, 50, 43, 'e'), (1, 59, 55, 50, 43, 'e'), (0.5, 55, 50, 47, 43, 'a'), (0.5, 57, 54, 48, 42, 'e'),
  (1, 59, 55, 50, 43, 'a'), (1, 59, 55, 50, 43, 'e'), (0.5, 60, 57, 48, 42, 'o'), (0.5, 57, 54, 48, 42, 'e'),
  (1, 64, 60, 52, 48, 'a'), (1, 62, 59, 50, 43, 'a'), (0.5, 59, 56, 53, 44, 'a'), (0.5, 62, 59, 53, 44, 'e'),
  (0.5, 62, 57, 52, 45, 'a'), (0.5, 60, 57, 52, 45, 'a'), (1, 60, 57, 52, 45, 'e'), (0.5, 62, 57, 48, 42, 'o'), (0.5, 60, 54, 48, 38, 'e'),
  (3, 59, 55, 50, 43, 'a'),
];
const _Satz _koenigskinder = [
  (1, 50, 50, 47, 43, 'e'), //
  (1, 59, 55, 50, 43, 'a'), (0.5, 59, 55, 50, 43, 'e'), (0.5, 59, 55, 50, 43, 'a'), (0.5, 59, 54, 50, 38, 'o'), (0.5, 57, 54, 50, 38, 'o'), (1, 57, 54, 48, 42, 'i'),
  (1.5, 57, 54, 48, 42, 'i'), (0.5, 55, 50, 47, 43, 'e'), (1, 55, 50, 47, 43, 'e'), (1, 50, 50, 47, 43, 'i'),
  (1, 60, 57, 52, 45, 'a'), (0.5, 60, 57, 52, 45, 'e'), (0.5, 60, 57, 52, 45, 'a'), (0.5, 60, 57, 52, 45, 'a'), (0.5, 59, 55, 50, 43, 'a'), (0.5, 62, 59, 50, 43, 'e'), (0.5, 59, 55, 50, 43, 'o'),
  (2.6, 57, 54, 50, 38, 'i'),
];
const _Satz _uebernsee = [
  (1, 50, 50, 47, 43, 'e'), //
  (1, 59, 55, 50, 43, 'a'), (1, 59, 55, 50, 43, 'i'), (1, 59, 55, 50, 43, 'u'), (1, 60, 57, 52, 48, 'e'),
  (1, 62, 59, 50, 43, 'e'), (0.5, 64, 60, 52, 48, 'u'), (0.5, 62, 59, 50, 43, 'u'), (1, 62, 59, 50, 43, 'e'), (1, 59, 55, 50, 43, 'e'),
  (1, 60, 57, 48, 42, 'e'), (1, 60, 57, 48, 42, 'a'), (1, 62, 57, 50, 38, 'i'), (1, 60, 54, 48, 38, 'u'),
  (2.4, 59, 55, 50, 43, 'e'),
];
const _Satz _laterne = [
  (1, 50, 50, 47, 43, 'i'), //
  (2, 55, 50, 47, 43, 'e'), (1, 55, 50, 47, 43, 'i'), (1, 59, 55, 50, 43, 'a'), (1, 55, 50, 47, 43, 'e'), (1, 59, 55, 50, 43, 'a'),
  (3, 62, 59, 50, 43, 'e'), (2, 59, 55, 50, 43, 'e'), (1, 55, 50, 47, 43, 'u'),
  (1, 57, 54, 48, 42, 'a'), (1, 57, 54, 48, 42, 'e'), (1, 57, 54, 48, 42, 'a'), (1, 57, 54, 48, 38, 'e'), (1, 59, 57, 50, 38, 'e'), (1, 57, 54, 48, 38, 'i'),
  (4, 55, 50, 47, 43, 'i'),
];
const _Satz _gedanken = [
  (0.5, 55, 52, 48, 43, 'i'), (0.5, 55, 52, 48, 43, 'e'), //
  (1, 60, 55, 52, 48, 'a'), (1, 60, 55, 52, 48, 'e'), (0.5, 64, 60, 55, 48, 'i'), (0.5, 60, 55, 52, 48, 'i'),
  (2, 55, 52, 48, 48, 'a'), (1, 55, 52, 48, 48, 'e'),
  (1, 53, 50, 47, 43, 'a'), (1, 50, 47, 43, 43, 'i'), (1, 55, 53, 47, 43, 'e'),
  (1, 52, 48, 43, 48, 'a'), (2.2, 48, 43, 40, 36, 'e'),
];

/// Der Liederkranz: fünf Herren, dicht nebeneinander. Beim Summen sind die Lippen
/// zu, dann ist es kein Lied, dann hat auch keiner etwas gesagt.
Bus _liederkranz(KlangZufall z, _Satz satz, double schlag, {bool gesummt = true, double tuer = 1500, double breit = 0.6}) {
  final lang = satz.fold(0.0, (a, t) => a + t.$1) * schlag, b = Bus(_n(lang + 1.4), ring: false);
  void singt(int Function((double, int, int, int, int, String) t) ton, double cent, double spaet, double g, double lage, double hell) {
    final p = _stimme(z, [for (final t in satz) (ton(t), t.$1, gesummt ? 'm' : t.$6)], schlag * (1 + 0.003 * z.rauschen()), tuer: hell);
    final v = math.pow(2, cent / 1200).toDouble(), q = Float64List((p.length / v).floor() - 2);
    for (var i = 0; i < q.length; i++) {
      final x = i * v, k = x.floor();
      q[i] = p[k] + (p[k + 1] - p[k]) * (x - k);
    }
    b.mische(Probe.mono(q), _n(0.02 + spaet), g: g, lage: lage * breit);
  }

  singt((t) => t.$2, 4, 0.0, 0.46, -0.5, tuer);
  // Herr Böttcher führt. Er ist immer ein kleines bisschen vorher da.
  singt((t) => t.$2, -9, 0.012, 0.34, 0.05, 0.85 * tuer);
  singt((t) => t.$3, -5, 0.045, 0.38, -0.9, 0.9 * tuer);
  singt((t) => t.$4, 7, 0.03, 0.4, 0.55, 0.75 * tuer);
  singt((t) => t.$5, -3, 0.055, 0.5, 0.95, 0.7 * tuer);
  return b;
}

/// Ein einzelner Ton des Liederkranzes, für die Aufgabe, in der man ihn dirigiert: drei Herren auf derselben Höhe, keiner ganz genau.
Bus chorton(int midi) {
  final z = KlangZufall(4700 + midi), b = Bus(_n(1.7), ring: false);
  for (final (i, (cent, spaet, g, lage)) in const [(4.0, 0.0, 0.5, -0.4), (-8.0, 0.02, 0.42, 0.1), (3.0, 0.035, 0.42, 0.5)].indexed) {
    final p = _stimme(z, [(midi, 1, 'm')], 1.05, tuer: 1500 - 180.0 * i), v = math.pow(2, cent / 1200).toDouble(), q = Float64List((p.length / v).floor() - 2);
    for (var j = 0; j < q.length; j++) {
      final x = j * v, k = x.floor();
      q[j] = p[k] + (p[k + 1] - p[k]) * (x - k);
    }
    b.mische(Probe.mono(q), _n(0.004 + spaet), g: g, lage: lage);
  }
  b.addiere(Raum.neu(0.8, vor: 0.02, dumpf: 0.75, samen: 3809).hall(b), 0.22);
  return b..blende(ein: 0.004, aus: 0.5);
}

/// Ein Lied, auf dem Vordeck gesummt.
Bus _gesummtesLied(KlangZufall z, _Satz satz, double schlag, int samen) {
  final b = _liederkranz(z, satz, schlag);
  b.addiere(Raum.neu(0.8, vor: 0.03, dumpf: 0.75, samen: samen).hall(b), 0.28);
  return b..blende(ein: 0.005, aus: 0.7);
}

Bus _liedkoenigskinder(KlangZufall z) => _gesummtesLied(z, _koenigskinder, 0.56, 3801);
Bus _lieduebernsee(KlangZufall z) => _gesummtesLied(z, _uebernsee, 0.46, 3802);
Bus _liedsternlein(KlangZufall z) => _gesummtesLied(z, _sternlein, 0.68, 3803);
Bus _liedlaterne(KlangZufall z) => _gesummtesLied(z, _laterne, 0.3, 3804);
Bus _liedgedanken(KlangZufall z) => _gesummtesLied(z, _gedanken, 0.6, 3805);

/// Fünf Herren, die nicht nervös sind. Sie merken es erst nach dem ersten Vers.
Bus herrenSummen() {
  final z = KlangZufall(4471), n = _n(47), b = Bus(n);
  void vers(_Satz satz, double ab, double schlag, double g) {
    final v = _liederkranz(z, satz, schlag, tuer: 1300);
    for (var i = 0; i < v.n && _n(ab) + i < n; i++) {
      final x = 0.7 * g * (v.l[i] + v.r[i]);
      b.l[_n(ab) + i] += x;
      b.r[_n(ab) + i] += x;
    }
  }

  vers(_sternlein, 0.6, 0.72, 0.9);
  vers(_sternleinZweite, 9.8, 0.72, 1.0);
  // Einer räuspert sich. Sie fangen lieber etwas anderes an.
  final r = Float64List(_n(0.9));
  _wusch(r, z, 0.02, 0.22, 0.4, Filter.band(620, q: 1.4), ein: 0.2);
  _wusch(r, z, 0.34, 0.3, 0.5, Filter.band(540, q: 1.4), ein: 0.2);
  b.mische(Probe.mono(r), _n(26.4), g: 0.3);
  vers(_gedanken, 29.0, 0.62, 0.85);
  vers(_gedanken, 37.6, 0.62, 0.7);
  return _mono(b, -31);
}

/// Die Maschine schnauft noch zweimal. Dann hört man, wie groß der See ist.
Bus _maschineaus(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _mueller(p, z, 0, 2.3, (s) => s < 1.0 ? 5.6 : 5.6 - 2.6 * weich((s - 1.0) / 1.2), (s) => weich(s / 0.2) * weich((2.3 - s) / 0.12));
  for (final (t, a) in const [(2.62, 1.0), (3.35, 0.75)]) {
    _wusch(p, z, t, 0.5, 0.8 * a, Filter.band(260, q: 0.8), ein: 0.12);
    _wusch(p, z, t + 0.05, 0.6, 0.35 * a, Filter.band(1300, q: 0.6), ein: 0.2);
    _moden(p, z, t, 0.6 * a, const [(58, 1, 0.2), (97, 0.6, 0.15), (410, 0.15, 0.08)]);
  }
  // Der Hebel rastet ein, das Blech kühlt ab, die letzte Welle kommt an.
  _moden(p, z, 3.95, 0.14, const [(620, 1, 0.07), (1510, 0.6, 0.05)]);
  _platscht(p, z, 4.7, 0.28);
  _platscht(p, z, 5.9, 0.16);
  _moden(p, z, 5.3, 0.05, const [(2350, 1, 0.12), (3900, 0.4, 0.06)]);
  return _raum(p, raum: _aufDemSee(3811), hall: 0.35, nach: 1.6);
}

/// Zwanzig Leute sagen gleichzeitig „Oh“, so leise man das zu zwanzigst kann.
Bus _ohchor(KlangZufall z) {
  final b = Bus(_n(2.6), ring: false);
  for (var k = 0; k < 20; k++) {
    final frau = k.isEven, kind = k > 16;
    final ton = (kind ? 71 : frau ? 62 : 50) + (5 * z.rauschen()).round(), lang = 0.75 + 0.4 * z.naechste();
    final p = _stimme(z, [(ton + 2, 0.16, 'o'), (ton, 0.3 * lang, 'o'), (ton - 3, 0.75 * lang, 'o')], 1, tuer: 1500 + 900 * z.naechste());
    b.mische(Probe.mono(p), _n(0.05 + 0.22 * z.naechste()), g: 0.09 + 0.05 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  final hauch = Float64List(_n(2.0));
  _wusch(hauch, z, 0.02, 1.3, 0.12, Filter.band(900, q: 0.6), ein: 0.25);
  b.mische(Probe.mono(hauch), 0);
  b.addiere(_aufDemSee(3812).hall(b), 0.45);
  return b..blende(ein: 0.005, aus: 0.9);
}

/// Die Lampions gehen an, einer nach dem anderen, wie Leute, die sich recken.
Bus _lampions(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _moden(p, z, 0.05, 0.35, const [(190, 1, 0.05), (640, 0.7, 0.04), (1900, 0.4, 0.02)]);
  for (var k = 0; k < 9; k++) {
    final t = 0.4 + 0.36 * k + 0.05 * z.rauschen(), f = 1150 * math.pow(2, k / 12 * 1.4).toDouble();
    _stoss(p, z, t, 0.25, 0.0015, Filter.band(2600, q: 0.8));
    _moden(p, z, t, 0.05, [(f, 1, 0.4), (2.76 * f, 0.35, 0.16)]);
    _wusch(p, z, t, 0.4, 0.02, Filter.band(5200, q: 0.8), ein: 0.2);
  }
  _lampensummen(p, z, 0.4, 4.0, (s) => 0.012 * weich(s / 3) * weich((4.0 - s) / 0.5));
  return _raum(p, raum: _aufDemSee(3813), hall: 0.3, nach: 1.2);
}

/// Er dreht den Schlüssel, er dreht ihn noch einmal, er dreht ihn andersherum.
Bus _schluesseldrei(KlangZufall z) {
  final p = Float64List(_n(4.0));
  for (final (t, lang, f) in const [(0.15, 0.42, 1500.0), (1.25, 0.42, 1560.0), (2.5, 0.6, 1320.0)]) {
    _knarzt(p, z, t, lang, 60, 0.18, f: f);
    _moden(p, z, t, 0.16, const [(2900, 1, 0.05), (4700, 0.6, 0.03)]);
    _stoss(p, z, t + lang, 0.7, 0.003, Filter.band(1200, q: 0.7));
    _moden(p, z, t + lang, 0.26, const [(410, 1, 0.05), (1230, 0.6, 0.04), (3300, 0.3, 0.03)]);
  }
  // Der Anhänger pendelt nach. Sonst geschieht nichts.
  for (final (t, a) in const [(3.25, 0.5), (3.45, 0.3), (3.62, 0.18)]) {
    _moden(p, z, t, 0.08 * a, const [(3600, 1, 0.09), (5900, 0.5, 0.05)]);
  }
  return _raum(p, raum: _stube(3814), hall: 0.18, nach: 0.5);
}

/// Aus dem See kommt ein Marmeladenglas. Es tropft, und innen ist es trocken.
Bus _glasauf(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _platscht(p, z, 0.02, 0.8);
  for (var t = 0.5; t < 2.6; t += 0.09 + 0.14 * z.naechste()) {
    _blase(p, z, t, 0.14 * math.exp(-t / 1.4), 900 + 900 * z.naechste());
  }
  _moden(p, z, 0.85, 0.16, const [(1480, 1, 0.12), (3300, 0.4, 0.06)]);
  // Der Deckel wehrt sich, dann macht er „plopp“.
  _knarzt(p, z, 1.5, 0.9, 38, 0.24, f: 2100);
  _stoss(p, z, 2.55, 0.9, 0.006, Filter.band(520, q: 1.2));
  _moden(p, z, 2.55, 0.3, const [(640, 1, 0.05), (2200, 0.5, 0.05)]);
  _wusch(p, z, 2.9, 0.7, 0.16, Filter.band(1700, q: 0.5), ein: 0.4);
  _moden(p, z, 3.6, 0.13, const [(2600, 1, 0.12), (4300, 0.6, 0.08), (6100, 0.3, 0.05)]);
  return _raum(p, raum: _aufDemSee(3815), hall: 0.2, nach: 0.8);
}

/// Deckel zu, Knoten fest, und es sinkt.
Bus _glashinab(KlangZufall z) {
  final p = Float64List(_n(4.0));
  _knarzt(p, z, 0.05, 0.7, 34, 0.22, f: 1900);
  _tauStrafft(p, z, 0.95, 0.5, 0.35, 700);
  _platscht(p, z, 1.7, 0.55);
  // Die Schnur läuft über die Reling.
  for (var t = 1.9; t < 3.3; t += 0.035) {
    _stoss(p, z, t, 0.07 * (3.4 - t), 0.003, Filter.band(1500 + 300 * z.naechste(), q: 0.9));
  }
  for (var k = 0; k < 7; k++) {
    _blase(p, z, 2.0 + 0.16 * k + 0.05 * z.naechste(), 0.16 * math.pow(0.8, k).toDouble(), 420 - 25.0 * k, lang: 0.09);
  }
  return _raum(p, raum: _aufDemSee(3816), hall: 0.22, nach: 0.8);
}

/// Ein Boot, das achtundzwanzig Jahre lang nicht im Wasser war, ist im Wasser.
Bus _bootwasser(KlangZufall z) {
  final p = Float64List(_n(5.6));
  _wusch(p, z, 0.02, 0.6, 0.5, Filter.band(800, q: 0.5), ein: 0.3);
  _tauStrafft(p, z, 0.7, 1.7, 0.7, 380);
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 0.85 + 0.23 * k, 0.12, const [(980, 1, 0.03), (2300, 0.6, 0.02)]);
  }
  _stoss(p, z, 2.75, 1.0, 0.05, Filter.tief(260));
  _moden(p, z, 2.75, 0.6, const [(82, 1, 0.24), (147, 0.6, 0.18), (233, 0.35, 0.12)]);
  _platscht(p, z, 2.78, 1.3);
  _wusch(p, z, 2.85, 1.3, 0.45, Filter.band(1300, q: 0.45), ein: 0.12);
  // Es ist dicht. Fast.
  _platscht(p, z, 4.0, 0.35);
  _moden(p, z, 4.4, 0.14, const [(92, 1, 0.2), (171, 0.5, 0.15)]);
  _blase(p, z, 4.9, 0.12, 520, lang: 0.1);
  return _raum(p, raum: _aufDemSee(3817), hall: 0.3, nach: 1.2);
}

/// Aus dem Dunkeln kommt ein Schwan. Er quietscht bei jedem Tritt, links tiefer als rechts.
Bus _schwanquietscht(KlangZufall z) {
  final p = Float64List(_n(7.4));
  for (var k = 0; k < 11; k++) {
    final t = 0.1 + 0.62 * k, nah = 0.25 + 0.75 * k / 10, links = k.isEven;
    _angel(p, z, t, 0.3, 0.2 * nah, links ? 780 : 1020, links ? 1060 : 1390, ruck: 26);
    _wusch(p, z, t + 0.12, 0.4, 0.34 * nah, Filter.band(620, q: 0.7), ein: 0.25);
    for (var j = 0; j < 3; j++) {
      _blase(p, z, t + 0.2 + 0.25 * z.naechste(), 0.13 * nah, 500 + 500 * z.naechste());
    }
  }
  // Er stößt sanft an.
  _moden(p, z, 6.95, 0.35, const [(140, 1, 0.12), (310, 0.7, 0.09), (560, 0.4, 0.06)]);
  return _raum(p, raum: _aufDemSee(3818), hall: 0.3, nach: 1.2);
}

/// Riemen im Wasser. Sehr gleichmäßig, und mit jedem Zug ein Stück weiter weg.
Bus _riemen(KlangZufall z) {
  final p = Float64List(_n(11.2));
  for (var k = 0; k < 6; k++) {
    final t = 0.15 + 1.75 * k, a = math.pow(0.76, k).toDouble();
    _knarzt(p, z, t, 0.32, 24, 0.2 * a, f: 420);
    _wusch(p, z, t + 0.28, 0.75, 0.55 * a, Filter.band(560, q: 0.8), ein: 0.12);
    _wusch(p, z, t + 0.34, 0.8, 0.16 * a, Filter.band(1900, q: 0.6), ein: 0.3);
    for (var j = 0; j < 5; j++) {
      _blase(p, z, t + 1.0 + 0.11 * j + 0.03 * z.naechste(), 0.12 * a * (1 - 0.12 * j), 900 + 500 * z.naechste(), lang: 0.04);
    }
    _moden(p, z, t + 0.02, 0.1 * a, const [(210, 1, 0.07), (520, 0.5, 0.05)]);
  }
  return _raum(p, raum: _aufDemSee(3819), hall: 0.4, nach: 1.4);
}

/// Das Ruderboot legt an: Holz an Holz, ein Tau, vier Füße auf einer Leiter.
Bus _bootlegtan(KlangZufall z) {
  final p = Float64List(_n(5.4));
  _platscht(p, z, 0.05, 0.5);
  _stoss(p, z, 0.55, 0.6, 0.03, Filter.tief(340));
  _moden(p, z, 0.55, 0.45, const [(104, 1, 0.16), (188, 0.6, 0.12), (420, 0.25, 0.07)]);
  _moden(p, z, 0.98, 0.2, const [(112, 1, 0.14), (201, 0.5, 0.1)]);
  _tauStrafft(p, z, 1.3, 0.7, 0.6, 430);
  for (var k = 0; k < 6; k++) {
    final t = 2.3 + 0.44 * k + 0.05 * z.rauschen();
    _moden(p, z, t, 0.2, const [(165, 1, 0.09), (355, 0.6, 0.06), (900, 0.2, 0.04)]);
    if (k.isOdd) _knarzt(p, z, t + 0.05, 0.24, 26, 0.14, f: 560);
  }
  _platscht(p, z, 4.7, 0.25);
  return _raum(p, raum: _aufDemSee(3820), hall: 0.25, nach: 1.0);
}

/// Ein Marmeladenglas, das seit gestern Abend zubleiben musste.
Bus _deckelab(KlangZufall z) {
  final p = Float64List(_n(1.9));
  _knarzt(p, z, 0.04, 0.55, 40, 0.3, f: 2100);
  _stoss(p, z, 0.66, 1.0, 0.006, Filter.band(540, q: 1.3));
  _moden(p, z, 0.66, 0.4, const [(660, 1, 0.05), (1500, 0.6, 0.1), (3300, 0.35, 0.07)]);
  for (final (t, a) in const [(1.15, 1.0), (1.27, 0.6), (1.36, 0.36), (1.42, 0.2)]) {
    _moden(p, z, t, 0.16 * a, const [(2450, 1, 0.09), (3900, 0.7, 0.06), (5600, 0.4, 0.04)]);
  }
  return _raum(p, raum: _draussen(), hall: 0.15, nach: 0.5);
}

/// Der richtige Schlüssel. Herr Müller hustet zweimal, schüttelt sich und läuft.
/// Fünf Herren klatschen für einen Diesel.
Bus _muellerlaeuft(KlangZufall z) {
  final p = Float64List(_n(10.4));
  _moden(p, z, 0.05, 0.2, const [(2900, 1, 0.05), (4700, 0.6, 0.03)]);
  _stoss(p, z, 0.3, 0.8, 0.003, Filter.band(1100, q: 0.7));
  _moden(p, z, 0.3, 0.3, const [(390, 1, 0.05), (1180, 0.6, 0.04)]);
  // Der Anlasser.
  final an = Schwinger(), anf = Filter.band(900, q: 0.8);
  for (var i = 0; i < _n(1.0); i++) {
    final s = i / musikRate;
    p[_n(0.45) + i] += 0.13 * anf.schritt(an.saege(118 + 16 * math.sin(zweiPi * 6.5 * s))) * weich(s / 0.05) * weich((1.0 - s) / 0.08);
  }
  for (final (t, a) in const [(1.35, 1.0), (1.95, 0.85)]) {
    _stoss(p, z, t, 1.2 * a, 0.03, Filter.band(190, q: 0.7));
    _wusch(p, z, t, 0.42, 0.7 * a, Filter.band(420, q: 0.7), ein: 0.06);
    _moden(p, z, t, 0.7 * a, const [(62, 1, 0.18), (105, 0.6, 0.12)]);
  }
  // Er schüttelt sich.
  for (var t = 2.5; t < 3.4; t += 0.055) {
    _moden(p, z, t, 0.14 + 0.08 * z.naechste(), [(240 + 80 * z.naechste(), 1, 0.04), (1300, 0.4, 0.02)]);
  }
  _mueller(p, z, 2.6, 7.8, (s) => 2.4 + 3.4 * weich(s / 1.6), (s) => weich(s / 0.5) * (s < 1.2 ? 0.75 + 0.35 * math.sin(zweiPi * 2.1 * s) : 1) * weich((7.8 - s) / 2.4));
  for (var mann = 0; mann < 5; mann++) {
    for (var t = 4.2 + 0.12 * mann; t < 7.6 - 0.2 * mann; t += (0.27 + 0.02 * mann) * (1 + 0.08 * z.rauschen())) {
      _stoss(p, z, t, 0.55, 0.007, Filter.band(950 + 170.0 * mann, q: 0.8));
    }
  }
  return _raum(p, raum: _aufDemSee(3821), hall: 0.24, nach: 1.0);
}

/// Noch zwei Meter, noch einer, noch eine Handbreit. Tock.
Bus _tock(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _platscht(p, z, 0.05, 0.22);
  _moden(p, z, 1.1, 0.55, const [(172, 1, 0.13), (318, 0.7, 0.09), (705, 0.3, 0.05)]);
  _stoss(p, z, 1.1, 0.4, 0.008, Filter.band(500, q: 0.8));
  // Achtundzwanzig Jahre altes Holz sagt etwas dazu.
  _knarzt(p, z, 1.5, 0.9, 20, 0.16, f: 330);
  _platscht(p, z, 2.3, 0.2);
  _platscht(p, z, 3.3, 0.12);
  return _raum(p, raum: _aufDemSee(3822), hall: 0.3, nach: 1.0);
}

/// Die Glocke der „Geduld“. Einmal.
Bus _glockeeinmal(KlangZufall z) {
  final p = Float64List(_n(6.4));
  _moden(p, z, 0.04, 0.34, const [(988, 1, 2.9), (1976, 0.55, 1.7), (2390, 0.45, 1.6), (3010, 0.35, 1.0), (4200, 0.22, 0.6), (494, 0.4, 2.4), (991.5, 0.6, 2.8)]);
  _stoss(p, z, 0.04, 0.6, 0.0016, Filter.band(3400, q: 0.7));
  return _raum(p, raum: _aufDemSee(3823), hall: 0.45, nach: 1.8);
}

/// Einer klopft das erste Ei auf, dann noch einer, dann der ganze Tisch.
Bus _eiklopft(KlangZufall z) {
  final p = Float64List(_n(4.0));
  void klopft(double ab, int mal, double a, double f) {
    for (var k = 0; k < mal; k++) {
      final t = ab + 0.17 * k;
      _stoss(p, z, t, 0.35 * a, 0.0016, Filter.band(2500 * f, q: 0.8));
      _moden(p, z, t, 0.2 * a, [(1750 * f, 1, 0.022), (3300 * f, 0.5, 0.014), (880 * f, 0.4, 0.03)]);
    }
    // Die Schale gibt nach.
    for (var k = 0; k < 6; k++) {
      _stoss(p, z, ab + 0.17 * mal + 0.03 * k * (1 + z.naechste()), 0.14 * a, 0.0012, Filter.band(3600, q: 0.7));
    }
  }

  klopft(0.08, 3, 1.0, 1.0);
  klopft(1.05, 4, 0.7, 1.12);
  for (var k = 0; k < 7; k++) {
    klopft(1.75 + 0.2 * k + 0.1 * z.naechste(), 2 + (2 * z.naechste()).floor(), 0.4 + 0.2 * z.naechste(), 0.88 + 0.3 * z.naechste());
  }
  return _raum(p, raum: _stube(3824), hall: 0.2, nach: 0.6);
}

/// Klebeband, von der Rolle und mit den Zähnen ab.
Bus _klebeband(KlangZufall z) {
  final p = Float64List(_n(2.0)), f1 = Filter.band(2100, q: 0.7), f2 = Filter.band(900, q: 1.2);
  for (var i = 0; i < _n(0.95); i++) {
    final s = i / musikRate, ruck = 0.55 + 0.45 * math.sin(zweiPi * (64 + 26 * s) * s), w = z.rauschen();
    p[_n(0.05) + i] += (0.42 * f1.schritt(w) + 0.3 * f2.schritt(w)) * ruck * weich(s / 0.06) * weich((0.95 - s) / 0.05);
  }
  _stoss(p, z, 1.18, 0.9, 0.004, Filter.band(2600, q: 0.6));
  _stoss(p, z, 1.2, 0.5, 0.012, Filter.band(1300, q: 0.7));
  // Einmal glatt gestrichen.
  _wusch(p, z, 1.45, 0.4, 0.16, Filter.band(1500, q: 0.7), ein: 0.5);
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Eine Handtasche mit einem Bügel, der keine Widerrede duldet.
Bus _tascheschnappt(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.05, 1.1, 0.002, Filter.band(2300, q: 0.7));
  _moden(p, z, 0.05, 0.4, const [(1240, 1, 0.05), (2780, 0.8, 0.05), (4600, 0.4, 0.03)]);
  _wusch(p, z, 0.14, 0.35, 0.18, Filter.band(700, q: 0.6), ein: 0.4);
  // Klarsichthülle.
  for (var t = 0.6; t < 1.35; t += 0.02 + 0.05 * z.naechste()) {
    _stoss(p, z, t, 0.1 + 0.12 * z.naechste(), 0.002, Filter.band(3300 + 1400 * z.naechste(), q: 0.8));
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Drüben, über dem Wasser, lacht jemand. So hat sie noch keiner lachen gehört.
Bus _lachtfern(KlangZufall z) {
  final b = Bus(_n(4.2), ring: false);
  b.mische(gelaechter(z, 228, 2), _n(0.1), g: 0.42, lage: 0.4);
  b.mische(gelaechter(z, 240, 1), _n(1.75), g: 0.3, lage: 0.4);
  b.mische(gelaechter(z, 112, 1), _n(2.1), g: 0.14, lage: 0.5);
  b.filtere([() => Filter.tief(1900), () => Filter.hoch(200)]);
  b.addiere(_aufDemSee(3825).hall(b), 1.1);
  return b..blende(ein: 0.005, aus: 1.2);
}

/// Frau Winter summt drei Töne. Dann wartet sie auf die zweite Stimme.
Bus _dreitoene(KlangZufall z) => _singt(z, const [(59, 0.9, 'm'), (64, 0.5, 'm'), (62, 1.7, 'm')], 0.62, tuer: 1900);

/// Der Musterkoffer: hundertzwanzig Anhänger und kein einziger Schlüssel.
Bus _musterkoffer(KlangZufall z) {
  final p = Float64List(_n(4.4));
  void rasselt(double ab, double lang, double a) {
    for (var t = ab; t < ab + lang; t += 0.008 + 0.03 * z.naechste()) {
      final u = (t - ab) / lang, f = 2300 + 3600 * z.naechste();
      _moden(p, z, t, 0.05 * a * (1 - 0.8 * u) * (0.4 + z.naechste()), [(f, 1, 0.05 + 0.05 * z.naechste()), (1.6 * f, 0.4, 0.03)]);
    }
  }

  for (final (t, auf) in const [(0.1, true), (1.5, false), (2.9, true)]) {
    for (final d in const [0.0, 0.09]) {
      _stoss(p, z, t + d, 0.7, 0.0022, Filter.band(1900, q: 0.7));
      _moden(p, z, t + d, 0.24, const [(860, 1, 0.05), (2400, 0.6, 0.04)]);
    }
    if (auf) {
      _wusch(p, z, t + 0.14, 0.3, 0.16, Filter.band(520, q: 0.7), ein: 0.5);
      rasselt(t + 0.28, 1.0, 1);
    } else {
      _stoss(p, z, t - 0.1, 0.8, 0.02, Filter.band(260, q: 0.8));
      rasselt(t - 0.08, 0.4, 0.8);
    }
  }
  return _raum(p, raum: _stube(3826), hall: 0.18, nach: 0.5);
}

/// Ein Maßband schnurrt von [ab] an [lang] Sekunden in seine Rolle zurück.
void _schnurrt(Float64List p, KlangZufall z, double ab, double lang, double a) {
  final f1 = Filter.band(2600, q: 1.2), f2 = Filter.band(5200, q: 0.9);
  var ph = 0.0;
  for (var i = 0; i < _n(lang) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, u = s / lang, hz = 70 + 190 * u;
    ph += hz / musikRate;
    final zahn = math.exp(-(ph % 1) * 6), w = z.rauschen();
    p[_n(ab) + i] += a * (0.5 * f1.schritt(w * zahn) + 0.35 * f2.schritt(w * (0.3 + zahn))) * weich(s / 0.03) * (0.5 + 0.5 * u);
  }
  _stoss(p, z, ab + lang, 1.1 * a, 0.002, Filter.band(2100, q: 0.7));
  _moden(p, z, ab + lang, 0.35 * a, const [(1050, 1, 0.05), (2700, 0.7, 0.04)]);
}

/// Es war schnell eingesteckt. Es schnellt noch einmal heraus.
Bus _massband(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _schnurrt(p, z, 0.04, 0.5, 0.8);
  _wusch(p, z, 1.0, 0.18, 0.3, Filter.band(3000, q: 0.8), ein: 0.2);
  _stoss(p, z, 1.18, 0.7, 0.003, Filter.band(1700, q: 0.8));
  _schnurrt(p, z, 1.5, 0.32, 0.8);
  return _raum(p, raum: _stube(3827), hall: 0.18, nach: 0.4);
}

/// Vier Meter zwanzig, der Reihe nach.
Bus _massbandlang(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _schnurrt(p, z, 0.04, 2.1, 0.75);
  return _raum(p, raum: _stube(3828), hall: 0.2, nach: 0.5);
}

/// Eine Uhr am Ohr. Sie geht wirklich.
Bus _uhrohr(KlangZufall z) {
  final p = Float64List(_n(4.2));
  _moden(p, z, 0.05, 0.14, const [(720, 1, 0.05), (1900, 0.5, 0.04)]);
  for (var k = 0; k < 14; k++) {
    final t = 0.5 + 0.25 * k, a = 0.35 + 0.65 * weich((t - 0.4) / 1.0);
    _stoss(p, z, t, 0.55 * a, 0.0012, Filter.band(k.isEven ? 3600 : 2900, q: 0.9));
    _moden(p, z, t, 0.22 * a, [(k.isEven ? 2350 : 1980, 1, 0.03), (5100, 0.4, 0.016), (640, 0.35, 0.03)]);
  }
  return _raum(p, raum: _stube(3829), hall: 0.08, nach: 0.3);
}

/// Zwei Tassen von ganz hinten im Bord. Sie waren einmal für eine Insel gedacht.
Bus _zweitassen(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final t in const [0.1, 0.22, 0.4]) {
    _moden(p, z, t, 0.08, [(2300 + 500 * z.naechste(), 1, 0.12), (4900, 0.4, 0.06)]);
  }
  _moden(p, z, 1.0, 0.24, const [(1960, 1, 0.3), (4350, 0.5, 0.16), (6200, 0.2, 0.08)]);
  _moden(p, z, 1.62, 0.24, const [(2170, 1, 0.3), (4700, 0.5, 0.16), (6700, 0.2, 0.08)]);
  // Aneinander, ganz leicht.
  _moden(p, z, 2.25, 0.2, const [(1965, 1, 0.34), (2168, 0.9, 0.34), (4400, 0.4, 0.18)]);
  return _raum(p, raum: _stube(3830), hall: 0.2, nach: 0.6);
}

/// Das Band aus dem Mai. Eine Küchenuhr tickt, eine Amsel singt drei Töne und
/// lässt eine Lücke, und zwei Leute pfeifen genau hinein. Einer ist ein bisschen
/// zu tief.
Bus _amselzweite(KlangZufall z) {
  final p = Float64List(_n(11.4)), rausch = Filter.band(4200, q: 0.4), brumm = Filter.tief(200);
  for (var i = 0; i < p.length; i++) {
    final w = z.rauschen();
    p[i] += (0.012 * rausch.schritt(w) + 0.02 * brumm.schritt(w)) * weich(i / musikRate / 0.05);
  }
  for (var k = 0; k < 11; k++) {
    _stoss(p, z, 0.3 + k, 0.12, 0.0015, Filter.band(2700, q: 0.8));
    _moden(p, z, 0.3 + k, 0.035, const [(1850, 1, 0.03), (3900, 0.4, 0.02)]);
  }
  void legt(List<(int, double)> weise, double ab, double schlag, double a, {double cent = 0}) {
    final q = _gepfiffen(z, weise, schlag), v = math.pow(2, cent / 1200);
    for (var i = 0; i * v < q.length - 2 && _n(ab) + i < p.length; i++) {
      final x = i * v, k = x.floor();
      p[_n(ab) + i] += a * (q[k] + (q[k + 1] - q[k]) * (x - k));
    }
  }

  // Die Amsel: ein Ton, ein Sprung, ein Bogen. Danach wird sie privat.
  void amsel(double ab, List<(int, double)> weise) {
    legt(weise, ab, 0.26, 0.62);
    final ende = ab + 0.26 * weise.fold(0.0, (s, t) => s + t.$2);
    for (var k = 0; k < 7; k++) {
      final f = 3600 + 2600 * z.naechste(), n = _n(0.05 + 0.03 * z.naechste()), i0 = _n(ende + 0.05 + 0.07 * k);
      var ph = 0.0;
      for (var i = 0; i < n && i0 + i < p.length; i++) {
        final u = i / n;
        ph += zweiPi * f * (1 + 0.25 * math.sin(math.pi * 2 * u)) / musikRate;
        p[i0 + i] += 0.07 * math.sin(ph) * math.sin(math.pi * u);
      }
    }
  }

  void zuzweit(double ab, List<(int, double)> weise) {
    legt(weise, ab, 0.3, 0.5);
    legt(weise, ab + 0.03, 0.3, 0.42, cent: 34);
  }

  amsel(0.7, const [(83, 1.3), (88, 0.7), (86, 2.0)]);
  zuzweit(2.45, const [(67, 1.4), (72, 0.7), (71, 2.4)]);
  amsel(4.15, const [(84, 1.0), (83, 0.6), (81, 2.2)]);
  zuzweit(5.85, const [(66, 1.4), (67, 0.7), (66, 2.4)]);
  amsel(7.5, const [(83, 1.1), (88, 0.6), (86, 1.1), (91, 1.4)]);
  zuzweit(8.65, const [(67, 1.2), (72, 0.7), (71, 1.2), (67, 2.8)]);
  // So klingt ein Küchenfenster auf einem Tonbandgerät von früher.
  final eng = Filter.hoch(260), hell = Filter.tief(6200);
  for (var i = 0; i < p.length; i++) {
    p[i] = hell.schritt(eng.schritt(p[i]));
  }
  return _raum(p, raum: _stube(3831), hall: 0.22, nach: 0.6);
}

/// Eine Sternschnuppe hört man nicht. Das hier ist das, was man stattdessen denkt.
Bus _sternfaellt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 12; k++) {
    final f = 5200 * math.pow(2, -k / 7).toDouble();
    _moden(p, z, 0.05 + 0.045 * k, 0.05 * (1 - 0.06 * k), [(f, 1, 0.5), (2.4 * f, 0.2, 0.2)]);
  }
  _wusch(p, z, 0.04, 0.9, 0.03, Filter.band(6000, q: 0.7), ein: 0.15);
  return _raum(p, raum: _aufDemSee(3832), hall: 0.7, nach: 1.8);
}

/// „Jetzt sitzen zwei! Meine Herren, leise. Nein, leiser.“ Man könnte es auch für den See halten.
Bus _herrensingen(KlangZufall z) {
  final b = _liederkranz(z, [..._sternlein, ..._sternleinZweite], 0.7, gesummt: false, tuer: 1150, breit: 0.35);
  b.addiere(_aufDemSee(3833).hall(b), 0.8);
  return b..blende(ein: 0.3, aus: 1.4);
}

/// Ein Regler, ganz langsam nach oben. Weit draußen auf dem Wasser wird es gelb.
Bus _laternefern(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _wusch(p, z, 0.05, 2.2, 0.09, Filter.band(1900, q: 0.8), ein: 0.4);
  for (var t = 0.1; t < 2.2; t += 0.13) {
    _stoss(p, z, t, 0.05, 0.0015, Filter.band(2600, q: 0.8));
  }
  _moden(p, z, 2.45, 0.24, const [(210, 1, 0.05), (720, 0.6, 0.04)]);
  _lampensummen(p, z, 0.6, 4.3, (s) => 0.03 * weich(s / 2.6) * weich((4.3 - s) / 1.2));
  _moden(p, z, 3.1, 0.035, const [(1568, 1, 0.9), (2349, 0.6, 0.7)]);
  return _raum(p, raum: _aufDemSee(3834), hall: 0.4, nach: 1.4);
}

/// Messing an Messing: Der Schlüssel hängt wieder an seinem Haken und schaukelt nach.
Bus _hakenschluessel(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _moden(p, z, 0.06, 0.3, const [(2050, 1, 0.16), (3480, 0.8, 0.12), (5900, 0.4, 0.07)]);
  _stoss(p, z, 0.06, 0.4, 0.0015, Filter.band(3000, q: 0.8));
  for (var k = 0; k < 9; k++) {
    final a = math.pow(0.72, k).toDouble();
    _moden(p, z, 0.42 + 0.29 * k, 0.15 * a, [(k.isEven ? 2060 : 2900, 1, 0.08), (4300, 0.5, 0.05)]);
    _moden(p, z, 0.42 + 0.29 * k, 0.06 * a, const [(430, 1, 0.04)]);
  }
  return _raum(p, raum: _stube(3835), hall: 0.22, nach: 0.5);
}

/// Der Deckel vom Eierkocher: hoch, Dampf, einundzwanzig Eier, wieder zu.
Bus _eierdeckel(KlangZufall z) {
  final p = Float64List(_n(4.0));
  _moden(p, z, 0.05, 0.24, const [(640, 1, 0.16), (1680, 0.7, 0.12), (2950, 0.4, 0.08)]);
  _wusch(p, z, 0.1, 2.6, 0.35, Filter.band(2600, q: 0.4), ein: 0.12);
  for (var t = 0.2; t < 2.7; t += 0.05 + 0.09 * z.naechste()) {
    _blase(p, z, t, 0.12, 300 + 400 * z.naechste(), lang: 0.05);
    if (z.naechste() < 0.6) _moden(p, z, t, 0.09, [(1700 + 800 * z.naechste(), 1, 0.018), (3900, 0.4, 0.01)]);
  }
  _moden(p, z, 2.8, 0.36, const [(610, 1, 0.2), (1610, 0.7, 0.14), (2850, 0.4, 0.1)]);
  _stoss(p, z, 2.8, 0.4, 0.004, Filter.band(1500, q: 0.7));
  _moden(p, z, 2.98, 0.14, const [(615, 1, 0.12), (1630, 0.6, 0.08)]);
  return _raum(p, raum: _stube(3836), hall: 0.18, nach: 0.5);
}

/// Drei Tische werden einer.
Bus _tischeruecken(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (t, lang) in const [(0.05, 0.9), (1.6, 1.1)]) {
    _knarzt(p, z, t, lang, 58, 0.5, f: 300);
    _wusch(p, z, t, lang, 0.22, Filter.band(420, q: 0.7), ein: 0.3);
    _stoss(p, z, t + lang + 0.03, 1.0, 0.018, Filter.band(300, q: 0.8));
    _moden(p, z, t + lang + 0.03, 0.4, const [(126, 1, 0.11), (270, 0.7, 0.08), (640, 0.3, 0.05)]);
    for (var k = 0; k < 5; k++) {
      _moden(p, z, t + lang + 0.05 + 0.05 * k, 0.06, [(2100 + 1200 * z.naechste(), 1, 0.09)]);
    }
  }
  // Ein Tischtuch, einmal ausgeschlagen.
  _wusch(p, z, 3.4, 0.35, 0.5, Filter.band(520, q: 0.6), ein: 0.25);
  _wusch(p, z, 3.75, 0.6, 0.14, Filter.band(1500, q: 0.6), ein: 0.3);
  return _raum(p, raum: _stube(3837), hall: 0.22, nach: 0.6);
}

/// Einmal gepiept, ganz kurz. Sie hat geübt.
Bus _amselpiep(KlangZufall z) {
  final p = Float64List(_n(1.1)), q = _gepfiffen(z, const [(83, 0.8), (88, 0.7)], 0.17);
  for (var i = 0; i < q.length && _n(0.1) + i < p.length; i++) {
    p[_n(0.1) + i] += 0.6 * q[i];
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.05, dumpf: 0.7, samen: 3838), hall: 0.35, nach: 0.7);
}

/// Eine Ente ruft dem Postboten etwas hinterher.
Bus _entequakt(KlangZufall z) {
  final p = Float64List(_n(2.4));
  var t = 0.05;
  for (var k = 0; k < 6; k++) {
    final lang = k == 0 ? 0.28 : 0.17, f = 265 * (1 - 0.02 * k), f1 = Filter.band(1080, q: 2.4), f2 = Filter.band(2250, q: 2.2), f3 = Filter.band(3300, q: 2.5), s = Schwinger();
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = s.saege(f * (1.08 - 0.2 * u)) * (0.75 + 0.25 * math.sin(zweiPi * 62 * i / musikRate)) + 0.12 * z.rauschen();
      p[_n(t) + i] += 0.6 * (f1.schritt(x) + 0.75 * f2.schritt(x) + 0.3 * f3.schritt(x)) * math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.7) * (1 - 0.1 * k);
    }
    t += lang + 0.06 + 0.02 * k;
  }
  return _raum(p, raum: _aufDemSee(3839), hall: 0.3, nach: 1.0);
}

/// Zwei Hälften einer Bratpfanne lernen sich wieder kennen.
Bus _pfannehaelften(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.05, 0.5), (0.55, 0.65), (1.1, 1.0)]) {
    _stoss(p, z, t, 0.7 * a, 0.0025, Filter.band(1600, q: 0.6));
    _moden(p, z, t, 0.3 * a, const [(385, 1, 0.3), (940, 0.8, 0.26), (1720, 0.6, 0.2), (2930, 0.3, 0.12)]);
  }
  _knarzt(p, z, 1.2, 0.4, 70, 0.12, f: 1500);
  return _raum(p, raum: _draussen(), hall: 0.15, nach: 0.5);
}

/// Eine Zeitung, aufgeschlagen für zwei, die mitlesen.
Bus _zeitungauf(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _wusch(p, z, 0.04, 0.4, 0.4, Filter.band(1500, q: 0.5), ein: 0.4);
  for (var t = 0.1; t < 1.7; t += 0.012 + 0.05 * z.naechste()) {
    final nah = math.exp(-math.pow((t - 0.45) / 0.3, 2)) + 0.6 * math.exp(-math.pow((t - 1.25) / 0.22, 2));
    _stoss(p, z, t, 0.35 * nah * z.naechste(), 0.003 + 0.004 * z.naechste(), Filter.band(1900 + 2600 * z.naechste(), q: 0.7));
  }
  _stoss(p, z, 1.3, 0.6, 0.012, Filter.band(900, q: 0.6));
  return _raum(p, raum: _stube(3840), hall: 0.15, nach: 0.4);
}

/// Ein Strich mit dem Lineal, durch ein einziges Wort.
Bus _linealstrich(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _moden(p, z, 0.05, 0.12, const [(1200, 1, 0.03), (3100, 0.5, 0.02)]);
  _wusch(p, z, 0.4, 1.0, 0.36, Filter.band(2300, q: 0.9), ein: 0.12);
  _wusch(p, z, 0.4, 1.0, 0.16, Filter.band(700, q: 0.9), ein: 0.12);
  _stoss(p, z, 1.45, 0.25, 0.003, Filter.band(1700, q: 0.8));
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Eine nasse Decke wird ausgeschlagen und auf die Leine gelegt.
Bus _deckeaus(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _wusch(p, z, 0.04, 0.3, 0.8, Filter.band(420, q: 0.6), ein: 0.5);
  _stoss(p, z, 0.34, 0.9, 0.02, Filter.band(700, q: 0.5));
  _wusch(p, z, 0.75, 0.3, 0.6, Filter.band(400, q: 0.6), ein: 0.5);
  _stoss(p, z, 1.05, 0.7, 0.02, Filter.band(650, q: 0.5));
  _wusch(p, z, 1.4, 0.5, 0.2, Filter.band(900, q: 0.6), ein: 0.3);
  for (final t in const [2.0, 2.3]) {
    _moden(p, z, t, 0.16, const [(1350, 1, 0.03), (2700, 0.5, 0.02)]);
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Der Magnet findet etwas: erst zieht er, dann klackt es unter Wasser.
Bus _magnetklack(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _wusch(p, z, 0.02, 0.3, 0.14, Filter.band(500, q: 1.2), ein: 0.7);
  _stoss(p, z, 0.32, 0.8, 0.004, Filter.band(620, q: 1.0));
  _moden(p, z, 0.32, 0.4, const [(470, 1, 0.12), (1130, 0.6, 0.09), (1900, 0.3, 0.05)]);
  for (var k = 0; k < 5; k++) {
    _blase(p, z, 0.45 + 0.14 * k + 0.05 * z.naechste(), 0.18 * math.pow(0.8, k).toDouble(), 480 + 260 * z.naechste(), lang: 0.07);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.85, samen: 3841), hall: 0.3, nach: 0.5);
}

/// Beim Hochziehen bricht es durch die Oberfläche und tropft.
Bus _ausdemwasser(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _wusch(p, z, 0.03, 0.5, 0.5, Filter.band(900, q: 0.5), ein: 0.25);
  _platscht(p, z, 0.1, 0.6);
  for (var t = 0.45; t < 2.4; t += 0.07 + 0.16 * z.naechste()) {
    _blase(p, z, t, 0.17 * math.exp(-t / 1.1), 900 + 1100 * z.naechste());
  }
  _moden(p, z, 1.3, 0.12, const [(1500, 1, 0.1), (3300, 0.5, 0.06)]);
  return _raum(p, raum: _aufDemSee(3842), hall: 0.2, nach: 0.7);
}
