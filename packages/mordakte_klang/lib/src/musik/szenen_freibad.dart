part of 'szenen.dart';

// Juli im Freibad: Vieles hier klingt erst richtig, wenn es aufhört.

/// Offener Himmel über Wasser. Was laut ist, kommt vom Turm noch einmal zurück.
Raum _amBecken(int samen) => Raum.neu(1.1, vor: 0.06, dumpf: 0.7, samen: samen);

/// Gekachelt und nass.
Raum _gekachelt(int samen) => Raum.neu(1.4, vor: 0.012, dumpf: 0.32, samen: samen);

/// Eine Blase steigt auf und platzt.
void _blase(Float64List p, KlangZufall z, double t, double a, double f, {double lang = 0.06}) {
  var ph = 0.0;
  for (var i = 0; i < _n(lang) && _n(t) + i < p.length; i++) {
    final s = i / musikRate;
    ph += f * (1 + 0.7 * s / lang) / musikRate;
    p[_n(t) + i] += a * math.sin(zweiPi * ph) * weich(s / 0.003) * math.exp(-3.2 * s / lang);
  }
}

/// Ein Mensch trifft auf Wasser. [a] 1 ist einer mit zwölf, der sich nicht mehr zurückhält.
void _bauchlandung(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 1.5 * a, 0.03, Filter.tief(420));
  _stoss(p, z, t, 0.8 * a, 0.012, Filter.band(1400, q: 0.4));
  _moden(p, z, t, 0.5 * a, const [(58, 1, 0.22), (97, 0.6, 0.16)]);
  _wusch(p, z, t + 0.02, 0.55, 0.8 * a, Filter.band(900, q: 0.4), ein: 0.12);
  _wusch(p, z, t + 0.1, 1.3, 0.32 * a, Filter.band(3300, q: 0.4), ein: 0.2);
  // Was hochgeflogen ist, kommt einzeln wieder herunter.
  for (var k = 0; k < 90 * a; k++) {
    final s = 0.45 + 1.2 * math.pow(z.naechste(), 1.4);
    _blase(p, z, t + s, 0.09 * a * z.naechste(), 700 + 1500 * z.naechste(), lang: 0.035);
  }
  for (var k = 0; k < 26 * a; k++) {
    _blase(p, z, t + 0.2 + 1.5 * z.naechste(), 0.16 * a * (0.4 + 0.6 * z.naechste()), 190 + 420 * z.naechste(), lang: 0.09);
  }
}

/// Ganz oben an der Heizung: dreimal kurz, einmal lang.
Bus _dreikurz(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (t, a) in const [(0.05, 0.8), (0.35, 0.75), (0.65, 0.85), (1.05, 1.0)]) {
    _stoss(p, z, t, 0.3 * a, 0.0016, Filter.band(2300, q: 0.8));
    _moden(p, z, t, 0.4 * a, [(352, 0.9, t > 1 ? 1.1 : 0.3), (905, 0.7, t > 1 ? 0.7 : 0.2), (1690, 0.4, 0.2), (2850, 0.16, 0.1)]);
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.55, samen: 3701), hall: 0.45, nach: 1.2);
}

/// Das Drehkreuz: drei Rasten, und jede beschwert sich.
Bus _drehkreuz(KlangZufall z) {
  final p = Float64List(_n(2.5));
  _angel(p, z, 0.05, 0.85, 0.16, 620, 910, ruck: 17);
  _angel(p, z, 1.0, 0.7, 0.13, 840, 640, ruck: 21);
  for (final t in const [0.08, 0.92, 1.72]) {
    _moden(p, z, t, 0.34, const [(210, 1, 0.08), (640, 0.7, 0.07), (1720, 0.6, 0.11), (3150, 0.3, 0.06)]);
    _stoss(p, z, t, 0.2, 0.002, Filter.band(1900, q: 0.7));
  }
  return _raum(p, raum: _gekachelt(3702), hall: 0.26, nach: 0.8);
}

/// Einer ölt, was quietscht. Danach quietscht es nicht mehr, und das hört man.
Bus _oelkanne(KlangZufall z) {
  final p = Float64List(_n(7.2));
  for (final (k, (ab, f0, f1)) in const [(0.05, 720.0, 980.0), (2.1, 480.0, 590.0), (4.0, 1150.0, 1420.0)].indexed) {
    _angel(p, z, ab, 0.55, 0.15, f0, f1, ruck: 18 + 4.0 * k);
    // Die Kanne: ein Boden aus Blech, der zweimal klackt.
    for (final d in const [0.74, 0.95]) {
      _moden(p, z, ab + d, 0.2, const [(1180, 1, 0.03), (2650, 0.6, 0.02)]);
      _blase(p, z, ab + d + 0.03, 0.08, 520 + 90.0 * k, lang: 0.05);
    }
    _wusch(p, z, ab + 1.3, 0.42, 0.06, Filter.band(1500, q: 0.6), ein: 0.4);
  }
  _wusch(p, z, 6.0, 0.8, 0.05, Filter.band(1200, q: 0.6), ein: 0.4);
  return _raum(p, raum: _amBecken(3703), hall: 0.2, nach: 0.6);
}

