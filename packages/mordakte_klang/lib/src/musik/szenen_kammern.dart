part of 'szenen.dart';

// Die gespielten Anfänge von Blue Palm, Schlosskeller und Gewölbe ab Kapitel 2 (`lib/geschichte/ankunft/`): Jedes Geräusch läuft
// im Takt des Bilds. Wer dort eine Zeit ändert, zieht hier mit.

// ---------- Blue Palm ----------

/// Zimmer sieben steht offen: Der Fernseher rauscht, und die Tür schlägt im Wind gegen den Rahmen.
Bus _rauschzimmer(KlangZufall z) {
  final p = Float64List(_n(6.2)), roehre = Filter.band(2600, q: 0.5), kasten = Filter.band(560, q: 1.1), bild = Wanderer(z, 9);
  for (var i = 0; i < _n(6.0); i++) {
    final s = i / musikRate, x = z.rauschen();
    p[i] += 0.3 * weich(s / 0.4) * weich((6.0 - s) / 1.6) * (0.8 + 0.3 * bild.schritt()) * (roehre.schritt(x) + 0.5 * kasten.schritt(x)) + 0.012 * weich(s / 0.4) * weich((6.0 - s) / 1.6) * math.sin(zweiPi * 100 * s);
  }
  _bruell(p, z, 0, 6.0, (s) => 0.12 * weich(s / 0.8) * weich((6.0 - s) / 1.8));
  for (final (t, a) in const [(1.7, 0.6), (3.05, 0.4), (4.4, 0.24)]) {
    _knarzt(p, z, t - 0.5, 0.42, 34, 0.16 * a);
    _moden(p, z, t, 0.6 * a, const [(76, 1, 0.2), (131, 0.7, 0.15), (268, 0.4, 0.09), (690, 0.2, 0.05)]);
    _stoss(p, z, t, 0.4 * a, 0.008, Filter.tief(1500));
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.012, dumpf: 0.6, samen: 4901), hall: 0.2, nach: 0.5);
}

/// Viv hört mitten im Lied auf. Den Wind hat sie den ganzen Abend übertönt, und jetzt hört man ihn.
Bus _liedweg(KlangZufall z) {
  final lied = _stimme(z, const [(60, 1, 'm'), (64, 1, 'm'), (67, 1, 'm'), (69, 0.7, 'm'), (69, 0.4, '')], 60 / 88, tuer: 1900);
  final p = Float64List(_n(8.0));
  for (var i = 0; i < lied.length && i < p.length; i++) {
    p[i] += 1.1 * lied[i];
  }
  // Erst ist er kaum da, dann merkt man, dass er es die ganze Zeit war.
  _bruell(p, z, 0, 7.9, (s) => 0.05 + 0.44 * weich((s - 2.6) / 2.4) * weich((7.9 - s) / 1.9), regen: 0.7);
  for (final (t, a) in const [(3.9, 0.3), (4.12, 0.2), (5.6, 0.36), (5.81, 0.24), (6.0, 0.16)]) {
    _moden(p, z, t, a, const [(188, 1, 0.07), (402, 0.6, 0.05), (1120, 0.3, 0.03)]);
    _stoss(p, z, t, 0.3 * a, 0.004, Filter.band(1500, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.015, dumpf: 0.6, samen: 4902), hall: 0.24, nach: 0.7);
}

/// Der Kaffee hat eine Haut. Der Löffel tippt sie an, sie wirft Falten, dann gibt sie nach.
Bus _kaffeehaut(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _knistert(p, z, 0.03, 0.34, 40, 0.16, hoch: 1900);
  _blubb(p, z, 0.42, 0.5, 520, 0.03);
  _wusch(p, z, 0.42, 0.2, 0.16, Filter.band(1500, q: 1.0), ein: 0.2);
  _moden(p, z, 0.58, 0.16, const [(2350, 1, 0.14), (3920, 0.5, 0.09), (6100, 0.2, 0.05)]);
  _moden(p, z, 0.8, 0.09, const [(2310, 1, 0.12), (3880, 0.5, 0.08)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4903), hall: 0.18, nach: 0.4);
}

/// Die Jukebox legt eine Platte auf. Der Wind hat inzwischen eine Tonart, die zu keinem ihrer Lieder passt.
Bus _jukeboxfalsch(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false), p = Float64List(_n(5.4));
  // Wählwerk, Greifarm, Platte, Nadel.
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 0.04 + 0.055 * k, 0.16, const [(1480, 1, 0.02), (2700, 0.5, 0.014)]);
  }
  _wusch(p, z, 0.44, 0.5, 0.1, Filter.band(420, q: 1.4), ein: 0.4);
  _klackt(p, z, 0.98, 0.5);
  _knistert(p, z, 1.12, 3.4, 14, 0.12, hoch: 2400);
  // Der Wind pfeift einen Viertelton neben dem Lied, und er hält durch.
  final pfiff = Filter.band(frequenz(74) * 1.03, q: 30), rosa = RosaRauschen(z), boe = Wanderer(z, 1.4);
  for (var i = 0; i < _n(5.2); i++) {
    final s = i / musikRate;
    if (i & 127 == 0) pfiff.stimme(Filter.band(frequenz(74) * (1.03 + 0.012 * boe.schritt()), q: 30));
    p[i] += 4.2 * weich((s - 0.9) / 1.2) * weich((5.2 - s) / 1.4) * (0.8 + 0.4 * boe.schritt()) * pfiff.schritt(rosa.schritt());
  }
  b.mische(Probe.mono(p), 0);
  final musik = Bus(_n(5.6), ring: false);
  for (final (k, (t, m)) in const [(0.0, 65), (0.21, 69), (0.42, 72), (0.63, 77), (0.84, 72), (1.05, 69), (1.26, 70), (1.47, 74), (1.68, 77), (1.89, 82), (2.1, 77), (2.31, 74), (2.52, 72)].indexed) {
    musik.mische(barklavier(frequenz(m), 0.3, k % 3 == 0 ? 0.62 : 0.45, z), _n(1.24 + t));
  }
  for (final (t, m) in const [(0.0, 41), (0.63, 48), (1.26, 46), (1.89, 53), (2.52, 48)]) {
    musik.mische(kontrabass(frequenz(m), 0.5, 0.6, z), _n(1.24 + t));
  }
  musik.filtere([() => Filter.hoch(260), () => Filter.tief(3400)]);
  b
    ..addiere(musik, 0.8)
    ..addiere(Raum.neu(0.8, vor: 0.012, dumpf: 0.55, samen: 4904).hall(b), 0.22);
  return b..blende(ein: 0.001, aus: 0.9);
}

