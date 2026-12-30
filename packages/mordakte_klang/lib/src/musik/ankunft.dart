part of 'geraeusche.dart';

// Wie jeder Fall anfängt: Man kommt irgendwo an, und zwar mit eigener Kraft. Eine Kutsche steckt im Moor, ein Zug hält, eine
// Seilbahn hängt voller Eis.

final Map<String, (Bus Function(int v), double)> _ankunft = {
  'ankunft_kutsche': (_ankunftKutsche, -19),
  'ankunft_lok': (_ankunftLok, -19.5),
  'ankunft_seilbahn': (_ankunftSeilbahn, -20),
  'ankunft_stuetze': (_ankunftStuetze, -20),
  'ankunft_neon': (_ankunftNeon, -25),
  'ankunft_party': (_ankunftParty, -23),
  'ankunft_bruecke': (_ankunftBruecke, -18.5),
};

/// Eine Blase, die aufsteigt und platzt: ein kurzer Ton, der nach oben rutscht.
void _moorblase(Float64List p, double ab, double a, double f, double dauer) {
  final n = _n(dauer), i0 = _n(ab);
  var ph = 0.0;
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final u = i / n;
    ph += f * (1 + 1.4 * u * u) / musikRate;
    p[i0 + i] += a * weich(u / 0.12) * math.pow(1 - u, 1.6) * math.sin(zweiPi * ph);
  }
}

/// Altes Holz unter Last: Es gibt ruckweise nach, erst langsam, dann schneller. [hoch] stimmt die Bohle.
void _knarren(Float64List p, KlangZufall z, double ab, double dauer, double a, {double hoch = 1, double von = 14, double bis = 46}) {
  var t = ab;
  while (t < ab + dauer) {
    final u = (t - ab) / dauer, g = a * math.sin(math.pi * math.pow(u, 0.7)) * (0.6 + 0.4 * z.naechste());
    _koerper(p, z, t, g, [(310 * hoch, 1, 0.03), (690 * hoch, 0.8, 0.024), (1240 * hoch, 0.5, 0.016), (2100 * hoch, 0.25, 0.01)], streu: 0.02);
    t += 1 / (von + (bis - von) * math.sin(math.pi * math.pow(u, 0.8))) * (0.85 + 0.3 * z.naechste());
  }
}