/// Zwei Zweige gehen auf wie ein Vorhang. Die Angeln sind aus Blumendraht.
Bus _heckegeht(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _angel(p, z, 0.25, 1.1, 0.035, 1250, 1500, ruck: 13);
  for (var k = 0; k < 150; k++) {
    final u = z.naechste(), t = 0.05 + 2.6 * u;
    _stoss(p, z, t, (0.05 + 0.2 * z.naechste()) * math.sin(math.pi * u), 0.003 + 0.006 * z.naechste(), Filter.band(2200 + 3600 * z.naechste(), q: 0.6));
  }
  _wusch(p, z, 0.05, 1.5, 0.22, Filter.band(3400, q: 0.4), ein: 0.45);
  _wusch(p, z, 1.3, 1.5, 0.16, Filter.band(2700, q: 0.4), ein: 0.4);
  for (final (t, a) in const [(0.62, 1.0), (1.5, 0.7), (2.35, 0.5)]) {
    _moden(p, z, t, 0.16 * a, const [(520, 1, 0.03), (1350, 0.6, 0.016)]);
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.4);
}

/// Aus dem Umschlag fallen zwei Münzen in seine Hand. Es sind zwei Zehner.
Bus _zweizehner(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _wusch(p, z, 0.02, 0.4, 0.16, Filter.band(3300, q: 0.6), ein: 0.5);
  void zehner(double t, double a, double f) {
    _moden(p, z, t, 0.2 * a, [(f, 1, 0.5), (1.51 * f, 0.7, 0.36), (2.33 * f, 0.4, 0.2), (0.42 * f, 0.2, 0.08)]);
    _stoss(p, z, t, 0.14 * a, 0.001, Filter.hoch(3500));
  }

  zehner(0.55, 0.7, 4150);
  zehner(1.12, 1.0, 4420);
  zehner(1.19, 0.5, 4150);
  zehner(1.3, 0.22, 4420);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.6, samen: 3704), hall: 0.26, nach: 0.8);
}

/// Das Schild an der Scheibe dreht sich um. Diese Seite ist viel weißer.
Bus _schildwendet(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _wusch(p, z, 0.02, 0.25, 0.14, Filter.band(1900, q: 0.7), ein: 0.5);
  for (final (t, a) in const [(0.3, 1.0), (0.44, 0.6), (0.54, 0.34), (0.61, 0.2), (0.66, 0.1)]) {
    _moden(p, z, t, 0.22 * a, const [(880, 1, 0.09), (2140, 0.7, 0.12), (3720, 0.3, 0.07)]);
    _stoss(p, z, t, 0.16 * a, 0.0014, Filter.band(2600, q: 0.6));
  }
  // Eine Schublade geht zu, ein Stuhl rückt. Sie steht auf.
  _moden(p, z, 1.12, 0.3, const [(170, 1, 0.09), (390, 0.6, 0.05)]);
  _knarzt(p, z, 1.45, 0.4, 34, 0.5, f: 420);
  return _raum(p, raum: _gekachelt(3705), hall: 0.24, nach: 0.7);
}

/// Der Lautsprecher pfeift: Erst sucht er den Ton, dann hat er ihn.
Bus _rueckkopplung(KlangZufall z) {
  final p = Float64List(_n(3.4)), mund = Filter.band(1500, q: 0.7);
  var ph = 0.0, ph2 = 0.0;
  _stoss(p, z, 0.05, 0.5, 0.006, Filter.band(600, q: 0.8));
  for (var i = _n(0.3); i < _n(3.1); i++) {
    final s = (i / musikRate - 0.3), an = math.pow(weich(s / 0.9), 2.4) * weich((2.5 - s) / 0.07);
    ph += (1410 + 6 * math.sin(zweiPi * 4.3 * s)) / musikRate;
    ph2 += 2890 / musikRate;
    p[i] += 0.32 * an * (math.sin(zweiPi * ph) + 0.35 * math.sin(3 * zweiPi * ph) * an + 0.25 * weich((s - 1.1) / 0.7) * math.sin(zweiPi * ph2)) + 0.02 * mund.schritt(z.rauschen());
  }
  _stoss(p, z, 2.82, 0.9, 0.01, Filter.tief(500));
  return _raum(p, raum: _amBecken(3706), hall: 0.42, nach: 1.1);
}

/// Drei Schalter. Das Brummen geht in drei Stufen, und danach ist die Welt größer.
Bus _pumpenaus(KlangZufall z) {
  final p = Float64List(_n(7.6)), wasser = Filter.band(420, q: 0.6), dreh = [0.0, 0.0, 0.0];
  const aus = [1.0, 2.35, 3.8], f = [49.0, 58.5, 73.5];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    var summe = 0.0, noch = 0.0;
    for (var k = 0; k < 3; k++) {
      final weg = math.max(0.0, s - aus[k]), lauf = math.exp(-weg / 0.75);
      dreh[k] += f[k] * (0.35 + 0.65 * lauf) / musikRate;
      final w = zweiPi * dreh[k];
      summe += lauf * (math.sin(w) + 0.6 * math.sin(2 * w) + 0.35 * math.sin(4 * w + 0.4) + 0.18 * math.sin(7 * w));
      noch += lauf;
    }
    p[i] = weich(s / 0.25) * (0.13 * summe + 0.05 * noch * wasser.schritt(z.rauschen()));
  }
  for (final t in aus) {
    _moden(p, z, t, 0.55, const [(230, 1, 0.05), (760, 0.8, 0.04), (2100, 0.5, 0.025)]);
    _stoss(p, z, t, 0.5, 0.002, Filter.band(1600, q: 0.6));
  }
  // Das Wasser in den Rohren muss sich erst daran gewöhnen.
  for (final (t, a, h) in const [(5.0, 1.0, 260.0), (5.35, 0.6, 330.0), (6.2, 0.8, 240.0), (7.0, 0.5, 300.0)]) {
    _blase(p, z, t, 0.2 * a, h, lang: 0.12);
  }
  return _raum(p, raum: Raum.neu(1.6, vor: 0.012, dumpf: 0.6, samen: 3707), hall: 0.4, nach: 1.2);
}

