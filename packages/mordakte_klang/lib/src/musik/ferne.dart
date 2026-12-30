import 'dart:math' as math;
import 'dart:typed_data';

import '../namen.dart';
import '../zufall.dart';
import 'grund.dart';
import 'pult.dart';

/// Laute aus der Ferne: ein Käuzchen, eine Tür irgendwo im Haus, ein Pfiff
/// der Lokomotive. Die App streut sie in großen Abständen über die Atmosphäre,
/// damit die Nacht lebt und keine Schleife sich verrät. In Mono, denn die
/// Richtung wechselt.
Bus fernerLaut(String name, int v) {
  final (klang, pegel) = _katalog[name]!;
  return klang(KlangZufall(7000 + 37 * fernNamen.keys.toList().indexOf(name) + v), v)..pegele(pegel, decke: 0.8);
}

/// Erzeuger und Lautheit (LUFS über 400 ms).
final Map<String, (Bus Function(KlangZufall z, int v), double)> _katalog = {
  'kauz': (_kauz, -25),
  'hund': (_hund, -26),
  'knarz': (_knarz, -26),
  'schritte': (_schritte, -26),
  'tuer': (_tuer, -25),
  'kette': (_kette, -28),
  'laden': (_laden, -26),
  'heizung': (_heizung, -28),
  'auto': (_auto, -28),
  'bahn': (_bahn, -28),
  'pfiff': (_pfiff, -27),
  'weiche': (_weiche, -25),
  'windspiel': (_windspiel, -29),
  'kamel': (_kamel, -26),
  'gueterzug': (_gueterzug, -27),
  'brandung': (_brandung, -27),
  'palme': (_palme, -30),
  'seil': (_seil, -29),
  'eis': (_eis, -29),
  'turm': (_turm, -28),
  'pfau': (_pfau, -27),
  'gondel': (_gondel, -28),
};

int _n(double s) => (s * musikRate).round();

/// Rückt [p] in die Ferne: Höhen weg ([dumpf] Hertz), viel Raum, wenig direkt.
Bus _fern(Float64List p, {required double dumpf, required Raum raum, double hall = 0.8, double nach = 1.2}) {
  final tief = Filter.tief(dumpf, q: 0.6), hoch = Filter.hoch(45);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(tief.schritt(p[i]));
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.002, aus: 0.05);
  final b = Bus(p.length + _n(nach), ring: false)..mische(q, 0);
  b.addiere(raum.hall(b), hall);
  b.blende(ein: 0.002, aus: nach * 0.7);
  return b;
}

Raum _hof() => Raum.neu(1.6, vor: 0.045, dumpf: 0.7, samen: 921);
Raum _haus() => Raum.neu(1.1, vor: 0.014, dumpf: 0.75, samen: 922);

/// Rauschstoß ab [ab] Sekunden, klingt mit [tau] aus.
void _stoss(Float64List p, KlangZufall z, double ab, double a, double tau, Filter f) {
  final i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 7));
  for (var i = 0; i < n; i++) {
    p[i0 + i] += f.schritt(z.rauschen()) * a * math.min(1, i / 20) * math.exp(-i / (tau * musikRate));
  }
}

/// Waldkauz: Fassung 1 ruft lang und zitternd, Fassung 2 antwortet „ku-witt“.
Bus _kauz(KlangZufall z, int v) {
  final p = Float64List(_n(v == 1 ? 5.2 : 1.6));
  void ton(double ab, double dauer, double Function(double u) f, double Function(double u, double s) h) {
    final i0 = _n(ab), n = _n(dauer);
    var ph = 0.0;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final u = i / n, s = i / musikRate;
      ph += zweiPi * f(u) / musikRate;
      p[i0 + i] += h(u, s) * weich(u / 0.12) * weich((1 - u) / 0.2) * (math.sin(ph) + 0.10 * math.sin(2 * ph) + 0.05 * math.sin(3 * ph) + 0.02 * z.rauschen());
    }
  }

  if (v == 1) {
    ton(0.05, 0.9, (u) => 760 + 60 * math.sin(math.pi * u) - 40 * u, (u, s) => 0.8);
    ton(2.7, 0.16, (u) => 740, (u, s) => 0.35);
    ton(3.05, 1.9, (u) => 780 + 70 * math.sin(math.pi * u) - 60 * u, (u, s) => (0.35 + 0.65 * u) * (u < 0.55 ? 0.55 + 0.45 * math.sin(zweiPi * 11.5 * s) : 1));
  } else {
    for (final ab in const [0.05, 0.75]) {
      ton(ab, 0.13, (u) => 1150 + 250 * u, (u, s) => 0.5);
      ton(ab + 0.17, 0.24, (u) => 1500 + 650 * u, (u, s) => 0.8);
    }
  }
  return _fern(p, dumpf: 2600, raum: _hof(), nach: 1.6);
}

