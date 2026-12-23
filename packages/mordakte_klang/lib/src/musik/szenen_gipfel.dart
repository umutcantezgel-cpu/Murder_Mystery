part of 'szenen.dart';

// Silvester auf der Tannenhöhe: eine Seilbahn, ein kaltes Fernsehhaus, hundert
// Leute und am Ende jede Glocke in vierzig Kilometern Umkreis.

/// Die kleine Messingglocke über der Hebelbank. Der Klöppel hängt an einer Schnur.
void _messing(Float64List p, KlangZufall z, double t, double a, {double hoch = 1}) {
  if (_n(t) >= p.length - _n(0.2)) return;
  _stoss(p, z, t, 0.14 * a, 0.0012, Filter.hoch(4200));
  _moden(p, z, t, 0.3 * a, [(1046 * hoch, 0.5, 1.6), (1051 * hoch, 0.3, 1.4), (2093 * hoch, 1, 1.2), (2920 * hoch, 0.55, 0.8), (4310 * hoch, 0.4, 0.45), (6400 * hoch, 0.16, 0.2)]);
}

/// Dieselbe Glocke, unten im Tal, am anderen Ende vom Seil.
void _talglocke(Float64List p, KlangZufall z, double t, double a) {
  if (_n(t) >= p.length - _n(0.2)) return;
  _moden(p, z, t, 0.2 * a, const [(1174, 0.8, 1.3), (1761, 0.5, 0.9), (2349, 0.3, 0.6)]);
}

/// Oben wird geläutet, und das Seil trägt es ins Tal. [zurueck]: So viele
/// Schläge kommen von unten, ab der [pause]ten Sekunde.
Bus _seilglocke(KlangZufall z, int oben, {int zurueck = 0, double pause = 1.1, double nach = 1.8}) {
  const takt = 0.62;
  final unten = zurueck == 0 ? 0.0 : pause + 0.55 * zurueck, p = Float64List(_n(0.05 + takt * oben + unten + 0.6)), fern = Float64List(p.length);
  for (var k = 0; k < oben; k++) {
    _messing(p, z, 0.03 + takt * k + 0.02 * z.naechste(), k == 0 ? 0.85 : 1);
  }
  for (var k = 0; k < zurueck; k++) {
    _talglocke(fern, z, 0.05 + takt * oben + pause + 0.52 * k + 0.03 * z.naechste(), zurueck == 1 ? 0.6 : 1);
  }
  final b = _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.45, samen: 1801), hall: 0.35, nach: nach);
  final weit = _raum(fern, raum: Raum.neu(2.8, vor: 0.07, dumpf: 0.75, samen: 1802), hall: 1.2, nach: nach);
  return b..addiere(weit, 0.7);
}

/// Zwei Uhr nachts: Da unten kann jemand nicht warten.
Bus _seilsturm(KlangZufall z) {
  final p = Float64List(_n(5.6));
  for (final t in const [0.03, 0.4, 1.25, 1.62]) {
    _messing(p, z, t, 0.9);
  }
  for (var t = 2.4; t < 5.3; t += 0.15 + 0.05 * z.naechste()) {
    _messing(p, z, t, 0.55 + 0.45 * z.naechste(), hoch: 1 + 0.004 * z.rauschen());
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.45, samen: 1801), hall: 0.35, nach: 1.6);
}

/// Die Blechkiste stößt an die Gummipuffer, federt zurück und liegt still.
void _anstoss(Float64List p, KlangZufall z, double ab, double a) {
  for (final (dt, g) in const [(0.0, 1.0), (0.31, 0.42), (0.55, 0.2), (0.72, 0.09)]) {
    _stoss(p, z, ab + dt, 0.7 * a * g, 0.02, Filter.tief(420));
    _moden(p, z, ab + dt, 0.5 * a * g, const [(64, 1, 0.3), (138, 0.7, 0.2), (412, 0.4, 0.16), (890, 0.2, 0.12)]);
  }
  _moden(p, z, ab + 0.04, 0.05 * a, const [(2300, 1, 0.2), (3700, 0.5, 0.12)]);
}

/// Die Gondel kommt an: Seil, Bremse, Rumms.
Bus _gondelan(KlangZufall z) {
  final p = Float64List(_n(3.9));
  _seilsummen(p, z, 0, 2.1, (s) => weich((2.1 - s) / 1.6), (s) => 0.8 * weich(s / 0.5) * weich((2.1 - s) / 0.3));
  _quietscht(p, z, 1.2, 0.75, 0.05, 1350, 980);
  _anstoss(p, z, 2.0, 0.9);
  // Die kleine Blechtür.
  _moden(p, z, 3.15, 0.22, const [(520, 1, 0.09), (1290, 0.7, 0.06), (2600, 0.3, 0.04)]);
  _moden(p, z, 3.42, 0.13, const [(410, 1, 0.12), (1040, 0.6, 0.08)]);
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.5, samen: 1803), hall: 0.36, nach: 1.1);
}

/// Wind, wie er um etwas Hängendes streicht.
void _hoehenwind(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  final tief = Filter.band(240, q: 0.7), heul = Filter.band(610, q: 5), fein = Filter.band(1500, q: 2), boe = Wanderer(z, 0.5);
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen(), h = 0.55 + 0.45 * boe.schritt();
    p[_n(ab) + i] += a * weich(s / 0.6) * weich((dauer - s) / 0.9) * h * (0.8 * tief.schritt(x) + 0.5 * h * heul.schritt(x) + 0.18 * fein.schritt(x));
  }
}

/// „Plopp.“ Das Licht ist weg, das Rad seufzt und bleibt stehen, und draußen
/// hängt eine Kiste und schaukelt.
Bus _stromweg(KlangZufall z) {
  final p = Float64List(_n(8.4));
  _seilsummen(p, z, 0, 3.0, (s) => s < 0.7 ? 1 : weich((2.8 - s) / 2.1), (s) => 0.8 * weich(s / 0.2) * weich((3.0 - s) / 1.6));
  _lampensummen(p, z, 0, 0.72, (s) => 0.03 * weich(s / 0.1));
  _ploppt(p, z, 0.7, 0.85, korb: false);
  // Der Seufzer: Luft und ein Lager, das nicht mehr will.
  _wusch(p, z, 1.5, 1.7, 0.32, Filter.band(420, q: 0.8), ein: 0.25);
  _quietscht(p, z, 2.0, 0.9, 0.035, 520, 330);
  _hoehenwind(p, z, 3.0, 5.3, 0.26);
  for (final (t, auf) in const [(4.0, true), (5.35, false), (6.7, true)]) {
    _quietscht(p, z, t, 0.62, 0.06, auf ? 760 : 910, auf ? 940 : 720);
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.025, dumpf: 0.6, samen: 1804), hall: 0.42, nach: 1.0);
}

/// Der graue Schrank hustet, brummt und bleibt dabei. Danach geht in jedem
/// Zimmer eine Lampe an.
Bus _aggregat(KlangZufall z) {
  final p = Float64List(_n(8.6));
  // Drei Anläufe, zwei davon umsonst.
  for (final (t, lang, a) in const [(0.05, 0.42, 0.7), (0.85, 0.6, 0.85)]) {
    _diesel(p, z, t, lang, (s) => -0.95 + 0.7 * s, (s) => 0.55 * a * weich(s / 0.03) * weich((lang - s) / 0.2));
    _stoss(p, z, t + lang, 0.4 * a, 0.06, Filter.band(520, q: 0.7));
  }
  _diesel(p, z, 1.9, 6.6, (s) => -0.5 + 0.9 * weich(s / 1.5), (s) => 0.5 * weich(s / 0.1) * (0.55 + 0.45 * math.exp(-s / 1.2)) * weich((6.6 - s) / 1.8));
  // Eine nach der anderen.
  for (var k = 0; k < 9; k++) {
    final t = 3.4 + 0.42 * k + 0.1 * z.naechste(), a = 1 - 0.07 * k;
    _moden(p, z, t, 0.13 * a, [(1500 + 500 * z.naechste(), 1, 0.03), (3300, 0.5, 0.02)]);
    _lampensummen(p, z, t, 8.4 - t, (s) => (0.004 + 0.02 * math.exp(-s / 0.15)) * weich(s / 0.02) * weich((8.4 - t - s) / 1.4));
  }
  _seilsummen(p, z, 5.4, 3.1, (s) => weich(s / 2.4), (s) => 0.6 * weich(s / 0.8) * weich((3.1 - s) / 1.3));
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 1805), hall: 0.32, nach: 0.8);
}

/// Ein kleines, rostiges Lachen, das lange nicht benutzt worden ist.
Bus _rostlacht(KlangZufall z) {
  final b = Bus(_n(2.0), ring: false)
    ..mische(gelaechter(z, 268, 2), _n(0.03), g: 0.26, lage: 0.1)
    ..mische(gelaechter(z, 282, 5), _n(0.62), g: 0.46, lage: 0.1);
  return _imSaal(b, hall: 0.4, aus: 0.7, samen: 1806);
}

/// Milo steckt den Stecker in die sechste Buchse und kurbelt. Hinter drei Türen
/// klingelt es, zweimal, und jemand hebt ab.
Bus _stoepsel(KlangZufall z) {
  final p = Float64List(_n(6.4)), fern = Float64List(_n(6.4));
  _moden(p, z, 0.05, 0.26, const [(1240, 1, 0.03), (2650, 0.6, 0.02), (430, 0.6, 0.04)]);
  _stoss(p, z, 0.06, 0.24, 0.002, Filter.band(2100, q: 0.8));
  _moden(p, z, 0.24, 0.16, const [(880, 1, 0.04), (1930, 0.5, 0.03)]);
  final schnurr = Filter.band(820, q: 1);
  for (var i = 0; i < _n(1.0); i++) {
    final s = i / musikRate;
    p[_n(0.62) + i] += 0.24 * schnurr.schritt(z.rauschen()) * weich(s / 0.1) * weich((1.0 - s) / 0.12) * (0.55 + 0.45 * math.sin(zweiPi * (15 * s + 3 * s * s)));
  }
  _weckerglocke(fern, z, 2.0, 0.95, 0.3);
  _weckerglocke(fern, z, 3.75, 0.95, 0.3);
  final tuer = [Filter.tief(1250), Filter.tief(2300)];
  for (final f in tuer) {
    f.lauf(fern);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] += fern[i];
  }
  _moden(p, z, 5.4, 0.17, const [(690, 1, 0.05), (1580, 0.6, 0.03)]);
  _stoss(p, z, 5.44, 0.12, 0.01, Filter.band(1700, q: 0.8));
  return _raum(p, raum: Raum.neu(1.2, vor: 0.02, dumpf: 0.55, samen: 1807), hall: 0.35, nach: 0.8);
}