/// Die Kutsche im Moor. Zweimal hebt sie sich nur ein Stück und sinkt zurück, beim dritten Mal lässt das Moor mit einem
/// Schmatzen los, die Räder platschen und rollen auf festen Weg.
Bus _ankunftKutsche(int v) {
  final frei = v == 3, z = KlangZufall(10700 + v), p = Float64List(_n(frei ? 5.2 : 1.7));
  const los = 0.4;
  _knarren(p, z, 0.01, 0.5, 0.5, hoch: 0.8 + 0.06 * v, von: 16 + 3.0 * v, bis: 60);
  _knarren(p, z, 0.1, 0.36, 0.26, hoch: 1.5, von: 26, bis: 74);
  // Das Geschirr zieht an.
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, 0.02 + 0.065 * k + 0.03 * z.naechste(), 0.09, const [(2300, 1, 0.05), (3720, 0.7, 0.035), (5150, 0.4, 0.02)], streu: 0.08);
  }
  // Das Moor saugt.
  for (var i = 0, n = _n(los - 0.03), mund = Filter.band(300, q: 3.2), unten = Filter.tief(210), w = Wanderer(z, 9); i < n; i++) {
    if (i & 63 == 0) mund.stimme(Filter.band(240 + 620 * math.pow(i / n, 2) + 60 * w.schritt(), q: 3.2));
    final u = i / n, x = z.rauschen();
    p[_n(0.03) + i] += math.pow(u, 1.2) * (1.2 * mund.schritt(x) * (0.6 + 0.4 * math.sin(zweiPi * (3 + 5 * u) * u)) + 0.9 * unten.schritt(x));
  }
  for (var k = 0; k < 4 + v; k++) {
    _moorblase(p, 0.08 + (los - 0.12) * z.naechste(), 0.16 + 0.12 * z.naechste(), 150 + 210 * z.naechste(), 0.05 + 0.05 * z.naechste());
  }
  if (!frei) {
    // Nichts zu machen, sie sinkt zurück.
    _stoss(p, z, los + 0.05, 1.1, 0.06, [Filter.tief(260)], an: 0.03);
    _moorblase(p, los + 0.16, 0.34, 130 + 14.0 * v, 0.13);
    _moorblase(p, los + 0.38, 0.24, 175 + 20.0 * v, 0.1);
    _moorblase(p, los + 0.55, 0.15, 220, 0.08);
    _knarren(p, z, los + 0.08, 0.36, 0.14, hoch: 0.75, von: 10, bis: 20);
    return _raum(p, hall: 0.1, nach: 0.3, ziel: 0.78);
  }
  // Schmatz.
  _moorblase(p, los - 0.03, 1.1, 120, 0.12);
  _moorblase(p, los + 0.035, 0.7, 240, 0.07);
  _stoss(p, z, los, 1.7, 0.02, [Filter.band(780, q: 0.6)], an: 0.002);
  _stoss(p, z, los + 0.05, 1.3, 0.07, [Filter.tief(300)], an: 0.004);
  // Wasser fällt herunter, Räder rollen.
  for (var k = 0; k < 40; k++) {
    final t = los + 0.12 + 1.3 * math.pow(z.naechste(), 1.5);
    _moorblase(p, t, 0.13 * z.naechste(), 700 + 1500 * z.naechste(), 0.018 + 0.02 * z.naechste());
    _stoss(p, z, t, 0.22 * z.naechste(), 0.008, [Filter.band(1800 + 2000 * z.naechste(), q: 0.8)]);
  }
  final kies = Filter.band(1500, q: 0.5), rumpel = Filter.tief(150);
  for (var i = 0, n = _n(4.3); i < n; i++) {
    final s = i / musikRate, u = i / n, x = z.rauschen(), rad = 0.75 + 0.25 * math.sin(zweiPi * (1.1 + 0.4 * u) * s);
    p[_n(los + 0.35) + i] += weich(s / 0.8) * weich((1 - u) / 0.5) * rad * (0.15 * kies.schritt(x) + 1.0 * rumpel.schritt(x));
  }
  for (var k = 0; k < 18; k++) {
    final t = los + 0.5 + 0.19 * k + 0.02 * z.naechste(), g = 0.42 * weich((18 - k) / 8);
    // Hufe, die es jetzt eilig haben.
    _stoss(p, z, t, g, 0.012, [Filter.band(k.isEven ? 520 : 640, q: 1.0)]);
    _koerper(p, z, t, 0.6 * g, [(k.isEven ? 210 : 250, 1, 0.05), (820, 0.4, 0.02)]);
  }
  return _raum(p, hall: 0.1, nach: 0.4, ziel: 0.8);
}

