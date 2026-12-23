part of 'szenen.dart';

// Fernsehstudio Tannenhöhe, Januar 1961: eine Minute Dunkelheit, ein Kasten
// Kies mit zwölf Tellern darin und ein Schrei, den das ganze Land kennt.

/// Der große Hebel am Lichtpult: Kontakte, so lang wie eine Hand.
void _hebel(Float64List p, KlangZufall z, double t, double a) {
  _moden(p, z, t, 0.5 * a, const [(92, 1, 0.16), (176, 0.8, 0.13), (415, 0.6, 0.07), (930, 0.35, 0.04)]);
  _stoss(p, z, t, 0.55 * a, 0.004, Filter.band(1700, q: 0.7));
  _stoss(p, z, t + 0.045, 0.32 * a, 0.007, Filter.band(620, q: 1));
  _moden(p, z, t + 0.05, 0.16 * a, const [(1480, 1, 0.12), (2310, 0.6, 0.08)]);
}

/// Hundert Glühbirnen: ein Summen, das man erst hört, wenn es aufhört.
void _lampensummen(Float64List p, KlangZufall z, double ab, double dauer, double Function(double s) laut) {
  final i0 = _n(ab), wand = Wanderer(z, 2);
  final toene = [for (final (f, a) in const [(100.0, 1.0), (200.0, 0.55), (300.0, 0.4), (400.0, 0.28), (600.0, 0.16), (900.0, 0.08), (1300.0, 0.05)]) (f, a, z.naechste())];
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, h = laut(s) * (0.9 + 0.1 * wand.schritt());
    if (h <= 0) continue;
    for (final (f, a, ph) in toene) {
      p[i0 + i] += h * a * math.sin(zweiPi * (f * s + ph));
    }
  }
}

/// Blech zieht sich zusammen: ein einzelnes Knacken im Scheinwerfer.
void _abkuehlen(Float64List p, KlangZufall z, double t, double a, double f) {
  _moden(p, z, t, a, [(f, 1, 0.07), (f * 1.83, 0.7, 0.05), (f * 2.9, 0.5, 0.035)]);
  _stoss(p, z, t, 0.6 * a, 0.0008, Filter.hoch(3000));
}

/// „Es klackt, und die Welt ist weg.“
Bus _studioaus(KlangZufall z) {
  final p = Float64List(_n(4.4));
  _lampensummen(p, z, 0, 0.75, (s) => 0.05 * weich(s / 0.08) * (s < 0.62 ? 1 : math.exp(-(s - 0.62) / 0.02)));
  _hebel(p, z, 0.6, 1);
  // Der Raum wird tief und leer; dann kühlt oben das Blech ab.
  _moden(p, z, 0.62, 0.3, const [(48, 1, 1.3), (71, 0.5, 0.9)]);
  var t = 1.35, d = 0.14;
  for (var k = 0; k < 8 && t < 4.1; k++) {
    _abkuehlen(p, z, t, 0.05 * (0.5 + 0.5 * z.naechste()), 1250 + 900 * z.naechste());
    t += d * (0.6 + 0.8 * z.naechste());
    d *= 1.42;
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.6, samen: 1081), hall: 0.42, nach: 1.3);
}

/// „Dann klackt es, und alles ist wieder da.“
Bus _studioan(KlangZufall z) {
  final p = Float64List(_n(3.0));
  _hebel(p, z, 0.06, 1);
  for (var k = 0; k < 6; k++) {
    final t = 0.13 + 0.055 * k + 0.02 * z.naechste();
    _stoss(p, z, t, 0.13, 0.003, Filter.band(1500 + 700 * z.naechste(), q: 1.1));
    _moden(p, z, t, 0.08, [(2600 + 900 * z.naechste(), 1, 0.05)]);
  }
  _lampensummen(p, z, 0.1, 2.9, (s) => (0.062 + 0.09 * math.exp(-s / 0.12)) * weich(s / 0.03) * weich((2.85 - s) / 1.5));
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.55, samen: 1082), hall: 0.32, nach: 1.0);
}

/// Ein Schritt in Poldis Kieskiste. Darunter liegen Teller: Es klingt hell nach.
void _kiesschritt(Float64List p, KlangZufall z, double t, double a, {double teller = 1}) {
  for (var k = 0; k < 44; k++) {
    final u = k / 44, x = t + 0.19 * u + 0.012 * z.naechste();
    // Ferse, dann rollt der Fuß ab.
    final h = math.exp(-u / 0.2) + 0.75 * math.exp(-math.pow((u - 0.55) / 0.2, 2));
    _stoss(p, z, x, 0.30 * a * h * (0.3 + 0.7 * z.naechste()), 0.0016 + 0.003 * z.naechste(), Filter.band(1500 + 3400 * z.naechste(), q: 1.5));
  }
  _stoss(p, z, t, 0.42 * a, 0.02, Filter.tief(260));
  if (teller <= 0) return;
  for (final verzug in [0.012, 0.115]) {
    final f = 2870 * (0.92 + 0.2 * z.naechste());
    _moden(p, z, t + verzug, 0.055 * a * teller, [(f, 1, 0.55), (f * 1.57, 0.8, 0.42), (f * 2.31, 0.5, 0.26)]);
  }
}

/// Der Absatz auf Parkett. [holz] 1 ist blank, 0 fast nur noch der Boden.
void _parkett(Float64List p, KlangZufall z, double t, double a) {
  _moden(p, z, t, 0.42 * a, const [(148, 1, 0.09), (262, 0.8, 0.07), (510, 0.55, 0.05), (1180, 0.3, 0.03)]);
  _stoss(p, z, t, 0.34 * a, 0.0018, Filter.band(2500, q: 0.8));
  // Die Sohle kommt einen Lidschlag später.
  _stoss(p, z, t + 0.085, 0.13 * a, 0.006, Filter.band(900, q: 0.8));
  _moden(p, z, t + 0.085, 0.10 * a, const [(205, 1, 0.05), (430, 0.6, 0.04)]);
}

