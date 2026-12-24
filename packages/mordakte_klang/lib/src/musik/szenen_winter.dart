part of 'szenen.dart';

// Der einundzwanzigste Dezember an den Landungsbrücken und der Tag danach: ein gelber
// Kasten, der nicht mehr dasteht, achtundzwanzig Lampen, die alle dasselbe wollen, und
// ein Eimer, in dem kein Hering ist.

/// Der Speicher über der Wartehalle: Dielen, Balken und neun Teppiche.
Raum _speicher(int samen) => Raum.neu(0.75, vor: 0.012, dumpf: 0.78, samen: samen);

/// Auf dem Strom, neben einer Wand aus Eisen.
Raum _vorDerWand(int samen) => Raum.neu(2.4, vor: 0.05, dumpf: 0.55, samen: samen);

/// Die Klappe am gelben Kasten. Innen ist er größer, als man denkt.
void _kastenklappe(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.5 * a, 0.004, Filter.band(1250, q: 0.7));
  _moden(p, z, t, 0.36 * a, [(188 * f, 1, 0.2), (431 * f, 0.8, 0.16), (977 * f, 0.6, 0.12), (1930 * f, 0.35, 0.08), (3240 * f, 0.18, 0.05)]);
}

/// Eis an einer Kette, vom Wasser angestoßen.
void _eisklingelt(Float64List p, KlangZufall z, double t, double a, double f) {
  _moden(p, z, t, 0.2 * a, [(f, 1, 0.5), (2.41 * f, 0.6, 0.3), (3.93 * f, 0.35, 0.18)]);
  _stoss(p, z, t, 0.06 * a, 0.0012, Filter.hoch(4200));
}

/// Der Schieber einer Handlampe von der Seilbahn.
void _lampenschieber(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.4 * a, 0.0016, Filter.band(2300 * f, q: 0.8));
  _moden(p, z, t, 0.2 * a, [(1180 * f, 1, 0.035), (2750 * f, 0.6, 0.03), (520 * f, 0.5, 0.04)]);
}

/// Die Maschine eines Frachters, den man eher spürt: [schlag] Hübe in der Sekunde.
void _frachtermaschine(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) laut, {double schlag = 1.9}) {
  final tief = Filter.tief(95), eisen = Filter.band(210, q: 1.1), wasser = Filter.band(430, q: 0.5), rau = Wanderer(z, 4);
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, ph = s * schlag, u = ph - ph.floorToDouble(), h = math.exp(-u * 4.5) * weich(u / 0.05), x = z.rauschen();
    p[_n(ab) + i] += laut(s) * (0.9 * h * math.sin(zweiPi * 41 * s) + 0.4 * h * math.sin(zweiPi * 62.3 * s) + 1.6 * tief.schritt(x) * (0.4 + 0.6 * h) + 0.32 * eisen.schritt(x) * h + 0.16 * wasser.schritt(x) * (0.8 + 0.2 * rau.schritt()));
  }
}

/// Einundvierzig Stufen, achtundzwanzig Kinder, und alle zählen mit.
Bus _stiegehinauf(KlangZufall z) {
  final b = Bus(_n(5.6), ring: false);
  for (var k = 0; k < 46; k++) {
    final p = Float64List(_n(0.5)), u = k / 45, t = 0.03 + 4.7 * u + 0.06 * z.naechste();
    _stoss(p, z, 0.005, 0.8, 0.014, Filter.tief(320 + 120 * z.naechste()));
    _moden(p, z, 0.005, 0.2, [(128 + 40 * z.naechste(), 1, 0.09), (290 + 60 * z.naechste(), 0.6, 0.06)]);
    if (k % 7 == 3) _knarzt(p, z, 0.02, 0.24, 40, 0.3, f: 520 + 200 * z.naechste());
    b.mische(Probe.mono(p), _n(t), g: (0.5 + 0.5 * z.naechste()) * (0.45 + 0.75 * math.sin(math.pi * (0.15 + 0.7 * u))), lage: -0.8 + 1.5 * u + 0.3 * (z.naechste() - 0.5));
  }
  for (var k = 0; k < 9; k++) {
    b.mische(murmeln(z, 0.9 + 0.6 * z.naechste(), 250 + 90 * z.naechste()), _n(0.2 + 0.48 * k), g: 0.1, lage: 1.4 * z.naechste() - 0.7);
  }
  b.addiere(_speicher(4601).hall(b), 0.4);
  return b..blende(ein: 0.002, aus: 0.7);
}

/// Es macht siebenundzwanzigmal Klapp.
Bus _siebenundzwanzig(KlangZufall z) {
  final p = Float64List(_n(7.6));
  var t = 0.03;
  for (var k = 0; k < 27; k++) {
    _kastenklappe(p, z, t, 0.55 + 0.35 * z.naechste(), f: 0.98 + 0.05 * z.naechste());
    _stoss(p, z, t + 0.06, 0.12, 0.004, Filter.band(1900 - 25.0 * k, q: 0.8));
    t += 0.2 + 0.1 * z.naechste() + (k % 9 == 8 ? 0.22 : 0);
  }
  return _raum(p, raum: _amKai(), hall: 0.22, nach: 0.9);
}

/// Milo macht die Finger auf. Es klingt nicht lauter als bei den anderen.
Bus _klappeinmal(KlangZufall z) {
  final p = Float64List(_n(3.0));
  // Die Karte liegt noch im Schlitz und reibt am Blech.
  _wusch(p, z, 0.02, 0.3, 0.07, Filter.band(2700, q: 0.8), ein: 0.6);
  _stoss(p, z, 0.42, 0.1, 0.006, Filter.band(1700, q: 0.8));
  _kastenklappe(p, z, 0.56, 1.0);
  _kastenklappe(p, z, 0.68, 0.3);
  _kastenklappe(p, z, 0.75, 0.12);
  return _raum(p, raum: _amKai(), hall: 0.3, nach: 1.3);
}

/// Das Wasser hebt die Ketten, und das Eis daran klingelt.
Bus _eisketten(KlangZufall z) {
  final p = Float64List(_n(5.6));
  _platscht(p, z, 0.1, 0.22);
  for (final (ab, zahl) in const [(0.5, 9), (2.7, 6)]) {
    for (var k = 0; k < zahl; k++) {
      _eisklingelt(p, z, ab + 0.13 * k + 0.12 * z.naechste(), 0.4 + 0.6 * z.naechste(), 1650 + 1500 * z.naechste());
    }
  }
  _knarzt(p, z, 1.9, 0.7, 14, 0.12, f: 260);
  return _raum(p, raum: _amKai(), hall: 0.4, nach: 1.3);
}

/// Achtundzwanzig Decken heben und senken sich, nicht ganz im Takt. Und ein Sägewerk.
Bus _saegewerk(KlangZufall z) {
  final b = Bus(_n(8.6), ring: false);
  for (var k = 0; k < 14; k++) {
    final p = Float64List(_n(8.2)), luft = Filter.band(650 + 500 * z.naechste(), q: 0.7), takt = 2.3 + 0.9 * z.naechste(), v = z.naechste();
    for (var i = 0; i < p.length; i++) {
      final u = i / musikRate / takt + v, w = u - u.floorToDouble();
      p[i] = 0.05 * luft.schritt(z.rauschen()) * (w < 0.42 ? math.pow(math.sin(math.pi * w / 0.42), 1.5) : 0.7 * math.pow(math.sin(math.pi * (w - 0.42) / 0.58), 2.2));
    }
    b.mische(Probe.mono(p), 0, g: 0.9, lage: -0.9 + 1.8 * k / 13);
  }
  final s = Float64List(_n(8.4));
  _schnarcht(s, z, 0.1, 2.6, const []);
  _schnarcht(s, z, 2.8, 2.6, const []);
  _schnarcht(s, z, 5.5, 2.7, const [74, 71]);
  b.mische(Probe.mono(s), 0, g: 0.5, lage: 0.55);
  b.addiere(_speicher(4604).hall(b), 0.35);
  return b..blende(ein: 0.5, aus: 0.9);
}