/// Ein Hund, zwei Gärten weiter.
Bus _hund(KlangZufall z, int v) {
  final rufe = v == 1 ? const [0.05, 0.42, 1.5] : const [0.05, 0.9, 1.22, 1.55];
  final p = Float64List(_n(2.2));
  final grund = v == 1 ? 310.0 : 235.0;
  for (final ab in rufe) {
    final n = _n(0.15 + 0.05 * z.naechste()), i0 = _n(ab), laut = 0.7 + 0.3 * z.naechste();
    final f1 = Filter.band(grund * 2.4, q: 2.5), f2 = Filter.band(grund * 4.6, q: 3);
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final u = i / n;
      ph += grund * (1 + 0.5 * math.sin(math.pi * math.min(1, u * 1.5)) - 0.2 * u) * (1 + 0.05 * z.rauschen()) / musikRate;
      final saege = 2 * (ph - ph.floorToDouble()) - 1 + 0.5 * z.rauschen();
      p[i0 + i] += laut * weich(u / 0.06) * math.pow(1 - u, 0.8) * (f1.schritt(saege) + 0.7 * f2.schritt(saege));
    }
  }
  return _fern(p, dumpf: 1500, raum: _hof(), nach: 1.3);
}

/// Eine Diele, eine Truhe, eine Treppenstufe: Holz hakt und gleitet.
Bus _knarz(KlangZufall z, int v) {
  final dauer = const [0.9, 1.5, 0.6][v - 1];
  final p = Float64List(_n(dauer + 0.3));
  final ton = const [420.0, 330.0, 560.0][v - 1] * (0.95 + 0.1 * z.naechste());
  var t = 0.02;
  while (t < dauer) {
    final u = t / dauer;
    // Erst zögernd, dann rascher, am Ende wieder langsam.
    final rate = 26 + 95 * math.sin(math.pi * u) * (0.8 + 0.4 * z.naechste());
    final a = (0.35 + 0.65 * math.sin(math.pi * u)) * (0.6 + 0.4 * z.naechste());
    final x = ton * (1 + 0.35 * math.sin(math.pi * u));
    for (final (r, st, t60) in const [(1.0, 0.8, 0.022), (1.93, 0.6, 0.016), (3.1, 0.45, 0.012), (4.9, 0.22, 0.008)]) {
      mode(p, x * r, st * a * 0.4, t60, ab: _n(t), phase: 1.2);
    }
    t += 1 / rate;
  }
  return _fern(p, dumpf: 2400, raum: _haus(), hall: 0.6, nach: 0.7);
}

/// Oben geht jemand.
Bus _schritte(KlangZufall z, int v) {
  final zahl = v == 1 ? 5 : 7, takt = v == 1 ? 0.62 : 0.5;
  final p = Float64List(_n(0.4 + zahl * takt));
  for (var k = 0; k < zahl; k++) {
    final ab = 0.03 + k * takt * (0.96 + 0.08 * z.naechste()), a = (0.7 + 0.3 * z.naechste()) * (0.6 + 0.4 * math.sin(math.pi * (k + 1) / (zahl + 1)));
    for (final (f, st, t60) in const [(74.0, 1.0, 0.12), (118.0, 0.7, 0.09), (205.0, 0.35, 0.06), (390.0, 0.12, 0.03)]) {
      mode(p, f * (0.96 + 0.08 * z.naechste()), a * st * 0.5, t60, ab: _n(ab));
    }
    _stoss(p, z, ab + 0.07, a * 0.10, 0.02, Filter.band(600, q: 0.8));
  }
  return _fern(p, dumpf: 700, raum: _haus(), hall: 0.45, nach: 0.6);
}

