import 'dart:math' as math;
import 'dart:typed_data';

import '../namen.dart';
import '../zufall.dart';
import 'grund.dart';
import 'instrumente.dart' show celesta, filzklavier, spieluhr;
import 'pult.dart';

/// Geräusche für vorgelesene Szenen: Der Erzähler sagt „Dann gibt es einen
/// Ruck“, und es gibt einen. Wann sie fallen, steht in
/// `assets/klang/stimme/einsaetze.json` (werkstatt/einsaetze.py).
Bus szenenKlang(String name) {
  final (klang, pegel) = _katalog[name]!;
  return klang(KlangZufall(8100 + 41 * szenenNamen.toList().indexOf(name)))
    ..obertoene()
    ..pegele(pegel, decke: 0.85);
}

/// Erzeuger und Lautheit (LUFS über 400 ms).
final Map<String, (Bus Function(KlangZufall z), double)> _katalog = {
  'szene_flackern': (_flackern, -23),
  'szene_quietschen': (_quietschen, -23),
  'szene_ruck': (_ruck, -17),
  'szene_poltern': (_poltern, -19),
  'szene_steintuer': (_steintuer, -20),
  'szene_funk': (_funk, -23),
  'szene_sandsturm': (_sandsturm, -20),
  'szene_beifall': (_beifall, -20),
  'szene_wind': (_wind, -23),
  'szene_klimpern': (_klimpern, -24),
  'szene_nadeln': (_nadeln, -28),
  'szene_kuckuck': (_kuckuck, -22),
  'szene_klingel': (_klingel, -22),
  'szene_gong': (_gong, -19),
  'szene_glas': (_glas, -24),
  'szene_schere': (_schere, -25),
  'szene_klick': (_klick, -23),
  'szene_klirren': (_klirren, -25),
  'szene_gesang': (_gesang, -22),
  'szene_gesang_hoch': (_gesangHoch, -21),
  'szene_tischglocke': (_tischglocke, -21),
  'szene_lerche': (_lerche, -23),
  'szene_geist': (_geist, -19),
  'szene_handy': (_handy, -24),
  'szene_piep': (_piep, -23),
  'szene_kuechenlied': (_kuechenlied, -25),
  'szene_tropfen': (_tropfen, -25),
  'szene_pausenzeichen': (_pausenzeichen, -24),
  'szene_pausenband': (_pausenband, -24),
  'szene_kessel': (_kessel, -27),
  'szene_schwer': (_schwer, -20),
  'szene_tram': (_tram, -25),
  'szene_ruder': (_ruder, -25),
  'szene_hufe': (_hufe, -23),
  'szene_ofen': (_ofen, -26),
  'szene_motor': (_motor, -24),
  'szene_pfeifen': (_pfeifen, -25),
  'szene_schirm': (_schirm, -20),
  'szene_sand': (_sand, -29),
  'szene_ruehren': (_ruehren, -25),
  'szene_regen': (_regen, -25),
  'szene_fluegel': (_fluegel, -23),
  'szene_schneeschritte': (_schneeschritte, -23),
};

int _n(double s) => (s * musikRate).round();

Bus _raum(Float64List p, {required Raum raum, double hall = 0.3, double nach = 1.0}) {
  final hoch = Filter.hoch(38);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(p[i]);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.001, aus: 0.03);
  final b = Bus(p.length + _n(nach), ring: false)..mische(q, 0);
  b.addiere(raum.hall(b), hall);
  b.blende(ein: 0.001, aus: nach * 0.7);
  return b;
}

void _stoss(Float64List p, KlangZufall z, double ab, double a, double tau, Filter f) {
  final i0 = _n(ab), n = math.min(p.length - i0, _n(tau * 7));
  for (var i = 0; i < n; i++) {
    p[i0 + i] += f.schritt(z.rauschen()) * a * math.min(1, i / 16) * math.exp(-i / (tau * musikRate));
  }
}

void _moden(Float64List p, KlangZufall z, double ab, double a, List<(double, double, double)> koerper) {
  for (final (f, g, t60) in koerper) {
    mode(p, f * (0.98 + 0.04 * z.naechste()), a * g, t60, ab: _n(ab), phase: 0.4 * z.naechste());
  }
}

/// Der Strom setzt aus und kommt wieder: Lampen brummen, knistern, stottern.
Bus _flackern(KlangZufall z) {
  const an = [(0.02, 0.10), (0.19, 0.06), (0.33, 0.22), (0.62, 0.05), (0.71, 0.09), (0.94, 0.04), (1.05, 0.62)];
  final p = Float64List(_n(1.9));
  final knister = Filter.band(4200, q: 0.8);
  for (final (ab, dauer) in an) {
    final i0 = _n(ab), n = _n(dauer);
    var ph = 0.0;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      ph += zweiPi * 100 / musikRate;
      final h = weich(s / 0.004) * weich((dauer - s) / 0.02) * (0.7 + 0.5 * math.exp(-s / 0.05));
      // Netzbrummen mit vielen Obertönen, wie eine alte Röhre.
      var x = 0.0;
      for (final (k, a) in const [(1, 0.5), (2, 0.55), (3, 0.3), (5, 0.24), (7, 0.18), (11, 0.1), (17, 0.06)]) {
        x += a * math.sin(k * ph + 0.7 * k);
      }
      p[i0 + i] += 0.30 * h * x + 0.10 * h * knister.schritt(z.rauschen()) * (z.naechste() < 0.02 ? 6 : 1);
    }
    _stoss(p, z, ab, 0.5, 0.002, Filter.band(2600, q: 0.7));
    _moden(p, z, ab, 0.16, const [(1450, 1, 0.03), (3300, 0.7, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.006, dumpf: 0.5, samen: 931), hall: 0.18, nach: 0.4);
}

/// Die Eisentür in der Angel: ein Quietschen, das sich hochschraubt wie eine Katze.
Bus _quietschen(KlangZufall z) {
  const dauer = 1.75;
  final p = Float64List(_n(dauer + 0.05));
  final f1 = Filter.band(1350, q: 3.5), f2 = Filter.band(2700, q: 4), f3 = Filter.band(4300, q: 3);
  final zittern = Wanderer(z, 13);
  var ph = 0.0, ruck = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer);
    // Miau: hinauf, halten, hinunter.
    final f = 560 + 520 * weich(u / 0.35) - 330 * weich((u - 0.62) / 0.38) + 26 * zittern.schritt();
    ph += f / musikRate;
    ruck += (28 + 42 * u) / musikRate;
    final saege = 2 * (ph - ph.floorToDouble()) - 1;
    final haften = 0.45 + 0.55 * math.pow(1 - (ruck - ruck.floorToDouble()), 2);
    final h = weich(u / 0.08) * weich((1 - u) / 0.22) * (0.65 + 0.35 * math.sin(math.pi * u));
    final x = saege * haften + 0.05 * z.rauschen();
    p[i] = h * (0.22 * x + 0.8 * f1.schritt(x) + 0.5 * f2.schritt(x) + 0.25 * f3.schritt(x));
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.45, nach: 1.8);
}

/// Der Zug bleibt mit einem Ruck stehen: Puffer schlagen aufeinander, Wagen
/// für Wagen, und im Speisewagen klirren die Gläser.
Bus _ruck(KlangZufall z) {
  final p = Float64List(_n(2.6));
  var a = 1.0;
  for (final ab in const [0.01, 0.17, 0.31, 0.46]) {
    _stoss(p, z, ab, 0.9 * a, 0.018, Filter.tief(500));
    _moden(p, z, ab, 0.55 * a, const [(46, 1, 0.35), (73, 0.8, 0.26), (118, 0.5, 0.18), (236, 0.25, 0.12)]);
    _moden(p, z, ab + 0.004, 0.16 * a, const [(523, 1, 0.30), (871, 0.8, 0.24), (1390, 0.6, 0.18), (2240, 0.4, 0.12)]);
    a *= 0.55;
  }
  for (var t = 0.10; t < 1.7; t += 0.02 + 0.09 * z.naechste()) {
    final g = math.exp(-t / 0.55) * (0.3 + 0.7 * z.naechste());
    final f = 2600 + 2900 * z.naechste();
    mode(p, f, 0.10 * g, 0.09 + 0.12 * z.naechste(), ab: _n(t));
    mode(p, f * 1.62, 0.05 * g, 0.06, ab: _n(t));
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.008, dumpf: 0.6, samen: 932), hall: 0.25, nach: 0.8);
}