/// Die Lokomotive kommt: Schlot für Schlot langsamer, die Bremsen singen, die Puffer schieben sich zusammen, dann seufzt sie.
Bus _ankunftLok(int v) {
  final z = KlangZufall(10740 + v), p = Float64List(_n(7.5));
  const halt = 4.6;
  final roll = Filter.tief(150), r = RosaRauschen(z);
  for (var i = 0; i < _n(halt); i++) {
    final s = i / musikRate, w = r.schritt(), fern = weich(s / 2.2);
    p[i] += 0.62 * fern * math.pow(1 - s / halt, 0.45) * roll.schritt(w);
  }
  // Die Auspuffschläge, die Pausen werden länger.
  var t = 0.12, pause = 0.2;
  while (t < halt - 0.25) {
    final nah = 0.25 + 0.75 * weich(t / 2.4), n = _n(math.min(0.26, pause * 0.75)), dampf = Filter.band(520 + 160 * nah, q: 0.5), zisch = Filter.band(2300, q: 0.5);
    for (var i = 0; i < n; i++) {
      final x = z.rauschen();
      p[_n(t) + i] += nah * weich(i / _n(0.012)) * math.exp(-i / (n * 0.34)) * (1.0 * dampf.schritt(x) + 0.22 * zisch.schritt(x));
    }
    t += pause;
    pause *= 1.115;
  }
  // Bremsen aus Gusseisen.
  final brems = Filter.band(1900, q: 9), w1 = Wanderer(z, 7);
  var ph = 0.0;
  for (var i = 0, n = _n(2.3); i < n; i++) {
    final u = i / n, f = 1730 - 380 * u + 22 * w1.schritt();
    ph += f / musikRate;
    p[_n(halt - 2.35) + i] += 0.085 * weich(u / 0.4) * weich((1 - u) / 0.07) * (math.sin(zweiPi * ph) + 0.35 * math.sin(zweiPi * ph * 1.5) + 0.8 * brems.schritt(z.rauschen()));
  }
  _stoss(p, z, halt, 0.9, 0.03, [Filter.tief(300)]);
  for (var k = 0; k < 6; k++) {
    _koerper(p, z, halt + 0.05 + 0.075 * k, 0.26 * math.pow(0.8, k), const [(92, 1, 0.2), (215, 0.7, 0.13), (640, 0.4, 0.09), (1480, 0.2, 0.05)], streu: 0.05);
  }
  // Der Seufzer, dann tickt das heiße Blech.
  final brust = Filter.band(430, q: 0.7), hell = Filter.band(2700, q: 0.45);
  for (var i = 0; i < _n(2.35); i++) {
    final s = i / musikRate, x = z.rauschen();
    p[_n(halt + 0.5) + i] += (0.42 * brust.schritt(x) + 0.24 * hell.schritt(x)) * weich(s / 0.3) * math.exp(-s / 0.75);
  }
  for (var k = 0; k < 7; k++) {
    _koerper(p, z, halt + 1.5 + 1.7 * z.naechste(), 0.05, const [(2950, 1, 0.05), (4700, 0.6, 0.03)], streu: 0.12);
  }
  return _raum(p, raum: () => Raum.neu(2.6, vor: 0.04, dumpf: 0.55, samen: 1071), hall: 0.32, nach: 1.35, ziel: 0.8);
}

/// Die Materialseilbahn ruckt an: Der Motor brummt hoch, das Seil spannt sich und wirft sein Eis ab, dann surrt die Rolle.
Bus _ankunftSeilbahn(int v) {
  final z = KlangZufall(10780 + v);
  const lang = 7.9;
  final p = Float64List(_n(lang)), s1 = Schwinger(0), s2 = Schwinger(0.4), rau = Wanderer(z, 13);
  final motor = Filter.tief(420), surr = Filter.band(1250, q: 2.2);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, an = weich(s / 1.6), h = weich(s / 0.25) * weich((lang - s) / 1.6), f = 31 + 43 * an + 0.7 * rau.schritt();
    p[i] += h * (0.24 * motor.schritt(s1.saege(f) + 0.7 * s2.saege(f * 2.01)) + 0.42 * an * surr.schritt(z.rauschen()) * (0.7 + 0.3 * math.sin(zweiPi * 6.3 * s)));
  }
  // Das Seil singt: eine lange Saite, tief gezupft, mit wanderndem Oberton.
  const seil = [(74.0, 1.0, 2.6), (149.0, 0.7, 2.2), (224.5, 0.5, 1.8), (451.0, 0.3, 1.2), (907.0, 0.16, 0.7), (1826.0, 0.08, 0.4)];
  _koerper(p, z, 0.5, 0.42, seil, streu: 0.002);
  _koerper(p, z, 1.05, 0.24, seil, streu: 0.004);
  _koerper(p, z, 5.7, 0.16, seil, streu: 0.004);
  // Eis springt ab und fällt.
  for (var k = 0; k < 64; k++) {
    final t = 0.5 + 6.0 * math.pow(z.naechste(), 1.7), g = 0.32 * z.naechste() * (1 - 0.1 * (t - 0.5));
    _korn(p, z, t, g, 2300, 7200, 0.03);
    _stoss(p, z, t, 0.7 * g, 0.002, [Filter.hoch(3800)]);
  }
  for (var k = 0; k < 9; k++) {
    final t = 1.1 + 0.68 * k + 0.3 * z.naechste();
    for (var j = 0; j < 7; j++) {
      _korn(p, z, t + 0.02 * j * (1 + z.naechste()), 0.13, 1700, 5200, 0.05);
    }
  }
  return _raum(p, raum: () => Raum.neu(1.8, vor: 0.06, dumpf: 0.35, samen: 1072), hall: 0.14, nach: 1.0, ziel: 0.76);
}

