part of 'szenen.dart';

// Das zweite Buch: fünf Heizungsrohre, die ein Vogellied können, ein Ball mit
// zu viel Schnee und eine Straße, in der die Post auftaut.

/// Das Treppenhaus am Markt: vier Stockwerke Stein, Lack und alte Mäntel.
Raum _treppenhaus() => Raum.neu(1.9, vor: 0.022, dumpf: 0.5, samen: 3201);

/// Ein Heizungsrohr, mit einem Schraubenschlüssel angeschlagen: vorn Metall auf
/// Metall, dahinter ein Ton, den man mitsingen kann.
void _rohrton(Float64List p, KlangZufall z, double t, double f, double a) {
  if (_n(t) >= p.length - _n(0.3)) return;
  _stoss(p, z, t, 0.3 * a, 0.0014, Filter.band(2700, q: 0.8));
  _stoss(p, z, t, 0.22 * a, 0.012, Filter.tief(300));
  for (final (v, g, t60) in const [(1.0, 0.5, 1.5), (2.003, 0.34, 1.0), (2.76, 0.22, 0.5), (5.4, 0.12, 0.22), (8.93, 0.05, 0.12)]) {
    mode(p, f * v * (0.998 + 0.004 * z.naechste()), 0.42 * a * g, t60, ab: _n(t), phase: 0.4 * z.naechste());
  }
}

/// „Alle Vögel sind schon da“, die erste Zeile: Halbton über C und Dauer in
/// Vierteln. Mehr geben fünf Rohre nicht her, und mehr braucht es auch nicht.
const List<(int, double)> _vogelzeile = [(0, 1.5), (4, 0.5), (7, 1), (12, 1), (9, 1), (12, 0.5), (9, 0.5), (7, 2)];
double _vogelton(int halb, {double c = 261.63}) => c * math.pow(2, halb / 12);

/// Die Heizung um acht. Er kommt mit dem Schlüssel so schlecht vom G zum C,
/// darum ist das C jedes Mal ein wenig spät.
Float64List _rohrlied(KlangZufall z, double viertel, {double a = 1}) {
  final p = Float64List(_n(8 * viertel + 1.8));
  var t = 0.05;
  for (final (i, (halb, lang)) in _vogelzeile.indexed) {
    _rohrton(p, z, t + (i == 3 ? 0.12 * viertel : 0.02 * z.naechste()), _vogelton(halb), a * (0.85 + 0.2 * z.naechste()));
    t += lang * viertel;
  }
  return p;
}

Bus _rohrvoegel(KlangZufall z) => _raum(_rohrlied(z, 0.62), raum: _treppenhaus(), hall: 0.5, nach: 1.8);

/// Dasselbe, wenn er es so meint: Von mir.
Bus _rohrlangsam(KlangZufall z) => _raum(_rohrlied(z, 0.95, a: 1.1), raum: _treppenhaus(), hall: 0.6, nach: 2.2);

/// Zwei Stockwerke tiefer, durch Decken und einen Heizkörper.
Bus _rohrfern(KlangZufall z) {
  final p = _rohrlied(z, 0.55), decke = Filter.tief(950);
  for (var i = 0; i < p.length; i++) {
    p[i] = decke.schritt(p[i]);
  }
  return _raum(p, raum: _treppenhaus(), hall: 0.7, nach: 1.8);
}

/// Ein Bassknopf, der wieder da ist, wo er hingehört.
Bus _bassknopf(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stoss(p, z, 0.04, 0.1, 0.002, Filter.band(2100, q: 1));
  final b = _raum(p, raum: _treppenhaus(), hall: 0.3, nach: 1.0);
  final ton = Bus(b.n, ring: false);
  for (final (f, g) in const [(65.41, 0.5), (130.81, 0.34), (261.63, 0.12)]) {
    ton.mische(akkordeon(f, 1.7, 0.45, z), _n(0.1), g: g);
  }
  b.addiere(ton);
  b.addiere(_treppenhaus().hall(ton), 0.3);
  // Der Balg atmet aus.
  final luft = Float64List(b.n);
  _wusch(luft, z, 1.85, 1.1, 0.045, Filter.band(900, q: 0.5), ein: 0.3);
  b.mische(Probe.mono(luft), 0);
  return b..blende(ein: 0.001, aus: 0.7);
}

