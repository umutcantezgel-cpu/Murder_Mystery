part of 'szenen.dart';

// Juni auf der Burg: Es klopft im Fels, ein Regal rollt, ein Besenstiel schiebt
// eine Kaffeedose, und zweihundert Leute stehen auf.

/// Tief im Berg. Der Klang braucht lange, bis er sich ausgeredet hat.
Raum _imFels(int samen) => Raum.neu(2.6, vor: 0.035, dumpf: 0.72, samen: samen);

/// Ein Schlag gegen Fels. [fern] 0: die eigene Hand, 1: zwei Meter Stein dazwischen.
void _felsschlag(Float64List p, KlangZufall z, double t, double a, {double fern = 0}) {
  final q = Float64List(_n(0.5));
  _moden(q, z, 0.001, 0.5 * a, [(118, 1, 0.12), (236, 0.7, 0.08), (505, 0.5 * (1 - 0.6 * fern), 0.05), (1180, 0.35 * (1 - fern), 0.03), (2700, 0.2 * (1 - fern), 0.016)]);
  _stoss(q, z, 0.001, 0.6 * a * (1 - 0.8 * fern), 0.0022, Filter.band(1500, q: 0.6));
  final f = Filter.tief(5200 - 4500 * fern), g = Filter.tief(6000 - 5200 * fern);
  for (var i = 0; i < q.length && _n(t) + i < p.length; i++) {
    p[_n(t) + i] += g.schritt(f.schritt(q[i])) * (1 + 0.7 * fern);
  }
}

/// Dreimal. Nicht an der Tür, im Fels.
Bus _felsdreimal(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.1, 0.9), (0.78, 1.0), (1.46, 0.95)]) {
    _felsschlag(p, z, t, a, fern: 0.85);
  }
  return _raum(p, raum: _imFels(3601), hall: 0.75, nach: 1.8);
}

/// Ein Schlag von drüben. Einmal heißt: Halt.
Bus _felseinmal(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _felsschlag(p, z, 0.05, 1.1, fern: 0.8);
  return _raum(p, raum: _imFels(3602), hall: 0.75, nach: 1.7);
}

/// Sie klopft dreimal mit der flachen Hand. Es dauert keinen Atemzug.
Bus _felsantwort(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final t in const [0.05, 0.6, 1.15]) {
    _felsschlag(p, z, t, 0.6);
    _stoss(p, z, t, 0.35, 0.004, Filter.band(800, q: 0.7));
  }
  for (final t in const [2.1, 2.62, 3.14]) {
    _felsschlag(p, z, t, 1.15, fern: 0.8);
  }
  return _raum(p, raum: _imFels(3603), hall: 0.6, nach: 1.8);
}

/// Dreimal auf die Armlehne eines Zugabteils. Nach einer Weile klopft es zurück.
Bus _armlehne(KlangZufall z) {
  final p = Float64List(_n(7.2)), rollen = Filter.tief(170), rohr = Filter.band(310, q: 1.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, r = z.rauschen();
    p[i] = weich(s / 0.5) * weich((7.2 - s) / 0.9) * (0.4 * rollen.schritt(r) + 0.16 * rohr.schritt(r));
  }
  for (var t = 0.4; t < 6.6; t += 1.24) {
    for (final d in const [0.0, 0.13]) {
      _stoss(p, z, t + d, 0.2, 0.02, Filter.tief(210));
    }
  }
  void klopf(double t, double a, double f) => _moden(p, z, t, a, [(f, 1, 0.06), (2.1 * f, 0.7, 0.04), (4.4 * f, 0.35, 0.02)]);
  for (final t in const [0.9, 1.32, 1.74]) {
    klopf(t, 0.42, 265);
    _stoss(p, z, t, 0.2, 0.0018, Filter.band(1700, q: 0.7));
  }
  // Ein kleinerer Knöchel, ein paar Sitze weiter.
  for (final t in const [4.5, 4.86, 5.3]) {
    klopf(t, 0.24, 340);
  }
  return _raum(p, raum: Raum.neu(0.45, vor: 0.006, dumpf: 0.7, samen: 3604), hall: 0.2, nach: 0.5);
}

