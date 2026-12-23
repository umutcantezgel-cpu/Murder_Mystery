part of 'atmosphaeren.dart';

// Die freie Altstadt: was von überall kommt (Schritte, Fenster, Regen) und was
// an einem Fleck steht oder mit jemandem mitläuft (Ilja, Gustls Besen, Alberts
// Walzer, der Teich). Alles aus Formeln, wie der Rest.

/// Ein Spatz sagt etwas, meistens Nein.
Probe _spatz(KlangZufall z, double hoch) {
  final p = Float64List(_n(0.075)), f = hoch * (0.92 + 0.16 * z.naechste());
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    ph += f * (1 + 0.22 * math.sin(math.pi * u) - 0.16 * u) / musikRate;
    p[i] = math.sin(zweiPi * ph) * math.pow(math.sin(math.pi * u), 0.7);
  }
  return Probe.mono(p);
}

/// Ein Flügelschlag: Eine Taube hat es sich anders überlegt.
void _flattern(Bus b, KlangZufall z, double ab, double g, double lage) {
  for (var k = 0; k < 9; k++) {
    b.mische(_wisch(z, 0.09, Filter.band(720.0 + 60 * k, q: 0.8), ein: 0.018, tau: 0.02), _n(ab + 0.082 * k * (1 - 0.02 * k)), g: g * (1 - 0.08 * k), lage: lage + 0.05 * k);
  }
}

/// Eine Silbe ohne Buchstaben: Sägezahn durch zwei Formanten.
Probe _silbe(KlangZufall z, double f, double dauer, double f1, double f2, {double biege = 0, double rau = 0}) {
  final p = Float64List(_n(dauer)), s = Schwinger(z.naechste()), a = Filter.band(f1, q: 5), c = Filter.band(f2, q: 6), h = Filter.band(2900, q: 3);
  for (var i = 0; i < p.length; i++) {
    final u = i / musikRate, x = s.saege(f * (1 + biege * u / dauer + 0.008 * math.sin(zweiPi * 5.2 * u))) + rau * z.rauschen();
    p[i] = (a.schritt(x) + 0.6 * c.schritt(x) + 0.12 * h.schritt(x)) * weich(u / 0.03) * weich((dauer - u) / math.min(0.09, dauer / 2));
  }
  return Probe.mono(p);
}

/// Jemand lacht, weiter weg: Ha, und noch ein paar.
void _lachen(Bus b, KlangZufall z, double ab, double f, double g, double lage, {int zahl = 5}) {
  for (var k = 0; k < zahl; k++) {
    b.mische(_silbe(z, f * (1.15 - 0.05 * k), 0.11, 690, 1250 + 80 * z.naechste(), biege: -0.12, rau: 0.3), _n(ab + 0.165 * k), g: g * (1 - 0.13 * k), lage: lage);
  }
}

/// Ein Fahrrad klingelt: zwei Schalen, ein Zahnrad.
void _radglocke(Bus b, KlangZufall z, double ab, double g, double lage) {
  for (final v in const [0.0, 0.34]) {
    for (var k = 0; k < 7; k++) {
      b.mische(_schlag(0.7, const [(2210, 0.5, 0.35), (2262, 0.35, 0.33), (5480, 0.25, 0.14), (8100, 0.1, 0.07)]), _n(ab + v + 0.034 * k), g: g * (0.6 + 0.4 * z.naechste()), lage: lage);
    }
  }
}

/// Wie viel Straße man hört: Schritte auf [grund] (`stein`, `nass`, `schnee`),
/// die durch das Bild gehen.
void _gehen(Bus b, KlangZufall z, {required double ab, required int zahl, required double takt, required double von, required double bis, required double g, String grund = 'stein', double absatz = 1250}) {
  for (var k = 0; k < zahl; k++) {
    final x = zahl == 1 ? 0.5 : k / (zahl - 1), t = _n(ab + takt * k + 0.014 * z.naechste()), lage = von + (bis - von) * x, h = g * math.sin(math.pi * (0.1 + 0.8 * x)) * (0.85 + 0.3 * z.naechste());
    switch (grund) {
      case 'schnee':
        b.mische(_wisch(z, 0.26, Filter.band(k.isEven ? 1500 : 1700, q: 0.7), ein: 0.045, tau: 0.05), t, g: h, lage: lage);
      case 'nass':
        b.mische(_schlag(0.09, [(150 + 20 * z.naechste(), 0.6, 0.05), (absatz * 0.8, 0.2, 0.02)]), t, g: 0.8 * h, lage: lage);
        b.mische(_wisch(z, 0.16, Filter.band(2400 + 500 * z.naechste(), q: 0.7), ein: 0.012, tau: 0.03), t, g: 0.9 * h, lage: lage);
      default:
        b.mische(_schlag(0.1, [(165 + 25 * z.naechste(), 0.5, 0.05), (absatz, 0.35, 0.02), (absatz * 2.3, 0.16, 0.011)]), t, g: h, lage: lage);
        b.mische(_wisch(z, 0.08, Filter.band(2100, q: 0.6), ein: 0.004, tau: 0.012), t, g: 0.5 * h, lage: lage);
    }
  }
}

