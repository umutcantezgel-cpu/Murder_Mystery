import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'grund.dart';

/// Ein Instrument: Tonhöhe [f] in Hz, Dauer bis zum Loslassen in Sekunden,
/// Anschlag [v] 0..1. Der Ausklang hängt hinten an.
typedef Instrument = Probe Function(double f, double dauer, double v, KlangZufall z);

double _db(double v) => math.pow(10, v / 20).toDouble();

/// Schlagzeugrauschen: gefilterte Hüllkurve, für Anschlag- und Griffgeräusche.
void _geraeusch(Float64List p, KlangZufall z, double a, double tau, Filter Function() filter, {int ab = 0}) {
  final f = filter();
  final n = math.min(p.length, ab + (tau * 7 * musikRate).round());
  for (var i = ab; i < n; i++) {
    p[i] += f.schritt(z.rauschen()) * a * math.exp(-(i - ab) / (tau * musikRate));
  }
}

// --- Saiten, angeschlagen und gezupft ------------------------------------------

/// Klavier mit Filz zwischen Hammer und Saite: Teiltöne mit echter Dehnung,
/// zweistufigem Ausklang und leichter Schwebung der Saitenchöre.
Probe filzklavier(double f0, double dauer, double v, KlangZufall z) => _klavier(f0, dauer, v, z, filz: 1, los: 0.16);

/// Dasselbe mit getretenem Pedal.
Probe pedalklavier(double f0, double dauer, double v, KlangZufall z) => _klavier(f0, dauer + 1.4, v, z, filz: 1, los: 0.5);

/// Offenes Barklavier: heller, für Soli.
Probe barklavier(double f0, double dauer, double v, KlangZufall z) => _klavier(f0, dauer, v, z, filz: 0.25, los: 0.14);

Probe _klavier(double f0, double dauer, double v, KlangZufall z, {required double filz, required double los}) {
  final m = midiVon(f0);
  final t0 = klemme(18.0 * math.pow(2, -(m - 36) / 22), 1.4, 18);
  final p = Probe.neu(math.min(dauer + los * 7, t0 * 1.1));
  final b = 1.5e-4 * math.pow(2, m > 48 ? (m - 48) / 9 : (48 - m) / 24);
  final fc = (700 + 2600 * v * v) * (1.9 - 0.9 * filz) + f0 * 0.9;
  final lage = klemme((m - 62) / 60, -0.4, 0.4);
  final st = 0.34 * math.pow(v, 1.25);
  for (var n = 1; n <= 40; n++) {
    final f = n * f0 * math.sqrt(1 + b * n * n);
    if (f > 12000) break;
    final a = st * (0.25 + math.sin(math.pi * n * 0.121).abs()) / math.pow(n, 0.75) / (1 + math.pow(f / fc, 2.2));
    if (a < 2e-6) break;
    final t = t0 / (1 + math.pow(f / 1900, 1.25));
    // Drei Saiten je Ton: kleine Verstimmung, ergibt die Schwebung.
    final ver = 0.35 + 0.5 * z.naechste();
    for (var s = 0; s < 2; s++) {
      final cent = s == 0 ? -ver * 0.4 : ver * 0.6;
      final fs = f * math.pow(2, cent / 1200);
      final ph = z.naechste() * 0.6;
      final streu = 0.22 * z.rauschen();
      final l = a * (s == 0 ? 0.62 : 0.38) * (1 - lage * 0.6 + streu), r = a * (s == 0 ? 0.62 : 0.38) * (1 + lage * 0.6 - streu);
      // Schneller erster und langsamer zweiter Ausklang.
      mode(p.l, fs, l * 0.82, t * 0.52, phase: ph);
      mode(p.r, fs, r * 0.82, t * 0.52, phase: ph + 0.25 * z.rauschen());
      mode(p.l, fs, l * 0.3, t * 1.15, phase: ph);
      mode(p.r, fs, r * 0.3, t * 1.15, phase: ph + 0.25 * z.rauschen());
    }
  }
  // Hammer, Filz und Mechanik.
  final h = Float64List(math.min(p.laenge, (0.25 * musikRate).round()));
  _geraeusch(h, z, 0.10 * v * (0.5 + filz * 0.5), 0.014, () => Filter.band(380 + f0 * 0.4, q: 0.8));
  mode(h, 92, 0.05 * v, 0.16);
  mode(h, 171, 0.03 * v, 0.12);
  for (var i = 0; i < h.length; i++) {
    p.l[i] += h[i];
    p.r[i] += h[i];
  }
  daempfe(p, dauer, los);
  kanten(p, ein: 0.0012 + 0.0022 * filz, aus: 0.03);
  return p;
}

/// Allgemeine gezupfte Saite aus Teiltönen.
Float64List _saite(double f0, double laenge, KlangZufall z, {required double zupf, required double hell, required double t60, required double daempf, double dehnung = 5e-5, double gleiten = 0, double a = 0.4, double fMax = 13000}) {
  final p = Float64List((laenge * musikRate).ceil());
  for (var n = 1; n <= 60; n++) {
    final f = n * f0 * math.sqrt(1 + dehnung * n * n);
    if (f > fMax) break;
    final an = a * math.sin(math.pi * n * zupf).abs() / math.pow(n, hell);
    if (an < 1e-6) continue;
    mode(p, f, an, t60 / (1 + math.pow(f / daempf, 1.15)), phase: 0.5 * z.naechste());
  }
  if (gleiten > 0) {
    // Leichtes Absinken der Tonhöhe nach dem Zupfen (verlängertes Lesen).
    final q = Float64List(p.length);
    var pos = 0.0;
    for (var i = 0; i < p.length; i++) {
      final j = pos.floor();
      if (j + 1 >= p.length) break;
      q[i] = p[j] + (p[j + 1] - p[j]) * (pos - j);
      pos += 1 + gleiten * math.exp(-i / (0.035 * musikRate));
    }
    return q;
  }
  return p;
}

/// Roter Faden zwischen zwei Nadeln, gezupft: weich und kurz wie eine Harfe mit
/// Wollhandschuhen, und an der Nadel schnarrt es einen Augenblick mit.
Probe zwirn(double f0, double dauer, double v, KlangZufall z) {
  final p = _saite(f0, dauer + 0.4, z, zupf: 0.27, hell: 1.35 - 0.3 * v, t60: 1.5, daempf: 1500, dehnung: 1.6e-4, gleiten: 0.012, a: 0.42 * (0.5 + 0.5 * v), fMax: 7000);
  final schnarr = Filter.band(3100, q: 1.2);
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    p[i] += schnarr.schritt(p[i] > 0.05 ? p[i] - 0.05 : 0) * 1.6 * math.exp(-t / 0.05);
  }
  _geraeusch(p, z, 0.05 * v, 0.004, () => Filter.band(1900, q: 0.8));
  return Probe.mono(p);
}

/// Kontrabass, gezupft: runder Grundton, hölzerner Körper, Fingergeräusch.
Probe kontrabass(double f0, double dauer, double v, KlangZufall z) {
  final p = _saite(f0, dauer + 0.5, z, zupf: 0.19, hell: 1.15 - 0.25 * v, t60: 3.4, daempf: 420, dehnung: 9e-5, gleiten: 0.006, a: 0.5 * (0.5 + 0.5 * v), fMax: 4200);
  // Der Ton „wächst“ nach dem Zupfen leicht nach.
  final koerper = [Filter.glocke(104, 3.5, q: 1.6), Filter.glocke(210, 3, q: 1.8), Filter.glocke(620, -4, q: 1), Filter.glocke(1500, 2.5, q: 1.4)];
  final finger = Float64List(p.length);
  _geraeusch(finger, z, 0.16 * v, 0.009, () => Filter.band(1300, q: 0.7));
  _geraeusch(finger, z, 0.10 * v, 0.03, () => Filter.band(240, q: 1.2));
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    var x = (p[i] * (0.72 + 0.28 * weich(t / 0.11)) + finger[i]) * 1.5;
    for (final k in koerper) {
      x = k.schritt(x);
    }
    p[i] = math.atan(x * 1.3) / 1.3;
  }
  final q = Probe.mono(p);
  daempfe(q, dauer, 0.07);
  kanten(q, ein: 0.003, aus: 0.02);
  return q;
}

/// Kontrabass, gestrichen und tief: für Schatten und Orgelpunkte.
Probe bassStreicher(double f0, double dauer, double v, KlangZufall z) =>
    _streicher(f0, dauer, v, z, stimmen: 3, an: 0.35, aus: 0.6, hell: 700, breite: 0.35);

/// Pizzicato der Streichergruppe.
Probe pizzicato(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(1.15 * math.pow(2, -(m - 48) / 22), 0.28, 1.4);
  final aus = Probe.neu(t + 0.25);
  for (var s = 0; s < 3; s++) {
    final f = f0 * math.pow(2, z.rauschen() * 5 / 1200);
    final p = _saite(f, t + 0.2, z, zupf: 0.16 + 0.05 * z.naechste(), hell: 1.25 - 0.3 * v, t60: t, daempf: 1100, gleiten: 0.004, a: 0.3 * (0.4 + 0.6 * v), fMax: 7000);
    _geraeusch(p, z, 0.05 * v, 0.006, () => Filter.band(1900, q: 0.8));
    final ab = (z.naechste() * 0.011 * musikRate).round(), l = 0.5 + 0.3 * z.rauschen();
    for (var i = 0; i + ab < aus.laenge && i < p.length; i++) {
      aus.l[i + ab] += p[i] * (1 - l);
      aus.r[i + ab] += p[i] * l;
    }
  }
  for (final k in [aus.l, aus.r]) {
    Filter.glocke(290, 3.5, q: 1.5).lauf(k);
    Filter.glocke(520, 2, q: 2).lauf(k);
  }
  kanten(aus, ein: 0.0015, aus: 0.03);
  return aus;
}