/// Anderthalb Meter. Wer fast hundert ist, geht sie Schritt für Schritt.
Bus _anderthalb(KlangZufall z) {
  final p = Float64List(_n(7.4));
  for (final (t, a) in const [(0.05, 1.0), (1.6, 0.8), (3.05, 0.95), (4.75, 0.85), (6.1, 1.0)]) {
    _wusch(p, z, t, 0.34, 0.11, Filter.band(1500, q: 0.7), ein: 0.6);
    _stoss(p, z, t + 0.36, 0.3 * a, 0.012, Filter.band(260, q: 0.8));
    _moden(p, z, t + 0.36, 0.3 * a, const [(118, 1, 0.09), (262, 0.6, 0.06), (640, 0.2, 0.03)]);
    // Der Stoff ihres Mantels.
    _wusch(p, z, t + 0.5, 0.4, 0.05, Filter.band(3300, q: 0.8), ein: 0.4);
  }
  return _raum(p, raum: Raum.neu(1.0, vor: 0.012, dumpf: 0.6, samen: 1808), hall: 0.3, nach: 0.7);
}

/// Fünf Anschläge. Pause. Zwei Anschläge. Ein Punkt. Auf Englisch sind es nach
/// der Pause drei: „Hello you.“
Bus _hallodu(KlangZufall z) => _tippt(z, 2);
Bus _helloyou(KlangZufall z) => _tippt(z, 3);

Bus _tippt(KlangZufall z, int danach) {
  final p = Float64List(_n(4.6));
  void taste(double t, double a) {
    _moden(p, z, t, 0.16 * a, [(190 + 14 * z.naechste(), 1, 0.05), (720, 0.7, 0.03), (1870 + 200 * z.naechste(), 0.7, 0.025), (3900, 0.4, 0.015)]);
    _stoss(p, z, t, 0.5 * a, 0.0018, Filter.band(2700, q: 0.7));
    _stoss(p, z, t + 0.07, 0.12 * a, 0.003, Filter.band(1200, q: 0.8));
  }

  for (var k = 0; k < 5; k++) {
    taste(0.04 + 0.27 * k + 0.05 * z.naechste(), 0.9 + 0.1 * z.naechste());
  }
  for (var k = 0; k < danach; k++) {
    taste(2.4 + 0.3 * k + 0.04 * z.naechste(), 0.95 - 0.05 * k);
  }
  taste(3.75 + 0.1 * (danach - 2), 1.1);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.012, dumpf: 0.55, samen: 1809), hall: 0.28, nach: 0.7);
}

/// Rosis Weise. Die ersten vier Töne sind Heddas Pausenzeichen, C A F E. Die
/// zwei Takte danach hat fünfundsechzig Jahre lang niemand mehr gehört.
const _rosisWeise = [(72, 1.0), (81, 1.0), (77, 1.0), (76, 1.0), (77, 0.5), (79, 0.5), (81, 1.0), (84, 2.0), (82, 0.5), (79, 0.5), (76, 1.0), (77, 2.4)];

/// Ganz leise, durch die Zähne.
Bus _dreitakte(KlangZufall z) {
  final p = _gepfiffen(z, [for (final (m, d) in _rosisWeise) (m - 12, d)], 0.5), luft = Filter.band(3600, q: 1.2), huelle = Filter.tief(9);
  for (var i = 0; i < p.length; i++) {
    p[i] = 0.8 * p[i] + 0.5 * huelle.schritt(p[i].abs()) * luft.schritt(z.rauschen());
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.02, dumpf: 0.6, samen: 1810), hall: 0.35, nach: 1.0);
}

/// Acht Steine gehen hoch, acht Blätter werden umgedreht: ein kleiner Vogelschwarm.
Bus _achtblaetter(KlangZufall z) {
  final b = Bus(_n(3.0), ring: false);
  for (var k = 0; k < 8; k++) {
    final lage = -0.8 + 1.6 * k / 7, stein = Float64List(_n(0.5));
    _moden(stein, z, 0.01, 0.2, [(210 + 60 * z.naechste(), 1, 0.05), (680 + 120 * z.naechste(), 0.5, 0.03)]);
    _stoss(stein, z, 0.01, 0.1, 0.006, Filter.band(1200, q: 0.8));
    b.mische(Probe.mono(stein), _n(0.02 + 0.3 * z.naechste()), g: 0.7, lage: lage);
    // Ein Blatt schlägt mit den Flügeln.
    final p = Float64List(_n(1.1)), schlag = 17 + 7 * z.naechste(), lang = 0.55 + 0.3 * z.naechste(), hell = Filter.band(1700 + 1300 * z.naechste(), q: 0.6);
    for (var i = 0; i < _n(lang); i++) {
      final s = i / musikRate, f = math.pow(0.5 + 0.5 * math.sin(zweiPi * schlag * s * (1 - 0.25 * s)), 3);
      p[i] = hell.schritt(z.rauschen()) * (0.18 + 0.9 * f) * weich(s / 0.05) * weich((lang - s) / 0.25) * 0.55;
    }
    _stoss(p, z, lang + 0.02, 0.2, 0.008, Filter.band(900, q: 0.7));
    b.mische(Probe.mono(p), _n(0.6 + 0.55 * z.naechste()), g: 0.6, lage: lage);
  }
  return _imSaal(b, hall: 0.35, aus: 0.7, samen: 1811);
}

/// Eine Rakete steigt, und oben zerplatzt sie.
void _rakete(Float64List p, KlangZufall z, double ab, double steigt, double a) {
  final zisch = Filter.band(2100, q: 1.1);
  var ph = 0.0;
  for (var i = 0; i < _n(steigt) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, u = s / steigt;
    ph += (1050 + 1700 * u) / musikRate;
    p[_n(ab) + i] += a * weich(u / 0.1) * (1 - 0.6 * u) * (0.12 * math.sin(zweiPi * ph + 1.5 * math.sin(zweiPi * 31 * s)) + 0.3 * zisch.schritt(z.rauschen()));
  }
  final t = ab + steigt + 0.05;
  if (_n(t + 0.6) >= p.length) return;
  _stoss(p, z, t, 1.2 * a, 0.05, Filter.tief(700));
  _moden(p, z, t, 0.6 * a, const [(58, 1, 0.4), (97, 0.6, 0.25)]);
  for (var d = 0.08; d < 0.5; d += 0.01 + 0.025 * z.naechste()) {
    _stoss(p, z, t + d, 0.25 * a * (1 - d) * z.naechste(), 0.002, Filter.band(2600 + 1500 * z.naechste(), q: 0.8));
  }
}

/// Ein Turm mit [f] als Schlagton.
void _turm(Float64List p, KlangZufall z, double t, double f, double a, {double lang = 1}) {
  if (_n(t) >= p.length - _n(0.2)) return;
  _moden(p, z, t, a, [(f * 0.5, 0.5, 5.5 * lang), (f, 0.8, 4.2 * lang), (f * 1.19, 0.6, 3.4 * lang), (f * 1.5, 0.35, 2.6 * lang), (f * 2, 0.7, 2.2 * lang), (f * 2.67, 0.25, 1.4 * lang), (f * 3.01, 0.2, 1.0 * lang)]);
  _stoss(p, z, t, 0.16 * a, 0.006, Filter.band(f * 5, q: 0.8));
}

/// Aus allen Lautsprechern: zwölf Schläge, ein bisschen zu schnell, dann Jubel,
/// Raketen, Geschirr. Alles davon ist gestern aufgenommen worden.
Bus _bandjubel(KlangZufall z) {
  final p = Float64List(_n(11.8));
  for (var k = 0; k < 12; k++) {
    _turm(p, z, 0.1 + 0.46 * k, 233, 0.24, lang: 0.35);
  }
  final leute = Bus(p.length, ring: false);
  saalRedet(leute, z, 5.4, 6.0, leute: 50, g: 1.6, an: 0.3);
  saalLacht(leute, z, 5.5, 4.5, leute: 40, g: 0.7);
  saalKlatscht(leute, z, 5.6, 5.6, leute: 26, g: 0.5, an: 0.4);
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.8 * (leute.l[i] + leute.r[i]);
  }
  for (final (t, d, a) in const [(5.9, 0.7, 0.3), (7.3, 0.9, 0.36), (8.4, 0.6, 0.28), (9.4, 0.8, 0.3)]) {
    _rakete(p, z, t, d, a);
  }
  _geschirr(p, z, 6.2, 4.6, 22, 0.16);
  _durchsRadio(p, z, rauschen: 0.012);
  // Jeder Lautsprecher im Haus hört sich ein wenig später.
  final b = Bus(_n(12.6), ring: false);
  for (final (dt, g, lage) in const [(0.0, 0.8, -0.2), (0.021, 0.5, 0.6), (0.047, 0.34, -0.8), (0.083, 0.2, 0.3)]) {
    b.mische(Probe.mono(p), _n(dt), g: g, lage: lage);
  }
  return _imSaal(b, hall: 0.5, aus: 1.6, samen: 1812);
}

/// Hedda hält die Spule mit einem Finger an. Der Jubel wird tief und langsam,
/// und dann ist er vorbei.
Bus _spulehaelt(KlangZufall z) {
  final band = Bus(_n(3.0), ring: false), p = Float64List(_n(3.0));
  saalRedet(band, z, 0, 3.0, leute: 44, g: 1.7);
  saalKlatscht(band, z, 0, 3.0, leute: 22, g: 0.6, an: 0.05, aus: 0.1);
  final mono = Float64List(band.n);
  for (var i = 0; i < mono.length; i++) {
    mono[i] = band.l[i] + band.r[i];
  }
  var stelle = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, v = s < 0.7 ? 1.0 : math.pow(math.max(0.0, 1 - (s - 0.7) / 1.25), 1.3).toDouble(), j = stelle.floor();
    if (j + 1 < mono.length) p[i] = (mono[j] + (stelle - j) * (mono[j + 1] - mono[j])) * weich(s / 0.04) * weich(v / 0.12);
    stelle += v;
  }
  _durchsRadio(p, z, rauschen: 0.008);
  for (var i = _n(1.95); i < p.length; i++) {
    p[i] *= weich((2.1 - i / musikRate) / 0.15);
  }
  // Das Rädchen rutscht unter dem Finger.
  _wusch(p, z, 0.68, 1.2, 0.16, Filter.band(1900, q: 1.4), ein: 0.1);
  _moden(p, z, 1.98, 0.16, const [(420, 1, 0.06), (1130, 0.6, 0.04)]);
  return _raum(p, raum: Raum.neu(1.4, vor: 0.02, dumpf: 0.55, samen: 1813), hall: 0.4, nach: 1.2);
}