/// Die Altstadt rund um den Markt, je nach Tageszeit und Wetter. Am Tag gehört
/// sie den Schuhen, den Spatzen und einem Handwagen, am Abend den Fenstern.
/// Bei Regen klingt jeder Schirm anders, und im Schnee flüstert die ganze Stadt.
Bus atmoAltstadt({bool abend = false, bool regen = false, bool schnee = false}) {
  final n = _n(abend ? 54 : 50), dauer = n / musikRate, z = KlangZufall(regen ? 1521 : (schnee ? 1523 : (abend ? 1519 : 1517)));
  final leben = RingKurve(z, n, 9), wind = RingKurve(z, n, 6);
  final b = _bett(n, z, [() => Filter.tief(schnee ? 230 : 340), () => Filter.hoch(50)], gleich: 0.4, huelle: (i) => (abend ? 0.075 : 0.085) * (0.6 + 0.5 * leben.bei(i)));
  b.addiere(_bett(n, z, [() => Filter.band(640, q: 0.6), () => Filter.tief(1700)], gleich: 0.25, huelle: (i) => (abend ? 0.035 : 0.055) * (0.3 + wind.bei(i))));
  final nah = Bus(n), fern = Bus(n);
  final grund = schnee ? 'schnee' : (regen ? 'nass' : 'stein');
  final wege = abend
      ? const [(2.4, 13, 0.56, 0.7, -0.5, 0.11, 1750.0), (22.0, 9, 0.66, -0.8, -0.2, 0.08, 1080.0), (24.4, 9, 0.66, -0.74, -0.14, 0.07, 1640.0), (40.6, 12, 0.5, 0.1, 0.8, 0.09, 1300.0)]
      : const [
          (0.8, 17, 0.47, -0.8, 0.6, 0.13, 1650.0),
          (6.9, 12, 0.6, 0.7, 0.1, 0.10, 1050.0),
          (13.2, 20, 0.39, 0.9, -0.7, 0.12, 1880.0),
          (20.1, 14, 0.55, -0.2, -0.9, 0.10, 1210.0),
          (28.4, 22, 0.29, -0.9, 0.8, 0.10, 980.0),
          (33.0, 15, 0.52, 0.4, 0.9, 0.11, 1420.0),
          (40.3, 16, 0.5, -0.6, 0.4, 0.12, 1720.0),
        ];
  for (final (ab, zahl, takt, von, bis, g, absatz) in wege) {
    _gehen(nah, z, ab: ab, zahl: zahl, takt: schnee ? takt * 1.15 : takt, von: von, bis: bis, g: 0.95 * g, grund: grund, absatz: absatz);
  }
  // Gespräche, die einen nichts angehen.
  for (var k = 0; k < (abend ? 7 : (regen ? 6 : 15)); k++) {
    final lang = 1.8 + 3.2 * z.naechste(), ab = (dauer - 0.6 - lang) * z.naechste();
    fern.mische(_murmeln(z, lang, z.naechste() < 0.5 ? 108 + 34 * z.naechste() : 185 + 65 * z.naechste()), _n(ab), g: (0.045 + 0.05 * z.naechste()) * (0.6 + 0.6 * leben.bei(_n(ab))), lage: 0.9 * z.rauschen());
  }
  if (abend) {
    // In der Domgasse übt jemand Klavier, immer dieselbe Stelle, und immer mit demselben Fehler.
    void uebe(double ab, int bisTon, double g) {
      var t = ab;
      for (final (k, (midi, lang)) in const [(74, 0.5), (77, 0.5), (81, 1.0), (79, 0.5), (77, 0.5), (76, 1.0), (72, 0.5), (76, 0.5), (79, 1.0), (77, 0.5), (75, 0.9), (76, 0.5), (74, 1.6)].indexed) {
        if (k > bisTon) break;
        fern.mische(filzklavier(frequenz(midi - 12), 0.42 * lang, 0.4, z), _n(t), g: g, lage: -0.45);
        t += 0.42 * lang * (1 + 0.05 * z.naechste());
      }
    }

    uebe(8.0, 10, 0.20);
    uebe(16.2, 10, 0.20);
    uebe(33.4, 12, 0.22);
    // Ein Fensterladen, ein Schlüssel, ein Rollo.
    nah.mische(_knarren(z, 0.5, 380), _n(19.6), g: 0.06, lage: 0.6);
    nah.mische(_schlag(0.2, const [(140, 0.8, 0.07), (390, 0.4, 0.05)]), _n(20.3), g: 0.12, lage: 0.6);
    for (var k = 0; k < 5; k++) {
      nah.mische(_schlag(0.25, [(2900 + 1700 * z.naechste(), 0.4, 0.07), (5200 + 1500 * z.naechste(), 0.2, 0.04)]), _n(47.4 + 0.11 * k + 0.05 * z.naechste()), g: 0.035, lage: 0.8);
    }
    nah.mische(_schlag(0.3, const [(96, 0.9, 0.1), (230, 0.5, 0.06)]), _n(48.8), g: 0.16, lage: 0.8);
    _lachen(fern, z, 29.5, 210, 0.05, 0.4);
  } else {
    // Ein Handwagen rumpelt vorbei. Sein drittes Rad quietscht in Fis.
    if (!schnee) {
      const ab = 34.6, lang = 8.5;
      for (var t = 0.0; t < lang; t += 0.075 + 0.05 * z.naechste()) {
        final x = t / lang, h = math.pow(math.sin(math.pi * x), 1.3);
        nah.mische(_schlag(0.09, [(130 + 90 * z.naechste(), 0.7, 0.035), (410 + 300 * z.naechste(), 0.3, 0.02)]), _n(ab + t), g: 0.055 * h * (0.4 + 0.6 * z.naechste()), lage: 0.9 - 1.6 * x);
      }
      for (var t = 0.5; t < lang - 0.4; t += 0.92) {
        final x = t / lang;
        nah.mische(_pfiff(0.26, frequenz(90) * 0.985, frequenz(90), triller: 31, hub: 0.006, a: 0.5), _n(ab + t), g: 0.022 * math.sin(math.pi * x), lage: 0.9 - 1.6 * x);
      }
    }
    // Spatzen auf der Markise. Bei Regen sagen sie nichts, sie sehen einen nur an.
    if (!regen) {
      for (final (ab, zahl, lage, hoch) in const [(4.4, 5, -0.6, 3900.0), (11.7, 3, 0.4, 4300.0), (17.9, 7, -0.5, 4000.0), (26.0, 4, 0.7, 4500.0), (37.6, 5, -0.2, 3800.0), (46.1, 4, 0.5, 4200.0)]) {
        for (var k = 0; k < zahl; k++) {
          nah.mische(_spatz(z, hoch), _n(ab + 0.17 * k + 0.05 * z.naechste()), g: (schnee ? 0.012 : 0.018) + 0.012 * z.naechste(), lage: lage);
        }
      }
      _flattern(nah, z, 23.6, 0.10, 0.1);
      _flattern(nah, z, 23.9, 0.07, 0.3);
    }
    _radglocke(nah, z, 15.1, 0.012, 0.6);
    // Kinder, zwei Gassen weiter. Man versteht nur, dass es wichtig ist.
    for (final (ab, f, lage) in const [(9.2, 430.0, -0.7), (9.7, 510.0, -0.6), (31.2, 470.0, 0.5), (44.8, 440.0, -0.3), (45.2, 520.0, -0.2)]) {
      fern.mische(_silbe(z, f, 0.3, 780, 1750, biege: 0.18), _n(ab), g: 0.055, lage: lage);
      fern.mische(_silbe(z, f * 1.12, 0.42, 620, 1500, biege: -0.2), _n(ab + 0.32), g: 0.05, lage: lage);
    }
    if (schnee) {
      // Jemand schaufelt, und ein Sims lässt los.
      for (var k = 0; k < 5; k++) {
        final t = 35.0 + 2.1 * k + 0.2 * z.naechste();
        nah.mische(_wisch(z, 0.5, Filter.band(1900, q: 0.6), ein: 0.16, tau: 0.08), _n(t), g: 0.13, lage: 0.55);
        nah.mische(_wisch(z, 0.45, Filter.band(700, q: 0.6), ein: 0.05, tau: 0.09), _n(t + 0.95), g: 0.08, lage: 0.7);
      }
      nah.mische(_wisch(z, 1.1, Filter.band(620, q: 0.5), ein: 0.25, tau: 0.3), _n(19.2), g: 0.13, lage: -0.5);
      nah.mische(_schlag(0.3, const [(62, 1, 0.12), (130, 0.4, 0.07)]), _n(19.75), g: 0.13, lage: -0.5);
    }
  }
  // Die Straßenbahn in der Kurve singt ein Fis, ein bisschen zu tief.
  final kurve = abend ? 44.0 : 21.4, bahn = Float64List(_n(3.4)), schleif = Filter.band(frequenz(90), q: 22), rumpel = Filter.tief(170);
  for (var i = 0; i < bahn.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    bahn[i] = (0.10 * math.sin(zweiPi * frequenz(78) * 0.985 * s) * (1 + 0.4 * math.sin(zweiPi * 9 * s)) + 1.6 * schleif.schritt(x)) * weich((s - 0.3) / 0.5) * weich((3.0 - s) / 0.9) + 1.1 * rumpel.schritt(x) * math.pow(math.sin(math.pi * s / 3.4), 1.3);
  }
  fern.mische(Probe.mono(bahn), _n(kurve), g: abend ? 0.05 : 0.07, lage: 0.75);
  for (final t in const [0.0, 0.4]) {
    fern.mische(_schlag(1.6, const [(1480, 0.5, 0.8), (2960, 0.3, 0.5), (4010, 0.12, 0.25)]), _n(kurve - 1.4 + t), g: 0.035, lage: 0.75);
  }
  if (regen) {
    // Auf Schirmen, auf Markisen, auf Kopfsteinpflaster, und in der Rinne gluckst es.
    b.addiere(_bett(n, z, [() => Filter.hoch(700), () => Filter.tief(8200), () => Filter.glocke(2300, 2, q: 0.6)], gleich: 0.15, huelle: (i) => 0.13 * (0.75 + 0.35 * leben.bei(i))));
    _tropfen(b, z, jeSekunde: 300, fMin: 1500, fMax: 7600, staerke: 0.13, t60: 0.012, haerte: 5);
    _tropfen(b, z, jeSekunde: 34, fMin: 260, fMax: 620, staerke: 0.16, t60: 0.028, haerte: 3);
    b.addiere(_bett(n, z, [() => Filter.band(930, q: 0.9), () => Filter.tief(2400)], gleich: 0.2, rosa: false, huelle: (i) => 0.026 + 0.016 * wind.bei((i + n ~/ 3) % n)));
    for (final (abstand, g, lage) in const [(0.47, 0.06, -0.75), (0.83, 0.08, 0.6), (1.31, 0.07, 0.15)]) {
      final zahl = (dauer / abstand).round();
      for (var k = 0; k < zahl; k++) {
        nah.mische(_pfuetze(z), _n(dauer * k / zahl + 0.02 * z.naechste()), g: g * (0.7 + 0.5 * z.naechste()), lage: lage);
      }
    }
  }
  fern.filtere([() => Filter.tief(schnee ? 1000 : 1500)]);
  b.addiere(nah, 0.9);
  b.addiere(fern, 0.8);
  // Hauswände auf beiden Seiten. Der Schnee nimmt ihnen das Echo.
  b.addiere(Raum.neu(schnee ? 0.6 : 1.4, vor: 0.03, dumpf: schnee ? 0.8 : 0.5, samen: 1518).hall(nah..addiere(fern, 1.4)), schnee ? 0.22 : 0.34);
  return _fertig(b, abend ? -33 : (regen ? -28 : -30));
}