/// Akustische Gitarre, kurz geschlagen und gleich gedämpft („La Pompe“).
Probe schlaggitarre(double f0, double dauer, double v, KlangZufall z) {
  final p = _saite(f0, math.min(dauer, 0.35) + 0.12, z, zupf: 0.13, hell: 0.95 - 0.2 * v, t60: 1.1, daempf: 2600, gleiten: 0.003, a: 0.22 * (0.4 + 0.6 * v), fMax: 9000);
  _geraeusch(p, z, 0.09 * v, 0.007, () => Filter.band(2800, q: 0.6));
  Filter.glocke(115, 2, q: 1.5).lauf(p);
  Filter.glocke(230, 3, q: 1.6).lauf(p);
  Filter.glocke(2900, 3, q: 1).lauf(p);
  final q = Probe.mono(p);
  daempfe(q, math.min(dauer, 0.35), 0.03);
  kanten(q, ein: 0.001, aus: 0.02);
  return q;
}

/// Oud: bundlose Laute mit doppelten Darmsaiten, dunkel und trocken; das Paar
/// ist nie ganz gleich gestimmt, das Plektrum schlägt hörbar auf.
Probe oud(double f0, double dauer, double v, KlangZufall z) {
  final t = klemme(1.7 * math.pow(2, -(midiVon(f0) - 45) / 20), 0.45, 2.2);
  final p = Float64List(((t + 0.3) * musikRate).ceil());
  final cent = 3.0 + 2.5 * z.naechste();
  for (final (g, um) in [(1.0, -cent / 2), (0.8, cent / 2)]) {
    final s = _saite(f0 * math.pow(2, um / 1200), t + 0.15, z, zupf: 0.11 + 0.03 * z.naechste(), hell: 1.12 - 0.28 * v, t60: t, daempf: 1500, gleiten: 0.0035, a: 0.24 * (0.4 + 0.6 * v), fMax: 7500);
    final ab = um > 0 ? (0.004 * musikRate).round() : 0;
    for (var i = 0; i < s.length && i + ab < p.length; i++) {
      p[i + ab] += s[i] * g;
    }
  }
  _geraeusch(p, z, 0.11 * v, 0.005, () => Filter.band(2300, q: 0.7));
  _geraeusch(p, z, 0.07 * v, 0.018, () => Filter.band(330, q: 1.3));
  for (final k in [Filter.glocke(135, 3.5, q: 1.7), Filter.glocke(310, 3, q: 1.6), Filter.glocke(780, 2, q: 1.4), Filter.glocke(3600, -3, q: 0.8)]) {
    k.lauf(p);
  }
  final q = Probe.mono(p);
  daempfe(q, dauer + 0.25, 0.12);
  kanten(q, ein: 0.0012, aus: 0.03);
  return q;
}

/// Zither: Stahl über flachem Holz, mit dem Ring angerissen; was klingt, klingt lange.
Probe zither(double f0, double dauer, double v, KlangZufall z) {
  final t = klemme(4.2 * math.pow(2, -(midiVon(f0) - 48) / 26), 0.9, 4.5);
  final p = _saite(f0, math.min(dauer + 1.4, t), z, zupf: 0.09, hell: 0.92 - 0.3 * v, t60: t, daempf: 2700, dehnung: 6e-5, gleiten: 0.0012, a: 0.26 * (0.4 + 0.6 * v), fMax: 11000);
  _geraeusch(p, z, 0.075 * v, 0.003, () => Filter.band(3900, q: 0.7));
  for (final k in [Filter.glocke(210, 3, q: 1.5), Filter.glocke(480, 2, q: 1.8), Filter.glocke(3100, 2.5, q: 1)]) {
    k.lauf(p);
  }
  final q = Probe.mono(p);
  daempfe(q, dauer + 0.5, 0.4);
  kanten(q, ein: 0.0008, aus: 0.04);
  return q;
}

/// Mandoline: Kurze Töne sind einmal gezupft, lange zittern, weil die Saite
/// sonst zu schnell verklänge. Das Zittern fängt ruhig an und wird dichter.
Probe mandoline(double f0, double dauer, double v, KlangZufall z) {
  final n = ((dauer + 0.5) * musikRate).ceil(), p = Float64List(n);
  var t = 0.0, schlag = 0;
  while (t < math.max(0.01, dauer - 0.05)) {
    final s = _saite(f0 * math.pow(2, 4 * z.rauschen() / 1200), 0.45, z, zupf: 0.1 + 0.03 * z.naechste(), hell: 0.95 - 0.25 * v, t60: 0.75, daempf: 2900, a: 0.2 * (0.4 + 0.6 * v) * (schlag == 0 ? 1 : 0.62 + 0.2 * math.sin(math.pi * t / dauer) + 0.08 * z.rauschen()), fMax: 10500);
    _geraeusch(s, z, 0.05 * v * (schlag == 0 ? 1 : 0.6), 0.0022, () => Filter.band(4200, q: 0.8));
    final ab = (t * musikRate).round();
    for (var i = 0; i < s.length && ab + i < n; i++) {
      p[ab + i] += s[i];
    }
    if (dauer < 0.42) break;
    schlag++;
    t += (schlag == 1 ? 0.13 : 0.083) * (1 + 0.07 * z.rauschen());
  }
  for (final k in [Filter.glocke(330, 3, q: 1.5), Filter.glocke(720, 2.5, q: 1.7), Filter.hoch(150)]) {
    k.lauf(p);
  }
  final q = Probe.mono(p);
  daempfe(q, dauer, 0.12);
  kanten(q, ein: 0.0008, aus: 0.04);
  return q;
}

/// E-Gitarre mit weichem Hals-Tonabnehmer; Tremolo und Federhall kommen im Bus.
Probe twanggitarre(double f0, double dauer, double v, KlangZufall z) {
  final p = _saite(f0, dauer + 0.9, z, zupf: 0.17, hell: 0.8 - 0.15 * v, t60: 5.5, daempf: 2100, dehnung: 1.2e-4, gleiten: 0.0045, a: 0.3 * (0.45 + 0.55 * v), fMax: 7500);
  _geraeusch(p, z, 0.06 * v, 0.004, () => Filter.band(2600, q: 1));
  final vib = Wanderer(z, 3);
  final amp = [Filter.glocke(180, 2.5, q: 1), Filter.glocke(850, -2.5, q: 1), Filter.glocke(2500, 4.5, q: 1.2), Filter.tief(4600)];
  for (var i = 0; i < p.length; i++) {
    var x = p[i] * (1 + 0.03 * vib.schritt());
    for (final k in amp) {
      x = k.schritt(x);
    }
    // Röhre: rund und leicht unsymmetrisch.
    p[i] = math.atan(1.9 * x + 0.12 * x * x) / 1.9;
  }
  final q = Probe.mono(p);
  daempfe(q, dauer, 0.28);
  kanten(q, ein: 0.001, aus: 0.03);
  return q;
}

/// Cembalo: zwei Register (8 und 4 Fuß), harter Kiel, trockener Abfall.
Probe cembalo(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(5.2 * math.pow(2, -(m - 36) / 24), 1.0, 6);
  final n = dauer + 0.35;
  final a = _saite(f0, n, z, zupf: 0.11, hell: 0.42, t60: t, daempf: 4200, dehnung: 4e-5, a: 0.13, fMax: 14500);
  final b = _saite(f0 * math.pow(2, 2.2 / 1200), n, z, zupf: 0.155, hell: 0.48, t60: t * 0.9, daempf: 4400, dehnung: 4e-5, a: 0.11, fMax: 14500);
  final c = _saite(f0 * 2.0012, n, z, zupf: 0.14, hell: 0.6, t60: t * 0.6, daempf: 4400, a: 0.05, fMax: 14500);
  for (final p in [a, b]) {
    _geraeusch(p, z, 0.055, 0.0028, () => Filter.band(3600, q: 0.6));
    // Der Springer fällt zurück.
    final los = (dauer * musikRate).round();
    if (los < p.length) _geraeusch(p, z, 0.018, 0.008, () => Filter.band(1700, q: 0.8), ab: los);
  }
  final q = Probe(Float64List(a.length), Float64List(a.length));
  final lage = klemme((m - 60) / 70, -0.35, 0.35);
  for (var i = 0; i < a.length; i++) {
    q.l[i] = a[i] * (0.9 - lage) + b[i] * (0.4 - lage * 0.5) + c[i] * 0.6;
    q.r[i] = b[i] * (0.9 + lage) + a[i] * (0.4 + lage * 0.5) + c[i] * 0.6;
  }
  for (final k in [q.l, q.r]) {
    Filter.glocke(420, 2, q: 1.2).lauf(k);
    Filter.hochRegal(7000, -5).lauf(k);
  }
  daempfe(q, dauer, 0.045);
  kanten(q, ein: 0.0004, aus: 0.02);
  return q;
}

