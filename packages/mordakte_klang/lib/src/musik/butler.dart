part of 'geraeusche.dart';

// „Der Butler war’s!“: Alle fünf Sekunden geht etwas gut oder schief. Darum ist hier alles kurz und freundlich, auch das
// Missgeschick. Die acht Klingeln im Keller haben je einen eigenen Ton:
// Wer genau hinhört, weiß das Zimmer, ohne zu lesen.

final Map<String, (Bus Function(int v), double)> _butler = {
  for (var k = 0; k < 8; k++) 'butler_zimmer_$k': ((v) => _butlerZimmer(k, v), -20),
  'butler_gong': (_butlerGong, -18.5),
  'butler_schneller': (_butlerSchneller, -17.5),
  'butler_befehl': (_butlerBefehl, -23),
  'butler_gelungen': (_butlerGelungen, -20),
  'butler_daneben': (_butlerDaneben, -20.5),
  'butler_klirr': (_butlerKlirr, -19.5),
  'butler_torte': (_butlerTorte, -19),
  'butler_tee': (_butlerTee, -23),
  'butler_loeffel': (_butlerLoeffel, -23),
  'butler_boe': (_butlerBoe, -22),
  'butler_teppich': (_butlerTeppich, -20.5),
  'butler_kette': (_butlerKette, -21.5),
  for (var k = 0; k < 4; k++) 'butler_gericht_$k': ((v) => _butlerGericht(k, v), -19),
  for (final a in _tanzakkorde.keys) ...{
    'butler_tanz_${a}_1': ((v) => _butlerTanz(a, true), -21),
    'butler_tanz_${a}_2': ((v) => _butlerTanz(a, false), -25),
  },
  for (final m in butlerTanztoene) 'butler_lied_$m': ((v) => _butlerLied(m), -18.5),
};

/// Eine Messingglocke am Ende einer Blattfeder: Der Draht zieht, und sie nickt noch ein paar Mal nach.
Bus _butlerZimmer(int k, int v) {
  final z = KlangZufall(9400 + 10 * k + v), p = Float64List(_n(1.05));
  // Vom Salon bis zur Treppe, von hell nach dunkel in einer Leiter ohne Halbtöne.
  final f = const [2093.0, 1760.0, 1568.0, 1318.5, 1174.7, 1046.5, 880.0, 784.0][k];
  void schlag(double ab, double a) {
    _stoss(p, z, ab, 0.2 * a, 0.0009, [Filter.hoch(2600)]);
    for (final (r, g, t) in const [(1.0, 1.0, 0.85), (1.004, 0.4, 0.7), (2.02, 0.42, 0.4), (2.97, 0.3, 0.24), (4.21, 0.14, 0.13), (5.6, 0.06, 0.08)]) {
      if (f * r < 15000) mode(p, f * r, 0.34 * a * g, t, ab: _n(ab), phase: 0.3 * z.naechste());
    }
  }

  _stoss(p, z, 0.0, 0.08, 0.012, [Filter.band(900, q: 0.7)], an: 0.004);
  var t = 0.012, d = 0.082 + 0.004 * k, a = 1.0;
  while (t < 0.72) {
    schlag(t, a);
    t += d * (0.95 + 0.1 * z.naechste());
    a *= t < 0.3 ? 0.86 : 0.66;
    d *= 1.03;
  }
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.16, ziel: 0.72);
}

/// Der Gong vor dem Speisezimmer, mit einem Schlägel aus Filz.
Bus _butlerGong(int v) {
  final z = KlangZufall(9470 + v), p = Float64List(_n(2.3)), f = v.isOdd ? 146.8 : 138.6;
  _stoss(p, z, 0.002, 0.5, 0.012, [Filter.tief(500)], an: 0.004);
  for (final (r, a, t, spaet) in const [(1.0, 0.9, 1.9, 0.0), (1.48, 0.5, 1.5, 0.0), (2.03, 0.6, 1.4, 0.02), (2.71, 0.45, 1.1, 0.03), (3.4, 0.3, 0.9, 0.05), (4.27, 0.24, 0.7, 0.06), (5.6, 0.16, 0.5, 0.07), (7.3, 0.08, 0.34, 0.08)]) {
    // Die hohen Töne brauchen einen Moment, bis das Blech ins Reden kommt.
    final s1 = 6.28 * z.naechste(), schwebt = 0.6 + 1.6 * z.naechste();
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      p[i] += 0.3 * a * math.sin(zweiPi * f * r * s + s1) * weich(s / (0.006 + spaet)) * math.exp(-6.9 * s / (t * 1.6)) * (1 + 0.22 * math.sin(zweiPi * schwebt * s));
    }
  }
  return _raum(p, raum: _speisesaal, hall: 0.2, nach: 0.4, ziel: 0.78);
}