/// Der Haartrockner braucht eine halbe Minute, bis er es selbst glaubt. Hier geht es schneller.
Bus _trockneraus(KlangZufall z) {
  final p = Float64List(_n(6.4)), luft = Filter.band(1100, q: 0.5), rohr = Filter.band(560, q: 2.2);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, lauf = s < 1.1 ? 1.0 : math.exp(-(s - 1.1) / 1.5), r = z.rauschen();
    ph += (90 + 330 * lauf) / musikRate;
    if (i & 63 == 0) luft.stimme(Filter.band(420 + 900 * lauf, q: 0.5));
    p[i] = weich(s / 0.2) * lauf * (0.42 * luft.schritt(r) + 0.2 * rohr.schritt(r) + 0.06 * math.sin(zweiPi * ph) + 0.03 * math.sin(3 * zweiPi * ph));
  }
  _moden(p, z, 1.1, 0.4, const [(900, 1, 0.03), (2500, 0.6, 0.02)]);
  // Der Lagerring läuft noch ein paar Runden allein.
  for (var t = 3.2, d = 0.12; t < 6.0; t += d, d *= 1.17) {
    _moden(p, z, t, 0.05, const [(1900, 1, 0.02), (640, 0.5, 0.03)]);
  }
  return _raum(p, raum: _gekachelt(3708), hall: 0.3, nach: 0.9);
}

/// Die Körbe gehen hoch, das Gewitter ist vorbei, und es tropft Fett.
Bus _fritteuseaus(KlangZufall z) {
  final p = Float64List(_n(5.8)), fett = Filter.band(3100, q: 0.35);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, heiss = s < 1.0 ? 1.0 : 0.6 * math.exp(-(s - 1.0) / 0.45) + 0.12 * math.exp(-(s - 1.0) / 2.2);
    p[i] = 0.2 * weich(s / 0.2) * heiss * fett.schritt(z.rauschen());
  }
  for (var k = 0; k < 420; k++) {
    final t = 5.4 * math.pow(z.naechste(), 1.7).toDouble();
    _stoss(p, z, t, 0.22 * z.naechste() * (t < 1 ? 1 : math.exp(-(t - 1) / 1.1)), 0.0012, Filter.band(2300 + 4200 * z.naechste(), q: 0.9));
  }
  for (final t in const [1.0, 1.18, 1.55, 1.7]) {
    _moden(p, z, t, 0.2, const [(980, 1, 0.12), (1770, 0.8, 0.16), (2930, 0.5, 0.1), (4300, 0.3, 0.06)]);
  }
  _moden(p, z, 2.3, 0.3, const [(620, 1, 0.03), (1900, 0.6, 0.02)]);
  return _raum(p, raum: _stube(3709), hall: 0.16, nach: 0.5);
}

/// Sie beugt sich vor, holt Luft und sagt nichts. Dann dreht sie das Mikrofon ab.
Bus _mikroaus(KlangZufall z) {
  final p = Float64List(_n(5.0)), kasten = Filter.band(1300, q: 0.4), hauch = Filter.band(1500, q: 0.8), nase = Filter.band(2900, q: 1.1);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, an = weich(s / 0.03) * weich((4.2 - s) / 0.01), luft = s < 1.1 || s > 2.0 ? 0.0 : math.pow(math.sin(math.pi * (s - 1.1) / 0.9), 1.4) * (0.5 + 0.5 * (s - 1.1) / 0.9), r = z.rauschen();
    p[i] = an * (0.035 * math.sin(zweiPi * 50 * s) + 0.03 * math.sin(zweiPi * 150 * s) + 0.028 * kasten.schritt(r) + 0.3 * luft * (hauch.schritt(r) + 0.5 * nase.schritt(r)));
  }
  _stoss(p, z, 0.03, 0.4, 0.008, Filter.band(500, q: 0.8));
  _stoss(p, z, 4.2, 0.8, 0.005, Filter.band(900, q: 0.7));
  _moden(p, z, 4.2, 0.3, const [(140, 1, 0.06), (1400, 0.4, 0.02)]);
  return _raum(p, raum: _amBecken(3710), hall: 0.34, nach: 0.9);
}