/// Unter Wasser: die Waschküche. Vierzig Schwäne aus Handtüchern schwimmen im Kreis, sehr würdevoll.
Bus _waschkueche(KlangZufall z) {
  final p = Float64List(_n(6.4)), schwapp = Filter.band(430, q: 0.9), hell = Filter.band(1350, q: 0.7);
  for (var i = 0; i < _n(6.2); i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich(s / 0.5) * weich((6.2 - s) / 1.5), welle = math.pow(0.5 + 0.5 * math.sin(zweiPi * (s / 1.55)), 2.4);
    p[i] += h * ((0.05 + 0.3 * welle) * schwapp.schritt(x) + 0.1 * welle * hell.schritt(x));
  }
  for (final (t, f, a) in const [(0.7, 310.0, 0.4), (1.05, 260.0, 0.3), (2.3, 350.0, 0.36), (2.52, 290.0, 0.3), (3.9, 240.0, 0.42), (4.05, 330.0, 0.24), (5.1, 280.0, 0.26)]) {
    _blubb(p, z, t, a, f, 0.05);
  }
  // Eine Handtuchbrust stößt an die nächste. Es klingt wie „Verzeihung“.
  for (final t in const [1.7, 3.2, 4.7]) {
    _stoss(p, z, t, 0.26, 0.02, Filter.tief(360));
    _wusch(p, z, t, 0.18, 0.1, Filter.band(900, q: 0.8), ein: 0.2);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.012, dumpf: 0.4, samen: 4905), hall: 0.4, nach: 0.9);
}

/// Die Tinte läuft heraus wie ein Refrain: Es tropft, und die Tropfen kennen Vivs Lied.
Bus _tintelaeuft(KlangZufall z) {
  final p = Float64List(_n(4.8));
  var t = 0.05;
  for (final (k, (m, lang)) in const [(72, 1.0), (76, 1.0), (79, 1.0), (81, 2.0), (79, 1.0), (76, 1.0), (74, 1.0), (72, 1.0)].indexed) {
    final f = frequenz(m), a = 0.5 - 0.03 * k;
    _moden(p, z, t, 0.42 * a, [(f, 1, 0.3), (2.02 * f, 0.22, 0.12), (3.1 * f, 0.08, 0.05)]);
    _blubb(p, z, t, 0.34 * a, 0.5 * f, 0.03);
    t += lang * (0.4 + 0.02 * k) + 0.02 * z.rauschen();
  }
  _rinnt(p, z, 0.2, 4.2, 0.05, f: 1.3);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.014, dumpf: 0.4, samen: 4906), hall: 0.45, nach: 1.1);
}