/// „Schneller!“: Die Zupfer rennen die Treppe hinauf, oben klingelt es zweimal.
Bus _butlerSchneller(int v) {
  final z = KlangZufall(9480 + v), b = Bus(_n(1.5), ring: false);
  final lauf = v.isOdd ? const [60, 64, 67, 72, 76, 79, 84] : const [62, 66, 69, 74, 78, 81, 86];
  var t = 0.004, d = 0.082;
  for (final (i, m) in lauf.indexed) {
    b.mische(pizzicato(frequenz(m), 0.2, 0.75 + 0.03 * i, z), _n(t), g: 0.9, lage: -0.3 + 0.1 * i);
    b.mische(xylophon(frequenz(m + 12), 0.1, 0.6, z), _n(t), g: 0.3, lage: 0.2);
    t += d;
    d *= 0.93;
  }
  b.mische(celesta(frequenz(lauf.last + 12), 0.4, 0.8, z), _n(t + 0.02), g: 0.75, lage: 0.35);
  b.mische(celesta(frequenz(lauf.last + 12), 0.5, 0.9, z), _n(t + 0.16), g: 0.85, lage: 0.35);
  b.mische(kleinetrommel(0, 0.1, 0.5, z), _n(t + 0.16), g: 0.28);
  return _imVariete(b, hall: 0.12, nach: 0.3);
}

/// Das Kärtchen mit dem Befehl klappt auf: zweimal weiße Handschuhe.
Bus _butlerBefehl(int v) {
  final z = KlangZufall(9490 + v), p = Float64List(_n(0.34));
  for (final (t, a) in [(0.003, 1.0), (0.1 + 0.008 * v, 0.72)]) {
    _stoss(p, z, t, 0.7 * a, 0.007, [Filter.band(780 + 60.0 * v, q: 0.7)], an: 0.0012);
    _stoss(p, z, t, 0.3 * a, 0.016, [Filter.band(2100, q: 0.5)], an: 0.002, rosa: true);
    _koerper(p, z, t, 0.4 * a, const [(236, 1, 0.045), (410, 0.6, 0.03)], streu: 0.05);
  }
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.14, ziel: 0.62);
}

/// Sehr wohl: zwei Zupfer verbeugen sich, das Glöckchen nickt. Vier Fassungen, damit man es hundertmal hören kann.
Bus _butlerGelungen(int v) {
  final z = KlangZufall(9500 + v), b = Bus(_n(0.62), ring: false);
  final (u, o, g) = const [(67, 72, 84), (64, 72, 88), (67, 76, 84), (69, 74, 86)][v % 4];
  b.mische(pizzicato(frequenz(u), 0.12, 0.62, z), _n(0.003), g: 0.8, lage: -0.15);
  b.mische(pizzicato(frequenz(o), 0.2, 0.72, z), _n(0.085), g: 0.9, lage: 0.1);
  b.mische(celesta(frequenz(g), 0.3, 0.55, z), _n(0.088), g: 0.5, lage: 0.25);
  return _imVariete(b, hall: 0.1, nach: 0.14);
}