/// Jemand lacht im Schlaf. Jemand fragt im Schlaf etwas. Jemand kaut.
Bus _schlafreden(KlangZufall z) {
  final b = Bus(_n(5.8), ring: false);
  b.mische(gelaechter(z, 420, 3), _n(0.05), g: 0.22, lage: 0.7);
  final frage = Float64List(_n(1.3)), s = Schwinger(z.naechste()), f1 = Filter.band(480, q: 3), f2 = Filter.band(1150, q: 4);
  for (var i = 0; i < frage.length; i++) {
    final u = i / musikRate, silbe = math.pow(math.sin(math.pi * math.min(1, u / 1.15) * 4).abs(), 0.8);
    final x = s.saege(262 * (1 + 0.38 * weich((u - 0.75) / 0.35)));
    frage[i] = 0.3 * silbe * weich((1.15 - u) / 0.1) * (f1.schritt(x) + 0.4 * f2.schritt(x));
  }
  b.mische(Probe.mono(frage), _n(2.0), g: 0.55, lage: 0.9);
  final kaut = Float64List(_n(2.2));
  for (var k = 0; k < 6; k++) {
    _knistert(kaut, z, 0.05 + 0.32 * k, 0.14, 70, 0.16, hoch: 1500);
    _stoss(kaut, z, 0.16 + 0.32 * k, 0.16, 0.012, Filter.tief(420));
  }
  b.mische(Probe.mono(kaut), _n(3.5), g: 0.7, lage: -0.7);
  b.addiere(_speicher(4605).hall(b), 0.4);
  return b..blende(ein: 0.002, aus: 0.8);
}

/// Ein Schlüssel, ein leerer Sack, und davor ist nichts.
Bus _leererSack(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (final (t, a) in const [(0.05, 1.0), (0.16, 0.6), (0.3, 0.4), (1.1, 0.35)]) {
    _moden(p, z, t, 0.13 * a, const [(2480, 1, 0.13), (3910, 0.7, 0.1), (5600, 0.4, 0.06)]);
  }
  _wusch(p, z, 0.5, 0.4, 0.12, Filter.band(950, q: 0.6), ein: 0.35);
  for (var k = 0; k < 4; k++) {
    _wusch(p, z, 1.3 + 0.44 * k, 0.24, 0.1 - 0.015 * k, Filter.band(620 + 90.0 * k, q: 0.7), ein: 0.25);
  }
  _stapft(p, z, 2.9, 0.4);
  return _raum(p, raum: _amKai(), hall: 0.2, nach: 0.8);
}

/// Es poltert auf der Stiege, die Hallentür fliegt auf, und dann stehen
/// sechsundfünfzig Socken im Schnee und bewegen sich nicht.
Bus _stiegepoltert(KlangZufall z) {
  final b = Bus(_n(5.4), ring: false), dumpf = Filter.tief(1100);
  final innen = Float64List(_n(3.0));
  for (var k = 0; k < 52; k++) {
    final t = 0.02 + 2.25 * math.pow(k / 51, 0.85) + 0.03 * z.naechste();
    _stoss(innen, z, t, (0.35 + 0.65 * k / 51) * (0.5 + 0.5 * z.naechste()), 0.018, Filter.tief(260 + 90 * z.naechste()));
  }
  for (var i = 0; i < innen.length; i++) {
    innen[i] = dumpf.schritt(innen[i]);
  }
  b.mische(Probe.mono(innen), 0, g: 0.8, lage: -0.35);
  final tuer = Float64List(_n(1.6));
  _stoss(tuer, z, 0.02, 1.0, 0.012, Filter.band(420, q: 0.6));
  _moden(tuer, z, 0.02, 0.5, const [(84, 1, 0.24), (171, 0.7, 0.18), (420, 0.4, 0.1), (1320, 0.2, 0.06)]);
  _wusch(tuer, z, 0.05, 0.9, 0.16, Filter.band(700, q: 0.5), ein: 0.15);
  b.mische(Probe.mono(tuer), _n(2.35), g: 0.9, lage: -0.2);
  for (var k = 0; k < 16; k++) {
    final p = Float64List(_n(0.5));
    _stapft(p, z, 0.01, 0.5);
    b.mische(Probe.mono(p), _n(2.55 + 0.9 * math.pow(k / 15, 1.3)), g: 0.55 * (1 - 0.035 * k), lage: 1.6 * z.naechste() - 0.8);
  }
  b.addiere(_amKai().hall(b), 0.22);
  return b..blende(ein: 0.002, aus: 1.2);
}

/// „Achtundzwanzig Ärmel. Und meiner.“
Bus _aermelhoch(KlangZufall z) {
  final b = Bus(_n(2.9), ring: false);
  for (var k = 0; k < 28; k++) {
    final p = Float64List(_n(0.6));
    _stoffreibt(p, z, 0.01, 0.26 + 0.12 * z.naechste(), 0.16, f: 900 + 900 * z.naechste());
    b.mische(Probe.mono(p), _n(0.02 + 0.75 * math.pow(z.naechste(), 1.6)), g: 0.4, lage: 1.8 * z.naechste() - 0.9);
  }
  final spaet = Float64List(_n(0.8));
  _stoffreibt(spaet, z, 0.01, 0.42, 0.2, f: 720);
  b.mische(Probe.mono(spaet), _n(1.7), g: 0.7);
  b.addiere(_speicher(4608).hall(b), 0.35);
  return b..blende(ein: 0.002, aus: 0.5);
}

/// Walter und jemand, der gern fragt, rollen Teppich Nummer drei aus. In der Mitte ist er hart.
Bus _kastenrollt(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (final (ab, lang, a) in const [(0.05, 0.9, 1.0), (1.15, 0.85, 0.95), (2.2, 0.7, 0.9)]) {
    _wusch(p, z, ab, lang, 0.26 * a, Filter.band(420, q: 0.5), ein: 0.55);
    _wusch(p, z, ab + 0.1, lang - 0.1, 0.07 * a, Filter.band(1900, q: 0.6), ein: 0.6);
    _stoss(p, z, ab + lang, 0.6 * a, 0.03, Filter.tief(170));
  }
  // Eisen auf Diele, durch Wolle hindurch, und innen rutscht Post.
  _stoss(p, z, 2.92, 1.1, 0.03, Filter.tief(210));
  _moden(p, z, 2.92, 0.5, const [(92, 1, 0.3), (188, 0.8, 0.34), (431, 0.5, 0.26), (977, 0.25, 0.16)]);
  _wusch(p, z, 3.05, 0.5, 0.07, Filter.band(2100, q: 0.7), ein: 0.3);
  _moden(p, z, 3.5, 0.1, const [(188, 1, 0.3), (431, 0.5, 0.2)]);
  return _raum(p, raum: _speicher(4609), hall: 0.3, nach: 0.8);
}

/// „Das hier ist eine Leerung.“ Klick, und dann ein ganzer Berg.
Bus _leerung(KlangZufall z) {
  final p = Float64List(_n(4.8));
  _moden(p, z, 0.05, 0.1, const [(2480, 1, 0.1), (3910, 0.6, 0.08)]);
  _wusch(p, z, 0.12, 0.2, 0.05, Filter.band(2300, q: 1.2), ein: 0.4);
  _stoss(p, z, 0.62, 0.8, 0.003, Filter.band(1500, q: 0.8));
  _moden(p, z, 0.62, 0.32, const [(610, 1, 0.08), (1420, 0.8, 0.07), (2900, 0.5, 0.05)]);
  _angel(p, z, 0.95, 0.5, 0.05, 620, 840);
  _wusch(p, z, 1.5, 1.6, 0.24, Filter.band(1500, q: 0.5), ein: 0.35);
  for (var k = 0; k < 40; k++) {
    final t = 1.5 + 1.7 * math.pow(z.naechste(), 0.8);
    _stoss(p, z, t, 0.22 * z.naechste(), 0.004, Filter.band(1200 + 2200 * z.naechste(), q: 0.8));
  }
  // Der dicke Umschlag kommt zuletzt, und dann noch ein Zettel.
  _stoss(p, z, 3.25, 0.4, 0.014, Filter.band(520, q: 0.7));
  _wusch(p, z, 3.6, 0.5, 0.035, Filter.band(3000, q: 0.7), ein: 0.5);
  _stoss(p, z, 4.15, 0.05, 0.004, Filter.band(2600, q: 0.8));
  return _raum(p, raum: _speicher(4610), hall: 0.25, nach: 0.6);
}