/// Hinter der Wand fällt etwas Schweres zu Boden, dann noch etwas Kleines.
Bus _poltern(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (ab, a) in const [(0.01, 1.0), (0.21, 0.45), (0.29, 0.3), (0.62, 0.16)]) {
    _stoss(p, z, ab, 0.8 * a, 0.022, Filter.tief(260));
    _moden(p, z, ab, 0.7 * a, const [(54, 1, 0.24), (88, 0.9, 0.17), (143, 0.5, 0.11), (270, 0.2, 0.06)]);
  }
  final wand = Filter.tief(620);
  for (var i = 0; i < p.length; i++) {
    p[i] = wand.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.012, dumpf: 0.8, samen: 933), hall: 0.35, nach: 0.7);
}

/// Alle stemmen sich gegen die Steintür: Stein mahlt auf Stein, dann steht sie.
Bus _steintuer(KlangZufall z) {
  const dauer = 2.6;
  final p = Float64List(_n(dauer + 0.7));
  final r = RosaRauschen(z), tief = Filter.tief(130), mahl = Filter.band(420, q: 0.7), koernig = Filter.band(1500, q: 0.6);
  final kraft = Wanderer(z, 3.2), rauh = Wanderer(z, 45);
  var ruck = 0.0;
  for (var i = 0; i < _n(dauer); i++) {
    final u = i / _n(dauer), w = r.schritt();
    // Haften und Gleiten: anfangs in Rucken, dann rutscht sie.
    ruck += (9 + 17 * u + 3 * kraft.schritt()) / musikRate;
    final zahn = ruck - ruck.floorToDouble(), haft = math.exp(-zahn * (3.2 - 2.2 * u));
    final h = weich(u / 0.10) * weich((1 - u) / 0.07) * (0.75 + 0.35 * kraft.schritt());
    p[i] = h * haft * (1.5 * tief.schritt(w) + 1.1 * mahl.schritt(w) + 0.35 * koernig.schritt(w) * (0.6 + 0.8 * rauh.schritt().abs()));
  }
  _stoss(p, z, dauer - 0.06, 0.9, 0.03, Filter.tief(300));
  _moden(p, z, dauer - 0.06, 0.6, const [(43, 1, 0.5), (69, 0.8, 0.36), (107, 0.4, 0.22)]);
  for (var t = dauer; t < dauer + 0.55; t += 0.01 + 0.05 * z.naechste()) {
    mode(p, 1500 + 3000 * z.naechste(), 0.05 * z.naechste(), 0.012, ab: _n(t));
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.35, nach: 2.0);
}

/// Das Funkgerät im Zelt: Rauschen bricht auf, ein Pfeifen sucht die Frequenz.
Bus _funk(KlangZufall z) {
  const dauer = 2.3;
  final p = Float64List(_n(dauer));
  final hoch = Filter.hoch(420), tief = Filter.tief(2700, q: 1.1), schwund = Wanderer(z, 4), drift = Wanderer(z, 2.2);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = s / dauer;
    final f = 1500 - 900 * weich((u - 0.12) / 0.35) + 420 * weich((u - 0.55) / 0.3) + 60 * drift.schritt();
    ph += zweiPi * f / musikRate;
    final pfeif = 0.22 * weich((u - 0.10) / 0.08) * weich((0.86 - u) / 0.2) * math.sin(ph);
    var x = 0.34 * z.rauschen() * (0.65 + 0.5 * schwund.schritt()) + pfeif;
    if (z.naechste() < 0.0011) x += 2.6 * z.rauschen();
    x = tief.schritt(hoch.schritt(x));
    // Der kleine Lautsprecher übersteuert.
    p[i] = math.atan(2.4 * x) * weich(s / 0.006) * (s > dauer - 0.16 ? 0.25 + 0.75 * weich((dauer - 0.10 - s) / 0.05) : 1) * weich((dauer - s) / 0.01);
  }
  _stoss(p, z, 0.0, 0.6, 0.003, Filter.band(1700, q: 0.7));
  _stoss(p, z, dauer - 0.05, 0.5, 0.003, Filter.band(1700, q: 0.7));
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.7, samen: 934), hall: 0.12, nach: 0.25);
}

/// Der Sandsturm fällt über das Lager: eine Wand aus Wind, Sand prasselt auf
/// die Zeltbahn, und die Bahn schlägt.
Bus _sandsturm(KlangZufall z) {
  const dauer = 5.6;
  final p = Float64List(_n(dauer));
  double wucht(double t) => weich(t / 1.5) * weich((dauer - t) / 2.6);
  final r = RosaRauschen(z), tief = Filter.tief(240), heul = Filter.band(520, q: 2.2), heul2 = Filter.band(760, q: 2.8), sand = Filter.band(4300, q: 0.6);
  final boe = Wanderer(z, 1.4), boe2 = Wanderer(z, 0.9), prassel = Wanderer(z, 60);
  for (var i = 0; i < p.length; i++) {
    final h = wucht(i / musikRate), w = r.schritt();
    p[i] = h * (1.0 * tief.schritt(w) + 1.5 * heul.schritt(w) * (0.55 + 0.45 * boe.schritt()) + 1.1 * heul2.schritt(w) * (0.5 + 0.5 * boe2.schritt()) + 0.17 * h * sand.schritt(z.rauschen()) * (0.6 + 0.9 * prassel.schritt().abs()));
  }
  for (var t = 0.7; t < dauer - 1.2; t += 0.09 + 0.12 * z.naechste()) {
    final a = wucht(t) * (0.3 + 0.7 * z.naechste());
    _stoss(p, z, t, 0.5 * a, 0.016, Filter.band(190, q: 0.7));
    _stoss(p, z, t + 0.004, 0.16 * a, 0.007, Filter.band(1100, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.8, samen: 935), hall: 0.15, nach: 0.5);
}

/// Beifall im Raum: vierzehn Paar Hände, jedes mit eigenem Takt und eigener
/// Höhe. Erst zögert einer, dann klatschen alle, am Ende hören sie nacheinander auf.
Bus _beifall(KlangZufall z) {
  const dauer = 4.4;
  final b = Bus(_n(dauer + 0.2), ring: false);
  for (var wer = 0; wer < 14; wer++) {
    final p = Float64List(_n(dauer + 0.1));
    final takt = 0.19 + 0.10 * z.naechste(), hoehe = 850 + 1300 * z.naechste(), nah = 0.35 + 0.65 * z.naechste();
    final ende = dauer - 1.7 * z.naechste();
    for (var t = wer == 0 ? 0.01 : 0.10 + 0.55 * z.naechste(); t < ende; t += takt * (0.9 + 0.2 * z.naechste())) {
      final a = nah * (0.7 + 0.3 * z.naechste()) * weich((ende - t) / 0.9);
      _stoss(p, z, t, 1.5 * a, 0.0045, Filter.band(hoehe * (0.93 + 0.14 * z.naechste()), q: 1.3));
      _stoss(p, z, t + 0.0012, 0.5 * a, 0.0016, Filter.band(3600, q: 0.6));
    }
    b.mische(Probe.mono(p), 0, lage: -0.8 + 1.6 * wer / 13);
  }
  final r = Raum.neu(0.9, vor: 0.010, dumpf: 0.55, samen: 936);
  b.addiere(r.hall(b), 0.4);
  b.blende(ein: 0.001, aus: 0.5);
  return b;
}

/// „Bei Westwind singt das Schloss“: Wind in Schächten, zwei hohle Töne, die
/// steigen und fallen.
Bus _wind(KlangZufall z) {
  const dauer = 4.6;
  final p = Float64List(_n(dauer));
  final r = RosaRauschen(z), tief = Filter.tief(300);
  final boe = Wanderer(z, 0.8), zittern = Wanderer(z, 5);
  // Schwingende Säulen: schmale Bänder, deren Mitte mit der Böe wandert.
  final y = [0.0, 0.0, 0.0, 0.0];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = s / dauer;
    final kraft = weich(u / 0.35) * weich((1 - u) / 0.45) * (0.8 + 0.3 * boe.schritt());
    final w = r.schritt();
    var x = 0.55 * tief.schritt(w) * kraft;
    for (var k = 0; k < 2; k++) {
      final f = (k == 0 ? 392 : 587) * (0.80 + 0.26 * kraft + 0.012 * zittern.schritt());
      final c = 2 * 0.9986 * math.cos(zweiPi * f / musikRate);
      final neu = c * y[2 * k] - 0.9986 * 0.9986 * y[2 * k + 1] + w * 0.020;
      y[2 * k + 1] = y[2 * k];
      y[2 * k] = neu;
      x += (k == 0 ? 0.5 : 0.28) * neu * kraft * kraft;
    }
    p[i] = x;
  }
  return _raum(p, raum: Raum.gewoelbe(), hall: 0.5, nach: 1.6);
}

