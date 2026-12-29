part of 'atmosphaeren.dart';

// Die Kormoran, ein Dampfer mit Kapitänstisch: am Tag an Deck, am Abend im Speisesaal, bei gutem Wetter,
// bei Sturm und im Nebel. Unter allem geht die Maschine, eine Umdrehung in der Sekunde.

/// Die Dampfmaschine, drei Decks tiefer: Man hört sie weniger, als dass man sie in den Sohlen hat.
Bus _dampfmaschine(int n, KlangZufall z, {double touren = 1.0, double laut = 1}) {
  final p = Float64List(n), takte = (n / musikRate * touren).round(), ventil = Filter.band(640, q: 0.8), rohr = Filter.tief(190);
  for (var k = 0; k < takte * 2; k++) {
    final i0 = k * n ~/ (takte * 2), a = laut * (k.isEven ? 1.0 : 0.62) * (0.92 + 0.16 * z.naechste());
    for (var i = 0; i < _n(0.42); i++) {
      final s = i / musikRate, j = (i0 + i) % n;
      p[j] += a * (0.55 * math.sin(zweiPi * (47 + 9 * math.exp(-s * 22)) * s) * weich(s / 0.012) * math.exp(-s * 9) + 0.10 * ventil.schritt(z.rauschen()) * weich(s / 0.05) * math.exp(-s * 13));
    }
  }
  // Ein tiefer Ton, der nie aufhört: Achsen, Pumpen, ein Lichtdynamo.
  for (var i = 0; i < n; i++) {
    final s = i / n;
    p[i] = rohr.schritt(p[i]) + laut * (0.05 * math.sin(zweiPi * (58 * n / musikRate).round() * s) + 0.022 * math.sin(zweiPi * (116.5 * n / musikRate).round() * s));
  }
  return Bus(n)..mische(Probe.mono(p), 0);
}

/// Porzellan stößt an Porzellan, oder ein Messer an einen Tellerrand.
void _geschirr(Bus b, KlangZufall z, double t, double g, double lage, {bool messer = false}) {
  final f = messer ? 3300 + 1300 * z.naechste() : 1500 + 900 * z.naechste();
  b.mische(_schlag(0.4, [(f, 0.6, messer ? 0.09 : 0.14), (f * 1.62, 0.4, 0.08), (f * 2.71, 0.2, 0.05), if (!messer) (f * 0.5, 0.3, 0.05)]), _n(t), g: g, lage: lage);
}