/// Poldis Windmaschine: Stoff schleift über eine Trommel aus Latten.
void _windmaschine(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  final i0 = _n(ab), r = RosaRauschen(z), stoff = Filter.band(700, q: 1.6), luft = Filter.band(1500, q: 0.8);
  var ph = 0.0;
  for (var i = 0; i < _n(dauer) && i0 + i < p.length; i++) {
    final s = i / musikRate, u = s / dauer, kurbel = 0.5 - 0.5 * math.cos(zweiPi * (s / 2.3 + 0.1));
    final h = weich(u / 0.3) * weich((1 - u) / 0.35);
    if (i % 32 == 0) stoff.stimme(Filter.band(520 + 620 * h * (0.5 + 0.5 * kurbel), q: 1.8));
    ph += (9 + 7 * kurbel * h) / musikRate;
    final latte = 0.75 + 0.25 * math.sin(zweiPi * ph), w = r.schritt();
    p[i0 + i] += a * h * latte * (1.5 * stoff.schritt(w) + 0.35 * luft.schritt(w));
  }
}

/// Acht Schritte in einer Kiste, keiner mehr und keiner weniger. Der Lord links,
/// die Lady rechts: einer schwerer, einer leichter, und sie kommen näher.
Bus _kiesacht(KlangZufall z) {
  final p = Float64List(_n(5.0));
  for (var k = 0; k < 8; k++) {
    _kiesschritt(p, z, 0.12 + 0.56 * k + 0.025 * z.rauschen(), (k.isEven ? 0.95 : 0.7) * (0.55 + 0.45 * k / 7), teller: k.isEven ? 1 : 0.8);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.018, dumpf: 0.55, samen: 1083), hall: 0.3, nach: 1.1);
}

/// Eine Tür ohne Haus geht auf, und Wind kommt aus einer Trommel.
Bus _tuerwind(KlangZufall z) {
  final p = Float64List(_n(5.0));
  // Schloss, Angel, dann steht sie offen.
  _stoss(p, z, 0.06, 0.35, 0.004, Filter.band(1300, q: 1));
  _moden(p, z, 0.06, 0.22, const [(320, 1, 0.06), (760, 0.7, 0.05)]);
  final s0 = Schwinger(0.2), nase = Filter.band(1250, q: 3.5), nase2 = Filter.band(2300, q: 3);
  final ruck = Wanderer(z, 26);
  for (var i = 0; i < _n(0.95); i++) {
    final s = i / musikRate, u = s / 0.95;
    final q = s0.saege(210 + 190 * u + 40 * ruck.schritt()) * (0.4 + 0.6 * ruck.schritt().abs());
    p[_n(0.18) + i] += 0.2 * math.sin(math.pi * u) * (nase.schritt(q) + 0.6 * nase2.schritt(q));
  }
  _windmaschine(p, z, 0.8, 4.0, 0.3);
  return _raum(p, raum: Raum.neu(1.5, vor: 0.018, dumpf: 0.55, samen: 1107), hall: 0.3, nach: 1.1);
}

/// Voss verschluckt sich, bei vierzig. Es kommt aus einem Kopfhörer, den
/// jemand anderes aufhat.
Bus _husten(KlangZufall z) {
  final p = Float64List(_n(1.3));
  for (final (ab, dauer, a) in const [(0.06, 0.2, 1.0), (0.34, 0.17, 0.75), (0.72, 0.12, 0.4)]) {
    final s0 = Schwinger(0), hals = [Filter.band(640, q: 2.2), Filter.band(1250, q: 2.4), Filter.band(2500, q: 1.6)], rau = Wanderer(z, 120);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, u = s / dauer;
      // Erst springt die Kehle auf, dann ist fast nur noch Luft da.
      final stimme = s0.saege(150 - 45 * u) * (0.35 + 0.65 * rau.schritt().abs()) * 0.5 * math.sin(math.pi * math.min(1, u * 1.1));
      final q = stimme + z.rauschen() * (1.1 * math.exp(-s / 0.018) + 0.55 * (1 - u));
      p[_n(ab) + i] += a * weich(s / 0.003) * weich((1 - u) / 0.3) * (hals[0].schritt(q) + 0.8 * hals[1].schritt(q) + 0.5 * hals[2].schritt(q));
    }
  }
  final eng = [Filter.hoch(480), Filter.tief(3100, q: 0.7)];
  for (var i = 0; i < p.length; i++) {
    p[i] = eng[1].schritt(eng[0].schritt(p[i]));
  }
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.5, samen: 1108), hall: 0.08, nach: 0.2);
}

/// „Du hörst die Scheinwerfer abkühlen.“ So lange hat Bruno geschwiegen.
Bus _abkuehlung(KlangZufall z) {
  final p = Float64List(_n(4.6));
  for (final (t, f, a) in const [(0.1, 1480.0, 0.4), (0.34, 1420.0, 0.26), (1.05, 1930.0, 0.36), (2.2, 1210.0, 0.4), (2.41, 1250.0, 0.2), (3.7, 1660.0, 0.3)]) {
    _abkuehlen(p, z, t, a, f);
  }
  return _raum(p, raum: Raum.neu(1.9, vor: 0.02, dumpf: 0.5, samen: 1109), hall: 0.4, nach: 1.2);
}