/// Ein Taler fällt in die Blechdose, springt und kreiselt aus.
Bus _klimpern(KlangZufall z) {
  final p = Float64List(_n(1.6));
  void klang(double t, double a) {
    _moden(p, z, t, 0.30 * a, const [(3120, 1, 0.22), (5040, 0.8, 0.16), (7230, 0.5, 0.10)]);
    _moden(p, z, t, 0.34 * a, const [(640, 0.7, 0.10), (1130, 1, 0.14), (1870, 0.6, 0.09)]);
    _stoss(p, z, t, 0.35 * a, 0.0012, Filter.hoch(2500));
  }

  var t = 0.01, a = 1.0;
  for (final weiter in const [0.17, 0.12, 0.085, 0.06]) {
    klang(t, a);
    t += weiter;
    a *= 0.66;
  }
  // Der Rand läuft immer schneller um.
  for (var schritt = 0.055; schritt > 0.014; schritt *= 0.93) {
    klang(t, 0.16 + 0.05 * z.naechste());
    t += schritt;
  }
  return _raum(p, raum: Raum.neu(0.45, vor: 0.004, dumpf: 0.5, samen: 937), hall: 0.22, nach: 0.5);
}

/// Stricknadeln: zwei Maschen, dünnes Metall, ruhige Hand.
Bus _nadeln(KlangZufall z) {
  final p = Float64List(_n(1.7));
  for (final (t, a) in const [(0.01, 0.8), (0.12, 0.5), (0.36, 1.0), (0.45, 0.5), (0.74, 0.8), (0.86, 0.5), (1.12, 1.0), (1.21, 0.5)]) {
    final ab = t + 0.015 * z.naechste();
    _moden(p, z, ab, 0.24 * a, const [(2380, 1, 0.035), (3910, 0.9, 0.028), (6120, 0.5, 0.02)]);
    _stoss(p, z, ab, 0.5 * a, 0.0011, Filter.band(3400, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(0.25, vor: 0.003, dumpf: 0.6, samen: 938), hall: 0.12, nach: 0.2);
}

/// Die Kuckucksuhr im Flur: Das Türchen klappt auf, zwei gedackte Holzpfeifen
/// rufen eine kleine Terz, dahinter schnauft der Balg.
Bus _kuckuck(KlangZufall z) {
  final p = Float64List(_n(1.7));
  _stoss(p, z, 0.0, 0.5, 0.004, Filter.band(1300, q: 0.8));
  _moden(p, z, 0.0, 0.2, const [(640, 1, 0.05), (1210, 0.6, 0.03)]);
  void pfeife(double ab, double dauer, double f) {
    final hauch = Filter.band(f * 2.1, q: 1.2), anblasen = Filter.band(f * 3, q: 2);
    var ph = 0.0;
    for (var i = 0; i < _n(dauer) && _n(ab) + i < p.length; i++) {
      final s = i / musikRate, h = weich(s / 0.022) * weich((dauer - s) / 0.05);
      // Der Ton steigt beim Anblasen und sackt mit dem Balg ab.
      ph += zweiPi * f * (1 - 0.018 * math.exp(-s / 0.018) - 0.007 * s / dauer) / musikRate;
      // Gedackt: fast nur ungerade Teiltöne.
      final ton = math.sin(ph) + 0.10 * math.sin(3 * ph) + 0.03 * math.sin(2 * ph) + 0.03 * math.sin(5 * ph);
      final w = z.rauschen();
      p[_n(ab) + i] += h * (0.5 * ton + 0.10 * hauch.schritt(w) + 0.5 * math.exp(-s / 0.014) * anblasen.schritt(w));
    }
  }

  pfeife(0.16, 0.24, 659);
  pfeife(0.52, 0.42, 554);
  _stoss(p, z, 1.22, 0.4, 0.004, Filter.band(1000, q: 0.8));
  _moden(p, z, 1.22, 0.18, const [(520, 1, 0.05), (980, 0.6, 0.03)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.007, dumpf: 0.6, samen: 939), hall: 0.3, nach: 0.7);
}

/// Türklingel aus Messing, zweimal gedreht: Ein Klöppel rattert an der Schale.
Bus _klingel(KlangZufall z) {
  final p = Float64List(_n(2.0));
  for (final (ab, dauer) in const [(0.02, 0.42), (0.78, 0.55)]) {
    for (var t = ab; t < ab + dauer; t += 0.046 + 0.006 * z.naechste()) {
      final a = 0.16 * (0.7 + 0.3 * z.naechste());
      _stoss(p, z, t, a, 0.0012, Filter.band(4600, q: 0.8));
      _moden(p, z, t, a, const [(1870, 0.5, 0.5), (2790, 1, 0.42), (4410, 0.6, 0.26), (6230, 0.35, 0.15), (8350, 0.2, 0.08)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.01, dumpf: 0.5, samen: 941), hall: 0.35, nach: 0.9);
}

/// Der Gong ruft zum Dinner: weicher Schlägel, die hohen Töne blühen erst auf.
Bus _gong(KlangZufall z) {
  final p = Float64List(_n(3.6));
  _stoss(p, z, 0.01, 0.35, 0.012, Filter.tief(420));
  _moden(p, z, 0.01, 0.34, const [(104, 0.9, 5.5), (156, 1, 5.2), (207, 0.7, 4.6), (283, 0.6, 4.0), (342, 0.45, 3.6)]);
  for (final (f, g, t60) in const [(437.0, 0.4, 3.0), (551.0, 0.34, 2.6), (688.0, 0.26, 2.2), (873.0, 0.22, 1.9), (1108.0, 0.16, 1.6), (1490.0, 0.12, 1.2), (2060.0, 0.07, 0.9)]) {
    final w = zweiPi * f * (0.99 + 0.02 * z.naechste()) / musikRate, auf = 0.05 + f / 9000;
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      p[i] += 0.3 * g * (1 - math.exp(-s / auf)) * math.pow(10, -3 * s / t60) * math.sin(w * i * (1 + 0.0004 * math.sin(5 * s)));
    }
  }
  // Jemand legt die Hand daran, ehe er von selbst verklingt.
  for (var i = 0; i < p.length; i++) {
    p[i] *= weich((3.6 - i / musikRate) / 2.2);
  }
  return _raum(p, raum: Raum.saal(), hall: 0.25, nach: 1.2);
}

/// Eine Gabel klopft ans Wasserglas: Jemand möchte etwas sagen.
Bus _glas(KlangZufall z) {
  final p = Float64List(_n(1.5));
  for (final (ab, a) in const [(0.02, 0.8), (0.24, 1.0), (0.46, 0.9)]) {
    _stoss(p, z, ab, 0.12 * a, 0.001, Filter.hoch(5200));
    _moden(p, z, ab, 0.26 * a, const [(1640, 1, 0.7), (3890, 0.45, 0.35), (6720, 0.28, 0.2), (9800, 0.14, 0.1)]);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.009, dumpf: 0.5, samen: 942), hall: 0.28, nach: 0.7);
}

/// Eine kleine Schere arbeitet: drei Schnitte durch Papier.
Bus _schere(KlangZufall z) {
  final p = Float64List(_n(1.2));
  for (final (ab, dauer) in const [(0.02, 0.17), (0.34, 0.15), (0.64, 0.24)]) {
    final papier = Filter.band(3400, q: 0.7), stahl = Filter.band(7600, q: 1.4);
    for (var i = 0; i < _n(dauer); i++) {
      final s = i / musikRate, h = weich(s / 0.03) * weich((dauer - s) / 0.012), w = z.rauschen();
      // Fasern reißen einzeln, darum knistert es.
      p[_n(ab) + i] += h * (0.20 * papier.schritt(w) * (z.naechste() < 0.05 ? 3.0 : 1) + 0.16 * stahl.schritt(w));
    }
    _stoss(p, z, ab + dauer, 0.5, 0.0012, Filter.band(5200, q: 0.9));
    _moden(p, z, ab + dauer, 0.12, const [(3120, 1, 0.09), (5260, 0.7, 0.06), (8140, 0.4, 0.04)]);
  }
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.5, samen: 943), hall: 0.18, nach: 0.4);
}