/// Auf Bahn drei hört jemand mitten im Zug auf und lässt sich treiben.
Bus _treibt(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final (ab, a) in const [(0.05, 1.0), (1.2, 0.95), (2.35, 0.6)]) {
    _wusch(p, z, ab, 0.8, 0.5 * a, Filter.band(620, q: 0.5), ein: 0.4);
    _wusch(p, z, ab + 0.2, 0.6, 0.12 * a, Filter.band(2300, q: 0.5), ein: 0.3);
    for (var k = 0; k < 8; k++) {
      _blase(p, z, ab + 0.2 + 0.7 * z.naechste(), 0.13 * a, 280 + 480 * z.naechste(), lang: 0.07);
    }
  }
  for (final (t, a) in const [(3.6, 0.5), (4.3, 0.34), (5.2, 0.22), (5.9, 0.14)]) {
    _wusch(p, z, t, 0.6, 0.16 * a, Filter.band(480, q: 0.8), ein: 0.5);
    _blase(p, z, t + 0.2, 0.18 * a, 420, lang: 0.08);
  }
  return _raum(p, raum: _amBecken(3711), hall: 0.26, nach: 0.9);
}

/// Krallen auf Beton. Dann keine Krallen mehr. Er fällt, und mitten im Fallen
/// fällt ihm ein, wofür die Flügel da sind.
Bus _absprung(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final (t, a) in const [(0.05, 0.6), (0.24, 0.7), (0.62, 0.9), (0.74, 0.8)]) {
    _moden(p, z, t, 0.08 * a, const [(2700, 1, 0.012), (4100, 0.6, 0.008)]);
    _stoss(p, z, t, 0.08 * a, 0.001, Filter.hoch(2500));
  }
  // Der Fall: Luft, die immer höher pfeift.
  final fall = Filter.band(600, q: 1.4);
  for (var i = 0; i < _n(1.25); i++) {
    final u = i / _n(1.25);
    if (i & 63 == 0) fall.stimme(Filter.band(420 + 1500 * u * u, q: 1.4));
    p[_n(1.35) + i] += 0.5 * math.pow(u, 1.4) * weich((1 - u) / 0.05) * fall.schritt(z.rauschen());
  }
  // Und auf.
  _stoss(p, z, 2.58, 1.1, 0.03, Filter.band(420, q: 0.5));
  _wusch(p, z, 2.56, 0.3, 0.7, Filter.band(1700, q: 0.4), ein: 0.12);
  var t = 2.95;
  for (var k = 0; k < 12; k++) {
    final a = math.exp(-k / 6.5);
    _wusch(p, z, t, 0.1, 0.55 * a, Filter.band(640, q: 0.6), ein: 0.4);
    _wusch(p, z, t, 0.07, 0.18 * a, Filter.band(2600, q: 0.6), ein: 0.4);
    t += 0.115 + 0.012 * k;
  }
  return _raum(p, raum: _amBecken(3712), hall: 0.3, nach: 1.0);
}

/// Der helle, schnelle Ruf eines Turmfalken: kikiki.
void _falke(Float64List p, KlangZufall z, double ab, double a, {int mal = 7, double hoch = 1}) {
  for (var k = 0; k < mal; k++) {
    final i0 = _n(ab + 0.135 * k + 0.008 * z.rauschen()), g = a * (0.7 + 0.3 * math.sin(math.pi * (k + 1) / (mal + 1)));
    var ph = 0.0;
    for (var i = 0; i < _n(0.092) && i0 + i < p.length; i++) {
      final u = i / _n(0.092), f = hoch * (2500 + 850 * math.sin(math.pi * math.pow(u, 0.7)) - 250 * u);
      ph += f * (1 + 0.012 * z.rauschen()) / musikRate;
      p[i0 + i] += g * weich(u / 0.12) * weich((1 - u) / 0.35) * (math.sin(zweiPi * ph) + 0.42 * math.sin(2 * zweiPi * ph) + 0.16 * math.sin(3 * zweiPi * ph) + 0.05 * z.rauschen());
    }
  }
}

/// Einmal um den Lichtmast. Seine Mutter lässt vor Schreck die Maus fallen.
Bus _rundflug(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false);
  // Er kreist um den Kopf: links, rechts, links.
  for (var k = 0; k < 34; k++) {
    final t = 0.05 + 0.155 * k, winkel = zweiPi * k / 21, nah = 0.55 + 0.45 * math.cos(winkel), p = Float64List(_n(0.12));
    _wusch(p, z, 0, 0.1, 0.8, Filter.band(620 + 160 * nah, q: 0.6), ein: 0.4);
    _wusch(p, z, 0, 0.07, 0.22, Filter.band(2500, q: 0.6), ein: 0.4);
    b.mische(Probe.mono(p), _n(t), g: (0.25 + 0.6 * nah) * (k > 26 ? 1 - (k - 26) / 9 : 1), lage: 0.9 * math.sin(winkel));
  }
  final ruf = Float64List(_n(1.6));
  _falke(ruf, z, 0.02, 0.3, mal: 6, hoch: 0.92);
  b.mische(Probe.mono(ruf), _n(2.3), g: 0.55, lage: 0.5);
  final schuh = Float64List(_n(0.5));
  _stoss(schuh, z, 0.01, 0.9, 0.012, Filter.band(420, q: 0.8));
  _moden(schuh, z, 0.01, 0.3, const [(210, 1, 0.05), (480, 0.6, 0.03)]);
  b.mische(Probe.mono(schuh), _n(4.1), g: 0.6, lage: -0.35);
  b.addiere(_amBecken(3713).hall(b), 0.3);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Keiner klatscht. Dreihundert Leute heben beide Hände und wackeln mit allen