/// Das Lichterfest: Der ganze Markt ist da. Becher stoßen an, Kinder rennen,
/// Holz knackt in einem Korb aus Eisen, und jemand erzählt einen Witz zu Ende.
Bus atmoLichterfest() {
  final n = _n(48), z = KlangZufall(1531), leben = RingKurve(z, n, 9);
  final b = _bett(n, z, [() => Filter.tief(420), () => Filter.hoch(70)], gleich: 0.35, huelle: (i) => 0.09 * (0.7 + 0.4 * leben.bei(i)));
  final platz = Bus(n);
  for (var k = 0; k < 64; k++) {
    final lang = 2.2 + 3.6 * z.naechste(), ab = (47.2 - lang) * z.naechste();
    platz.mische(_murmeln(z, lang, z.naechste() < 0.5 ? 104 + 40 * z.naechste() : 185 + 80 * z.naechste()), _n(ab), g: (0.04 + 0.05 * z.naechste()) * (0.7 + 0.5 * leben.bei(_n(ab))), lage: 0.95 * z.rauschen());
  }
  for (final (ab, f, g, lage) in const [(5.6, 215.0, 0.10, -0.5), (6.0, 160.0, 0.08, -0.4), (6.2, 262.0, 0.08, -0.6), (19.4, 240.0, 0.09, 0.6), (31.8, 140.0, 0.11, 0.2), (32.1, 228.0, 0.08, 0.3), (43.0, 275.0, 0.08, -0.7)]) {
    _lachen(platz, z, ab, f, g, lage, zahl: 6);
  }
  // Becher aus Steingut.
  for (var k = 0; k < 17; k++) {
    final f = 1500 + 900 * z.naechste(), lage = 0.9 * z.rauschen(), ab = 0.5 + 46.3 * z.naechste();
    platz.mische(_schlag(0.25, [(f, 0.5, 0.07), (f * 1.62, 0.3, 0.045), (f * 0.51, 0.3, 0.04)]), _n(ab), g: 0.05 + 0.03 * z.naechste(), lage: lage);
  }
  // Kinder rennen einmal außen herum und wieder zurück.
  for (final (ab, von, bis) in const [(10.0, -0.9, 0.9), (13.4, 0.9, -0.8), (36.4, -0.6, 0.9)]) {
    _gehen(platz, z, ab: ab, zahl: 13, takt: 0.21, von: von, bis: bis, g: 0.07, absatz: 900);
    _gehen(platz, z, ab: ab + 0.35, zahl: 13, takt: 0.2, von: von, bis: bis, g: 0.06, absatz: 1100);
    platz.mische(_silbe(z, 520, 0.7, 800, 1800, biege: 0.25), _n(ab + 0.9), g: 0.05, lage: 0.5 * (von + bis));
  }
  // Der Feuerkorb.
  for (var t = 0.3; t < 47.5; t += 0.12 + 0.75 * math.pow(z.naechste(), 2)) {
    platz.mische(_schlag(0.05, [(900 + 2100 * z.naechste(), 0.5, 0.009), (330, 0.3, 0.016)]), _n(t), g: 0.03 + 0.06 * math.pow(z.naechste(), 2), lage: 0.35 + 0.05 * z.rauschen());
  }
  b.addiere(_bett(n, z, [() => Filter.band(260, q: 0.7)], gleich: 0.6, huelle: (i) => 0.05 + 0.04 * leben.bei((i + n ~/ 2) % n)));
  b.addiere(platz, 0.85);
  b.addiere(Raum.neu(1.5, vor: 0.03, dumpf: 0.5, samen: 1532).hall(platz), 0.4);
  return _fertig(b, -29);
}

