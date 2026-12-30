part of 'atmosphaeren.dart';

// Letzter Tanz 1764: ein Palazzo, der mit den Füßen im Wasser steht. Alles hier ist gerechnet.

/// Eine kleine Welle kommt an einer Steinstufe an: erst der Schwapp, dann läuft sie zurück und nimmt ein paar Blasen mit.
void _anDerStufe(Bus b, KlangZufall z, double t, double g, double lage, {double gross = 1}) {
  b.mische(_wisch(z, 0.7 * gross, Filter.band((520 + 260 * z.naechste()) / gross, q: 0.8), ein: 0.09 * gross, tau: 0.11 * gross), _n(t), g: g, lage: lage);
  b.mische(_wisch(z, 1.1 * gross, Filter.band(1500 + 700 * z.naechste(), q: 0.7), ein: 0.35 * gross, tau: 0.2 * gross), _n(t + 0.24 * gross), g: 0.3 * g, lage: 0.7 * lage);
  for (var k = 0; k < 2 + (3 * z.naechste()).floor(); k++) {
    b.mische(_pfuetze(z), _n(t + 0.1 + 0.7 * gross * z.naechste()), g: 0.4 * g, lage: lage);
  }
}

/// Ein leerer Bootsbauch stößt an einen Pfahl. Er meint es nicht böse.
void _bootAnPfahl(Bus b, KlangZufall z, double t, double g, double lage) {
  final f = 84 + 26 * z.naechste();
  for (final (ab, a) in [(0.0, 1.0), (0.34 + 0.1 * z.naechste(), 0.45)]) {
    b.mische(_schlag(0.7, [(f, 0.9, 0.24), (f * 1.83, 0.55, 0.16), (f * 3.1, 0.3, 0.09), (f * 5.6, 0.12, 0.04)]), _n(t + ab), g: g * a, lage: lage);
  }
}

/// Drüben über dem Kanal feiert die halbe Stadt. Man hört, dass gelacht wird, aber nicht, worüber.
Bus _drueben(int n, KlangZufall z, double dauer, {required int leute, required double g, required double dumpf}) {
  final b = Bus(n);
  saalRedet(b, z, 0.2, dauer - 0.4, leute: leute, g: g);
  for (final t in _zeiten(z, 1.5, dauer - 4, dauer / 4.5, streuung: 0.6)) {
    b.mische(gelaechter(z, 190 + 170 * z.naechste(), 4 + (4 * z.naechste()).floor()), _n(t), g: 0.12 * g, lage: 0.8 * z.rauschen());
  }
  b.filtere([() => Filter.tief(dumpf), () => Filter.hoch(160)]);
  return b;
}

/// Abends im Haus: Unter dem Fußboden atmet das Wasser, vier Dutzend Kerzen brennen, und irgendwo gibt ein Balken nach.
Bus atmoPalazzo() {
  const dauer = 46.0;
  final n = _n(dauer), z = KlangZufall(1764), atem = RingKurve(z, n, 9), kerzen = RingKurve(z, n, 23);
  final b = _bett(n, z, [() => Filter.tief(230), () => Filter.hoch(44)], gleich: 0.5, huelle: (i) => 0.30 * (0.55 + 0.6 * atem.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(3600, q: 0.6)], gleich: 0.2, rosa: false, huelle: (i) => 0.012 * math.pow(kerzen.bei(i), 2)));
  // Das Wasser unten in der Halle, durch zwei Stockwerke Stein.
  final unten = Bus(n);
  for (final t in _zeiten(z, 0.4, dauer - 2.4, 2.9, streuung: 0.6)) {
    _anDerStufe(unten, z, t, 0.20 + 0.12 * z.naechste(), 0.6 * z.rauschen(), gross: 1.3);
  }
  for (final (t, lage) in const [(9.2, -0.5), (31.6, 0.55)]) {
    _bootAnPfahl(unten, z, t, 0.22, lage);
  }
  unten.filtere([() => Filter.tief(760)]);
  b.addiere(unten, 0.9);
  // Holz, Kerzenwachs und ein Vorhang, der sich an ein Fenster lehnt.
  final haus = Bus(n);
  for (final (t, f, lage) in const [(6.4, 212.0, 0.6), (19.1, 168.0, -0.65), (38.7, 244.0, 0.3)]) {
    haus.mische(_knarren(z, 0.7 + 0.5 * z.naechste(), f), _n(t), g: 0.10, lage: lage);
  }
  for (final (t, lage) in const [(14.0, -0.3), (27.3, 0.45), (42.6, -0.6)]) {
    haus.mische(_wisch(z, 1.5, Filter.band(1300, q: 0.6), ein: 0.6, tau: 0.3), _n(t), g: 0.022, lage: lage);
  }
  for (final t in _zeiten(z, 1, dauer - 1, 4.2, streuung: 0.8)) {
    haus.mische(_schlag(0.05, [(3100 + 900 * z.naechste(), 0.5, 0.012), (1450, 0.3, 0.02)]), _n(t), g: 0.035 * z.naechste(), lage: 0.8 * z.rauschen());
  }
  haus.addiere(_drueben(n, z, dauer, leute: 14, g: 0.16, dumpf: 620));
  final saal = Raum.neu(1.7, vor: 0.026, dumpf: 0.62, samen: 1765);
  b
    ..addiere(haus, 0.8)
    ..addiere(saal.hall(haus), 0.5)
    ..addiere(saal.hall(unten), 0.35);
  return _fertig(b, -38);
}