/// Das Akkordeon nach dreißig Jahren: [mal] Mal die erste Zeile, darunter Bass
/// und Akkorde. Die Rohre fallen beim hohen C ein.
Bus _duett(KlangZufall z, double viertel, int mal, {bool klavier = false, double nach = 2.0}) {
  final n = _n(0.1 + 8 * viertel * mal + 1.2 + nach), b = Bus(n, ring: false), balg = Bus(n, ring: false), rohr = Float64List(n), oben = Bus(n, ring: false);
  const bass = [(0, 0), (1, 7), (2, 0), (3, 7), (4, 5), (5, 0), (6, 7), (7, 7)];
  for (var m = 0; m < mal; m++) {
    final ab = 0.1 + 8 * viertel * m, letzte = m == mal - 1;
    var t = ab;
    for (final (i, (halb, lang)) in _vogelzeile.indexed) {
      final schluss = letzte && i == _vogelzeile.length - 1, d = lang * viertel * (schluss ? 1.7 : 0.88), f = _vogelton(halb, c: 523.25);
      balg.mische(akkordeon(f, d, 0.55, z), _n(t), g: 0.2, lage: -0.15);
      if (m > 0) balg.mische(akkordeon(_vogelton(const [-5, 0, 4, 4, 5, 9, 5, 4][i], c: 523.25), d, 0.4, z), _n(t), g: 0.1, lage: -0.2);
      if (m > 0 || i >= 3) _rohrton(rohr, z, t + (i == 3 ? 0.03 : 0.012), _vogelton(halb), 0.8);
      if (klavier && m > 1) oben.mische(filzklavier(_vogelton(halb, c: 1046.5), d + 0.1, 0.4, z), _n(t + 0.01), g: 0.2, lage: 0.4);
      t += lang * viertel;
    }
    for (final (schlag, halb) in bass) {
      final s = ab + schlag * viertel, d = viertel * 0.55;
      if (letzte && schlag == 7) continue;
      balg.mische(akkordeon(_vogelton(halb > 6 ? halb - 12 : halb, c: 130.81), d, 0.5, z), _n(s), g: 0.13, lage: -0.3);
      for (final h in schlag == 4 ? const [5, 9, 12] : const [4, 7, 12]) {
        balg.mische(akkordeon(_vogelton(h), viertel * 0.22, 0.3, z), _n(s + viertel / 2), g: 0.035, lage: -0.3);
      }
    }
  }
  b.addiere(balg);
  b.mische(Probe.mono(rohr), 0, g: 0.55, lage: 0.35);
  if (klavier) b.addiere(oben..filtere([() => Filter.tief(2400)]));
  final trocken = Bus(n, ring: false)..addiere(b);
  b.addiere(_treppenhaus().hall(trocken), 0.32);
  return b..blende(ein: 0.001, aus: nach * 0.8);
}

/// Ein Schraubenschlüssel wird weggelegt, an seinen Umriss, sehr vorsichtig.
Bus _schraubenschluessel(KlangZufall z) {
  final p = Float64List(_n(1.4));
  for (final (t, a) in const [(0.04, 0.5), (0.16, 0.9), (0.24, 0.3)]) {
    _moden(p, z, t, 0.12 * a, const [(1630, 1, 0.12), (2740, 0.7, 0.09), (4380, 0.4, 0.05)]);
    _stoss(p, z, t, 0.2 * a, 0.006, Filter.tief(500));
  }
  _wusch(p, z, 0.3, 0.35, 0.06, Filter.band(1500, q: 0.7), ein: 0.4);
  return _raum(p, raum: _treppenhaus(), hall: 0.4, nach: 1.2);
}

/// Jemand spült einen sauberen Topf, in dem nichts ist, und zwar laut.
Bus _topfleer(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.05, 1.0), (0.38, 0.6), (0.62, 0.9), (1.05, 0.5), (1.24, 0.8), (1.75, 1.0)]) {
    _moden(p, z, t, 0.2 * a, const [(520, 1, 0.5), (1180, 0.8, 0.42), (2010, 0.5, 0.3), (3260, 0.35, 0.2)]);
    _stoss(p, z, t, 0.3 * a, 0.002, Filter.band(3000, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 3202), hall: 0.25, nach: 0.5);
}

/// Jemand räumt Pappe zur Seite, die den ganzen Abend ein Gesicht war.
void _pappt(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.5 * a, 0.007, Filter.band(420, q: 0.9));
  _moden(p, z, t, 0.18 * a, [(190 + 40 * z.naechste(), 1, 0.06), (470 + 90 * z.naechste(), 0.6, 0.04)]);
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, t + 0.02 + 0.13 * z.naechste(), 0.16 * a * z.naechste(), 0.0012, Filter.band(1700 + 900 * z.naechste(), q: 1));
  }
}