/// Harfe: weich gezupft, langer Ausklang.
Probe harfe(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(6.5 * math.pow(2, -(m - 40) / 22), 0.9, 7);
  final p = _saite(f0, math.min(dauer + 2.2, t), z, zupf: 0.36, hell: 1.35 - 0.3 * v, t60: t, daempf: 1700, a: 0.42 * (0.4 + 0.6 * v), fMax: 8000);
  _geraeusch(p, z, 0.03 * v, 0.008, () => Filter.band(900, q: 0.8));
  Filter.glocke(250, 2.5, q: 1).lauf(p);
  final q = Probe.mono(p);
  daempfe(q, dauer + 1.2, 0.5);
  kanten(q, ein: 0.002, aus: 0.05);
  return q;
}

// --- Stäbe, Glocken --------------------------------------------------------------

/// Stabspiel aus Moden: (Verhältnis, Stärke, Nachhall in Sekunden).
Probe _staebe(double f0, double v, KlangZufall z, List<(double, double, double)> moden, {double a = 0.5, double dauer = 6, double schlegel = 0.04, double schlegelF = 700}) {
  final laengst = moden.map((m) => m.$3).reduce(math.max);
  final p = Probe.neu(math.min(dauer, laengst * 1.05));
  for (final (r, s, t) in moden) {
    final f = f0 * r * (1 + z.rauschen() * 0.0004);
    final ph = z.naechste() * 6.28;
    final k = a * s * (r > 1.5 ? math.pow(v, 0.8) : 1) * (0.35 + 0.65 * v);
    final l = 0.15 * z.rauschen();
    mode(p.l, f, k * (1 - l), t, phase: ph);
    mode(p.r, f, k * (1 + l), t, phase: ph + 0.4 * z.rauschen());
  }
  _geraeusch(p.l, z, schlegel * v, 0.006, () => Filter.band(schlegelF, q: 0.9));
  _geraeusch(p.r, z, schlegel * v, 0.006, () => Filter.band(schlegelF, q: 0.9));
  return p;
}

/// Vibraphon: Grundton, Doppeloktave und ein kurzer hoher Teilton. Das
/// Tremolo des Motors kommt im Bus.
Probe vibraphon(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(7.5 * math.pow(2, -(m - 53) / 17), 1.4, 8);
  final p = _staebe(f0, v, z, [(1, 1, t), (3.99, 0.16, t * 0.28), (10.1, 0.045, 0.12)], a: 0.5, dauer: math.min(dauer + 1.6, t), schlegel: 0.03, schlegelF: 480);
  daempfe(p, dauer + 0.25, 0.3);
  kanten(p, ein: 0.003, aus: 0.05);
  return p;
}

/// Xylophon: Palisander und harte Schlegel, jeder Ton ist sofort wieder weg.
Probe xylophon(double f0, double dauer, double v, KlangZufall z) {
  final kurz = klemme(0.42 * math.pow(2, -(midiVon(f0) - 72) / 24), 0.12, 0.7);
  final p = _staebe(f0, v, z, [(1, 1, kurz), (3.0, 0.42, kurz * 0.5), (6.2, 0.16, kurz * 0.25), (9.9, 0.05, 0.03)], a: 0.55, schlegel: 0.16, schlegelF: 2600);
  kanten(p, ein: 0.0006, aus: 0.03);
  return p;
}

/// Celesta: Stahlplatten über Holzresonatoren, mild.
Probe celesta(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(3.2 * math.pow(2, -(m - 72) / 20), 0.7, 3.6);
  final p = _staebe(f0, v, z, [(1, 1, t), (2.003, 0.2, t * 0.6), (4.1, 0.12, t * 0.3), (6.9, 0.05, 0.16), (11.3, 0.02, 0.07)], a: 0.45, dauer: t, schlegel: 0.05, schlegelF: 1500);
  kanten(p, ein: 0.0012, aus: 0.04);
  return p;
}

/// Spieluhr: gezupfte Zungen, hell, mit Klick und winziger Verstimmung.
Probe spieluhr(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(2.4 * math.pow(2, -(m - 72) / 18), 0.5, 3);
  final f = f0 * math.pow(2, z.rauschen() * 6 / 1200);
  final p = _staebe(f, v, z, [(1, 1, t), (2.0, 0.1, t * 0.4), (6.27, 0.22, t * 0.22), (17.55, 0.06, 0.05)], a: 0.42, dauer: t, schlegel: 0.07, schlegelF: 3800);
  kanten(p, ein: 0.0006, aus: 0.04);
  return p;
}

/// Röhrenglocke, wie eine ferne Kirche.
Probe glockeRohr(double f0, double dauer, double v, KlangZufall z) {
  final p = _staebe(f0, v, z, [(0.5, 0.35, 7), (1, 0.7, 6), (1.19, 0.38, 4.6), (1.5, 0.25, 3.8), (2, 0.55, 3.4), (2.52, 0.2, 2.2), (3.01, 0.22, 1.9), (4.1, 0.14, 1.2), (5.4, 0.09, 0.7), (6.8, 0.05, 0.4)],
      a: 0.28, dauer: 8, schlegel: 0.05, schlegelF: 1300);
  kanten(p, ein: 0.002, aus: 0.3);
  return p;
}

/// Heizungsrohr, mit dem Schraubenschlüssel angeschlagen: trockener Knall, dann
/// ein Ton, der durch vier Stockwerke geht.
Probe heizrohr(double f0, double dauer, double v, KlangZufall z) {
  final p = _staebe(f0, v, z, const [(1, 0.9, 1.5), (2.003, 0.6, 1.0), (2.76, 0.3, 0.5), (5.4, 0.16, 0.22), (8.93, 0.07, 0.12)], a: 0.4, dauer: 1.6, schlegel: 0.16, schlegelF: 2700);
  kanten(p, ein: 0.0006, aus: 0.06);
  return p;
}

/// E-Piano mit Stimmgabeln: Glocke im Anschlag, unsymmetrischer Tonabnehmer.
Probe epiano(double f0, double dauer, double v, KlangZufall z) {
  final m = midiVon(f0);
  final t = klemme(6.0 * math.pow(2, -(m - 48) / 24), 1.2, 8);
  final n = math.min(dauer + 0.6, t);
  final x = Float64List((n * musikRate).ceil());
  mode(x, f0, 0.55, t);
  mode(x, f0 * 1.0007, 0.2, t * 0.7, phase: 1);
  final g = Float64List(x.length);
  mode(g, f0 * 6.27, 0.12 * v * v, 0.32);
  mode(g, f0 * 17.5 > 9000 ? 9000 : f0 * 17.5, 0.03 * v * v, 0.06);
  _geraeusch(g, z, 0.03 * v, 0.005, () => Filter.band(900, q: 0.7));
  final druck = 0.35 + 1.5 * v;
  final tp = Filter.tief(4800);
  for (var i = 0; i < x.length; i++) {
    final u = x[i] * druck;
    // Abstand zum Tonabnehmer: gerade Teiltöne wachsen mit dem Anschlag.
    final y = u / math.sqrt(1 + 0.8 * u * u) + 0.32 * u * u * math.exp(-u * u);
    x[i] = tp.schritt(y * 0.42 / math.pow(druck, 0.55) + g[i]);
  }
  Filter.hoch(45).lauf(x);
  final p = Probe.mono(x);
  daempfe(p, dauer, 0.12);
  kanten(p, ein: 0.0015, aus: 0.03);
  return p;
}

// --- Gestrichen, geblasen, gesungen ------------------------------------------------