/// Die Stütze auf halbem Weg: zwei Rollen, ein Schwung, und der Kasten schaukelt nach.
Bus _ankunftStuetze(int v) {
  final z = KlangZufall(10790 + v);
  final p = Float64List(_n(2.4));
  for (final (t, a) in const [(0.02, 1.0), (0.24, 0.8)]) {
    _stoss(p, z, t, 1.2 * a, 0.02, [Filter.tief(500)]);
    _koerper(p, z, t, 0.55 * a, const [(138, 1, 0.24), (287, 0.7, 0.2), (770, 0.5, 0.14), (1630, 0.3, 0.09), (2890, 0.16, 0.06)]);
  }
  for (var k = 0; k < 26; k++) {
    _korn(p, z, 0.03 + 0.9 * math.pow(z.naechste(), 1.8), 0.22 * z.naechste(), 2300, 7200, 0.03);
  }
  _knarren(p, z, 0.5, 0.6, 0.24, hoch: 1.7, von: 24, bis: 50);
  _knarren(p, z, 1.35, 0.5, 0.15, hoch: 1.6, von: 24, bis: 44);
  return _raum(p, raum: () => Raum.neu(1.8, vor: 0.06, dumpf: 0.35, samen: 1072), hall: 0.16, nach: 0.8, ziel: 0.76);
}

/// Die Leuchtschrift surrt mit hundertzwanzig Hertz und fällt immer wieder aus. Beim zweiten Mal leuchtet sie nach dem Klopfen
/// einmal ganz, keine zwei Sekunden lang.
Bus _ankunftNeon(int v) {
  final z = KlangZufall(10820 + v), p = Float64List(_n(3.6));
  final an = <(double, double)>[];
  var t = 0.04;
  if (v == 2) {
    // Erst flackert es, dann steht der ganze Name.
    for (var k = 0; k < 4; k++) {
      an.add((0.02 + 0.09 * k, 0.065 + 0.09 * k));
    }
    an.add((0.37, 1.9));
  }
  while (v == 1 && t < 3.2) {
    final d = z.naechste() < 0.45 ? 0.03 + 0.05 * z.naechste() : 0.25 + 0.6 * z.naechste();
    an.add((t, math.min(3.45, t + d)));
    t += d + 0.03 + 0.12 * z.naechste();
  }
  final hell = Filter.band(3900, q: 0.8), bauch = Filter.band(480, q: 0.7);
  for (final (von, bis) in an) {
    final n = _n(bis - von);
    // Zünden: ein trockener Funke, dann steht der Ton.
    _stoss(p, z, von, 0.5, 0.0014, [Filter.hoch(2400)]);
    _koerper(p, z, von, 0.16, const [(1880, 1, 0.03), (3120, 0.6, 0.02)]);
    for (var i = 0; i < n; i++) {
      final s = von + i / musikRate, brumm = math.sin(zweiPi * 120 * s), x = brumm.abs() * 2 - 1.27;
      p[_n(von) + i] += weich(i / _n(0.004)) * weich((n - i) / _n(0.003)) * (0.2 * brumm + 0.4 * bauch.schritt(x) + 0.2 * hell.schritt(x * (0.7 + 0.6 * z.naechste())));
    }
  }
  if (v == 2) {
    _stoss(p, z, 1.9, 1.2, 0.004, [Filter.band(2600, q: 0.5)]);
    _stoss(p, z, 1.9, 0.6, 0.03, [Filter.tief(500)]);
    for (var k = 0; k < 16; k++) {
      _korn(p, z, 1.92 + 0.5 * math.pow(z.naechste(), 2), 0.16 * z.naechste(), 2800, 8200, 0.03);
    }
    // Das Glas kühlt ab.
    for (var k = 0; k < 4; k++) {
      _koerper(p, z, 2.45 + 0.24 * k, 0.05, const [(3350, 1, 0.06), (5480, 0.5, 0.04)], streu: 0.05);
    }
  }
  return _raum(p, hall: 0.08, nach: 0.3, ziel: 0.6);
}