/// Aus dem Lautsprecher kommt ein Atemzug.
Bus _lautsprecheratem(KlangZufall z) {
  final p = Float64List(_n(2.6));
  _stoss(p, z, 0.04, 0.4, 0.003, Filter.band(1600, q: 0.7));
  _wusch(p, z, 0.5, 1.15, 0.36, Filter.band(1500, q: 0.8), ein: 0.75);
  _wusch(p, z, 0.55, 1.05, 0.16, Filter.band(3100, q: 1.2), ein: 0.8);
  _durchsRadio(p, z, rauschen: 0.02);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.02) * weich((2.6 - s) / 0.7);
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 1814), hall: 0.25, nach: 0.6);
}

/// Ein Stuhl knarrt, weil jemand darauf näher rückt.
void _stuhlknarrt(Float64List p, KlangZufall z, double ab, double lang, double f, double a) {
  var t = ab;
  for (var k = 0; t < ab + lang; k++) {
    final u = (t - ab) / lang;
    _moden(p, z, t, a * (0.4 + 0.6 * z.naechste()) * math.sin(math.pi * (0.1 + 0.85 * u)), [(f * (1 + 0.25 * u), 1, 0.03), (f * 2.3, 0.6, 0.02), (f * 4.1, 0.3, 0.012)]);
    t += 0.012 + 0.02 * z.naechste() + 0.012 * u;
  }
}

/// Sieben Stühle rücken gleichzeitig näher zusammen.
Bus _siebenstuehle(KlangZufall z) {
  final b = Bus(_n(2.2), ring: false);
  for (var k = 0; k < 7; k++) {
    final p = Float64List(_n(1.8));
    _stuhlknarrt(p, z, 0.03 + 0.12 * z.naechste(), 0.5 + 0.35 * z.naechste(), 260 + 210 * z.naechste(), 0.2);
    final t = 0.75 + 0.3 * z.naechste();
    _stoss(p, z, t, 0.24, 0.014, Filter.band(300, q: 0.7));
    _moden(p, z, t, 0.2, [(96 + 20 * z.naechste(), 1, 0.08), (240, 0.5, 0.05)]);
    b.mische(Probe.mono(p), 0, g: 0.8, lage: -0.85 + 1.7 * k / 6);
  }
  return _imSaal(b, hall: 0.35, aus: 0.7, samen: 1815);
}

/// Einer nach dem anderen setzt sich. Mehr hört man nicht.
Bus _setztsich(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false);
  var t = 0.05;
  for (var k = 0; k < 8; k++) {
    final p = Float64List(_n(1.1));
    _wusch(p, z, 0, 0.3, 0.09, Filter.band(1800, q: 0.7), ein: 0.4);
    _stuhlknarrt(p, z, 0.24, 0.3 + 0.2 * z.naechste(), 230 + 190 * z.naechste(), 0.2);
    _stoss(p, z, 0.3, 0.2, 0.02, Filter.tief(300));
    b.mische(Probe.mono(p), _n(t), g: 0.8, lage: 0.85 * z.rauschen());
    t += 0.42 + 0.4 * z.naechste();
  }
  return _imSaal(b, hall: 0.35, aus: 0.8, samen: 1816);
}

/// Zwölf Uhren gehen, jede für sich. Dann ruft jemand „Jetzt!“, eine nach der
/// anderen springt, und am Ende tickt das ganze Haus im selben Schritt.
Bus _uhrengleich(KlangZufall z) {
  const lang = 10.4, schlag = 0.5;
  final b = Bus(_n(lang), ring: false);
  for (var k = 0; k < 12; k++) {
    final p = Float64List(b.n), f = 900 + 1700 * z.naechste(), tiefer = 0.7 + 0.12 * z.naechste(), gestellt = 1.1 + 0.42 * k + 0.2 * z.naechste(), eigen = schlag * (0.62 + 0.9 * z.naechste());
    void tick(double t, bool tack, double a) {
      _moden(p, z, t, a, [(tack ? f * tiefer : f, 1, 0.025), (f * 2.2, 0.5, 0.014), (f * 0.31, 0.5, 0.035)]);
      _stoss(p, z, t, 0.4 * a, 0.0012, Filter.hoch(2600));
    }

    var tack = false;
    for (var t = eigen * z.naechste(); t < gestellt; t += eigen) {
      tick(t, tack = !tack, 0.11);
    }
    for (var i = (gestellt / schlag).ceil() + 1; i * schlag < lang - 0.15; i++) {
      tick(i * schlag, i.isOdd, 0.12);
    }
    b.mische(Probe.mono(p), 0, g: 0.75, lage: -0.9 + 1.8 * z.naechste());
  }
  return _imSaal(b, hall: 0.5, aus: 1.4, samen: 1817);
}

/// Der schönste Haken seines Berufslebens.
Bus _haken(KlangZufall z) {
  final p = Float64List(_n(1.3));
  _stoss(p, z, 0.04, 0.18, 0.004, Filter.band(900, q: 0.8));
  for (final (ab, lang, a) in const [(0.06, 0.13, 0.7), (0.21, 0.42, 1.0)]) {
    final korn = Filter.band(2500, q: 0.9), tisch = Filter.band(420, q: 1.2), rau = Wanderer(z, 70);
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), x = z.rauschen();
      p[_n(ab) + i] += 0.6 * a * math.sin(math.pi * math.pow(u, 0.7)) * (korn.schritt(x) + 0.5 * tisch.schritt(x)) * (0.6 + 0.4 * rau.schritt());
    }
  }
  _moden(p, z, 0.95, 0.1, const [(1650, 1, 0.04), (3100, 0.5, 0.025)]);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.01, dumpf: 0.5, samen: 1818), hall: 0.2, nach: 0.5);
}

/// Ein Klappstuhl aus Metall und zwei Latten geht auf oder zu.
void _klappt(Float64List p, KlangZufall z, double t, double a, {bool zu = false, double f = 1}) {
  _moden(p, z, t, 0.3 * a, [(168 * f, 1, 0.07), (396 * f, 0.8, 0.06), (1010 * f, 0.6, 0.09), (2240 * f, 0.4, 0.07), (3650 * f, 0.2, 0.04)]);
  _stoss(p, z, t, (zu ? 0.8 : 0.4) * a, 0.0035, Filter.band(1300 * f, q: 0.6));
  _moden(p, z, t + (zu ? 0.022 : 0.05), 0.18 * a, [(242 * f, 1, 0.05), (1480 * f, 0.6, 0.05)]);
}

/// Er geht auf, und es quietscht nicht einmal.
Bus _klappstuhl(KlangZufall z) {
  final p = Float64List(_n(1.1));
  _wusch(p, z, 0.02, 0.34, 0.1, Filter.band(1500, q: 0.8), ein: 0.6);
  _moden(p, z, 0.12, 0.07, const [(820, 1, 0.04), (1900, 0.6, 0.03)]);
  _klappt(p, z, 0.42, 0.8);
  return _raum(p, raum: Raum.neu(1.3, vor: 0.018, dumpf: 0.55, samen: 1819), hall: 0.35, nach: 0.8);
}

/// Sie ist aufgestanden, und hinter ihr hat sich der Stuhl zugeklappt.
Bus _klappstuhlzu(KlangZufall z) {
  final p = Float64List(_n(0.9));
  _wusch(p, z, 0.02, 0.2, 0.1, Filter.band(1900, q: 0.7), ein: 0.4);
  _klappt(p, z, 0.24, 1.0, zu: true);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 1820), hall: 0.45, nach: 1.0);
}

/// Neunundneunzig hintereinander. Es klingt wie Applaus, nur ernster gemeint.
Bus _stuehlezu(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false);
  for (var k = 0; k < 99; k++) {
    // Erst eine, dann noch einer, dann alle, und zuletzt drei, die klemmen.
    final t = k == 0
        ? 0.05
        : k == 1
            ? 0.95
            : k > 95
                ? 5.2 + 0.5 * (k - 96) + 0.2 * z.naechste()
                : 1.5 + 3.4 * math.pow(z.naechste(), 0.75);
    final p = Float64List(_n(0.55));
    _klappt(p, z, 0.005, 1, zu: true, f: 0.86 + 0.3 * z.naechste());
    b.mische(Probe.mono(p), _n(t), g: 0.2 + 0.24 * math.pow(z.naechste(), 2) + (k < 2 ? 0.2 : 0), lage: 0.95 * z.rauschen());
  }
  return _imSaal(b, hall: 0.6, aus: 1.4, samen: 1821);
}

/// Neunzig Gespräche gehen aus, eines nach dem anderen, wie Kerzen. Zuletzt
/// lutscht jemand ein Bonbon, und dann hört er auf damit.
Bus _gespraecheaus(KlangZufall z) {
  final b = Bus(_n(9.6), ring: false);
  for (var k = 0; k < 74; k++) {
    final bis = 0.7 + 6.0 * math.pow(z.naechste(), 1.1), f = z.naechste() < 0.5 ? 105 + 55 * z.naechste() : 185 + 110 * z.naechste(), lage = 0.95 * z.rauschen(), g = 0.06 + 0.08 * math.pow(z.naechste(), 2);
    for (var t = -0.4 * z.naechste(); t < bis; t += 1.5) {
      final lang = math.min(1.7, bis - math.max(0, t) + 0.25);
      if (lang < 0.3) break;
      b.mische(murmeln(z, lang.toDouble(), f), _n(math.max(0, t)), g: g, lage: lage);
    }
  }
  final bonbon = Float64List(_n(1.5));
  for (final (t, a) in const [(0.05, 1.0), (0.42, 0.7), (0.95, 0.9)]) {
    _moden(bonbon, z, t, 0.05 * a, const [(3300, 1, 0.02), (5100, 0.6, 0.014)]);
    _stoss(bonbon, z, t + 0.03, 0.09 * a, 0.014, Filter.band(900, q: 2));
  }
  b.mische(Probe.mono(bonbon), _n(7.5), g: 0.8, lage: 0.4);
  return _imSaal(b, hall: 0.5, aus: 0.9, samen: 1822);
}