/// An Deck: Der Bug schiebt Wasser vor sich her, eine Fahne erzählt vom Wind, und weit hinten spielt jemand Decktennis.
Bus atmoDampfer() {
  const dauer = 56.0;
  final n = _n(dauer), z = KlangZufall(8801), wind = RingKurve(z, n, 9), bug = RingKurve(z, n, 14);
  final b = _bett(n, z, [() => Filter.band(760, q: 0.4), () => Filter.hoch(140)], gleich: 0.2, huelle: (i) => 0.10 * (0.5 + 0.8 * math.pow(bug.bei(i), 1.3)));
  b.addiere(_bett(n, z, [() => Filter.band(2600, q: 0.5)], gleich: 0.1, huelle: (i) => 0.034 * math.pow(bug.bei(i), 1.8)));
  b.addiere(_bett(n, z, [() => Filter.band(420, q: 0.6)], gleich: 0.3, huelle: (i) => 0.06 * math.pow(wind.bei(i), 1.6)));
  b.addiere(_dampfmaschine(n, z), 0.06);
  final nah = Bus(n), weit = Bus(n);
  // Jede Welle bricht für sich.
  for (final t in _zeiten(z, 0.6, dauer - 2.5, 3.6, streuung: 0.35)) {
    final g = 0.07 + 0.05 * z.naechste(), lage = 0.7 * z.rauschen();
    nah.mische(_wisch(z, 2.0, Filter.band(880 + 400 * z.naechste(), q: 0.5), ein: 0.5, tau: 0.45), _n(t), g: g, lage: lage);
    for (var k = 0; k < 4; k++) {
      nah.mische(_pfuetze(z), _n(t + 0.6 + 0.9 * z.naechste()), g: 0.4 * g, lage: lage);
    }
  }
  // Die Fahne am Heck.
  for (final t in _zeiten(z, 0.2, dauer - 0.4, 0.42, streuung: 0.6)) {
    final a = wind.bei(_n(t));
    if (a > 0.45) nah.mische(_wisch(z, 0.12, Filter.band(500 + 500 * z.naechste(), q: 0.9), ein: 0.012, tau: 0.03), _n(t), g: 0.06 * (a - 0.35), lage: 0.75);
  }
  for (final (ab, f) in const [(7.4, 260.0), (21.0, 215.0), (33.6, 290.0), (47.2, 235.0)]) {
    nah.mische(_knarren(z, 0.9, f), _n(ab), g: 0.05, lage: -0.6);
  }
  // Decktennis: Ein Ring aus Tau fällt auf Planken, und jemand behauptet, das habe gezählt.
  for (final ab in const [11.5, 14.1, 16.9, 39.4, 41.8]) {
    weit.mische(_schlag(0.4, const [(148, 0.9, 0.09), (263, 0.5, 0.07), (510, 0.25, 0.04)]), _n(ab), g: 0.05, lage: -0.45);
  }
  weit.mische(murmeln(z, 1.6, 212), _n(17.6), g: 0.03, lage: -0.4);
  _lachen(weit, z, 19.4, 236, 0.03, -0.45, zahl: 4);
  _lachen(weit, z, 42.6, 178, 0.03, -0.5, zahl: 3);
  _moewe(weit, 4.2, 0.034, 0.5, lacher: 3);
  _moewe(weit, 27.8, 0.026, -0.3);
  _moewe(weit, 29.1, 0.02, 0.1, hoch: 1080);
  _moewe(weit, 50.3, 0.03, 0.7, lacher: 5);
  b.addiere(nah, 0.95);
  b.addiere(weit, 0.9);
  b.addiere(Raum.neu(0.8, vor: 0.03, dumpf: 0.75, samen: 8802).hall(weit..addiere(nah, 0.2)), 0.3);
  return _fertig(b, -31);
}