/// Es ist kurz still. Dann lacht Carla, und dann lacht der ganze Speicher.
Bus _speicherlacht(KlangZufall z) {
  final b = Bus(_n(6.6), ring: false)..mische(gelaechter(z, 430, 5), _n(0.02), g: 0.5, lage: 0.5);
  for (var k = 0; k < 17; k++) {
    final f = k < 12 ? 270 + 170 * z.naechste() : 105 + 95 * z.naechste();
    b.mische(gelaechter(z, f, 5 + (4 * z.naechste()).floor()), _n(0.75 + 1.9 * z.naechste()), g: 0.13 + 0.1 * z.naechste(), lage: 1.8 * z.naechste() - 0.9);
  }
  // Milo lacht am längsten.
  b.mische(gelaechter(z, 300, 9), _n(2.7), g: 0.4, lage: -0.45);
  b.addiere(_speicher(4611).hall(b), 0.45);
  return b..blende(ein: 0.001, aus: 1.1);
}

/// Sie hält den Umschlag mit dem Daumen fest. Dann nimmt sie den Daumen weg.
Bus _lesezeichen(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stoffreibt(p, z, 0.05, 0.3, 0.06, f: 1500);
  for (var k = 0; k < 9; k++) {
    _stoss(p, z, 0.55 + 0.03 * k, 0.09, 0.003, Filter.band(2300 + 150.0 * k, q: 0.9));
  }
  _wusch(p, z, 1.05, 0.6, 0.12, Filter.band(2600, q: 0.7), ein: 0.7);
  _stoss(p, z, 1.9, 0.5, 0.012, Filter.tief(320));
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Frau Ohlsen setzt sich auf einen Farbtopf. Es ist zum Glück einer mit Deckel.
Bus _farbtopf(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _stoffreibt(p, z, 0.02, 0.4, 0.09, f: 800);
  _eimerblech(p, z, 0.5, 0.55, f: 1.7);
  _stoss(p, z, 0.5, 0.6, 0.02, Filter.tief(240));
  _moden(p, z, 0.72, 0.14, const [(530, 1, 0.12), (1240, 0.6, 0.08)]);
  // Innen schwappt Blau.
  _blase(p, z, 0.95, 0.25, 190, lang: 0.16);
  _blase(p, z, 1.25, 0.16, 170, lang: 0.14);
  return _raum(p, raum: _stube(4613), hall: 0.25, nach: 0.6);
}

/// Aus dem Zucker ist ein Strom geworden, und ein Keks fährt darauf. Bis Oskar kommt.
Bus _keksfaehrt(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _wusch(p, z, 0.05, 1.3, 0.07, Filter.band(3300, q: 0.7), ein: 0.5);
  _knistert(p, z, 0.05, 1.35, 60, 0.08, hoch: 3600);
  _stoss(p, z, 1.65, 0.6, 0.004, Filter.band(1700, q: 0.7));
  for (var k = 0; k < 4; k++) {
    _knistert(p, z, 1.85 + 0.34 * k, 0.16, 90, 0.2, hoch: 1700);
  }
  return _raum(p, raum: _speicher(4614), hall: 0.18, nach: 0.4);
}

/// Herr Pfennigsdorf bügelt eine Flagge, und zwar sehr gründlich.
Bus _buegelt(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _stoss(p, z, 0.05, 0.5, 0.02, Filter.tief(300));
  _moden(p, z, 0.05, 0.16, const [(340, 1, 0.1), (910, 0.6, 0.07)]);
  _wusch(p, z, 0.12, 0.9, 0.2, Filter.hoch(3800), ein: 0.12);
  _stoffreibt(p, z, 0.5, 0.8, 0.13, f: 850);
  _stoffreibt(p, z, 1.45, 0.75, 0.12, f: 780);
  _wusch(p, z, 1.6, 0.5, 0.06, Filter.hoch(4200), ein: 0.2);
  // Viermal, Kante auf Kante.
  for (var k = 0; k < 4; k++) {
    _stoffreibt(p, z, 2.5 + 0.42 * k, 0.24, 0.13 - 0.015 * k, f: 1000 - 90.0 * k);
    _stoss(p, z, 2.74 + 0.42 * k, 0.3, 0.012, Filter.band(420, q: 0.7));
  }
  return _raum(p, raum: _stube(4615), hall: 0.18, nach: 0.4);
}

/// So schwer wie ein sehr freundlicher Hund.
Bus _seilschwer(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (var k = 0; k < 4; k++) {
    final t = 0.05 + 0.72 * k;
    _wusch(p, z, t, 0.5, 0.2, Filter.band(620 + 40.0 * k, q: 0.6), ein: 0.5);
    _knarzt(p, z, t + 0.1, 0.32, 34, 0.25, f: 380);
    _stoss(p, z, t + 0.5, 0.7, 0.028, Filter.tief(200));
  }
  return _raum(p, raum: _speicher(4616), hall: 0.22, nach: 0.5);
}

/// Der Eimer von Frau Tams: ausgeleert, ausgewischt, und noch einmal. Hilft nichts.
Bus _heringseimer(KlangZufall z) {
  final p = Float64List(_n(5.0));
  _wusch(p, z, 0.03, 0.9, 0.3, Filter.band(900, q: 0.5), ein: 0.2);
  _wusch(p, z, 0.2, 1.5, 0.16, Filter.hoch(4200), ein: 0.12);
  for (final (t, a) in const [(0.12, 0.4), (0.4, 0.3), (0.62, 0.25)]) {
    _platscht(p, z, t, a);
  }
  for (var k = 0; k < 5; k++) {
    _wusch(p, z, 1.9 + 0.26 * k, 0.2, 0.09, Filter.band(1300 + 200.0 * (k % 2), q: 0.8), ein: 0.4);
  }
  _eimerblech(p, z, 3.4, 0.45, f: 1.25);
  _stoss(p, z, 4.05, 0.9, 0.006, Filter.band(850, q: 0.7));
  _eimerblech(p, z, 4.05, 0.7, f: 1.45);
  return _raum(p, raum: _stube(4617), hall: 0.2, nach: 0.6);
}

/// Sie ist noch in Folie. „Müsste jetzt passen.“
Bus _westefolie(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _stoffreibt(p, z, 0.02, 0.5, 0.12, f: 700);
  _knistert(p, z, 0.6, 1.0, 85, 0.26, hoch: 2600);
  _knistert(p, z, 1.9, 0.7, 60, 0.18, hoch: 3000);
  _wusch(p, z, 0.7, 0.8, 0.05, Filter.band(3600, q: 0.7), ein: 0.5);
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.3);
}

/// Alle drei Schnallen. Er macht sie selbst zu.
Bus _schnallendrei(KlangZufall z) {
  final p = Float64List(_n(2.7));
  for (final (k, t) in const [0.35, 1.05, 1.8].indexed) {
    _wusch(p, z, t - 0.26, 0.24, 0.08, Filter.band(1700, q: 0.8), ein: 0.7);
    _stoss(p, z, t, 0.55, 0.002, Filter.band(2100, q: 0.7));
    _moden(p, z, t, 0.26, [(1240 + 40.0 * k, 1, 0.03), (2650, 0.7, 0.025), (540, 0.5, 0.03)]);
    _moden(p, z, t + 0.025, 0.14, const [(1620, 1, 0.03), (3300, 0.5, 0.02)]);
  }
  return _raum(p, raum: _stube(4619), hall: 0.18, nach: 0.4);
}