// --- Auf Sendung ------------------------------------------------------------------------

/// Unten in der Stadt schlägt die Domglocke, und im selben Augenblick schlägt
/// sie aus dem Lautsprecher. Dazwischen passt kein Blatt Papier.
Bus _domradio(KlangZufall z) {
  final fern = Float64List(_n(7.6)), nah = Float64List(_n(7.6));
  for (var k = 0; k < 4; k++) {
    _turm(fern, z, 0.05 + 1.75 * k, 147, 0.3);
    _turm(nah, z, 0.05 + 1.75 * k, 147, 0.3, lang: 0.8);
  }
  final schnee = Filter.tief(1300);
  schnee.lauf(fern);
  _durchsRadio(nah, z, rauschen: 0.01);
  final b = Bus(fern.length, ring: false)..mische(Probe.mono(fern), 0, g: 1.0, lage: -0.75);
  b.addiere(Raum.neu(3.2, vor: 0.06, dumpf: 0.7, samen: 1823).hall(b), 0.7);
  b.mische(Probe.mono(nah), 0, g: 0.9, lage: 0.6);
  return b..blende(ein: 0.001, aus: 2.2);
}

/// Hundert Leute atmen ein. Danach wartet alles.
Bus _hundertatmen(KlangZufall z) {
  final b = Bus(_n(3.2), ring: false);
  for (var k = 0; k < 90; k++) {
    final p = Float64List(_n(1.5)), lang = 0.75 + 0.45 * z.naechste();
    _wusch(p, z, 0, lang, 0.3 + 0.2 * z.naechste(), Filter.band(850 + 1500 * z.naechste(), q: 0.9), ein: 0.78);
    b.mische(Probe.mono(p), _n(0.02 + 0.4 * z.naechste()), g: 0.16, lage: 0.95 * z.rauschen());
  }
  return _imSaal(b, hall: 0.45, aus: 0.9, samen: 1824);
}

/// Ihre Hand zittert ein wenig. Man hört es am Papier.
Bus _kartezittert(KlangZufall z) {
  final p = Float64List(_n(2.3)), karte = Filter.band(2300, q: 0.7), hell = Filter.hoch(4200);
  _wusch(p, z, 0.02, 0.22, 0.3, Filter.band(1700, q: 0.6), ein: 0.4);
  for (var i = _n(0.35); i < _n(2.1); i++) {
    final s = i / musikRate, w = math.pow(0.5 + 0.5 * math.sin(zweiPi * (8.3 * s + 0.4 * math.sin(3 * s))), 6), x = z.rauschen();
    p[i] += (0.22 * karte.schritt(x) + 0.09 * hell.schritt(x)) * w * weich((s - 0.35) / 0.3) * weich((2.1 - s) / 0.6);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.6, samen: 1825), hall: 0.12, nach: 0.4);
}

/// Jemand setzt sich sehr plötzlich hin. Danach klatscht eine einzige Person,
/// mit kalten Händen, im Dreivierteltakt.
Bus _walzerklatscht(KlangZufall z) {
  final p = Float64List(_n(6.2));
  _wusch(p, z, 0.02, 0.16, 0.2, Filter.band(1300, q: 0.6), ein: 0.6);
  _stoss(p, z, 0.17, 0.9, 0.03, Filter.tief(320));
  _stuhlknarrt(p, z, 0.18, 0.4, 250, 0.24);
  for (var takt = 0; takt < 5; takt++) {
    for (var k = 0; k < 3; k++) {
      final t = 1.5 + 0.84 * takt + 0.28 * k + 0.012 * z.rauschen(), a = (k == 0 ? 1.0 : 0.55) * (takt == 4 ? 0.7 : 1);
      _stoss(p, z, t, 1.0 * a, 0.006, Filter.band(k == 0 ? 980 : 1240, q: 1.1));
      _stoss(p, z, t, 0.5 * a, 0.0015, Filter.hoch(2500));
    }
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 1826), hall: 0.5, nach: 1.1);
}

/// Frank hält die große Glastür auf. Es schneit herein, man hört den Wind und
/// die Uhr, und niemand geht.
Bus _tuerschnee(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _moden(p, z, 0.05, 0.24, const [(310, 1, 0.1), (870, 0.7, 0.07), (2100, 0.3, 0.05)]);
  _quietscht(p, z, 0.3, 0.7, 0.03, 610, 470);
  _hoehenwind(p, z, 0.4, 6.9, 0.5);
  for (var k = 0; k < 6; k++) {
    _moden(p, z, 1.3 + k, 0.14, [(k.isEven ? 1210 : 960, 1, 0.03), (2700, 0.4, 0.015), (330, 0.6, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.022, dumpf: 0.55, samen: 1827), hall: 0.45, nach: 1.0);
}

/// Erst einer, dann das ganze Foyer. Es ist warm gemeint. Es klingt, als ginge
/// irgendwo leise eine Tür zu.
Bus _klatschttuer(KlangZufall z) {
  final b = Bus(_n(8.2), ring: false), einer = Float64List(_n(1.6)), tuer = Float64List(_n(1.2));
  for (var t = 0.03; t < 1.4; t += 0.24) {
    _stoss(einer, z, t, 0.8, 0.005, Filter.band(1150, q: 1.1));
  }
  b.mische(Probe.mono(einer), 0, g: 0.8, lage: 0.3);
  saalKlatscht(b, z, 0.9, 7.0, leute: 78, an: 1.3, aus: 1.4, g: 0.85);
  _stoss(tuer, z, 0.02, 0.5, 0.035, Filter.tief(210));
  _moden(tuer, z, 0.02, 0.5, const [(74, 1, 0.35), (151, 0.6, 0.2), (420, 0.12, 0.1)]);
  b.mische(Probe.mono(tuer), _n(6.7), g: 1.1, lage: -0.7);
  return _imSaal(b, hall: 0.5, aus: 1.0, samen: 1828);
}

/// Man drückt einen Knopf, und das Klatschen hört auf, als hätte es jemand abgeschnitten.
Bus _klatschenab(KlangZufall z) {
  final b = Bus(_n(2.6), ring: false), p = Float64List(_n(1.0));
  saalKlatscht(b, z, 0, 2.6, leute: 60, an: 0.02, aus: 0.05);
  final schnitt = _n(1.4);
  for (var i = 0; i < b.n; i++) {
    final h = weich(i / musikRate / 0.25) * (i < schnitt ? 1.0 : math.exp(-(i - schnitt) / (0.0012 * musikRate)));
    b.l[i] *= h;
    b.r[i] *= h;
  }
  _stoss(p, z, 0.0, 0.7, 0.002, Filter.band(1900, q: 0.7));
  _moden(p, z, 0.0, 0.2, const [(740, 1, 0.03), (1750, 0.6, 0.02)]);
  b.mische(Probe.mono(p), schnitt, g: 0.8);
  // Kein Nachhall: Das ist ja gerade das Unheimliche.
  return b..blende(ein: 0.001, aus: 0.4);
}

/// Weit weg läutet eine kleine Glocke, einmal. Danach summt es, tief und
/// gleichmäßig, durch das ganze Haus.
Bus _gondelgeht(KlangZufall z) {
  final p = Float64List(_n(7.0));
  _messing(p, z, 0.04, 0.6);
  _seilsummen(p, z, 1.0, 5.9, (s) => weich(s / 2.6), (s) => 1.3 * weich(s / 1.6) * weich((5.9 - s) / 1.8));
  final haus = [Filter.tief(900), Filter.tief(1800), Filter.glocke(74, 5, q: 1.2)];
  for (final f in haus) {
    f.lauf(p);
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.035, dumpf: 0.65, samen: 1829), hall: 0.7, nach: 1.4);
}

/// Ein gespanntes Stahlseil im Wind. [fall]: Es wird langsamer und verstummt.
void _seilton(Float64List p, KlangZufall z, double ab, double dauer, double f, double a, {double Function(double s)? hoehe}) {
  final wind = Filter.band(f * 3, q: 14), wind2 = Filter.band(f * 5.02, q: 18), wand = Wanderer(z, 0.9);
  var ph = 0.0;
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, h = hoehe == null ? 1.0 : hoehe(s), w = z.rauschen(), l = a * weich(s / 0.8) * weich((dauer - s) / 1.4) * (0.65 + 0.35 * wand.schritt());
    ph += f * h * (1 + 0.004 * math.sin(zweiPi * 0.7 * s)) / musikRate;
    if (i % 256 == 0 && hoehe != null) {
      wind.stimme(Filter.band(f * 3 * h, q: 14));
      wind2.stimme(Filter.band(f * 5.02 * h, q: 18));
    }
    p[_n(ab) + i] += l * (0.34 * math.sin(zweiPi * ph) + 0.2 * math.sin(2 * zweiPi * ph + 0.6) + 0.13 * math.sin(3.01 * zweiPi * ph) + 0.05 * math.sin(5.03 * zweiPi * ph) + 1.4 * wind.schritt(w) + 0.8 * wind2.schritt(w));
  }
}

/// Das Seil wird langsamer. Es singt noch einen tiefen Ton, dann schweigt es.
Bus _seilhaelt(KlangZufall z) {
  final p = Float64List(_n(6.8));
  _seilsummen(p, z, 0, 3.2, (s) => weich((3.1 - s) / 2.6), (s) => 0.9 * weich(s / 0.3) * weich((3.2 - s) / 1.2));
  _seilton(p, z, 0.6, 5.8, 98, 0.5, hoehe: (s) => 1 - 0.32 * weich(s / 3.4));
  _hoehenwind(p, z, 2.6, 4.1, 0.16);
  return _raum(p, raum: Raum.neu(2.4, vor: 0.03, dumpf: 0.6, samen: 1830), hall: 0.5, nach: 1.4);
}