/// Unter dem Turm wird gefeiert. Erst pfeift der Wind im Lichtschacht, dann geht es durch die Erde hinunter, und aus dem Gemurmel
/// werden Leute, Gläser und jemand, der zu laut lacht.
Bus _ankunftParty(int v) {
  const lang = 8.9;
  final z = KlangZufall(10860 + v), b = Bus(_n(lang), ring: false);
  saalRedet(b, z, 0.0, lang - 0.4, leute: 20, an: 0.4);
  saalLacht(b, z, 3.2, 1.6, leute: 7, g: 0.9);
  saalLacht(b, z, 6.3, 1.2, leute: 4, g: 0.6);
  // Teller, Gabeln und ein Glas.
  final tisch = Float64List(b.n);
  for (var k = 0; k < 15; k++) {
    final t = 1.2 + 6.4 * z.naechste(), f = 2100 + 2600 * z.naechste();
    _koerper(tisch, z, t, 0.05 + 0.06 * z.naechste(), [(f, 1, 0.16), (f * 1.63, 0.6, 0.1), (f * 2.4, 0.3, 0.06)], streu: 0.02);
  }
  b.mische(Probe.mono(tisch), 0, lage: 0.2);
  // Von oben hört man nur, was tief ist: Der Weg hinunter dauert von anderthalb bis gut vier Sekunden.
  for (final ohr in [b.l, b.r]) {
    final f1 = Filter.tief(240), f2 = Filter.tief(240);
    for (var i = 0; i < ohr.length; i++) {
      final s = i / musikRate, u = weich((s - 1.5) / 2.6);
      if (i & 127 == 0) {
        final f = (240 * math.pow(36, u)).toDouble();
        f1.stimme(Filter.tief(f));
        f2.stimme(Filter.tief(f));
      }
      ohr[i] = f2.schritt(f1.schritt(ohr[i])) * (0.55 + 0.45 * u) * weich(s / 0.5) * weich((lang - s) / 3.2);
    }
  }
  b.addiere(Raum.neu(1.2, vor: 0.012, dumpf: 0.5, samen: 1073).hall(b), 0.22);
  return _fertig(b, 0.78, aus: 0.8);
}

/// Ein Triebwagen fährt über den Bahndamm. Man geht darauf zu: Die Brücke dröhnt, Achse für Achse schlägt es über den Kopf, von links
/// nach rechts, und ist schon wieder weg.
Bus _ankunftBruecke(int v) {
  final z = KlangZufall(10900 + v), n = _n(4.2), b = Bus(n + _n(1.4), ring: false);
  final roll = Float64List(n), r = RosaRauschen(z), dumpf = Filter.tief(110), wand = Filter.band(330, q: 0.6), hell = Filter.band(1700, q: 0.5);
  double da(double s) => weich((s - 0.05) / 1.1) * weich((3.7 - s) / 1.4);
  for (var i = 0; i < n; i++) {
    final s = i / musikRate, w = r.schritt(), g = da(s);
    roll[i] = g * (1.25 * dumpf.schritt(w) + 0.5 * g * wand.schritt(w) + 0.2 * g * g * hell.schritt(w));
  }
  b.mische(Probe.mono(roll), 0);
  // Drei Wagen, jeder mit zwei Drehgestellen, und die Schienen haben auf der Brücke einen Stoß mehr.
  for (var k = 0; k < 6; k++) {
    for (final d in const [0.0, 0.1, 0.24, 0.34]) {
      final t = 0.35 + 0.5 * k + d, g = da(t);
      if (g < 0.05) continue;
      final q = Float64List(_n(0.5));
      _stoss(q, z, 0.002, 0.95 * g, 0.016, [Filter.tief(620)]);
      _koerper(q, z, 0.002, 0.5 * g, const [(64, 1, 0.24), (131, 0.8, 0.18), (366, 0.5, 0.1), (910, 0.24, 0.06), (2140, 0.1, 0.03)], streu: 0.03);
      b.mische(Probe.mono(q), _n(t), lage: (-0.7 + 1.4 * (t - 0.35) / 2.9).clamp(-0.75, 0.75));
    }
  }
  b.addiere(Raum.neu(2.2, vor: 0.012, dumpf: 0.6, samen: 1074).hall(b), 0.3);
  return _fertig(b, 0.82, aus: 1.1);
}