/// Handlampen von der Seilbahn, in vier Reihen. Herr Wenk hat sie gezählt.
Bus _lampenkiste(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _stoss(p, z, 0.05, 0.9, 0.03, Filter.tief(230));
  _moden(p, z, 0.05, 0.3, const [(112, 1, 0.14), (260, 0.6, 0.09)]);
  for (var k = 0; k < 20; k++) {
    _moden(p, z, 0.07 + 0.3 * math.pow(z.naechste(), 1.5), 0.06 * z.naechste(), [(1500 + 1500 * z.naechste(), 1, 0.1), (3400 + 900 * z.naechste(), 0.5, 0.06)]);
  }
  _angel(p, z, 0.8, 0.45, 0.08, 420, 560);
  _stoffreibt(p, z, 1.4, 0.4, 0.1, f: 900);
  for (final t in const [2.1, 2.45, 2.75]) {
    _moden(p, z, t, 0.1, [(1700 + 300 * z.naechste(), 1, 0.14), (3900, 0.5, 0.08)]);
    _lampenschieber(p, z, t + 0.14, 0.45);
  }
  return _raum(p, raum: _stube(4620), hall: 0.22, nach: 0.6);
}

/// Vierzehn links, vierzehn rechts, und alle [an] oder aus. Alle zugleich, beinahe.
Bus _reiheschaltet(KlangZufall z, {required bool an}) {
  final b = Bus(_n(an ? 1.5 : 2.4), ring: false);
  for (var k = 0; k < 28; k++) {
    final p = Float64List(_n(0.4));
    _lampenschieber(p, z, 0.005, 0.8, f: (an ? 1.0 : 0.86) * (0.92 + 0.16 * z.naechste()));
    b.mische(Probe.mono(p), _n(0.03 + 0.045 * z.naechste() + (k == 18 ? 0.16 : 0)), g: 0.42, lage: -0.95 + 1.9 * k / 27);
  }
  if (!an) {
    // Es ist sehr dunkel und sehr still. Oskar kaut nicht einmal.
    final w = Float64List(_n(2.2));
    _platscht(w, z, 1.2, 0.1);
    b.mische(Probe.mono(w), 0, g: 0.7);
  }
  b.addiere(_amKai().hall(b), 0.18);
  return b..blende(ein: 0.001, aus: 0.6);
}

/// Achtundzwanzig Lampen gehen an.
Bus _lampenan28(KlangZufall z) => _reiheschaltet(z, an: true);

/// Achtundzwanzig Lampen gehen aus.
Bus _lampenaus28(KlangZufall z) => _reiheschaltet(z, an: false);

/// Erst ein Licht. Dann eine Wand. Sie kommt ganz langsam zwischen den Kränen hervor.
Bus _esperanza(KlangZufall z) {
  final p = Float64List(_n(10.0));
  _frachtermaschine(p, z, 0, 9.8, (s) => 0.5 * weich(s / 6.5) * weich((9.8 - s) / 1.4), schlag: 1.75);
  _schiffstutet(p, z, 3.2, 3.0, 87.3, 0.42);
  final bug = Filter.band(620, q: 0.4);
  for (var i = _n(4); i < p.length; i++) {
    final s = i / musikRate - 4;
    p[i] += 0.1 * weich(s / 4) * weich((5.8 - s) / 1.4) * bug.schritt(z.rauschen()) * (0.8 + 0.2 * math.sin(zweiPi * 0.45 * s));
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.09, dumpf: 0.7, samen: 4623), hall: 0.45, nach: 2.0);
}

/// Die sieben b schreit so laut, dass drüben am anderen Ufer ein Hund bellt.
Bus _hundantwortet(KlangZufall z) {
  final b = Bus(_n(6.8), ring: false);
  for (var k = 0; k < 20; k++) {
    var t = 0.02 + 0.22 * z.naechste();
    for (var m = 0; m < 2 + k % 2; m++) {
      final lang = 0.65 + 0.5 * z.naechste();
      b.mische(_hurra(z, 330 + 150 * z.naechste(), lang, mund: 900 + 300 * z.naechste()), _n(t), g: 0.11 * (1 - 0.18 * m), lage: 1.9 * z.naechste() - 0.95);
      t += lang + 0.08 + 0.2 * z.naechste();
    }
  }
  final hund = Float64List(_n(2.4)), weit = Filter.tief(1500);
  for (final (ab, f) in const [(0.05, 250.0), (0.42, 262.0), (1.25, 244.0)]) {
    _hundelaut(hund, z, ab, 0.2, 0.8, (u) => f * (1 + 0.5 * math.sin(math.pi * math.min(1, 1.5 * u)) - 0.2 * u), rau: 0.6, mund: 760);
  }
  for (var i = 0; i < hund.length; i++) {
    hund[i] = weit.schritt(hund[i]);
  }
  b.mische(Probe.mono(hund), _n(4.0), g: 0.17, lage: 0.75);
  b.addiere(Raum.neu(2.2, vor: 0.12, dumpf: 0.66, samen: 4624).hall(b), 0.42);
  return b..blende(ein: 0.001, aus: 1.4);
}

/// Dreimal klopfen, dann Moin sagen. Dann springt sie an.
Bus _friedaspringt(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (var k = 0; k < 3; k++) {
    _stoss(p, z, 0.05 + 0.34 * k, 0.7, 0.008, Filter.band(520, q: 0.7));
    _moden(p, z, 0.05 + 0.34 * k, 0.3, const [(176, 1, 0.12), (395, 0.7, 0.09), (1020, 0.3, 0.05)]);
  }
  _diesel(p, z, 1.85, 4.4, (s) => s < 0.25 ? -0.6 + 2.0 * s : -0.85 + 0.15 * math.exp(-(s - 0.25) / 0.5), (s) => 0.55 * weich(s / 0.05) * (1 + 0.5 * math.exp(-s / 0.3)) * weich((4.4 - s) / 1.0));
  _stoss(p, z, 1.86, 0.9, 0.03, Filter.tief(260));
  _platscht(p, z, 3.4, 0.3);
  _platscht(p, z, 4.6, 0.26);
  return _raum(p, raum: _amKai(), hall: 0.2, nach: 0.8);
}

/// Weiß und rot. Seine Hände wissen noch, wie es geht.
Bus _flaggehoch(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (var k = 0; k < 6; k++) {
    final t = 0.05 + 0.4 * k;
    _wusch(p, z, t, 0.26, 0.1, Filter.band(1400, q: 0.8), ein: 0.4);
    _quietscht(p, z, t + 0.04, 0.16, 0.035, 1250 + 25.0 * k, 1420 + 25.0 * k);
  }
  _stoss(p, z, 2.5, 0.35, 0.008, Filter.band(620, q: 0.8));
  final tuch = Filter.band(480, q: 0.6), saum = Filter.hoch(2200);
  for (var i = _n(2.55); i < p.length; i++) {
    final s = i / musikRate - 2.55, h = math.pow(math.sin(zweiPi * 3.4 * s + 1.4 * math.sin(zweiPi * 0.8 * s)).abs(), 4), x = z.rauschen();
    p[i] += weich(s / 0.2) * weich((2.2 - s) / 0.7) * h * (0.45 * tuch.schritt(x) + 0.05 * saum.schritt(x));
  }
  return _raum(p, raum: _draussen(), hall: 0.16, nach: 0.5);
}