/// Aus dem Koffer schaut ein Stiefel. Alle sehen ihn gleichzeitig.
Bus _allesehen(KlangZufall z) {
  final b = Bus(_n(2.6), ring: false), p = Float64List(_n(0.9));
  _knarzt(p, z, 0.02, 0.26, 60, 0.22, f: 620);
  _stoss(p, z, 0.32, 0.8, 0.012, Filter.tief(700));
  _moden(p, z, 0.32, 0.5, const [(142, 1, 0.06), (310, 0.6, 0.04), (980, 0.25, 0.02)]);
  b.mische(Probe.mono(p), 0, lage: -0.2);
  // Acht Leute holen Luft. Danach atmet eine Weile keiner aus.
  for (var k = 0; k < 8; k++) {
    final q = Float64List(_n(0.7)), hoch = 760 + 700 * z.naechste();
    _atmet(q, z, 0.01, 0.3 + 0.14 * z.naechste(), 0.5, hoch, 1.7 * hoch, ein: 0.78);
    b.mische(Probe.mono(q), _n(0.62 + 0.09 * z.naechste()), g: 0.55, lage: -0.9 + 0.257 * k);
  }
  b.addiere(Raum.neu(0.8, vor: 0.012, dumpf: 0.6, samen: 4907).hall(b), 0.26);
  return b..blende(ein: 0.001, aus: 0.6);
}

/// Ein wahrer Satz geht vorbei. Sehr weit hinten macht es „pling“, und niemand dreht sich um.
Bus _ueberhoert(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _bruell(p, z, 0, 2.9, (s) => 0.1 * weich(s / 0.5) * weich((2.9 - s) / 1.1));
  _moden(p, z, 0.5, 0.05, [(frequenz(91), 1, 1.0), (2.76 * frequenz(91), 0.3, 0.4)]);
  return _raum(p, raum: Raum.neu(2.8, vor: 0.05, dumpf: 0.45, samen: 4908), hall: 0.7, nach: 1.0);
}

/// Das ist nur die Mitte. Auf der anderen Seite steht die Wand schon wieder auf.
Bus _wandkommt(KlangZufall z) {
  final p = Float64List(_n(6.0)), rosa = RosaRauschen(z), weit = Filter.tief(150, q: 0.8), rand = Filter.band(320, q: 0.8), wucht = Wanderer(z, 2.2);
  for (var i = 0; i < _n(5.8); i++) {
    final s = i / musikRate, h = weich(s / 3.0) * weich((5.8 - s) / 1.6), x = rosa.schritt();
    p[i] += h * (0.8 + 0.4 * wucht.schritt()) * (2.0 * weit.schritt(x) + 0.5 * rand.schritt(x));
  }
  for (final (t, a) in const [(2.0, 0.22), (3.4, 0.34)]) {
    _wusch(p, z, t, 2.0, a, Filter.tief(110), ein: 0.12);
  }
  // Ganz nah: ein einziger Tropfen und die Laterne am Haken.
  _blubb(p, z, 0.3, 0.14, 720, 0.03);
  _moden(p, z, 4.4, 0.03, const [(1680, 1, 0.3), (2510, 0.5, 0.2)]);
  return _raum(p, raum: Raum.neu(2.2, vor: 0.05, dumpf: 0.6, samen: 4909), hall: 0.3, nach: 1.2);
}

/// Zwei Leute in einem Wagen, die nicht fragen: Der Motor wird kalt, das Polster knarrt, einer holt Luft und lässt es dann.
Bus _zweischweigen(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false), wagen = Float64List(_n(7.4));
  var t = 0.3;
  for (var k = 0; t < 7.0; k++) {
    _moden(wagen, z, t, 0.16 * math.exp(-k / 9), [(2350 + 500 * z.naechste(), 1, 0.03), (4100, 0.5, 0.018), (930, 0.3, 0.04)]);
    t += 0.34 + 0.07 * k + 0.12 * z.naechste();
  }
  b.mische(Probe.mono(wagen), 0);
  for (final (ab, lage, hell) in const [(1.5, -0.55, 900.0), (4.1, 0.55, 720.0)]) {
    final q = Float64List(_n(2.4));
    // Polster, dann ein Atemzug, der ein Satz werden wollte.
    _knarzt(q, z, 0.02, 0.36, 40, 0.2, f: 520);
    _atmet(q, z, 0.5, 0.42, 0.34, hell, 1.5 * hell, ein: 0.7);
    _atmet(q, z, 1.3, 0.8, 0.22, 1.1 * hell, 0.6 * hell, ein: 0.2);
    b.mische(Probe.mono(q), _n(ab), g: 0.9, lage: lage);
  }
  b.addiere(Raum.neu(0.3, vor: 0.004, dumpf: 0.85, samen: 4910).hall(b), 0.16);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Der Sturm hat die ganze Nacht geschrien. Jetzt ist er heiser und flüstert nur noch um die Ecken.