/// Ein Zahlenschloss gibt nach, der Deckel springt auf.
Bus _klick(KlangZufall z) {
  final p = Float64List(_n(0.7));
  _stoss(p, z, 0.02, 0.5, 0.0015, Filter.band(2900, q: 0.8));
  _moden(p, z, 0.02, 0.22, const [(1480, 1, 0.06), (2870, 0.8, 0.04), (4930, 0.5, 0.03)]);
  _stoss(p, z, 0.11, 0.7, 0.0022, Filter.band(1900, q: 0.8));
  _moden(p, z, 0.11, 0.3, const [(940, 1, 0.09), (2210, 0.7, 0.06), (3650, 0.4, 0.04)]);
  // Der Deckel schlägt an.
  _stoss(p, z, 0.27, 0.35, 0.006, Filter.band(620, q: 0.8));
  _moden(p, z, 0.27, 0.16, const [(310, 1, 0.09), (590, 0.7, 0.06), (1130, 0.4, 0.04)]);
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.55, samen: 944), hall: 0.22, nach: 0.5);
}

/// Glas oder Porzellan stößt leise an.
Bus _klirren(KlangZufall z) {
  final p = Float64List(_n(0.9));
  for (final (ab, a, h) in const [(0.02, 1.0, 1.0), (0.13, 0.5, 1.07), (0.21, 0.28, 0.96)]) {
    _stoss(p, z, ab, 0.14 * a, 0.0008, Filter.hoch(5600));
    _moden(p, z, ab, 0.24 * a, [(2310 * h, 1, 0.26), (3740 * h, 0.7, 0.18), (5980 * h, 0.45, 0.11), (8640 * h, 0.22, 0.06)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.008, dumpf: 0.5, samen: 945), hall: 0.24, nach: 0.5);
}

// Mund auf, Mund rund: die ersten vier Formanten einer hohen Frauenstimme,
// Frequenz und Stärke.
const _vokale = {
  'a': [(860.0, 1.0), (1420.0, 0.5), (2900.0, 0.3), (3900.0, 0.12)],
  'o': [(520.0, 1.0), (960.0, 0.34), (2750.0, 0.14), (3700.0, 0.06)],
  'u': [(400.0, 1.0), (820.0, 0.2), (2650.0, 0.08), (3500.0, 0.04)],
  'e': [(560.0, 1.0), (1980.0, 0.34), (2800.0, 0.24), (3900.0, 0.1)],
};

/// Jemand singt im Nebenraum, ohne Worte: Noten als (Midi, Schläge, Vokal).
/// Eine einzelne Stimme mit Schleifern zwischen den Tönen und einem Vibrato,
/// das erst auf langen Tönen aufgeht. Tür und Halle nehmen den Rest.
/// [tuer] ist die Grenze, ab der Wände die Höhen schlucken.
Bus _singt(KlangZufall z, List<(int, double, String)> noten, double schlag, {double tuer = 2100}) {
  final laenge = noten.fold(0.0, (s, n) => s + n.$2) * schlag;
  final p = Float64List(_n(laenge + 0.5));
  final fil = [for (var k = 0; k < 4; k++) Filter.band(_vokale['a']![k].$1, q: 6.0 + 2 * k)];
  final hauch = Filter.band(2400, q: 0.7), kehle = Filter.tief(1500, q: 0.5), wand = Wanderer(z, 3), dumpf = Filter.tief(tuer, q: 0.6);
  final form = [for (final (f, a) in _vokale[noten.first.$3]!) [f, a]];
  var ph = 0.0, hoehe = noten.first.$1 - 1.5, ab = 0.0, laut = 0.0;
  for (final (nr, (midi, schlaege, vokal)) in noten.indexed) {
    final dauer = schlaege * schlag, letzte = nr == noten.length - 1, i0 = _n(ab), n = letzte ? p.length - i0 : _n(dauer);
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      // Schleifer von unten, dann steht der Ton.
      hoehe += (midi - hoehe) * (1 - math.exp(-1 / (0.035 * musikRate)));
      final vib = 0.42 * weich((s - 0.28) / 0.5) * math.sin(zweiPi * 5.4 * (ab + s) + 0.6 * wand.schritt());
      final f0 = 440 * math.pow(2, (hoehe + vib + 0.05 * wand.schritt() - 69) / 12);
      // Ein weiches L trennt die Töne; der letzte verklingt.
      final ziel = letzte && s > dauer - 0.25 ? 0.0 : (s < 0.05 && nr > 0 ? 0.35 : 0.8 + 0.2 * math.sin(math.pi * math.min(1, s / dauer)));
      laut += (ziel - laut) * (1 - math.exp(-1 / ((letzte && s > dauer - 0.25 ? 0.14 : 0.03) * musikRate)));
      if (i % 32 == 0) {
        final zug = 1 - math.exp(-32 / (0.05 * musikRate));
        for (var k = 0; k < 4; k++) {
          final (f, a) = _vokale[vokal]![k];
          form[k][0] += ((k == 0 ? math.max(f, f0 * 1.02) : f) - form[k][0]) * zug;
          form[k][1] += (a - form[k][1]) * zug;
          fil[k].stimme(Filter.band(form[k][0], q: 6.0 + 2 * k));
        }
      }
      ph += f0 / musikRate;
      if (ph >= 1) ph -= 1;
      // Stimmlippen: Die Hälfte der Zeit offen, dann schlagen sie zu.
      final offen = ph < 0.56 ? math.pow(math.sin(math.pi * ph / 0.56), 2) * (1 - 0.35 * ph) : 0.0;
      final q = kehle.schritt(offen - 0.24 + z.rauschen() * 0.02 * offen);
      var x = 0.2 * q;
      for (var k = 0; k < 4; k++) {
        x += fil[k].schritt(q) * form[k][1];
      }
      p[i0 + i] = dumpf.schritt((x + hauch.schritt(z.rauschen()) * 0.02) * laut);
    }
    ab += dauer;
  }
  return _raum(p, raum: Raum.neu(2.6, vor: 0.03, dumpf: 0.62, samen: 946), hall: 0.85, nach: 2.2);
}

