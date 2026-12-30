part of 'geraeusche.dart';

// „Ein Koffer voll Wien“, die zweite Staffel des Ohrenzeugen: was unter den Schuhen liegt, was von
// selbst klingt, die Straßenbahn, das Ringelspiel und Bänder, die falsch herum aufgewickelt sind.

final Map<String, (Bus Function(int v), double)> _koffer = {
  'boden_kies': (_bodenKies, -23),
  'boden_laub': (_bodenLaub, -25),
  'boden_blech': (_bodenBlech, -22.5),
  'boden_nass': (_bodenNass, -23),
  'boden_teppich': (_bodenTeppich, -28),
  'boden_stein': (_bodenStein, -23.5),
  'boden_diele': (_bodenDiele, -24),
  'gang_ross': (_gangRoss, -23),
  'taststock': (_taststock, -25),
  'eigen_ross': (_eigenRoss, -23),
  'eigen_zange': (_eigenZange, -22),
  'eigen_schnalzt': (_eigenSchnalzt, -23),
  'eigen_brille': (_eigenBrille, -24),
  'eigen_zeitung': (_eigenZeitung, -25),
  'tuer_tor': (_tuerTor, -18.5),
  'ding_poch': (_dingPoch, -21),
  'ding_waage': (_dingWaage, -22),
  'ding_teppichklopfer': (_dingTeppichklopfer, -19.5),
  'sache_tick': (_sacheTick, -27),
  'sache_schirm': (_sacheSchirm, -26),
  'sache_schelle': (_sacheSchelle, -25),
  'sache_vogel': (_sacheVogel, -21.5),
  'strab_klingel': (_strabKlingel, -20),
  'strab_anfahrt': (_strabAnfahrt, -21),
  'strab_bremse': (_strabBremse, -20.5),
  'strab_stoss': (_strabStoss, -24),
  for (final n in umgedrehteNamen.keys) 'um_$n': (_um(n), _pegelVon(n)),
};

double _pegelVon(String n) => _koffer0[n]?.$2 ?? _ohr[n]?.$2 ?? -22;

/// Klänge dieser Datei, die es auch umgedreht gibt; ein eigener Griff, damit [_koffer] sich nicht selbst liest.
final Map<String, (Bus Function(int v), double)> _koffer0 = {
  'boden_blech': (_bodenBlech, -22.5),
  'boden_stein': (_bodenStein, -23.5),
  'taststock': (_taststock, -25),
  'eigen_brille': (_eigenBrille, -24),
  'sache_tick': (_sacheTick, -27),
};

/// Derselbe Klang vom Ende zum Anfang, wie auf einer falsch aufgewickelten Spule.
Bus Function(int v) _um(String name) => (v) {
      // Der Anschlag steht jetzt am Schluss. Dahinter bleibt ein Hauch Stille, sonst schneidet der Pegelwächter ihn ab.
      final b = (_koffer0[name] ?? _ohr[name] ?? _katalog[name])!.$1(v), aus = Bus(b.n + _n(0.03), ring: false);
      for (var i = 0; i < b.n; i++) {
        aus.l[i] = b.l[b.n - 1 - i];
        aus.r[i] = b.r[b.n - 1 - i];
      }
      return aus..blende(ein: 0.004, aus: 0.001);
    };

// --- Böden: Sie kommen zum Schuh dazu --------------------------------------------------------------

/// Kies: viele kleine Steine, die aneinander rutschen, die meisten beim Aufsetzen.
Bus _bodenKies(int v) {
  final z = KlangZufall(9600 + v), p = Float64List(_n(0.34));
  _streift(p, z, 0.0, 0.17, 0.55, [Filter.band(2300, q: 0.5), Filter.hoch(700)], unruhe: 0.8, rau: 70);
  for (var k = 0; k < 46; k++) {
    final u = math.pow(z.naechste(), 1.7).toDouble(), ab = 0.004 + 0.2 * u;
    _stoss(p, z, ab, 0.5 * (1 - 0.7 * u) * z.naechste(), 0.0014, [Filter.band(1500 + 3600 * z.naechste(), q: 1.2)]);
    if (k.isEven) _korn(p, z, ab, 0.13 * (1 - 0.6 * u), 1300, 5200, 0.008);
  }
  _stoss(p, z, 0.002, 0.5, 0.012, [Filter.tief(420)]);
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.08, ziel: 0.7);
}