Bus _heisererwind(KlangZufall z) {
  final p = Float64List(_n(6.4)), rosa = RosaRauschen(z), mund = [Filter.band(520, q: 5), Filter.band(1100, q: 6), Filter.band(2500, q: 5)];
  // Er flüstert Vokale. Mehr bekommt er nicht heraus.
  const folge = ['u', 'o', 'a', 'o', 'u', 'i', 'e', 'u'];
  for (var i = 0; i < _n(6.2); i++) {
    final s = i / musikRate, stelle = s / 6.2 * (folge.length - 1), k = math.min(folge.length - 2, stelle.floor()), u = weich(stelle - k), x = rosa.schritt();
    if (i & 127 == 0) {
      for (final (n, f) in mund.indexed) {
        final von = _vokale[folge[k]]![n].$1, bis = _vokale[folge[k + 1]]![n].$1;
        f.stimme(Filter.band(von + (bis - von) * u, q: 5.0 + n));
      }
    }
    final satz = math.pow(math.sin(math.pi * ((s / 2.05) % 1)), 0.8);
    p[i] += 1.6 * weich(s / 0.4) * weich((6.2 - s) / 1.2) * satz * (mund[0].schritt(x) + 0.7 * mund[1].schritt(x) + 0.5 * mund[2].schritt(x));
  }
  return _raum(p, raum: Raum.neu(1.8, vor: 0.03, dumpf: 0.55, samen: 4911), hall: 0.4, nach: 1.1);
}

/// „Ein Bericht ohne ein einziges kleines e“: Die Maschine tippt ein Wort, und an drei Stellen fällt nur die Taste.
Bus _ohnee(KlangZufall z) {
  final b = Bus(_n(2.6), ring: false);
  for (var k = 0; k < 11; k++) {
    final t = 0.03 + 0.15 * k + 0.02 * z.naechste();
    if (const [2, 5, 9].contains(k)) {
      final q = Float64List(_n(0.2));
      _stoss(q, z, 0.002, 0.3, 0.003, Filter.band(700, q: 0.8));
      _moden(q, z, 0.002, 0.12, const [(240, 1, 0.03), (520, 0.5, 0.02)]);
      b.mische(Probe.mono(q), _n(t));
    } else {
      b.mische(schreibtaste(440, 0.2, 0.5 + 0.12 * z.naechste(), z), _n(t));
    }
  }
  b.addiere(Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 4912).hall(b), 0.18);
  return b..blende(ein: 0.001, aus: 0.3);
}

/// Ein schwarzes Buch, das gebadet hat. Es tropft auf Dotties Schuhe.
Bus _buchtropft(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _wusch(p, z, 0.02, 0.26, 0.3, Filter.band(620, q: 1.2), ein: 0.3);
  _stoss(p, z, 0.1, 0.4, 0.02, Filter.tief(420));
  for (final (t, f, a) in const [(0.5, 610.0, 0.6), (0.74, 720.0, 0.4), (0.92, 560.0, 0.5), (1.36, 690.0, 0.42), (1.96, 600.0, 0.36), (2.7, 740.0, 0.26)]) {
    _plitscht(p, z, t, f, 0.6 * a);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.55, samen: 4913), hall: 0.24, nach: 0.5);
}

// ---------- Schlosskeller ----------

/// Tim dreht die Sicherung hinein: Porzellan in Porzellan, eine halbe Drehung zu viel, dann brummt der Kasten.
Bus _rueckblick1(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (var k = 0; k < 4; k++) {
    _wusch(p, z, 0.03 + 0.17 * k, 0.12, 0.3, Filter.band(2300 + 180.0 * k, q: 2.6), ein: 0.5);
    _moden(p, z, 0.12 + 0.17 * k, 0.12, const [(1900, 1, 0.02), (3300, 0.6, 0.014)]);
  }
  _stoss(p, z, 0.76, 0.9, 0.004, Filter.band(1300, q: 0.6));
  _moden(p, z, 0.76, 0.5, const [(168, 1, 0.09), (420, 0.6, 0.06), (1100, 0.3, 0.03)]);
  _neon(p, z, 0.78, 0.86, 0.2, (s) => weich(s / 0.02) * weich((0.86 - s) / 0.4));
  return _raum(p, raum: Raum.neu(1.0, vor: 0.01, dumpf: 0.5, samen: 4914), hall: 0.28, nach: 0.6);
}