/// Fingern. Man hört nur Ärmel, Haut und einen Wind, der gar keiner ist.
Bus _fingerbeifall(KlangZufall z) {
  const dauer = 6.8;
  final b = Bus(_n(dauer), ring: false);
  for (var k = 0; k < 70; k++) {
    final p = Float64List(_n(dauer)), f = 1500 + 3300 * z.naechste(), haut = Filter.band(f, q: 0.9), takt = 7.0 + 5 * z.naechste(), ab = 1.5 * math.pow(z.naechste(), 1.3), bis = dauer - 0.3 - 1.8 * z.naechste(), ph = z.naechste();
    for (var i = _n(ab); i < p.length; i++) {
      final s = i / musikRate, w = 0.5 + 0.5 * math.sin(zweiPi * (takt * s + ph));
      p[i] = haut.schritt(z.rauschen()) * w * w * weich((s - ab) / 0.35) * weich((bis - s) / 0.8);
    }
    b.mische(Probe.mono(p), 0, g: 0.05, lage: 0.96 * z.rauschen());
  }
  // Tücher rutschen, und irgendwo geht ein Armreif mit.
  for (var k = 0; k < 7; k++) {
    final p = Float64List(_n(0.6)), t = 0.6 + 4.4 * z.naechste();
    for (var m = 0; m < 5; m++) {
      _moden(p, z, 0.07 * m, 0.05, [(3300 + 900 * z.naechste(), 1, 0.05), (5200, 0.4, 0.03)]);
    }
    b.mische(Probe.mono(p), _n(t), g: 0.35, lage: 0.9 * z.rauschen());
  }
  b.addiere(_amBecken(3714).hall(b), 0.16);
  return b..blende(ein: 0.2, aus: 0.9);
}

/// Eine Trillerpfeife mit Erbse, zwei Wochen lang nicht benutzt. Auf dem Parkplatz
/// springt ein Auto an, und am Kiosk geht der Verstärker auf.
Bus _trillerpfeife(KlangZufall z) {
  final p = Float64List(_n(6.6)), luft = Filter.band(2900, q: 0.8);
  var a1 = 0.0, a2 = 0.0, erbse = 0.0;
  void pfiff(double ab, double lang, double a) {
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, u = weich(s / 0.03) * weich((lang - s) / 0.05), tempo = 30 + 14 * weich(s / 0.2);
      erbse += tempo / musikRate;
      final trill = 0.62 + 0.38 * math.sin(zweiPi * erbse), f = 2850 + 130 * trill;
      a1 += f / musikRate;
      a2 += 1.063 * f / musikRate;
      p[_n(ab) + i] += a * u * trill * (0.55 * math.sin(zweiPi * a1) + 0.45 * math.sin(zweiPi * a2) + 0.12 * math.sin(2 * zweiPi * a1) + 0.14 * luft.schritt(z.rauschen()));
    }
  }

  pfiff(0.03, 0.3, 0.6);
  pfiff(0.42, 1.35, 0.75);
  // Der Wagen erschrickt.
  final starter = Filter.band(480, q: 1.3), topf = Filter.tief(260);
  for (var i = 0; i < _n(3.6); i++) {
    final s = i / musikRate, dreht = weich(s / 0.05) * weich((0.72 - s) / 0.06), laeuft = weich((s - 0.68) / 0.12) * weich((3.6 - s) / 1.4), r = z.rauschen();
    final rad = 0.55 + 0.45 * math.sin(zweiPi * 11.5 * s), zug = 1 + 1.4 * math.exp(-math.pow((s - 1.0) / 0.3, 2)), takt = math.pow(0.5 + 0.5 * math.sin(zweiPi * 26 * zug * s), 3);
    p[_n(1.95) + i] += 0.3 * dreht * rad * starter.schritt(r + 0.6 * math.sin(zweiPi * 190 * s)) + 0.5 * laeuft * takt * topf.schritt(r + 1.2 * math.sin(zweiPi * 52 * s));
  }
  // Und der Kühlschrank von einem Verstärker holt Luft.
  _stoss(p, z, 4.5, 1.1, 0.03, Filter.tief(190));
  for (var i = _n(4.5); i < p.length; i++) {
    final s = i / musikRate - 4.5;
    p[i] += weich(s / 0.3) * weich((2.1 - s) / 0.4) * (0.07 * math.sin(zweiPi * 50 * s) + 0.06 * math.sin(zweiPi * 100 * s) + 0.03 * math.sin(zweiPi * 250 * s));
  }
  return _raum(p, raum: _amBecken(3715), hall: 0.46, nach: 1.2);
}

/// Es ist kein schöner Sprung. Es ist der lauteste des Tages.
Bus _milospringt(KlangZufall z) {
  final p = Float64List(_n(6.6));
  for (final (k, t) in const [0.05, 0.3, 0.52, 0.73].indexed) {
    _stoss(p, z, t, 0.45 + 0.1 * k, 0.012, Filter.tief(420));
    _moden(p, z, t, 0.3 + 0.08 * k, const [(94, 1, 0.11), (182, 0.6, 0.07)]);
    _stoss(p, z, t, 0.16, 0.004, Filter.band(2100, q: 0.6));
  }
  // Das Brett sagt auch etwas dazu, immer schneller und immer leiser.
  _moden(p, z, 0.98, 0.9, const [(61, 1, 0.3), (147, 0.6, 0.18), (330, 0.3, 0.1)]);
  for (var k = 0, t = 1.06; k < 15; k++, t += 0.115 - 0.0045 * k) {
    _moden(p, z, t, 0.34 * math.exp(-k / 4.5), const [(150, 1, 0.05), (410, 0.6, 0.035), (930, 0.25, 0.02)]);
  }
  _bauchlandung(p, z, 1.85, 1);
  return _raum(p, raum: _amBecken(3716), hall: 0.4, nach: 1.3);
}