/// Der Zug fährt in den Tunnel, und das Abteil wird ganz klein.
Bus _tunnel(KlangZufall z) {
  final p = Float64List(_n(5.0)), draussen = Filter.band(900, q: 0.4), wand = Filter.band(230, q: 0.8), druck = Filter.tief(120);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, drin = weich((s - 1.1) / 0.18), r = z.rauschen();
    p[i] = weich(s / 0.6) * weich((5.0 - s) / 1.4) * ((1 - 0.8 * drin) * 0.16 * draussen.schritt(r) + (0.12 + 0.75 * drin) * wand.schritt(r) + (0.1 + 0.6 * drin) * druck.schritt(r));
  }
  _stoss(p, z, 1.1, 1.5, 0.09, Filter.tief(130));
  for (var t = 0.2; t < 4.6; t += 0.86) {
    for (final d in const [0.0, 0.11]) {
      _stoss(p, z, t + d, t < 1.1 ? 0.2 : 0.42, 0.018, Filter.tief(260));
    }
  }
  _moden(p, z, 1.3, 0.05, const [(2400, 1, 0.012)]);
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.7, samen: 3605), hall: 0.3, nach: 0.7);
}

/// Schritte mit einer Kaffeedose: Bei jedem dritten klappert der Deckel.
Bus _blechschritte(KlangZufall z) {
  final p = Float64List(_n(5.8));
  for (var k = 0; k < 7; k++) {
    final t = 0.1 + 0.76 * k + 0.02 * z.rauschen(), a = 1 - 0.1 * k;
    _stoss(p, z, t, 0.55 * a, 0.03, Filter.tief(190));
    _stoss(p, z, t + 0.02, 0.16 * a, 0.008, Filter.band(1200, q: 0.6));
    if (k % 3 != 2) continue;
    for (final (d, g) in const [(0.05, 1.0), (0.12, 0.6), (0.17, 0.35), (0.205, 0.2)]) {
      _moden(p, z, t + d, 0.16 * a * g, const [(1480, 1, 0.05), (2360, 0.8, 0.045), (3920, 0.5, 0.03), (610, 0.4, 0.05)]);
      _stoss(p, z, t + d, 0.09 * a * g, 0.0012, Filter.hoch(3000));
    }
  }
  return _raum(p, raum: Raum.neu(2.1, vor: 0.03, dumpf: 0.6, samen: 3606), hall: 0.42, nach: 1.3);
}

/// Die Wand saugt eine Einkaufsliste ein. Butter weiß jetzt auch jemand.
Bus _tuersog(KlangZufall z) {
  final p = Float64List(_n(3.0)), luft = Filter.band(520, q: 0.7);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] = 0.42 * luft.schritt(z.rauschen()) * weich(s / 1.1) * weich((2.3 - s) / 0.7);
  }
  // Das Blatt zittert schneller und schneller. Dann ist es weg.
  var t = 0.35;
  while (t < 1.72) {
    final u = (t - 0.35) / 1.37;
    _stoss(p, z, t, 0.1 + 0.16 * u, 0.004, Filter.band(2300 + 900 * u, q: 0.6));
    t += 0.085 - 0.062 * u;
  }
  _wusch(p, z, 1.72, 0.22, 0.6, Filter.band(2700, q: 0.6), ein: 0.7);
  _stoss(p, z, 1.95, 0.3, 0.012, Filter.band(700, q: 0.8));
  return _raum(p, raum: _stube(3607), hall: 0.22, nach: 0.6);
}

/// Dem kleinen Ritter die Hand geben. Er hat Watte in den Fingern.
Bus _ritterhand(KlangZufall z) {
  final p = Float64List(_n(1.9));
  for (final (t, a) in const [(0.05, 0.6), (0.3, 1.0), (0.47, 0.8), (0.62, 0.9), (0.78, 0.6), (1.0, 0.35), (1.09, 0.2)]) {
    for (var k = 0; k < 3; k++) {
      final f = 1300 + 1500 * z.naechste();
      _moden(p, z, t + 0.022 * k, 0.12 * a, [(f, 1, 0.09), (f * 1.62, 0.7, 0.06), (f * 2.7, 0.4, 0.035)]);
    }
    _stoss(p, z, t, 0.1 * a, 0.0014, Filter.hoch(2600));
  }
  _angel(p, z, 0.24, 0.4, 0.05, 890, 1020, ruck: 24);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 3608), hall: 0.32, nach: 0.9);
}