/// Auf einmal ist da kein Himmel mehr. Tjark legt sie daneben, als wollte er niemanden wecken.
Bus _eisenwand(KlangZufall z) {
  final p = Float64List(_n(9.2));
  _frachtermaschine(p, z, 0, 9.0, (s) => 0.6 * weich(s / 2.4) * weich((9.0 - s) / 1.4));
  // Der Fender wird ganz langsam zusammengedrückt.
  _knarzt(p, z, 3.6, 2.2, 26, 0.4, f: 240);
  _wusch(p, z, 3.6, 2.0, 0.1, Filter.band(300, q: 0.8), ein: 0.6);
  _moden(p, z, 5.7, 0.4, const [(47, 1, 1.4), (71, 0.7, 1.2), (118, 0.5, 0.9), (203, 0.25, 0.6)]);
  for (final (t, a) in const [(1.2, 0.3), (2.6, 0.4), (4.4, 0.35), (6.6, 0.4), (7.7, 0.3)]) {
    _platscht(p, z, t, a);
  }
  return _raum(p, raum: _vorDerWand(4627), hall: 0.4, nach: 1.4);
}

/// Hein wirft. Beim ersten Mal. Oben hält sie jemand fest.
Bus _leinewurf(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (var k = 0; k < 3; k++) {
    _wusch(p, z, 0.05 + 0.4 * k, 0.34, 0.1 + 0.05 * k, Filter.band(700 + 120.0 * k, q: 0.8), ein: 0.6);
  }
  _wusch(p, z, 1.2, 1.1, 0.22, Filter.band(1300, q: 0.7), ein: 0.2);
  for (var k = 0; k < 14; k++) {
    _stoss(p, z, 1.3 + 0.07 * k, 0.09 * (1 - 0.05 * k), 0.004, Filter.band(900 + 60.0 * k, q: 0.8));
  }
  _moden(p, z, 2.4, 0.3, const [(214, 1, 0.3), (530, 0.6, 0.22), (1310, 0.3, 0.14)]);
  _stoss(p, z, 2.4, 0.4, 0.008, Filter.band(1000, q: 0.7));
  final pfiff = _gepfiffen(z, const [(86, 0.5), (91, 0.7)], 0.3);
  for (var i = 0; i < pfiff.length && _n(3.1) + i < p.length; i++) {
    p[_n(3.1) + i] += 0.14 * pfiff[i];
  }
  return _raum(p, raum: _vorDerWand(4628), hall: 0.36, nach: 1.2);
}

/// Ruckweise, immer an der Wand entlang. Einmal stößt er an.
Bus _eimerhinauf(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (var k = 0; k < 7; k++) {
    final t = 0.05 + 0.78 * k;
    _wusch(p, z, t, 0.42, 0.11 - 0.008 * k, Filter.band(1150, q: 0.7), ein: 0.4);
    _knarzt(p, z, t + 0.12, 0.3, 30, 0.2 - 0.016 * k, f: 640);
    _moden(p, z, t + 0.44, 0.06 * (1 - 0.09 * k), const [(890, 1, 0.12), (1720, 0.6, 0.08)]);
  }
  _eimerblech(p, z, 2.95, 1.0, f: 1.2);
  _moden(p, z, 2.95, 0.4, const [(63, 1, 1.0), (118, 0.7, 0.8), (241, 0.4, 0.5)]);
  _eimerblech(p, z, 3.22, 0.35, f: 1.2);
  _stoss(p, z, 5.7, 0.2, 0.012, Filter.band(520, q: 0.7));
  return _raum(p, raum: _vorDerWand(4629), hall: 0.42, nach: 1.4);
}

/// Der Matrose macht den Deckel auf und riecht daran.
Bus _deckelriecht(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _eimerblech(p, z, 0.05, 0.5, f: 1.45);
  _wusch(p, z, 0.1, 0.25, 0.08, Filter.band(1500, q: 0.8), ein: 0.4);
  for (final t in const [0.9, 1.35]) {
    _wusch(p, z, t, 0.32, 0.12, Filter.band(1900, q: 0.8), ein: 0.7);
  }
  _wusch(p, z, 1.95, 0.6, 0.1, Filter.band(900, q: 0.6), ein: 0.15);
  // Zwei Finger, eine Karte.
  _stoss(p, z, 2.85, 0.16, 0.004, Filter.band(2600, q: 0.8));
  _wusch(p, z, 2.86, 0.3, 0.05, Filter.band(2900, q: 0.8), ein: 0.3);
  return _raum(p, raum: _vorDerWand(4630), hall: 0.28, nach: 0.9);
}

/// Eine Flocke fällt auf die Karte. Er pustet sie weg, wie von etwas, das schläft.
Bus _flockefort(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stoss(p, z, 0.1, 0.035, 0.004, Filter.hoch(4800));
  _wusch(p, z, 0.85, 0.75, 0.12, Filter.band(1500, q: 0.6), ein: 0.35);
  _wusch(p, z, 0.95, 0.5, 0.03, Filter.hoch(5200), ein: 0.4);
  return _raum(p, raum: _draussen(), hall: 0.14, nach: 0.6);
}

/// Er nimmt die Lampe vom Haken und hält sie hinaus. Einmal lang, zweimal kurz. Kurz, lang.
/// [fern] blinkt es dort, wo der Strom breit wird, und man hört nur noch die Tonne.
Bus _gibtDa(KlangZufall z, {bool fern = false}) {
  final p = Float64List(_n(fern ? 7.4 : 6.6));
  if (!fern) {
    _moden(p, z, 0.05, 0.16, const [(1430, 1, 0.3), (2890, 0.6, 0.2), (4700, 0.3, 0.12)]);
    _quietscht(p, z, 0.3, 0.3, 0.03, 900, 1040);
    _quietscht(p, z, 0.75, 0.26, 0.022, 1020, 930);
  }
  // Dieselben Zeiten wie im Bild an der Reling: Dort fällt das Licht im selben Augenblick aufs Wasser.
  for (final (k, (t, d)) in const [(1.536, 0.77), (2.624, 0.256), (3.2, 0.256), (4.288, 0.256), (4.864, 0.77)].indexed) {
    final m = k < 3 ? 74 : 81;
    if (!fern) {
      _lampenschieber(p, z, t, 0.75);
      _lampenschieber(p, z, t + d, 0.5, f: 0.88);
    }
    // So hört ein Kind ein Licht.
    final i0 = _n(t + 0.01), f = frequenz(m);
    for (var i = 0; i < _n(d + 0.7) && i0 + i < p.length; i++) {
      final s = i / musikRate, h = weich(s / 0.03) * (s < d ? 1 : math.exp(-(s - d) / 0.05));
      p[i0 + i] += (fern ? 0.075 : 0.06) * h * (math.sin(zweiPi * f * s) + 0.3 * math.sin(zweiPi * 2.003 * f * s) + 0.12 * math.sin(zweiPi * 3.01 * f * s));
    }
  }
  if (fern) {
    for (final (ab, a) in const [(0.1, 0.5), (2.6, 0.32), (5.0, 0.4)]) {
      _moden(p, z, ab, 0.16 * a, const [(392, 1, 2.2), (941, 0.5, 1.4), (1610, 0.25, 0.8)]);
    }
    _platscht(p, z, 0.6, 0.12);
    _platscht(p, z, 4.2, 0.1);
  }
  return _raum(p, raum: fern ? Raum.neu(3.0, vor: 0.1, dumpf: 0.6, samen: 4633) : _vorDerWand(4632), hall: fern ? 0.6 : 0.18, nach: fern ? 2.2 : 1.4);
}

/// „Da.“
Bus _lampeda(KlangZufall z) => _gibtDa(z);

/// Vielleicht ist es nur eine Tonne.
Bus _tonneblinkt(KlangZufall z) => _gibtDa(z, fern: true);

