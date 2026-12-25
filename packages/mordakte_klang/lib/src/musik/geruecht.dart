part of 'geraeusche.dart';

// „Das Gerücht“: Zettel wandern über den Tisch, Buntstifte kratzen, und am Ende
// läuft die Druckmaschine des Laternenboten an.

final Map<String, (Bus Function(int v), double)> _geruechte = {
  'zettel_weiter': (_zettelWeiter, -23),
  'walze_sitzt': (_walzeSitzt, -23),
  'buntstift': (_buntstift, -28),
  'geruecht_heil': ((v) => _tonfolge(celesta, const [(0, 72, 0.5), (0.13, 76, 0.55), (0.26, 79, 0.6), (0.42, 84, 0.75)], 1.5), -21),
  'geruecht_halb': ((v) => _tonfolge(xylophon, const [(0, 67, 0.6), (0.16, 70, 0.6), (0.42, 69, 0.7), (0.54, 69, 0.4)], 0.9), -21),
  'geruecht_verdreht': (_verdreht, -20),
  'druckmaschine': (_druckmaschine, -21),
};

/// Ein paar Töne eines Instruments: Beginn, MIDI-Zahl, Anschlag.
Bus _tonfolge(Instrument art, List<(double, int, double)> toene, double dauer) {
  final b = Bus(_n(dauer + 0.6), ring: false);
  for (final (i, (ab, m, v)) in toene.indexed) {
    b.mische(art(440 * math.pow(2, (m - 69) / 12).toDouble(), dauer - ab, v, KlangZufall(6400 + i)), _n(ab));
  }
  b.addiere(Raum.zimmer().hall(b), 0.16);
  return _fertig(b, 0.7, aus: 0.4);
}

/// Ein Zettel wird umgedreht und dem Nächsten hingeschoben.
Bus _zettelWeiter(int v) {
  final z = KlangZufall(6420 + v), p = Float64List(_n(0.7));
  _papier(p, z, 0.0, 0.12, a: 0.35, hoch: 4600, knitter: 0.7);
  // Papier gleitet über Holz und wird langsamer.
  final bp = Filter.band(1800, q: 0.7), hp = Filter.hoch(700), w = Wanderer(z, 60), n = _n(0.3);
  for (var i = 0; i < n; i++) {
    final x = i / n;
    if (i % 64 == 0) bp.stimme(Filter.band(2600 - 1300 * x, q: 0.7));
    p[_n(0.13) + i] += hp.schritt(bp.schritt(z.rauschen())) * 0.42 * weich(x / 0.12) * math.pow(1 - x, 0.8) * (0.7 + 0.3 * w.schritt());
  }
  // Zwei Finger klopfen darauf: Du bist dran.
  final t = 0.44 + 0.02 * z.naechste();
  for (final (d, a) in const [(0.0, 0.5), (0.075, 0.34)]) {
    _stoss(p, z, t + d, a, 0.003, [Filter.tief(2200)]);
    _koerper(p, z, t + d, a * 0.8, const [(188, 1, 0.05), (372, 0.5, 0.035), (890, 0.2, 0.015)]);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.6);
}

/// Die Walze der Schreibmaschine: Papier hineindrehen, Zahn für Zahn, dann sitzt es.
Bus _walzeSitzt(int v) {
  final z = KlangZufall(6440 + v), p = Float64List(_n(0.8));
  var t = 0.005;
  for (var i = 0; i < 9; i++) {
    _stoss(p, z, t, 0.4 + 0.1 * z.naechste(), 0.0012, [Filter.band(3300, q: 0.8)]);
    _koerper(p, z, t, 0.2, const [(1240, 1, 0.012), (2380, 0.7, 0.01), (610, 0.5, 0.02)], streu: 0.05);
    t += 0.026 + 0.0022 * i + 0.003 * z.naechste();
  }
  _papier(p, z, 0.02, 0.26, a: 0.16, hoch: 3600);
  _stoss(p, z, t + 0.07, 0.9, 0.004, [Filter.tief(2600)]);
  _koerper(p, z, t + 0.07, 0.6, const [(240, 1, 0.06), (505, 0.7, 0.05), (1180, 0.4, 0.03), (2650, 0.2, 0.02)]);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.62);
}