/// Damir lässt die Teekanne fallen. Der Deckel überlebt und läuft noch zwei Runden.
Bus _rueckblick2(KlangZufall z) {
  final p = Float64List(_n(2.2));
  for (var k = 0; k < 18; k++) {
    _porzellan(p, z, 0.03 + 0.28 * math.pow(z.naechste(), 2), (k == 0 ? 1.0 : 0.5) * (0.4 + 0.6 * z.naechste()), hoch: 0.6 + 0.8 * z.naechste());
  }
  _wusch(p, z, 0.05, 0.3, 0.34, Filter.band(1200, q: 0.6), ein: 0.1);
  var t = 0.5, takt = 0.15;
  for (var k = 0; k < 14 && t < 2.0; k++) {
    _porzellan(p, z, t, 0.3 * math.exp(-k / 9), hoch: 1.35);
    t += takt;
    takt *= 0.89;
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.012, dumpf: 0.45, samen: 4915), hall: 0.32, nach: 0.8);
}

/// Serkan springt über zwei Bänke, weil jemand auf dem Boden liegt: Anlauf, Holz, Holz, Knie.
Bus _rueckblick3(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _absaetze(p, z, 0.03, 3, 0.15, 1.3, f: 820);
  for (final (t, f) in const [(0.52, 1.0), (0.84, 1.14)]) {
    _stoss(p, z, t, 0.9, 0.008, Filter.tief(900));
    _moden(p, z, t, 0.6, [(124 * f, 1, 0.12), (246 * f, 0.7, 0.09), (540 * f, 0.4, 0.05), (1180 * f, 0.2, 0.03)]);
    _wusch(p, z, t + 0.06, 0.2, 0.2, Filter.band(700, q: 0.8), ein: 0.5);
  }
  _stoss(p, z, 1.16, 1.2, 0.016, Filter.tief(380));
  _wusch(p, z, 1.18, 0.34, 0.24, Filter.band(1000, q: 0.8), ein: 0.1);
  return _raum(p, raum: Raum.neu(1.4, vor: 0.012, dumpf: 0.5, samen: 4916), hall: 0.3, nach: 0.7);
}

/// Herr Schneider schimpft in ein Geschirrtuch voller Eiswürfel. Wer schimpft, dem geht es besser.
Bus _schimpft(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  for (final (t, lang, f, g) in const [(0.04, 1.2, 104.0, 1.0), (1.5, 0.55, 118.0, 1.1), (2.3, 1.7, 98.0, 0.9), (4.3, 0.42, 88.0, 0.7)]) {
    b.mische(murmeln(z, lang, f), _n(t), g: 0.55 * g);
  }
  final p = Float64List(_n(5.2));
  // Bei jedem Kopfschütteln klappert das Eis.
  for (final t in const [0.5, 1.62, 2.7, 3.5, 4.4]) {
    for (var k = 0; k < 5; k++) {
      final f = 2200 + 1800 * z.naechste();
      _moden(p, z, t + 0.16 * z.naechste(), 0.12, [(f, 1, 0.02), (1.7 * f, 0.5, 0.012), (0.4 * f, 0.4, 0.02)]);
    }
    _wusch(p, z, t, 0.2, 0.12, Filter.band(1400, q: 0.7), ein: 0.3);
  }
  b.mische(Probe.mono(p), 0, lage: 0.15);
  b.addiere(Raum.neu(1.3, vor: 0.012, dumpf: 0.5, samen: 4917).hall(b), 0.26);
  return b..blende(ein: 0.001, aus: 0.6);
}

/// Aus Cans Bauchtasche schaut ein Stück Gummiband. Er drückt es hinein, und es sagt etwas dazu.
Bus _bauchtasche(KlangZufall z) {
  final p = Float64List(_n(1.6));
  _wusch(p, z, 0.02, 0.3, 0.2, Filter.band(1100, q: 0.8), ein: 0.4);
  var ph = 0.0;
  for (var i = 0; i < _n(0.7); i++) {
    final s = i / musikRate;
    ph += 196 * (1 + 0.5 * math.exp(-s / 0.05)) / musikRate;
    p[_n(0.36) + i] += 0.6 * weich(s / 0.002) * math.exp(-s / 0.13) * (math.sin(zweiPi * ph) + 0.5 * math.sin(2 * zweiPi * ph) + 0.3 * math.sin(3 * zweiPi * ph));
  }
  _reissverschlussZug(p, z, 0.86, 0.3, 0.3);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.6, samen: 4918), hall: 0.18, nach: 0.4);
}