/// Trockenes Laub: breit, weich und viel länger als der Schritt.
Bus _bodenLaub(int v) {
  final z = KlangZufall(9610 + v), p = Float64List(_n(0.52));
  _papier(p, z, 0, 0.32 + 0.05 * z.naechste(), a: 0.7, knitter: 1.7, hoch: 3900, tief: 1200);
  _streift(p, z, 0.03, 0.34, 0.5, [Filter.band(1700 + 200.0 * v, q: 0.45), Filter.hoch(600)], unruhe: 0.85, rau: 32);
  for (var k = 0; k < 26; k++) {
    _korn(p, z, 0.01 + 0.36 * z.naechste(), 0.16 * z.naechste(), 1800, 7400, 0.006);
  }
  return _raum(p, raum: _kammer, hall: 0.04, nach: 0.06, ziel: 0.65);
}

/// Ein Trittblech: Es dröhnt unter dem Absatz und scheppert am Rand.
Bus _bodenBlech(int v) {
  final z = KlangZufall(9620 + v), p = Float64List(_n(0.72));
  const blech = [(92.0, 1.0, 0.24), (147.0, 0.9, 0.3), (238.0, 0.8, 0.34), (391.0, 0.6, 0.28), (655.0, 0.42, 0.2), (1120.0, 0.26, 0.14), (1890.0, 0.14, 0.09)];
  _stoss(p, z, 0.002, 0.7, 0.004, [Filter.tief(1800)]);
  _koerper(p, z, 0.002, 0.75, blech, streu: 0.02);
  for (var k = 0; k < 4; k++) {
    _stoss(p, z, 0.05 + 0.03 * k + 0.012 * z.naechste(), 0.22 * math.exp(-k / 2), 0.0014, [Filter.band(2700, q: 0.9)]);
  }
  _koerper(p, z, 0.12, 0.24, blech, streu: 0.05);
  return _raum(p, raum: _gang, hall: 0.06, nach: 0.14, ziel: 0.72);
}

/// Eine Pfütze: ein flacher Schlag aufs Wasser, dann Tropfen und Blasen.
Bus _bodenNass(int v) {
  final z = KlangZufall(9630 + v), p = Float64List(_n(0.5));
  _stoss(p, z, 0.002, 0.8, 0.028, [Filter.band(1500, q: 0.5), Filter.hoch(350)], an: 0.004);
  _stoss(p, z, 0.045, 0.45, 0.05, [Filter.band(3200, q: 0.6)], an: 0.02);
  for (var k = 0; k < 11; k++) {
    // Eine Blase steigt im Ton, während sie sich schließt.
    final ab = 0.03 + 0.28 * z.naechste(), f = 620 + 1500 * z.naechste(), n = _n(0.018 + 0.02 * z.naechste()), a = 0.2 * (0.3 + 0.7 * z.naechste());
    var phase = 0.0;
    for (var i = 0; i < n && _n(ab) + i < p.length; i++) {
      final u = i / n;
      phase += zweiPi * f * (1 + 0.5 * u) / musikRate;
      p[_n(ab) + i] += a * math.sin(phase) * math.exp(-3.2 * u) * math.min(1, u * 14);
    }
  }
  return _raum(p, raum: _kammer, hall: 0.05, nach: 0.08, ziel: 0.7);
}

/// Ein Läufer: Vom Schritt bleibt ein dumpfer Druck und ein Hauch Stoff.
Bus _bodenTeppich(int v) {
  final z = KlangZufall(9640 + v), p = Float64List(_n(0.26));
  _stoss(p, z, 0.002, 1, 0.018, [Filter.tief(300), Filter.hoch(48)], an: 0.006);
  _stoss(p, z, 0.03, 0.16, 0.035, [Filter.band(1100, q: 0.6)], an: 0.02);
  return _raum(p, ziel: 0.6);
}