/// Das Einmachregal rollt zur Seite. Kein einziges Glas klirrt. Fast keins.
Bus _regalrollt(KlangZufall z) {
  final p = Float64List(_n(3.4)), rolle = Filter.band(240, q: 0.8), kugel = Filter.band(1500, q: 1.2);
  for (var i = 0; i < _n(2.5); i++) {
    final u = i / _n(2.5), zug = math.sin(math.pi * math.pow(u, 0.8)), r = z.rauschen();
    p[_n(0.1) + i] += zug * (0.55 * rolle.schritt(r) + 0.1 * kugel.schritt(r) * (0.6 + 0.4 * math.sin(zweiPi * 9 * i / musikRate)));
  }
  _stoss(p, z, 2.62, 0.7, 0.03, Filter.tief(240));
  _moden(p, z, 2.62, 0.3, const [(136, 1, 0.12), (290, 0.5, 0.07)]);
  _moden(p, z, 2.7, 0.018, const [(3100, 1, 0.4), (4870, 0.5, 0.25)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.65, samen: 3609), hall: 0.3, nach: 0.8);
}

/// Es klickt fünfmal. Dann schwingt die Tür von allein auf, und die Burg holt Luft.
Bus _schlossfuenf(KlangZufall z) {
  final p = Float64List(_n(7.6)), luft = Filter.band(330, q: 0.6), pfiff = Filter.band(760, q: 5);
  for (var k = 0; k < 5; k++) {
    final t = 0.05 + 0.27 * k;
    _moden(p, z, t, 0.2 + 0.03 * k, [(1650 + 170.0 * k, 1, 0.035), (3300 + 260.0 * k, 0.6, 0.02), (430, 0.5, 0.03)]);
    _stoss(p, z, t, 0.18, 0.001, Filter.hoch(3000));
  }
  _moden(p, z, 1.55, 0.6, const [(190, 1, 0.1), (520, 0.7, 0.08), (1240, 0.5, 0.12)]);
  _angel(p, z, 1.75, 1.7, 0.3, 215, 160, ruck: 19);
  for (var i = 0; i < _n(5.2); i++) {
    final s = i / musikRate, h = weich(s / 1.9) * weich((5.2 - s) / 2.6), r = z.rauschen();
    p[_n(2.2) + i] += h * (0.75 * luft.schritt(r) + 0.5 * pfiff.schritt(r));
  }
  _moden(p, z, 3.42, 0.3, const [(98, 1, 0.4), (171, 0.6, 0.25), (640, 0.2, 0.2)]);
  return _raum(p, raum: _imFels(3610), hall: 0.45, nach: 1.6);
}

/// Sieben Meter Stollen, eine Lampe nach der anderen. Am Ende schimmert es.
Bus _lampenreihe(KlangZufall z) {
  final p = Float64List(_n(6.4));
  const toene = [587.3, 659.3, 698.5, 880.0, 784.0, 932.3, 1174.7];
  for (final (k, f) in toene.indexed) {
    final t = 0.1 + 0.62 * k - 0.028 * k * k;
    _wusch(p, z, t, 0.3, 0.16, Filter.band(700, q: 0.5), ein: 0.25);
    _moden(p, z, t + 0.07, 0.12, [(f, 1, 1.6), (2.76 * f, 0.3, 0.7), (5.4 * f, 0.1, 0.25)]);
    _moden(p, z, t + 0.03, 0.06, const [(2900, 1, 0.04)]);
  }
  return _raum(p, raum: _imFels(3611), hall: 0.55, nach: 1.8);
}

/// Eingefahren, ausgefahren: zwei Rädchen aus Messing, dann springt der Deckel.
Bus _truheraeder(KlangZufall z) {
  final p = Float64List(_n(4.4));
  void rad(double ab, int rasten, double f) {
    for (var k = 0; k < rasten; k++) {
      final t = ab + 0.095 * k + 0.012 * z.naechste();
      _moden(p, z, t, 0.13, [(f, 1, 0.028), (2.3 * f, 0.6, 0.016), (380, 0.35, 0.03)]);
      _stoss(p, z, t, 0.08, 0.001, Filter.hoch(2600));
    }
  }

  rad(0.05, 7, 1750);
  rad(1.1, 8, 1950);
  _moden(p, z, 2.2, 0.5, const [(240, 1, 0.09), (910, 0.8, 0.1), (2150, 0.6, 0.14), (3400, 0.3, 0.09)]);
  _knarzt(p, z, 2.32, 1.0, 22, 0.8, f: 380);
  _stoss(p, z, 3.36, 0.6, 0.03, Filter.tief(320));
  _moden(p, z, 3.36, 0.35, const [(112, 1, 0.16), (205, 0.7, 0.1), (470, 0.4, 0.06)]);
  return _raum(p, raum: _imFels(3612), hall: 0.3, nach: 1.2);
}