/// „Süße Lerche“, vier Takte eines Liedes, wie man es auf der Straße pfeift.
/// D-Dur passt zu h-Moll, der Musik von Ravensmoor.
const _suesseLerche = [(66, 1.0, 'a'), (67, 1.0, 'o'), (69, 1.0, 'a'), (74, 2.0, 'o'), (73, 1.0, 'a'), (71, 2.0, 'e'), (67, 1.0, 'o'), (69, 3.0, 'u')];

/// Nachts im Salon singt jemand.
Bus _gesang(KlangZufall z) => _singt(z, _suesseLerche, 0.5);

/// Dieselben Töne auf dem Klavier, mit einem Finger und sehr langsam.
Bus _lerche(KlangZufall z) {
  const schlag = 0.62;
  final b = Bus(_n(9.4), ring: false);
  var t = 0.03;
  for (final (i, (midi, schlaege, _)) in _suesseLerche.indexed) {
    b.mische(filzklavier(440 * math.pow(2, (midi - 69) / 12).toDouble(), schlaege * schlag * 1.05, 0.5 + 0.12 * z.naechste() - (i == 7 ? 0.1 : 0), z), _n(t));
    // Vor dem hohen Ton sucht der Finger kurz.
    t += schlaege * schlag + (i == 2 ? 0.22 : 0.03 * z.naechste());
  }
  b.addiere(Raum.neu(1.6, vor: 0.015, dumpf: 0.6, samen: 948).hall(b), 0.4);
  return b..blende(ein: 0.001, aus: 0.8);
}

/// Dasselbe Lied steigt auf den hohen Ton und bleibt dort.
Bus _gesangHoch(KlangZufall z) => _singt(z, const [(69, 1, 'a'), (71, 1, 'o'), (73, 1, 'a'), (74, 2, 'o'), (76, 1, 'a'), (78, 7, 'a')], 0.46);

/// Jemand singt bei der Arbeit, draußen vor dem Haus: ein Kehrreim im
/// Dreiertakt, tief, vergnügt und nicht ganz sauber.
Bus _kuechenlied(KlangZufall z) => _singt(z, const [(57, 1, 'a'), (62, 1, 'a'), (62, 0.5, 'o'), (64, 0.5, 'a'), (66, 1, 'a'), (62, 1, 'o'), (64, 1, 'e'), (61, 1, 'o'), (57, 1, 'a'), (59, 0.5, 'a'), (61, 0.5, 'o'), (62, 3, 'a')], 0.34, tuer: 950);

/// Im Keller fallen drei Tropfen in eine Pfütze.
Bus _tropfen(KlangZufall z) {
  final p = Float64List(_n(2.9));
  for (final (ab, f, a) in const [(0.05, 1050.0, 0.3), (1.22, 1240.0, 0.2), (2.31, 980.0, 0.27)]) {
    // Erst das Platschen, dann die Luftblase, die beim Zuschnappen höher wird.
    _stoss(p, z, ab, 0.05 * a, 0.002, Filter.hoch(3000));
    var ph = 0.0;
    for (var i = 0; i < _n(0.12); i++) {
      final s = i / musikRate;
      ph += f * (1 + 2.4 * s) / musikRate;
      p[_n(ab + 0.035) + i] += a * math.sin(zweiPi * ph) * math.min(1, s / 0.002) * math.exp(-s / 0.022);
    }
  }
  return _raum(p, raum: Raum.neu(2.2, vor: 0.02, dumpf: 0.35, samen: 957), hall: 0.6, nach: 1.6);
}

/// Das Pausenzeichen der Tannenhöhe: vier Töne, langsam wie eine Spieluhr. Wer
/// sie als Buchstaben liest, bestellt ein Getränk.
const pausenzeichen = [72, 81, 77, 76];

Bus _vierToene(KlangZufall z, double schlag, double ab, double nach) {
  final b = Bus(_n(ab + 4 * schlag + nach), ring: false);
  for (final (i, midi) in pausenzeichen.indexed) {
    final f = 440 * math.pow(2, (midi - 69) / 12).toDouble(), t = ab + i * schlag + 0.012 * z.naechste();
    b
      ..mische(spieluhr(f, 2.4, 0.62 - 0.04 * i, z), _n(t), lage: 0.12)
      ..mische(celesta(f / 2, 2.6, 0.34, z), _n(t + 0.004), lage: -0.12, g: 0.55);
  }
  return b;
}

Bus _pausenzeichen(KlangZufall z) {
  final b = _vierToene(z, 0.98, 0.02, 2.6);
  b.addiere(Raum.neu(2.4, vor: 0.02, dumpf: 0.45, samen: 958).hall(b), 0.5);
  return b..blende(ein: 0.001, aus: 1.2);
}

/// Dieselben vier Töne von einem Band aus der Pappschachtel: schmal, ein wenig
/// schwankend, mit Rauschen. Danach knackt es.
Bus _pausenband(KlangZufall z) {
  const ende = 5.6;
  final roh = _vierToene(z, 1.02, 0.5, 1.4), p = Float64List(_n(ende));
  final unten = Filter.hoch(260), oben = Filter.tief(4300, q: 0.6), zisch = Filter.band(3600, q: 0.45), wand = Wanderer(z, 0.9);
  var kopf = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    // Das Band läuft an und dann nie ganz gleichmäßig.
    kopf += (1 - 0.5 * math.exp(-s / 0.09)) * (1 + 0.0035 * math.sin(zweiPi * 0.83 * s) + 0.0016 * math.sin(zweiPi * 6.1 * s) + 0.002 * wand.schritt());
    final k = kopf.floor(), r = kopf - k;
    final x = k + 1 < roh.l.length ? (roh.l[k] + roh.r[k]) * (1 - r) + (roh.l[k + 1] + roh.r[k + 1]) * r : 0.0;
    final auf = weich(s / 0.12) * weich((ende - 0.25 - s) / 0.05);
    p[i] = oben.schritt(unten.schritt(x / (1 + 0.6 * x.abs()))) * auf + zisch.schritt(z.rauschen()) * 0.012 * auf;
  }
  _stoss(p, z, 0.03, 0.05, 0.004, Filter.band(900, q: 1.2));
  _stoss(p, z, ende - 0.27, 0.22, 0.003, Filter.band(1500, q: 0.9));
  _stoss(p, z, ende - 0.24, 0.12, 0.012, Filter.band(420, q: 1.4));
  return _raum(p, raum: Raum.neu(0.5, vor: 0.006, dumpf: 0.5, samen: 959), hall: 0.12, nach: 0.4);
}

/// Der Wasserkessel in der Teeküche: Erst rauscht er, dann brodelt er, und
/// zuletzt fängt er zu singen an.
Bus _kessel(KlangZufall z) {
  const ende = 3.4;
  final p = Float64List(_n(ende));
  final rausch = Filter.band(1900, q: 0.6), tief = Filter.band(420, q: 0.8), luft = Filter.band(2300, q: 5), wand = Wanderer(z, 7);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = s / ende, w = wand.schritt();
    final auf = weich(s / 0.5) * weich((ende - s) / 0.5), pfiff = weich((s - 1.3) / 1.6);
    ph += (1980 + 190 * pfiff + 9 * w) / musikRate;
    final n = z.rauschen();
    p[i] = auf * (rausch.schritt(n) * (0.05 + 0.03 * x) + tief.schritt(n) * 0.09 * (0.7 + 0.3 * w) + pfiff * (0.05 * math.sin(zweiPi * ph) + 0.018 * math.sin(2 * zweiPi * ph) + 0.12 * luft.schritt(n)));
  }
  for (var k = 0; k < 34; k++) {
    final t = 0.3 + 2.6 * z.naechste(), f = 300 + 500 * z.naechste();
    _moden(p, z, t, 0.03 + 0.03 * z.naechste(), [(f, 1, 0.03), (f * 1.9, 0.4, 0.02)]);
  }
  return _raum(p, raum: Raum.neu(0.7, vor: 0.006, dumpf: 0.5, samen: 961), hall: 0.35, nach: 0.5);
}