/// Steinplatten in einer großen Halle: hart, hell, und es kommt etwas zurück.
Bus _bodenStein(int v) {
  final z = KlangZufall(9650 + v), p = Float64List(_n(0.2));
  _stoss(p, z, 0.001, 0.9, 0.0012, [Filter.hoch(900)]);
  _koerper(p, z, 0.001, 0.5, const [(1720, 1, 0.02), (2980, 0.8, 0.015), (4650, 0.5, 0.01), (610, 0.5, 0.025)], streu: 0.06);
  for (var k = 0; k < 5; k++) {
    _korn(p, z, 0.02 + 0.07 * z.naechste(), 0.08 * z.naechste(), 2600, 6400, 0.006);
  }
  return _raum(p, raum: _gang, hall: 0.36, nach: 0.62, ziel: 0.7);
}

/// Die eine Diele, die knarrt: nachgeben, halten, loslassen.
Bus _bodenDiele(int v) {
  final z = KlangZufall(9660 + v), p = Float64List(_n(0.72)), f = const [410.0, 365.0, 455.0, 390.0][(v - 1) % 4];
  _angel(p, z, 0.01, 0.24, 0.5, 48, 110, [(f, 1, 0.02), (f * 2.1, 0.8, 0.016), (f * 3.4, 0.5, 0.012), (f * 5.2, 0.2, 0.008)]);
  _angel(p, z, 0.36, 0.15, 0.3, 90, 60, [(f * 1.22, 1, 0.018), (f * 2.6, 0.7, 0.014), (f * 4.1, 0.3, 0.01)]);
  return _raum(p, raum: _kammer, hall: 0.14, nach: 0.18, ziel: 0.62);
}

// --- Gänge und Eigenheiten ---------------------------------------------------------------------------

/// Ein Pferd vom Ringelspiel: Die Stange hebt es, die Lager klopfen aus.
Bus _gangRoss(int v) {
  final z = KlangZufall(9670 + v), p = Float64List(_n(0.36)), auf = v.isOdd;
  _stoss(p, z, 0.002, 0.5, 0.003, [Filter.band(auf ? 900 : 640, q: 0.7)]);
  _koerper(p, z, 0.002, 0.8, auf ? const [(292, 1, 0.07), (586, 0.7, 0.05), (1240, 0.3, 0.03)] : const [(221, 1, 0.08), (447, 0.7, 0.06), (980, 0.3, 0.035)], streu: 0.02);
  _streift(p, z, 0.03, 0.22, 0.12, [Filter.band(760, q: 0.7)], unruhe: 0.6, rau: 24);
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.1, ziel: 0.66);
}

/// Das dritte Pferd: Einmal je Runde schreit das Lager.
Bus _eigenRoss(int v) {
  final z = KlangZufall(9680 + v), p = Float64List(_n(0.75)), s = Schwinger(), t = Schwinger(), bp = Filter.band(1500, q: 1.8), n = _n(0.52), f0 = v == 1 ? 690.0 : 655.0;
  for (var i = 0; i < n; i++) {
    final u = i / n, f = f0 * (1 + 0.42 * math.sin(math.pi * math.pow(u, 0.6)) - 0.12 * u) * (1 + 0.012 * math.sin(zweiPi * 23 * i / musikRate));
    p[_n(0.01) + i] += 0.55 * math.pow(math.sin(math.pi * u), 0.6) * (bp.schritt(s.saege(f) + 0.8 * t.saege(2.01 * f)) + 0.1 * z.rauschen());
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.6);
}

