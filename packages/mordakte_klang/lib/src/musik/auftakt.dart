part of 'geraeusche.dart';

// Der gespielte Anfang der großen Geschichte: nasses Pflaster, Gaslaternen, eine alte Klingel und jemand, der
// hinter dem Milchglas näher kommt.

final Map<String, (Bus Function(int v), double)> _auftakt = {
  'schritt_nass': (_schrittNass, -23),
  'laterne_an': (_laterneAn, -23.5),
  'klingel_alt': (_klingelAlt, -18.5),
  'schritte_innen': (_schritteInnen, -22),
};

/// Ein Schritt auf nassem Pflaster: derselbe Absatz wie auf Stein, darüber der Wasserfilm, der beim Abheben zieht.
Bus _schrittNass(int v) {
  final stein = _stein(1 + (v - 1) % 5), nass = _bodenNass(1 + (v * 3) % 4);
  final b = Bus(math.max(stein.n, nass.n), ring: false)
    ..mische(Probe(stein.l, stein.r), 0, g: 0.72)
    ..mische(Probe(nass.l, nass.r), 0, g: 0.55);
  return _fertig(b, 0.75, aus: 0.03);
}

/// Eine Gaslaterne geht an: Der Hahn klackt, das Gas zischt, dann fängt es mit einem weichen Wupp Feuer und singt leise.
Bus _laterneAn(int v) {
  final z = KlangZufall(9900 + v), p = Float64List(_n(1.7));
  // Der Hahn oben im Kopf der Laterne.
  _stoss(p, z, 0.004, 0.42, 0.0012, [Filter.band(3100, q: 0.9)]);
  _koerper(p, z, 0.004, 0.2, const [(1460, 0.8, 0.07), (2380, 1, 0.055), (3890, 0.5, 0.035)], streu: 0.04);
  final wupp = 0.2 + 0.07 * z.naechste();
  // Gas strömt aus, bis es brennt.
  final hoch = Filter.hoch(3400), band = Filter.band(5600, q: 0.6);
  for (var i = _n(0.03); i < p.length; i++) {
    final t = i / musikRate, vor = t < wupp ? weich((t - 0.03) / 0.09) : math.exp(-(t - wupp) / 0.05);
    final nach = t < wupp ? 0.0 : 0.16 * weich((t - wupp) / 0.12) * math.exp(-(t - wupp) / 0.55) * (1 + 0.3 * math.sin(zweiPi * 23 * t));
    p[i] += (0.34 * vor + nach) * band.schritt(hoch.schritt(z.rauschen()));
  }
  _stoss(p, z, wupp, 1.5, 0.045, [Filter.tief(340), Filter.hoch(60)], an: 0.014);
  _stoss(p, z, wupp, 0.5, 0.03, [Filter.band(900, q: 0.5)], an: 0.01);
  // Der Glühstrumpf klirrt ein wenig, dann steht das Licht.
  final f = 2650 + 420 * z.naechste();
  _koerper(p, z, wupp + 0.03, 0.07, [(f, 1, 0.5), (f * 1.51, 0.6, 0.36), (f * 2.27, 0.35, 0.2)], streu: 0.02);
  return _raum(p, raum: () => Raum.neu(0.9, vor: 0.02, dumpf: 0.55, samen: 921), hall: 0.16, nach: 0.5, ziel: 0.75);
}