/// Irgendwo fällt eine schwere Tür ins Schloss.
Bus _tuer(KlangZufall z, int v) {
  final p = Float64List(_n(0.9));
  final ab = v == 1 ? 0.02 : 0.05;
  _stoss(p, z, ab, 0.9, 0.025, Filter.tief(380));
  for (final (f, a, t60) in const [(58.0, 1.0, 0.5), (92.0, 0.8, 0.36), (147.0, 0.5, 0.25), (260.0, 0.25, 0.14)]) {
    mode(p, f * (v == 1 ? 1 : 1.13), a * 0.55, t60, ab: _n(ab));
  }
  _stoss(p, z, ab + 0.16, 0.25, 0.006, Filter.band(1300, q: 1.2));
  mode(p, 940, 0.10, 0.06, ab: _n(ab + 0.16));
  return _fern(p, dumpf: 900, raum: Raum.gewoelbe(), hall: 0.9, nach: 2.4);
}

/// Eine Kette rutscht über Stein.
Bus _kette(KlangZufall z, int v) {
  final p = Float64List(_n(1.9));
  var t = 0.03;
  while (t < 1.5) {
    final a = 0.25 + 0.75 * math.pow(z.naechste(), 2) * math.sin(math.pi * math.min(1, t / 1.5));
    final f = 1700 + 1500 * z.naechste();
    for (final (r, st, t60) in const [(1.0, 0.6, 0.07), (1.58, 0.5, 0.05), (2.31, 0.35, 0.04)]) {
      mode(p, f * r, a * st * 0.3, t60, ab: _n(t));
    }
    t += 0.03 + 0.11 * z.naechste();
  }
  return _fern(p, dumpf: 3000, raum: Raum.gewoelbe(), hall: 0.8, nach: 2.2);
}

/// Der Wind schlägt einen Fensterladen an.
Bus _laden(KlangZufall z, int v) {
  final schlaege = v == 1 ? const [(0.03, 1.0), (0.36, 0.45), (0.58, 0.2)] : const [(0.03, 0.5), (0.7, 1.0), (0.98, 0.35)];
  final p = Float64List(_n(1.5));
  for (final (ab, a) in schlaege) {
    _stoss(p, z, ab, 0.6 * a, 0.008, Filter.band(700, q: 0.7));
    for (final (f, st, t60) in const [(165.0, 0.9, 0.09), (298.0, 0.8, 0.07), (520.0, 0.5, 0.05), (870.0, 0.3, 0.03)]) {
      mode(p, f * (0.98 + 0.04 * z.naechste()), a * st * 0.5, t60, ab: _n(ab));
    }
  }
  return _fern(p, dumpf: 1700, raum: _hof(), hall: 0.6, nach: 1.0);
}

/// Der Heizkörper arbeitet: ein Schlag im Rohr, dann tickt er nach.
Bus _heizung(KlangZufall z, int v) {
  final p = Float64List(_n(3.4));
  void rohr(double ab, double a) {
    for (final (f, st, t60) in const [(318.0, 0.8, 0.30), (655.0, 0.7, 0.22), (1240.0, 0.45, 0.13), (2070.0, 0.3, 0.08)]) {
      mode(p, f * (v == 1 ? 1 : 0.86), a * st * 0.4, t60, ab: _n(ab), phase: 1);
    }
    _stoss(p, z, ab, 0.3 * a, 0.003, Filter.band(1800, q: 0.8));
  }

  rohr(0.02, 1);
  if (v == 2) rohr(0.31, 0.6);
  var t = 0.7, d = 0.16;
  while (t < 3.1) {
    rohr(t, 0.10 + 0.14 * z.naechste());
    t += d * (0.7 + 0.6 * z.naechste());
    d *= 1.22;
  }
  return _fern(p, dumpf: 2600, raum: _haus(), hall: 0.4, nach: 0.6);
}