/// Der lange dünne Stock: eine Metallspitze, die nachsieht, was da ist.
Bus _taststock(int v) {
  final z = KlangZufall(9690 + v), p = Float64List(_n(0.2)), f = 1 + 0.06 * (v - 2);
  _stoss(p, z, 0.001, 0.8, 0.0009, [Filter.hoch(1900)]);
  _koerper(p, z, 0.001, 0.6, [(1490 * f, 1, 0.045), (2730 * f, 0.7, 0.035), (4220 * f, 0.4, 0.02), (780 * f, 0.35, 0.03)], streu: 0.02);
  _stoss(p, z, 0.034 + 0.008 * z.naechste(), 0.2, 0.0009, [Filter.hoch(2300)]);
  return _raum(p, raum: _kammer, hall: 0.15, nach: 0.14, ziel: 0.66);
}

/// Die Zange des Schaffners: Sie beißt ein Loch und schnappt wieder auf.
Bus _eigenZange(int v) {
  final z = KlangZufall(9700 + v), p = Float64List(_n(0.42));
  for (final (ab, a, f) in [(0.004, 1.0, 1.0), (0.135 + 0.02 * v, 0.7, 1.22)]) {
    _stoss(p, z, ab, a, 0.0012, [Filter.band(2100 * f, q: 0.6)]);
    _koerper(p, z, ab, 0.6 * a, [(1180 * f, 1, 0.035), (2360 * f, 0.9, 0.03), (3870 * f, 0.5, 0.02), (5900 * f, 0.25, 0.014)], streu: 0.03);
  }
  _stoss(p, z, 0.012, 0.3, 0.006, [Filter.band(3400, q: 0.7)]);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.12, ziel: 0.66);
}

/// Mit der Zunge schnalzen, zweimal, um zu hören, wie weit die Wand weg ist.
Bus _eigenSchnalzt(int v) {
  final z = KlangZufall(9710 + v), p = Float64List(_n(0.5));
  for (final (ab, a) in [(0.004, 1.0), (0.25 + 0.03 * v, 0.85)]) {
    _stoss(p, z, ab, a, 0.0016, [Filter.band(1700, q: 0.7)]);
    _koerper(p, z, ab, 0.9 * a, [(1230 + 70.0 * v, 1, 0.024), (2140, 0.5, 0.014), (640, 0.3, 0.02)], streu: 0.03);
  }
  return _raum(p, raum: _kammer, hall: 0.2, nach: 0.2, ziel: 0.7);
}

/// Ein Brillenetui: Es schnappt auf, etwas klappert, es schnappt zu.
Bus _eigenBrille(int v) {
  final z = KlangZufall(9720 + v), p = Float64List(_n(0.95));
  void schnapp(double ab, double a) {
    _stoss(p, z, ab, a, 0.0014, [Filter.band(1900, q: 0.6)]);
    _koerper(p, z, ab, 0.6 * a, const [(520, 1, 0.03), (980, 0.8, 0.025), (2250, 0.5, 0.016)], streu: 0.04);
  }

  schnapp(0.004, 0.7);
  for (var k = 0; k < 4; k++) {
    _koerper(p, z, 0.19 + 0.06 * k + 0.02 * z.naechste(), 0.16, const [(2900, 1, 0.03), (4700, 0.7, 0.02)], streu: 0.12);
  }
  schnapp(0.62 + 0.05 * v, 1);
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.14, ziel: 0.64);
}

/// Jemand schlägt eine Zeitung um, groß und wichtig.
Bus _eigenZeitung(int v) {
  final z = KlangZufall(9730 + v), p = Float64List(_n(1.15));
  _papier(p, z, 0.0, 0.42, a: 0.6, knitter: 1.2, hoch: 3400, tief: 1000);
  _papier(p, z, 0.36, 0.2, a: 1, knitter: 0.8, hoch: 4600, tief: 1500);
  _stoss(p, z, 0.44, 0.5, 0.009, [Filter.band(900, q: 0.6)], an: 0.002);
  _papier(p, z, 0.6 + 0.05 * v, 0.34, a: 0.4, knitter: 1.4, hoch: 3000, tief: 900);
  return _raum(p, raum: _kammer, hall: 0.09, nach: 0.1, ziel: 0.6);
}