/// Oje: Der Zupfer rutscht von der Stufe, und ein Korken macht Plopp. Niemand ist böse.
Bus _butlerDaneben(int v) {
  final z = KlangZufall(9510 + v), p = Float64List(_n(0.66)), f0 = const [220.0, 246.9, 207.7, 233.1][v % 4];
  _stoss(p, z, 0.002, 0.16, 0.003, [Filter.band(1400, q: 0.8)]);
  var ph = 0.0;
  for (var i = 0; i < _n(0.46); i++) {
    final s = i / musikRate, f = f0 * math.pow(2, -7 / 12 * weich((s - 0.05) / 0.26)) * (1 + 0.012 * math.sin(zweiPi * 9 * s) * weich((s - 0.2) / 0.1));
    ph += zweiPi * f / musikRate;
    p[i] += 0.5 * weich(s / 0.002) * weich((0.46 - s) / 0.05) * math.exp(-s * 4.6) * (math.sin(ph) + 0.5 * math.sin(2 * ph) * math.exp(-s * 6) + 0.3 * math.sin(3 * ph) * math.exp(-s * 10) + 0.12 * math.sin(4.01 * ph) * math.exp(-s * 14));
  }
  final t = 0.37 + 0.015 * v;
  _stoss(p, z, t, 0.3, 0.002, [Filter.band(1100, q: 0.8)]);
  _blase(p, z, t, 0.75, 300 + 45.0 * v);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.16, ziel: 0.74);
}

/// Eine Tasse weniger. Sie springt, eine Scherbe dreht sich noch.
Bus _butlerKlirr(int v) {
  final z = KlangZufall(9520 + v), p = Float64List(_n(1.0));
  _stoss(p, z, 0.002, 0.5, 0.004, [Filter.tief(1200)]);
  _stoss(p, z, 0.003, 0.7, 0.02, [Filter.hoch(2600)]);
  for (var k = 0; k < 9; k++) {
    _porzellan(p, z, 0.003 + 0.014 * k * z.naechste(), 0.7, hoch: 0.8 + 0.5 * z.naechste());
  }
  for (var k = 0; k < 16; k++) {
    final t = 0.05 + 0.4 * math.pow(z.naechste(), 1.4);
    _porzellan(p, z, t, 0.4 * math.exp(-t / 0.24), hoch: 1.2 + 1.1 * z.naechste());
  }
  var t = 0.44, d = 0.062, a = 0.2;
  while (d > 0.012 && t < 0.86) {
    _porzellan(p, z, t, a, hoch: 1.3);
    t += d;
    d *= 0.88;
    a *= 0.93;
  }
  return _raum(p, raum: _speisesaal, hall: 0.14, nach: 0.28, ziel: 0.8);
}

/// Eine Etage der Torte geht: Sahne auf Parkett, dann der Tortenheber.
Bus _butlerTorte(int v) {
  final z = KlangZufall(9530 + v), p = Float64List(_n(1.0));
  _stoss(p, z, 0.004, 1.1, 0.03, [Filter.tief(420)], an: 0.004);
  _stoss(p, z, 0.008, 0.6, 0.05, [Filter.band(1300, q: 0.5)], an: 0.01, rosa: true);
  _koerper(p, z, 0.004, 0.5, const [(74, 1, 0.12), (128, 0.6, 0.08)]);
  for (var k = 0; k < 9; k++) {
    final t = 0.05 + 0.3 * math.pow(z.naechste(), 1.3);
    _blase(p, z, t, 0.2 * (1 - t), 210 + 260 * z.naechste());
    _stoss(p, z, t, 0.12, 0.012, [Filter.band(1700 + 900 * z.naechste(), q: 1.2)], an: 0.004);
  }
  for (final (t, a) in const [(0.42, 0.5), (0.55, 0.28), (0.63, 0.16), (0.68, 0.1)]) {
    _stoss(p, z, t, 0.18 * a, 0.0009, [Filter.hoch(2600)]);
    _koerper(p, z, t, 0.4 * a, const [(1480, 1, 0.16), (2710, 0.7, 0.12), (4460, 0.4, 0.07), (6900, 0.2, 0.04)], streu: 0.03);
  }
  return _raum(p, raum: _speisesaal, hall: 0.12, nach: 0.25, ziel: 0.8);
}

/// Tee läuft in die Tasse: Je voller sie wird, desto heller klingt sie.
Bus _butlerTee(int v) {
  final z = KlangZufall(9540 + v), p = Float64List(_n(1.7));
  final strahl = Filter.band(2300, q: 0.5), r = RosaRauschen(z), w = Wanderer(z, 14);
  for (var i = 0; i < _n(1.5); i++) {
    final s = i / musikRate, h = weich(s / 0.09) * weich((1.5 - s) / 0.25);
    p[i] += 0.16 * h * (1 + 0.5 * w.schritt()) * strahl.schritt(r.schritt() * 2);
  }
  for (var t = 0.05; t < 1.42; t += 0.012 + 0.03 * z.naechste()) {
    final u = t / 1.5;
    _blase(p, z, t, (0.1 + 0.12 * z.naechste()) * weich((1.5 - t) / 0.3), (420 + 700 * u) * (0.75 + 0.6 * z.naechste()));
  }
  // Ein letzter Tropfen, der es sich überlegt hat.
  _blase(p, z, 1.56, 0.3, 1050 + 80.0 * v);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.15, ziel: 0.6);
}