/// Hinter dir fällt eine Kuchengabel auf den Boden.
Bus _kuchengabel(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (final (t, a) in const [(0.03, 1.0), (0.21, 0.6), (0.33, 0.45), (0.41, 0.3), (0.465, 0.22), (0.505, 0.15), (0.535, 0.1)]) {
    _moden(p, z, t, 0.26 * a, [(2650 + 130 * z.naechste(), 1, 0.3), (4720, 0.7, 0.2), (7300, 0.4, 0.12), (1180, 0.3, 0.1)]);
    _stoss(p, z, t, 0.25 * a, 0.002, Filter.band(1500, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.5, samen: 1831), hall: 0.5, nach: 1.2);
}

/// Schnipp. Mitten im Satz ist es still, und die Spule dreht sich noch ein wenig aus.
Bus _bandschnitt(KlangZufall z) {
  final p = Float64List(_n(6.4)), rede = murmeln(z, 1.5, 196).l, funk = Float64List(_n(1.5));
  for (var i = 0; i < funk.length && i < rede.length; i++) {
    funk[i] = 0.55 * rede[i];
  }
  _durchsRadio(funk, z, rauschen: 0.014);
  for (var i = 0; i < _n(1.1); i++) {
    p[i] += funk[i] * weich(i / musikRate / 0.05);
  }
  // Der Draht: eine sehr scharfe Schere, einmal.
  _stoss(p, z, 1.08, 0.7, 0.0025, Filter.hoch(2600));
  _moden(p, z, 1.1, 0.3, const [(3250, 1, 0.09), (5100, 0.7, 0.06), (1480, 0.5, 0.05)]);
  // Das Ende vom Band schlägt an, bei jeder Umdrehung, immer langsamer.
  var t = 1.45, d = 0.17;
  for (var k = 0; k < 13 && t < 6.0; k++) {
    final a = 1 - 0.055 * k;
    _stoss(p, z, t, 0.3 * a, 0.006, Filter.band(1500, q: 0.7));
    _moden(p, z, t, 0.05 * a, const [(620, 1, 0.03)]);
    _wusch(p, z, t, d * 0.9, 0.05 * a, Filter.band(800, q: 0.9), ein: 0.5);
    t += d;
    d *= 1.17;
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.01, dumpf: 0.55, samen: 1832), hall: 0.22, nach: 0.7);
}

/// Ein Telefon, das im ganzen Haus klingelt und in jeder Küche der Stadt.
/// [mal] Rufe, danach mit [ab] ein Knacken in der Leitung.
Bus _amtsruf(KlangZufall z, int mal, {bool ab = false, bool leer = false}) {
  final p = Float64List(_n(2.05 * mal + (ab ? 0.9 : 0)));
  for (var k = 0; k < mal; k++) {
    final t = 0.05 + 2.05 * k, lang = ab && k == mal - 1 ? 0.7 : 1.15;
    for (var d = 0.0; d < lang; d += 0.046) {
      final hoch = (d / 0.046).round().isEven;
      _moden(p, z, t + d, 0.11, [(hoch ? 1310 : 1572, 1, 0.45), (hoch ? 3420 : 3910, 0.5, 0.22), (hoch ? 5900 : 6500, 0.2, 0.1)]);
    }
  }
  if (ab) {
    final t = 2.05 * (mal - 1) + 0.86;
    _stoss(p, z, t, 0.6, 0.004, Filter.band(1500, q: 0.7));
    _moden(p, z, t, 0.2, const [(560, 1, 0.04), (1400, 0.6, 0.03)]);
  }
  return _raum(p, raum: leer ? Raum.neu(2.3, vor: 0.04, dumpf: 0.6, samen: 1833) : Raum.neu(1.3, vor: 0.015, dumpf: 0.5, samen: 1834), hall: leer ? 0.9 : 0.35, nach: 1.1);
}

/// Der Wind geht, und man hört ein Seil, das leise singt.
Bus _seilsingt(KlangZufall z) {
  final p = Float64List(_n(7.6));
  _hoehenwind(p, z, 0, 7.5, 0.3);
  _seilton(p, z, 0.5, 6.6, 146.8, 0.42, hoehe: (s) => 1 + 0.012 * math.sin(zweiPi * 0.23 * s));
  _seilton(p, z, 1.8, 5.0, 220, 0.16);
  return _raum(p, raum: Raum.neu(2.6, vor: 0.03, dumpf: 0.6, samen: 1835), hall: 0.5, nach: 1.2);
}

/// Da draußen steht jemand auf, und die Gondel schwankt. Man hört es durch den Hörer.
Bus _gondelschwankt(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _wusch(p, z, 0.05, 0.5, 0.2, Filter.band(1700, q: 0.7), ein: 0.5);
  _stuhlknarrt(p, z, 0.3, 0.35, 340, 0.2);
  for (final (t, auf, a) in const [(0.85, true, 0.12), (2.05, false, 0.09), (3.2, true, 0.055)]) {
    _quietscht(p, z, t, 0.75, a, auf ? 700 : 860, auf ? 880 : 690);
    _moden(p, z, t + 0.5, 1.4 * a, const [(88, 1, 0.25), (190, 0.6, 0.15)]);
  }
  _hoehenwind(p, z, 0, 4.6, 0.3);
  _durchsRadio(p, z, rauschen: 0.012);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 1836), hall: 0.15, nach: 0.5);
}

/// Enzo spuckt in die Hände und zieht. Die Rolle zuckt, das Licht wird gelb,
/// dann braun. Das Seil rührt sich keinen Fingerbreit.
Bus _lichtbraun(KlangZufall z) {
  final p = Float64List(_n(6.4));
  for (final t in const [0.04, 0.3]) {
    _stoss(p, z, t, 0.18, 0.012, Filter.band(2400, q: 0.8));
  }
  for (final (t, a) in const [(0.6, 0.5), (0.82, 0.45)]) {
    _wusch(p, z, t, 0.18, a, Filter.band(1300, q: 0.7), ein: 0.4);
  }
  _hebel(p, z, 1.25, 0.9);
  // Der Motor steht unter Last, und der Strom geht in die Knie.
  final zieht = Filter.tief(1100), wand = Wanderer(z, 7);
  var ph = 0.0, ph2 = 0.0;
  for (var i = 0; i < _n(3.6); i++) {
    final s = i / musikRate, u = s / 3.6;
    ph += (52 - 17 * weich(u / 0.8)) / musikRate;
    ph2 += (100 - 30 * weich(u / 0.8)) / musikRate;
    final x = 0.5 * math.sin(zweiPi * ph) + 0.4 * math.sin(2 * zweiPi * ph + 1) + 0.3 * math.sin(3 * zweiPi * ph) + 0.22 * math.sin(5 * zweiPi * ph) + 0.12 * math.sin(7 * zweiPi * ph);
    p[_n(1.35) + i] += weich(s / 0.12) * weich((3.6 - s) / 0.1) * (0.34 * zieht.schritt(x) * (0.8 + 0.2 * wand.schritt()) + 0.05 * math.sin(zweiPi * ph2) + 0.03 * math.sin(3 * zweiPi * ph2));
  }
  _stuhlknarrt(p, z, 1.9, 1.6, 130, 0.35);
  _stuhlknarrt(p, z, 3.2, 1.4, 105, 0.4);
  _hebel(p, z, 4.95, 0.9);
  _wusch(p, z, 5.05, 1.0, 0.2, Filter.band(380, q: 0.8), ein: 0.1);
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 1837), hall: 0.35, nach: 1.0);
}

/// Hundert Meter Kamerakabel laufen von der Rolle, quer durch das Foyer.
Bus _kabelrollt(KlangZufall z) {
  final p = Float64List(_n(6.6)), gummi = Filter.band(520, q: 0.8), boden = Filter.band(1900, q: 0.9);
  var um = 0.0;
  for (var i = 0; i < _n(6.4); i++) {
    final s = i / musikRate, v = weich(s / 1.4) * weich((6.3 - s) / 1.6), alt = um;
    um += (0.5 + 2.6 * v) / musikRate;
    final x = z.rauschen();
    p[i] += v * (0.35 * gummi.schritt(x) * (0.7 + 0.3 * math.sin(zweiPi * um)) + 0.13 * boden.schritt(x));
    if (um.floor() != alt.floor()) {
      _moden(p, z, s, 0.2 * (0.4 + 0.6 * v), const [(124, 1, 0.12), (356, 0.6, 0.09), (980, 0.25, 0.05)]);
      _stoss(p, z, s, 0.2 * v, 0.008, Filter.band(700, q: 0.8));
    }
  }
  _stoss(p, z, 6.25, 0.4, 0.02, Filter.tief(500));
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 1838), hall: 0.38, nach: 1.0);
}