/// Ein Knie, das lange gesessen hat. Und dann das vom Koffer.
Bus _knie(KlangZufall z) {
  final p = Float64List(_n(1.1));
  for (final (t, a) in const [(0.05, 1.0), (0.075, 0.5), (0.21, 0.8)]) {
    _stoss(p, z, t, 0.5 * a, 0.0013, Filter.band(1600, q: 1));
    _moden(p, z, t, 0.3 * a, const [(540, 1, 0.02), (1120, 0.7, 0.014)]);
  }
  for (var k = 0; k < 9; k++) {
    _moden(p, z, 0.6 + 0.022 * k, 0.12 + 0.05 * z.naechste(), [(690.0 + 18 * k, 1, 0.03), (1730.0 + 40 * k, 0.4, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 1110), hall: 0.18, nach: 0.4);
}

/// Die Länge des Schreis: Vier Sekunden, und dann noch ein wenig Band.
const _schreiEnde = 4.25;

/// Veras Schrei. Er kommt vom Band, aufgenommen 1941 in einem Filmatelier, und
/// ist darum jedes Mal bis aufs Haar derselbe: gleicher Samen, gleiches
/// Knistern in der dritten Sekunde. Darauf beruht der ganze Fall, also nie
/// eine zweite Fassung anlegen.
Float64List _filmschrei() {
  final z = KlangZufall(19410126), p = Float64List(_n(_schreiEnde));
  final stimmband = Schwinger(0), halb = Schwinger(0.3), hauch = Filter.band(3300, q: 0.7);
  final form = [Filter.band(1240, q: 2.2), Filter.band(1980, q: 3.2), Filter.band(3050, q: 3.6), Filter.band(4300, q: 4)];
  const staerke = [0.62, 1.0, 1.05, 0.5];
  final zittern = Wanderer(z, 9), rau = Wanderer(z, 70);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = s / 3.95;
    if (u >= 1) break;
    // Ein Atemzug Anlauf, dann springt die Stimme hinauf, steht und bricht ab.
    final hoehe = 470 + 480 * weich(s / 0.2) + 90 * math.sin(math.pi * math.min(1, s / 2.4)) - 300 * math.pow(weich((s - 2.7) / 1.25), 1.4);
    final vib = 1 + 0.026 * math.sin(zweiPi * (5.9 + 0.5 * u) * s) * weich((s - 0.3) / 0.5) + 0.014 * zittern.schritt() + 0.006 * rau.schritt();
    // Was einen Schrei von einem hohen Ton unterscheidet, ist die Rauheit: Die
    // Stimmbänder schlagen auch noch im halben Takt, und alles flattert.
    final bricht = 0.35 + 0.65 * weich((s - 0.5) / 0.8);
    final kratzen = 1 - 0.55 * weich((s - 0.08) / 0.2) * (0.5 + 0.5 * math.sin(zweiPi * 72 * s + 2.4 * rau.schritt()));
    final q = (stimmband.saege(hoehe * vib) + 0.42 * bricht * halb.saege(0.5 * hoehe * vib)) * kratzen + 0.55 * z.rauschen();
    var x = 0.0;
    for (var k = 0; k < 4; k++) {
      x += form[k].schritt(q) * staerke[k];
    }
    final h = weich(s / 0.09) * weich((3.95 - s) / 0.75) * (0.86 + 0.14 * math.sin(math.pi * math.min(1, u * 1.2)));
    p[i] = h * (0.8 * x + 0.3 * hauch.schritt(z.rauschen()) * h);
  }
  // Das Atelier von 1941: ein großer, kahler Raum, auf Film gedrückt.
  final nass = Raum.neu(1.1, vor: 0.03, dumpf: 0.5, samen: 1941).hall(Bus(p.length, ring: false)..mische(Probe.mono(Float64List.fromList(p)), 0));
  final unten = Filter.hoch(330), oben = Filter.tief(4300, q: 0.7), mitte = Filter.glocke(1500, 4, q: 0.9);
  final gleich = Wanderer(z, 0.8), rausch = Filter.band(2600, q: 0.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    final roh = 1.6 * (p[i] + 0.3 * (nass.l[i] + nass.r[i]) / 2);
    final eng = roh / (1 + 0.75 * roh.abs());
    final band = weich(s / 0.015) * weich((_schreiEnde - 0.02 - s) / 0.05);
    p[i] = oben.schritt(mitte.schritt(unten.schritt(eng))) * (1 + 0.03 * gleich.schritt()) + rausch.schritt(z.rauschen()) * 0.022 * band;
  }
  // In der dritten Sekunde knistert die Tonspur. Immer an denselben Stellen.
  for (final (t, a) in const [(2.12, 0.7), (2.19, 0.35), (2.31, 0.5), (2.335, 0.95), (2.43, 0.3), (2.52, 0.75), (2.61, 0.42), (2.655, 0.6), (2.79, 0.3), (2.88, 0.5)]) {
    _stoss(p, z, t, 2.6 * a, 0.0012, Filter.band(2700, q: 0.6));
    _stoss(p, z, t + 0.004, 1.5 * a, 0.004, Filter.band(700, q: 0.8));
  }
  return p;
}

/// Der Schrei aus einem kleinen Lautsprecher am Boden der Kulisse.
Bus _schrei(KlangZufall z) => _raum(_filmschrei(), raum: Raum.neu(1.7, vor: 0.012, dumpf: 0.55, samen: 1084), hall: 0.24, nach: 1.4);

/// Dieselben Sekunden auf Heddas Band, zurückgespult bis zu den Schritten: drei
/// auf Holz, dann nichts, dann der Schrei, und mitten darin, ganz unten, drei.
Bus _schreischritte(KlangZufall z) {
  const schreiAb = 3.3;
  final p = Float64List(_n(schreiAb + _schreiEnde + 0.7)), schritte = Float64List(p.length);
  for (final (k, t) in const [0.75, 1.42, 2.06].indexed) {
    _parkett(schritte, z, t, 0.34 - 0.03 * k);
  }
  for (final (k, t) in const [1.05, 1.66, 2.3].indexed) {
    _parkett(schritte, z, schreiAb + t, 0.6 - 0.09 * k);
  }
  final schrei = _filmschrei();
  final leise = Filter.tief(1500, q: 0.6), zisch = Filter.band(4200, q: 0.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, k = i - _n(schreiAb);
    final auf = weich(s / 0.1) * weich((p.length / musikRate - 0.12 - s) / 0.05);
    p[i] = leise.schritt(schritte[i]) * 1.15 + (k >= 0 && k < schrei.length ? 0.42 * schrei[k] : 0) + zisch.schritt(z.rauschen()) * 0.012 * auf;
  }
  _stoss(p, z, 0.04, 0.10, 0.004, Filter.band(900, q: 1.2));
  _stoss(p, z, p.length / musikRate - 0.16, 0.2, 0.003, Filter.band(1500, q: 0.9));
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.5, samen: 1085), hall: 0.07, nach: 0.3);
}