// --- Türen und Dinge ---------------------------------------------------------------------------------

/// Das Haustor: Die Klinke, viel Holz, und dahinter wird es hohl.
Bus _tuerTor(int v) {
  final z = KlangZufall(9740 + v), p = Float64List(_n(1.95));
  _stoss(p, z, 0.002, 0.5, 0.003, [Filter.band(1500, q: 0.7)]);
  _koerper(p, z, 0.002, 0.36, const [(560, 1, 0.07), (1240, 0.8, 0.055), (2480, 0.4, 0.03)]);
  _angel(p, z, 0.12, 0.85, 0.34, 34, 84, const [(236, 1, 0.05), (472, 0.8, 0.04), (905, 0.45, 0.028), (1700, 0.2, 0.016)]);
  _stoss(p, z, 1.16, 1.1, 0.016, [Filter.tief(520)], an: 0.003);
  _koerper(p, z, 1.16, 0.9, const [(58, 1, 0.3), (93, 0.9, 0.24), (151, 0.7, 0.18), (263, 0.4, 0.11), (520, 0.2, 0.06)]);
  _stoss(p, z, 1.23, 0.4, 0.003, [Filter.band(1300, q: 0.7)]);
  return _raum(p, raum: _fels, hall: 0.2, nach: 1.3, ziel: 0.72);
}

/// Ein Knöchel an der Wand: Putz, dahinter Ziegel.
Bus _dingPoch(int v) {
  final z = KlangZufall(9750 + v), p = Float64List(_n(0.26)), f = 1 + 0.02 * (v - 2);
  _stoss(p, z, 0.002, 0.8, 0.0035, [Filter.tief(1900), Filter.hoch(120)]);
  _koerper(p, z, 0.002, 0.9, [(214 * f, 1, 0.055), (372 * f, 0.8, 0.045), (690 * f, 0.4, 0.028), (1310 * f, 0.18, 0.014)], streu: 0.02);
  return _raum(p, raum: _gang, hall: 0.1, nach: 0.2, ziel: 0.72);
}

/// Die Marktwaage: Ein Gewicht kommt darauf, die Schalen pendeln aus.
Bus _dingWaage(int v) {
  final z = KlangZufall(9760 + v), p = Float64List(_n(1.1));
  const schale = [(713.0, 1.0, 0.34), (1386.0, 0.7, 0.26), (2590.0, 0.45, 0.17), (4180.0, 0.22, 0.1)];
  _stoss(p, z, 0.003, 0.7, 0.002, [Filter.band(1800, q: 0.6)]);
  _koerper(p, z, 0.003, 0.7, schale);
  for (var k = 0; k < 4; k++) {
    final ab = 0.21 + 0.17 * k;
    _stoss(p, z, ab, 0.3 * math.exp(-k / 1.8), 0.0015, [Filter.band(2300, q: 0.8)]);
    _koerper(p, z, ab, 0.26 * math.exp(-k / 1.8), schale, streu: 0.02);
  }
  return _raum(p, raum: _kammer, hall: 0.09, nach: 0.16, ziel: 0.64);
}

/// Ein Teppich über der Stange im Hof bekommt, was er verdient; die Mauern antworten.
Bus _dingTeppichklopfer(int v) {
  final z = KlangZufall(9770 + v), p = Float64List(_n(0.5));
  _stoss(p, z, 0.0, 0.14, 0.03, [Filter.band(1300, q: 0.6)], an: 0.05);
  _stoss(p, z, 0.07, 1.2, 0.017, [Filter.tief(620), Filter.hoch(70)], an: 0.002);
  _stoss(p, z, 0.07, 0.5, 0.004, [Filter.band(2100, q: 0.6)]);
  _koerper(p, z, 0.07, 0.6, const [(118, 1, 0.08), (187, 0.7, 0.06)]);
  _stoss(p, z, 0.21, 0.26, 0.02, [Filter.tief(900), Filter.hoch(200)], an: 0.004);
  return _raum(p, raum: _gang, hall: 0.26, nach: 0.6, ziel: 0.76);
}