/// Hinter dem Holz fällt etwas Schweres um: ein Gegengewicht, das sechzig Jahre
/// gestanden hat. Es kippt, schlägt auf und wackelt nach.
Bus _schwer(KlangZufall z) {
  final p = Float64List(_n(1.5));
  _stoss(p, z, 0.02, 0.1, 0.01, Filter.band(1300, q: 1.2));
  for (final (ab, a) in const [(0.34, 1.0), (0.62, 0.36), (0.76, 0.2), (0.85, 0.12)]) {
    _moden(p, z, ab, 0.5 * a, const [(62, 1, 0.24), (97, 0.7, 0.18), (168, 0.5, 0.12), (291, 0.28, 0.09), (540, 0.14, 0.05), (1240, 0.05, 0.12)]);
    _stoss(p, z, ab, 0.4 * a, 0.012, Filter.tief(520, q: 0.7));
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.008, dumpf: 0.7, samen: 962), hall: 0.4, nach: 0.9);
}

/// Eine Straßenbahn fährt an der Telefonzelle vorbei: Surren, Räder auf den
/// Schienenstößen und zweimal die Glocke.
Bus _tram(KlangZufall z) {
  const ende = 4.2;
  final p = Float64List(_n(ende));
  final rollen = Filter.tief(190, q: 0.7), schleifen = Filter.band(1450, q: 1.1), wand = Wanderer(z, 3);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, nah = math.exp(-math.pow((s - 2.2) / 1.15, 2)), n = z.rauschen();
    // Der Motor sinkt ein wenig, sobald der Wagen vorbei ist.
    ph += (212 - 14 * weich((s - 1.7) / 1.0) + 2 * wand.schritt()) / musikRate;
    p[i] = weich(s / 0.4) * weich((ende - s) / 0.8) * (0.25 + 0.75 * nah) * (rollen.schritt(n) * 0.9 + schleifen.schritt(n) * 0.045 + 0.022 * math.sin(zweiPi * ph) + 0.014 * math.sin(3 * zweiPi * ph) + 0.007 * math.sin(6 * zweiPi * ph));
  }
  for (var t = 0.75; t < 3.6; t += 0.62) {
    for (final d in const [0.0, 0.115]) {
      _moden(p, z, t + d, 0.09 * (0.25 + 0.75 * math.exp(-math.pow((t - 2.2) / 1.15, 2))), const [(84, 1, 0.09), (173, 0.6, 0.06), (610, 0.12, 0.03)]);
    }
  }
  for (final (ab, a) in const [(1.05, 0.05), (1.33, 0.065)]) {
    _moden(p, z, ab, a, const [(1130, 1, 0.8), (1143, 0.4, 0.7), (2710, 0.7, 0.45), (4420, 0.35, 0.22)]);
  }
  final hoch = Filter.hoch(120);
  for (var i = 0; i < p.length; i++) {
    p[i] = hoch.schritt(p[i]);
  }
  return _raum(p, raum: Raum.neu(1.3, vor: 0.02, dumpf: 0.6, samen: 963), hall: 0.35, nach: 0.8);
}

/// Ein Ruderboot im Nebel: Die Dolle knarrt, das Blatt taucht ein, dann läuft
/// das Wasser ab. Dreimal, ohne Eile.
Bus _ruder(KlangZufall z) {
  final p = Float64List(_n(6.2));
  final glucks = Filter.band(560, q: 1.3), zisch = Filter.band(1900, q: 0.7);
  for (var k = 0; k < 3; k++) {
    final ab = 0.1 + 1.95 * k;
    for (var j = 0; j < 9; j++) {
      _moden(p, z, ab + 0.045 * j * (1 + 0.3 * z.naechste()), 0.05 * math.sin(math.pi * (j + 1) / 10), const [(330, 1, 0.04), (905, 0.5, 0.025), (1720, 0.2, 0.015)]);
    }
    final i0 = _n(ab + 0.34), m = _n(1.25);
    for (var i = 0; i < m && i0 + i < p.length; i++) {
      final s = i / musikRate, n = z.rauschen();
      p[i0 + i] += glucks.schritt(n) * 0.55 * weich(s / 0.05) * math.exp(-s / 0.19) + zisch.schritt(n) * 0.13 * weich((s - 0.08) / 0.3) * math.exp(-math.max(0, s - 0.35) / 0.28);
    }
    for (var j = 0; j < 7; j++) {
      final t = ab + 0.95 + 0.75 * z.naechste(), f = 900 + 900 * z.naechste();
      _moden(p, z, t, 0.045 * z.naechste(), [(f, 1, 0.03), (f * 1.6, 0.4, 0.02)]);
    }
  }
  return _raum(p, raum: Raum.neu(0.9, vor: 0.02, dumpf: 0.7, samen: 964), hall: 0.25, nach: 0.6);
}

/// Zwei Pferde vor einer Kutsche, im Trab über die Straße: Sie kommen heran.
Bus _hufe(KlangZufall z) {
  const ende = 4.4;
  final p = Float64List(_n(ende));
  final kies = Filter.band(1300, q: 0.7), rad = Filter.tief(240, q: 0.7), wand = Wanderer(z, 9);
  double nah(double t) => 0.16 + 0.84 * math.pow(weich(t / (ende - 0.6)), 1.4);
  for (final (versatz, ton, laut) in const [(0.0, 1.0, 1.0), (0.137, 1.12, 0.72)]) {
    for (var t = 0.06 + versatz, k = 0; t < ende - 0.35; t += 0.292 + 0.012 * z.naechste(), k++) {
      final a = 0.3 * laut * nah(t) * (k.isEven ? 1 : 0.8);
      _moden(p, z, t, a, [(690 * ton, 1, 0.035), (1130 * ton, 0.65, 0.026), (1980 * ton, 0.25, 0.016), (150, 0.6, 0.05)]);
      _stoss(p, z, t, 0.25 * a, 0.008, Filter.band(2600, q: 0.6));
    }
  }
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen();
    p[i] += nah(s) * weich((ende - s) / 0.35) * (kies.schritt(n) * 0.05 * (0.7 + 0.3 * wand.schritt()) + rad.schritt(n) * 0.35);
  }
  return _raum(p, raum: Raum.neu(0.8, vor: 0.018, dumpf: 0.65, samen: 965), hall: 0.2, nach: 0.6);
}

/// Papier im Ofen: Es fängt Feuer, zieht kurz durch und knistert.
Bus _ofen(KlangZufall z) {
  const ende = 4.0;
  final p = Float64List(_n(ende));
  final zug = Filter.tief(330, q: 0.7), hell = Filter.band(1500, q: 0.6), wand = Wanderer(z, 11);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen(), h = weich(s / 0.7) * math.exp(-math.max(0, s - 1.4) / 1.0) * weich((ende - s) / 0.6);
    p[i] = h * (0.65 + 0.35 * wand.schritt()) * (zug.schritt(n) * 0.75 + hell.schritt(n) * 0.09);
  }
  for (var k = 0; k < 60; k++) {
    final t = 0.2 + 3.5 * math.pow(z.naechste(), 1.2), f = 1800 + 4200 * z.naechste();
    _moden(p, z, t, 0.24 * math.pow(z.naechste(), 3), [(f, 1, 0.008), (f * 0.6, 0.5, 0.012)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.6, samen: 966), hall: 0.3, nach: 0.5);
}