/// Ein nasser Kopf taucht auf und spuckt Wasser.
Bus _tauchtauf(KlangZufall z) {
  final p = Float64List(_n(3.4)), hals = Filter.band(1250, q: 0.9);
  for (var k = 0; k < 22; k++) {
    _blase(p, z, 0.05 + 0.6 * z.naechste(), 0.14, 200 + 260 * z.naechste(), lang: 0.09);
  }
  _wusch(p, z, 0.62, 0.35, 0.6, Filter.band(1100, q: 0.4), ein: 0.12);
  for (var i = 0; i < _n(0.34); i++) {
    final u = i / _n(0.34);
    p[_n(0.86) + i] += 0.45 * math.pow(math.sin(math.pi * u), 0.8) * hals.schritt(z.rauschen());
  }
  // Und spuckt.
  _stoss(p, z, 1.45, 0.5, 0.02, Filter.band(1700, q: 0.8));
  for (var k = 0; k < 16; k++) {
    _blase(p, z, 1.6 + 0.35 * z.naechste(), 0.11 * z.naechste(), 800 + 900 * z.naechste(), lang: 0.03);
  }
  for (final t in const [2.1, 2.5, 2.9]) {
    _wusch(p, z, t, 0.35, 0.18, Filter.band(700, q: 0.6), ein: 0.4);
    _blase(p, z, t + 0.14, 0.14, 460, lang: 0.07);
  }
  return _raum(p, raum: _amBecken(3717), hall: 0.3, nach: 0.8);
}

/// Er tropft auf das Linoleum. Man hört ihm beim Nachdenken zu.
Bus _milotropft(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (t, a) in const [(0.05, 0.8), (0.5, 0.6), (0.72, 1.0), (1.35, 0.7), (1.9, 0.9), (2.7, 0.6), (3.6, 0.8)]) {
    _stoss(p, z, t, 0.16 * a, 0.002, Filter.band(1900, q: 0.7));
    _moden(p, z, t, 0.13 * a, [(560 + 180 * z.naechste(), 1, 0.03)]);
    _blase(p, z, t + 0.012, 0.16 * a, 900 + 500 * z.naechste(), lang: 0.04);
  }
  return _raum(p, raum: _gekachelt(3718), hall: 0.3, nach: 0.7);
}

/// Draußen springt jemand ins Wasser, und alle lachen. Dazwischen ist eine Glastür.
Bus _draussenspringt(KlangZufall z) {
  final p = Float64List(_n(2.6)), b = Bus(_n(5.0), ring: false);
  _bauchlandung(p, z, 0.02, 0.8);
  b.mische(Probe.mono(p), _n(0.05), g: 0.7);
  saalLacht(b, z, 1.0, 3.0, leute: 12, g: 1.6);
  b.filtere([() => Filter.tief(620), () => Filter.tief(1100)]);
  b.addiere(Raum.neu(0.6, vor: 0.01, dumpf: 0.7, samen: 3719).hall(b), 0.24);
  return b..blende(ein: 0.001, aus: 1.0);
}

/// Eins. Dann ist sie drin. Zwei und drei braucht sie nicht.
Bus _inswasser(KlangZufall z) {
  final p = Float64List(_n(4.8));
  _wusch(p, z, 0.05, 0.5, 0.75, Filter.band(620, q: 0.45), ein: 0.2);
  _moden(p, z, 0.12, 0.35, const [(82, 1, 0.2), (140, 0.6, 0.14)]);
  _wusch(p, z, 0.18, 0.9, 0.2, Filter.band(2700, q: 0.4), ein: 0.2);
  for (var k = 0; k < 30; k++) {
    _blase(p, z, 0.2 + 1.3 * z.naechste(), 0.13 * (0.4 + 0.6 * z.naechste()), 260 + 600 * z.naechste(), lang: 0.07);
  }
  // Die Welle geht bis zum Rand, sagt dort Bescheid und kommt zurück.
  for (final (t, a) in const [(1.7, 1.0), (2.4, 0.6), (3.2, 0.4), (4.0, 0.22)]) {
    _wusch(p, z, t, 0.55, 0.26 * a, Filter.band(520, q: 0.7), ein: 0.4);
    _blase(p, z, t + 0.25, 0.16 * a, 430, lang: 0.08);
  }
  return _raum(p, raum: _amBecken(3720), hall: 0.3, nach: 0.9);
}