/// Ein Besenstiel schiebt eine Kaffeedose durch zwei Meter Fels. Um den Knick
/// herum braucht er drei Versuche.
Bus _besenstiel(KlangZufall z) {
  final p = Float64List(_n(6.6));
  for (final (ab, lang, a) in const [(0.1, 0.9, 0.7), (1.5, 0.7, 0.85), (2.6, 0.7, 1.0), (3.7, 1.7, 1.0)]) {
    _wusch(p, z, ab, lang, 0.3 * a, Filter.band(1150, q: 0.7), ein: 0.3);
    _wusch(p, z, ab, lang, 0.12 * a, Filter.band(3100, q: 1.4), ein: 0.5);
    for (var t = ab + 0.05; t < ab + lang; t += 0.03 + 0.07 * z.naechste()) {
      final f = 900 + 1400 * z.naechste();
      _moden(p, z, t, 0.05 * a, [(f, 1, 0.04), (f * 1.9, 0.6, 0.025)]);
    }
    // Der Knick.
    _moden(p, z, ab + lang, 0.3 * a, const [(720, 1, 0.07), (1510, 0.8, 0.06), (2440, 0.5, 0.05), (210, 0.5, 0.07)]);
    _stoss(p, z, ab + lang, 0.4 * a, 0.004, Filter.band(900, q: 0.6));
  }
  // Da ist sie. Drinnen raschelt etwas.
  for (final (t, a) in const [(5.55, 0.5), (5.66, 0.3), (5.74, 0.16)]) {
    _moden(p, z, t, 0.3 * a, const [(1480, 1, 0.08), (2360, 0.7, 0.06), (610, 0.5, 0.06)]);
  }
  _wusch(p, z, 5.8, 0.4, 0.1, Filter.band(4200, q: 0.6), ein: 0.4);
  return _raum(p, raum: _imFels(3613), hall: 0.34, nach: 1.4);
}

/// Ein Blechdeckel geht ab, und innen liegt Papier.
Bus _dosendeckel(KlangZufall z) {
  final p = Float64List(_n(2.0));
  _knarzt(p, z, 0.03, 0.3, 60, 0.3, f: 1900);
  _stoss(p, z, 0.36, 0.5, 0.004, Filter.band(600, q: 1.2));
  _moden(p, z, 0.36, 0.32, const [(410, 1, 0.07), (1480, 0.8, 0.16), (2360, 0.6, 0.12), (3920, 0.3, 0.07)]);
  for (var k = 0; k < 9; k++) {
    _stoss(p, z, 0.75 + 0.7 * z.naechste(), 0.05 + 0.07 * z.naechste(), 0.004, Filter.band(3000 + 2000 * z.naechste(), q: 0.7));
  }
  return _raum(p, raum: _stube(3614), hall: 0.22, nach: 0.6);
}

/// Sieben Schachfiguren. Der Springer fällt zuerst, und dann eben alle.
Bus _springerfaellt(KlangZufall z) {
  final p = Float64List(_n(3.2));
  void holz(double t, double a, double f) {
    _moden(p, z, t, 0.34 * a, [(f, 1, 0.04), (2.4 * f, 0.6, 0.022), (0.5 * f, 0.3, 0.05)]);
    _stoss(p, z, t, 0.14 * a, 0.001, Filter.hoch(1800));
  }

  for (final (k, t) in const [0.05, 0.42, 0.6, 0.74, 0.85, 0.94, 1.02].indexed) {
    holz(t, 1 - 0.06 * k, 780 + 90.0 * (k * 3 % 5));
  }
  // Einer rollt noch.
  for (var k = 0; k < 11; k++) {
    holz(1.2 + 0.11 * k + 0.006 * k * k, 0.32 - 0.026 * k, 690);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.014, dumpf: 0.6, samen: 3615), hall: 0.26, nach: 0.8);
}

