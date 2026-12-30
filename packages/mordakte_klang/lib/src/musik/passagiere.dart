part of 'geraeusche.dart';

// „Blinde Passagiere“: Was auf der Kormoran klappert, tutet und ins Wasser fällt. Nichts davon soll jemanden
// erschrecken, der gerade nachdenkt, auch der Schreck nicht.

final Map<String, (Bus Function(int v), double)> _passagiere = {
  'pass_ablegen': (_passHorn, -17),
  'pass_ankommen': ((v) => _passHorn(2), -17),
  'pass_knips': (_passKnips, -19),
  'pass_schreck': (_passSchreck, -18.5),
  'pass_anker': (_passAnker, -20),
  'pass_ruder': (_passRuder, -21),
  'pass_kartoffel': (_passKartoffel, -20.5),
  'pass_sturm': (_passSturm, -19),
  'pass_licht_aus': (_passLichtAus, -20),
  'pass_licht_an': (_passLichtAn, -22),
};

Raum _seeluft() => Raum.neu(1.9, vor: 0.09, dumpf: 0.7, samen: 921);
Raum _speisesaal() => Raum.neu(0.9, vor: 0.012, dumpf: 0.55, samen: 922);

/// Teller an Teller.
void _porzellan(Float64List p, KlangZufall z, double ab, double a, {double hoch = 1}) {
  final f = (1500 + 1100 * z.naechste()) * hoch;
  _stoss(p, z, ab, 0.24 * a, 0.0009, [Filter.hoch(2300)]);
  for (final (r, k, t) in const [(0.5, 0.35, 0.05), (1.0, 0.6, 0.13), (1.63, 0.45, 0.08), (2.72, 0.24, 0.05), (4.1, 0.1, 0.03)]) {
    if (f * r < 14000) mode(p, f * r * (1 + 0.02 * z.rauschen()), 0.4 * a * k, t, ab: _n(ab), phase: 0.4 * z.naechste());
  }
}

/// Eine Blase, die an die Oberfläche kommt.
void _blase(Float64List p, KlangZufall z, double ab, double a, double f) {
  var ph = 0.0;
  for (var i = 0; i < _n(0.12) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate;
    ph += zweiPi * f * (1 + 9 * s) / musikRate;
    p[_n(ab) + i] += a * math.sin(ph) * weich(s / 0.002) * math.exp(-s / 0.024);
  }
}

/// Das Horn der Kormoran. Zum Ablegen sagt es einen langen Satz, zum Ankommen drei kurze.
Bus _passHorn(int v) {
  final z = KlangZufall(9100 + v);
  final toene = v.isOdd ? const [(0.05, 1.55)] : const [(0.04, 0.34), (0.56, 0.34), (1.08, 0.7)];
  final p = Float64List(_n(2.3));
  for (final (ab, dauer) in toene) {
    // Dreiklang aus drei Pfeifen, die nicht ganz zusammen einsetzen.
    for (final (f, spaet, a) in const [(110.0, 0.0, 1.0), (164.8, 0.03, 0.8), (220.6, 0.055, 0.55)]) {
      final s1 = Schwinger(z.naechste()), s2 = Schwinger(z.naechste()), dumpf = Filter.tief(math.min(2300, 8 * f)), brust = Filter.band(3.1 * f, q: 1.1), dampf = Filter.band(2600, q: 0.6);
      for (var i = 0; i < _n(dauer + 0.32); i++) {
        final s = i / musikRate - spaet, j = _n(ab) + i;
        if (s < 0 || j >= p.length) continue;
        final u = f * (0.955 + 0.045 * weich(s / 0.2)) * (1 - 0.045 * weich((s - dauer) / 0.25)), x = s1.saege(u) + 0.7 * s2.saege(u * 1.003);
        p[j] += 0.3 * a * weich(s / 0.07) * weich((dauer + 0.22 - s) / 0.22) * (dumpf.schritt(x) + 0.6 * brust.schritt(x) + 0.07 * dampf.schritt(z.rauschen()));
      }
    }
  }
  return _raum(p, raum: _seeluft, hall: 0.34, nach: 1.1, ziel: 0.8);
}