/// Ein Wagen fährt draußen vorbei und nimmt sein Licht mit.
Bus _auto(KlangZufall z, int v) {
  final dauer = v == 1 ? 7.0 : 5.5;
  final p = Float64List(_n(dauer));
  final reifen = Filter.band(850, q: 0.5), dumpf = Filter.tief(260), dumpf2 = Filter.tief(420);
  final r = RosaRauschen(z);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length, x = (u - 0.48) * 5.2;
    // Vorbeifahrt: Nähe als Glocke, der Motor sinkt dabei um eine kleine Terz.
    final nah = 1 / (1 + x * x), dopp = 1 - 0.09 * x / math.sqrt(1 + x * x);
    ph += (v == 1 ? 62 : 78) * dopp / musikRate;
    final motor = math.sin(zweiPi * ph) + 0.6 * math.sin(zweiPi * 2 * ph + 0.4) + 0.35 * math.sin(zweiPi * 3 * ph) + 0.2 * math.sin(zweiPi * 5 * ph);
    final w = r.schritt();
    p[i] = nah * (0.55 * nah * reifen.schritt(w) + 0.9 * dumpf.schritt(w) + 0.16 * dumpf2.schritt(motor)) * weich(u / 0.15) * weich((1 - u) / 0.15);
  }
  return _fern(p, dumpf: 1300, raum: _hof(), hall: 0.3, nach: 0.6);
}

/// Die letzte Straßenbahn klingelt an der Ecke und rumpelt weiter.
Bus _bahn(KlangZufall z, int v) {
  final p = Float64List(_n(5.0));
  for (final ab in const [0.05, 0.42]) {
    for (final (r, a, t60) in const [(1.0, 0.8, 1.1), (1.008, 0.4, 1.0), (2.41, 0.5, 0.6), (3.9, 0.25, 0.35)]) {
      mode(p, 1180 * r, a * 0.22, t60, ab: _n(ab));
    }
  }
  final r = RosaRauschen(z), tief = Filter.tief(190), roll = Wanderer(z, 9);
  for (var i = 0; i < p.length; i++) {
    final u = i / p.length;
    p[i] += tief.schritt(r.schritt()) * (0.7 + 0.5 * roll.schritt()) * 0.9 * math.pow(math.sin(math.pi * u), 1.4);
  }
  for (var k = 0; k < 6; k++) {
    mode(p, 96, 0.25 * math.sin(math.pi * (k + 1) / 7), 0.12, ab: _n(1.2 + 0.52 * k));
    mode(p, 96, 0.18 * math.sin(math.pi * (k + 1) / 7), 0.12, ab: _n(1.32 + 0.52 * k));
  }
  return _fern(p, dumpf: 1800, raum: _hof(), hall: 0.6, nach: 1.0);
}

/// Die Lokomotive pfeift vor einem Übergang: Akkord der Dampfpfeife.
Bus _pfiff(KlangZufall z, int v) {
  final toene = v == 1 ? const [(0.05, 1.3), (1.75, 1.9)] : const [(0.05, 0.4), (0.7, 0.4), (1.35, 1.8)];
  final p = Float64List(_n(4.2));
  final zisch = Filter.band(2100, q: 0.7);
  for (final (ab, dauer) in toene) {
    final i0 = _n(ab), n = _n(dauer);
    final ph = Float64List(4);
    const f = [311.1, 370.0, 440.0, 622.3];
    const a = [0.8, 0.9, 0.7, 0.3];
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final u = i / n, s = i / musikRate;
      // Der Dampf steigt an und fällt am Ende ab.
      final biege = 0.94 + 0.06 * weich(s / 0.18) - 0.07 * weich((s - dauer + 0.25) / 0.25);
      final h = weich(s / 0.09) * weich((1 - u) * dauer / 0.2);
      var x = 0.0;
      for (var k = 0; k < 4; k++) {
        ph[k] += zweiPi * f[k] * biege * (1 + 0.003 * math.sin(zweiPi * (5 + k) * s)) / musikRate;
        x += a[k] * (math.sin(ph[k]) + 0.25 * math.sin(2 * ph[k]) + 0.12 * math.sin(3 * ph[k]));
      }
      p[i0 + i] += h * (0.3 * x + 0.5 * zisch.schritt(z.rauschen()));
    }
  }
  return _fern(p, dumpf: 1500, raum: Raum.neu(2.6, vor: 0.07, dumpf: 0.7, samen: 923), hall: 1.0, nach: 2.0);
}