Probe _streicher(double f0, double dauer, double v, KlangZufall z,
    {int stimmen = 6, double an = 0.3, double aus = 0.5, double hell = 1800, double breite = 0.9, double tremolo = 0, double vibrato = 1}) {
  final n = ((dauer + aus * 2.2) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  final los = dauer * musikRate;
  for (var s = 0; s < stimmen; s++) {
    final osz = Schwinger(z.naechste());
    final cent = (s - (stimmen - 1) / 2) / stimmen * 13 + z.rauschen() * 3;
    final vf = 5.1 + z.rauschen() * 0.7, vt = (5 + 4 * z.naechste()) * vibrato;
    final drift = Wanderer(z, 1.7), bogen = Wanderer(z, 9), druck = Wanderer(z, 2.3);
    final tf = 8.2 + z.rauschen() * 1.6;
    var tp = z.naechste();
    final f1 = Filter.tief(hell * (0.75 + 0.6 * v) + f0 * 1.4, q: 0.6), f2 = Glatt(hell * 2.6 + f0 * 2);
    final hp = Filter.hoch(math.max(40, f0 * 0.7));
    final rausch = Filter.band(2600, q: 0.7);
    final l = 0.5 + (stimmen == 1 ? 0 : (s / (stimmen - 1) - 0.5) * breite);
    final gl = math.cos(l * math.pi / 2), gr = math.sin(l * math.pi / 2);
    final versatz = z.naechste() * 0.03;
    var fk = f0;
    var h = 0.0;
    final kAn = 1 / (an * musikRate), tauAus = math.exp(-1 / (aus * 0.42 * musikRate));
    for (var i = 0; i < n; i++) {
      final t = i / musikRate - versatz;
      if (i & 15 == 0) {
        final vib = math.sin(zweiPi * vf * t) * vt * weich((t - 0.25) / 0.7);
        fk = f0 * math.pow(2, (cent + vib + drift.schritt() * 3) / 1200);
        for (var k = 0; k < 15; k++) {
          drift.schritt();
        }
      }
      if (i < los) {
        h = t <= 0 ? 0 : weich(t * musikRate * kAn);
      } else {
        h *= tauAus;
      }
      var g = h * (0.88 + 0.12 * druck.schritt());
      if (tremolo > 0) {
        tp += tf / musikRate;
        if (tp >= 1) tp -= 1;
        // Bogenwechsel: jede Hälfte ein kurzer neuer Strich.
        final w = (tp * 2) % 1;
        g *= 1 - tremolo * (0.75 * math.exp(-w * 7) + 0.35 * w);
      }
      var x = osz.saege(fk) + rausch.schritt(z.rauschen()) * 0.07 * (0.7 + 0.3 * bogen.schritt());
      x = hp.schritt(f2.schritt(f1.schritt(x))) * g;
      p.l[i] += x * gl;
      p.r[i] += x * gr;
    }
  }
  final k = 0.55 / math.sqrt(stimmen) * (0.35 + 0.65 * v);
  for (final x in [p.l, p.r]) {
    // Körper der Instrumente.
    final e = [Filter.glocke(290, 2.5, q: 1.3), Filter.glocke(480, 2, q: 1.8), Filter.glocke(1150, -2.5, q: 1), Filter.glocke(2700, 2.5, q: 1)];
    for (var i = 0; i < n; i++) {
      var y = x[i] * k;
      for (final f in e) {
        y = f.schritt(y);
      }
      x[i] = y;
    }
  }
  kanten(p, ein: 0.004, aus: 0.05);
  return p;
}

/// Streichergruppe, breit und weich.
Probe streicher(double f0, double dauer, double v, KlangZufall z) => _streicher(f0, dauer, v, z, an: 0.42, aus: 0.7);

/// Mit Dämpfer: dunkler, für Flächen unter Gesprächen.
Probe gedaempfteStreicher(double f0, double dauer, double v, KlangZufall z) => _streicher(f0, dauer, v, z, an: 0.8, aus: 1.1, hell: 850);

/// Bogentremolo: Zittern der ganzen Gruppe.
Probe zitterstreicher(double f0, double dauer, double v, KlangZufall z) =>
    _streicher(f0, dauer, v, z, an: 0.25, aus: 0.35, hell: 1500, tremolo: 0.85, vibrato: 0.3);

/// Kurze, trockene Streichernoten.
Probe staccato(double f0, double dauer, double v, KlangZufall z) =>
    _streicher(f0, math.min(dauer, 0.14), v, z, an: 0.018, aus: 0.16, hell: 1900, vibrato: 0);

/// Chor auf „uh“ oder „ah“: Stimmen aus Sägezahn durch Formantfilter.
Probe chorUh(double f0, double dauer, double v, KlangZufall z) => _chor(f0, dauer, v, z, const [(310, 1, 5), (820, 0.22, 7), (2350, 0.03, 9)]);
Probe chorAh(double f0, double dauer, double v, KlangZufall z) => _chor(f0, dauer, v, z, const [(700, 1, 5), (1120, 0.55, 7), (2500, 0.12, 9), (3400, 0.05, 9)]);

Probe _chor(double f0, double dauer, double v, KlangZufall z, List<(double, double, double)> formanten) {
  const aus = 0.8;
  final n = ((dauer + aus * 2) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  const stimmen = 7;
  for (var s = 0; s < stimmen; s++) {
    final osz = Schwinger(z.naechste());
    final cent = z.rauschen() * 11, vf = 4.9 + z.rauschen() * 0.7, vt = 9 + 8 * z.naechste();
    final drift = Wanderer(z, 2), l = s / (stimmen - 1);
    final fil = [for (final (f, _, q) in formanten) Filter.band(f * (1 + z.rauschen() * 0.05), q: q)];
    final hauch = Filter.band(1900, q: 0.6);
    final tilt = Glatt(1400);
    final an = 0.55 + 0.3 * z.naechste(), vers = z.naechste() * 0.06;
    final gl = math.cos((0.1 + 0.8 * l) * math.pi / 2), gr = math.sin((0.1 + 0.8 * l) * math.pi / 2);
    final los = dauer * musikRate, tau = math.exp(-1 / (aus * 0.4 * musikRate));
    var fk = f0, h = 0.0;
    for (var i = 0; i < n; i++) {
      final t = i / musikRate - vers;
      final d = drift.schritt();
      if (i & 15 == 0) fk = f0 * math.pow(2, (cent + 5 * d + vt * math.sin(zweiPi * vf * t) * weich((t - 0.3) / 0.8)) / 1200);
      if (i < los) {
        h = weich(t / an);
      } else {
        h *= tau;
      }
      final q = tilt.schritt(osz.saege(fk)) * 1.4;
      var x = 0.12 * q;
      for (var k = 0; k < fil.length; k++) {
        x += fil[k].schritt(q) * formanten[k].$2;
      }
      x = (x + hauch.schritt(z.rauschen()) * 0.012) * h;
      p.l[i] += x * gl;
      p.r[i] += x * gr;
    }
  }
  final k = 0.5 * (0.4 + 0.6 * v);
  for (var i = 0; i < n; i++) {
    p.l[i] *= k;
    p.r[i] *= k;
  }
  kanten(p, ein: 0.004, aus: 0.05);
  return p;
}

/// Orgel mit weichen Flötenregistern (16, 8, 4 Fuß und Quinte).
Probe orgel(double f0, double dauer, double v, KlangZufall z) {
  final n = ((dauer + 0.5) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  const reg = [(0.5, 0.55), (1.0, 1.0), (2.0, 0.42), (3.0, 0.12), (4.0, 0.14), (6.0, 0.03)];
  for (final (r, a) in reg) {
    for (var s = 0; s < 2; s++) {
      final f = f0 * r * math.pow(2, (s == 0 ? -1.4 : 1.4) / 1200 * (1 + z.naechste()));
      final o = Schwinger(z.naechste());
      final wind = Wanderer(z, 3);
      final an = 0.035 + 0.05 / r;
      for (var i = 0; i < n; i++) {
        final t = i / musikRate;
        final h = weich(t / an) * (t > dauer ? math.exp(-(t - dauer) / 0.07) : 1);
        final x = o.sinus(f) * a * h * 0.16 * (1 + 0.04 * wind.schritt()) * (0.5 + 0.5 * v);
        if (s == 0) {
          p.l[i] += x;
          p.r[i] += x * 0.45;
        } else {
          p.r[i] += x;
          p.l[i] += x * 0.45;
        }
      }
    }
  }
  _geraeusch(p.l, z, 0.02, 0.03, () => Filter.band(f0 * 4, q: 2));
  _geraeusch(p.r, z, 0.02, 0.03, () => Filter.band(f0 * 4, q: 2));
  kanten(p, ein: 0.004, aus: 0.03);
  return p;
}

/// Blechsatz eines Studioorchesters (Posaunen und Trompeten): Der Ton rutscht
/// kurz von unten an, und je härter er angeblasen wird, desto heller strahlt er.
Probe blech(double f0, double dauer, double v, KlangZufall z) {
  final n = ((dauer + 0.25) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  const stimmen = 3;
  for (var s = 0; s < stimmen; s++) {
    final o = Schwinger(z.naechste());
    final lp = Leiter();
    final hp = Filter.hoch(math.max(60, f0 * 0.6)), dose = Filter.glocke(1350, 4, q: 0.9);
    final cent = (s - 1) * 6 + 3 * z.rauschen(), anlauf = -70 - 40 * z.naechste();
    final lippe = Wanderer(z, 5);
    final versatz = 0.012 * z.naechste();
    final l = 0.5 + (s - 1) * 0.28;
    final gl = math.cos(l * math.pi / 2), gr = math.sin(l * math.pi / 2);
    for (var i = 0; i < n; i++) {
      final t = i / musikRate - versatz;
      if (t < 0) continue;
      final vib = t > 0.35 ? 9 * math.sin(zweiPi * 5.3 * t + s) * weich((t - 0.35) / 0.5) : 0.0;
      final f = f0 * math.pow(2, (cent + anlauf * math.exp(-t / 0.028) + vib + 3 * lippe.schritt()) / 1200);
      var h = weich(t / 0.03) * (0.72 + 0.28 * math.exp(-t / 0.14));
      if (t > dauer) h *= math.exp(-(t - dauer) / 0.035);
      // Der Klang öffnet sich mit dem Druck.
      final offen = f0 * 1.6 + (700 + 5200 * v * v) * h * (0.75 + 0.25 * math.exp(-t / 0.1));
      final x = dose.schritt(hp.schritt(lp.tief(o.saege(f.toDouble()), offen, 0.75))) * h * 0.2 * (0.3 + 0.7 * v);
      p.l[i] += x * gl;
      p.r[i] += x * gr;
    }
  }
  kanten(p, ein: 0.003, aus: 0.03);
  return p;
}

/// Testton eines Senders: ein reiner Sinus, der weich ein- und ausgeblendet wird.
Probe testton(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List(((dauer + 0.05) * musikRate).ceil());
  final o = Schwinger();
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    p[i] = (o.sinus(f0) + 0.03 * math.sin(zweiPi * 50 * t)) * 0.25 * v * weich(t / 0.4) * weich((dauer - t) / 0.4);
  }
  return Probe.mono(p);
}

/// Musette-Akkordeon: drei Zungen, zwei davon verstimmt.
Probe akkordeon(double f0, double dauer, double v, KlangZufall z) {
  final n = ((dauer + 0.22) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  const zungen = [(0.0, 0.5, 1.0), (11.0, 0.15, 0.8), (-9.0, 0.85, 0.8)];
  for (final (cent, lage, a) in zungen) {
    final o = Schwinger(z.naechste());
    final f = f0 * math.pow(2, (cent + z.rauschen()) / 1200);
    final tp = Filter.tief(1900 + 2200 * v + f0, q: 0.8), balg = Wanderer(z, 1.2);
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      final h = weich(t / 0.05) * (t > dauer ? math.exp(-(t - dauer) / 0.04) : 1) * (0.9 + 0.1 * balg.schritt());
      final x = tp.schritt(o.puls(f, 0.32)) * h * a * 0.13 * (0.4 + 0.6 * v);
      p.l[i] += x * math.cos(lage * math.pi / 2);
      p.r[i] += x * math.sin(lage * math.pi / 2);
    }
  }
  for (final x in [p.l, p.r]) {
    Filter.hoch(120).lauf(x);
    Filter.glocke(900, 2.5, q: 1).lauf(x);
  }
  kanten(p, ein: 0.003, aus: 0.02);
  return p;
}

/// Harmonium: schmale, näselnde Zungen, die sich Zeit lassen, und ein Balg,
/// dem man das Treten anhört.
Probe harmonium(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List(((dauer + 0.45) * musikRate).ceil());
  final o = Schwinger(z.naechste()), o2 = Schwinger(z.naechste());
  final tp = Filter.tief(1000 + 500 * v + 1.6 * f0, q: 0.7), nase = Filter.glocke(1150, 4, q: 1.2), balg = Wanderer(z, 1.6);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, h = weich(s / 0.16) * (s > dauer ? math.exp(-(s - dauer) / 0.09) : 1) * (0.88 + 0.12 * balg.schritt());
    p[i] = 0.16 * (0.4 + 0.6 * v) * h * nase.schritt(tp.schritt(o.puls(f0, 0.28) + 0.55 * o2.puls(f0 * 1.0028, 0.4)));
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.003, aus: 0.03);
  return q;
}

// --- Einstimmige Linien (gebunden) --------------------------------------------------

/// Ein Ton einer Linie: Beginn und Dauer in Sekunden, Frequenz, Anschlag.
class LinienTon {
  const LinienTon(this.ab, this.dauer, this.f, this.v);
  final double ab, dauer, f, v;
}

/// Spielweise einer einstimmigen, gebundenen Stimme.
enum LinienArt { trompete, klarinette, cello, geige, theremin, altflote, fagott, pfeifen, summen }

/// Rendert eine ganze Linie am Stück: Töne, die sich berühren, werden gebunden
/// und die Tonhöhe gleitet; nach Pausen setzt der Ton neu an.
Probe linie(List<LinienTon> toene, LinienArt art, KlangZufall z) {
  final ende = toene.map((t) => t.ab + t.dauer).reduce(math.max) + 1.2;
  final n = (ende * musikRate).ceil();
  final aus = Float64List(n);
  final (gleit, an, los, vibHz, vibCent, vibAb) = switch (art) {
    LinienArt.trompete => (0.028, 0.045, 0.09, 5.3, 16.0, 0.42),
    LinienArt.klarinette => (0.016, 0.04, 0.07, 4.8, 7.0, 0.5),
    LinienArt.cello => (0.045, 0.13, 0.22, 5.4, 19.0, 0.28),
    LinienArt.geige => (0.03, 0.09, 0.17, 5.9, 16.0, 0.22),
    LinienArt.theremin => (0.085, 0.16, 0.3, 5.8, 32.0, 0.2),
    LinienArt.altflote => (0.02, 0.07, 0.1, 4.6, 10.0, 0.35),
    LinienArt.fagott => (0.014, 0.03, 0.06, 5.0, 8.0, 0.45),
    LinienArt.pfeifen => (0.03, 0.045, 0.06, 5.6, 20.0, 0.22),
    LinienArt.summen => (0.05, 0.08, 0.13, 5.1, 15.0, 0.4),
  };
  // Teilton-Gerüst der Bläser.
  const hMax = 26;
  final amp = Float64List(hMax + 1), zielA = Float64List(hMax + 1);
  void spektrum(double f, double hell) {
    for (var k = 1; k <= hMax; k++) {
      final fk = f * k;
      if (fk > 11000) {
        zielA[k] = 0;
        continue;
      }
      double g(double m, double b) => math.exp(-math.pow((fk - m) / b, 2));
      zielA[k] = switch (art) {
        // Harmon-Dämpfer: schwacher Grundton, zwei nasale Buckel.
        LinienArt.trompete => (0.30 * math.pow(k, -0.9) + (0.55 * g(1550, 620) + 0.34 * g(2900, 900) + 0.08 * g(5200, 1500)) * math.pow(hell, 0.55 + fk / 5200)) * 0.5,
        LinienArt.klarinette => (k.isOdd ? 1.0 : 0.10 + 0.25 * weich((fk - 1500) / 2000)) * math.pow(k, -1.15) * math.pow(hell, (k - 1) * 0.16) * 0.62,
        LinienArt.altflote => (k == 1 ? 1.0 : k == 2 ? 0.34 : k == 3 ? 0.10 : 0.05 / k) * math.pow(hell, (k - 1) * 0.5) * 0.7,
        LinienArt.theremin => (k == 1 ? 1.0 : k == 2 ? 0.17 : k == 3 ? 0.05 : 0) * 0.6,
        // Doppelrohr: Der Grundton ist schwach, die Nase sitzt bei 480 und 1150 Hz.
        LinienArt.fagott => (0.1 * math.pow(k, -0.6) + 0.5 * g(480, 230) + 0.2 * g(1150, 380) * math.pow(hell, 0.6) + 0.06 * g(2100, 700) * hell) * 0.7,
        // Zwei Lippen: fast nur der Grundton.
        LinienArt.pfeifen => (k == 1 ? 1.0 : k == 2 ? 0.035 : 0) * 0.62,
        // Geschlossener Mund: Der Grundton brummt, darüber nur die Nase.
        LinienArt.summen => ((0.25 + g(230, 200)) * math.pow(k, -1.1) + 0.075 * g(1000, 260) + 0.03 * g(2250, 420) * hell) * 0.62,
        LinienArt.cello || LinienArt.geige => 0,
      };
    }
  }

  final saege = Schwinger(z.naechste());
  final streicht = art == LinienArt.cello || art == LinienArt.geige;
  // Geige: Luftresonanz bei 280 Hz, Holz um 460 und 550 Hz, Glanz des Stegs bei 2,6 kHz.
  final koerper = art == LinienArt.geige
      ? [Filter.glocke(280, 4, q: 2.4), Filter.glocke(460, 3, q: 2.6), Filter.glocke(550, 2.5, q: 2.6), Filter.glocke(1400, -5, q: 1.1), Filter.glocke(2600, 4.5, q: 1.2), Filter.tief(6200), Filter.hoch(170)]
      : [Filter.glocke(230, 4, q: 2.2), Filter.glocke(430, 3.5, q: 2.4), Filter.glocke(700, 2, q: 2), Filter.glocke(1250, -4, q: 1.2), Filter.glocke(2300, 4, q: 1.6), Filter.tief(4200), Filter.hoch(75)];
  final cTief = Filter.tief(1900, q: 0.6);
  final atem = switch (art) {
    LinienArt.trompete => Filter.band(2600, q: 0.8),
    LinienArt.altflote => Filter.band(1700, q: 0.7),
    LinienArt.pfeifen => Filter.band(1900, q: 1.1),
    _ => Filter.band(2100, q: 0.7),
  };
  final atemA = switch (art) { LinienArt.trompete => 0.02, LinienArt.klarinette => 0.008, LinienArt.altflote => 0.055, LinienArt.fagott => 0.012, LinienArt.cello => 0.03, LinienArt.geige => 0.022, LinienArt.theremin => 0.0, LinienArt.pfeifen => 0.05, LinienArt.summen => 0.012 };
  final drift = Wanderer(z, 2.2), druck = Wanderer(z, 3.1);
  var phase = 0.0, h = 0.0, fJetzt = toene.first.f, seit = 0.0, vJetzt = toene.first.v;
  var idx = -1;
  final kGl = 1 - math.exp(-1 / (gleit * musikRate));
  final kLos = math.exp(-1 / (los * musikRate));
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    while (idx + 1 < toene.length && toene[idx + 1].ab <= t) {
      idx++;
      final neu = toene[idx];
      final gebunden = idx > 0 && toene[idx - 1].ab + toene[idx - 1].dauer >= neu.ab - 0.03 && h > 0.05;
      // Trompete und Theremin schleifen von unten an.
      if (!gebunden) fJetzt = neu.f * (art == LinienArt.trompete ? 0.975 : art == LinienArt.theremin ? 0.93 : streicht ? 0.985 : 1);
      seit = gebunden ? 0.12 : 0;
    }
    if (idx < 0) continue;
    final ton = toene[idx];
    final klingt = t < ton.ab + ton.dauer;
    seit += 1 / musikRate;
    fJetzt += (ton.f - fJetzt) * kGl;
    vJetzt += (ton.v - vJetzt) * 0.0006;
    if (klingt) {
      h += (1 - h) * (1 - math.exp(-1 / (an * 0.5 * musikRate)));
    } else {
      h *= kLos;
      if (h < 1e-5) continue;
    }
    final d = drift.schritt();
    final vib = vibCent * weich((seit - vibAb) / 0.5) * math.sin(zweiPi * vibHz * t + 0.6 * d);
    final f = fJetzt * math.pow(2, (vib + 3.5 * d) / 1200);
    // Schwellton: lange Töne wachsen erst und lassen dann nach.
    final x = klemme(seit / math.max(0.3, ton.dauer), 0, 1.2);
    final bogen = 0.82 + 0.18 * math.sin(math.pi * klemme(x * 1.1, 0, 1)) + 0.05 * druck.schritt();
    final laut = h * (0.35 + 0.65 * vJetzt) * bogen;
    double y;
    if (streicht) {
      if (i & 63 == 0) cTief.stimme(Filter.tief((art == LinienArt.geige ? 1300 : 900) + 2300 * laut + f, q: 0.6));
      y = cTief.schritt(saege.saege(f)) * 0.5 + atem.schritt(z.rauschen()) * atemA;
      for (final k in koerper) {
        y = k.schritt(y);
      }
      y *= laut;
    } else {
      if (i & 63 == 0) spektrum(f, klemme(laut * 1.05, 0.05, 1));
      phase += f / musikRate;
      if (phase >= 1) phase -= 1;
      final c2 = 2 * math.cos(zweiPi * phase);
      var s1 = math.sin(zweiPi * phase), s0 = 0.0;
      y = 0;
      for (var k = 1; k <= hMax; k++) {
        amp[k] += (zielA[k] - amp[k]) * 0.004;
        y += s1 * amp[k];
        final s2 = c2 * s1 - s0;
        s0 = s1;
        s1 = s2;
      }
      y = (y + atem.schritt(z.rauschen()) * atemA) * laut;
    }
    aus[i] = y * 0.6;
  }
  final p = Probe.mono(aus);
  kanten(p, ein: 0.003, aus: 0.05);
  return p;
}

// --- Synthesizer (Neon) ---------------------------------------------------------------

/// Tiefer, runder Synthesizerbass mit zupfendem Filter.
Probe synthbass(double f0, double dauer, double v, KlangZufall z) {
  final n = ((dauer + 0.12) * musikRate).ceil();
  final p = Float64List(n);
  final a = Schwinger(0), b = Schwinger(0.3), sub = Schwinger(0);
  final l = Leiter(), l2 = Leiter();
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    final h = weich(t / 0.004) * (t > dauer ? math.exp(-(t - dauer) / 0.025) : 0.65 + 0.35 * math.exp(-t / 0.25));
    final x = 0.5 * a.saege(f0) + 0.4 * b.puls(f0 * 1.003, 0.42);
    final fc = 140 + f0 * 1.5 + (500 + 1500 * v) * math.exp(-t / 0.11);
    final y = l2.tief(l.tief(x, fc, 0.9), fc * 1.6, 0.7);
    p[i] = (y * 0.55 + sub.sinus(f0) * 0.3) * h * (0.5 + 0.5 * v);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.001, aus: 0.01);
  return q;
}