/// Oben auf dem Zehner landet etwas. Es geht bis an die Kante und nicht zurück.
Bus _falkelandet(KlangZufall z) {
  final p = Float64List(_n(5.0));
  for (var k = 0; k < 6; k++) {
    _wusch(p, z, 0.05 + 0.11 * k, 0.1, 0.3 * (0.5 + 0.1 * k), Filter.band(700, q: 0.6), ein: 0.4);
  }
  for (final (t, a) in const [(0.78, 1.0), (0.83, 0.8), (1.6, 0.6), (1.95, 0.6), (2.3, 0.7), (2.7, 0.8)]) {
    _moden(p, z, t, 0.07 * a, const [(2700, 1, 0.012), (4100, 0.6, 0.008)]);
    _stoss(p, z, t, 0.07 * a, 0.001, Filter.hoch(2500));
  }
  _falke(p, z, 3.6, 0.1, mal: 3);
  return _raum(p, raum: _amBecken(3721), hall: 0.42, nach: 1.2);
}

/// Seine Füße im Wasser strampeln. Dann nicht mehr.
Bus _fuessestill(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0, t = 0.05; k < 7; k++, t += k < 5 ? 0.29 : 0.44) {
    final a = k < 5 ? 1.0 : 1.25 - 0.17 * k;
    _wusch(p, z, t, 0.24, 0.5 * a, Filter.band(700 + 200 * z.naechste(), q: 0.5), ein: 0.25);
    _blase(p, z, t + 0.08, 0.2 * a, 380 + 200 * z.naechste(), lang: 0.07);
  }
  for (final (t, a) in const [(2.7, 0.5), (3.2, 0.7), (3.95, 0.4)]) {
    _blase(p, z, t, 0.2 * a, 760 + 300 * z.naechste(), lang: 0.05);
  }
  return _raum(p, raum: _amBecken(3722), hall: 0.26, nach: 0.8);
}

/// Fünf Leisten sitzen auf fünf Haken. Dahinter gibt etwas nach.
Bus _leisten(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (final (k, t) in const [0.05, 0.42, 0.78, 1.12, 1.44].indexed) {
    _moden(p, z, t, 0.34, [(330 + 42.0 * k, 1, 0.05), (890 + 80.0 * k, 0.6, 0.03), (2300, 0.2, 0.015)]);
    _stoss(p, z, t, 0.16, 0.0014, Filter.band(1800, q: 0.7));
  }
  _knarzt(p, z, 1.9, 0.55, 26, 0.6, f: 300);
  _moden(p, z, 2.5, 0.5, const [(150, 1, 0.14), (330, 0.7, 0.09), (760, 0.4, 0.05)]);
  _wusch(p, z, 2.6, 0.5, 0.16, Filter.band(3100, q: 0.6), ein: 0.3);
  return _raum(p, raum: _stube(3723), hall: 0.24, nach: 0.6);
}

/// Eine Dose voll Pfennige. Es fehlt kein Tag.
Bus _pfennigdose(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _moden(p, z, 0.05, 0.3, const [(520, 1, 0.08), (1460, 0.8, 0.14), (2480, 0.6, 0.1)]);
  _stoss(p, z, 0.05, 0.3, 0.004, Filter.band(700, q: 1));
  for (var k = 0; k < 85; k++) {
    final u = z.naechste(), t = 0.4 + 1.9 * u, f = 3100 + 2300 * z.naechste();
    _moden(p, z, t, 0.055 * math.sin(math.pi * u) * (0.4 + 0.6 * z.naechste()), [(f, 1, 0.09), (1.52 * f, 0.6, 0.06), (0.31 * f, 0.4, 0.03)]);
  }
  for (final (t, a) in const [(2.55, 1.0), (2.68, 0.6), (2.76, 0.35)]) {
    _moden(p, z, t, 0.11 * a, const [(4150, 1, 0.24), (6300, 0.6, 0.15)]);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.01, dumpf: 0.6, samen: 3724), hall: 0.3, nach: 0.8);
}

/// Ein Spind: Blech, ein Schlüssel an einem Gummiband, und hundertneunzehn andere hören zu.
Bus _spind(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, f) in const [(0.05, 2300.0), (0.2, 2650.0), (0.31, 2100.0)]) {
    _moden(p, z, t, 0.12, [(f, 1, 0.05), (1.7 * f, 0.6, 0.03)]);
  }
  _stoss(p, z, 0.62, 0.7, 0.004, Filter.band(700, q: 0.6));
  _moden(p, z, 0.62, 0.5, const [(148, 1, 0.3), (287, 0.8, 0.26), (512, 0.5, 0.18), (930, 0.3, 0.12), (1840, 0.2, 0.08)]);
  _angel(p, z, 0.75, 0.6, 0.06, 540, 700, ruck: 20);
  _moden(p, z, 1.5, 0.22, const [(148, 1, 0.24), (287, 0.7, 0.2), (512, 0.4, 0.12)]);
  return _raum(p, raum: _gekachelt(3725), hall: 0.4, nach: 1.0);
}

/// Jemand steht vorn auf dem Brett und wippt. Er überlegt.
Bus _sprungbrett(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (final (k, t) in const [0.05, 0.62, 1.22, 1.88, 2.62].indexed) {
    final a = 1 - 0.16 * k;
    _knarzt(p, z, t, 0.3, 24, 0.5 * a, f: 260);
    _moden(p, z, t + 0.24, 0.4 * a, const [(66, 1, 0.24), (150, 0.6, 0.12), (390, 0.25, 0.06)]);
  }
  return _raum(p, raum: _amBecken(3726), hall: 0.3, nach: 0.8);
}