/// Ein Buntstift auf Papier, ein Strich. Weicher als Bleistift: Wachs rutscht mehr, als es kratzt.
Bus _buntstift(int v) {
  final z = KlangZufall(6460 + v), dauer = 0.11 + 0.1 * z.naechste(), p = Float64List(_n(dauer + 0.05));
  final bp = Filter.band(1500 + 500 * z.naechste(), q: 0.8), hp = Filter.hoch(420), w = Wanderer(z, 90), n = _n(dauer);
  for (var i = 0; i < n; i++) {
    final x = i / n;
    p[i] = hp.schritt(bp.schritt(z.rauschen())) * math.pow(math.sin(math.pi * math.pow(x, 0.55)), 1.2) * (0.55 + 0.45 * w.schritt());
  }
  _stoss(p, z, 0.001, 0.16, 0.002, [Filter.tief(1600)]);
  for (var k = 0; k < 12; k++) {
    _korn(p, z, dauer * z.naechste(), 0.045 * z.naechste(), 1800, 4200, 0.003);
  }
  return _raum(p, ziel: 0.4);
}

/// Davon war kein Wort wahr: Ein Fagott rutscht aus und kommt unten federnd an.
Bus _verdreht(int v) {
  final z = KlangZufall(6480), toene = <LinienTon>[];
  for (final (i, m) in const [58, 57, 56, 55, 54, 53, 51, 48].indexed) {
    toene.add(LinienTon(0.02 + i * 0.085, 0.09, 440 * math.pow(2, (m - 69) / 12).toDouble(), 0.8 - 0.04 * i));
  }
  final b = Bus(_n(1.9), ring: false)..mische(linie(toene, LinienArt.fagott, z), 0);
  final p = Float64List(_n(0.9));
  // Eine Sprungfeder.
  var phase = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    phase += zweiPi * (165 + 60 * math.sin(zweiPi * 13 * t) * math.exp(-t / 0.35)) / musikRate;
    p[i] = (math.sin(phase) + 0.45 * math.sin(2 * phase) + 0.25 * math.sin(3 * phase)) * 0.35 * math.exp(-t / 0.2) * weich(t / 0.004);
  }
  _koerper(p, z, 0, 0.4, const [(96, 1, 0.1), (212, 0.6, 0.06)]);
  b.mische(Probe.mono(p), _n(0.72));
  b.addiere(Raum.zimmer().hall(b), 0.14);
  return _fertig(b, 0.75, aus: 0.4);
}

/// Die Druckmaschine läuft an, immer schneller, wirft die Titelseite aus und klingelt.
Bus _druckmaschine(int v) {
  final z = KlangZufall(6500), p = Float64List(_n(3.3));
  final surr = Filter.band(210, q: 1.2), luft = Filter.band(1500, q: 0.6), w = Wanderer(z, 30);
  for (var i = 0; i < _n(2.55); i++) {
    final t = i / musikRate, a = weich(t / 0.9) * weich((2.55 - t) / 0.25);
    p[i] += (surr.schritt(z.rauschen()) * 0.6 + luft.schritt(z.rauschen()) * 0.16 * (0.5 + 0.5 * w.schritt())) * a;
  }
  var t = 0.03, k = 0;
  while (t < 2.45) {
    final a = 0.5 + 0.4 * math.min(1, t / 0.9);
    if (k.isEven) {
      _stoss(p, z, t, a, 0.008, [Filter.tief(1700)]);
      _koerper(p, z, t, a * 0.8, const [(98, 1, 0.07), (236, 0.8, 0.06), (520, 0.5, 0.04), (1310, 0.25, 0.03)], streu: 0.02);
    } else {
      _stoss(p, z, t, a * 0.6, 0.003, [Filter.band(2700, q: 0.7)]);
      _koerper(p, z, t, a * 0.3, const [(740, 1, 0.03), (1890, 0.7, 0.02)], streu: 0.02);
      // Ein Bogen läuft durch.
      _papier(p, z, t + 0.01, 0.07, a: 0.2 * a, hoch: 5200, knitter: 0.5);
    }
    t += 0.075 + 0.15 * math.exp(-t / 0.55);
    k++;
  }
  _papier(p, z, 2.5, 0.24, a: 0.55, hoch: 4200);
  _stoss(p, z, 2.72, 0.7, 0.006, [Filter.tief(1500)]);
  _koerper(p, z, 2.72, 0.5, const [(150, 1, 0.07), (330, 0.6, 0.05)]);
  _koerper(p, z, 2.84, 0.24, const [(2093, 1, 0.7), (4210, 0.45, 0.4), (6380, 0.2, 0.2)], streu: 0.002);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.35, ziel: 0.75);
}