// --- Was von selbst klingt -----------------------------------------------------------------------------

/// Ein billiger Wecker, der sich wichtig nimmt.
Bus _sacheTick(int v) {
  final z = KlangZufall(9780 + v), p = Float64List(_n(0.13)), f = v == 1 ? 1.0 : 1.17;
  _stoss(p, z, 0.001, 0.7, 0.0008, [Filter.hoch(2300)]);
  _koerper(p, z, 0.001, 0.7, [(2210 * f, 1, 0.022), (3620 * f, 0.8, 0.017), (5480 * f, 0.4, 0.011), (890 * f, 0.35, 0.02)], streu: 0.01);
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.06, ziel: 0.6);
}

/// Regen auf einem gespannten Schirm: Man hört, wo jemand steht, auch wenn er still ist.
Bus _sacheSchirm(int v) {
  final z = KlangZufall(9790 + v), p = Float64List(_n(0.42));
  for (var k = 0; k < 15; k++) {
    final ab = 0.36 * z.naechste(), a = 0.3 + 0.7 * z.naechste(), f = 0.85 + 0.3 * z.naechste();
    _stoss(p, z, ab, 0.42 * a, 0.0016, [Filter.band(1250 * f, q: 0.9)]);
    _koerper(p, z, ab, 0.42 * a, [(338 * f, 1, 0.028), (612 * f, 0.7, 0.02), (1080 * f, 0.35, 0.012)], streu: 0.05);
  }
  return _raum(p, ziel: 0.62);
}

/// Eine Schelle unter einem Becher.
Bus _sacheSchelle(int v) {
  final z = KlangZufall(9800 + v), p = Float64List(_n(0.42));
  for (var k = 0; k < 3; k++) {
    _koerper(p, z, 0.004 + 0.052 * k + 0.012 * z.naechste(), 0.6 * math.exp(-k / 2.2), [(3080 + 90.0 * v, 1, 0.13), (4730, 0.7, 0.09), (7050, 0.35, 0.05)], streu: 0.012);
  }
  return _raum(p, raum: _kammer, hall: 0.07, nach: 0.1, ziel: 0.55);
}

/// Ein Kanarienvogel im Käfig: drei Fassungen, damit er sich etwas dabei denkt.
Bus _sacheVogel(int v) {
  final z = KlangZufall(9810 + v), p = Float64List(_n(0.8));
  final weise = const [
    [(0.01, 0.07, 3900.0, 4600.0), (0.11, 0.07, 4000.0, 4700.0), (0.21, 0.26, 4900.0, 3700.0)],
    [(0.01, 0.16, 3500.0, 4900.0), (0.24, 0.05, 4400.0, 4200.0), (0.32, 0.05, 4400.0, 4200.0), (0.4, 0.05, 4400.0, 4200.0)],
    [(0.01, 0.4, 4100.0, 4300.0)],
  ][(v - 1) % 3];
  for (final (ab, dauer, von, bis) in weise) {
    var phase = 0.0;
    final n = _n(dauer);
    for (var i = 0; i < n; i++) {
      final u = i / n, triller = dauer > 0.3 ? 0.07 * math.sin(zweiPi * 27 * i / musikRate) : 0.012 * math.sin(zweiPi * 60 * i / musikRate);
      phase += zweiPi * (von + (bis - von) * u) * (1 + triller) / musikRate;
      p[_n(ab) + i] += 0.6 * math.pow(math.sin(math.pi * u), 0.7) * (math.sin(phase) + 0.14 * math.sin(2 * phase) + 0.02 * z.rauschen());
    }
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.16, ziel: 0.5);
}

// --- Die Zweiundfünfziger ------------------------------------------------------------------------------