/// Eine Wespe kommt, sieht sich um und setzt sich auf deine Nase. Sie hat Zeit.
Bus _wespe(KlangZufall z) {
  const dauer = 5.6;
  final b = Bus(_n(dauer), ring: false), p = Probe.neu(dauer), s1 = Schwinger(), kasten = Filter.band(1500, q: 0.6), torkeln = Wanderer(z, 3.5);
  for (var i = 0; i < p.l.length; i++) {
    final s = i / musikRate, t = torkeln.schritt(), nah = weich(s / 3.0), sitzt = weich((4.1 - s) / 0.05), putzt = s > 4.35 && s < 4.62 || s > 4.95 && s < 5.12 ? 0.35 : 0.0;
    final saege = s1.saege(228 * (1 + 0.09 * t + 0.05 * nah)), x = (0.35 * saege + kasten.schritt(saege)) * (0.75 + 0.25 * t) * (0.12 + 0.88 * nah * nah) * (sitzt + putzt) * weich(s / 0.4);
    final lage = (0.9 * math.cos(2.1 * s) * (1 - 0.8 * nah) + 0.2 * t).clamp(-1.0, 1.0);
    p.l[i] = x * math.sqrt(0.5 - 0.48 * lage);
    p.r[i] = x * math.sqrt(0.5 + 0.48 * lage);
  }
  b.mische(p, 0, g: 0.5);
  return b..blende(ein: 0.01, aus: 0.3);
}

/// In deiner Tasche brummt das Telefon. Bestimmt ist es wichtig.
Bus _hosentelefon(KlangZufall z) {
  final p = Float64List(_n(3.4)), stoff = Filter.band(420, q: 0.8);
  for (final ab in const [0.05, 0.75, 2.0, 2.7]) {
    var ph = 0.0;
    for (var i = 0; i < _n(0.46); i++) {
      final s = i / musikRate, h = weich(s / 0.03) * weich((0.46 - s) / 0.04);
      ph += 168 / musikRate;
      final w = 2 * (ph - ph.floorToDouble()) - 1;
      p[_n(ab) + i] += 0.5 * h * (stoff.schritt(w + 0.3 * z.rauschen()) + 0.3 * math.sin(zweiPi * ph));
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.06, nach: 0.3);
}

/// Ein Turmfalke ruft, und einer antwortet vom Wetterhahn.
Bus _falkenruf(KlangZufall z) {
  final p = Float64List(_n(3.4)), fern = Float64List(p.length), dumpf = Filter.tief(2600);
  _falke(p, z, 0.05, 0.4, mal: 8);
  _falke(fern, z, 1.75, 0.2, mal: 6, hoch: 1.06);
  for (var i = 0; i < p.length; i++) {
    p[i] += dumpf.schritt(fern[i]);
  }
  return _raum(p, raum: _amBecken(3727), hall: 0.5, nach: 1.2);
}

/// Geld gleitet durch den Schlitz, eine Karte reißt ab, und der Stempel stimmt.
Bus _kassenstempel(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (t, a) in const [(0.05, 1.0), (0.17, 0.6), (0.26, 0.4)]) {
    _moden(p, z, t, 0.13 * a, const [(3900, 1, 0.14), (5900, 0.6, 0.08), (1300, 0.3, 0.04)]);
  }
  _wusch(p, z, 0.3, 0.4, 0.12, Filter.band(4600, q: 1.2), ein: 0.4);
  for (var t = 0.95; t < 1.2; t += 0.012) {
    _stoss(p, z, t, 0.22, 0.0018, Filter.band(3000 + 1500 * (t - 0.95), q: 0.7));
  }
  _stoss(p, z, 1.62, 0.9, 0.006, Filter.band(500, q: 0.7));
  _moden(p, z, 1.62, 0.5, const [(130, 1, 0.09), (310, 0.6, 0.06), (1200, 0.4, 0.05), (2600, 0.3, 0.06)]);
  _moden(p, z, 1.84, 0.16, const [(1200, 1, 0.05), (2600, 0.6, 0.06)]);
  return _raum(p, raum: _gekachelt(3728), hall: 0.22, nach: 0.7);
}

/// Rui schreibt. Er schreibt schnell und ohne hinzusehen, und den Punkt setzt er
/// so, dass man ihn hört.
Bus _ruischreibt(KlangZufall z) {
  final p = Float64List(_n(3.0)), mine = Filter.band(3400, q: 0.8), brett = Filter.band(620, q: 1.4);
  var t = 0.05;
  while (t < 2.3) {
    final lang = 0.05 + 0.1 * z.naechste(), a = 0.5 + 0.5 * z.naechste();
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), r = z.rauschen();
      p[_n(t) + i] += a * math.pow(math.sin(math.pi * u), 0.7) * (0.26 * mine.schritt(r) + 0.2 * brett.schritt(r));
    }
    t += lang + (z.naechste() < 0.2 ? 0.13 : 0.025);
  }
  _stoss(p, z, 2.5, 0.4, 0.002, Filter.band(1500, q: 0.7));
  _moden(p, z, 2.5, 0.2, const [(420, 1, 0.03), (980, 0.5, 0.02)]);
  return _raum(p, raum: _draussen(), hall: 0.06, nach: 0.3);
}
