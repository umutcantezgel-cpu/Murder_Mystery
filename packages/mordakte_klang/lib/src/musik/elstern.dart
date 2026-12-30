part of 'geraeusche.dart';

// „Die Elstern“: Abfahrtstafel und Dampfzug. Man steht am Bahnsteig, das Dach ist hoch, der Zug ist nah.

final Map<String, (Bus Function(int v), double)> _elstern = {
  'els_klappe': (_elsKlappe, -23),
  'els_tafel': (_elsTafel, -22),
  'els_pfiff': (_elsPfiff, -20),
  'els_faehrt_an': (_elsFaehrtAn, -19),
  'els_faehrt_weg': (_elsFaehrtWeg, -20),
  'els_bremst': (_elsBremst, -19.5),
};

Raum _bahnhofshalle() => Raum.neu(1.9, vor: 0.028, dumpf: 0.62, samen: 931);

/// Ein Fallblatt schlägt auf: dünner Kunststoff, dahinter das Blech des Kastens.
void _blaettchen(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.8 * a, 0.0016, [Filter.band(2600 + 1100 * z.naechste(), q: 0.9)]);
  _stoss(p, z, t + 0.0012, 0.34 * a, 0.004, [Filter.band(820 + 560 * z.naechste(), q: 1.1)]);
  _koerper(p, z, t, 0.16 * a, const [(640, 1, 0.022), (1480, 0.6, 0.014), (2950, 0.35, 0.008)], streu: 0.34);
}

/// Eine Stelle blättert bis zum richtigen Buchstaben, das letzte Blatt fällt am lautesten.
void _stelle(Float64List p, KlangZufall z, double ab, int wieviele, double a) {
  var t = ab;
  for (var i = 0; i < wieviele; i++) {
    _blaettchen(p, z, t, a * (i == wieviele - 1 ? 1.35 : 0.5 + 0.35 * z.naechste()));
    t += (i > wieviele - 4 ? 0.044 : 0.034) * (0.92 + 0.16 * z.naechste());
  }
}

/// Eine einzelne Zeile springt um.
Bus _elsKlappe(int v) {
  final z = KlangZufall(9400 + v), p = Float64List(_n(0.62));
  _stelle(p, z, 0.004, 7 + v, 0.8);
  _stelle(p, z, 0.03 + 0.02 * z.naechste(), 5 + v % 2, 0.5);
  _stelle(p, z, 0.075, 9 - v, 0.42);
  return _raum(p, raum: _kammer, hall: 0.16, nach: 0.2, ziel: 0.7);
}

/// Die ganze Tafel rattert von oben nach unten durch. Zwei Nachzügler klappen, wenn alle anderen schon stehen.
Bus _elsTafel(int v) {
  final z = KlangZufall(9410 + v), p = Float64List(_n(2.35));
  const zeilen = 7;
  for (var y = 0; y < zeilen; y++) {
    for (var x = 0; x < 9; x++) {
      final ab = 0.01 + 0.13 * y + 0.16 * z.naechste();
      _stelle(p, z, ab, 6 + (z.naechste() * 13).floor(), (0.2 + 0.3 * z.naechste()) * (1 - 0.05 * y));
    }
  }
  _stelle(p, z, 1.72 + 0.05 * v, 4, 0.6);
  _stelle(p, z, 2.02, 2 + v, 0.66);
  return _raum(p, raum: _bahnhofshalle, hall: 0.2, nach: 0.9, ziel: 0.78);
}

/// Dampfpfeife mit drei Stimmen: G, B und D. Der Dampf braucht einen Moment, bis er trägt.
void _dampfpfeife(Float64List p, KlangZufall z, double ab, double dauer, double a) {
  const f = [392.0, 466.2, 587.3], g = [0.9, 0.7, 0.62];
  final ph = Float64List(3), zisch = Filter.band(2600, q: 0.6), i0 = _n(ab), n = _n(dauer);
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final s = i / musikRate;
    final biege = 0.93 + 0.07 * weich(s / 0.13) - 0.06 * weich((s - dauer + 0.16) / 0.16);
    final h = weich(s / 0.06) * weich((dauer - s) / 0.14);
    var x = 0.0;
    for (var k = 0; k < 3; k++) {
      ph[k] += zweiPi * f[k] * biege * (1 + 0.0025 * math.sin(zweiPi * (5.3 + 0.7 * k) * s)) / musikRate;
      x += g[k] * (math.sin(ph[k]) + 0.32 * math.sin(2 * ph[k]) + 0.16 * math.sin(3 * ph[k]) + 0.07 * math.sin(4 * ph[k]));
    }
    p[i0 + i] += a * h * (0.3 * x + 0.34 * zisch.schritt(z.rauschen()));
  }
}