/// Karte in Ordnung: Die Zange beißt zu, ein kleines rundes Papier fällt auf das Tischtuch.
Bus _passKnips(int v) {
  final z = KlangZufall(9110 + v), p = Float64List(_n(0.42));
  _papier(p, z, 0.0, 0.07, a: 0.16, knitter: 0.5);
  final t = 0.085 + 0.01 * v;
  _stoss(p, z, t, 0.35, 0.0012, [Filter.hoch(1900)]);
  _koerper(p, z, t, 0.3, const [(1420, 1, 0.022), (2870, 0.7, 0.018), (4650, 0.4, 0.012), (520, 0.5, 0.02)], streu: 0.04);
  _stoss(p, z, t + 0.03, 0.9, 0.0018, [Filter.band(2400, q: 0.7)]);
  _koerper(p, z, t + 0.03, 0.62, const [(960, 1, 0.03), (1910, 0.8, 0.024), (3340, 0.5, 0.016), (212, 0.6, 0.04)], streu: 0.04);
  // Die Feder drückt die Griffe wieder auseinander.
  mode(p, 3120 + 90.0 * v, 0.07, 0.11, ab: _n(t + 0.09));
  _korn(p, z, t + 0.19, 0.05, 2400, 4600, 0.008);
  _korn(p, z, t + 0.235, 0.025, 2400, 4600, 0.007);
  return _raum(p, raum: _speisesaal, hall: 0.1, nach: 0.2, ziel: 0.8);
}

/// Keine Karte! Ein Fagott rutscht aus, eine Gabel fällt, und jemand hat plötzlich sehr viel mit der Serviette zu tun.
Bus _passSchreck(int v) {
  final z = KlangZufall(9120 + v), p = Float64List(_n(1.5));
  final (f, tief) = v.isOdd ? (174.6, 0.5) : (155.6, 0.53);
  final s1 = Schwinger(z.naechste()), rohr = Filter.band(460, q: 2.2), nase = Filter.band(1150, q: 2.6), weg = Filter.tief(2600);
  // Kurz zögern, dann hinunter und mit einem Kiekser wieder ein Stück hinauf.
  double lage(double s) => s < 0.11 ? 1.0 : (s < 0.17 ? 0.0 : (s < 0.62 ? 1.12 - (1.12 - tief) * math.pow((s - 0.17) / 0.45, 0.75) : tief * (1 + 0.32 * weich((s - 0.62) / 0.05))));
  for (var i = 0; i < _n(0.78); i++) {
    final s = i / musikRate, l = lage(s);
    if (l == 0) continue;
    final wackelt = 1 + 0.018 * math.sin(zweiPi * 7.5 * s) * weich((s - 0.3) / 0.2), x = s1.saege(f * l * wackelt);
    final h = s < 0.11 ? weich(s / 0.012) * weich((0.11 - s) / 0.02) : weich((s - 0.17) / 0.014) * weich((0.76 - s) / 0.05);
    p[i] += 0.55 * h * weg.schritt(rohr.schritt(x) + 0.8 * nase.schritt(x) + 0.12 * x);
  }
  // Die Zupfer sagen, was sie davon halten.
  for (final (t, n) in [(0.0, f * 2), (0.17, f * 2.24), (0.80, f * 1.0)]) {
    _stoss(p, z, t, 0.12, 0.002, [Filter.band(900, q: 0.8)]);
    for (final (r, a, d) in const [(1.0, 1.0, 0.16), (2.0, 0.45, 0.1), (3.0, 0.22, 0.07), (4.02, 0.1, 0.05)]) {
      mode(p, n * r, 0.24 * a, d, ab: _n(t));
    }
  }
  // Die Gabel springt zweimal.
  for (final (t, a) in const [(0.72, 0.5), (0.87, 0.28), (0.955, 0.16), (1.0, 0.1)]) {
    _stoss(p, z, t, 0.25 * a, 0.0008, [Filter.hoch(3000)]);
    _koerper(p, z, t, 0.42 * a, const [(2380, 1, 0.2), (3910, 0.7, 0.16), (6240, 0.45, 0.1), (9100, 0.2, 0.05)], streu: 0.02);
  }
  return _raum(p, raum: _speisesaal, hall: 0.18, nach: 0.4, ziel: 0.8);
}