/// Ein Lieferwagen im Hof: Er tuckert heran, stottert aus, die Tür fällt zu.
Bus _motor(KlangZufall z) {
  const aus = 2.7;
  final p = Float64List(_n(4.6));
  final bauch = Filter.band(88, q: 1.6), kasten = Filter.band(215, q: 1.2), blech = Filter.band(520, q: 1.4), wand = Wanderer(z, 3);
  var ph = 0.0, zylinder = 0, druck = 0.0, schlag = 1.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    // Vier Zylinder, einer davon müde. Nach dem Abstellen dreht er noch ein paar Mal nach.
    final dreht = s < aus ? 25.0 + 7 * math.exp(-s / 0.5) + 0.8 * wand.schritt() : 25.0 * math.exp(-(s - aus) / 0.35);
    if ((ph += dreht / musikRate) >= 1 && dreht > 5) {
      ph -= 1;
      zylinder = (zylinder + 1) % 4;
      schlag = (zylinder == 2 ? 0.6 : 1.0) * (0.85 + 0.3 * z.naechste());
      druck = schlag;
    }
    druck *= math.exp(-1 / (musikRate * 0.006));
    final n = druck * (0.7 + 0.5 * z.rauschen()), nah = 0.25 + 0.75 * weich(s / 1.9);
    p[i] = nah * weich(s / 0.25) * (bauch.schritt(n) * 1.5 + kasten.schritt(n) * 0.8 + blech.schritt(n) * 0.28 * nah);
  }
  _moden(p, z, 3.45, 0.05, const [(1240, 1, 0.02), (2650, 0.6, 0.015)]);
  _stoss(p, z, 3.95, 0.5, 0.03, Filter.band(260, q: 0.7));
  _moden(p, z, 3.95, 0.34, const [(74, 1, 0.11), (132, 0.8, 0.08), (318, 0.4, 0.05), (790, 0.14, 0.04)]);
  return _raum(p, raum: Raum.neu(0.9, vor: 0.03, dumpf: 0.65, samen: 967), hall: 0.3, nach: 0.7);
}

/// Jemand pfeift die Melodie vom Nachtradio, gut gelaunt und nicht ganz genau.
Bus _pfeifen(KlangZufall z) {
  const weise = [(74, 0.5), (77, 0.5), (85, 1.0), (81, 1.0), (82, 0.5), (79, 0.5), (76, 1.0), (74, 2.2)];
  const schlag = 0.46;
  final p = Float64List(_n(schlag * weise.fold(0.0, (a, t) => a + t.$2) + 0.2));
  final hauch = Filter.band(1700, q: 3), wand = Wanderer(z, 5);
  var ab = 0.05, ph = 0.0, hoch = 85.6;
  for (final (ton, laenge) in weise) {
    final n = _n(laenge * schlag), i0 = _n(ab), ziel = ton + 12 + 0.14 * z.rauschen(), lang = laenge * schlag;
    for (var i = 0; i < n && i0 + i < p.length; i++) {
      final s = i / musikRate;
      hoch += (ziel - hoch) * (1 - math.exp(-1 / (musikRate * 0.022)));
      final f = frequenz(hoch + 0.09 * wand.schritt() + 0.22 * weich((s - 0.25) / 0.3) * math.sin(zweiPi * 5.6 * s));
      if (i % 64 == 0) {
        hauch.stimme(Filter.band(f, q: 3));
      }
      ph += zweiPi * f / musikRate;
      final h = (0.35 + 0.65 * weich(s / 0.03)) * (0.25 + 0.75 * weich((lang - s) / 0.05)) * (laenge > 2 ? math.exp(-math.max(0, s - 0.55) / 0.3) : 1);
      p[i0 + i] += h * (0.3 * math.sin(ph) + 0.012 * math.sin(2 * ph) + 0.05 * hauch.schritt(z.rauschen()));
    }
    ab += lang;
  }
  return _raum(p, raum: Raum.neu(1.4, vor: 0.035, dumpf: 0.55, samen: 968), hall: 0.4, nach: 1.2);
}

/// Ein Regenschirm springt auf: Der Schieber rastet ein, der Stoff schlägt an.
Bus _schirm(KlangZufall z) {
  final p = Float64List(_n(1.0));
  final stoff = Filter.band(420, q: 0.6), seide = Filter.band(2300, q: 0.5);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen();
    // Erst gleitet der Schieber, dann bläht sich das Dach.
    final gleitet = weich(s / 0.09) * weich((0.24 - s) / 0.05), schlaegt = s < 0.2 ? 0.0 : weich((s - 0.2) / 0.02) * math.exp(-(s - 0.2) / 0.075);
    p[i] = seide.schritt(n) * (0.08 * gleitet + 0.3 * schlaegt) + stoff.schritt(n) * 0.95 * schlaegt;
  }
  _moden(p, z, 0.215, 0.4, const [(96, 1, 0.07), (168, 0.6, 0.05)]);
  _moden(p, z, 0.24, 0.12, const [(2380, 1, 0.03), (3910, 0.7, 0.025), (6150, 0.3, 0.015)]);
  // Der Stoff zittert nach.
  for (var k = 0; k < 6; k++) {
    _stoss(p, z, 0.36 + 0.055 * k, 0.09 * math.exp(-k / 2.2), 0.012, Filter.band(900, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(2.1, vor: 0.016, dumpf: 0.45, samen: 969), hall: 0.45, nach: 1.7);
}

/// Sand läuft aus einem Spalt: erst ein paar Körner, dann ein feiner Faden,
/// der auf Papier fällt und nicht aufhört.
Bus _sand(KlangZufall z) {
  const ende = 5.2;
  final p = Float64List(_n(ende));
  final faden = Filter.band(5200, q: 0.6), haufen = Filter.band(1900, q: 0.8), wand = Wanderer(z, 7);
  double fluss(double s) => math.pow(weich((s - 0.5) / 1.8), 1.5) * weich((ende - s) / 1.4);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, n = z.rauschen(), h = fluss(s) * (0.7 + 0.3 * wand.schritt());
    p[i] = h * (0.16 * faden.schritt(n) + 0.07 * haufen.schritt(n));
  }
  for (var t = 0.05; t < ende - 0.5; t += 0.16 * math.exp(-1.1 * math.min(t, 2.6)) * (0.3 + 1.4 * z.naechste())) {
    final f = 2600 + 5200 * z.naechste();
    _moden(p, z, t, 0.11 * (0.2 + 0.8 * math.pow(z.naechste(), 2)) * weich((ende - t) / 1.4), [(f, 1, 0.004), (f * 0.47, 0.4, 0.006)]);
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.005, dumpf: 0.55, samen: 970), hall: 0.18, nach: 0.4);
}

/// Der Kochlöffel im Topf: drei Runden durch dicke Suppe, einmal abgeklopft.
Bus _ruehren(KlangZufall z) {
  final p = Float64List(_n(3.9));
  final boden = Filter.band(640, q: 1.1), suppe = Filter.band(300, q: 1.4), wand = Wanderer(z, 10);
  for (var i = 0; i < _n(3.05); i++) {
    final s = i / musikRate, n = z.rauschen(), runde = math.sin(zweiPi * (s / 0.98) - 0.6), h = weich(s / 0.2) * weich((3.0 - s) / 0.25);
    p[i] = h * (boden.schritt(n) * 0.2 * (0.25 + 0.75 * math.max(0, runde)) * (0.6 + 0.4 * wand.schritt()) + suppe.schritt(n) * 0.26 * (0.5 - 0.5 * runde));
  }
  for (var k = 0; k < 3; k++) {
    // Einmal je Runde streift der Löffel den Rand, dazu eine Blase.
    _moden(p, z, 0.42 + 0.98 * k, 0.07, const [(870, 1, 0.12), (1930, 0.45, 0.09), (3240, 0.2, 0.05), (240, 0.8, 0.03)]);
    final f = 260 + 160 * z.naechste();
    _moden(p, z, 0.8 + 0.9 * k + 0.2 * z.naechste(), 0.13, [(f, 1, 0.035), (f * 1.35, 0.6, 0.025)]);
  }
  for (final (t, a) in const [(3.22, 0.2), (3.4, 0.24)]) {
    _moden(p, z, t, a, const [(410, 0.9, 0.03), (905, 1, 0.16), (1985, 0.5, 0.12), (3300, 0.22, 0.07)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.55, samen: 971), hall: 0.25, nach: 0.5);
}

/// Die Tischglocke im Speisesaal, kräftig geschüttelt.
Bus _tischglocke(KlangZufall z) {
  final p = Float64List(_n(2.0));
  var t = 0.02;
  for (var k = 0; k < 7; k++) {
    final a = (k.isEven ? 1.0 : 0.72) * (0.85 + 0.15 * z.naechste());
    _stoss(p, z, t, 0.1 * a, 0.001, Filter.hoch(4000));
    _moden(p, z, t, 0.2 * a, const [(1318, 0.55, 1.3), (1326, 0.3, 1.2), (2690, 1, 0.9), (4380, 0.6, 0.55), (6450, 0.35, 0.32), (8900, 0.16, 0.18)]);
    t += 0.118 + 0.014 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.5, vor: 0.012, dumpf: 0.5, samen: 947), hall: 0.32, nach: 1.2);
}