/// Das Geleucht am Brunnen: Die Flamme wackelt, überlegt und bleibt.
Bus _geleuchtan(KlangZufall z) {
  final p = Float64List(_n(5.4));
  _zuendholz(p, z, 0.05, 0.8);
  final atem = Filter.band(420, q: 0.5), wanke = Wanderer(z, 5);
  for (var i = 0; i < _n(4.4); i++) {
    final s = i / musikRate, ueberlegt = 1 - 0.8 * math.exp(-math.pow((s - 0.9) / 0.28, 2));
    p[_n(0.9) + i] += 0.2 * ueberlegt * (0.8 + 0.6 * wanke.schritt()) * atem.schritt(z.rauschen()) * weich(s / 0.2) * weich((4.4 - s) / 1.4);
  }
  for (var k = 0; k < 26; k++) {
    final t = 1.0 + 4.0 * z.naechste();
    _stoss(p, z, t, 0.05 + 0.1 * z.naechste(), 0.0012, Filter.band(2600 + 3000 * z.naechste(), q: 0.9));
  }
  // Das Türchen aus Glas.
  _moden(p, z, 2.7, 0.09, const [(2350, 1, 0.16), (4100, 0.6, 0.09), (880, 0.4, 0.05)]);
  return _raum(p, raum: Raum.neu(1.1, vor: 0.03, dumpf: 0.7, samen: 3616), hall: 0.24, nach: 0.9);
}

/// Die Dohle steht auf dem Kessel und erwartet Tee.
Bus _dohle(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (t, h) in const [(0.05, 1.0), (0.42, 1.06), (1.7, 0.94)]) {
    final hals = Filter.band(1750, q: 1.6), s = Schwinger(z.naechste());
    for (var i = 0; i < _n(0.19); i++) {
      final u = i / _n(0.19), f = h * (900 + 620 * math.sin(math.pi * math.min(1, u * 1.35))), x = s.saege(f) + 0.35 * z.rauschen();
      p[_n(t) + i] += 0.5 * weich(u / 0.08) * weich((1 - u) / 0.4) * (0.7 * hals.schritt(x) + 0.12 * x);
    }
  }
  // Krallen auf Blech, und einmal der Schnabel an die Tülle.
  for (final (t, a) in const [(0.95, 0.5), (1.12, 0.6), (1.26, 0.4), (2.3, 1.0), (2.46, 0.8)]) {
    _moden(p, z, t, 0.13 * a, const [(1240, 1, 0.22), (2780, 0.8, 0.14), (4650, 0.4, 0.07)]);
    _stoss(p, z, t, 0.07 * a, 0.001, Filter.hoch(3500));
  }
  return _raum(p, raum: _stube(3617), hall: 0.24, nach: 0.7);
}

/// Jemand spielt eine Tonleiter auf der Tuba. Beim siebten Ton denkt sie nach.
Bus _tubaleiter(KlangZufall z) {
  final b = Bus(_n(6.4), ring: false);
  for (final (k, m) in const [38, 40, 42, 43, 45, 47, 48, 49, 50].indexed) {
    final t = 0.05 + 0.5 * k + (k > 6 ? 0.42 : 0), kurz = m == 48;
    b.mische(blech(_hz(m), kurz ? 0.7 : (k == 8 ? 1.0 : 0.42), 0.56 + 0.03 * k, z), _n(t), g: 0.5);
  }
  b.addiere(Raum.neu(1.3, vor: 0.05, dumpf: 0.65, samen: 3618).hall(b), 0.32);
  return b..blende(ein: 0.001, aus: 0.5);
}

/// Unten in Silberhau läutet es. In einer Burg merkt man den Abend zuletzt.
Bus _silberhau(KlangZufall z) {
  final p = Float64List(_n(8.6));
  for (var k = 0; k < 6; k++) {
    _turm(p, z, 0.05 + 1.24 * k + 0.02 * z.rauschen(), 392, 0.5 - 0.03 * k, lang: 0.8);
    if (k.isOdd) _turm(p, z, 0.62 + 1.24 * k, 494, 0.24, lang: 0.6);
  }
  final fern = Filter.tief(1900);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.12, dumpf: 0.7, samen: 3619), hall: 0.7, nach: 1.8);
}

/// Auf dem Wehrgang geht eine Tür. Jemand geht auf Strümpfen, und eine Wolke
/// lässt sich Zeit.
Bus _aufstruempfen(KlangZufall z) {
  final p = Float64List(_n(6.2));
  _moden(p, z, 0.05, 0.16, const [(620, 1, 0.05), (1500, 0.5, 0.03)]);
  _angel(p, z, 0.25, 0.9, 0.07, 330, 420, ruck: 13);
  for (final (t, a) in const [(1.5, 1.0), (2.05, 0.9), (2.62, 1.0), (3.15, 0.8), (5.1, 0.7), (5.6, 0.6)]) {
    _stoss(p, z, t, 0.3 * a, 0.03, Filter.tief(210));
    _wusch(p, z, t + 0.02, 0.17, 0.05 * a, Filter.band(1900, q: 0.5));
  }
  _knarzt(p, z, 3.2, 0.32, 26, 0.35, f: 310);
  return _raum(p, raum: Raum.neu(1.8, vor: 0.025, dumpf: 0.62, samen: 3620), hall: 0.4, nach: 1.2);
}