/// Der Knopf klickt nah am Ohr, drinnen im Flur rasselt eine Klingel, die schon vor dem Krieg da hing. Beim zweiten Mal
/// drückt man länger.
Bus _klingelAlt(int v) {
  final z = KlangZufall(9910 + v), drinnen = Float64List(_n(2.0)), knopf = Float64List(_n(1.4));
  final dauer = v.isOdd ? 0.62 : 0.94;
  _stoss(knopf, z, 0.004, 0.5, 0.0016, [Filter.band(2300, q: 0.7)]);
  _koerper(knopf, z, 0.004, 0.3, const [(1310, 1, 0.03), (2140, 0.7, 0.022), (460, 0.8, 0.03)]);
  _stoss(knopf, z, 0.06 + dauer, 0.24, 0.0014, [Filter.band(2800, q: 0.8)]);
  _koerper(knopf, z, 0.06 + dauer, 0.14, const [(1390, 1, 0.026), (2310, 0.6, 0.02)]);
  // Der Klöppel ist verbogen und trifft mal voller, mal gar nicht.
  for (var t = 0.045; t < 0.045 + dauer; t += 0.043 + 0.007 * z.naechste()) {
    if (z.naechste() < 0.07) continue;
    final a = 0.2 * (0.55 + 0.45 * z.naechste());
    _stoss(drinnen, z, t, a, 0.0016, [Filter.band(2600, q: 0.7)]);
    _koerper(drinnen, z, t, a, const [(1167, 1, 0.75), (1173.5, 0.7, 0.7), (2410, 0.75, 0.5), (3870, 0.42, 0.3), (5520, 0.2, 0.18)], streu: 0.001);
    // Der Holzkasten unter der Schale brummt mit.
    _koerper(drinnen, z, t, 0.5 * a, const [(182, 1, 0.03), (344, 0.7, 0.024)], streu: 0.06);
  }
  // Dazwischen ist die Tür.
  Filter.tief(3300).lauf(drinnen);
  Filter.hochRegal(1800, -5).lauf(drinnen);
  final b = Bus(_n(2.6), ring: false)..mische(Probe.mono(drinnen), 0, lage: -0.12);
  final flur = Bus(b.n, ring: false)..addiere(Raum.neu(1.1, vor: 0.014, dumpf: 0.6, samen: 922).hall(b), 0.5);
  b.addiere(flur);
  b.mische(Probe.mono(knopf), 0, lage: 0.22);
  return _fertig(b, 0.8, aus: 0.5);
}

/// Hinter der Tür: Absätze auf Dielen, erst weit hinten im Flur, dann gleich hinter dem Glas. Eine Diele knarrt, ein
/// Schlüsselbund, und jemand bleibt stehen.
Bus _schritteInnen(int v) {
  final z = KlangZufall(9920 + v), b = Bus(_n(6.0), ring: false), weit = Bus(b.n, ring: false);
  const zeiten = [0.25, 0.83, 1.4, 1.97, 2.52, 3.08, 3.64, 4.2, 4.72];
  for (final (i, t) in zeiten.indexed) {
    final nah = i / (zeiten.length - 1), schritt = Float64List(_n(0.5));
    final f = 1 + 0.03 * z.rauschen();
    _stoss(schritt, z, 0.002, 0.8, 0.0013, [Filter.hoch(900), Filter.tief(1400 + 3000 * nah)]);
    _koerper(schritt, z, 0.002, 0.45, [(980 * f, 1, 0.024), (1720 * f, 0.7, 0.018)], streu: 0.04);
    // Der hohle Boden darunter trägt weiter als der Absatz.
    _koerper(schritt, z, 0.002, 0.9, const [(84, 1, 0.09), (131, 0.8, 0.07), (223, 0.5, 0.05)], streu: 0.06);
    _stoss(schritt, z, 0.085, 0.3, 0.003, [Filter.band(1500, q: 0.7)]);
    _koerper(schritt, z, 0.085, 0.4, const [(96, 1, 0.07), (160, 0.7, 0.05)], streu: 0.08);
    Filter.tief(900 + 2300 * nah * nah).lauf(schritt);
    final laut = 0.2 + 0.8 * nah * nah, lage = -0.35 + 0.35 * nah + (i.isEven ? 0.05 : -0.05);
    b.mische(_leiser(schritt, laut), _n(t + 0.012 * z.rauschen()), lage: lage);
    weit.mische(_leiser(schritt, 0.34 * (1 - 0.55 * nah)), _n(t), lage: lage);
  }
  final rest = Float64List(_n(1.2));
  // Die Diele vor der Tür.
  _angel(rest, z, 0.0, 0.34, 0.24, 310, 236, const [(290, 1, 0.05), (610, 0.6, 0.035), (1120, 0.3, 0.02)]);
  // Der Schlüsselbund am Haken.
  for (var k = 0; k < 7; k++) {
    final ab = 0.46 + 0.32 * z.naechste();
    _koerper(rest, z, ab, 0.1 * (0.4 + 0.6 * z.naechste()), const [(3120, 1, 0.07), (4730, 0.8, 0.05), (6900, 0.4, 0.03)], streu: 0.12);
  }
  Filter.tief(3000).lauf(rest);
  b.mische(Probe.mono(rest), _n(4.72), lage: 0.06);
  b.addiere(Raum.neu(0.8, vor: 0.012, dumpf: 0.65, samen: 923).hall(weit), 0.8);
  return _fertig(b, 0.75, aus: 0.3);
}

Probe _leiser(Float64List p, double a) => Probe.mono(Float64List.fromList([for (final x in p) x * a]));