/// Ein Anker weniger: Die Kette rasselt durch die Klüse, und es macht Platsch.
Bus _passAnker(int v) {
  final z = KlangZufall(9130 + v), p = Float64List(_n(1.7));
  var t = 0.02, schritt = 0.085;
  while (t < 0.72) {
    final a = 0.55 + 0.4 * z.naechste();
    _stoss(p, z, t, 0.3 * a, 0.0016, [Filter.band(1700, q: 0.7)]);
    _koerper(p, z, t, 0.36 * a, const [(640, 1, 0.05), (1130, 0.8, 0.045), (1870, 0.6, 0.035), (3150, 0.35, 0.022), (240, 0.5, 0.06)], streu: 0.09);
    schritt = math.max(0.03, schritt * 0.9);
    t += schritt * (0.85 + 0.3 * z.naechste());
  }
  _stoss(p, z, 0.86, 0.9, 0.03, [Filter.tief(520)], an: 0.006);
  _stoss(p, z, 0.87, 0.5, 0.16, [Filter.band(1500, q: 0.5)], an: 0.03, rosa: true);
  _stoss(p, z, 1.0, 0.16, 0.2, [Filter.hoch(2600)], an: 0.06);
  for (var k = 0; k < 9; k++) {
    _blase(p, z, 0.98 + 0.5 * z.naechste(), 0.16 * (1 - 0.06 * k), 260 + 620 * z.naechste());
  }
  return _raum(p, raum: _seeluft, hall: 0.12, nach: 0.5, ziel: 0.8);
}

/// Neuer Kurs: Das Steuerrad läuft durch die Hand, das Tau zieht nach, eine Welle merkt es.
Bus _passRuder(int v) {
  final z = KlangZufall(9140 + v), p = Float64List(_n(1.35)), lang = 0.62 + 0.08 * v;
  // Speichen, erst schnell, dann langsamer.
  for (var k = 0; k < 7; k++) {
    final t = 0.03 + lang * math.pow(k / 7, 1.35);
    _stoss(p, z, t, 0.2, 0.004, [Filter.band(1100, q: 0.7)]);
    _koerper(p, z, t, 0.4 * (1 - 0.05 * k), const [(288, 1, 0.05), (612, 0.7, 0.036), (1240, 0.35, 0.02), (2300, 0.14, 0.01)], streu: 0.06);
  }
  _angel(p, z, 0.1, lang + 0.1, 0.13, 64, 24, [(214, 1, 0.022), (498, 0.6, 0.015), (890, 0.3, 0.01)]);
  _stoss(p, z, lang + 0.06, 0.3, 0.02, [Filter.tief(380)], an: 0.004);
  _stoss(p, z, 0.35, 0.22, 0.3, [Filter.band(900, q: 0.45)], an: 0.3, rosa: true);
  return _raum(p, raum: _seeluft, hall: 0.07, nach: 0.35, ziel: 0.66);
}

/// Eine Kartoffel fällt in den Topf. Danach überlegt der Deckel noch kurz.
Bus _passKartoffel(int v) {
  final z = KlangZufall(9150 + v), p = Float64List(_n(1.0)), topf = const [410.0, 366.0, 452.0][v % 3];
  _stoss(p, z, 0.01, 0.7, 0.012, [Filter.tief(700)], an: 0.002);
  _stoss(p, z, 0.018, 0.34, 0.05, [Filter.band(1900, q: 0.6)], an: 0.008);
  _blase(p, z, 0.035, 0.5, 330 + 40.0 * v);
  _blase(p, z, 0.12, 0.24, 520 + 60.0 * v);
  _blase(p, z, 0.2 + 0.03 * v, 0.12, 700);
  for (final (r, a, d) in const [(1.0, 1.0, 0.3), (2.41, 0.55, 0.2), (4.2, 0.3, 0.12), (6.6, 0.14, 0.07)]) {
    mode(p, topf * r, 0.2 * a, d, ab: _n(0.02));
  }
  for (final (t, a) in const [(0.38, 0.2), (0.45, 0.14), (0.505, 0.09), (0.55, 0.05)]) {
    _koerper(p, z, t, a, const [(1180, 1, 0.09), (2640, 0.6, 0.06), (4300, 0.3, 0.035)], streu: 0.03);
  }
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.2, ziel: 0.8);
}