/// Der Buchladen: eine Uhr, die es nicht eilig hat, Seiten, die Leiter auf
/// ihrer Schiene, und unter dem Sessel schnurrt die Katze mit den vielen Namen.
Bus atmoBuchladen() {
  final n = _n(44), z = KlangZufall(1537);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(48)], gleich: 0.4, huelle: (i) => 0.08);
  final innen = Bus(n);
  for (var k = 0; k < 44; k++) {
    innen.mische(_schlag(0.09, [(k.isEven ? 1180 : 960, 0.5, 0.02), (k.isEven ? 2700 : 2350, 0.25, 0.012), (310, 0.3, 0.03)]), _n(k.toDouble()), g: 0.028, lage: 0.7);
  }
  // Umblättern: anfassen, wenden, glattstreichen.
  for (final (ab, lage) in const [(3.6, -0.3), (9.9, -0.3), (16.7, -0.3), (18.2, 0.45), (25.5, -0.3), (31.2, 0.45), (33.4, -0.3), (40.8, -0.3)]) {
    innen.mische(_wisch(z, 0.34, Filter.band(3400, q: 0.5), ein: 0.12, tau: 0.05), _n(ab), g: 0.07, lage: lage);
    innen.mische(_wisch(z, 0.4, Filter.band(1700, q: 0.5), ein: 0.06, tau: 0.09), _n(ab + 0.24), g: 0.06, lage: lage + 0.05);
  }
  // Die Leiter rollt ein Stück, dann steigt jemand hinauf und stellt etwas zurück.
  final roll = Float64List(_n(2.0)), holz = Filter.band(240, q: 1.2), raedchen = Filter.band(1450, q: 2.5);
  for (var i = 0; i < roll.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    roll[i] = (holz.schritt(x) + 0.4 * raedchen.schritt(x)) * (0.7 + 0.3 * math.sin(zweiPi * 7 * s)) * weich(s / 0.3) * weich((2.0 - s) / 0.25);
  }
  innen.mische(Probe.mono(roll), _n(12.0), g: 0.13, lage: 0.1);
  for (var k = 0; k < 4; k++) {
    innen.mische(_knarren(z, 0.22, 340.0 + 25 * k), _n(14.4 + 0.62 * k), g: 0.05, lage: 0.2);
  }
  innen.mische(_wisch(z, 0.4, Filter.band(520, q: 0.7), ein: 0.2, tau: 0.06), _n(21.0), g: 0.10, lage: 0.2);
  innen.mische(_schlag(0.2, const [(150, 0.8, 0.06), (330, 0.4, 0.04)]), _n(21.35), g: 0.15, lage: 0.2);
  // Schnurren: fünfundzwanzig Takte in der Sekunde, ein und aus.
  final schnurr = Float64List(n), sf = Filter.band(190, q: 1.0), sh = Filter.tief(900);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, atem = (s % 2.0) / 2.0, ein = atem < 0.52;
    final h = math.pow(math.sin(math.pi * (ein ? atem / 0.52 : (atem - 0.52) / 0.48)), 0.8), takt = math.pow(0.5 + 0.5 * math.sin(zweiPi * (ein ? 26 : 23) * s), 5);
    schnurr[i] = sh.schritt(sf.schritt(z.rauschen())) * takt * h * (ein ? 1.0 : 0.7);
  }
  innen.mische(Probe.mono(schnurr), 0, g: 0.16, lage: -0.55);
  // Draußen geht jemand vorbei, dann bimmelt die Ladentür.
  innen.mische(_schlag(1.4, const [(1568, 0.5, 0.8), (3720, 0.3, 0.35), (6100, 0.1, 0.15)]), _n(37.0), g: 0.035, lage: -0.7);
  innen.mische(_schlag(1.1, const [(1568, 0.4, 0.7), (3720, 0.2, 0.3)]), _n(37.24), g: 0.025, lage: -0.7);
  innen.mische(_schlag(0.2, const [(120, 0.8, 0.08), (270, 0.4, 0.05)]), _n(38.6), g: 0.10, lage: -0.7);
  b.addiere(innen, 0.9);
  b.addiere(Raum.neu(0.6, vor: 0.008, dumpf: 0.6, samen: 1538).hall(innen), 0.35);
  return _fertig(b, -33);
}