/// Der Pfiff zur Abfahrt: einmal lang, oder kurz und lang.
Bus _elsPfiff(int v) {
  final z = KlangZufall(9420 + v), p = Float64List(_n(1.75));
  for (final (ab, dauer) in v == 1 ? const [(0.02, 1.25)] : const [(0.02, 0.34), (0.5, 1.0)]) {
    _dampfpfeife(p, z, ab, dauer, 1);
  }
  return _raum(p, raum: _bahnhofshalle, hall: 0.55, nach: 1.7, ziel: 0.72);
}

/// Ein Auspuffschlag: Der Dampf platzt aus dem Schornstein, darunter ruckt der Kolben. [weit] dämpft, was wegfährt.
void _schlag(Float64List p, KlangZufall z, double t, double a, {double weit = 0, double lang = 0.075}) {
  if (_n(t) >= p.length - 8) return;
  final hell = 1 - 0.75 * weit;
  _stoss(p, z, t, 1.15 * a, lang, [Filter.band(420 + 60 * z.naechste(), q: 0.55), Filter.tief(500 + 3600 * hell)], an: 0.012, rosa: true);
  _stoss(p, z, t + 0.004, 0.42 * a * hell, lang * 0.8, [Filter.band(1650, q: 0.5)], an: 0.016);
  _stoss(p, z, t, 0.75 * a, 0.03, [Filter.tief(130)], an: 0.004);
}

/// Dampf, der seitlich austritt: Er zischt auf und wird dann lange leiser.
void _dampf(Float64List p, KlangZufall z, double ab, double dauer, double a, {double von = 5200, double bis = 2600}) {
  final i0 = _n(ab), n = _n(dauer), hoch = Filter.hoch(900), unruhe = Wanderer(z, 9);
  var tief = Filter.tief(von);
  for (var i = 0; i < n && i0 + i < p.length; i++) {
    final u = i / n;
    if (i % 512 == 0) {
      // Der Druck lässt nach, das Zischen wird dunkler.
      tief = Filter.tief(von * math.pow(bis / von, u).toDouble());
    }
    final h = weich(u / 0.05) * math.pow(1 - u, 1.7) * (0.86 + 0.2 * unruhe.schritt());
    p[i0 + i] += a * h * tief.schritt(hoch.schritt(z.rauschen()));
  }
}

/// Eine Kupplung nach der anderen strafft sich.
void _kupplung(Float64List p, KlangZufall z, double t, double a) {
  _stoss(p, z, t, 0.5 * a, 0.007, [Filter.band(1300, q: 0.7)]);
  _stoss(p, z, t, 0.7 * a, 0.02, [Filter.tief(220)]);
  _koerper(p, z, t, 0.34 * a, const [(187, 1, 0.14), (411, 0.8, 0.22), (873, 0.6, 0.26), (1720, 0.34, 0.16), (2960, 0.18, 0.09)], streu: 0.04);
}

/// Der Zug fährt an: Dampf aus den Zylindern, die Wagen rucken, dann Schlag um Schlag. Beim zweiten Mal drehen die Räder
/// einmal durch.
Bus _elsFaehrtAn(int v) {
  final z = KlangZufall(9430 + v), p = Float64List(_n(5.4));
  _dampf(p, z, 0.02, 1.5, 0.5);
  for (final (t, a) in const [(0.32, 0.8), (0.47, 0.6), (0.6, 0.46), (0.71, 0.34), (0.8, 0.24)]) {
    _kupplung(p, z, t, a);
  }
  var t = 0.5, takt = 0.86;
  for (var i = 0; t < 5.2; i++) {
    if (v == 2 && i == 3) {
      // Durchdrehende Räder: fünf hastige Schläge, dann greift es.
      for (var k = 0; k < 6; k++) {
        _schlag(p, z, t + 0.082 * k, 0.6 - 0.05 * k, lang: 0.032);
      }
      t += 0.78;
    }
    _schlag(p, z, t, (i.isEven ? 1.0 : 0.82) * (0.94 + 0.12 * z.naechste()), lang: 0.105 - 0.05 * weich(i / 9));
    if (i < 4) _dampf(p, z, t + 0.03, 0.5, 0.16);
    t += takt;
    takt = math.max(0.34, takt * 0.885);
  }
  // Die Räder rollen, erst kaum zu hören.
  final r = RosaRauschen(z), tief = Filter.tief(210), roll = Wanderer(z, 5);
  for (var i = 0; i < p.length; i++) {
    p[i] += 0.5 * weich((i / musikRate - 0.7) / 4) * tief.schritt(r.schritt()) * (0.8 + 0.3 * roll.schritt());
  }
  _saettige(p, 1.4);
  final b = _raum(p, raum: _bahnhofshalle, hall: 0.24, nach: 1.2, ziel: 0.86);
  // Er wird leiser, weil es weitergeht: Danach kommt die Fahrt oder die nächste Seite.
  return _fertig(b..blende(ein: 0.0006, aus: 1.9), 0.86, aus: 0.02);
}