/// Am Wasser: der Steg, der Hof, die Halle mit den Gondeln. Seile, Pfähle, Wellen und eine Stadt, die nicht schlafen will.
Bus atmoKanal() {
  const dauer = 44.0;
  final n = _n(dauer), z = KlangZufall(1766), wind = RingKurve(z, n, 7), zug = RingKurve(z, n, 19);
  final b = _bett(n, z, [() => Filter.band(480, q: 0.4), () => Filter.hoch(70)], gleich: 0.25, huelle: (i) => 0.12 * (0.5 + 0.7 * wind.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(2100, q: 0.5)], gleich: 0.15, huelle: (i) => 0.02 * math.pow(zug.bei(i), 1.7)));
  final nah = Bus(n), weit = Bus(n);
  for (final t in _zeiten(z, 0.3, dauer - 2, 1.5, streuung: 0.65)) {
    _anDerStufe(nah, z, t, 0.10 + 0.09 * z.naechste(), 0.85 * z.rauschen());
  }
  for (final t in _zeiten(z, 3, dauer - 3, 8.5, streuung: 0.45)) {
    _bootAnPfahl(nah, z, t, 0.16 + 0.08 * z.naechste(), 0.7 * z.rauschen());
  }
  // Die Seile der Gondeln: Sie ziehen an, überlegen es sich und geben nach.
  for (final (t, f, lage) in const [(5.1, 326.0, 0.5), (16.8, 291.0, -0.6), (29.4, 340.0, 0.65), (40.2, 305.0, -0.4)]) {
    nah.mische(_knarren(z, 1.1, f), _n(t), g: 0.06, lage: lage);
  }
  // Jemand rudert weit draußen vorbei, sechs Schläge lang.
  for (var k = 0; k < 6; k++) {
    weit.mische(_wisch(z, 0.9, Filter.band(620, q: 0.9), ein: 0.22, tau: 0.16), _n(20.4 + 2.1 * k), g: 0.10 * math.sin(math.pi * (k + 0.6) / 6.2), lage: 0.9 - 0.3 * k);
    weit.mische(_schlag(0.2, const [(410, 0.5, 0.05), (690, 0.2, 0.03)]), _n(21.2 + 2.1 * k), g: 0.05 * math.sin(math.pi * (k + 0.6) / 6.2), lage: 0.9 - 0.3 * k);
  }
  weit.addiere(_drueben(n, z, dauer, leute: 26, g: 0.34, dumpf: 1500));
  final gasse = Raum.neu(1.9, vor: 0.05, dumpf: 0.6, samen: 1767);
  b
    ..addiere(nah)
    ..addiere(weit, 0.6)
    ..addiere(gasse.hall(nah), 0.18)
    ..addiere(gasse.hall(weit), 0.6);
  return _fertig(b, -35);
}