/// Linsensuppe um zwei Uhr nachts. Neunzehn Löffel klappern, und der Keller klingt wieder wie ein Fest.
Bus _neunzehnloeffel(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false);
  for (var wer = 0; wer < 19; wer++) {
    final p = Float64List(_n(5.2)), hoch = 0.8 + 0.6 * z.naechste(), takt = 0.7 + 0.5 * z.naechste();
    for (var t = 0.9 * z.naechste() * wer / 19; t < 4.7; t += takt * (0.8 + 0.4 * z.naechste())) {
      final a = 0.2 * (0.5 + 0.5 * z.naechste()) * weich((5.0 - t) / 1.4);
      _porzellan(p, z, t, 0.7 * a, hoch: hoch);
      _moden(p, z, t + 0.004, 0.5 * a, [(2700 * hoch, 1, 0.05), (4400 * hoch, 0.5, 0.03)]);
    }
    b.mische(Probe.mono(p), 0, g: 0.6, lage: -0.95 + 0.1 * wer);
  }
  saalRedet(b, z, 0.4, 4.6, leute: 9, g: 0.5, an: 1.5);
  b.addiere(Raum.neu(1.6, vor: 0.014, dumpf: 0.5, samen: 4919).hall(b), 0.34);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Olli hat gefragt, ob er sich setzen darf, und niemand hat geantwortet. Also steht er. Zehn Stühle knarren nacheinander.
Bus _ollisteht(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false);
  for (var k = 0; k < 6; k++) {
    final q = Float64List(_n(0.8));
    _stuhlknarrt(q, z, 0.02, 0.4 + 0.2 * z.naechste(), 210 + 130 * z.naechste(), 0.3);
    b.mische(Probe.mono(q), _n(0.3 + 0.78 * k + 0.2 * z.naechste()), g: 0.6, lage: -0.8 + 0.32 * k);
  }
  final er = Float64List(_n(6.0));
  // Er verlagert das Gewicht. Das hört man bei achtundneunzig Kilo.
  for (final t in const [1.1, 3.6]) {
    _knarzt(er, z, t, 0.5, 26, 0.34, f: 260);
    _stoss(er, z, t + 0.42, 0.4, 0.02, Filter.tief(240));
  }
  _atmet(er, z, 4.6, 1.0, 0.24, 900, 480, ein: 0.25);
  b.mische(Probe.mono(er), 0);
  b.addiere(Raum.neu(1.6, vor: 0.014, dumpf: 0.5, samen: 4920).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Es ist noch frisch. Das ist das Traurigste, was man über ein Brot sagen kann.
Bus _brotkruste(KlangZufall z) {
  final p = Float64List(_n(1.8));
  for (final (t, a) in const [(0.03, 1.0), (0.62, 0.6)]) {
    for (var k = 0; k < 13; k++) {
      _stoss(p, z, t + 0.34 * math.pow(z.naechste(), 0.8), 0.5 * a * (0.3 + 0.7 * z.naechste()), 0.0014, Filter.band(1300 + 1700 * z.naechste(), q: 1.0));
    }
    _wusch(p, z, t, 0.4, 0.14 * a, Filter.band(700, q: 0.7), ein: 0.4);
  }
  _atmet(p, z, 1.1, 0.5, 0.06, 800, 500, ein: 0.3);
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.55, samen: 4921), hall: 0.2, nach: 0.5);
}

/// Sechs Uhr: Draußen knirscht der Streuwagen vorbei. Man hört ihn durch die Lichtschächte, und jemand im Schlaf seufzt „Endlich“.
Bus _streuwagen(KlangZufall z) {
  const lang = 7.2;
  final b = Bus(_n(lang), ring: false), p = Float64List(_n(lang)), salz = Filter.band(2700, q: 0.6), teller = Filter.band(1200, q: 1.0);
  double nah(double s) => math.exp(-math.pow((s - 3.2) / 1.5, 2));
  _diesel(p, z, 0, lang - 0.1, (s) => 0.2 + 0.3 * nah(s), (_) => 0.5);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen(), dreht = 0.6 + 0.4 * math.sin(zweiPi * 5.2 * s);
    p[i] = p[i] * (0.15 + 0.85 * nah(s)) + 0.34 * nah(s) * dreht * (salz.schritt(x * (z.naechste() < 0.3 ? 1.6 : 0.3)) + 0.4 * teller.schritt(x));
  }
  // Durch den Schacht kommt nur die Mitte.
  final schacht = [Filter.hoch(120), Filter.tief(1500), Filter.band(420, q: 1.6)];
  for (var i = 0; i < p.length; i++) {
    final x = schacht[1].schritt(schacht[0].schritt(p[i]));
    p[i] = (x + 0.8 * schacht[2].schritt(x)) * weich(i / _n(0.3)) * weich((p.length - i) / _n(1.4));
  }
  b
    ..mische(Probe.mono(p), 0, lage: 0.2)
    ..mische(murmeln(z, 0.6, 150), _n(4.9), g: 0.22, lage: -0.6)
    ..addiere(Raum.neu(1.8, vor: 0.02, dumpf: 0.55, samen: 4922).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 1.2);
}