/// Der Wagen poltert über eine Weiche.
Bus _weiche(KlangZufall z, int v) {
  final p = Float64List(_n(2.6));
  final takt = v == 1 ? 0.36 : 0.30;
  for (var k = 0; k < 5; k++) {
    for (final (nach, a) in const [(0.0, 1.0), (0.105, 0.75)]) {
      final ab = 0.03 + k * takt + nach + 0.006 * z.naechste(), g = a * (k == 2 ? 1 : 0.6 + 0.2 * z.naechste());
      _stoss(p, z, ab, 0.5 * g, 0.012, Filter.band(420, q: 0.6));
      for (final (f, st, t60) in const [(68.0, 1.0, 0.13), (131.0, 0.7, 0.09), (870.0, 0.16, 0.05), (1630.0, 0.12, 0.04)]) {
        mode(p, f, g * st * 0.45, t60, ab: _n(ab));
      }
    }
  }
  return _fern(p, dumpf: 2200, raum: _haus(), hall: 0.35, nach: 0.5);
}

/// Klangstäbe an der Laube, vom Wind gestreift.
Bus _windspiel(KlangZufall z, int v) {
  const stab = [880.0, 987.8, 1174.7, 1318.5, 1568.0];
  final p = Float64List(_n(4.6));
  var t = 0.03;
  for (var k = 0; k < (v == 1 ? 9 : 13); k++) {
    final f = stab[(z.naechste() * 5).floor() % 5] * (v == 1 ? 1 : 0.749), a = 0.2 + 0.8 * z.naechste();
    for (final (r, st, t60) in const [(1.0, 0.8, 1.8), (2.756, 0.35, 0.7), (5.404, 0.12, 0.25)]) {
      mode(p, f * r, a * st * 0.22, t60, ab: _n(t));
    }
    t += 0.05 + 0.5 * math.pow(z.naechste(), 1.6);
    if (t > 3.2) break;
  }
  return _fern(p, dumpf: 5200, raum: _hof(), hall: 0.35, nach: 1.0);
}

/// Ein Kamel beschwert sich.
Bus _kamel(KlangZufall z, int v) {
  final dauer = v == 1 ? 1.7 : 1.1;
  final p = Float64List(_n(dauer + 0.1));
  final f1 = Filter.band(390, q: 3), f2 = Filter.band(820, q: 4), f3 = Filter.band(2100, q: 3);
  final wackel = Wanderer(z, 7);
  var ph = 0.0;
  final n = _n(dauer);
  for (var i = 0; i < n; i++) {
    final u = i / n;
    final f = (v == 1 ? 92 : 118) * (1 + 0.35 * math.sin(math.pi * math.pow(u, 0.7)) + 0.10 * wackel.schritt());
    ph += f * (1 + 0.10 * z.rauschen()) / musikRate;
    final saege = 2 * (ph - ph.floorToDouble()) - 1;
    // Das Gurgeln: rasches Flattern im Rachen.
    final gurgel = 0.6 + 0.4 * math.sin(zweiPi * (17 + 6 * u) * i / musikRate);
    p[i] = weich(u / 0.1) * weich((1 - u) / 0.3) * gurgel * (f1.schritt(saege) + 0.7 * f2.schritt(saege) + 0.2 * f3.schritt(saege + 0.4 * z.rauschen()));
  }
  return _fern(p, dumpf: 1700, raum: _hof(), hall: 0.3, nach: 0.7);
}

/// Oben auf dem Bahndamm rollt ein Güterzug vorbei, Achse um Achse.
Bus _gueterzug(KlangZufall z, int v) {
  final dauer = v == 1 ? 9.0 : 7.0, takt = v == 1 ? 0.64 : 0.52;
  final p = Float64List(_n(dauer));
  double nah(double t) => math.pow(math.sin(math.pi * klemme(t / dauer, 0, 1)), 1.6).toDouble();
  final r = RosaRauschen(z), tief = Filter.tief(170), mitte = Filter.band(520, q: 0.6), roll = Wanderer(z, 6), last = Wanderer(z, 1.7);
  final quietsch = Wanderer(z, 2.3);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final a = nah(i / musikRate), w = r.schritt();
    // Ein Bremsklotz singt leise mit, ganz oben und nie gleich.
    ph += zweiPi * (2150 + 60 * quietsch.schritt()) / musikRate;
    p[i] = a * (1.1 * tief.schritt(w) * (0.8 + 0.3 * roll.schritt()) + 0.35 * a * mitte.schritt(w) * (0.8 + 0.4 * last.schritt()) + 0.010 * a * math.max(0, quietsch.schritt()) * math.sin(ph));
  }
  // Je Wagen zwei Achsen kurz nacheinander über den Schienenstoß.
  for (var t = 0.4; t < dauer - 0.5; t += takt * (0.98 + 0.04 * z.naechste())) {
    for (final (nach, st) in const [(0.0, 1.0), (0.115, 0.8)]) {
      final a = nah(t + nach) * st * (0.85 + 0.3 * z.naechste());
      _stoss(p, z, t + nach, 0.32 * a, 0.014, Filter.band(360, q: 0.6));
      for (final (f, g, t60) in const [(61.0, 1.0, 0.16), (112.0, 0.7, 0.10), (640.0, 0.10, 0.05), (1310.0, 0.07, 0.04)]) {
        mode(p, f, a * g * 0.30, t60, ab: _n(t + nach));
      }
    }
  }
  return _fern(p, dumpf: 1500, raum: _hof(), hall: 0.5, nach: 1.0);
}