/// Über der Studiotür geht ein rotes Licht an, und zwei Riegel fallen.
Bus _rotlicht(KlangZufall z) {
  final p = Float64List(_n(2.7));
  final s0 = Schwinger(0), blech = Filter.band(780, q: 2.2);
  for (var i = 0; i < _n(0.95); i++) {
    final s = i / musikRate;
    p[_n(0.05) + i] += 0.30 * blech.schritt(s0.saege(100)) * weich(s / 0.012) * weich((0.95 - s) / 0.04);
  }
  for (final t in const [1.25, 1.52]) {
    _moden(p, z, t, 0.5, const [(84, 1, 0.2), (190, 0.9, 0.16), (520, 0.6, 0.12), (1240, 0.4, 0.09), (2150, 0.22, 0.07)]);
    _stoss(p, z, t, 0.45, 0.005, Filter.band(1500, q: 0.7));
    _stoss(p, z, t - 0.07, 0.12, 0.02, Filter.band(2600, q: 1));
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.014, dumpf: 0.45, samen: 1086), hall: 0.32, nach: 1.0);
}

/// „Als würde jemand mit Nadeln werfen“: Eisregen gegen die Scheiben, in Böen.
Bus _eisregen(KlangZufall z) {
  const ende = 5.0;
  final p = Float64List(_n(ende));
  final boe = Wanderer(z, 1.4), luft = Filter.band(480, q: 0.5), r = RosaRauschen(z);
  final kraft = Float64List(p.length);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    kraft[i] = (0.55 + 0.45 * boe.schritt()) * weich(s / 0.9) * weich((ende - s) / 1.3);
    p[i] = 0.16 * luft.schritt(r.schritt()) * kraft[i];
  }
  for (var t = 0.05; t < ende - 0.05; t += 0.0012 + 0.011 * z.naechste()) {
    final d = kraft[_n(t)];
    if (z.naechste() > 0.1 + d) continue;
    final a = d * math.pow(z.naechste(), 2.4) * 0.34, f = 2900 + 4200 * z.naechste();
    _moden(p, z, t, a, [(f, 1, 0.012), (f * 0.31, 0.3, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.004, dumpf: 0.5, samen: 1087), hall: 0.12, nach: 0.5);
}

/// Herr Knopp geht heim: Spikes auf Linoleum, dann die Tür, dann Spikes auf Eis.
Bus _spikes(KlangZufall z) {
  final p = Float64List(_n(6.2));
  void schritt(double t, double a, bool eis) {
    for (var k = 0; k < 5; k++) {
      final x = t + 0.018 * k + 0.012 * z.naechste();
      _moden(p, z, x, 0.17 * a, [(eis ? 3400 + 900 * z.naechste() : 2100 + 500 * z.naechste(), 1, eis ? 0.03 : 0.045)]);
      _stoss(p, z, x, 0.22 * a, eis ? 0.004 : 0.0015, Filter.band(eis ? 4200 : 1900, q: 0.9));
    }
    _stoss(p, z, t, 0.2 * a, 0.014, Filter.tief(300));
  }

  for (var k = 0; k < 5; k++) {
    schritt(0.1 + 0.52 * k, 0.8 - 0.07 * k, false);
  }
  _stoss(p, z, 2.95, 0.3, 0.004, Filter.band(1500, q: 0.9));
  _moden(p, z, 3.62, 0.5, const [(76, 1, 0.22), (158, 0.7, 0.16), (390, 0.3, 0.08)]);
  _stoss(p, z, 3.62, 0.3, 0.008, Filter.tief(900));
  // Für einen Augenblick zieht die Nacht herein.
  final r = RosaRauschen(z), kalt = Filter.band(900, q: 0.6);
  for (var i = 0; i < _n(0.8); i++) {
    final u = i / _n(0.8);
    p[_n(2.95) + i] += 0.18 * math.sin(math.pi * u) * kalt.schritt(r.schritt());
  }
  for (var k = 0; k < 4; k++) {
    schritt(4.0 + 0.5 * k, 0.26 - 0.05 * k, true);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.012, dumpf: 0.4, samen: 1088), hall: 0.3, nach: 0.9);
}

/// Der Theaterdolch: Klick, und die Klinge ist im Griff. Noch einmal. Klick.
Bus _dolchklick(KlangZufall z) {
  final p = Float64List(_n(1.9));
  void klick(double t, double a) {
    _stoss(p, z, t, 0.4 * a, 0.0012, Filter.band(3300, q: 0.9));
    _moden(p, z, t, 0.3 * a, const [(1830, 1, 0.05), (3120, 0.7, 0.04), (5200, 0.4, 0.03)]);
    // Die Feder singt ganz kurz nach.
    _moden(p, z, t + 0.006, 0.09 * a, const [(612, 1, 0.22), (1247, 0.8, 0.18), (1911, 0.5, 0.14)]);
  }

  klick(0.05, 1);
  klick(0.36, 0.5);
  klick(1.0, 0.95);
  klick(1.33, 0.45);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.4, samen: 1089), hall: 0.16, nach: 0.4);
}

/// Der echte: Die Spitze steht im Holz, und es klickt nicht.
Bus _dolchstumm(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _moden(p, z, 0.05, 0.5, const [(132, 1, 0.12), (240, 0.7, 0.08), (505, 0.4, 0.05)]);
  _stoss(p, z, 0.05, 0.3, 0.003, Filter.band(1200, q: 0.8));
  // Guter Stahl schwingt noch lange.
  _moden(p, z, 0.055, 0.075, const [(418, 0.6, 1.1), (1172, 1, 1.3), (2296, 0.7, 0.9), (3790, 0.4, 0.6)]);
  return _raum(p, raum: Raum.neu(0.8, vor: 0.008, dumpf: 0.45, samen: 1090), hall: 0.25, nach: 0.9);
}

/// Hedda spult zurück: Das Band zwitschert, und sie lässt zu spät los.
Bus _rueckspulen(KlangZufall z) {
  const ende = 2.5;
  final p = Float64List(_n(ende + 0.25));
  final s0 = Schwinger(0), eng = Filter.band(2300, q: 0.8), wind = Filter.band(1100, q: 0.8), silbe = Wanderer(z, 21), mund = Wanderer(z, 34);
  final f1 = Filter.band(2600, q: 4);
  for (var i = 0; i < _n(ende); i++) {
    final s = i / musikRate, v = weich(s / 0.45) * weich((ende - s) / 0.14);
    if (i % 24 == 0) f1.stimme(Filter.band((1500 + 1900 * (0.5 + 0.5 * mund.schritt())) * (0.5 + 0.5 * v), q: 4));
    final laut = math.max(0.0, silbe.schritt() + 0.25);
    final q = s0.saege((760 + 620 * (0.5 + 0.5 * mund.schritt())) * (0.35 + 0.65 * v));
    p[i] = v * (0.42 * laut * eng.schritt(f1.schritt(q)) + 0.10 * wind.schritt(z.rauschen()));
  }
  _stoss(p, z, 0.01, 0.35, 0.004, Filter.band(800, q: 1));
  _moden(p, z, ende - 0.04, 0.3, const [(210, 1, 0.07), (640, 0.7, 0.04)]);
  _stoss(p, z, ende - 0.04, 0.4, 0.004, Filter.band(1300, q: 0.9));
  return _raum(p, raum: Raum.neu(0.35, vor: 0.004, dumpf: 0.55, samen: 1091), hall: 0.1, nach: 0.3);
}