/// Weite Synthesizerfläche, langsam aufgehend.
Probe flaeche(double f0, double dauer, double v, KlangZufall z) {
  const los = 1.3;
  final n = ((dauer + los * 2) * musikRate).ceil();
  final p = Probe(Float64List(n), Float64List(n));
  for (var s = 0; s < 6; s++) {
    final o = Schwinger(z.naechste());
    final f = f0 * math.pow(2, ((s - 2.5) * 5.5 + z.rauschen() * 2) / 1200);
    final l = Leiter();
    final w = Wanderer(z, 0.5);
    final lage = s / 5, gl = math.cos(lage * math.pi / 2), gr = math.sin(lage * math.pi / 2);
    var fc = 400.0;
    for (var i = 0; i < n; i++) {
      final t = i / musikRate;
      final ww = w.schritt();
      if (i & 31 == 0) fc = 280 + f0 * 1.2 + (900 + 900 * v) * weich(t / (dauer * 0.7 + 0.4)) * (1 + 0.25 * ww);
      final h = weich(t / 0.9) * (t > dauer ? math.exp(-(t - dauer) / (los * 0.4)) : 1);
      final x = l.tief(o.saege(f), fc, 0.8) * h * 0.11 * (0.4 + 0.6 * v);
      p.l[i] += x * gl;
      p.r[i] += x * gr;
    }
  }
  kanten(p, ein: 0.004, aus: 0.05);
  return p;
}