/// Der Schaffner zieht am Riemen, vorn schlägt es zweimal an.
Bus _strabKlingel(int v) {
  final z = KlangZufall(9820 + v), p = Float64List(_n(1.3));
  for (final (ab, a) in [(0.004, 1.0), (0.24 + 0.02 * v, 0.9)]) {
    _stoss(p, z, ab, 0.5 * a, 0.0012, [Filter.band(2600, q: 0.7)]);
    _koerper(p, z, ab, 0.6 * a, const [(1174, 1, 0.62), (2390, 0.7, 0.42), (3560, 0.45, 0.28), (5240, 0.22, 0.16)], streu: 0.003);
  }
  return _raum(p, raum: _kammer, hall: 0.12, nach: 0.2, ziel: 0.62);
}

/// Die Kurbel geht auf die erste Stufe: Motoren singen von unten herauf, das Holz zittert mit.
Bus _strabAnfahrt(int v) {
  final z = KlangZufall(9830 + v), p = Float64List(_n(3.6)), s = Schwinger(), t = Schwinger(), bp = Filter.tief(900), w = Wanderer(z, 14), roll = Filter.tief(170);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, a = math.min(1.0, u * 9) * math.pow(1 - u, 0.7), stufe = u < 0.3 ? u * 1.4 : (u < 0.62 ? 0.42 + (u - 0.3) * 1.1 : 0.77 + (u - 0.62) * 0.6);
    final f = 46 + 128 * stufe;
    p[i] += a * (0.3 * bp.schritt(s.saege(f) + 0.7 * t.saege(f * 3.02)) + 1.1 * roll.schritt(z.rauschen()) * (0.6 + 0.4 * w.schritt()));
  }
  for (final ab in const [0.004, 1.08, 2.23]) {
    _stoss(p, z, ab, 0.7, 0.003, [Filter.band(1100, q: 0.6)]);
    _koerper(p, z, ab, 0.3, const [(410, 1, 0.05), (960, 0.6, 0.03)]);
  }
  return _raum(p, raum: _kammer, hall: 0.08, nach: 0.2, ziel: 0.66);
}

/// Sie bremst: Eisen auf Eisen, immer tiefer, dann ein Ruck, und Luft geht aus.
Bus _strabBremse(int v) {
  final z = KlangZufall(9840 + v), p = Float64List(_n(2.5)), s = Schwinger(), t = Schwinger(), bp = Filter.band(2100, q: 1.1), roll = Filter.tief(210), n = _n(1.7);
  for (var i = 0; i < n; i++) {
    final u = i / n, f = 1480 * (1 - 0.34 * u) * (1 + 0.008 * math.sin(zweiPi * 31 * i / musikRate));
    p[i] += math.pow(math.sin(math.pi * math.pow(u, 0.7)), 0.7) * (0.15 * bp.schritt(s.saege(f) + 0.6 * t.saege(1.49 * f)) + 0.8 * roll.schritt(z.rauschen()) * (1 - u));
  }
  _stoss(p, z, 1.7, 1, 0.014, [Filter.tief(600)]);
  _koerper(p, z, 1.7, 0.6, const [(84, 1, 0.14), (139, 0.7, 0.1), (330, 0.4, 0.06)]);
  _stoss(p, z, 1.86, 0.34, 0.09, [Filter.band(3900, q: 0.5)], an: 0.01);
  return _raum(p, raum: _kammer, hall: 0.1, nach: 0.25, ziel: 0.62);
}

/// Ein Schienenstoß: beide Achsen des Wagens nacheinander.
Bus _strabStoss(int v) {
  final z = KlangZufall(9850 + v), p = Float64List(_n(0.42));
  for (final (ab, a) in [(0.004, 1.0), (0.13 + 0.006 * v, 0.82)]) {
    _stoss(p, z, ab, a, 0.009, [Filter.tief(760), Filter.hoch(50)]);
    _koerper(p, z, ab, 0.8 * a, const [(77, 1, 0.1), (128, 0.8, 0.08), (246, 0.5, 0.05), (700, 0.2, 0.03)], streu: 0.04);
  }
  return _raum(p, raum: _kammer, hall: 0.06, nach: 0.1, ziel: 0.68);
}