/// Eine Scherbe berührt die Kieselsteine. Fast wie eine Glocke.
Bus _scherbe(KlangZufall z) {
  final p = Float64List(_n(2.2));
  _stoss(p, z, 0.05, 0.12, 0.0008, Filter.hoch(4000));
  _moden(p, z, 0.05, 0.3, const [(2790, 1, 1.5), (4380, 0.75, 1.1), (6450, 0.45, 0.7), (1390, 0.2, 0.5)]);
  _moden(p, z, 0.13, 0.12, const [(2790, 1, 1.3), (4380, 0.7, 0.9)]);
  for (var k = 0; k < 7; k++) {
    _stoss(p, z, 0.05 + 0.02 * k + 0.02 * z.naechste(), 0.07 * z.naechste(), 0.0016, Filter.band(2300 + 1500 * z.naechste(), q: 1.4));
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.012, dumpf: 0.3, samen: 1092), hall: 0.3, nach: 1.1);
}

/// Mit dem Absatz nachgezählt: [zahl] Schritte hin, Pause, [zahl] zurück.
Bus _absatz(KlangZufall z, int zahl) {
  const takt = 0.47;
  final p = Float64List(_n(2 * zahl * takt + 1.5));
  for (var k = 0; k < zahl; k++) {
    _parkett(p, z, 0.08 + takt * k, 0.75 + 0.2 * k / zahl);
    _parkett(p, z, 0.08 + takt * (zahl + k) + 0.75, 0.95 - 0.2 * k / zahl);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.016, dumpf: 0.5, samen: 1093), hall: 0.28, nach: 1.0);
}

/// Im Hof klopft jemand mit dem Finger gegen Blech, kurz und lang: P, S, T.
/// Dazwischen knistert Butterbrotpapier. Es kommt durch ein Mikrofon.
Bus _blechpst(KlangZufall z) {
  const einheit = 0.17;
  final p = Float64List(_n(8.2));
  void blech(double t, double a) {
    _moden(p, z, t, 0.34 * a, const [(212, 1, 0.26), (388, 0.8, 0.2), (655, 0.7, 0.16), (1120, 0.4, 0.1), (1890, 0.2, 0.06)]);
    _stoss(p, z, t, 0.2 * a, 0.002, Filter.band(1700, q: 0.8));
  }

  var t = 0.25;
  for (final buchstabe in const ['.--.', '...', '-']) {
    for (final zeichen in buchstabe.split('')) {
      blech(t, 0.9);
      if (zeichen == '-') {
        // Lang: Der Fingernagel zieht weiter.
        for (var x = 0.03; x < 2.4 * einheit; x += 0.009) {
          _stoss(p, z, t + x + 0.004 * z.naechste(), 0.3 * (0.5 + 0.5 * z.naechste()), 0.0018, Filter.band(2100, q: 1.6));
        }
        t += 3 * einheit;
      } else {
        t += einheit;
      }
      t += einheit;
    }
    t += 3 * einheit;
  }
  for (final (ab, dauer) in const [(2.62, 0.5), (6.0, 1.5)]) {
    for (var x = 0.0; x < dauer; x += 0.006 + 0.03 * z.naechste()) {
      _stoss(p, z, ab + x, 0.5 * math.pow(z.naechste(), 2), 0.0015 + 0.002 * z.naechste(), Filter.band(2600 + 2600 * z.naechste(), q: 1.1));
    }
  }
  final eng = [Filter.hoch(180), Filter.tief(4200, q: 0.7)], zisch = Filter.band(3400, q: 0.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, auf = weich(s / 0.08) * weich((8.1 - s) / 0.1);
    p[i] = eng[1].schritt(eng[0].schritt(p[i])) + 0.014 * auf * zisch.schritt(z.rauschen());
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.01, dumpf: 0.5, samen: 1094), hall: 0.12, nach: 0.4);
}

/// Leere Bügel schaukeln an der Stange und stoßen aneinander.
Bus _buegel(KlangZufall z) {
  final p = Float64List(_n(4.2));
  for (var b = 0; b < 7; b++) {
    final f = 940 + 210 * b + 60 * z.naechste(), takt = 0.62 + 0.05 * b;
    var t = 0.05 + 0.09 * b, a = 0.3;
    while (t < 3.9 && a > 0.012) {
      _moden(p, z, t, a, [(f, 1, 0.07), (f * 2.7, 0.7, 0.05)]);
      _stoss(p, z, t, 0.5 * a, 0.0015, Filter.band(2600, q: 1));
      // Der Haken auf der Stange quietscht ein wenig.
      _moden(p, z, t + 0.11, 0.12 * a, [(2870.0 + 90 * b, 1, 0.09)]);
      t += takt * (0.92 + 0.16 * z.naechste());
      a *= 0.62;
    }
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.7, samen: 1095), hall: 0.18, nach: 0.5);
}