/// Der Zug ist weg: Die Schläge werden schneller und verschwinden hinter der Kurve, ganz hinten pfeift er noch einmal.
Bus _elsFaehrtWeg(int v) {
  final z = KlangZufall(9440 + v), p = Float64List(_n(5.6));
  var t = 0.03, takt = 0.33;
  while (t < 4.6) {
    final weit = weich(t / 4.4);
    _schlag(p, z, t, 0.95 * math.pow(1 - 0.92 * weit, 1.35).toDouble() * (0.9 + 0.16 * z.naechste()), weit: weit, lang: 0.055);
    t += takt;
    takt = math.max(0.2, takt * 0.965);
  }
  // Der letzte Wagen klappert über den Schienenstoß.
  for (var k = 0; k < 6; k++) {
    final s = 0.18 + 0.52 * k, a = 0.5 * math.exp(-0.55 * k);
    for (final (nach, st) in const [(0.0, 1.0), (0.11, 0.8)]) {
      _stoss(p, z, s + nach, 0.6 * a * st, 0.012, [Filter.band(420, q: 0.7)]);
      _koerper(p, z, s + nach, 0.4 * a * st, const [(71, 1, 0.12), (640, 0.16, 0.05), (1310, 0.1, 0.04)]);
    }
  }
  final r = RosaRauschen(z), tief = Filter.tief(240);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate;
    p[i] += 0.62 * math.exp(-s / 1.25) * tief.schritt(r.schritt());
  }
  final fern = Float64List(p.length), dumpf = Filter.tief(1300);
  _dampfpfeife(fern, z, 3.15 + 0.2 * v, 0.95, 0.085);
  for (var i = 0; i < p.length; i++) {
    p[i] += dumpf.schritt(fern[i]);
  }
  return _raum(p, raum: _bahnhofshalle, hall: 0.34, nach: 1.6, ziel: 0.8);
}

/// Bremsen bis zum Stehen: Eisen auf Eisen singt und sinkt, ein Ruck geht durch die Wagen, dann seufzt der Dampf.
Bus _elsBremst(int v) {
  final z = KlangZufall(9450 + v), p = Float64List(_n(5.6));
  const steht = 3.3;
  final wander = [for (final f in const [3.0, 4.6, 7.5]) Wanderer(z, f)], ph = Float64List(3), rau = Wanderer(z, 42);
  final roll = RosaRauschen(z), tief = Filter.tief(300), schleif = Filter.band(2300, q: 0.8), staub = RosaRauschen(z);
  const f0 = [1480.0, 2210.0, 3340.0], g = [0.5, 0.42, 0.2];
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, u = klemme(s / steht, 0, 1);
    if (s > steht + 0.05) break;
    // Kurz vor dem Stehen wird das Singen noch einmal lauter und tiefer.
    final laut = weich(s / 0.28) * weich((steht - s) / 0.1) * (0.5 + 0.5 * math.sin(math.pi * math.min(1, u * 1.25)) + 0.45 * weich((u - 0.7) / 0.25));
    var x = 0.0;
    for (var k = 0; k < 3; k++) {
      ph[k] += zweiPi * f0[k] * (1 - 0.34 * u * u) * (1 + 0.012 * wander[k].schritt()) / musikRate;
      x += g[k] * (math.sin(ph[k]) + 0.3 * math.sin(2 * ph[k]));
    }
    p[i] += 0.44 * laut * x * (0.75 + 0.35 * rau.schritt()) + 0.5 * laut * schleif.schritt(staub.schritt()) + 0.72 * (1 - u) * weich(s / 0.05) * tief.schritt(roll.schritt());
  }
  // Schienenstöße, immer langsamer.
  var t = 0.12, takt = 0.2;
  while (t < steht - 0.2) {
    _stoss(p, z, t, 0.42 * (1 - 0.6 * t / steht), 0.012, [Filter.band(380, q: 0.7)]);
    _koerper(p, z, t, 0.3 * (1 - 0.6 * t / steht), const [(68, 1, 0.12), (610, 0.16, 0.05)]);
    t += takt;
    takt *= 1.27;
  }
  _kupplung(p, z, steht, 0.95);
  _kupplung(p, z, steht + 0.13, 0.5);
  _kupplung(p, z, steht + 0.24, 0.28);
  _dampf(p, z, steht + 0.16, 2.0, 0.95, von: 6400, bis: 1900);
  if (v == 2) _dampf(p, z, steht + 1.0, 1.1, 0.4);
  _saettige(p, 1.3);
  return _raum(p, raum: _bahnhofshalle, hall: 0.24, nach: 1.0, ziel: 0.84);
}