/// Das Schiff holt über: Holz ächzt, dreißig Teller rutschen nach Backbord, und einer schafft es nicht.
Bus _passSturm(int v) {
  final z = KlangZufall(9160 + v), p = Float64List(_n(3.0));
  _stoss(p, z, 0.0, 0.8, 0.12, [Filter.tief(170)], an: 0.02);
  _stoss(p, z, 0.05, 0.36, 0.5, [Filter.band(620, q: 0.4)], an: 0.25, rosa: true);
  _angel(p, z, 0.12, 1.3, 0.2, 40, 17, const [(146, 1, 0.03), (331, 0.7, 0.022), (702, 0.35, 0.014)]);
  for (var k = 0; k < 26; k++) {
    _porzellan(p, z, 0.35 + 1.15 * math.pow(z.naechste(), 0.8), 0.13 + 0.2 * z.naechste());
  }
  for (var k = 0; k < 6; k++) {
    _porzellan(p, z, 0.6 + 0.15 * k + 0.05 * z.naechste(), 0.22, hoch: 1.9);
  }
  // Der eine: Er dreht sich noch auf dem Rand, dann ist er viele.
  final t = 1.72 + 0.06 * v;
  _stoss(p, z, t, 0.6, 0.004, [Filter.hoch(900)]);
  _koerper(p, z, t, 0.35, const [(310, 1, 0.05), (820, 0.6, 0.04)]);
  for (var k = 0; k < 34; k++) {
    _korn(p, z, t + 0.5 * math.pow(z.naechste(), 2.4), 0.24 * (1 - k / 44), 1700, 7600, 0.05);
  }
  return _raum(p, raum: _speisesaal, hall: 0.2, nach: 0.5, ziel: 0.8);
}

/// Der Dynamo hustet, und die Lampen gehen eine nach der anderen aus. Irgendwo sagt jemand „Oh“.
Bus _passLichtAus(int v) {
  final z = KlangZufall(9170 + v), p = Float64List(_n(1.5));
  var ph = 0.0;
  for (var i = 0; i < _n(0.95); i++) {
    final s = i / musikRate, f = 118 * (1 - 0.72 * weich(s / 0.95)) * (1 + 0.03 * math.sin(zweiPi * 9 * s));
    ph += zweiPi * f / musikRate;
    p[i] += 0.3 * (math.sin(ph) + 0.6 * math.sin(2 * ph) + 0.4 * math.sin(3 * ph) + 0.2 * math.sin(5 * ph)) * weich(s / 0.01) * weich((0.95 - s) / 0.5);
  }
  for (final (t, a) in const [(0.06, 0.5), (0.27, 0.42), (0.45, 0.46), (0.7, 0.6)]) {
    _stoss(p, z, t, 0.5 * a, 0.0014, [Filter.hoch(1500)]);
    _koerper(p, z, t, 0.45 * a, const [(870, 1, 0.024), (2140, 0.6, 0.016), (310, 0.6, 0.03)], streu: 0.05);
  }
  final oh = Float64List(p.length), s1 = Schwinger(z.naechste()), f1 = Filter.band(430, q: 5), f2 = Filter.band(810, q: 6);
  for (var i = _n(0.86); i < _n(1.24); i++) {
    final s = i / musikRate - 0.86, x = s1.saege(228 * (1.1 - 0.35 * s));
    oh[i] = 0.5 * (f1.schritt(x) + 0.6 * f2.schritt(x)) * weich(s / 0.05) * weich((0.37 - s) / 0.16);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.55 * oh[i];
  }
  return _raum(p, raum: _speisesaal, hall: 0.2, nach: 0.5, ziel: 0.72);
}

/// Es werde Licht: ein Schalter so groß wie ein Kochlöffel, und die Glühfäden summen sich warm.
Bus _passLichtAn(int v) {
  final z = KlangZufall(9180 + v), p = Float64List(_n(1.0));
  _stoss(p, z, 0.004, 0.8, 0.004, [Filter.band(1300, q: 0.6)]);
  _koerper(p, z, 0.004, 0.7, const [(236, 1, 0.07), (540, 0.8, 0.045), (1290, 0.5, 0.024), (2900, 0.2, 0.012)]);
  for (final (t, f) in const [(0.09, 3140.0), (0.17, 3520.0), (0.26, 2980.0)]) {
    mode(p, f, 0.05, 0.12, ab: _n(t));
    _korn(p, z, t, 0.07, 2600, 5200, 0.01);
  }
  for (var i = 0; i < _n(0.9); i++) {
    final s = i / musikRate;
    p[i] += 0.05 * (math.sin(zweiPi * 100 * s) + 0.5 * math.sin(zweiPi * 200 * s) + 0.3 * math.sin(zweiPi * 400 * s)) * weich((s - 0.05) / 0.12) * math.exp(-s * 3.6);
  }
  return _raum(p, raum: _speisesaal, hall: 0.16, nach: 0.3, ziel: 0.7);
}