/// Spät am Abend: Das Wasser steht auf der dritten Stufe. Es ist jetzt im Haus und schiebt eine Kiste gegen die Wand.
Bus atmoHochwasser() {
  const dauer = 46.0;
  final n = _n(dauer), z = KlangZufall(1768), atem = RingKurve(z, n, 11), sog = RingKurve(z, n, 17);
  final b = _bett(n, z, [() => Filter.tief(260), () => Filter.hoch(40)], gleich: 0.5, huelle: (i) => 0.38 * (0.5 + 0.7 * atem.bei(i)))
    ..addiere(_bett(n, z, [() => Filter.band(900, q: 0.5)], gleich: 0.2, huelle: (i) => 0.06 * math.pow(sog.bei(i), 1.6)));
  final halle = Bus(n);
  for (final t in _zeiten(z, 0.3, dauer - 2.6, 1.55, streuung: 0.6)) {
    _anDerStufe(halle, z, t, 0.17 + 0.13 * z.naechste(), 0.8 * z.rauschen(), gross: 1.1 + 0.4 * z.naechste());
  }
  _tropfen(halle, z, jeSekunde: 1.2, fMin: 700, fMax: 1900, staerke: 0.05, t60: 0.05);
  // Die Kiste mit den Tanzschuhen ist auf Reisen.
  for (final (t, lage) in const [(7.7, 0.35), (12.9, 0.45), (25.2, 0.3), (36.4, 0.5)]) {
    _bootAnPfahl(halle, z, t, 0.20, lage);
  }
  for (final (t, f, lage) in const [(10.3, 141.0, -0.5), (21.8, 187.0, 0.6), (33.0, 128.0, -0.2), (43.0, 206.0, 0.4)]) {
    halle.mische(_knarren(z, 1.0 + 0.6 * z.naechste(), f), _n(t), g: 0.12, lage: lage);
  }
  halle.filtere([() => Filter.tief(1500)]);
  final stein = Raum.neu(2.2, vor: 0.03, dumpf: 0.55, samen: 1769);
  b
    ..addiere(halle, 0.85)
    ..addiere(stein.hall(halle), 0.6);
  return _fertig(b, -36);
}

/// Die große Spieluhr hat ihre zwanzig Minuten gespielt. Jetzt setzt sich das Werk, tickt zu sich selbst, und ab und zu zupft die Walze noch an einem Zahn.
Bus quelleWalze() {
  final n = _n(24), z = KlangZufall(4711), b = Bus(n);
  for (var k = 0; k < 36; k++) {
    final t = 0.12 + k * 24 / 36 + (k.isOdd ? 0.045 : 0.0), a = k.isEven ? 1.0 : 0.62;
    b.mische(_schlag(0.09, [(1730, 0.5, 0.018), (3480, 0.35, 0.010), (640, 0.3, 0.03)]), _n(t), g: 0.12 * a);
  }
  // Zähne aus dem Kamm, einzeln, in g-Moll.
  for (final (t, f, a) in const [(3.4, 1174.66, 0.8), (3.75, 932.33, 0.5), (9.9, 783.99, 0.7), (15.2, 1396.91, 0.55), (15.5, 1174.66, 0.7), (15.95, 932.33, 0.45), (21.1, 1479.98, 0.5)]) {
    b.mische(_schlag(1.9, [(f, 0.8, 1.3), (f * 2.0, 0.12, 0.5), (f * 5.9, 0.10, 0.06), (f * 0.5, 0.08, 0.5)]), _n(t), g: 0.16 * a);
  }
  // Feder und Holzkasten.
  for (final t in const [7.1, 18.6]) {
    b.mische(_knarren(z, 0.4, 420), _n(t), g: 0.07);
  }
  b.addiere(Raum.neu(1.2, vor: 0.02, dumpf: 0.5, samen: 4712).hall(b), 0.5);
  return _inMono(b, -33);
}