/// Zwei Hände an einer Maske aus Pappe. So still ist es.
Bus _pappe(KlangZufall z) {
  final p = Float64List(_n(1.9));
  _pappt(p, z, 0.05, 0.7);
  _knarzt(p, z, 0.32, 0.75, 95, 0.5);
  _pappt(p, z, 1.2, 0.35);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 3203), hall: 0.35, nach: 1.2);
}

/// Alle nehmen ab, was sie den ganzen Abend waren.
Bus _maskenab(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 34; k++) {
    final u = math.pow(z.naechste(), 1.3);
    _pappt(p, z, 0.05 + 2.9 * u, 0.2 + 0.4 * z.naechste() * (1 - u));
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 3203), hall: 0.4, nach: 1.3);
}

/// Knarzen als Folge kleiner Rucke: [dichte] je Sekunde, [f] ist der Körper.
void _knarzt(Float64List p, KlangZufall z, double ab, double lang, double dichte, double a, {double f = 620}) {
  for (var t = 0.0; t < lang;) {
    final u = t / lang, h = math.sin(math.pi * u);
    _moden(p, z, ab + t, 0.12 * a * h, [(f * (0.9 + 0.35 * u), 1, 0.03), (f * 2.3, 0.6, 0.018), (f * 4.1, 0.25, 0.01)]);
    t += (0.75 + 0.5 * z.naechste()) / (dichte * (0.6 + 0.9 * u));
  }
}

/// Ein ganzer Sack Schnee, Nummer drei: fällt schwer und macht nass.
Bus _schneesack(KlangZufall z) {
  final p = Float64List(_n(5.2));
  _wusch(p, z, 0.02, 0.5, 0.3, Filter.band(700, q: 0.4), ein: 0.8);
  _stoss(p, z, 0.46, 1.6, 0.075, Filter.tief(210));
  _wusch(p, z, 0.44, 0.9, 0.9, Filter.band(1300, q: 0.3), ein: 0.05);
  _moden(p, z, 0.46, 0.4, const [(61, 1, 0.3), (104, 0.6, 0.2)]);
  for (var t = 0.6; t < 4.6; t += 0.004 + 0.02 * z.naechste() * (0.5 + t / 3)) {
    _stoss(p, z, t, 0.16 * z.naechste() * math.exp(-(t - 0.6) / 1.5), 0.0022, Filter.hoch(2300 + 1500 * z.naechste()));
  }
  // Der leere Sack kommt hinterher.
  _wusch(p, z, 1.5, 0.4, 0.16, Filter.band(520, q: 0.6), ein: 0.7);
  _stoss(p, z, 1.88, 0.35, 0.02, Filter.tief(600));
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 3203), hall: 0.35, nach: 1.4);
}

/// Ein Besen auf einer Bühne, nachdem alle gegangen sind.
Bus _fegt(KlangZufall z) {
  final p = Float64List(_n(4.4));
  for (var k = 0; k < 5; k++) {
    final t = 0.05 + 0.84 * k + 0.05 * z.naechste(), lang = 0.5 + 0.08 * z.naechste();
    _wusch(p, z, t, lang, 0.5 - 0.05 * k, Filter.band(2500, q: 0.45), ein: 0.35);
    _wusch(p, z, t, lang, 0.16, Filter.band(620, q: 0.6), ein: 0.35);
    for (var m = 0; m < 16; m++) {
      _stoss(p, z, t + lang * z.naechste(), 0.08 * z.naechste(), 0.001, Filter.hoch(3600));
    }
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 3203), hall: 0.35, nach: 1.0);
}

/// Neun Stufen, und jede knarrt auf einer anderen Höhe. Zusammen eine kleine
/// Ouvertüre: Sie geht in Moll hinauf und kommt in Dur an.
Bus _stufenmusik(KlangZufall z) {
  const leiter = [0, 3, 2, 7, 5, 8, 7, 11, 12];
  final p = Float64List(_n(6.2));
  for (final (i, h) in leiter.indexed) {
    final t = 0.06 + 0.62 * i, f = 293.7 * math.pow(2, h / 12);
    _stoss(p, z, t, 0.34, 0.02, Filter.tief(240));
    _knarzt(p, z, t + 0.06, 0.4, f / 3.2, 0.75, f: f);
  }
  _stoss(p, z, 5.72, 0.5, 0.03, Filter.tief(200));
  return _raum(p, raum: Raum.neu(1.2, vor: 0.015, dumpf: 0.55, samen: 3204), hall: 0.35, nach: 1.0);
}