/// Dann zieht sie die Schuhe an und wird wieder Bürgermeisterin.
Bus _schuhean(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final t in const [0.05, 0.75]) {
    _wusch(p, z, t, 0.26, 0.12, Filter.band(1500, q: 0.6), ein: 0.5);
    _stoss(p, z, t + 0.3, 0.55, 0.01, Filter.band(620, q: 0.7));
    _moden(p, z, t + 0.3, 0.3, const [(330, 1, 0.05), (890, 0.6, 0.03), (1900, 0.35, 0.02)]);
  }
  for (var k = 0; k < 9; k++) {
    final t = 1.8 + 0.42 * k, a = math.pow(0.84, k).toDouble();
    _moden(p, z, t, 0.36 * a, const [(420, 1, 0.045), (1180, 0.8, 0.03), (2500, 0.5, 0.016)]);
    _stoss(p, z, t, 0.3 * a, 0.0014, Filter.band(2100, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.028, dumpf: 0.55, samen: 3621), hall: 0.46, nach: 1.3);
}

/// Drüben fällt etwas um. Es klingt nach einem Gurkenglas. Es ist noch ganz.
Bus _gurkenglas(KlangZufall z) {
  final p = Float64List(_n(3.0)), f = Filter.tief(1500);
  for (final (t, a) in const [(0.05, 1.0), (0.3, 0.5), (0.44, 0.3), (0.53, 0.18)]) {
    _moden(p, z, t, 0.4 * a, const [(840, 1, 0.12), (1730, 0.7, 0.1), (2900, 0.4, 0.07), (260, 0.6, 0.08)]);
    _stoss(p, z, t, 0.3 * a, 0.004, Filter.band(700, q: 0.7));
  }
  // Es rollt. Die Gurken rollen mit.
  for (var k = 0; k < 8; k++) {
    _moden(p, z, 0.75 + 0.19 * k + 0.012 * k * k, 0.12 - 0.012 * k, const [(610, 1, 0.09), (1290, 0.5, 0.06)]);
  }
  _wusch(p, z, 0.7, 1.5, 0.12, Filter.band(420, q: 0.8), ein: 0.2);
  for (var i = 0; i < p.length; i++) {
    p[i] = f.schritt(p[i]) * 1.6;
  }
  return _raum(p, raum: _imFels(3622), hall: 0.5, nach: 1.5);
}

/// Sie lachen. Im Berg klingt es, als wären es viel mehr als zwei. Ungefähr acht.
Bus _berglacht(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false)
    ..mische(gelaechter(z, 108, 4), _n(0.05), g: 0.42, lage: -0.4)
    ..mische(gelaechter(z, 224, 6), _n(1.0), g: 0.38, lage: 0.35)
    ..mische(gelaechter(z, 114, 7), _n(1.7), g: 0.44, lage: -0.4)
    ..mische(gelaechter(z, 236, 7), _n(2.6), g: 0.36, lage: 0.35);
  // Fünf Seiten, und jede gibt ein anderes Stück davon zurück.
  for (final (d, g, lage, h) in const [(2.1, 0.2, -0.9, 1.04), (2.5, 0.17, 0.9, 0.96), (2.95, 0.15, -0.6, 1.1), (3.4, 0.12, 0.7, 0.9), (3.9, 0.09, 0.0, 1.0)]) {
    b.mische(gelaechter(z, 150 * h, 6), _n(d), g: g, lage: lage);
  }
  b.addiere(_imFels(3623).hall(b), 0.7);
  return b..blende(ein: 0.002, aus: 1.6);
}

/// Ein Licht kommt näher und schaukelt dabei. Man hört Socken im Wasser.
Bus _sockenbach(KlangZufall z) {
  final p = Float64List(_n(6.8));
  for (var k = 0; k < 8; k++) {
    final t = 0.1 + 0.78 * k + 0.03 * z.rauschen(), a = 0.3 + 0.09 * k;
    _platscht(p, z, t, 0.8 * a);
    _wusch(p, z, t + 0.3, 0.3, 0.12 * a, Filter.band(1700, q: 0.5), ein: 0.5);
    // Der Bügel der Laterne.
    if (k.isOdd) _angel(p, z, t + 0.2, 0.22, 0.07 * a, 1420, 1560, ruck: 21);
  }
  return _raum(p, raum: _imFels(3624), hall: 0.55, nach: 1.6);
}