/// Gläserner Synthesizerton für kurze Figuren.
Probe glas(double f0, double dauer, double v, KlangZufall z) {
  final t60 = klemme(1.6 * math.pow(2, -(midiVon(f0) - 66) / 30), 0.6, 2.2);
  final p = Float64List((t60 * musikRate).ceil());
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    ph += f0 / musikRate;
    final idx = (0.5 + 2.2 * v) * math.exp(-t / 0.12);
    p[i] = math.sin(zweiPi * ph + idx * math.sin(zweiPi * ph * 3.001)) * math.pow(10, -3 * t / t60) * 0.32 * (0.4 + 0.6 * v);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0015, aus: 0.05);
  return q;
}

// --- Schlagwerk ---------------------------------------------------------------------------
// Schlagwerk nimmt die Tonhöhe nur, wo sie klingt (Pauke); sonst ist sie frei.

/// Besen wischt über das Fell: ein weicher Kreis.
Probe besenKreis(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(dauer + 0.12);
  final a = Filter.band(3300, q: 0.55), b = Filter.band(3900, q: 0.55), rosa = RosaRauschen(z);
  final korn = Wanderer(z, 70);
  for (var i = 0; i < p.laenge; i++) {
    final x = i / musikRate / dauer;
    final h = math.pow(math.sin(math.pi * klemme(x * 0.93 + 0.03, 0, 1)), 1.4).toDouble();
    final n = rosa.schritt() * (0.8 + 0.2 * korn.schritt());
    final lage = 0.5 - 0.35 * math.cos(math.pi * x);
    final g = h * 0.5 * v;
    p.l[i] = a.schritt(n) * g * math.cos(lage * math.pi / 2) * 1.3;
    p.r[i] = b.schritt(n) * g * math.sin(lage * math.pi / 2) * 1.3;
  }
  kanten(p, ein: 0.01, aus: 0.02);
  return p;
}

/// Besen tippt auf die kleine Trommel.
Probe besenTipp(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.3 * musikRate).round());
  _geraeusch(p, z, 0.42 * v, 0.035, () => Filter.band(3400, q: 0.5));
  _geraeusch(p, z, 0.25 * v, 0.012, () => Filter.band(1500, q: 0.7));
  // Die Drähte treffen nacheinander auf.
  for (var k = 0; k < 7; k++) {
    _geraeusch(p, z, 0.10 * v, 0.006, () => Filter.band(5200, q: 0.6), ab: (z.naechste() * 0.018 * musikRate).round());
  }
  mode(p, 196, 0.10 * v, 0.12);
  mode(p, 312, 0.05 * v, 0.08);
  final q = Probe.mono(p);
  kanten(q, ein: 0.0015, aus: 0.02);
  return q;
}

/// Großes Becken, mit dem Stock leicht angeschlagen.
Probe ride(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(2.2);
  for (var k = 0; k < 46; k++) {
    final f = 420 * math.pow(2, 4.6 * math.pow(z.naechste(), 0.75));
    final a = 0.012 * (0.4 + 0.6 * z.naechste()) * (f > 3000 ? 1.2 : 0.7) * v;
    final t = 2.4 / (1 + f / 5200) * (0.6 + 0.7 * z.naechste());
    mode(p.l, f.toDouble(), a, t, phase: 6 * z.naechste());
    mode(p.r, f * 1.0015, a, t, phase: 6 * z.naechste());
  }
  for (final x in [p.l, p.r]) {
    _geraeusch(x, z, 0.16 * v, 0.006, () => Filter.band(5600, q: 0.8));
    _geraeusch(x, z, 0.045 * v, 0.35, () => Filter.hoch(6500));
    Filter.hoch(380).lauf(x);
  }
  kanten(p, ein: 0.0008, aus: 0.1);
  return p;
}

/// Hi-Hat, mit dem Fuß geschlossen („tschick“).
Probe hihatFuss(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.16 * musikRate).round());
  _geraeusch(p, z, 0.3 * v, 0.016, () => Filter.band(6800, q: 0.7));
  _geraeusch(p, z, 0.16 * v, 0.03, () => Filter.band(3900, q: 1.2));
  _geraeusch(p, z, 0.12 * v, 0.008, () => Filter.band(500, q: 1));
  final q = Probe.mono(p);
  kanten(q, ein: 0.002, aus: 0.02);
  return q;
}