// ---------- Gewölbe ----------

/// „Ich geh jetzt ins Bett.“ Jemand gähnt, der noch nie im Theater war und trotzdem die Hauptrolle bekommen hat.
Bus _grossgaehnt(KlangZufall z) {
  final p = Float64List(_n(3.0)), s = Schwinger(), rau = Wanderer(z, 22), form = [for (var k = 0; k < 3; k++) Filter.band(_vokale['a']![k].$1, q: 5.0)];
  _atmet(p, z, 0.02, 0.62, 0.5, 520, 1300, ein: 0.75);
  for (var i = 0; i < _n(1.9); i++) {
    final u = i / _n(1.9);
    if (i & 63 == 0) {
      // Von „A“ über „O“ nach „U“, und am Ende geht der Mund zu.
      final (von, bis, w) = u < 0.5 ? ('a', 'o', u / 0.5) : ('o', 'u', (u - 0.5) / 0.5);
      for (var k = 0; k < 3; k++) {
        form[k].stimme(Filter.band(0.86 * (_vokale[von]![k].$1 + (_vokale[bis]![k].$1 - _vokale[von]![k].$1) * w), q: 5.0));
      }
    }
    final ton = 96 + 74 * weich(u / 0.16) - 92 * weich((u - 0.14) / 0.86), x = s.saege(ton * (1 + 0.02 * rau.schritt())) + 0.24 * z.rauschen();
    p[_n(0.66) + i] += 0.7 * weich(u / 0.05) * math.pow(1 - u, 0.6) * (form[0].schritt(x) + 0.6 * form[1].schritt(x) + 0.3 * form[2].schritt(x));
  }
  for (final t in const [2.62, 2.8]) {
    _stoss(p, z, t, 0.16, 0.004, Filter.band(700, q: 1.0));
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.45, samen: 4923), hall: 0.42, nach: 1.3);
}