/// Schlüssel dreiundzwanzig, von innen. Das Gitter schwingt auf, und draußen ist Juni.
Bus _gitterauf(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final (t, a, f) in const [(0.05, 0.5, 2100.0), (0.32, 0.7, 1500.0), (0.62, 1.0, 960.0)]) {
    _moden(p, z, t, 0.3 * a, [(f, 1, 0.06), (2.2 * f, 0.6, 0.04), (260, 0.6, 0.06)]);
    _stoss(p, z, t, 0.2 * a, 0.0016, Filter.band(2600, q: 0.7));
  }
  _angel(p, z, 1.0, 2.3, 0.34, 236, 330, ruck: 17);
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 1.05 + 0.3 * k, 0.05, [(520.0 + 63 * k, 1, 0.5), (1290.0 + 90 * k, 0.6, 0.3)]);
  }
  _moden(p, z, 3.35, 0.5, const [(148, 1, 0.5), (402, 0.7, 0.6), (977, 0.5, 0.5), (1810, 0.25, 0.3)]);
  _stoss(p, z, 3.35, 0.4, 0.02, Filter.tief(420));
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 3625), hall: 0.36, nach: 1.3);
}

/// Er wringt eine Socke aus. Die linke. Er tut es gründlich, wie alles.
Bus _wringt(KlangZufall z) {
  final p = Float64List(_n(3.8));
  _knarzt(p, z, 0.05, 0.9, 38, 0.3, f: 270);
  _wusch(p, z, 0.3, 1.3, 0.34, Filter.band(1900, q: 0.4), ein: 0.25);
  _wusch(p, z, 0.4, 1.2, 0.24, Filter.band(720, q: 0.9), ein: 0.3);
  for (var k = 0; k < 13; k++) {
    final t = 1.5 + 0.09 * k + 0.012 * k * k, f = 900 + 700 * z.naechste();
    var ph = 0.0;
    for (var i = 0; i < _n(0.05) && _n(t) + i < p.length; i++) {
      final s = i / musikRate;
      ph += f * (1 + 14 * s) / musikRate;
      p[_n(t) + i] += 0.24 * math.pow(0.9, k) * math.sin(zweiPi * ph) * weich(s / 0.002) * math.exp(-s / 0.014);
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.5);
}

/// Zwischen dem dritten und dem vierten Zettel fängt ein Vogel an und hört
/// wieder auf. Er hat gemerkt, dass gerade jemand redet.
Bus _vogelpause(KlangZufall z) {
  final p = Float64List(_n(3.6));
  void ruf(double ab, double lang, double f0, double f1, double a) {
    var ph = 0.0;
    for (var i = 0; i < _n(lang) && _n(ab) + i < p.length; i++) {
      final u = i / _n(lang);
      ph += (f0 + (f1 - f0) * u + 60 * math.sin(zweiPi * 26 * i / musikRate)) / musikRate;
      p[_n(ab) + i] += 0.3 * a * math.sin(zweiPi * ph) * weich(u / 0.12) * weich((1 - u) / 0.3);
    }
  }

  for (final (ab, lang, f0, f1, a) in const [(0.1, 0.2, 2350.0, 2780.0, 0.8), (0.36, 0.26, 3150.0, 2500.0, 1.0), (0.68, 0.14, 2650.0, 2900.0, 0.8), (0.9, 0.34, 2200.0, 2450.0, 1.0), (1.3, 0.12, 3500.0, 3900.0, 0.6), (1.46, 0.12, 3500.0, 3850.0, 0.6), (2.0, 0.16, 2350.0, 2700.0, 0.5)]) {
    ruf(ab, lang, f0, f1, a);
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.05, dumpf: 0.7, samen: 3626), hall: 0.4, nach: 1.0);
}