/// „Hier spricht der Zoll!“ Vorher muss es sich räuspern.
Bus _megafon(KlangZufall z) {
  final p = Float64List(_n(3.0)), horn = Filter.band(1450, q: 1.1), rausch = Filter.band(1900, q: 0.8);
  _stoss(p, z, 0.05, 0.6, 0.003, Filter.band(1500, q: 0.8));
  var ph = 0.0;
  for (var i = _n(0.1); i < _n(2.5); i++) {
    final s = i / musikRate - 0.1, f = 1720 + 260 * weich((s - 0.3) / 0.5) - 420 * weich((s - 0.95) / 0.2);
    ph += f / musikRate;
    p[i] += 0.05 * rausch.schritt(z.rauschen()) * weich(s / 0.03) + 0.13 * math.pow(weich((s - 0.25) / 0.6), 2) * weich((1.12 - s) / 0.09) * math.sin(zweiPi * ph + 0.8 * math.sin(zweiPi * ph));
  }
  for (final t in const [1.6, 1.85]) {
    _wusch(p, z, t, 0.2, 0.35, horn, ein: 0.3);
  }
  _stoss(p, z, 2.5, 0.35, 0.003, Filter.band(1500, q: 0.8));
  return _raum(p, raum: Raum.neu(1.9, vor: 0.14, dumpf: 0.55, samen: 4634), hall: 0.4, nach: 1.2);
}

/// Er kommt die Leiter herunter, rückwärts, Sprosse für Sprosse. Dann ist da ein Deck.
Bus _leiterherunter(KlangZufall z) {
  final p = Float64List(_n(8.0));
  for (var k = 0; k < 9; k++) {
    final t = 0.05 + 0.66 * k + 0.05 * z.naechste(), a = 0.35 + 0.06 * k;
    _moden(p, z, t, 0.3 * a, [(236 + 20 * z.naechste(), 1, 0.1), (610, 0.7, 0.07), (1370, 0.35, 0.05)]);
    _stoss(p, z, t, 0.4 * a, 0.008, Filter.band(480, q: 0.7));
    _knarzt(p, z, t + 0.12, 0.36, 24, 0.3 * a, f: 430);
    if (k % 3 == 1) _moden(p, z, t + 0.05, 0.12 * a, const [(63, 1, 0.8), (118, 0.7, 0.6)]);
  }
  for (final (t, a) in const [(6.35, 1.0), (6.62, 0.85)]) {
    _stoss(p, z, t, a, 0.022, Filter.tief(230));
    _moden(p, z, t, 0.34 * a, const [(92, 1, 0.16), (198, 0.7, 0.12), (440, 0.3, 0.07)]);
  }
  _platscht(p, z, 7.1, 0.2);
  return _raum(p, raum: _vorDerWand(4635), hall: 0.32, nach: 1.2);
}

/// Einmal, zweimal. Dann macht sie vorn einen Knoten. Der hält aber nicht.
Bus _schal(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (t, l) in const [(0.05, 0.6), (0.8, 0.6), (1.65, 0.32), (2.1, 0.36)]) {
    _stoffreibt(p, z, t, l, 0.15, f: 620 + 160 * z.naechste());
    _knistert(p, z, t, l, 26, 0.03, hoch: 2200);
  }
  return _raum(p, raum: _draussen(), hall: 0.1, nach: 0.4);
}

/// Es dauert lange. Dann ist die Wand zu Ende, und auf einmal sieht man wieder die Stadt.
Bus _wandvorbei(KlangZufall z) {
  final p = Float64List(_n(10.4));
  _frachtermaschine(p, z, 0, 10.2, (s) => 0.6 * weich(s / 0.8) * (1 - 0.92 * weich((s - 4.2) / 2.6)) * weich((10.2 - s) / 2));
  final schraube = Filter.band(300, q: 0.6), schaum = Filter.band(1300, q: 0.4);
  for (var i = _n(3.6); i < _n(9.6); i++) {
    final s = i / musikRate - 3.6, h = weich(s / 1.6) * math.exp(-math.max(0, s - 1.8) / 1.4), x = z.rauschen();
    p[i] += h * (0.4 * schraube.schritt(x) * (0.65 + 0.35 * math.sin(zweiPi * 1.9 * s)) + 0.08 * schaum.schritt(x));
  }
  for (final (t, a) in const [(5.8, 0.5), (6.9, 0.45), (8.0, 0.36), (9.0, 0.26)]) {
    _platscht(p, z, t, a);
  }
  _schiffstutet(p, z, 7.6, 1.6, 87.3, 0.16);
  return _raum(p, raum: _amKai(), hall: 0.45, nach: 1.8);
}

/// Einundvierzig Portionen. Es geht genau auf.
Bus _einundvierzig(KlangZufall z) {
  final b = Bus(_n(6.2), ring: false);
  for (var k = 0; k < 26; k++) {
    final p = Float64List(_n(0.7)), t = 0.04 + 5.1 * k / 26 + 0.12 * z.naechste();
    _moden(p, z, 0.01, 0.16, [(1500 + 900 * z.naechste(), 1, 0.16), (3100 + 900 * z.naechste(), 0.6, 0.1), (5200, 0.25, 0.06)]);
    if (k % 3 == 0) _stoss(p, z, 0.12, 0.35, 0.02, Filter.band(420, q: 0.7));
    b.mische(Probe.mono(p), _n(t), g: 0.35 + 0.35 * z.naechste(), lage: 1.6 * z.naechste() - 0.8);
  }
  for (var k = 0; k < 9; k++) {
    b.mische(murmeln(z, 1.6 + z.naechste(), k.isEven ? 270 + 70 * z.naechste() : 120 + 70 * z.naechste()), _n(0.2 + 0.42 * k), g: 0.13, lage: 1.8 * z.naechste() - 0.9);
  }
  final pf = Float64List(_n(5.8));
  _wusch(pf, z, 0, 5.6, 0.06, Filter.hoch(4300), ein: 0.1);
  b.mische(Probe.mono(pf), 0, g: 0.8, lage: -0.5);
  b.addiere(_stube(4637).hall(b), 0.35);
  return b..blende(ein: 0.02, aus: 1.0);
}

/// Elf Karten, mit einem Gummiband zusammengehalten. Und eine, von der keiner weiß.
Bus _gummiband(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _knarzt(p, z, 0.05, 0.4, 60, 0.12, f: 1300);
  _stoss(p, z, 0.55, 0.5, 0.004, Filter.band(1500, q: 0.8));
  for (var i = 0; i < _n(0.35); i++) {
    final s = i / musikRate;
    p[_n(0.55) + i] += 0.22 * math.exp(-s / 0.06) * math.sin(zweiPi * (190 * s - 90 * s * s));
  }
  for (var k = 0; k < 11; k++) {
    _wusch(p, z, 0.95 + 0.13 * k, 0.1, 0.09, Filter.band(2300 + 60.0 * k, q: 0.9), ein: 0.3);
    _stoss(p, z, 1.04 + 0.13 * k, 0.12, 0.003, Filter.band(1500, q: 0.8));
  }
  return _raum(p, raum: _stube(4638), hall: 0.14, nach: 0.4);
}

/// Walter pfeift, ganz unschuldig. Er kann gar nicht pfeifen.
Bus _walterpfeift(KlangZufall z) {
  final p = Float64List(_n(3.6)), luft = Filter.band(2300, q: 1.6), schmal = Filter.band(1750, q: 7);
  var ph = 0.0;
  for (final (ab, lang, m, ton) in const [(0.05, 0.35, 88, 0.2), (0.48, 0.3, 90, 0.05), (0.85, 0.55, 87, 0.45), (1.55, 0.3, 91, 0.0), (1.95, 0.9, 88, 0.3)]) {
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, u = s / lang, h = math.sin(math.pi * u), x = z.rauschen();
      ph += frequenz(m + 0.7 * math.sin(zweiPi * 3.1 * s) - 1.2 * u) / musikRate;
      p[_n(ab) + i] += h * (0.17 * luft.schritt(x) + 0.12 * schmal.schritt(x) + 0.11 * ton * math.sin(zweiPi * ph) * weich((math.sin(zweiPi * 9 * s) + 0.7) / 0.5));
    }
  }
  return _raum(p, raum: _stube(4639), hall: 0.2, nach: 0.5);
}