/// Der Reißverschluss einer Kinderjacke, bis ganz oben.
Bus _reissverschluss(KlangZufall z) {
  final p = Float64List(_n(1.1));
  var t = 0.03;
  while (t < 0.62) {
    final u = t / 0.62;
    _stoss(p, z, t, 0.3 + 0.3 * u, 0.0011, Filter.band(2300 + 2300 * u, q: 1.3));
    t += 0.0085 - 0.0045 * u;
  }
  _moden(p, z, 0.66, 0.1, const [(3900, 1, 0.05), (5600, 0.6, 0.04)]);
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3205), hall: 0.2, nach: 0.4);
}

/// Brrrt. Und noch einmal: Brrrt. Eine Bohrmaschine, zwei lange Schrauben, eine Tür.
Bus _schraubt(KlangZufall z) {
  final p = Float64List(_n(2.9)), s = Schwinger(), kiste = Filter.band(330, q: 1.1), hell = Filter.band(1900, q: 0.9);
  for (final (ab, lang) in const [(0.04, 0.95), (1.5, 1.05)]) {
    for (var i = 0; i < _n(lang); i++) {
      final t = i / musikRate, u = t / lang, last = 1 - 0.32 * math.pow(u, 2);
      final x = s.saege(118 * last * weich(t / 0.08)) * (0.7 + 0.3 * math.sin(zweiPi * 31 * last * t));
      p[_n(ab) + i] += 0.5 * weich(t / 0.03) * weich((lang - t) / 0.04) * (kiste.schritt(x) + 0.5 * hell.schritt(x + 0.3 * z.rauschen()));
    }
    // Der Kopf sitzt. Die Kupplung rattert zweimal.
    for (var k = 0; k < 3; k++) {
      _stoss(p, z, ab + lang + 0.045 * k, 0.4, 0.004, Filter.band(900, q: 0.8));
    }
  }
  final tuer = Filter.tief(1700);
  for (var i = 0; i < p.length; i++) {
    p[i] = tuer.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.65, samen: 3206), hall: 0.4, nach: 0.8);
}

/// Die erste Schraube quietscht. Die zweite seufzt.
Bus _zweischrauben(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (var k = 0; k < 4; k++) {
    _quietscht(p, z, 0.05 + 0.36 * k, 0.26, 0.09 - 0.008 * k, 1850 + 130.0 * k, 2350 + 150.0 * k);
  }
  _moden(p, z, 1.62, 0.12, const [(3100, 1, 0.16), (4700, 0.6, 0.12), (6900, 0.3, 0.08)]);
  for (var k = 0; k < 3; k++) {
    _wusch(p, z, 2.3 + 0.5 * k, 0.45, 0.2 - 0.03 * k, Filter.band(720 - 90.0 * k, q: 2.4), ein: 0.35);
  }
  for (final (t, a) in const [(3.95, 1.0), (4.08, 0.5), (4.16, 0.3)]) {
    _moden(p, z, t, 0.1 * a, const [(2900, 1, 0.14), (4300, 0.6, 0.1)]);
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.6, samen: 3206), hall: 0.35, nach: 0.9);
}

/// Eine Krone aus Blech in einem Mond aus Pappe. Sie findet, sie sei an der Reihe.
Bus _krone(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (final (t, a) in const [(0.05, 0.8), (0.2, 0.5), (0.48, 1.0), (0.6, 0.4), (0.98, 0.9), (1.1, 0.5), (1.18, 0.3)]) {
    _moden(p, z, t, 0.16 * a, [(870 + 60 * z.naechste(), 1, 0.4), (1490, 0.8, 0.34), (2530, 0.6, 0.26), (3980, 0.3, 0.14)]);
    _stoss(p, z, t, 0.3 * a, 0.008, Filter.band(380, q: 1));
  }
  final pappe = Filter.tief(2600);
  for (var i = 0; i < p.length; i++) {
    p[i] = pappe.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.55, samen: 3204), hall: 0.3, nach: 0.8);
}