/// „Und zieht!“ Hundert Leute ziehen, jeder wann er will. Das Kabel macht einen
/// Buckel und schüttelt sich. Draußen rührt sich nichts.
Bus _hauruck(KlangZufall z) {
  final b = Bus(_n(5.0), ring: false);
  for (var k = 0; k < 80; k++) {
    final p = Float64List(_n(1.1)), f = z.naechste() < 0.6 ? 95 + 50 * z.naechste() : 170 + 80 * z.naechste(), lang = 0.45 + 0.4 * z.naechste(), s = Schwinger(z.naechste());
    final mund = [Filter.band(430 + 120 * z.naechste(), q: 3.5), Filter.band(1050 + 300 * z.naechste(), q: 4)];
    for (var i = 0; i < _n(lang); i++) {
      final u = i / _n(lang), q = s.saege(f * (1 + 0.18 * math.sin(math.pi * u) - 0.1 * u)) + 0.5 * z.rauschen();
      p[i] = (mund[0].schritt(q) + 0.5 * mund[1].schritt(q)) * math.pow(math.sin(math.pi * math.pow(u, 0.6)), 0.8);
    }
    // Die einen sofort, die anderen nach kurzem Überlegen, und Station drei etwas später.
    final wann = k < 26 ? 0.05 + 0.2 * z.naechste() : k < 60 ? 0.5 + 0.8 * z.naechste() : 1.7 + 0.9 * z.naechste();
    b.mische(Probe.mono(p), _n(wann), g: 0.1 + 0.08 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  final kabel = Float64List(_n(4.8));
  for (final (t, a) in const [(0.3, 1.0), (1.1, 0.7), (2.1, 0.8)]) {
    _stuhlknarrt(kabel, z, t, 0.9, 120 + 40 * z.naechste(), 0.4 * a);
    _wusch(kabel, z, t + 0.15, 0.5, 0.35 * a, Filter.band(620, q: 0.7), ein: 0.2);
    _stoss(kabel, z, t + 0.45, 0.5 * a, 0.03, Filter.tief(400));
  }
  _hoehenwind(kabel, z, 2.6, 2.2, 0.2);
  b.mische(Probe.mono(kabel), 0, g: 0.8);
  return _imSaal(b, hall: 0.45, aus: 1.0, samen: 1839);
}

/// Es gibt einen Ruck. Das Kabel springt, drei Leute sitzen auf dem Boden, und
/// die Gondel rumst gegen die Rampe.
Bus _ruckrampe(KlangZufall z) {
  final p = Float64List(_n(4.8));
  _stoss(p, z, 0.04, 0.9, 0.025, Filter.tief(600));
  _moden(p, z, 0.04, 0.5, const [(82, 1, 0.25), (205, 0.7, 0.15), (640, 0.3, 0.1)]);
  _wusch(p, z, 0.08, 0.7, 0.7, Filter.band(700, q: 0.6), ein: 0.15);
  _seilsummen(p, z, 0.1, 2.2, (s) => weich(s / 0.5), (s) => 0.9 * weich(s / 0.1) * weich((2.2 - s) / 0.3));
  for (final (t, a) in const [(0.72, 1.0), (1.0, 0.8), (1.12, 0.5)]) {
    _stoss(p, z, t, 0.8 * a, 0.03, Filter.tief(300));
    _moden(p, z, t, 0.4 * a, const [(66, 1, 0.16), (128, 0.6, 0.1)]);
  }
  _anstoss(p, z, 2.35, 1.3);
  _geschirr(p, z, 2.4, 0.6, 5, 0.1);
  return _raum(p, raum: Raum.neu(1.7, vor: 0.02, dumpf: 0.55, samen: 1840), hall: 0.42, nach: 1.2);
}

/// Der Wind hört auf, als hätte er gewonnen und wüsste nicht, was.
Bus _windhoertauf(KlangZufall z) {
  final p = Float64List(_n(5.4)), tief = Filter.band(260, q: 0.7), heul = Filter.band(700, q: 6), boe = Wanderer(z, 0.8);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen(), h = 0.6 + 0.4 * boe.schritt(), l = weich(s / 0.3) * (s < 2.4 ? 1 : math.exp(-(s - 2.4) / 0.42));
    if (i % 512 == 0) heul.stimme(Filter.band(700 + 130 * h - 260 * weich((s - 2.2) / 1.2), q: 6));
    p[i] = 0.75 * l * h * (tief.schritt(x) + 0.7 * heul.schritt(x));
  }
  // Eine Flocke Schnee rutscht vom Dach.
  _stoss(p, z, 4.35, 0.14, 0.05, Filter.band(420, q: 0.6));
  return _raum(p, raum: Raum.neu(1.9, vor: 0.025, dumpf: 0.6, samen: 1841), hall: 0.35, nach: 1.0);
}

/// Der große Zeiger im Foyer springt eine Minute weiter.
Bus _zeigerspringt(KlangZufall z) {
  final p = Float64List(_n(1.8));
  _stoss(p, z, 0.03, 0.3, 0.003, Filter.band(1900, q: 0.8));
  _moden(p, z, 0.03, 0.14, const [(1480, 1, 0.04), (2900, 0.5, 0.025)]);
  _stoss(p, z, 0.17, 0.8, 0.012, Filter.band(420, q: 0.7));
  _moden(p, z, 0.17, 0.5, const [(147, 1, 0.5), (311, 0.6, 0.35), (742, 0.35, 0.2), (1630, 0.2, 0.12)]);
  _moden(p, z, 0.27, 0.12, const [(152, 1, 0.3), (690, 0.4, 0.1)]);
  return _raum(p, raum: Raum.neu(2.0, vor: 0.022, dumpf: 0.55, samen: 1842), hall: 0.5, nach: 1.2);
}

/// Alle Mikrofone sind offen. Das Seil tropft, der Tee gluckert in den Kannen,
/// jemand sucht seine Brille, und eine Gans sagt etwas dazu.
Bus _allemikrofone(KlangZufall z) {
  final b = Bus(_n(10.6), ring: false);
  void da(double t, double lage, double g, double lang, void Function(Float64List p) macht) {
    final p = Float64List(_n(lang));
    macht(p);
    b.mische(Probe.mono(p), _n(t), g: g, lage: lage);
  }

  final klick = Float64List(_n(0.4));
  _stoss(klick, z, 0.02, 0.6, 0.004, Filter.band(1500, q: 0.7));
  _moden(klick, z, 0.02, 0.24, const [(610, 1, 0.05), (1500, 0.6, 0.03)]);
  b.mische(Probe.mono(klick), 0, g: 0.8);
  saalAtmet(b, z, 0.3, 10.0, leute: 40, g: 1.7);
  for (final t in const [1.0, 2.35, 3.9, 5.2, 6.9, 8.3]) {
    da(t, -0.8, 0.5, 0.5, (p) => _moden(p, z, 0.01, 0.3, [(1150 + 300 * z.naechste(), 1, 0.09), (2300, 0.4, 0.05)]));
  }
  // Tee: Blasen, die im Hals der Kanne hängen bleiben.
  da(1.6, 0.5, 0.55, 2.4, (p) {
    for (var k = 0; k < 9; k++) {
      final ab = 0.05 + 0.23 * k + 0.04 * z.naechste(), f0 = 260 + 90 * z.naechste();
      var ph = 0.0;
      for (var i = 0; i < _n(0.13); i++) {
        final s = i / musikRate;
        ph += f0 * (1 + 2.6 * s) / musikRate;
        p[_n(ab) + i] += 0.5 * math.sin(zweiPi * ph) * math.exp(-s / 0.035) * weich(s / 0.006);
      }
    }
  });
  da(4.0, 0.15, 0.6, 1.6, (p) {
    _wusch(p, z, 0, 0.5, 0.3, Filter.band(1500, q: 0.7), ein: 0.4);
    for (final t in const [0.55, 0.8, 1.05]) {
      _moden(p, z, t, 0.1, [(1900 + 600 * z.naechste(), 1, 0.03), (3300, 0.5, 0.02)]);
    }
  });
  b.mische(Probe.mono(murmeln(z, 1.5, 236).l), _n(3.2), g: 0.12, lage: -0.45);
  b.mische(Probe.mono(murmeln(z, 1.3, 128).l), _n(5.7), g: 0.12, lage: 0.7);
  b.mische(Probe.mono(_gansruf(z, 0.34, f: 420)), _n(7.3), g: 0.32, lage: -0.25);
  b.mische(gelaechter(z, 225, 3), _n(7.9), g: 0.16, lage: 0.35);
  _geschirrBus(b, z, 5.0, 0.7);
  da(8.9, 0.6, 0.4, 1.0, (p) => _stuhlknarrt(p, z, 0.02, 0.6, 310, 0.3));
  return _imSaal(b, hall: 0.4, aus: 1.0, samen: 1843);
}

void _geschirrBus(Bus b, KlangZufall z, double t, double g) {
  final p = Float64List(_n(1.4));
  _geschirr(p, z, 0.02, 0.7, 4, 0.3);
  b.mische(Probe.mono(p), _n(t), g: g, lage: 0.4);
}

// --- Danach -----------------------------------------------------------------------------

/// Du läutest, und im selben Augenblick schlägt alles, was schlagen kann: der
/// Dom, die Foyeruhr und jeder Turm in vierzig Kilometern Umkreis.
Bus _mitternacht(KlangZufall z) {
  const lang = 15.0;
  final b = Bus(_n(lang), ring: false), hier = Float64List(_n(lang));
  // Die kleine Tischglocke hat den Anfang gemacht.
  for (var t = 0.02; t < 1.5; t += 0.12) {
    _moden(hier, z, t, 0.15 * (1 - 0.3 * t), const [(2690, 1, 0.9), (4380, 0.6, 0.5), (1320, 0.5, 1.2), (6450, 0.3, 0.3)]);
  }
  for (var k = 0; k < 12; k++) {
    _moden(hier, z, 0.05 + 1.12 * k, 0.22, const [(233, 1, 1.9), (466, 0.6, 1.4), (699, 0.4, 1.0), (1180, 0.25, 0.6)]);
  }
  b.mische(Probe.mono(hier), 0, g: 0.9, lage: 0.15);
  // Der Dom zuerst, dann die anderen, und jeder hat seinen eigenen Schritt.
  final fern = Bus(b.n, ring: false);
  for (final (f, takt, ab, a, lage) in const [
    (147.0, 1.62, 0.05, 0.42, -0.55),
    (196.0, 1.31, 0.05, 0.26, 0.6),
    (220.0, 1.46, 0.35, 0.2, -0.9),
    (293.7, 0.98, 0.7, 0.16, 0.9),
    (330.0, 1.12, 1.1, 0.12, 0.3),
    (440.0, 0.74, 1.6, 0.09, -0.3),
    (587.3, 0.63, 2.1, 0.07, 0.75),
    (370.0, 0.88, 2.7, 0.08, -0.75),
  ]) {
    final p = Float64List(b.n);
    for (var t = ab; t < lang - 1.5; t += takt * (0.985 + 0.03 * z.naechste())) {
      _turm(p, z, t, f, a, lang: f > 400 ? 0.6 : 1);
    }
    fern.mische(Probe.mono(p), 0, g: 0.8, lage: lage);
  }
  fern.filtere([() => Filter.tief(2400)]);
  final weit = Raum.neu(3.8, vor: 0.08, dumpf: 0.7, samen: 1844).hall(fern);
  b
    ..addiere(fern, 0.8)
    ..addiere(weit, 0.75);
  return b..blende(ein: 0.001, aus: 3.6);
}

/// Alle fallen allen um den Hals.
Bus _umarmung(KlangZufall z) {
  final b = Bus(_n(7.6), ring: false);
  // Ein Jubel ist ein „Ah“, das nicht aufhören will.
  for (var k = 0; k < 64; k++) {
    final lang = 1.2 + 1.8 * z.naechste(), hoch = z.naechste() < 0.45, f = hoch ? 290 + 130 * z.naechste() : 155 + 80 * z.naechste(), p = Float64List(_n(lang)), s = Schwinger(z.naechste());
    final m = [Filter.band(700 + 200 * z.naechste(), q: 3.5), Filter.band(1300 + 500 * z.naechste(), q: 4), Filter.band(2800, q: 3)], wand = Wanderer(z, 6);
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length, q = s.saege(f * (0.86 + 0.3 * math.sin(math.pi * math.pow(u, 0.5)) + 0.02 * wand.schritt())) + 0.3 * z.rauschen();
      p[i] = (m[0].schritt(q) + 0.7 * m[1].schritt(q) + 0.3 * m[2].schritt(q)) * math.pow(math.sin(math.pi * math.pow(u, 0.55)), 0.8);
    }
    b.mische(Probe.mono(p), _n(0.05 + 2.4 * math.pow(z.naechste(), 1.6)), g: 0.05 + 0.06 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  saalLacht(b, z, 0.6, 5.6, leute: 46, g: 0.75);
  saalRedet(b, z, 1.4, 6.0, leute: 40, g: 1.1, an: 1.2);
  saalKlatscht(b, z, 0.3, 4.4, leute: 24, g: 0.45, an: 0.5);
  for (final t in const [1.2, 2.1, 2.9, 4.0]) {
    _geschirrBus(b, z, t, 0.5);
  }
  return _imSaal(b, hall: 0.5, aus: 2.2, samen: 1845);
}

/// Eine alte Stimme singt [noten], nicht ganz genau.
Probe _alteStimme(KlangZufall z, List<(int, double, String)> noten, double schlag, int lage) {
  final p = _stimme(z, [for (final (m, d, v) in noten) (m + lage, d, v)], schlag, tuer: 2900), wackel = Wanderer(z, 7);
  for (var i = 0; i < p.length; i++) {
    p[i] *= 0.8 + 0.2 * wackel.schritt();
  }
  return Probe.mono(p);
}

/// Station drei singt drei verschiedene Geburtstagslieder gleichzeitig, und bei
/// „hoch“ treffen sie sich. Alle drei sind erfunden.
Bus _dreilieder(KlangZufall z) {
  final b = Bus(_n(9.8), ring: false);
  const eins = [(65, 1.0, 'o'), (67, 0.5, 'e'), (69, 1.5, 'a'), (65, 1.0, 'u'), (70, 1.0, 'i'), (69, 1.0, 'a'), (67, 2.0, 'e'), (69, 1.0, 'a'), (70, 1.0, 'e'), (72, 1.0, 'u'), (74, 1.0, 'e'), (77, 4.0, 'o')];
  const zwei = [(72, 0.5, 'i'), (72, 0.5, 'a'), (74, 1.0, 'e'), (72, 1.0, 'a'), (69, 1.0, 'o'), (65, 1.0, 'a'), (67, 1.0, 'e'), (69, 0.5, 'i'), (70, 0.5, 'a'), (69, 1.0, 'u'), (67, 1.0, 'a'), (64, 1.0, 'e'), (65, 1.0, 'a'), (69, 1.0, 'e'), (77, 4.0, 'o')];
  const drei = [(65, 1.5, 'a'), (65, 0.5, 'e'), (72, 1.0, 'o'), (70, 1.0, 'a'), (69, 2.0, 'e'), (62, 1.0, 'i'), (64, 1.0, 'a'), (65, 1.0, 'u'), (67, 1.0, 'a'), (69, 1.0, 'e'), (72, 1.0, 'a'), (77, 4.0, 'o')];
  double laenge(List<(int, double, String)> l) => l.fold(0.0, (s, n) => s + n.$2) - 4;
  for (final (nr, lied) in const [eins, zwei, drei].indexed) {
    for (var k = 0; k < 5; k++) {
      final tief = k > 2, schlag = 0.47, wann = 0.05 + (12 - laenge(lied)) * schlag + 0.05 * z.naechste() + (nr == 2 && tief ? 0.12 : 0);
      b.mische(_alteStimme(z, lied, schlag, (tief ? -12 : 0) - 5), _n(wann), g: 0.32 * (0.7 + 0.3 * z.naechste()), lage: -0.7 + 0.7 * nr + 0.25 * z.rauschen());
    }
  }
  return _imSaal(b, hall: 0.5, aus: 1.3, samen: 1846);
}

/// Sie pustet. Es dauert ein wenig. Niemand hilft ihr.
Bus _kerzeaus(KlangZufall z) {
  final p = Float64List(_n(3.4));
  _wusch(p, z, 0.03, 0.6, 0.12, Filter.band(1300, q: 0.9), ein: 0.8);
  final luft = Filter.band(900, q: 0.6), flamme = Filter.tief(260), wand = Wanderer(z, 24);
  for (var i = 0; i < _n(1.6); i++) {
    final s = i / musikRate, x = z.rauschen(), l = weich(s / 0.12) * weich((1.6 - s) / 0.6) * (0.75 + 0.25 * math.sin(zweiPi * 1.9 * s));
    p[_n(0.8) + i] += l * (0.42 * luft.schritt(x) + (s < 1.35 ? 0.6 : 0) * flamme.schritt(x) * math.max(0, wand.schritt()));
  }
  _wusch(p, z, 2.3, 0.4, 0.08, Filter.hoch(3800), ein: 0.1);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.6, samen: 1847), hall: 0.2, nach: 0.6);
}