/// Das Feuer brennt inzwischen doch. Es tut so, als sei es immer schon so gewesen.
Bus _feuergeht(KlangZufall z) {
  final p = Float64List(_n(4.4)), wuff = Filter.tief(260), flamme = Filter.band(700, q: 0.5), zunge = Wanderer(z, 8);
  for (var i = 0; i < _n(4.2); i++) {
    final s = i / musikRate, x = z.rauschen(), an = weich((s - 0.3) / 0.35);
    p[i] += (0.9 * an * math.exp(-math.max(0, s - 0.6) / 0.4) * wuff.schritt(x) + 0.13 * an * (0.7 + 0.5 * zunge.schritt()) * flamme.schritt(x)) * weich((4.2 - s) / 1.3);
  }
  for (var t = 0.05; t < 4.0; t += 0.03 + 0.22 * math.pow(z.naechste(), 1.6)) {
    final a = (t < 0.4 ? 0.3 : 0.5) * math.pow(z.naechste(), 1.8) * weich((4.2 - t) / 1.0);
    _stoss(p, z, t, a, 0.0016, Filter.band(1500 + 2300 * z.naechste(), q: 0.9));
    if (a > 0.24) _moden(p, z, t, 0.3 * a, const [(410, 1, 0.03), (930, 0.6, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.012, dumpf: 0.55, samen: 4924), hall: 0.24, nach: 0.7);
}

/// Alle reden leise. Und jedes Mal, wenn du in die Nähe kommst, hören sie damit auf. [art] ist die Gruppe.
Bus _verstummt(KlangZufall z, int art) {
  final b = Bus(_n(2.8), ring: false);
  for (var k = 0; k < 4; k++) {
    // Der Letzte merkt es ein halbes Wort später.
    final ende = 1.25 + (k == 3 ? 0.42 : 0.12 * z.naechste()), f = const [118.0, 205.0, 142.0, 188.0][(k + art) % 4] * (0.94 + 0.12 * z.naechste());
    final m = murmeln(z, 2.6, f), q = Bus(_n(2.8), ring: false)..mische(m, 0);
    for (final spur in [q.l, q.r]) {
      for (var i = 0; i < spur.length; i++) {
        spur[i] *= weich(i / _n(0.1)) * weich((ende - i / musikRate) / 0.05);
      }
    }
    b.addiere(q, 0.5);
  }
  final p = Float64List(_n(2.6));
  switch (art) {
    case 0:
      _porzellan(p, z, 1.9, 0.24, hoch: 1.1);
    case 1:
      _wusch(p, z, 1.86, 0.4, 0.2, Filter.band(800, q: 0.7), ein: 0.4);
    default:
      final h = _hustet(z, 150, 0.4);
      for (var i = 0; i < h.length && _n(1.8) + i < p.length; i++) {
        p[_n(1.8) + i] += h[i];
      }
  }
  b
    ..mische(Probe.mono(p), 0, lage: const [-0.4, 0.1, 0.45][art])
    ..addiere(Raum.neu(1.8, vor: 0.016, dumpf: 0.5, samen: 4925 + art).hall(b), 0.34);
  return b..blende(ein: 0.001, aus: 0.7);
}

Bus _verstummt1(KlangZufall z) => _verstummt(z, 0);
Bus _verstummt2(KlangZufall z) => _verstummt(z, 1);
Bus _verstummt3(KlangZufall z) => _verstummt(z, 2);

/// Die Turmtür ist zu. Und dann reden alle auf einmal.
Bus _allereden(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false);
  saalRedet(b, z, 0.02, 4.6, leute: 40, g: 1.4, an: 0.5);
  b
    ..filtere([() => Filter.hoch(110)])
    ..addiere(Raum.neu(2.2, vor: 0.018, dumpf: 0.45, samen: 4928).hall(b), 0.4);
  return b..blende(ein: 0.02, aus: 1.4);
}

/// Es ist kalt geworden. Irgendwo stand gerade eine Tür offen.
Bus _zugluft(KlangZufall z) {
  final p = Float64List(_n(5.6)), rosa = RosaRauschen(z), ritze = Filter.band(610, q: 14), breit = Filter.band(300, q: 0.7), boe = Wanderer(z, 1.8);
  for (var i = 0; i < _n(5.4); i++) {
    final s = i / musikRate, h = math.pow(math.sin(math.pi * math.min(1, s / 5.4)), 1.4), x = rosa.schritt();
    if (i & 127 == 0) ritze.stimme(Filter.band(560 + 190 * h + 50 * boe.schritt(), q: 14));
    p[i] += h * (2.0 * ritze.schritt(x) + 0.9 * breit.schritt(x));
  }
  // Eine Kerze duckt sich, ein Blatt überlegt, ob es liegen bleibt.
  for (var k = 0; k < 9; k++) {
    _wusch(p, z, 1.7 + 0.11 * k, 0.08, 0.16, Filter.band(420, q: 0.8), ein: 0.4);
  }
  _knistert(p, z, 2.9, 0.5, 30, 0.14, hoch: 2600);
  return _raum(p, raum: Raum.neu(2.4, vor: 0.02, dumpf: 0.5, samen: 4929), hall: 0.42, nach: 1.3);
}

/// Sieben Spuren im Schnee, und eine davon gehört einem Fuchs. Er hat auch etwas dazu zu sagen, von weit hinten.
Bus _fuchsbellt(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, f, a) in const [(0.03, 760.0, 0.9), (0.44, 800.0, 1.0), (0.82, 740.0, 0.7)]) {
    _hundelaut(p, z, t, 0.2, a, (u) => f * (0.8 + 0.5 * math.sin(math.pi * math.min(1, 1.2 * u)) - 0.3 * u), rau: 1.0, mund: 1500, huelle: 0.6);
  }
  final dumpf = Filter.tief(2600);
  for (var i = 0; i < p.length; i++) {
    p[i] = dumpf.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.8, vor: 0.09, dumpf: 0.5, samen: 4930), hall: 0.7, nach: 1.6);
}

/// Um acht wird in Unterschartental ein Anrufbeantworter abgehört: Taste, Spule, und dann der Ton, nach dem man sprechen soll.
Bus _anrufbeantworter(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _klackt(p, z, 0.03, 0.9);
  _wusch(p, z, 0.1, 1.3, 0.12, Filter.band(980, q: 2.2), ein: 0.1);
  _klackt(p, z, 1.42, 0.6, f: 1.2);
  _wusch(p, z, 1.45, 1.8, 0.05, Filter.band(3000, q: 0.5), ein: 0.05);
  for (var i = 0; i < _n(0.8); i++) {
    final s = i / musikRate;
    p[_n(1.8) + i] += 0.3 * weich(s / 0.01) * weich((0.8 - s) / 0.01) * (math.sin(zweiPi * 1000 * s) + 0.12 * math.sin(zweiPi * 3000 * s));
  }
  final eng = [Filter.hoch(280), Filter.tief(3200)];
  for (var i = 0; i < p.length; i++) {
    p[i] = eng[1].schritt(eng[0].schritt(p[i]));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.01, dumpf: 0.6, samen: 4931), hall: 0.18, nach: 0.5);
}