// --- Was an einem Fleck klingt ----------------------------------------------------

Bus _inMono(Bus b, double pegel) {
  for (var i = 0; i < b.n; i++) {
    b.l[i] = b.r[i] = 0.5 * (b.l[i] + b.r[i]);
  }
  return b..pegele(pegel, decke: 0.8);
}

/// Der Brunnen am Markt plätschert im Dreivierteltakt. Fast: Der dritte Schlag
/// kommt immer ein wenig zu spät.
Bus quelleMarktbrunnen() {
  const takt = 1.62, takte = 12;
  final n = _n(takt * takte), z = KlangZufall(5311), strahl = RingKurve(z, n, 30);
  final b = _bett(n, z, [() => Filter.band(1500, q: 0.5), () => Filter.hoch(420)], gleich: 1, huelle: (i) => 0.10 * (0.8 + 0.4 * strahl.bei(i)));
  void platsch(double t, double a) {
    for (var k = 0; k < 16; k++) {
      final p = Float64List(_n(0.09)), f = 420 + 1500 * math.pow(z.naechste(), 1.5), tau = 0.008 + 0.014 * z.naechste();
      var ph = 0.0;
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate;
        ph += f * (1 + 5 * s) / musikRate;
        p[i] = math.sin(zweiPi * ph) * math.exp(-s / tau) * weich(s / 0.001);
      }
      b.mische(Probe.mono(p), _n(t + 0.11 * z.naechste()), g: a * (0.3 + 0.7 * z.naechste()));
    }
  }

  for (var k = 0; k < takte; k++) {
    platsch(takt * k, 0.16);
    platsch(takt * (k + 1 / 3), 0.085);
    platsch(takt * (k + 0.70), 0.10);
  }
  return _inMono(b, -28);
}

/// Der Teich: Enten reden über jemanden, das Schilf gibt ihnen recht.
Bus quelleTeich() {
  final n = _n(31), z = KlangZufall(5323), wind = RingKurve(z, n, 7);
  final b = _bett(n, z, [() => Filter.hoch(2200), () => Filter.tief(6500)], gleich: 1, huelle: (i) => 0.05 * math.pow(wind.bei(i), 1.6));
  void quak(double ab, double f, double g, {double lang = 0.16}) {
    final p = Float64List(_n(lang)), s = Schwinger(z.naechste()), a = Filter.band(1150, q: 3), c = Filter.band(2350, q: 4);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, x = s.saege(f * (1 + 0.12 * math.sin(math.pi * u) - 0.18 * u)) + 0.25 * z.rauschen();
      p[i] = (a.schritt(x) + 0.7 * c.schritt(x)) * weich(u / 0.08) * math.pow(1 - u, 0.6);
    }
    b.mische(Probe.mono(p), _n(ab), g: g);
  }

  // Eine erzählt, mit Betonung vorn, die anderen: ach.
  for (final (ab, zahl) in const [(1.2, 6), (13.4, 4), (22.8, 7)]) {
    for (var k = 0; k < zahl; k++) {
      quak(ab + 0.27 * k * (1 + 0.04 * k), 245.0 - 6 * k, 0.24 * (1 - 0.09 * k), lang: k == 0 ? 0.26 : 0.15);
    }
  }
  for (final (ab, f) in const [(4.6, 310.0), (5.1, 330.0), (9.7, 215.0), (16.4, 320.0), (26.9, 300.0), (27.6, 220.0)]) {
    quak(ab, f, 0.13, lang: 0.11);
  }
  // Etwas taucht unter, und etwas taucht wieder auf.
  for (final (ab, g) in const [(7.6, 0.16), (11.2, 0.12), (19.3, 0.18), (24.0, 0.1), (29.0, 0.14)]) {
    b.mische(_wisch(z, 0.5, Filter.band(1300, q: 0.7), ein: 0.03, tau: 0.09), _n(ab), g: g);
    for (var k = 0; k < 5; k++) {
      b.mische(_pfuetze(z), _n(ab + 0.12 + 0.13 * k + 0.05 * z.naechste()), g: 0.6 * g * (1 - 0.15 * k));
    }
  }
  return _inMono(b, -29);
}