/// Vor dem Hurrikan läuft die Dünung hoch auf: Eine Welle bricht am Strand und zieht sich zurück.
Bus _brandung(KlangZufall z, int v) {
  final dauer = v == 1 ? 9.0 : 7.6, bruch = v == 1 ? 2.2 : 1.7;
  final p = Float64List(_n(dauer));
  final r = RosaRauschen(z), tief = Filter.tief(210), mitte = Filter.band(760, q: 0.45), hell = Filter.band(2600, q: 0.5), kies = Filter.band(3900, q: 0.7);
  final unruhe = Wanderer(z, 5), perlen = Wanderer(z, 34);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate, d = t - bruch, w = r.schritt(), n = z.rauschen();
    // Anlauf: ein Grollen, das wächst. Bruch: erst tief, dann hell. Rücklauf: Schaum zischt über den Sand.
    double huelle(double anstieg, double tau) => d < 0 ? 0.30 * math.exp(d / (anstieg * 1.6)) : (0.30 + 0.70 * weich(d / anstieg)) * math.exp(-math.max(0, d - anstieg) / tau);
    final zurueck = weich((d - 0.9) / 1.6) * weich((dauer - t) / 2.6);
    p[i] = (1.5 * tief.schritt(w) * huelle(0.45, 1.5) * (0.9 + 0.2 * unruhe.schritt()) +
            0.9 * mitte.schritt(w) * huelle(0.28, 1.15) +
            0.16 * hell.schritt(n) * huelle(0.20, 0.8) +
            0.045 * kies.schritt(n) * zurueck * (0.7 + 0.6 * perlen.schritt().abs())) *
        weich(t / 0.8) *
        weich((dauer - t) / 1.2);
  }
  return _fern(p, dumpf: 3200, raum: _hof(), hall: 0.35, nach: 1.0);
}

/// Eine Bö fährt in die Palmen, die trockenen Wedel schlagen aneinander.
Bus _palme(KlangZufall z, int v) {
  final dauer = v == 1 ? 4.2 : 5.6;
  final p = Float64List(_n(dauer));
  double boe(double t) {
    final u = klemme(t / dauer, 0, 1);
    return v == 1 ? math.pow(math.sin(math.pi * math.pow(u, 0.8)), 1.5).toDouble() : 0.75 * math.exp(-math.pow((u - 0.28) / 0.13, 2)) + math.exp(-math.pow((u - 0.66) / 0.15, 2));
  }

  final r = RosaRauschen(z), wind = Filter.band(480, q: 0.5), blatt = Filter.band(2300, q: 0.5);
  final wackel = Wanderer(z, 11);
  for (var i = 0; i < p.length; i++) {
    final a = boe(i / musikRate);
    p[i] = a * (0.55 * wind.schritt(r.schritt()) + 0.05 * a * blatt.schritt(z.rauschen()) * (1 + 0.8 * wackel.schritt()));
  }
  var t = 0.1;
  while (t < dauer - 0.1) {
    final a = boe(t);
    if (z.naechste() < a) _stoss(p, z, t, 0.55 * a * (0.3 + 0.7 * z.naechste()), 0.0025 + 0.005 * z.naechste(), Filter.band(1500 + 2600 * z.naechste(), q: 1.1));
    t += 0.004 + 0.022 * z.naechste();
  }
  return _fern(p, dumpf: 4200, raum: _hof(), hall: 0.25, nach: 0.7);
}