/// Ein Tropfen in Blech: erst der Schlag, dann das Rohr.
void _rinnentropfen(Float64List p, KlangZufall z, double t, double f, double a) {
  if (_n(t) >= p.length - _n(0.3)) return;
  _stoss(p, z, t, 0.12 * a, 0.0012, Filter.hoch(2600));
  _moden(p, z, t, 0.26 * a, [(f, 1, 0.24), (2.4 * f, 0.4, 0.12), (4.9 * f, 0.15, 0.06)]);
  // Der Rückprall: ein kleines Plopp mit steigender Höhe.
  final i0 = _n(t + 0.035);
  for (var i = 0; i < _n(0.05); i++) {
    final s = i / musikRate;
    p[i0 + i] += 0.12 * a * math.sin(zweiPi * (900 + 9000 * s) * s) * math.exp(-s / 0.012);
  }
}

/// Es tropft aus jeder Dachrinne, und jede hat einen anderen Takt.
Bus _rinnen(KlangZufall z) {
  const lang = 6.4;
  final p = Float64List(_n(lang + 0.4));
  for (final (f, takt, ab, a) in const [(523.3, 0.71, 0.05, 1.0), (622.3, 1.03, 0.3, 0.8), (987.8, 1.31, 0.52, 0.7), (784.0, 0.87, 1.4, 0.7), (1244.5, 1.9, 0.9, 0.5), (392.0, 1.57, 0.2, 0.8)]) {
    for (var t = ab; t < lang; t += takt * (0.98 + 0.04 * z.naechste())) {
      _rinnentropfen(p, z, t, f, a * (0.7 + 0.4 * z.naechste()) * weich((lang - t) / 1.6));
    }
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.45, samen: 3104), hall: 0.35, nach: 0.9);
}

/// Aus der letzten Dachrinne fällt ein Tropfen. Vorher hört man, dass er wartet.
Bus _letztertropfen(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _rinnentropfen(p, z, 0.9, 523.25, 1);
  mode(p, 523.25, 0.05, 2.6, ab: _n(0.9));
  mode(p, 1046.5, 0.02, 2.0, ab: _n(0.9));
  return _raum(p, raum: Raum.neu(2.2, vor: 0.03, dumpf: 0.5, samen: 3207), hall: 0.6, nach: 2.0);
}

/// Ein Schlitten, auf dem kein Schnee mehr liegt, auf einer Straße, auf der auch keiner liegt.
Bus _schlittensteine(KlangZufall z) {
  final p = Float64List(_n(3.4)), eisen = Filter.band(2300, q: 1.6), holz = Filter.band(280, q: 1), ruck = Wanderer(z, 6);
  for (var i = 0; i < _n(3.0); i++) {
    final s = i / musikRate, h = weich(s / 0.3) * weich((3.0 - s) / 0.35) * (0.55 + 0.45 * ruck.schritt()), x = z.rauschen();
    p[i] = h * (0.34 * eisen.schritt(x) + 0.3 * holz.schritt(x));
  }
  for (var t = 0.1; t < 2.8; t += 0.11 + 0.07 * z.naechste()) {
    _stoss(p, z, t, 0.3, 0.008, Filter.tief(420));
    _moden(p, z, t, 0.05, [(1500 + 700 * z.naechste(), 1, 0.05), (3300, 0.4, 0.03)]);
  }
  _stoss(p, z, 3.0, 0.5, 0.02, Filter.tief(300));
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.5, samen: 3104), hall: 0.25, nach: 0.6);
}

/// Ein Kuchenmesser geht durch einen Umschlag wie durch Baiser.
Bus _briefauf(KlangZufall z) {
  final p = Float64List(_n(2.4));
  for (var t = 0.05; t < 0.85; t += 0.003 + 0.006 * z.naechste()) {
    _stoss(p, z, t, 0.26 * (0.5 + 0.5 * z.naechste()), 0.0014, Filter.band(2600 + 1400 * t, q: 0.9));
  }
  _wusch(p, z, 0.04, 0.85, 0.2, Filter.band(3400, q: 0.6), ein: 0.6);
  // Das Blatt kommt heraus und geht auf.
  _wusch(p, z, 1.15, 0.4, 0.14, Filter.band(1900, q: 0.5), ein: 0.4);
  for (final t in const [1.62, 1.72, 1.86]) {
    _stoss(p, z, t, 0.3, 0.004, Filter.band(1300, q: 0.7));
    _stoss(p, z, t + 0.012, 0.2, 0.0016, Filter.hoch(2800));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3208), hall: 0.22, nach: 0.5);
}