/// Eine Wunderkerze: Eisen, das verbrennt, hell und eilig.
void _sprueht(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  final zisch = Filter.hoch(5200), mitte = Filter.band(3100, q: 0.7), wand = Wanderer(z, 14);
  for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen(), l = a * weich(s / 0.25) * weich((dauer - s) / 0.5) * (0.7 + 0.3 * wand.schritt());
    p[_n(ab) + i] += l * (0.3 * zisch.schritt(x) + 0.16 * mitte.schritt(x));
  }
  for (var t = 0.1; t < dauer - 0.1; t += 0.006 + 0.05 * math.pow(z.naechste(), 2)) {
    if (_n(ab + t) >= p.length - 200) break;
    _stoss(p, z, ab + t, a * (0.2 + 0.8 * z.naechste()) * weich((dauer - t) / 0.5), 0.0009 + 0.001 * z.naechste(), Filter.hoch(2600 + 2500 * z.naechste()));
  }
}

/// Ein einziges Streichholz.
void _zuendholz(Float64List p, KlangZufall z, double ab, double a) {
  final reib = Filter.band(3300, q: 0.8), rausch = Filter.band(900, q: 0.6);
  for (var i = 0; i < _n(0.2); i++) {
    p[_n(ab) + i] += 0.6 * a * reib.schritt(z.rauschen()) * weich(i / _n(0.2) / 0.3) * weich((1 - i / _n(0.2)) / 0.2);
  }
  for (var i = 0; i < _n(0.8); i++) {
    final s = i / musikRate;
    p[_n(ab + 0.18) + i] += 0.7 * a * rausch.schritt(z.rauschen()) * weich(s / 0.03) * math.exp(-s / 0.18);
  }
}

/// Von da an geht das Licht von Hand zu Hand, einmal rund um die Terrasse.
Bus _lichtreihum(KlangZufall z) {
  final b = Bus(_n(9.4), ring: false), holz = Float64List(_n(1.3));
  _zuendholz(holz, z, 0.03, 1);
  b.mische(Probe.mono(holz), 0, g: 0.8);
  for (var k = 0; k < 26; k++) {
    final p = Float64List(_n(4.6)), lage = math.sin(zweiPi * k / 26);
    _sprueht(p, z, 0, 2.4 + 1.8 * z.naechste(), 0.5);
    b.mische(Probe.mono(p), _n(1.0 + 0.19 * k + 0.05 * z.naechste()), g: 0.3 * (0.6 + 0.4 * math.cos(zweiPi * k / 26).abs()), lage: 0.95 * lage);
  }
  return b..blende(ein: 0.001, aus: 2.2);
}

/// Euer kleiner Stern: Er zischt, und dann brennt er.
Bus _wunderkerze(KlangZufall z) {
  final p = Float64List(_n(7.4));
  _zuendholz(p, z, 0.02, 0.7);
  _sprueht(p, z, 0.35, 6.8, 0.8);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.01, dumpf: 0.6, samen: 1848), hall: 0.12, nach: 0.5);
}

/// Erst fragt einer etwas, dann noch jemand. Es klingt wie Regen, der sich nicht
/// sicher ist, und dann ist er es.
Bus _fragenregen(KlangZufall z) {
  final b = Bus(_n(9.8), ring: false);
  for (var k = 0; k < 96; k++) {
    final ab = k == 0 ? 0.3 : k == 1 ? 1.7 : k == 2 ? 2.7 : 3.2 + 5.2 * math.pow(z.naechste(), 0.62), f = z.naechste() < 0.5 ? 108 + 50 * z.naechste() : 190 + 100 * z.naechste();
    final silben = 3 + (4 * z.naechste()).floor(), p = Float64List(_n(0.17 * silben + 0.35)), s = Schwinger(z.naechste());
    final a = Filter.band(520, q: 4), c = Filter.band(1500, q: 5);
    var t = 0.0;
    for (var i = 0; i < silben; i++) {
      final letzte = i == silben - 1, lang = letzte ? 0.26 : 0.11 + 0.05 * z.naechste(), o = 420 + 380 * z.naechste(), h = 1100 + 900 * z.naechste();
      a.stimme(Filter.band(o, q: 4));
      c.stimme(Filter.band(h, q: 5));
      for (var j = 0; j < _n(lang) && _n(t) + j < p.length; j++) {
        final u = j / _n(lang), q = s.saege(f * (letzte ? 1.0 + 0.42 * u : 1 - 0.03 * i)) + 0.12 * z.rauschen();
        p[_n(t) + j] = (a.schritt(q) + 0.6 * c.schritt(q)) * math.pow(math.sin(math.pi * u), 0.7);
      }
      t += lang + 0.03;
    }
    b.mische(Probe.mono(p), _n(ab), g: (k < 3 ? 0.3 : 0.08 + 0.14 * math.pow(z.naechste(), 2)), lage: 0.95 * z.rauschen());
  }
  return _imSaal(b, hall: 0.2, aus: 1.6, samen: 1849);
}

/// Der alte Datumsstempel klemmt. Dann macht es klack, klack, klack, neun Jahre lang.
Bus _stempelrad(KlangZufall z) {
  final p = Float64List(_n(5.4));
  _stuhlknarrt(p, z, 0.05, 0.5, 900, 0.09);
  var t = 0.8;
  for (var k = 0; k < 27; k++) {
    final a = k % 3 == 0 ? 1.0 : 0.65;
    _moden(p, z, t, 0.2 * a, [(1180 + 90 * (k % 3), 1, 0.022), (2500, 0.7, 0.015), (430, 0.5, 0.03)]);
    _stoss(p, z, t, 0.35 * a, 0.0016, Filter.band(2300, q: 0.7));
    t += k < 3 ? 0.42 - 0.07 * k : k < 21 ? 0.105 : 0.13 + 0.035 * (k - 21);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.55, samen: 1850), hall: 0.22, nach: 0.6);
}