/// Der Speisesaal am Abend. Bei [sturm] holt das Schiff über, und das Geschirr geht mit. Im [nebel] reden alle leiser,
/// und oben auf der Brücke fragt das Horn, ob jemand da ist.
Bus atmoDampfersaal({bool sturm = false, bool nebel = false}) {
  const dauer = 60.0;
  final n = _n(dauer), z = KlangZufall(sturm ? 8831 : (nebel ? 8841 : 8811)), leben = RingKurve(z, n, 10), wind = RingKurve(z, n, sturm ? 11 : 6);
  final b = _bett(n, z, [() => Filter.tief(300), () => Filter.hoch(48)], gleich: 0.5, huelle: (i) => 0.16);
  b.addiere(_dampfmaschine(n, z, touren: nebel ? 0.5 : 1), nebel ? 0.09 : 0.14);
  final innen = Bus(n), aussen = Bus(n);
  // Gespräche an den anderen Tischen.
  for (var k = 0; k < (sturm ? 18 : (nebel ? 16 : 30)); k++) {
    final lang = 2.2 + 3.6 * z.naechste(), ab = (dauer - 0.6 - lang) * z.naechste();
    innen.mische(murmeln(z, lang, z.naechste() < 0.55 ? 100 + 40 * z.naechste() : 182 + 74 * z.naechste()), _n(ab), g: (nebel ? 0.6 : 1) * (0.045 + 0.045 * z.naechste()) * (0.6 + 0.6 * leben.bei(_n(ab))), lage: 0.9 * z.rauschen());
  }
  if (!nebel) {
    _lachen(innen, z, 13.2, 190, 0.045, -0.6);
    _lachen(innen, z, sturm ? 50.0 : 37.5, 262, 0.04, 0.55);
  }
  // Suppe, Fisch, Nachtisch.
  for (final t in _zeiten(z, 0.4, dauer - 1, sturm ? 1.7 : (nebel ? 2.0 : 1.15), streuung: 0.8)) {
    final lage = 0.85 * z.rauschen();
    for (var k = 0; k < 1 + (3 * z.naechste()).floor(); k++) {
      _geschirr(innen, z, t + 0.24 * k + 0.05 * z.naechste(), 0.022 + 0.026 * z.naechste(), lage, messer: z.naechste() < 0.65);
    }
  }
  // Das Schiff rollt: Holz knarrt, zwei Gläser berühren sich.
  final schlag = sturm ? 6.0 : 10.0;
  for (var k = 0; k < (dauer / schlag).floor(); k++) {
    final t = k * schlag + 1.6 + 0.6 * z.naechste(), seite = k.isEven ? 1.0 : -1.0;
    innen.mische(_knarren(z, sturm ? 1.8 : 1.2, (sturm ? 128 : 165) + 50 * z.naechste()), _n(t), g: sturm ? 0.13 : 0.055, lage: 0.5 * seite);
    for (var j = 0; j < (sturm ? 9 : 2); j++) {
      _geschirr(innen, z, t + 0.5 + (sturm ? 0.11 : 0.16) * j + 0.06 * z.naechste(), (sturm ? 0.05 : 0.018) * (1 - 0.07 * j), (0.2 + 0.07 * j) * seite);
    }
    if (!sturm) continue;
    // Eine See trifft den Rumpf, und draußen läuft das Wasser wieder ab.
    aussen.mische(_schlag(1.4, const [(41, 1, 0.5), (66, 0.7, 0.34), (108, 0.35, 0.2)]), _n(t - 0.5), g: 0.32, lage: -0.4 * seite);
    aussen.mische(_wisch(z, 3.4, Filter.band(620 + 260 * z.naechste(), q: 0.4), ein: 0.35, tau: 0.9), _n(t - 0.35), g: 0.24, lage: -0.5 * seite);
  }
  if (sturm) {
    final heult = Bus(n), f = Filter.band(430, q: 7), g = Filter.band(655, q: 8);
    for (var i = 0; i < n; i++) {
      final a = wind.bei(i), x = z.rauschen();
      if (i % 64 == 0) {
        f.stimme(Filter.band(300 + 260 * a, q: 7));
        g.stimme(Filter.band(470 + 380 * a, q: 8));
      }
      final y = (f.schritt(x) + 0.6 * g.schritt(x)) * math.pow(a, 1.5);
      heult.l[i] = 0.9 * y;
      heult.r[i] = 0.7 * y;
    }
    aussen.addiere(heult, 0.11);
    // Etwas Rundes rollt durch den ganzen Saal. Niemand hebt es auf.
    final rollt = Float64List(_n(3.2)), holz = Filter.band(520, q: 1.4);
    for (var i = 0; i < rollt.length; i++) {
      final s = i / musikRate, u = s / 3.2;
      rollt[i] = holz.schritt(z.rauschen()) * (0.6 + 0.4 * math.sin(zweiPi * (3 + 6 * u) * s)) * math.sin(math.pi * math.pow(u, 0.7));
    }
    innen.mische(Probe.mono(rollt), _n(27.0), g: 0.16, lage: 0.3);
    innen.mische(_schlag(0.4, const [(230, 0.9, 0.08), (610, 0.4, 0.05)]), _n(30.1), g: 0.13, lage: -0.5);
  }
  if (nebel) {
    for (final ab in const [6.0, 26.0, 46.0]) {
      final p = Float64List(_n(4.6)), s1 = Schwinger(z.naechste()), s2 = Schwinger(z.naechste()), dumpf = Filter.tief(420), brust = Filter.band(228, q: 1.4);
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, fuss = 87.3 * (0.95 + 0.05 * weich(s / 0.5)) * (1 - 0.06 * weich((s - 3.2) / 0.5)), x = s1.saege(fuss) + 0.7 * s2.saege(fuss * 1.004);
        p[i] = (dumpf.schritt(x) + 0.6 * brust.schritt(x)) * weich(s / 0.25) * weich((3.7 - s) / 0.6);
      }
      aussen.mische(Probe.mono(p), _n(ab), g: 0.045, lage: 0.1);
    }
  }
  aussen.filtere([() => Filter.tief(sturm ? 1300 : 900)]);
  b.addiere(innen, 0.9);
  b.addiere(aussen, 0.9);
  b.addiere(Raum.neu(1.1, vor: 0.014, dumpf: 0.55, samen: 8812).hall(innen..addiere(aussen, 0.4)), 0.45);
  return _fertig(b, sturm ? -28.5 : (nebel ? -32 : -30.5));
}