/// Ein Teller rutscht aus der Hand. Beim zwölften war es ein Herz.
Bus _teller(KlangZufall z) {
  final p = Float64List(_n(2.4));
  _stoss(p, z, 0.08, 0.7, 0.004, Filter.band(2400, q: 0.5));
  _moden(p, z, 0.08, 0.34, const [(890, 0.5, 0.16), (1870, 0.8, 0.2), (3120, 1, 0.24), (4910, 0.7, 0.18)]);
  // Neun Scherben hüpfen davon, eine kreiselt.
  for (var k = 0; k < 9; k++) {
    final f = 2100 + 3400 * z.naechste();
    var t = 0.13 + 0.06 * z.naechste(), w = 0.10 + 0.12 * z.naechste(), a = 0.2 + 0.12 * z.naechste();
    while (t < 1.3 && a > 0.02) {
      _moden(p, z, t, a, [(f, 1, 0.22), (f * 1.54, 0.6, 0.15), (f * 2.4, 0.3, 0.1)]);
      _stoss(p, z, t, 0.4 * a, 0.001, Filter.hoch(3500));
      t += w;
      w *= 0.72;
      a *= 0.56;
    }
  }
  for (var t = 0.75, w = 0.09; t < 1.9 && w > 0.018; w *= 0.93) {
    _moden(p, z, t, 0.09, const [(2560, 1, 0.12), (3940, 0.6, 0.09)]);
    t += w;
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.01, dumpf: 0.35, samen: 1096), hall: 0.26, nach: 0.8);
}

/// Eine Tür quietscht beim Öffnen und noch einmal beim Schließen, in zwei
/// verschiedenen Tonlagen. Poldi hat schon Geld dafür geboten.
Bus _zweimalquietsch(KlangZufall z) {
  final p = Float64List(_n(3.4));
  void quietscht(double ab, double dauer, double von, double bis) {
    final s0 = Schwinger(z.naechste()), ruck = Wanderer(z, 30), nase = [Filter.band(1050, q: 4), Filter.band(2150, q: 5), Filter.band(3500, q: 4)];
    for (var i = 0; i < _n(dauer); i++) {
      final u = i / _n(dauer), r = ruck.schritt();
      final q = s0.saege((von + (bis - von) * u) * (1 + 0.05 * r)) * (0.55 + 0.45 * r);
      p[_n(ab) + i] += 0.24 * math.pow(math.sin(math.pi * u), 0.7) * (nase[0].schritt(q) + 0.8 * nase[1].schritt(q) + 0.35 * nase[2].schritt(q));
    }
  }

  quietscht(0.1, 0.85, 392, 587);
  quietscht(1.75, 0.95, 740, 466);
  _moden(p, z, 2.74, 0.42, const [(105, 1, 0.16), (230, 0.8, 0.12), (610, 0.4, 0.06)]);
  _stoss(p, z, 2.74, 0.3, 0.004, Filter.band(1600, q: 0.8));
  return _raum(p, raum: Raum.neu(0.9, vor: 0.008, dumpf: 0.45, samen: 1097), hall: 0.24, nach: 0.6);
}

/// „Es klingt wie Regen auf einem Blechdach, sehr gleichmäßig. Dann hört es
/// auf.“ So tippt nur eine: jeder Anschlag gleich laut, kein Zögern, kein Fehler.
Bus _gleichtippen(KlangZufall z) {
  const takt = 0.098;
  final p = Float64List(_n(5.0));
  for (var k = 0; k < 41; k++) {
    final t = 0.05 + takt * k;
    _stoss(p, z, t, 0.34, 0.0016, Filter.band(2900, q: 0.8));
    _moden(p, z, t, 0.2, const [(1720, 1, 0.03), (640, 0.7, 0.035), (310, 0.5, 0.03)]);
    _stoss(p, z, t + 0.045, 0.07, 0.0012, Filter.band(3700, q: 1));
  }
  _moden(p, z, 0.05 + takt * 30, 0.1, const [(2480, 1, 0.7), (4970, 0.4, 0.4)]);
  return _raum(p, raum: Raum.neu(1.6, vor: 0.02, dumpf: 0.45, samen: 1098), hall: 0.22, nach: 1.0);
}

/// Eine Haselmaus schläft, neunzig Minuten lang, vor vierzehn Millionen Leuten.
Bus _haselmaus(KlangZufall z) {
  final p = Float64List(_n(4.8));
  for (var k = 0; k < 4; k++) {
    final ab = 0.15 + 1.15 * k;
    final nase = Filter.band(2700, q: 2.2), pfiff = Schwinger(0);
    for (var i = 0; i < _n(0.95); i++) {
      final s = i / musikRate, ein = math.sin(math.pi * math.min(1, s / 0.42)), aus = s < 0.46 ? 0.0 : math.sin(math.pi * math.min(1, (s - 0.46) / 0.46));
      final rau = 0.6 + 0.4 * math.sin(zweiPi * 33 * s);
      p[_n(ab) + i] += 0.4 * nase.schritt(z.rauschen()) * (ein * rau + 0.35 * aus) + 0.055 * aus * aus * pfiff.sinus(2350 - 380 * (s - 0.46) + 40 * k);
    }
  }
  // Einmal raschelt das Laub.
  for (var t = 0.0; t < 0.4; t += 0.01 + 0.02 * z.naechste()) {
    _stoss(p, z, 3.55 + t, 0.1 * z.naechste(), 0.002, Filter.band(3200, q: 1));
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.003, dumpf: 0.5, samen: 1099), hall: 0.1, nach: 0.3);
}

double _hz(int midi) => 440 * math.pow(2, (midi - 69) / 12).toDouble();