/// Ein Knöchel auf Milchglas: Es klopft, und die Scheibe summt nach.
void _anGlas(Float64List p, KlangZufall z, double t, double a, {double f = 1}) {
  _stoss(p, z, t, 0.5 * a, 0.005, Filter.band(520 * f, q: 0.8));
  _moden(p, z, t, 0.2 * a, [(236 * f, 1, 0.13), (610 * f, 0.7, 0.09), (1420 * f, 0.4, 0.07), (2900 * f, 0.18, 0.05)]);
}

/// Alle klopfen gleichzeitig. Einer nimmt einen Schraubenschlüssel.
Bus _alleklopfen(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (final (takt, ab, a, f) in const [(0.19, 0.05, 1.0, 1.0), (0.26, 0.2, 0.8, 1.12), (0.15, 0.55, 0.6, 0.9), (0.33, 0.35, 0.9, 1.25)]) {
    for (var t = ab; t < 3.0; t += takt * (0.8 + 0.5 * z.naechste()) + (z.naechste() < 0.22 ? 0.35 : 0)) {
      _anGlas(p, z, t, a * (0.7 + 0.4 * z.naechste()), f: f);
    }
  }
  for (final t in const [0.9, 1.12, 1.34, 2.2, 2.42]) {
    _moden(p, z, t, 0.22, const [(1870, 1, 0.12), (3120, 0.7, 0.09), (5050, 0.35, 0.05)]);
    _anGlas(p, z, t, 0.5, f: 1.3);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.45, samen: 3104), hall: 0.25, nach: 0.7);
}

/// Eine Kette rasselt aus ihrer Schiene, dann geht eine Tür so weit auf wie ein Gesicht.
Bus _tuerkette(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (var k = 0; k < 15; k++) {
    final t = 0.05 + 0.75 * math.pow(k / 15, 0.9) + 0.02 * z.naechste();
    _moden(p, z, t, 0.1 * (0.6 + 0.5 * z.naechste()), [(2700 + 900 * z.naechste(), 1, 0.07), (4500 + 1300 * z.naechste(), 0.6, 0.05), (7200, 0.25, 0.03)]);
  }
  for (final t in const [0.95, 1.04, 1.1]) {
    _moden(p, z, t, 0.12, const [(1900, 0.7, 0.06), (3600, 1, 0.08)]);
    _stoss(p, z, t, 0.2, 0.004, Filter.band(700, q: 0.8));
  }
  _knarzt(p, z, 1.35, 0.8, 60, 0.7, f: 340);
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 3209), hall: 0.3, nach: 0.7);
}

/// Die Kirchturmuhr am Ende der Straße: sechs Uhr, und sie hat noch nie gewartet.
Bus _turmsechs(KlangZufall z) {
  final p = Float64List(_n(10.6));
  for (var k = 0; k < 6; k++) {
    final t = 0.05 + 1.55 * k;
    _moden(p, z, t, 0.3, const [(146.8, 0.8, 4.0), (293.7, 1, 3.0), (349.2, 0.8, 2.4), (440, 0.45, 1.9), (587.3, 0.6, 1.5), (880, 0.25, 0.9), (1174.7, 0.18, 0.6)]);
    _stoss(p, z, t, 0.2, 0.01, Filter.band(1200, q: 0.7));
  }
  final fern = Filter.tief(1900);
  for (var i = 0; i < p.length; i++) {
    p[i] = fern.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.05, dumpf: 0.6, samen: 3210), hall: 0.6, nach: 2.6);
}

/// Aus einem Vertrag wird ein Schiff. Der Fingernagel zieht jede Kante nach.
Bus _papierfalten(KlangZufall z) {
  final p = Float64List(_n(3.8));
  for (final (ab, lang) in const [(0.05, 0.42), (1.0, 0.36), (1.8, 0.5), (2.8, 0.34)]) {
    for (var k = 0; k < 9; k++) {
      _stoss(p, z, ab + 0.22 * z.naechste(), 0.22 * z.naechste(), 0.003, Filter.band(1500 + 1300 * z.naechste(), q: 0.8));
    }
    _wusch(p, z, ab + 0.3, lang, 0.3, Filter.band(3600, q: 0.9), ein: 0.75);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3208), hall: 0.2, nach: 0.5);
}