/// Die vereisten Abspannseile des Sendemasts singen im Wind. Reißt Eis ab,
/// läuft der Schlag das Seil hinunter: hohe Töne zuerst, tiefe hinterher.
Bus _seil(KlangZufall z, int v) {
  final dauer = v == 1 ? 6.4 : 5.0;
  final p = Float64List(_n(dauer));
  final toene = v == 1 ? const [(146.8, 0.9), (220.6, 0.6), (293.1, 0.35), (441.7, 0.16)] : const [(110.2, 0.9), (165.1, 0.7), (247.4, 0.3), (330.9, 0.18)];
  for (final (f, a) in toene) {
    final zug = Wanderer(z, 0.8), kraft = Wanderer(z, 1.3);
    var ph = 0.0;
    for (var i = 0; i < p.length; i++) {
      final u = i / p.length;
      ph += zweiPi * f * (1 + 0.012 * zug.schritt()) / musikRate;
      p[i] += 0.16 * a * math.pow(math.sin(math.pi * u), 1.3) * (0.55 + 0.45 * kraft.schritt()) * (math.sin(ph) + 0.22 * math.sin(2 * ph) + 0.1 * math.sin(3 * ph));
    }
  }
  final r = RosaRauschen(z), luft = Filter.band(900, q: 0.6);
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.10 * luft.schritt(r.schritt()) * math.pow(math.sin(math.pi * i / p.length), 1.5);
  }
  for (final (ab, a) in v == 1 ? const [(2.7, 1.0), (2.98, 0.35)] : const [(1.1, 0.7), (3.0, 1.0), (3.26, 0.4)]) {
    final i0 = _n(ab), n = math.min(p.length - i0, _n(0.7));
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final s = i / musikRate;
      ph += zweiPi * (170 + 3300 * math.exp(-s / 0.030) + 520 * math.exp(-s / 0.16)) / musikRate;
      p[i0 + i] += 0.24 * a * math.min(1, i / 30) * math.exp(-s / 0.12) * (math.sin(ph) + 0.3 * math.sin(2.01 * ph));
    }
  }
  return _fern(p, dumpf: 3000, raum: _hof(), hall: 0.7, nach: 1.6);
}

/// Eiszapfen brechen vom Mast und zerspringen unten auf dem Hof.
Bus _eis(KlangZufall z, int v) {
  final p = Float64List(_n(2.4));
  void splitter(double ab, double a, int zahl, double streu) {
    _stoss(p, z, ab, 0.5 * a, 0.004, Filter.band(2400, q: 0.7));
    mode(p, 260, 0.07 * a, 0.04, ab: _n(ab));
    var t = ab;
    for (var k = 0; k < zahl; k++) {
      final f = 1900 + 4200 * z.naechste(), g = a * math.pow(1 - k / (zahl + 4), 1.4) * (0.35 + 0.65 * z.naechste());
      mode(p, f, 0.20 * g, 0.05 + 0.13 * z.naechste(), ab: _n(t));
      mode(p, f * 1.47, 0.09 * g, 0.04 + 0.05 * z.naechste(), ab: _n(t));
      t += streu * (0.15 + 1.7 * z.naechste()) * (1 + k * 0.10);
    }
  }

  // Der Bruch oben am Mast, dann der Fall, dann der Aufschlag.
  _stoss(p, z, 0.02, 0.35, 0.003, Filter.band(3100, q: 1.2));
  mode(p, 3350, 0.10, 0.05, ab: _n(0.02));
  splitter(v == 1 ? 0.62 : 0.55, 1, v == 1 ? 20 : 13, 0.022);
  if (v == 2) splitter(1.05, 0.55, 9, 0.028);
  return _fern(p, dumpf: 5200, raum: _hof(), hall: 0.45, nach: 1.2);
}