/// Am Kanal: Wasser schlägt an die Mauer, ein Tau knarrt, ein Kahn stößt an den
/// Poller. Darüber summt eine Laterne. Wanda sagt, sie macht das absichtlich.
Bus quelleKanal() {
  final n = _n(33), z = KlangZufall(5333), welle = RingKurve(z, n, 11);
  final b = _bett(n, z, [() => Filter.band(420, q: 0.5), () => Filter.tief(1500)], gleich: 1, huelle: (i) => 0.16 * math.pow(welle.bei(i), 1.4));
  for (var t = 0.4; t < 32; t += 1.1 + 1.5 * z.naechste()) {
    final g = 0.07 + 0.09 * z.naechste();
    b.mische(_wisch(z, 0.7, Filter.band(620 + 420 * z.naechste(), q: 0.8), ein: 0.09, tau: 0.14), _n(t), g: g);
    for (var k = 0; k < 4; k++) {
      b.mische(_pfuetze(z), _n(t + 0.1 + 0.2 * z.naechste()), g: 0.5 * g);
    }
  }
  for (final ab in const [5.1, 14.8, 23.9]) {
    b.mische(_knarren(z, 0.9, 210), _n(ab), g: 0.13);
    b.mische(_schlag(0.4, const [(92, 0.9, 0.13), (187, 0.5, 0.09), (402, 0.2, 0.05)]), _n(ab + 1.0), g: 0.17);
  }
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, x = (0.6 * math.sin(zweiPi * 100 * s) + 0.35 * math.sin(zweiPi * 200 * s) + 0.2 * math.sin(zweiPi * 300 * s) + 0.12 * math.sin(zweiPi * 500 * s)) * 0.018 * (1 + 0.15 * math.sin(zweiPi * 5 * i / n));
    b.l[i] += x;
    b.r[i] += x;
  }
  return _inMono(b, -30);
}

/// Ein Marktstand: Tüten, eine Waage, Münzen, und jemand ruft, was es gibt.
/// Drei Silben, die letzte geht nach oben.
Bus quelleMarktstand() {
  final n = _n(29), z = KlangZufall(5347), b = Bus(n);
  void ruf(double ab, double um) {
    var t = ab;
    for (final (midi, lang, a, c) in const [(55, 0.2, 640.0, 1100.0), (55, 0.18, 480.0, 1700.0), (60, 0.62, 720.0, 1250.0)]) {
      b.mische(_silbe(z, frequenz(midi) * um, lang, a, c, biege: 0.03, rau: 0.08), _n(t), g: 0.26);
      t += lang + 0.03;
    }
  }

  ruf(2.0, 1);
  ruf(3.6, 1);
  ruf(15.5, 1.03);
  ruf(24.2, 0.97);
  ruf(25.8, 1);
  // Papiertüten: aufschütteln, füllen, zudrehen.
  for (final ab in const [6.2, 18.6]) {
    for (var k = 0; k < 3; k++) {
      b.mische(_wisch(z, 0.22, Filter.band(3600, q: 0.6), ein: 0.03, tau: 0.045), _n(ab + 0.24 * k), g: 0.13);
    }
    for (var k = 0; k < 7; k++) {
      b.mische(_schlag(0.09, [(210 + 120 * z.naechste(), 0.7, 0.035), (900, 0.15, 0.02)]), _n(ab + 1.1 + 0.19 * k + 0.05 * z.naechste()), g: 0.12);
    }
    b.mische(_wisch(z, 0.5, Filter.band(4200, q: 0.7), ein: 0.2, tau: 0.08), _n(ab + 2.8), g: 0.10);
  }
  // Die Waage pendelt sich ein, dann klimpert das Wechselgeld.
  for (var k = 0; k < 6; k++) {
    b.mische(_schlag(0.5, const [(1720, 0.4, 0.2), (3480, 0.2, 0.12), (640, 0.3, 0.06)]), _n(10.4 + 0.27 * k), g: 0.075 * (1 - 0.15 * k));
  }
  for (final (ab, zahl) in const [(12.8, 4), (22.4, 3)]) {
    for (var k = 0; k < zahl; k++) {
      final f = 4100 + 1900 * z.naechste();
      b.mische(_schlag(0.35, [(f, 0.4, 0.13), (f * 1.37, 0.3, 0.09), (f * 2.02, 0.1, 0.05)]), _n(ab + 0.16 * k + 0.05 * z.naechste()), g: 0.08);
    }
  }
  for (final (ab, lang, f) in const [(7.2, 2.0, 210.0), (12.0, 2.4, 118.0), (19.9, 2.2, 230.0), (27.0, 1.5, 124.0)]) {
    b.mische(_murmeln(z, lang, f), _n(ab), g: 0.13);
  }
  return _inMono(b, -28);
}

/// Ilja auf der Straße, siehe [iljasGeige].
Bus quelleGeige() => _inMono(iljasGeige().mischen()['basis']!, -24);