/// Ein Pfau. Er schüttelt hundertfünfzig Federn, pickt einen Krümel auf und findet, das müsse reichen.
Bus quellePfau() {
  final n = _n(28), z = KlangZufall(4721), b = Bus(n);
  // Das Rad: Die Kiele schlagen gegeneinander wie sehr feiner Regen, der einen Takt hat.
  for (final (ab, lang, g) in const [(1.2, 2.6, 0.30), (13.8, 3.4, 0.36), (17.6, 1.2, 0.20)]) {
    for (var t = 0.0; t < lang; t += 1 / 25) {
      final auf = math.sin(math.pi * math.min(1, t / lang));
      b.mische(_wisch(z, 0.035, Filter.band(3300 + 1500 * z.naechste(), q: 0.9), ein: 0.003, tau: 0.007), _n(ab + t + 0.006 * z.naechste()), g: g * auf * (0.6 + 0.4 * z.naechste()));
      if (z.naechste() < 0.4) b.mische(_schlag(0.03, [(2300 + 1300 * z.naechste(), 0.5, 0.008)]), _n(ab + t), g: 0.28 * g * auf);
    }
    b.mische(_wisch(z, lang, Filter.band(1500, q: 0.5), ein: 0.5 * lang, tau: 0.2 * lang), _n(ab), g: 0.018);
  }
  // Picken und Schritte auf Stein.
  for (final t in const [6.1, 6.42, 6.98, 9.7, 21.4, 21.66, 22.3, 22.52]) {
    b.mische(_schlag(0.06, [(2100 + 400 * z.naechste(), 0.6, 0.012), (980, 0.35, 0.02)]), _n(t), g: 0.14);
  }
  for (final t in const [7.9, 8.5, 9.1, 19.6, 20.1, 20.7]) {
    b.mische(_wisch(z, 0.09, Filter.band(1700, q: 0.8), ein: 0.01, tau: 0.02), _n(t), g: 0.06);
  }
  // Und ein tiefes „Uhk“, halb Selbstgespräch, halb Beschwerde.
  for (final (t, f) in const [(4.7, 208.0), (5.0, 196.0), (11.2, 214.0), (25.0, 202.0), (25.35, 188.0)]) {
    b.mische(_uhk(z, f), _n(t), g: 0.17);
  }
  return _inMono(b, -32);
}

/// Ein kurzer Kehllaut: Sägezahn durch zwei Formanten.
Probe _uhk(KlangZufall z, double f0) {
  final p = Float64List(_n(0.19)), a = Filter.band(560, q: 2.4), c = Filter.band(1250, q: 3);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    ph += f0 * (1 + 0.16 * math.sin(math.pi * u) + 0.03 * z.rauschen()) / musikRate;
    final s = 2 * (ph - ph.floorToDouble()) - 1 + 0.2 * z.rauschen();
    p[i] = (a.schritt(s) + 0.5 * c.schritt(s)) * weich(u / 0.12) * weich((1 - u) / 0.45);
  }
  return Probe.mono(p);
}

/// Eine Gondel an der Leine: Der Bauch gluckst, das Seil zieht, das Holz nickt.
Bus quelleGondel() {
  final n = _n(22), z = KlangZufall(4731), b = Bus(n);
  for (final t in _zeiten(z, 0.2, 21, 1.15, streuung: 0.6)) {
    b.mische(_wisch(z, 0.5, Filter.band(420 + 260 * z.naechste(), q: 1.1), ein: 0.08, tau: 0.10), _n(t), g: 0.20 + 0.14 * z.naechste());
    for (var k = 0; k < 2; k++) {
      b.mische(_pfuetze(z), _n(t + 0.06 + 0.4 * z.naechste()), g: 0.16);
    }
  }
  for (final t in const [2.6, 8.9, 13.3, 19.2]) {
    _bootAnPfahl(b, z, t, 0.24, 0);
  }
  for (final (t, f) in const [(5.0, 318.0), (11.0, 296.0), (16.4, 331.0)]) {
    b.mische(_knarren(z, 0.9, f), _n(t), g: 0.09);
  }
  return _inMono(b, -31);
}

/// Das Wassertor: ein Gitter, durch das der Kanal hereinschaut. Er zieht sich zurück, er kommt wieder, er hat Zeit.
Bus quelleWassertor() {
  final n = _n(26), z = KlangZufall(4741);
  final b = _bett(n, z, [() => Filter.band(560, q: 0.6)], gleich: 1, huelle: (i) => 0.09 * math.pow(0.5 + 0.5 * math.sin(zweiPi * i / musikRate / 6.5), 1.3));
  for (final t in _zeiten(z, 0.2, 24.6, 0.95, streuung: 0.7)) {
    _anDerStufe(b, z, t, 0.15 + 0.10 * z.naechste(), 0);
  }
  // Das Gitter hängt ein wenig schief in seinen Angeln.
  for (final (t, a) in const [(4.2, 1.0), (4.5, 0.5), (12.6, 0.8), (20.1, 1.0), (20.55, 0.4)]) {
    b.mische(_schlag(1.1, [(311, 0.5, 0.5), (742, 0.35, 0.4), (1318, 0.2, 0.25), (2210, 0.1, 0.12)]), _n(t), g: 0.10 * a);
  }
  b.mische(_knarren(z, 1.2, 470), _n(16.0), g: 0.05);
  _tropfen(b, z, jeSekunde: 0.9, fMin: 900, fMax: 2300, staerke: 0.05, t60: 0.045);
  return _inMono(b, -31);
}