/// Stiefel legt die Tuba weg und geht los, quer durch alle Reihen. Die Leute
/// ziehen die Füße ein.
Bus _durchreihen(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _moden(p, z, 0.05, 0.4, const [(92, 1, 0.3), (233, 0.8, 0.35), (349, 0.5, 0.25), (930, 0.3, 0.15)]);
  _stoss(p, z, 0.05, 0.4, 0.02, Filter.tief(500));
  for (var k = 0; k < 9; k++) {
    final t = 0.9 + 0.66 * k + 0.03 * z.rauschen();
    _kiesschritt(p, z, t, 0.95, teller: 0);
    // Links und rechts rücken Füße.
    for (var m = 0; m < 2; m++) {
      _kiesschritt(p, z, t - 0.24 + 0.3 * z.naechste(), 0.22, teller: 0);
    }
    if (k % 3 == 1) _stuhlknarrt(p, z, t - 0.2, 0.25, 300 + 60.0 * z.naechste(), 0.1);
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.04, dumpf: 0.68, samen: 3627), hall: 0.24, nach: 0.9);
}

/// Dann klatscht jemand, und dann alle, und irgendwo im Tal klatscht es mit.
Bus _hofklatscht(KlangZufall z) {
  final b = Bus(_n(9.6), ring: false), fern = Bus(_n(9.6), ring: false);
  void hand(Bus wohin, double t, double g, double lage, double f) {
    final p = Float64List(_n(0.09));
    _stoss(p, z, 0.001, 1, 0.005, Filter.band(f, q: 0.9));
    _stoss(p, z, 0.001, 0.5, 0.0013, Filter.hoch(2300));
    wohin.mische(Probe.mono(p), _n(t), g: g, lage: lage);
  }

  // Der Erste traut sich noch nicht ganz.
  for (final t in const [0.05, 0.52, 0.95, 1.34]) {
    hand(b, t, 0.5, -0.2, 1050);
  }
  for (var k = 0; k < 120; k++) {
    final ab = 1.2 + 1.6 * math.sqrt(z.naechste()), bis = 6.6 + 2.0 * z.naechste(), takt = 0.2 + 0.1 * z.naechste(), lage = 1.8 * z.naechste() - 0.9, g = 0.07 + 0.12 * z.naechste(), f = 850 + 900 * z.naechste();
    for (var t = ab + takt * z.naechste(); t < bis; t += takt * (0.9 + 0.2 * z.naechste())) {
      hand(b, t, g * weich((bis + 0.6 - t) / 1.6), lage, f);
    }
  }
  // Unten im Tal klatschen fünf vor fünf Radios.
  for (var k = 0; k < 5; k++) {
    for (var t = 4.6 + 0.4 * k; t < 9.3; t += 0.27 + 0.03 * k) {
      hand(fern, t, 0.14, 0.5, 900);
    }
  }
  fern.filtere([() => Filter.tief(1500)]);
  b.addiere(fern);
  b.addiere(Raum.neu(1.5, vor: 0.05, dumpf: 0.62, samen: 3628).hall(b..addiere(fern, 0.4)), 0.3);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Dreiundzwanzig Nägel, dreiundzwanzig Schlüssel. Und dann klingelt das grüne Telefon.
Bus _dreiundzwanzig(KlangZufall z) {
  final p = Float64List(_n(5.6));
  _moden(p, z, 0.05, 0.14, const [(1900, 1, 0.05), (3600, 0.5, 0.03)]);
  for (final (t, a) in const [(0.3, 1.0), (0.44, 0.6), (0.6, 0.4), (0.8, 0.22), (1.03, 0.12)]) {
    _moden(p, z, t, 0.22 * a, const [(2640, 1, 0.5), (4180, 0.7, 0.35), (6350, 0.35, 0.18), (2655, 0.6, 0.45)]);
  }
  _weckerglocke(p, z, 1.5, 1.1, 0.3);
  _weckerglocke(p, z, 3.5, 1.1, 0.3);
  return _raum(p, raum: _stube(3629), hall: 0.24, nach: 0.8);
}

/// Sieben kleine Zettel. Der Wind braucht auch einen.
Bus _zettelwind(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 6; k++) {
    final t = 0.05 + 0.2 * k;
    _wusch(p, z, t, 0.13, 0.16, Filter.band(3400, q: 0.6), ein: 0.4);
    _stoss(p, z, t + 0.12, 0.12, 0.003, Filter.band(1500, q: 0.7));
  }
  _wusch(p, z, 1.3, 1.7, 0.34, Filter.band(620, q: 0.5), ein: 0.35);
  for (var k = 0; k < 12; k++) {
    final u = k / 12;
    _stoss(p, z, 1.65 + 1.1 * u, 0.24 * (1 - u), 0.004, Filter.band(2600 + 900 * u, q: 0.6));
  }
  return _raum(p, raum: _draussen(), hall: 0.2, nach: 0.6);
}