/// Gustl fegt, und dazu pfeift er das Lied vom Lichterfest. Den Schluss hat er
/// vergessen. Er bleibt jedes Mal an derselben Stelle stehen, fegt weiter und
/// fängt noch einmal an.
Bus quelleFegen() {
  final n = _n(39.6), z = KlangZufall(5351), b = Bus(n);
  for (var k = 0; k < 33; k++) {
    // Drei Striche und ein kurzer Blick.
    if (k % 4 == 3) continue;
    final hin = k.isEven;
    b.mische(_wisch(z, 0.75, Filter.band(hin ? 2300 : 2900, q: 0.45), ein: 0.26, tau: 0.13), _n(1.2 * k + 0.05 * z.naechste()), g: 0.24);
    b.mische(_wisch(z, 0.5, Filter.band(820, q: 0.6), ein: 0.2, tau: 0.08), _n(1.2 * k + 0.05), g: 0.12);
  }
  void pfeife(double ab, List<(int, double)> toene) {
    const schlag = 0.52;
    var t = ab, ph = 0.0;
    var vorher = frequenz(toene.first.$1 + 12);
    for (final (midi, lang) in toene) {
      final d = schlag * lang, p = Float64List(_n(d)), ziel = frequenz(midi + 12), luft = Filter.band(ziel, q: 7);
      for (var i = 0; i < p.length; i++) {
        final s = i / musikRate, f = ziel + (vorher - ziel) * math.exp(-s / 0.03);
        ph += f * (1 + 0.006 * math.sin(zweiPi * 5.6 * s) * weich(s / 0.25)) / musikRate;
        p[i] = (math.sin(zweiPi * ph) + 0.03 * math.sin(2 * zweiPi * ph) + 0.5 * luft.schritt(z.rauschen())) * weich(s / 0.035) * weich((d - s) / 0.05);
      }
      b.mische(Probe.mono(p), _n(t), g: 0.085);
      vorher = ziel;
      t += d;
    }
  }

  const anfang = [(72, 1.0), (74, 1.0), (76, 1.0), (79, 2.0), (76, 1.0), (74, 1.0), (72, 1.0), (74, 2.0), (67, 1.0)];
  pfeife(2.4, const [...anfang, (72, 1.0), (74, 1.0), (76, 1.0), (74, 1.0)]);
  pfeife(15.6, const [...anfang, (72, 1.0), (74, 1.0)]);
  // Beim dritten Mal macht er einen. Er ist nicht richtig, aber er ist gut.
  pfeife(26.4, const [...anfang, (72, 1.0), (74, 1.0), (76, 1.0), (74, 1.0), (71, 1.0), (72, 2.0)]);
  return _inMono(b, -29);
}

/// Albert lernt tanzen und zählt dabei bis drei. Die Schuhe hören mit und
/// kommen meistens hin. Nach acht Takten seufzt er und fängt von vorne an.
Bus quelleWalzerschritte() {
  const schlag = 0.6;
  final n = _n(schlag * 3 * 12), z = KlangZufall(5363), b = Bus(n);
  for (var takt = 0; takt < 11; takt++) {
    if (takt == 8 || takt == 9) continue;
    for (var k = 0; k < 3; k++) {
      final t = schlag * (3 * takt + k) + 0.02 * z.naechste() + (takt == 7 && k == 2 ? 0.16 : 0);
      b.mische(_schlag(0.12, [(k == 0 ? 120 : 175, 0.7, 0.06), (k == 0 ? 700 : 940, 0.2, 0.02)]), _n(t), g: k == 0 ? 0.22 : 0.12);
      b.mische(_wisch(z, 0.3, Filter.band(1600, q: 0.6), ein: 0.12, tau: 0.05), _n(t + 0.18), g: k == 0 ? 0.04 : 0.09);
      if (takt > 7 && takt < 10) continue;
      // Eins (offen), zwei, drei. Es ist nur Gemurmel, aber man zählt mit.
      final (f1, f2, lang) = const [(560.0, 1750.0, 0.24), (420.0, 1500.0, 0.2), (520.0, 1900.0, 0.22)][k];
      b.mische(_silbe(z, k == 0 ? 126 : 112, lang, f1, f2, biege: -0.05, rau: 0.12), _n(t + 0.02), g: 0.17);
    }
  }
  // Der Seufzer.
  b.mische(_wisch(z, 1.1, Filter.band(780, q: 0.9), ein: 0.35, tau: 0.25), _n(schlag * 24.6), g: 0.12);
  b.mische(_silbe(z, 118, 0.7, 520, 1050, biege: -0.22, rau: 0.35), _n(schlag * 25.1), g: 0.10);
  return _inMono(b, -30);
}

/// Kasper im Park: Er ruft, die Kinder antworten, das Krokodil bekommt die
/// Klatsche. Verstehen muss man nichts, man weiß es ja.
Bus quelleKasper() {
  final n = _n(30), z = KlangZufall(5381), b = Bus(n);
  void redet(double ab, List<(double, double)> silben, {double f = 330, double g = 0.2, double rau = 0.1}) {
    var t = ab;
    for (final (hoehe, lang) in silben) {
      b.mische(_silbe(z, f * hoehe, lang, 700 + 300 * z.naechste(), 1500 + 700 * z.naechste(), biege: 0.05, rau: rau), _n(t), g: g);
      t += lang + 0.035;
    }
  }

  void kinder(double ab, List<(double, double)> silben, double g) {
    for (var k = 0; k < 7; k++) {
      final um = 0.88 + 0.3 * z.naechste();
      redet(ab + 0.12 * z.naechste(), [for (final (h, l) in silben) (h * um, l)], f: 420, g: g * (0.6 + 0.4 * z.naechste()));
    }
  }

  // „Seid ihr alle da?“ – „Ja!“ Und noch einmal, denn er hat nichts gehört.
  redet(1.0, const [(1.0, 0.16), (1.05, 0.14), (1.2, 0.16), (1.1, 0.14), (1.5, 0.34)]);
  kinder(2.5, const [(1.0, 0.55)], 0.07);
  redet(4.2, const [(1.0, 0.16), (1.05, 0.14), (1.3, 0.16), (1.2, 0.14), (1.7, 0.4)]);
  kinder(5.6, const [(1.15, 0.8)], 0.11);
  // Das Krokodil. Es hat Lampenfieber.
  redet(8.4, const [(0.33, 0.4), (0.3, 0.5)], g: 0.26, rau: 0.8);
  kinder(9.8, const [(1.0, 0.16), (0.95, 0.14), (1.3, 0.3), (1.0, 0.16), (1.35, 0.42)], 0.10);
  redet(12.6, const [(1.0, 0.12), (1.0, 0.3)]);
  for (final t in const [14.0, 14.42, 14.84, 15.5]) {
    b.mische(_schlag(0.1, const [(880, 0.7, 0.018), (1690, 0.5, 0.013), (310, 0.4, 0.03)]), _n(t), g: 0.42);
    b.mische(_wisch(z, 0.1, Filter.band(2600, q: 0.6), ein: 0.001, tau: 0.014), _n(t), g: 0.3);
  }
  redet(16.1, const [(0.34, 0.18), (0.28, 0.7)], g: 0.24, rau: 0.8);
  for (var k = 0; k < 6; k++) {
    _lachen(b, z, 16.9 + 0.3 * z.naechste(), 330 + 140 * z.naechste(), 0.055, 0, zahl: 7);
  }
  // „Tri, tra, trallala.“
  redet(20.2, const [(1.0, 0.2), (1.25, 0.2), (1.5, 0.16), (1.25, 0.16), (1.0, 0.42)]);
  redet(21.9, const [(1.0, 0.2), (1.25, 0.2), (1.5, 0.16), (1.68, 0.16), (1.5, 0.5)]);
  for (var t = 23.8; t < 27.4; t += 0.017 + 0.03 * z.naechste()) {
    b.mische(_wisch(z, 0.05, Filter.band(1000 + 900 * z.naechste(), q: 1.4), ein: 0.001, tau: 0.008), _n(t), g: 0.07 * weich((t - 23.8) / 0.4) * weich((27.4 - t) / 1.2));
  }
  return _inMono(b, -28);
}