/// Es wird eng auf der Bank. Es ist auch gleich viel wärmer.
Bus _bankdrei(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _wusch(p, z, 0.03, 0.5, 0.1, Filter.band(1100, q: 0.6), ein: 0.4);
  _stoss(p, z, 0.75, 0.6, 0.03, Filter.tief(260));
  _knarzt(p, z, 0.78, 0.5, 20, 0.35, f: 330);
  for (final t in const [1.45, 1.9, 2.4]) {
    _stoffreibt(p, z, t, 0.36, 0.13, f: 700 + 300 * z.naechste());
  }
  _knarzt(p, z, 2.0, 0.5, 14, 0.22, f: 290);
  _stapft(p, z, 2.8, 0.35);
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.5);
}

// Drei Lieder, die jedes Kind kann, alle aus dem 19. Jahrhundert oder älter:
// „O Tannenbaum“, „Alle Jahre wieder“ und „Kling, Glöckchen“.
const _tannenbaum = [(67, 0.5, 'o'), (72, 0.75, 'a'), (72, 0.25, 'e'), (72, 1.0, 'a'), (74, 0.5, 'o'), (76, 0.75, 'a'), (76, 0.25, 'e'), (76, 1.5, 'a'), (76, 0.5, 'i'), (74, 0.5, 'e'), (76, 0.5, 'i'), (77, 1.0, 'e'), (71, 1.0, 'i'), (74, 1.0, 'e'), (72, 1.0, 'e')];
const _allejahre = [(69, 1.5, 'a'), (71, 0.5, 'e'), (69, 1.0, 'a'), (67, 1.0, 'e'), (66, 2.0, 'i'), (64, 2.0, 'e'), (62, 1.0, 'o'), (64, 0.5, 'a'), (66, 0.5, 'i'), (67, 1.0, 'u'), (66, 1.0, 'i'), (64, 2.0, 'i')];
const _klinggloeckchen = [(77, 1.0, 'i'), (74, 0.5, 'o'), (72, 0.5, 'e'), (70, 0.5, 'i'), (72, 0.5, 'i'), (70, 1.0, 'i'), (67, 1.0, 'i'), (70, 1.0, 'o'), (65, 2.0, 'e'), (72, 1.0, 'i'), (72, 0.5, 'o'), (72, 0.5, 'e'), (74, 1.0, 'i'), (72, 1.0, 'e'), (70, 2.0, 'i')];

/// Aus der Fischbude hört man achtundzwanzig Kinder singen, und zwar mindestens drei
/// verschiedene Lieder. Alle meinen es ernst.
Bus _kinderlieder(KlangZufall z) {
  final b = Bus(_n(9.6), ring: false);
  for (final (nr, (lied, schlag, ab)) in [(_tannenbaum, 0.68, 0.1), (_allejahre, 0.54, 0.9), (_klinggloeckchen, 0.56, 0.4)].indexed) {
    for (var k = 0; k < 5; k++) {
      final p = _stimme(z, [for (final (m, l, v) in lied) (m - 2 + nr, l, v)], schlag * (1 + 0.012 * z.rauschen()), tuer: 1500 + 700 * z.naechste());
      final v = math.pow(2, (1.3 + 0.5 * z.rauschen().abs()) / 12).toDouble(), q = Float64List(math.min(_n(8.8 - ab), (p.length / v).floor() - 2));
      for (var i = 0; i < q.length; i++) {
        final x = i * v, j = x.floor();
        q[i] = p[j] + (p[j + 1] - p[j]) * (x - j);
      }
      b.mische(Probe.mono(q), _n(ab + 0.09 * z.naechste()), g: 0.16 * (0.7 + 0.5 * z.naechste()), lage: -0.8 + 0.8 * nr + 0.4 * (z.naechste() - 0.5));
    }
  }
  b.addiere(_stube(4641).hall(b), 0.5);
  // Dazwischen ist eine Tür.
  b.filtere([() => Filter.tief(1500)]);
  return b..blende(ein: 0.4, aus: 1.8);
}

/// Der Hering zischt. Wenn es nicht mehr zischt, ist Frau Tams dran.
Bus _pfannezischt(KlangZufall z) {
  final p = Float64List(_n(4.6)), fett = Filter.hoch(3600), tief = Filter.band(1500, q: 0.5), wand = Wanderer(z, 14);
  for (var i = 0; i < _n(4.4); i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich(s / 0.04) * weich((4.4 - s) / 1.2) * (0.7 + 0.3 * wand.schritt()) * (1 + 0.9 * math.exp(-s / 0.3) + 0.7 * (s > 2 ? math.exp(-(s - 2) / 0.25) : 0));
    p[i] += h * (0.1 * fett.schritt(x) + 0.07 * tief.schritt(x));
  }
  _knistert(p, z, 0, 4.2, 38, 0.3, hoch: 1900);
  _moden(p, z, 1.9, 0.14, const [(640, 1, 0.12), (1730, 0.6, 0.08)]);
  _stoss(p, z, 2.0, 0.4, 0.014, Filter.band(600, q: 0.7));
  return _raum(p, raum: _stube(4642), hall: 0.16, nach: 0.4);
}

/// In einem Rucksack klingelt ein Wecker. In einem anderen antwortet ein Butterbrotpapier.
Bus _rucksackwecker(KlangZufall z) {
  final p = Float64List(_n(3.8)), stoff = Filter.tief(1500);
  _weckerglocke(p, z, 0.05, 1.3, 0.5);
  for (var i = 0; i < _n(1.9); i++) {
    p[i] = stoff.schritt(p[i]);
  }
  _knistert(p, z, 2.0, 0.55, 90, 0.26, hoch: 2300);
  _knistert(p, z, 2.8, 0.35, 70, 0.17, hoch: 2600);
  return _raum(p, raum: _museumshalle(4643), hall: 0.18, nach: 0.7);
}

/// Aus einer der Kisten kommt bei jeder Welle ein sehr tiefes C.
Bus _tiefesc(KlangZufall z) {
  final p = Float64List(_n(6.2));
  for (final (t, a) in const [(0.35, 1.0), (3.3, 0.7)]) {
    _knarzt(p, z, t - 0.3, 0.5, 18, 0.2, f: 300);
    for (var k = 1; k <= 12; k++) {
      mode(p, 32.7 * k * math.sqrt(1 + 0.0004 * k * k), 0.3 * a / math.pow(k, 0.7), 2.6 / math.sqrt(k), ab: _n(t), phase: 0.3 * k);
    }
    _stoss(p, z, t, 0.4 * a, 0.02, Filter.tief(240));
  }
  _platscht(p, z, 1.7, 0.2);
  final kiste = Filter.tief(900);
  for (var i = 0; i < p.length; i++) {
    p[i] = kiste.schritt(p[i]);
  }
  return _raum(p, raum: _vorDerWand(4644), hall: 0.3, nach: 1.4);
}

/// Die Winde an Deck, so groß wie ein Gartenhaus, und ein ausgespülter Eimer.
Bus _deckswinde(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (var k = 0; k < 6; k++) {
    _moden(p, z, 0.05 + 0.24 * k, 0.26, const [(146, 1, 0.2), (388, 0.7, 0.16), (930, 0.4, 0.1)]);
    _stoss(p, z, 0.05 + 0.24 * k, 0.4, 0.006, Filter.band(760, q: 0.7));
  }
  _eimerblech(p, z, 2.0, 0.8, f: 1.2);
  _eimerblech(p, z, 2.35, 0.35, f: 1.2);
  _eimerblech(p, z, 2.55, 0.16, f: 1.2);
  return _raum(p, raum: _vorDerWand(4645), hall: 0.4, nach: 1.3);
}