/// Der Kirchturm hinter der Domgasse: ein Viertel, oder ein paar Stunden. Die
/// Glocke hat einen Sprung, den außer dem Küster niemand hört.
Bus _turm(KlangZufall z, int v) {
  final schlaege = v == 1 ? const [(0.05, 1.0), (1.35, 0.84)] : const [(0.05, 0.84), (2.1, 0.84), (4.15, 0.84)];
  final p = Float64List(_n(v == 1 ? 6.4 : 9.0));
  for (final (ab, um) in schlaege) {
    for (final (r, a, t60) in const [(0.5, 0.5, 4.2), (1.0, 0.8, 3.4), (1.19, 0.5, 2.6), (1.5, 0.35, 2.0), (2.0, 0.45, 1.8), (2.67, 0.2, 1.1), (3.01, 0.15, 0.8)]) {
      mode(p, 330 * um * r * (1 + 0.001 * z.rauschen()), 0.2 * a, t60, ab: _n(ab));
      mode(p, 331.4 * um * r, 0.08 * a, t60 * 0.9, ab: _n(ab));
    }
    _stoss(p, z, ab, 0.10, 0.02, Filter.band(900, q: 0.8));
  }
  return _fern(p, dumpf: 1500, raum: _hof(), hall: 1.0, nach: 1.8);
}

/// Unten im Hof ruft ein Pfau. Es klingt, als hätte sich eine Katze an einer Trompete versucht.
Bus _pfau(KlangZufall z, int v) {
  final rufe = v == 1 ? const [(0.05, 0.62, 1.0), (0.95, 0.70, 0.9)] : const [(0.05, 0.78, 1.0)];
  final p = Float64List(_n(2.0));
  for (final (ab, lang, a) in rufe) {
    final f1 = Filter.band(1050, q: 2.2), f2 = Filter.band(2100, q: 2.8), f3 = Filter.band(3300, q: 3), i0 = _n(ab), n = _n(lang);
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final u = i / n;
      // „Mi“ springt hinauf, „jau“ rutscht wieder herunter.
      final f = u < 0.28 ? 430 + 470 * weich(u / 0.28) : 900 - 380 * math.pow((u - 0.28) / 0.72, 1.3);
      ph += f * (1 + 0.012 * math.sin(zweiPi * 31 * i / musikRate) + 0.02 * z.rauschen()) / musikRate;
      final s = 2 * (ph - ph.floorToDouble()) - 1 + 0.12 * z.rauschen();
      p[i0 + i] += a * weich(u / 0.06) * weich((1 - u) / 0.3) * (f1.schritt(s) + 0.8 * f2.schritt(s) + 0.35 * f3.schritt(s));
    }
  }
  return _fern(p, dumpf: 2600, raum: _hof(), hall: 0.7, nach: 1.6);
}

/// Unten am Wasser stößt eine Gondel gegen ihren Pfahl, und jemand ruft um die Ecke, bevor er kommt: Das machen sie hier so.
Bus _gondel(KlangZufall z, int v) {
  final p = Float64List(_n(3.4));
  for (final (ab, a) in v == 1 ? const [(0.05, 1.0), (0.42, 0.5), (1.9, 0.6)] : const [(0.05, 0.7)]) {
    for (final (f, m, t60) in const [(92.0, 0.9, 0.30), (171.0, 0.5, 0.2), (288.0, 0.28, 0.1)]) {
      mode(p, f * (1 + 0.04 * z.rauschen()), 0.5 * a * m, t60, ab: _n(ab));
    }
    _stoss(p, z, ab + 0.1, 0.05 * a, 0.13, Filter.band(600, q: 0.8));
  }
  if (v == 2) {
    // „Oè!“
    final f1 = Filter.band(520, q: 2.5), f2 = Filter.band(980, q: 3), n = _n(1.15), i0 = _n(1.2);
    var ph = 0.0;
    for (var i = 0; i < n; i++) {
      final u = i / n, f = u < 0.35 ? 165 + 60 * weich(u / 0.35) : 225 - 45 * (u - 0.35) / 0.65;
      ph += f * (1 + 0.01 * math.sin(zweiPi * 5.4 * i / musikRate)) / musikRate;
      final s = 2 * (ph - ph.floorToDouble()) - 1;
      p[i0 + i] += 0.5 * weich(u / 0.08) * weich((1 - u) / 0.35) * (f1.schritt(s) + (0.4 + 0.5 * weich((u - 0.35) / 0.1)) * f2.schritt(s));
    }
  }
  return _fern(p, dumpf: 1300, raum: _hof(), hall: 0.9, nach: 1.7);
}