/// Er haucht darauf und drückt den Stempel auf.
Bus _stempelab(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _wusch(p, z, 0.03, 0.55, 0.3, Filter.band(700, q: 0.7), ein: 0.3);
  _stoss(p, z, 0.95, 0.7, 0.018, Filter.band(330, q: 0.7));
  _moden(p, z, 0.95, 0.4, const [(112, 1, 0.09), (270, 0.6, 0.06), (720, 0.25, 0.03)]);
  _stoss(p, z, 1.22, 0.1, 0.01, Filter.band(1500, q: 0.8));
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.55, samen: 1850), hall: 0.2, nach: 0.6);
}

/// Der dritte Schrank: ein kleiner Schlüssel aus Messing, ein Schloss, das
/// fünfundsechzig Jahre gewartet hat, und Kleiderbügel.
Bus _dritterschrank(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (final (t, a) in const [(0.04, 0.5), (0.22, 0.7)]) {
    _moden(p, z, t, 0.16 * a, const [(2300, 1, 0.05), (4100, 0.6, 0.03), (890, 0.4, 0.04)]);
  }
  _stuhlknarrt(p, z, 0.7, 0.35, 720, 0.12);
  _moden(p, z, 1.12, 0.4, const [(360, 1, 0.07), (940, 0.8, 0.06), (2150, 0.4, 0.04)]);
  _stoss(p, z, 1.12, 0.45, 0.003, Filter.band(1300, q: 0.7));
  _quietscht(p, z, 1.7, 1.3, 0.045, 470, 690);
  _wusch(p, z, 1.8, 1.5, 0.12, Filter.band(520, q: 0.7), ein: 0.3);
  for (var k = 0; k < 6; k++) {
    final t = 3.0 + 0.16 * k + 0.05 * z.naechste();
    _moden(p, z, t, 0.08 * (1 - 0.12 * k), [(1750 + 260 * z.naechste(), 1, 0.12), (3900, 0.4, 0.06)]);
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.014, dumpf: 0.6, samen: 1851), hall: 0.3, nach: 0.9);
}

/// Hedda fängt an zu lachen, und es knackt darin. Marlies lacht mit. Dann Rosi.
Bus _dreilachen(KlangZufall z) {
  final b = Bus(_n(6.0), ring: false)
    ..mische(gelaechter(z, 176, 3), _n(0.05), g: 0.34, lage: -0.45)
    ..mische(gelaechter(z, 184, 6), _n(0.85), g: 0.44, lage: -0.45)
    ..mische(gelaechter(z, 236, 7), _n(1.7), g: 0.42, lage: 0.05)
    ..mische(gelaechter(z, 272, 6), _n(2.75), g: 0.42, lage: 0.5)
    ..mische(gelaechter(z, 180, 5), _n(2.9), g: 0.34, lage: -0.45)
    ..mische(gelaechter(z, 228, 5), _n(3.4), g: 0.32, lage: 0.05)
    ..mische(gelaechter(z, 266, 3), _n(4.2), g: 0.26, lage: 0.5);
  return _imSaal(b, hall: 0.35, aus: 1.0, samen: 1852);
}

/// Man hört im ganzen Land, wie hundert Leute atmen, die schlafen.
Bus _hundertschlaf(KlangZufall z) {
  final p = Float64List(_n(9.4)), leute = Bus(p.length, ring: false);
  saalAtmet(leute, z, 0, 9.3, leute: 60, g: 2.4);
  for (var i = 0; i < p.length; i++) {
    p[i] = leute.l[i] + leute.r[i];
  }
  _schnarcht(p, z, 1.2, 3.6, const []);
  _durchsRadio(p, z, rauschen: 0.009);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.8) * weich((9.4 - s) / 1.6);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.5, samen: 1853), hall: 0.25, nach: 0.6);
}

/// Walter stempelt „Erster Januar“, hundertmal. Hier sind es fünfzehn.
Bus _stempelei(KlangZufall z) {
  final p = Float64List(_n(7.2));
  var t = 0.05;
  for (var k = 0; k < 15; k++) {
    _stoss(p, z, t, 0.3, 0.012, Filter.band(500, q: 0.7));
    _moden(p, z, t, 0.2, const [(205, 1, 0.05), (610, 0.4, 0.03)]);
    _stoss(p, z, t + 0.17, 0.6, 0.016, Filter.band(300, q: 0.7));
    _moden(p, z, t + 0.17, 0.4, const [(104, 1, 0.09), (250, 0.6, 0.06), (700, 0.2, 0.03)]);
    _wusch(p, z, t + 0.26, 0.17, 0.12, Filter.band(2300, q: 0.7), ein: 0.4);
    t += 0.44 + 0.03 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.02, dumpf: 0.55, samen: 1854), hall: 0.35, nach: 0.9);
}

/// Am anderen Ende der Leitung zieht jemand einen Stuhl heran.
Bus _telefonstuhl(KlangZufall z) {
  final p = Float64List(_n(3.0)), schiebt = Filter.band(680, q: 1.1);
  for (var i = 0; i < _n(1.1); i++) {
    final s = i / musikRate;
    p[_n(0.2) + i] += 0.5 * schiebt.schritt(z.rauschen()) * weich(s / 0.1) * weich((1.1 - s) / 0.1) * math.pow(0.5 + 0.5 * math.sin(zweiPi * 38 * s * (1 - 0.1 * s)), 2);
  }
  _stuhlknarrt(p, z, 1.7, 0.45, 290, 0.24);
  _stoss(p, z, 1.75, 0.2, 0.02, Filter.tief(500));
  _durchsRadio(p, z, rauschen: 0.016);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.08) * weich((3.0 - s) / 0.5);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.5, samen: 1855), hall: 0.12, nach: 0.4);
}

/// Es ist so leise, dass man die Uhren nachgehen hört.
Bus _uhrennach(KlangZufall z) {
  final b = Bus(_n(7.4), ring: false);
  for (final (f, takt, lage, a) in const [(1250.0, 1.0, -0.6, 1.0), (940.0, 1.035, 0.65, 0.8), (1610.0, 0.985, 0.1, 0.5)]) {
    final p = Float64List(b.n);
    for (var k = 0; 0.06 + k * takt < 7.0; k++) {
      _moden(p, z, 0.06 + k * takt, 0.16 * a, [(k.isEven ? f : 0.8 * f, 1, 0.03), (2.3 * f, 0.4, 0.015), (0.3 * f, 0.6, 0.05)]);
    }
    b.mische(Probe.mono(p), 0, g: 0.8, lage: lage);
  }
  return _imSaal(b, hall: 0.7, aus: 1.6, samen: 1856);
}

/// Der Schleifstein: Funken fliegen, und es kreischt, dass zwei Leute „Herein!“ rufen.
Bus _kreischt(KlangZufall z) {
  final p = Float64List(_n(4.8)), stein = Filter.band(900, q: 0.7), schrei = Filter.band(4300, q: 7), schrei2 = Filter.band(6100, q: 9), wand = Wanderer(z, 9);
  var ph = 0.0;
  for (var i = 0; i < _n(4.3); i++) {
    final s = i / musikRate, dreh = 0.75 + 0.25 * math.sin(zweiPi * 3.1 * s), druck = weich((s - 0.6) / 0.15) * weich((3.7 - s) / 0.2) * (0.7 + 0.3 * wand.schritt()), x = z.rauschen();
    ph += (2140 + 190 * math.sin(zweiPi * 1.4 * s) + 60 * wand.schritt()) / musikRate;
    final q = ph % 1 * 2 - 1;
    p[i] += 0.12 * stein.schritt(x) * dreh * weich(s / 0.3) * weich((4.3 - s) / 0.5) + druck * dreh * (0.5 * schrei.schritt(x) + 0.4 * schrei2.schritt(x) + 0.09 * q);
  }
  for (var t = 0.7; t < 3.7; t += 0.02 + 0.05 * z.naechste()) {
    _stoss(p, z, t, 0.16 * z.naechste(), 0.0012, Filter.hoch(5000));
  }
  return _raum(p, raum: Raum.neu(1.2, vor: 0.015, dumpf: 0.5, samen: 1857), hall: 0.3, nach: 0.9);
}

/// Es rauscht. Dann atmet jemand ein, den man noch nie gehört hat.
Bus _leitungatem(KlangZufall z) {
  final p = Float64List(_n(4.6));
  _stoss(p, z, 0.04, 0.45, 0.004, Filter.band(1500, q: 0.7));
  _wusch(p, z, 2.5, 1.2, 0.4, Filter.band(1800, q: 0.8), ein: 0.78);
  _durchsRadio(p, z, rauschen: 0.05);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] *= weich(s / 0.02) * weich((4.6 - s) / 0.8);
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.003, dumpf: 0.5, samen: 1858), hall: 0.1, nach: 0.3);
}

/// In einem Fenster geht das Licht wieder an. Dann in zweien. Dann überall.
Bus _fensteran(KlangZufall z) {
  final b = Bus(_n(6.6), ring: false);
  for (var k = 0; k < 60; k++) {
    final p = Float64List(_n(1.4)), t = k == 0 ? 0.1 : k < 3 ? 1.2 + 0.25 * (k - 1) : 2.1 + 3.0 * math.pow(z.naechste(), 0.7), ton = const [72, 74, 77, 79, 81, 84, 86, 89][(8 * z.naechste()).floor()];
    _stoss(p, z, 0.005, 0.18, 0.002, Filter.band(1900, q: 0.8));
    _moden(p, z, 0.01, 0.1, [(_hz(ton), 1, 0.9), (_hz(ton) * 2.76, 0.25, 0.3)]);
    b.mische(Probe.mono(p), _n(t), g: k < 3 ? 0.7 : 0.16 + 0.2 * z.naechste(), lage: 0.95 * z.rauschen());
  }
  b.addiere(Raum.neu(2.6, vor: 0.05, dumpf: 0.55, samen: 1859).hall(b), 0.7);
  return b..blende(ein: 0.001, aus: 1.8);
}