/// Eine nasse Kapelle aus dem Harz, vierter Teil. Der Tuba läuft Wasser hinein.
Bus _nassekapelle(KlangZufall z) {
  const s = 0.42;
  final b = Bus(_n(8.6), ring: false);
  const melodie = [(0.0, 1.0, 70), (1.0, 1.0, 74), (2.0, 1.5, 77), (3.5, 0.5, 74), (4.0, 1.0, 75), (5.0, 1.0, 72), (6.0, 2.0, 74), (8.0, 1.0, 72), (9.0, 0.5, 70), (9.5, 0.5, 69), (10.0, 1.0, 72), (11.0, 1.0, 77), (12.0, 3.0, 70)];
  b.mische(linie([for (final (t, d, m) in melodie) LinienTon(0.15 + t * s, d * s * 0.94, _hz(m) * (1 + 0.006 * z.rauschen()), 0.75)], LinienArt.trompete, z), 0, g: 0.5, lage: 0.15);
  b.mische(linie([for (final (t, d, m) in melodie) LinienTon(0.17 + t * s, d * s * 0.9, _hz(m - 4) * 0.988, 0.6)], LinienArt.klarinette, z), 0, g: 0.4, lage: -0.3);
  for (final (k, m) in const [34, 41, 34, 41, 39, 41, 34, 41, 41, 36, 41, 36, 34, 41, 34].indexed) {
    b.mische(linie([LinienTon(0, s * 0.62, _hz(m), 0.9)], LinienArt.fagott, z), _n(0.15 + k * s), g: 0.75, lage: -0.1);
    // Es gluckst mit.
    final p = Float64List(_n(0.3));
    for (var j = 0; j < 4; j++) {
      final ab = 0.03 + 0.05 * j + 0.02 * z.naechste(), f = 240 + 260 * z.naechste();
      final sch = Schwinger(0);
      for (var i = 0; i < _n(0.045); i++) {
        final u = i / _n(0.045);
        p[_n(ab) + i] += 0.16 * math.sin(math.pi * u) * sch.sinus(f * (1 + 0.9 * u));
      }
    }
    b.mische(Probe.mono(p), _n(0.15 + k * s), g: 1.1, lage: -0.1);
  }
  final p = Float64List.fromList([for (var i = 0; i < b.l.length; i++) 0.5 * (b.l[i] + b.r[i])]);
  // Regen auf Noten, und alles zusammen durch einen Fernseher.
  for (var t = 0.0; t < 7.6; t += 0.004 + 0.012 * z.naechste()) {
    _stoss(p, z, t, 0.05 * z.naechste(), 0.0014, Filter.band(2400 + 2600 * z.naechste(), q: 1.2));
  }
  final eng = [Filter.hoch(210), Filter.tief(3600, q: 0.7), Filter.glocke(1300, 4, q: 1)];
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    p[i] = eng[2].schritt(eng[1].schritt(eng[0].schritt(p[i]))) * weich((7.6 - t) / 0.7);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 1100), hall: 0.12, nach: 0.4);
}

/// Die Glocke von Dover: Lord Ashcombe bekommt Besuch.
Bus _glockevondover(KlangZufall z) {
  final p = Float64List(_n(2.6));
  for (final (t, a) in const [(0.05, 0.9), (0.24, 0.7), (0.41, 0.85), (0.6, 0.6), (0.77, 0.7)]) {
    _moden(p, z, t, 0.26 * a, const [(1318, 0.8, 1.1), (1975, 1, 0.9), (3250, 0.6, 0.6), (4870, 0.3, 0.35)]);
    _stoss(p, z, t, 0.12 * a, 0.001, Filter.hoch(4200));
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.014, dumpf: 0.4, samen: 1101), hall: 0.26, nach: 1.0);
}

/// „As“, sagt Poldi. „Früher war das ein A.“ Der Kühlschrank brummt wirklich As,
/// schüttelt sich und geht aus.
Bus _kuehlschrank(KlangZufall z) {
  const as = 51.91;
  final p = Float64List(_n(4.6)), wand = Wanderer(z, 5);
  for (var i = 0; i < _n(3.9); i++) {
    final s = i / musikRate, aus = weich((3.55 - s) / 0.25), f = as * (1 - 0.35 * weich((s - 3.3) / 0.6));
    final h = weich(s / 0.4) * (s < 3.3 ? 1 : aus) * (0.92 + 0.08 * wand.schritt());
    var x = 0.0;
    for (final (k, a) in const [(1, 0.5), (2, 1.0), (3, 0.35), (4, 0.6), (6, 0.22), (8, 0.16), (12, 0.06)]) {
      x += a * math.sin(zweiPi * f * k * s + k);
    }
    p[i] = 0.12 * h * x;
  }
  // Drinnen klirren die Flaschen, wenn der Motor stehen bleibt.
  for (var k = 0; k < 12; k++) {
    final t = 3.38 + 0.048 * k, a = 0.2 * math.exp(-k / 4.5);
    _moden(p, z, t, a, [(2240 + 380 * (k % 3), 1, 0.09), (4100, 0.4, 0.05)]);
    _moden(p, z, t, 1.4 * a, const [(74, 1, 0.09)]);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.008, dumpf: 0.4, samen: 1102), hall: 0.16, nach: 0.5);
}

/// Anderthalb Meter Kabel, dann ist Schluss, und das ganze Pult hebt sich.
Bus _pulthebt(KlangZufall z) {
  final p = Float64List(_n(2.3));
  for (var x = 0.0; x < 0.75; x += 0.012 + 0.01 * z.naechste()) {
    _stoss(p, z, 0.05 + x, 0.10 * (0.4 + 0.6 * x / 0.75), 0.004, Filter.band(700 + 500 * z.naechste(), q: 1.2));
  }
  _stoss(p, z, 0.86, 0.4, 0.006, Filter.band(480, q: 1));
  // Es knarrt, schwebt und fällt zurück.
  for (var k = 0; k < 16; k++) {
    _moden(p, z, 0.92 + 0.028 * k, 0.09 + 0.05 * z.naechste(), [(330.0 + 14 * k, 1, 0.03), (890.0 + 20 * k, 0.4, 0.02)]);
  }
  _moden(p, z, 1.52, 0.7, const [(62, 1, 0.22), (124, 0.8, 0.16), (270, 0.5, 0.1), (690, 0.25, 0.06)]);
  for (var k = 0; k < 7; k++) {
    _moden(p, z, 1.53 + 0.03 * k + 0.02 * z.naechste(), 0.10 * z.naechste(), [(1500 + 1400 * z.naechste(), 1, 0.05)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 1103), hall: 0.2, nach: 0.5);
}

/// Die Klinke wippt nach: Poldi hat sie geölt und horcht.
Bus _klinke(KlangZufall z) {
  final p = Float64List(_n(2.0));
  var t = 0.06, w = 0.2, a = 0.4;
  for (var k = 0; k < 9; k++) {
    _moden(p, z, t, a, const [(1240, 1, 0.09), (2130, 0.7, 0.07), (460, 0.5, 0.05)]);
    _stoss(p, z, t, 0.4 * a, 0.0015, Filter.band(2300, q: 1));
    t += w;
    w *= 0.86;
    a *= 0.72;
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.5, samen: 1104), hall: 0.18, nach: 0.5);
}