/// Hi-Hat, kurz (für den Neonpuls).
Probe hihat(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.12 * musikRate).round());
  _geraeusch(p, z, 0.3 * v, 0.012 + 0.012 * v, () => Filter.hoch(7600));
  final q = Probe.mono(p);
  kanten(q, ein: 0.0008, aus: 0.02);
  return q;
}

/// Stock auf dem Rand: hölzernes Klacken.
Probe randschlag(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.2 * musikRate).round());
  mode(p, 1720, 0.3 * v, 0.05);
  mode(p, 2480, 0.16 * v, 0.035);
  mode(p, 540, 0.16 * v, 0.06);
  _geraeusch(p, z, 0.2 * v, 0.003, () => Filter.band(3000, q: 0.6));
  final q = Probe.mono(p);
  kanten(q, ein: 0.0004, aus: 0.02);
  return q;
}

/// Papierschere: Die Klingen gleiten kurz aneinander, dann schnappen sie zu.
/// [f0] färbt das Schnappen (höher: kleinere Schere), [dauer] über einem halben
/// Schlag zieht den Schnitt in die Länge.
Probe schere(double f0, double dauer, double v, KlangZufall z) {
  final zug = dauer > 0.5 ? 0.16 : 0.042;
  final p = Probe.neu(zug + 0.3), n = (zug * musikRate).round(), g = f0 / 440;
  for (final (k, x) in [p.l, p.r].indexed) {
    final hell = Filter.band(5200, q: 0.9), stahl = Filter.band(8300, q: 2.2);
    for (var i = 0; i < n; i++) {
      final t = i / n, r = z.rauschen();
      // Die Klingen reiben ungleichmäßig, zum Ende hin schneller und heller.
      final reiben = 0.55 + 0.45 * math.sin(zweiPi * (9 + 16 * t) * t + k * 0.6);
      x[i] += (hell.schritt(r) * 0.15 * (1 - 0.4 * t) + stahl.schritt(r) * 0.2 * t) * reiben * v * math.min(1, t * 5);
    }
    final ab = Float64List.sublistView(x, n);
    for (final (f, a, t60) in [(2380.0, 0.2, 0.07), (3710.0, 0.17, 0.09), (5230.0, 0.12, 0.06), (7640.0, 0.08, 0.05)]) {
      mode(ab, f * g * (1 + 0.004 * k), a * v, t60);
    }
    _geraeusch(ab, z, 0.34 * v, 0.0025, () => Filter.hoch(2600));
  }
  kanten(p, ein: 0.002, aus: 0.03);
  return p;
}

/// Taste einer Reiseschreibmaschine: Hebel, Type auf Papier, Walze.
Probe schreibtaste(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.16 * musikRate).round());
  final typ = Filter.band(3300, q: 0.8), walze = Filter.tief(900);
  for (var i = 0; i < p.length; i++) {
    final s = i / musikRate, x = z.rauschen();
    p[i] = v * (0.5 * typ.schritt(x) * math.exp(-s / 0.004) + 0.9 * walze.schritt(x) * math.exp(-s / 0.009));
  }
  for (final (f, a, t60) in const [(640.0, 0.3, 0.03), (1870.0, 0.22, 0.022), (4100.0, 0.1, 0.014)]) {
    mode(p, f * (0.97 + 0.06 * z.naechste()), a * v, t60);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0004, aus: 0.02);
  return q;
}

/// Die Glocke am Zeilenende und der Wagen, der zurückfährt.
Probe zeilenende(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((1.1 * musikRate).round());
  mode(p, 2480, 0.34 * v, 0.7);
  mode(p, 6120, 0.12 * v, 0.25);
  final wagen = Filter.band(1500, q: 0.9), ab = (0.34 * musikRate).round(), n = (0.3 * musikRate).round();
  for (var i = 0; i < n; i++) {
    final u = i / n;
    p[ab + i] += 0.24 * v * wagen.schritt(z.rauschen()) * weich(u / 0.3) * (0.6 + 0.4 * math.sin(zweiPi * 64 * i / musikRate));
  }
  for (final (f, a, t60) in const [(210.0, 0.4, 0.07), (930.0, 0.2, 0.04)]) {
    mode(p, f, a * v, t60, ab: ab + n);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0006, aus: 0.05);
  return q;
}

/// Weiche große Trommel.
Probe grossetrommel(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.9 * musikRate).round());
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    ph += (47 + 34 * math.exp(-t / 0.028)) / musikRate;
    p[i] = math.sin(zweiPi * ph) * math.exp(-t / 0.16) * 0.7 * v;
  }
  _geraeusch(p, z, 0.12 * v, 0.008, () => Filter.band(900, q: 0.6));
  final q = Probe.mono(p);
  kanten(q, ein: 0.002, aus: 0.05);
  return q;
}

/// Kleine Trommel mit Schnarrsaiten, mit dem Stock geschlagen. Leise gespielt bleibt
/// fast nur das Schnarren übrig, wie bei einem Marsch, der noch um die Ecke ist.
Probe kleinetrommel(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.42 * musikRate).round());
  _trommelstock(p, z, 0, v);
  final q = Probe.mono(p);
  kanten(q, ein: 0.0006, aus: 0.03);
  return q;
}

void _trommelstock(Float64List p, KlangZufall z, int ab, double v) {
  mode(p, 184 * (1 + 0.01 * z.rauschen()), 0.3 * v, 0.1, ab: ab);
  mode(p, 331, 0.17 * v, 0.07, ab: ab);
  mode(p, 508, 0.08 * v, 0.045, ab: ab);
  _geraeusch(p, z, 0.26 * v, 0.0035, () => Filter.band(2400, q: 0.6), ab: ab);
  // Der Teppich unter dem Fell braucht einen Moment und hört später auf als das Fell.
  _geraeusch(p, z, 0.34 * v, 0.03 + 0.028 * v, () => Filter.band(4600, q: 0.45), ab: ab + (0.0015 * musikRate).round());
  _geraeusch(p, z, 0.13 * v, 0.05, () => Filter.hoch(6200), ab: ab + (0.002 * musikRate).round());
}

/// Trommelwirbel: Beide Stöcke springen nach, so dicht, dass es rauscht. Über [dauer]
/// wird er lauter und endet ohne den letzten Schlag. Den setzt, wer ihn braucht.
Probe trommelwirbel(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List(((dauer + 0.3) * musikRate).round());
  var t = 0.0, hand = 0;
  while (t < dauer) {
    final h = (0.26 + 0.74 * math.pow(t / dauer, 1.7)) * (0.82 + 0.18 * z.naechste()) * (hand.isEven ? 1 : 0.88);
    _trommelstock(p, z, (t * musikRate).round(), 0.55 * v * h);
    t += (0.034 + 0.008 * z.naechste()) * (1.12 - 0.18 * t / dauer);
    hand++;
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.004, aus: 0.05);
  return q;
}

/// Zwei Becken gegeneinander, oder eines mit Schwung. Klingt lange aus.
Probe becken(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(3.4);
  for (var k = 0; k < 74; k++) {
    final f = 310 * math.pow(2, 5.1 * math.pow(z.naechste(), 0.7)), a = 0.014 * (0.35 + 0.65 * z.naechste()) * v;
    final t = 3.0 / (1 + f / 4200) * (0.6 + 0.7 * z.naechste());
    mode(p.l, f.toDouble(), a, t, phase: 6 * z.naechste());
    mode(p.r, f * 1.002, a, t, phase: 6 * z.naechste());
  }
  for (final x in [p.l, p.r]) {
    _geraeusch(x, z, 0.3 * v, 0.16, () => Filter.band(5400, q: 0.4));
    _geraeusch(x, z, 0.2 * v, 0.5, () => Filter.hoch(6800));
    Filter.hoch(260).lauf(x);
  }
  kanten(p, ein: 0.002, aus: 0.4);
  return p;
}

/// Jemand schnippt mit den Fingern: Die Kuppe klatscht auf den Ballen, und die hohle
/// Hand gibt den Ton dazu.
Probe schnipsen(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.16 * musikRate).round());
  _geraeusch(p, z, 0.5 * v, 0.0022, () => Filter.band(2900, q: 0.9));
  mode(p, 1480 * (1 + 0.05 * z.rauschen()), 0.3 * v, 0.024);
  mode(p, 2310 * (1 + 0.05 * z.rauschen()), 0.17 * v, 0.016);
  _geraeusch(p, z, 0.1 * v, 0.012, () => Filter.band(1100, q: 1));
  final q = Probe.mono(p);
  kanten(q, ein: 0.0004, aus: 0.02);
  return q;
}

/// Rahmentrommel, Mitte: tiefes, rundes „Dum“ mit Fellklang.
Probe trommelDum(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((1.0 * musikRate).round());
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    ph += (86 + 22 * math.exp(-t / 0.03)) / musikRate;
    p[i] = math.sin(zweiPi * ph) * math.exp(-t / 0.15) * 0.6 * v;
  }
  mode(p, 141, 0.2 * v, 0.28);
  mode(p, 188, 0.12 * v, 0.2);
  _geraeusch(p, z, 0.2 * v, 0.012, () => Filter.band(620, q: 0.7));
  final q = Probe.mono(p);
  kanten(q, ein: 0.0015, aus: 0.05);
  return q;
}