/// Einmal herum mit dem Löffel, ohne an den Rand zu stoßen. Fast.
Bus _butlerLoeffel(int v) {
  final z = KlangZufall(9550 + v), p = Float64List(_n(0.6));
  _stoss(p, z, 0.02, 0.07, 0.16, [Filter.band(1300, q: 0.5)], an: 0.12, rosa: true);
  for (final (t, a) in [(0.012, 0.9), (0.16 + 0.02 * z.naechste(), 0.5), (0.3 + 0.03 * z.naechste(), 0.7)]) {
    final f = 2050 + 130.0 * v + 60 * z.rauschen();
    _stoss(p, z, t, 0.12 * a, 0.0008, [Filter.hoch(3000)]);
    for (final (r, k, d) in const [(1.0, 1.0, 0.16), (1.52, 0.5, 0.1), (2.74, 0.34, 0.07), (4.3, 0.12, 0.04)]) {
      mode(p, f * r, 0.36 * a * k, d, ab: _n(t), phase: 0.3 * z.naechste());
    }
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.12, ziel: 0.62);
}

/// Eine Böe drückt durchs Fenster und nimmt mit, was nicht festgesteckt ist.
Bus _butlerBoe(int v) {
  final z = KlangZufall(9560 + v), p = Float64List(_n(1.6)), r = RosaRauschen(z), w = Wanderer(z, 6);
  var tief = 0.0, band = 0.0, tief2 = 0.0, band2 = 0.0;
  for (var i = 0; i < _n(1.5); i++) {
    final s = i / musikRate, h = weich(s / 0.45) * weich((1.5 - s) / 0.8), x = r.schritt() * 2, f = 420 + 520 * h + 160 * w.schritt();
    final g = 2 * math.sin(math.pi * f / musikRate), g2 = 2 * math.sin(math.pi * (2.4 * f) / musikRate);
    tief += g * band;
    band += g * (x - tief - 0.24 * band);
    tief2 += g2 * band2;
    band2 += g2 * (x - tief2 - 0.16 * band2);
    p[i] += h * h * (0.32 * band + 0.1 * band2);
  }
  // Die Gardine und der Fensterriegel.
  for (final t in const [0.42, 0.63, 0.8]) {
    _stoss(p, z, t, 0.3, 0.03, [Filter.band(700, q: 0.6)], an: 0.02, rosa: true);
  }
  _koerper(p, z, 0.52, 0.12, const [(940, 1, 0.04), (1890, 0.6, 0.03)], streu: 0.05);
  return _raum(p, raum: _speisesaal, hall: 0.12, nach: 0.3, ziel: 0.6);
}

/// Der rote Läufer ist ausgerollt: Das Ende fällt um, und vierzig Jahre Staub sehen das Licht.
Bus _butlerTeppich(int v) {
  final z = KlangZufall(9570 + v), p = Float64List(_n(0.8));
  _stoss(p, z, 0.0, 0.3, 0.05, [Filter.band(520, q: 0.5)], an: 0.09, rosa: true);
  _stoss(p, z, 0.13, 1.0, 0.03, [Filter.tief(300)], an: 0.004);
  _koerper(p, z, 0.13, 0.7, const [(61, 1, 0.12), (97, 0.7, 0.09), (168, 0.3, 0.05)]);
  _stoss(p, z, 0.135, 0.34, 0.1, [Filter.band(1500, q: 0.4)], an: 0.012, rosa: true);
  _stoss(p, z, 0.26, 0.4, 0.02, [Filter.tief(420)], an: 0.004);
  return _raum(p, raum: _speisesaal, hall: 0.14, nach: 0.25, ziel: 0.78);
}