/// Eine Glocke, blank wie ein Spiegel. Jedes zweite Schiff heißt so.
Bus _glockeesperanza(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (final (t, a) in const [(0.03, 1.0), (0.62, 0.8)]) {
    _moden(p, z, t, 0.3 * a, const [(587, 1, 3.4), (1174, 0.6, 2.4), (1411, 0.5, 2.0), (1760, 0.4, 1.6), (2371, 0.25, 1.0), (3560, 0.12, 0.5)]);
    _stoss(p, z, t, 0.3 * a, 0.003, Filter.band(2600, q: 0.7));
  }
  return _raum(p, raum: _vorDerWand(4646), hall: 0.35, nach: 1.6);
}

/// Schrauben, Korken und ein einzelner Fäustling hängen am Baum. Es weht ein bisschen.
Bus _kaibaum(KlangZufall z) {
  final p = Float64List(_n(4.4)), nadeln = Filter.band(2400, q: 0.5);
  for (var i = 0; i < _n(4.2); i++) {
    final s = i / musikRate;
    p[i] += 0.07 * math.pow(math.sin(math.pi * s / 4.2), 1.5) * nadeln.schritt(z.rauschen());
  }
  for (var k = 0; k < 13; k++) {
    final t = 0.4 + 3.2 * z.naechste();
    if (k % 3 == 0) {
      _moden(p, z, t, 0.12, const [(720, 1, 0.03), (1490, 0.5, 0.02)]);
    } else {
      _moden(p, z, t, 0.08 * (0.4 + 0.6 * z.naechste()), [(2300 + 1600 * z.naechste(), 1, 0.22), (5200, 0.4, 0.1)]);
    }
  }
  return _raum(p, raum: _draussen(), hall: 0.14, nach: 0.5);
}

/// Vier verschiedene Schriften, lauter Anfänge. Du machst den Deckel wieder zu.
Bus _briefanfaenge(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _angel(p, z, 0.03, 0.4, 0.07, 520, 700);
  _knistert(p, z, 0.55, 0.7, 60, 0.22, hoch: 1900);
  _knistert(p, z, 1.4, 0.4, 50, 0.15, hoch: 2300);
  _angel(p, z, 2.0, 0.34, 0.05, 690, 520);
  _eimerblech(p, z, 2.4, 0.5, f: 0.9);
  return _raum(p, raum: _amKai(), hall: 0.18, nach: 0.6);
}

/// Im April war es ein einzelner. Jetzt stehen sie dicht nebeneinander.
Bus _rollschuhzwei(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _angel(p, z, 0.03, 0.3, 0.06, 760, 930);
  for (final (ab, a) in const [(0.6, 1.0), (1.25, 0.8)]) {
    _stoss(p, z, ab, 0.4 * a, 0.012, Filter.band(420, q: 0.7));
    var t = ab + 0.05, schritt = 0.016;
    while (t < ab + 1.7) {
      _stoss(p, z, t, 0.13 * a * math.exp(-(t - ab) / 0.7), 0.0016, Filter.band(2700, q: 1.4));
      t += schritt;
      schritt *= 1.045;
    }
  }
  return _raum(p, raum: _museumshalle(4649), hall: 0.16, nach: 0.7);
}

/// „Leer. Frohes Fest.“
Bus _tresorleer(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, 0.05 + 0.075 * k, 0.2, 0.0015, Filter.band(2400, q: 1.2));
  }
  _stoss(p, z, 0.9, 0.8, 0.008, Filter.band(520, q: 0.7));
  _moden(p, z, 0.9, 0.4, const [(131, 1, 0.3), (298, 0.7, 0.24), (770, 0.35, 0.14)]);
  _wusch(p, z, 1.1, 1.0, 0.09, Filter.band(260, q: 1.0), ein: 0.5);
  _moden(p, z, 2.5, 0.12, const [(420, 1, 0.5), (690, 0.5, 0.4)]);
  return _raum(p, raum: _stube(4650), hall: 0.3, nach: 0.7);
}

/// Hundertfünfzig Fahnen in einem Schrank, und ein Fach ist leer.
Bus _fahnenfach(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _wusch(p, z, 0.03, 0.4, 0.1, Filter.band(520, q: 0.8), ein: 0.6);
  _stoss(p, z, 0.44, 0.35, 0.014, Filter.band(360, q: 0.7));
  for (var k = 0; k < 6; k++) {
    _stoffreibt(p, z, 0.75 + 0.22 * k, 0.2, 0.12, f: 800 + 140.0 * (k % 3));
  }
  _stoss(p, z, 2.35, 0.3, 0.02, Filter.tief(300));
  return _raum(p, raum: _stube(4651), hall: 0.18, nach: 0.4);
}

/// Sie zieht nach links. Sie meint es nicht so.
Bus _steuerrad(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _knarzt(p, z, 0.05, 1.0, 22, 0.4, f: 410);
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 0.15 + 0.16 * k, 0.1, const [(310, 1, 0.05), (870, 0.5, 0.04)]);
  }
  // Losgelassen dreht es sich allein ein Stück zurück.
  _wusch(p, z, 1.7, 1.1, 0.07, Filter.band(700, q: 0.8), ein: 0.3);
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 1.75 + 0.11 * k + 0.008 * k * k, 0.09 * (1 - 0.07 * k), const [(290, 1, 0.05), (820, 0.5, 0.04)]);
  }
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Der Drehschalter, und zwei Leute lesen dieselbe Zeile: ein Vertrag, in der Mitte durch.
Bus _vertragdurch(KlangZufall z) {
  final p = Float64List(_n(2.8));
  _wusch(p, z, 0.03, 0.3, 0.06, Filter.band(2500, q: 0.8), ein: 0.4);
  final riss = Filter.band(2100, q: 0.6), fein = Filter.hoch(4200);
  for (var i = 0; i < _n(1.0); i++) {
    final s = i / musikRate, x = z.rauschen(), h = weich(s / 0.03) * weich((1.0 - s) / 0.05) * (0.55 + 0.45 * math.sin(zweiPi * (24 + 30 * s) * s).abs());
    p[_n(0.55) + i] += h * (0.4 * riss.schritt(x) + 0.12 * fein.schritt(x));
  }
  _stoss(p, z, 1.95, 0.25, 0.01, Filter.band(900, q: 0.7));
  _moden(p, z, 2.3, 0.1, const [(1900, 1, 0.12), (3500, 0.5, 0.08)]);
  return _raum(p, raum: _stube(4653), hall: 0.2, nach: 0.5);
}

/// Auf der Ladefläche liegt Eis, auf dem Eis liegt ein Fisch.
Bus _fischeis(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 22; k++) {
    _moden(p, z, 0.05 + 1.1 * math.pow(z.naechste(), 1.3), 0.08 * z.naechste(), [(1900 + 2000 * z.naechste(), 1, 0.05), (4300 + 1500 * z.naechste(), 0.6, 0.03)]);
  }
  _wusch(p, z, 0.05, 1.0, 0.08, Filter.band(2700, q: 0.6), ein: 0.3);
  _stoss(p, z, 1.55, 0.55, 0.02, Filter.band(330, q: 0.7));
  _stoss(p, z, 1.62, 0.2, 0.006, Filter.band(1300, q: 0.7));
  return _raum(p, raum: _draussen(), hall: 0.12, nach: 0.4);
}

/// Der Stift, ein Wort und kein Absender. Dann macht es Klapp.
Bus _einwortklapp(KlangZufall z) {
  final p = Float64List(_n(5.4));
  for (final (ab, lang) in const [(0.05, 0.42), (0.6, 0.3), (1.05, 0.36), (1.6, 0.5)]) {
    _federzug(p, z, ab, lang, 0.1, hoch: 3000);
  }
  _wusch(p, z, 2.9, 0.3, 0.07, Filter.band(2700, q: 0.8), ein: 0.6);
  _kastenklappe(p, z, 3.5, 1.0);
  _kastenklappe(p, z, 3.62, 0.3);
  _kastenklappe(p, z, 3.69, 0.12);
  return _raum(p, raum: _amKai(), hall: 0.3, nach: 1.3);
}