/// Zwei Kinder und ein Kreidekasten: hüpfen, ein Stein rutscht, ein Streit
/// über die Drei.
Bus quelleKinder() {
  final n = _n(27), z = KlangZufall(5393), b = Bus(n);
  void huepfe(double ab, int zahl) {
    for (var k = 0; k < zahl; k++) {
      final zwei = k % 3 == 2;
      for (var f = 0; f < (zwei ? 2 : 1); f++) {
        b.mische(_schlag(0.1, [(150 + 20 * z.naechste(), 0.7, 0.05), (870, 0.25, 0.02)]), _n(ab + 0.43 * k + 0.02 * f), g: 0.22);
        b.mische(_wisch(z, 0.09, Filter.band(1900, q: 0.6), ein: 0.003, tau: 0.016), _n(ab + 0.43 * k + 0.02 * f), g: 0.16);
      }
    }
  }

  void stein(double ab) {
    b.mische(_schlag(0.06, const [(1900, 0.6, 0.012), (3300, 0.3, 0.008)]), _n(ab), g: 0.2);
    b.mische(_wisch(z, 0.45, Filter.band(2700, q: 1.0), ein: 0.02, tau: 0.13), _n(ab + 0.03), g: 0.13);
  }

  void sagt(double ab, double f, List<(double, double)> silben) {
    var t = ab;
    for (final (h, l) in silben) {
      b.mische(_silbe(z, f * h, l, 720 + 260 * z.naechste(), 1700 + 700 * z.naechste(), biege: 0.04, rau: 0.06), _n(t), g: 0.15);
      t += l + 0.03;
    }
  }

  stein(0.8);
  huepfe(1.8, 8);
  sagt(5.6, 395, const [(1.0, 0.14), (1.1, 0.12), (1.35, 0.3)]);
  sagt(6.5, 455, const [(1.2, 0.12), (1.0, 0.24)]);
  sagt(7.2, 395, const [(1.35, 0.16), (1.35, 0.32)]);
  stein(9.6);
  huepfe(10.6, 10);
  _lachen(b, z, 15.3, 440, 0.16, 0);
  _lachen(b, z, 15.6, 400, 0.12, 0);
  // Kreide auf Stein: Jemand malt die Drei noch einmal.
  for (final (ab, l) in const [(17.6, 0.34), (18.05, 0.3), (18.5, 0.42)]) {
    b.mische(_wisch(z, l, Filter.band(3700, q: 1.6), ein: 0.05, tau: 0.12), _n(ab), g: 0.16);
  }
  sagt(19.6, 455, const [(1.0, 0.12), (1.0, 0.12), (1.3, 0.16), (1.1, 0.3)]);
  stein(21.0);
  huepfe(21.9, 7);
  return _inMono(b, -29);
}

/// Die Haltestelle: Der Fahrdraht singt, die Schiene knackt in der Kälte, und
/// etwas, das man für die Drei halten könnte, kommt nicht.
Bus quelleHaltestelle() {
  final n = _n(26), z = KlangZufall(5399), atem = RingKurve(z, n, 6);
  final b = Bus(n);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, h = 0.02 + 0.05 * math.pow(atem.bei(i), 3);
    // Ganze Schwingungen in 26 Sekunden, darum geht die Schleife auf.
    final x = h * (math.sin(zweiPi * 370 * s) + 0.5 * math.sin(zweiPi * 372 * s) + 0.3 * math.sin(zweiPi * 740 * s) + 0.25 * math.sin(zweiPi * 1110 * s));
    b.l[i] += x;
    b.r[i] += x;
  }
  for (final ab in const [3.8, 9.1, 11.6, 19.7]) {
    b.mische(_schlag(0.5, [(1830 + 200 * z.naechste(), 0.5, 0.16), (4210, 0.3, 0.1), (690, 0.3, 0.12)]), _n(ab), g: 0.10);
  }
  // Der Fahrplan hinter Glas klappert, wenn der Wind ihn liest.
  for (final ab in const [6.0, 15.2, 23.0]) {
    for (var k = 0; k < 4; k++) {
      b.mische(_schlag(0.06, const [(740, 0.6, 0.015), (1460, 0.4, 0.01)]), _n(ab + 0.12 * k + 0.04 * z.naechste()), g: 0.08 * (1 - 0.2 * k));
    }
  }
  return _inMono(b, -32);
}