/// Dritter Stock, Fenster offen: eine Trompete, die sich Mühe gibt. Sie will
/// dieselbe Zeile, die im Winter durch die Rohre ging, und trifft beinahe alles.
Bus _trompete(KlangZufall z) {
  const v = 0.5;
  final p = Float64List(_n(6.4)), s = Schwinger(), rohr = Filter.band(1250, q: 0.8), glocke = Filter.band(2500, q: 1.1), wackel = Wanderer(z, 5);
  var t = 0.08;
  for (final (i, (halb, lang)) in _vogelzeile.indexed) {
    // Der Ton ist zu tief. Er ist es sehr überzeugt.
    final daneben = i == 3 ? -1.1 : (i == 5 ? 0.6 : -0.35), f = 349.2 * math.pow(2, (halb + daneben) / 12), d = lang * v * (i == 3 ? 1.5 : 0.92);
    for (var k = 0; k < _n(d) && _n(t) + k < p.length; k++) {
      final sek = k / musikRate, u = sek / d;
      final kiekst = i == 3 && u < 0.22 ? 1.335 : 1.0;
      final x = s.saege(f * kiekst * (0.965 + 0.035 * weich(sek / 0.07)) * (1 + 0.006 * wackel.schritt()));
      final h = weich(sek / 0.035) * weich((d - sek) / 0.05) * (0.75 + 0.25 * math.sin(math.pi * u));
      p[_n(t) + k] += h * (0.55 * rohr.schritt(x) + 0.4 * h * glocke.schritt(x) + 0.03 * z.rauschen() * (1 - weich(sek / 0.1)));
    }
    t += lang * v + (i == 3 ? 0.32 : 0.02);
  }
  final fenster = Filter.tief(2300);
  for (var i = 0; i < p.length; i++) {
    p[i] = fenster.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.5, samen: 3104), hall: 0.45, nach: 1.0);
}

/// Herr Tietjen zieht eine Speiche fest: ein Dreh, ein Zupfen, und der Ton stimmt.
Bus _speiche(KlangZufall z) {
  final p = Float64List(_n(3.0));
  for (final (ab, f) in const [(0.05, 585.0), (0.95, 604.0), (1.85, 622.3)]) {
    _quietscht(p, z, ab, 0.16, 0.03, 1500, 1750);
    _moden(p, z, ab + 0.34, 0.3, [(f, 1, 0.7), (2.01 * f, 0.6, 0.45), (3.05 * f, 0.35, 0.3), (5.2 * f, 0.15, 0.14)]);
    _stoss(p, z, ab + 0.34, 0.1, 0.001, Filter.hoch(3000));
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3211), hall: 0.25, nach: 0.6);
}

/// Paragraf bellt dreimal. Das ist ein Antrag.
Bus _antrag(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (ab, f, a) in const [(0.03, 300.0, 0.9), (0.52, 310.0, 0.9), (1.06, 285.0, 1.0)]) {
    _hundelaut(p, z, ab, 0.2, a, (u) => f * (1 + 0.5 * math.sin(math.pi * math.min(1, 1.5 * u)) - 0.2 * u), rau: 0.6, mund: 900);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.012, dumpf: 0.5, samen: 3104), hall: 0.3, nach: 0.6);
}

/// Ein kleiner Holzhammer: zugeschlagen.
Bus _zugeschlagen(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _stoss(p, z, 0.03, 0.9, 0.003, Filter.band(1400, q: 0.7));
  _moden(p, z, 0.03, 0.5, const [(410, 1, 0.1), (930, 0.8, 0.07), (1720, 0.4, 0.05), (122, 0.6, 0.12)]);
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3208), hall: 0.3, nach: 0.5);
}

/// Frau Sommerfeld spielt eine Tonleiter, ohne die Tasten herunterzudrücken:
/// zwei Oktaven Fingernägel, hinauf und wieder hinunter.
Bus _tastenleer(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (var k = 0; k < 22; k++) {
    final t = 0.04 + 0.092 * k + 0.008 * z.naechste(), hoch = k < 11 ? k : 21 - k;
    _stoss(p, z, t, 0.3 * (0.7 + 0.4 * z.naechste()), 0.0011, Filter.band(3100 + 90 * hoch.toDouble(), q: 1.1));
    _moden(p, z, t, 0.08, [(540 + 22.0 * hoch, 1, 0.025), (1650, 0.4, 0.015)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 3205), hall: 0.25, nach: 0.4);
}