/// Voss drückt auf die Stoppuhr: Klick, dann läuft die Zeit.
Bus _stoppuhr(KlangZufall z) {
  final p = Float64List(_n(3.2));
  void klick(double t, double a) {
    _stoss(p, z, t, 0.4 * a, 0.0012, Filter.band(3600, q: 1));
    _moden(p, z, t, 0.26 * a, const [(2650, 1, 0.05), (4300, 0.6, 0.035)]);
  }

  klick(0.05, 1);
  for (var k = 0; k < 13; k++) {
    final t = 0.2 + 0.2 * k;
    _stoss(p, z, t, k.isEven ? 0.085 : 0.06, 0.0009, Filter.band(k.isEven ? 5200 : 4400, q: 1.6));
    _moden(p, z, t, k.isEven ? 0.04 : 0.028, [(k.isEven ? 5900 : 5100, 1, 0.02)]);
  }
  klick(2.8, 0.9);
  return _raum(p, raum: Raum.neu(0.3, vor: 0.003, dumpf: 0.5, samen: 1105), hall: 0.1, nach: 0.3);
}

/// Der Reis auf dem Scheinwerfer: Man wirft ihn vor einer Kirche.
Bus _reis(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (var k = 0; k < 7; k++) {
    var t = 0.05 + 0.11 * k + 0.05 * z.naechste(), w = 0.07, a = 0.24;
    for (var j = 0; j < 3; j++) {
      final f = 3300 + 1500 * z.naechste();
      _moden(p, z, t, a, [(f, 1, 0.03), (f * 0.27, 0.6, 0.05)]);
      t += w;
      w *= 0.6;
      a *= 0.5;
    }
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.005, dumpf: 0.45, samen: 1106), hall: 0.15, nach: 0.4);
}

/// Jemand legt auf: Der Hörer fällt in die Gabel, die Glocke im Apparat merkt
/// es, und die Leitung ist tot.
Bus _aufgelegt(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _moden(p, z, 0.05, 0.5, const [(260, 1, 0.07), (610, 0.8, 0.06), (1340, 0.4, 0.04)]);
  _stoss(p, z, 0.05, 0.4, 0.003, Filter.band(1500, q: 0.8));
  _moden(p, z, 0.12, 0.26, const [(300, 1, 0.06), (720, 0.7, 0.05)]);
  _moden(p, z, 0.058, 0.07, const [(1480, 1, 0.9), (1870, 0.8, 0.8), (3710, 0.3, 0.4)]);
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.5, samen: 1111), hall: 0.18, nach: 0.5);
}

/// Die Wanduhr im Flur schlägt halb: ein einziger Schlag, zwei Türen weiter.
Bus _halbschlag(KlangZufall z) {
  final p = Float64List(_n(3.6));
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.05 + 0.028 * k, 0.05, 0.002, Filter.band(1900, q: 1.4));
  }
  _moden(p, z, 0.42, 0.4, const [(523, 1, 2.4), (1046, 0.5, 1.4), (1420, 0.45, 1.0), (2790, 0.2, 0.5)]);
  _stoss(p, z, 0.42, 0.14, 0.003, Filter.band(1100, q: 0.8));
  return _raum(p, raum: Raum.neu(1.5, vor: 0.016, dumpf: 0.5, samen: 1112), hall: 0.35, nach: 1.0);
}

/// Womit sich Hedda verrät: Sie summt nicht mehr. Zwei Töne, dann fällt es ihr
/// auf. Das zweite Mal kommt sie bis zum dritten.
Bus heddaRegung(int v) {
  final z = KlangZufall(6420 + v);
  final p = _stimme(z, v == 1 ? const [(60, 1, 'm'), (69, 0.7, 'm')] : const [(60, 0.8, 'm'), (69, 0.8, 'm'), (65, 0.6, 'm')], 0.4, tuer: 1500);
  return _raum(p, raum: Raum.neu(0.3, vor: 0.003, dumpf: 0.7, samen: 1113), hall: 0.1, nach: 0.2);
}

/// Womit sich Voss verrät: Er drückt auf die Stoppuhr, obwohl nichts anfängt.
/// Oder er beißt in den Rotstift.
Bus vossRegung(int v) {
  final z = KlangZufall(6430 + v), p = Float64List(_n(1.1));
  if (v == 1) {
    for (final (t, a) in const [(0.04, 1.0), (0.82, 0.8)]) {
      _stoss(p, z, t, 0.4 * a, 0.0012, Filter.band(3600, q: 1));
      _moden(p, z, t, 0.26 * a, const [(2650, 1, 0.05), (4300, 0.6, 0.035)]);
    }
    for (var k = 0; k < 3; k++) {
      _stoss(p, z, 0.19 + 0.2 * k, 0.08, 0.0009, Filter.band(4900, q: 1.6));
    }
  } else {
    for (final (t, a) in const [(0.05, 0.6), (0.1, 1.0), (0.15, 0.5), (0.52, 0.7), (0.56, 0.4)]) {
      _moden(p, z, t, 0.3 * a, [(820 + 260 * z.naechste(), 1, 0.02), (1900 + 500 * z.naechste(), 0.6, 0.012)]);
      _stoss(p, z, t, 0.35 * a, 0.002, Filter.band(1700, q: 0.9));
    }
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.004, dumpf: 0.55, samen: 1114), hall: 0.12, nach: 0.2);
}

/// Drei Schritte aus Poldis Kiste, so nah am Mikrofon, dass man die Teller hört.
Bus _kiesteller(KlangZufall z) {
  final p = Float64List(_n(2.1));
  for (var k = 0; k < 3; k++) {
    _kiesschritt(p, z, 0.08 + 0.58 * k, 0.8, teller: 2.2);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.01, dumpf: 0.45, samen: 1115), hall: 0.22, nach: 0.8);
}

/// Drei Schritte auf blankem Holz. Leise, denn niemand soll sie hören.
Bus _parkettleise(KlangZufall z) {
  final p = Float64List(_n(2.2)), dumpf = Filter.tief(1900, q: 0.6);
  for (var k = 0; k < 3; k++) {
    _parkett(p, z, 0.08 + 0.64 * k, 0.6 - 0.06 * k);
  }
  for (var i = 0; i < p.length; i++) {
    p[i] = dumpf.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.016, dumpf: 0.5, samen: 1116), hall: 0.3, nach: 0.9);
}