/// Ein Gespenst vom Band: Es heult hoch hinauf und sinkt zitternd zurück, und
/// das Gewölbe heult mit. Wer genau hinhört, hört einen Mann mit viel Freude.
Bus _geist(KlangZufall z) {
  final p = Float64List(_n(2.7));
  final fil = [Filter.band(620, q: 5), Filter.band(1080, q: 7), Filter.band(2700, q: 9)];
  final wand = Wanderer(z, 4), luft = Filter.band(1500, q: 0.8);
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = s / 2.7;
    final hoch = 24.0 * math.pow(math.sin(math.pi * math.pow(x, 0.62)), 1.2);
    final f0 = 185 * math.pow(2, (hoch + (0.25 + 0.75 * x) * math.sin(zweiPi * (5.2 + 2 * x) * s) + 0.3 * wand.schritt()) / 12);
    if (i % 64 == 0) {
      final auf = math.sin(math.pi * x);
      fil[0].stimme(Filter.band(math.max(380 + 460 * auf, f0.toDouble()), q: 5));
      fil[1].stimme(Filter.band(760 + 620 * auf, q: 7));
    }
    ph += f0 / musikRate;
    if (ph >= 1) ph -= 1;
    final q = 1 - 2 * ph, h = weich(s / 0.12) * weich((2.7 - s) / 0.7) * (0.75 + 0.25 * math.sin(math.pi * x));
    p[i] = h * (0.1 * q + fil[0].schritt(q) + 0.5 * fil[1].schritt(q) + 0.16 * fil[2].schritt(q) + 0.12 * luft.schritt(z.rauschen()));
  }
  // Aus einer kleinen Box in der Nische.
  Filter.hoch(230).lauf(p);
  return _raum(p, raum: Raum.neu(2.8, vor: 0.02, dumpf: 0.45, samen: 951), hall: 0.55, nach: 2.0);
}

/// Eine Nachricht kommt an: zwei weiche Töne.
Bus _handy(KlangZufall z) {
  final p = Float64List(_n(0.8));
  _moden(p, z, 0.01, 0.3, const [(1318.5, 1, 0.32), (2637, 0.3, 0.16), (3955, 0.1, 0.08)]);
  _moden(p, z, 0.13, 0.34, const [(1975.5, 1, 0.5), (3951, 0.24, 0.2), (5926, 0.06, 0.1)]);
  return _raum(p, raum: Raum.neu(0.4, vor: 0.005, dumpf: 0.5, samen: 952), hall: 0.15, nach: 0.3);
}

/// Der Anrufbeantworter hört jetzt zu.
Bus _piep(KlangZufall z) {
  final p = Float64List(_n(0.75));
  final hoerer = Filter.band(1500, q: 0.5);
  for (var i = 0; i < _n(0.6); i++) {
    final s = i / musikRate, w = zweiPi * 980 * s;
    p[i] = hoerer.schritt((math.sin(w) + 0.22 * math.sin(3 * w) + 0.02 * z.rauschen()) * weich(s / 0.006) * weich((0.6 - s) / 0.01));
  }
  return _raum(p, raum: Raum.neu(0.3, vor: 0.004, dumpf: 0.5, samen: 953), hall: 0.1, nach: 0.2);
}

/// Regen gegen ein Fenster, oder trockene Erbsen in einem Sieb. Wer das eine
/// hören will, hört es.
Bus _regen(KlangZufall z) {
  const ende = 3.8;
  final p = Float64List(_n(ende));
  final rausch = Filter.band(3600, q: 0.5), wand = Wanderer(z, 3);
  // Das Sieb kippt langsam hin und her: Der Schauer schwillt an und ab.
  double guss(double s) => weich(s / 0.5) * weich((ende - s) / 0.7) * (0.62 + 0.38 * math.sin(zweiPi * s / 1.9 - 1));
  for (var i = 0; i < p.length; i++) {
    p[i] = 0.09 * guss(i / musikRate) * (0.8 + 0.2 * wand.schritt()) * rausch.schritt(z.rauschen());
  }
  for (var k = 0; k < 620; k++) {
    final t = (ende - 0.2) * z.naechste(), f = 1500 + 3300 * z.naechste();
    _moden(p, z, t, 0.16 * guss(t) * math.pow(z.naechste(), 2.2), [(f, 1, 0.007), (f * 0.42, 0.7, 0.012), (f * 1.9, 0.3, 0.004)]);
  }
  return _raum(p, raum: Raum.neu(0.6, vor: 0.006, dumpf: 0.5, samen: 972), hall: 0.18, nach: 0.4);
}

/// Ein Vogel fliegt auf: acht Flügelschläge, erst schwer, dann schnell und fort.
/// Zwei Lederhandschuhe können das auch.
Bus _fluegel(KlangZufall z) {
  final p = Float64List(_n(1.9));
  final luft = Filter.band(520, q: 0.7), feder = Filter.band(2100, q: 0.6);
  var t = 0.05;
  for (var k = 0; k < 11; k++) {
    final a = (k == 0 ? 1.0 : 0.85) * math.exp(-math.max(0, k - 4) / 3.2), i0 = _n(t), m = _n(0.075);
    for (var i = 0; i < m && i0 + i < p.length; i++) {
      final x = i / m, n = z.rauschen(), h = math.pow(math.sin(math.pi * math.pow(x, 0.6)), 2);
      p[i0 + i] += a * h * (luft.schritt(n) * 0.9 + feder.schritt(n) * 0.35);
    }
    _moden(p, z, t + 0.03, 0.12 * a, const [(118, 1, 0.03), (240, 0.6, 0.02)]);
    t += 0.17 - 0.007 * math.min(k, 9) + 0.012 * z.naechste();
  }
  return _raum(p, raum: Raum.neu(1.1, vor: 0.012, dumpf: 0.55, samen: 973), hall: 0.3, nach: 0.9);
}

/// Schritte im tiefen Schnee, oder ein Beutel Stärkemehl in der Faust.
Bus _schneeschritte(KlangZufall z) {
  final p = Float64List(_n(3.4));
  for (var k = 0; k < 5; k++) {
    final ab = 0.08 + 0.63 * k + 0.02 * z.naechste();
    for (var j = 0; j < 70; j++) {
      final x = math.pow(z.naechste(), 0.8).toDouble(), t = ab + 0.3 * x, f = 900 + 2300 * z.naechste();
      _moden(p, z, t, 0.1 * math.sin(math.pi * x) * (0.3 + 0.7 * z.naechste()), [(f, 1, 0.006), (f * 1.7, 0.5, 0.004)]);
    }
    _stoss(p, z, ab, 0.16, 0.05, Filter.band(420, q: 0.8));
    _stoss(p, z, ab + 0.17, 0.12, 0.04, Filter.band(700, q: 0.8));
  }
  return _raum(p, raum: Raum.neu(0.5, vor: 0.008, dumpf: 0.7, samen: 974), hall: 0.12, nach: 0.4);
}