/// Der Leuchter kommt herunter: Die Kette läuft über die Rolle, die Kristalle haben eine Meinung dazu.
Bus _butlerKette(int v) {
  final z = KlangZufall(9580 + v), p = Float64List(_n(1.7));
  for (var t = 0.01; t < 1.35; t += 0.052 + 0.012 * z.naechste()) {
    final a = 0.6 + 0.4 * z.naechste();
    _stoss(p, z, t, 0.2 * a, 0.0016, [Filter.band(2100, q: 0.7)]);
    _koerper(p, z, t, 0.26 * a, const [(830, 1, 0.04), (1470, 0.8, 0.034), (2560, 0.5, 0.024), (310, 0.4, 0.04)], streu: 0.08);
  }
  for (var k = 0; k < 22; k++) {
    final t = 0.1 + 1.3 * z.naechste(), f = 3100 + 3300 * z.naechste();
    mode(p, f, 0.055 + 0.05 * z.naechste(), 0.3, ab: _n(t));
    mode(p, f * 1.63, 0.03, 0.16, ab: _n(t));
  }
  return _raum(p, raum: _speisesaal, hall: 0.16, nach: 0.3, ziel: 0.68);
}

/// Das Menü: Vier Hauben, vier Töne. Wer sich die Melodie merkt, muss sich die Gäste nicht merken.
Bus _butlerGericht(int k, int v) {
  final z = KlangZufall(9590 + k), b = Bus(_n(0.95), ring: false), m = const [67, 72, 76, 79][k];
  b.mische(celesta(frequenz(m + 12), 0.5, 0.62, z), _n(0.004), g: 0.8, lage: const [-0.4, 0.4, -0.4, 0.4][k]);
  b.mische(vibraphon(frequenz(m), 0.6, 0.6, z), _n(0.004), g: 0.9, lage: const [-0.4, 0.4, -0.4, 0.4][k]);
  final p = Float64List(_n(0.4));
  _stoss(p, z, 0.002, 0.2, 0.0014, [Filter.hoch(2400)]);
  _koerper(p, z, 0.002, 0.2, const [(1180, 1, 0.12), (2330, 0.7, 0.08), (3910, 0.35, 0.05)]);
  b.mische(Probe.mono(p), 0, g: 0.22);
  return _imVariete(b, hall: 0.12, nach: 0.2);
}

/// Womit die Kapelle die Polonaise begleitet: Bass und Akkord in G-Dur, je Takt einer.
const _tanzakkorde = {
  'g': [43, 59, 62, 67],
  'd': [38, 57, 60, 66],
  'c': [36, 60, 64, 67],
  'e': [40, 59, 64, 67],
  'a': [45, 57, 60, 64],
};

/// Die Töne des Lieds, das unter den Pfeilen liegt.
const butlerTanztoene = [66, 67, 69, 71, 72, 74, 76, 78, 79, 81, 83];

Bus _butlerTanz(String akkord, bool eins) {
  final z = KlangZufall(9600 + akkord.codeUnitAt(0) + (eins ? 1 : 0)), b = Bus(_n(0.7), ring: false), t = _tanzakkorde[akkord]!;
  if (eins) b.mische(kontrabass(frequenz(t.first), 0.4, 0.7, z), _n(0.003), g: 1.1);
  for (final (i, m) in t.skip(1).indexed) {
    b.mische(pizzicato(frequenz(m), 0.16, eins ? 0.6 : 0.5, z), _n(0.003 + 0.004 * i), g: eins ? 0.5 : 0.7, lage: -0.25 + 0.25 * i);
  }
  if (eins) b.mische(kleinetrommel(0, 0.1, 0.35, z), _n(0.002), g: 0.16, lage: 0.1);
  return _imVariete(b, hall: 0.12, nach: 0.2);
}

/// Ein Ton der Polonaise: Er klingt nur, wenn jemand den Schritt trifft.
Bus _butlerLied(int m) {
  final z = KlangZufall(9620 + m), b = Bus(_n(0.9), ring: false);
  b.mische(barklavier(frequenz(m), 0.34, 0.72, z), _n(0.002), g: 0.95, lage: -0.05);
  b.mische(xylophon(frequenz(m + 12), 0.2, 0.5, z), _n(0.002), g: 0.28, lage: 0.2);
  b.mische(pizzicato(frequenz(m), 0.2, 0.6, z), _n(0.002), g: 0.5, lage: 0.1);
  return _imVariete(b, hall: 0.12, nach: 0.2);
}