/// Rahmentrommel, Rand: trockenes „Tek“.
Probe trommelTek(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.25 * musikRate).round());
  mode(p, 465 * (1 + 0.02 * z.rauschen()), 0.26 * v, 0.09);
  mode(p, 790, 0.2 * v, 0.06);
  mode(p, 1310, 0.12 * v, 0.04);
  _geraeusch(p, z, 0.3 * v, 0.006, () => Filter.band(2600, q: 0.6));
  final q = Probe.mono(p);
  kanten(q, ein: 0.0005, aus: 0.02);
  return q;
}

/// Schellenpaar einer Rahmentrommel: kurzes, silbriges Rascheln.
Probe schellen(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(0.35);
  for (final x in [p.l, p.r]) {
    for (var k = 0; k < 7; k++) {
      mode(x, 4200 + 5200 * z.naechste(), 0.05 * v, 0.05 + 0.12 * z.naechste(), phase: 6 * z.naechste());
    }
    _geraeusch(x, z, 0.12 * v, 0.02, () => Filter.band(7200, q: 0.8));
  }
  kanten(p, ein: 0.002, aus: 0.05);
  return p;
}

/// Herzschlag: zwei dumpfe Schläge, der zweite leiser.
Probe herzschlag(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.9 * musikRate).round());
  for (final (ab, g, f) in [(0.0, 1.0, 44.0), (0.27, 0.62, 52.0)]) {
    final j = (ab * musikRate).round();
    var ph = 0.0;
    for (var i = 0; i + j < p.length; i++) {
      final t = i / musikRate;
      ph += (f + 26 * math.exp(-t / 0.02)) / musikRate;
      p[i + j] += math.sin(zweiPi * ph) * math.exp(-t / 0.085) * 0.75 * v * g * weich(t / 0.006);
    }
    _geraeusch(p, z, 0.05 * v * g, 0.02, () => Filter.band(180, q: 1), ab: j);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.003, aus: 0.05);
  return q;
}

/// Kleine Trommel der Achtziger: Rauschfahne mit abgeschnittenem Hall.
Probe neontrommel(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(0.6);
  for (final x in [p.l, p.r]) {
    mode(x, 188, 0.34 * v, 0.16);
    mode(x, 331, 0.16 * v, 0.1);
    final f = Filter.band(2300, q: 0.45);
    for (var i = 0; i < x.length; i++) {
      final t = i / musikRate;
      final tor = t < 0.2 ? 0.34 : 0.34 * math.exp(-(t - 0.2) / 0.03);
      x[i] += f.schritt(z.rauschen()) * v * (0.5 * math.exp(-t / 0.05) + tor * 0.5);
    }
  }
  kanten(p, ein: 0.0008, aus: 0.05);
  return p;
}

/// Kesselpauke in der Tonhöhe [f0].
Probe pauke(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(2.6);
  for (final (r, a, t) in [(1.0, 1.0, 1.9), (1.504, 0.55, 1.5), (1.742, 0.25, 0.7), (2.0, 0.35, 1.2), (2.245, 0.15, 0.5), (2.494, 0.2, 0.9), (0.62, 0.3, 0.18)]) {
    final ph = z.naechste() * 6;
    mode(p.l, f0 * r, 0.36 * a * v, t, phase: ph);
    mode(p.r, f0 * r, 0.36 * a * v, t, phase: ph + 0.3);
  }
  for (final x in [p.l, p.r]) {
    _geraeusch(x, z, 0.16 * v, 0.012, () => Filter.band(420, q: 0.6));
  }
  kanten(p, ein: 0.003, aus: 0.1);
  return p;
}

/// Tamtam: schwillt nach dem Schlag auf und vergeht langsam.
Probe tamtam(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(7);
  final hoch = Probe.neu(7);
  for (var k = 0; k < 90; k++) {
    final u = z.naechste();
    final f = 62 * math.pow(2, 6.2 * u);
    final a = 0.022 * (0.4 + 0.6 * z.naechste()) / math.pow(1 + f / 900, 0.55) * v;
    final t = 8.5 / (1 + f / 900) * (0.7 + 0.6 * z.naechste());
    final ziel = f > 500 ? hoch : p;
    mode(ziel.l, f.toDouble(), a, t, phase: 6 * z.naechste());
    mode(ziel.r, f * (1 + 0.002 * z.rauschen()), a, t, phase: 6 * z.naechste());
  }
  for (var i = 0; i < p.laenge; i++) {
    // Die Höhen blühen erst nach dem Schlag auf.
    final h = weich(i / musikRate / 0.55) * 1.5;
    p.l[i] += hoch.l[i] * h;
    p.r[i] += hoch.r[i] * h;
  }
  _geraeusch(p.l, z, 0.05 * v, 0.03, () => Filter.band(160, q: 0.8));
  _geraeusch(p.r, z, 0.05 * v, 0.03, () => Filter.band(160, q: 0.8));
  kanten(p, ein: 0.006, aus: 0.6);
  return p;
}

/// Beckenwirbel mit Schlägeln: schwillt über [dauer] an und bricht ab.
Probe beckenwirbel(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(dauer + 1.4);
  for (final x in [p.l, p.r]) {
    final a = Filter.band(5200, q: 0.5), b = Filter.band(1500, q: 0.7);
    final w = Wanderer(z, 24);
    for (var i = 0; i < x.length; i++) {
      final t = i / musikRate;
      final h = t < dauer ? math.pow(t / dauer, 2.4).toDouble() : math.exp(-(t - dauer) / 0.35);
      final n = z.rauschen();
      x[i] = (a.schritt(n) * 0.5 * (0.3 + 0.7 * h) + b.schritt(n) * 0.22) * h * v * (0.85 + 0.15 * w.schritt());
    }
  }
  kanten(p, ein: 0.01, aus: 0.1);
  return p;
}

/// Tick einer Standuhr; [f0] trennt Tick (hoch) und Tack (tief).
Probe uhrtick(double f0, double dauer, double v, KlangZufall z) {
  final p = Float64List((0.35 * musikRate).round());
  final k = f0 / 440;
  mode(p, 1180 * k, 0.20 * v, 0.05);
  mode(p, 2650 * k, 0.13 * v, 0.03);
  mode(p, 390 * k, 0.24 * v, 0.09);
  mode(p, 128, 0.12 * v, 0.14);
  _geraeusch(p, z, 0.16 * v, 0.002, () => Filter.band(4200, q: 0.7));
  // Das Rad fällt nach.
  _geraeusch(p, z, 0.05 * v, 0.003, () => Filter.band(3000 * k, q: 0.8), ab: (0.034 * musikRate).round());
  final q = Probe.mono(p);
  kanten(q, ein: 0.0004, aus: 0.03);
  return q;
}

/// Dampfpfeife: vier Pfeifen, die gemeinsam anblasen.
Probe dampfpfeife(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(dauer + 0.7);
  for (final r in [1.0, 1.189, 1.498, 1.782]) {
    final o = Schwinger(z.naechste()), w = Wanderer(z, 4);
    final hauch = Filter.band(f0 * r * 2, q: 1.5);
    final lage = 0.3 + 0.4 * z.naechste();
    for (var i = 0; i < p.laenge; i++) {
      final t = i / musikRate;
      final h = weich(t / 0.22) * (t > dauer ? math.exp(-(t - dauer) / 0.16) : 1);
      final f = f0 * r * (0.94 + 0.06 * weich(t / 0.3)) * (t > dauer ? 1 - 0.05 * weich((t - dauer) / 0.5) : 1) * (1 + 0.0015 * w.schritt());
      final s = o.sinus(f);
      final x = (s + 0.22 * s * s * s + hauch.schritt(z.rauschen()) * 0.45) * h * 0.11 * v;
      p.l[i] += x * math.cos(lage * math.pi / 2);
      p.r[i] += x * math.sin(lage * math.pi / 2);
    }
  }
  kanten(p, ein: 0.01, aus: 0.05);
  return p;
}

/// Gleisstoß: das doppelte Klacken eines Drehgestells.
Probe gleisstoss(double f0, double dauer, double v, KlangZufall z) {
  final p = Probe.neu(0.6);
  for (final (ab, g) in [(0.0, 1.0), (0.105, 0.8)]) {
    final j = (ab * musikRate).round();
    for (final x in [p.l, p.r]) {
      mode(x, 74, 0.32 * g * v, 0.16, ab: j);
      mode(x, 210, 0.14 * g * v, 0.09, ab: j);
      mode(x, 890, 0.035 * g * v, 0.05, ab: j);
      _geraeusch(x, z, 0.12 * g * v, 0.014, () => Filter.band(760, q: 0.6), ab: j);
      _geraeusch(x, z, 0.03 * g * v, 0.01, () => Filter.band(3300, q: 0.7), ab: j);
    }
  }
  kanten(p, ein: 0.002, aus: 0.05);
  return p;
}

/// Lautstärkefaktor aus Dezibel.
double dezibel(double v) => _db(v);
