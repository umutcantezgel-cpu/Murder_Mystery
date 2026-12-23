import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'atmosphaeren.dart' show RingKurve;
import 'grund.dart';
import 'instrumente.dart';
import 'pult.dart';

/// Klänge mit einem Ort auf der Karte: Kamin, Standuhr, Fernseher … Nahtlose
/// Schleifen in Mono, ohne Raum und ohne Hintergrund, denn Nähe und Richtung
/// gibt die App dazu (Dateiname ohne Endung → Erzeuger).
final Map<String, Bus Function()> klangQuellen = {
  'quelle_kamin': quelleKamin,
  'quelle_standuhr': quelleStanduhr,
  'quelle_fernseher': quelleFernseher,
  'quelle_neon': quelleNeon,
  'quelle_kuehlung': quelleKuehlung,
  'quelle_herd': quelleHerd,
  'quelle_hahn': quelleHahn,
  'quelle_brunnen': quelleBrunnen,
  'quelle_band': quelleBand,
  'quelle_brummen': quelleBrummen,
  'quelle_umspulen': quelleUmspulen,
  'quelle_generator': quelleGenerator,
  'quelle_funk': quelleFunk,
  'quelle_rauschen': quelleRauschen,
  'quelle_pfeifton': quellePfeifton,
  'quelle_glas': quelleGlas,
};

int _n(double s) => (s * musikRate).round();

/// Rauschen in Mono durch [kette], mit der Lautstärke [huelle].
void _bett(Bus b, KlangZufall z, List<Filter Function()> kette, double Function(int i) huelle) {
  final r = RosaRauschen(z);
  final teil = Bus(b.n);
  for (var i = 0; i < b.n; i++) {
    teil.l[i] = r.schritt();
  }
  teil.filtere(kette);
  for (var i = 0; i < b.n; i++) {
    final x = teil.l[i] * huelle(i);
    b.l[i] += x;
    b.r[i] += x;
  }
}

/// Ein Knacken im Holz: kurzer Rauschstoß mit etwas Körper.
Probe _knack(KlangZufall z, double a, {double f = 2600, double t60 = 0.012, double stoss = 16}) {
  final p = Float64List(_n(math.max(0.04, t60 * 2)));
  mode(p, f, 0.4 * a, t60);
  for (var i = 0; i < stoss * 6 && i < p.length; i++) {
    p[i] += z.rauschen() * a * 0.7 * math.exp(-i / stoss);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0002, aus: 0.01);
  return q;
}

/// Blase im Wasser: Der Ton steigt, während sie platzt.
Probe _blase(KlangZufall z, num f0, num a, double tau) {
  final p = Float64List(_n(tau * 6));
  final steig = 0.6 + 1.6 * z.naechste();
  var ph = 0.0;
  for (var i = 0; i < p.length; i++) {
    final t = i / musikRate;
    ph += zweiPi * f0 * (1 + steig * t / (tau * 6)) / musikRate;
    p[i] = math.sin(ph) * a * weich(t / 0.002) * math.exp(-t / tau);
  }
  final q = Probe.mono(p);
  kanten(q, ein: 0.0005, aus: 0.004);
  return q;
}

/// Kaminfeuer aus der Nähe: dumpfes Lodern, Knistern in Schüben, dann und
/// wann bricht ein Scheit.
Bus quelleKamin() {
  const dauer = 19.0;
  final n = _n(dauer), z = KlangZufall(5101), b = Bus(n);
  final flamme = RingKurve(z, n, 60);
  _bett(b, z, [() => Filter.tief(300), () => Filter.hoch(95)], (i) => 0.3 * (0.3 + 0.7 * flamme.bei(i)));
  _bett(b, z, [() => Filter.band(900, q: 0.6)], (i) => 0.07 * flamme.bei(i));
  var t = 0.0;
  while (t < dauer) {
    final a = math.pow(z.naechste(), 3.0) * 0.9;
    b.mische(_knack(z, a.toDouble(), f: 900 + 3800 * z.naechste(), t60: 0.006 + 0.012 * z.naechste()), _n(t), g: 0.55);
    t += 0.006 + math.pow(z.naechste(), 2.1) * 0.26 * (1.7 - flamme.bei(_n(t)));
  }
  for (final x in [5.3, 13.8]) {
    for (var k = 0; k < 10; k++) {
      b.mische(_knack(z, 0.5, f: 420 + 700 * z.naechste(), t60: 0.03, stoss: 40), _n(x + 0.24 * z.naechste()), g: 0.4 * z.naechste());
    }
  }
  return b..pegele(-24, decke: 0.8);
}

/// Standuhr: Tick und Tack im Sekundentakt, im Kasten schwingt es leise nach.
Bus quelleStanduhr() {
  const dauer = 12.0;
  final n = _n(dauer), z = KlangZufall(5111), b = Bus(n);
  for (var s = 0; s < dauer; s++) {
    // Jede Uhr hinkt ein wenig, nur im ganzen Takt geht sie genau.
    final um = s.isOdd ? 0.018 : 0.0;
    b.mische(uhrtick(s.isEven ? 440 : 352, 0.3, 0.8, z), _n(s + um), g: s.isEven ? 0.8 : 0.72);
    final kasten = Float64List(_n(0.5));
    mode(kasten, s.isEven ? 196 : 174, 0.10, 0.35);
    mode(kasten, s.isEven ? 311 : 287, 0.05, 0.22);
    final q = Probe.mono(kasten);
    kanten(q, ein: 0.004, aus: 0.05);
    b.mische(q, _n(s + um));
  }
  return b..pegele(-29, decke: 0.8);
}

/// Der Fernseher läuft für sich: Eine Stimme erzählt, was niemand versteht,
/// eine zweite fällt ihr ins Wort, dahinter das Orchester vom Band.
Bus quelleFernseher() {
  const dauer = 21.0;
  final n = _n(dauer), z = KlangZufall(5121), b = Bus(n);
  // Vokale (F1, F2) der gemurmelten Silben.
  const vokale = [(680.0, 1150.0), (420.0, 1950.0), (330.0, 2150.0), (460.0, 880.0), (350.0, 760.0), (560.0, 1500.0)];
  for (final (grund, ab, bis, laut) in [(112.0, 0.4, 7.6, 1.0), (178.0, 8.1, 11.9, 0.8), (112.0, 12.3, 19.6, 1.0)]) {
    var t = ab;
    var melodie = 1.12;
    final f1 = Filter.band(500, q: 6), f2 = Filter.band(1500, q: 9), f3 = Filter.band(2600, q: 9);
    final o = Schwinger(z.naechste());
    while (t < bis) {
      // Ein Satz: vier bis elf Silben, die Stimme sinkt zum Ende.
      final silben = 4 + (z.naechste() * 8).floor();
      melodie = 1.16;
      for (var s = 0; s < silben && t < bis; s++) {
        final (a, c) = vokale[(z.naechste() * vokale.length).floor() % vokale.length];
        f1.stimme(Filter.band(a, q: 6));
        f2.stimme(Filter.band(c, q: 9));
        final lang = 0.11 + 0.12 * z.naechste() + (s == silben - 1 ? 0.09 : 0);
        final p = Float64List(_n(lang));
        final hoehe = grund * melodie * (1 + 0.09 * z.rauschen()), betont = 0.55 + 0.45 * z.naechste();
        for (var i = 0; i < p.length; i++) {
          final x = i / p.length;
          final q = o.saege(hoehe * (1 - 0.05 * x));
          p[i] = (f1.schritt(q) + 0.45 * f2.schritt(q) + 0.12 * f3.schritt(q)) * math.pow(math.sin(math.pi * x), 0.6) * betont;
        }
        final y = Probe.mono(p);
        kanten(y, ein: 0.008, aus: 0.012);
        b.mische(y, _n(t), g: 0.5 * laut);
        // Zischlaut zwischen manchen Silben.
        if (z.naechste() < 0.3) {
          final zisch = Float64List(_n(0.05));
          final h = Filter.band(4200, q: 1.2);
          for (var i = 0; i < zisch.length; i++) {
            zisch[i] = h.schritt(z.rauschen()) * math.sin(math.pi * i / zisch.length) * 0.16;
          }
          b.mische(Probe.mono(zisch), _n(t + lang - 0.02), g: laut);
        }
        melodie *= 0.975;
        t += lang + 0.012 + 0.03 * z.naechste();
      }
      t += 0.28 + 0.6 * z.naechste();
    }
  }
  // Orchester vom Band, weit hinten: vier lange Akkorde.
  const akkorde = [(146.83, 174.61, 220.0), (138.59, 174.61, 220.0), (130.81, 174.61, 220.0), (146.83, 185.0, 233.08)];
  for (var k = 0; k < 4; k++) {
    final (x, y, w) = akkorde[k];
    for (final f in [x * 2, y * 2, w * 2]) {
      b.mische(chorAh(f, 4.4, 0.4, z), _n(k * dauer / 4), g: 0.028);
    }
  }
  // Der kleine Lautsprecher: keine Tiefen, keine Höhen, etwas Blech. Dazu das
  // Brummen der Röhre (ganze Schwingungen je Schleife).
  b.filtere([() => Filter.hoch(280), () => Filter.hoch(280), () => Filter.tief(3300), () => Filter.glocke(1250, 5, q: 1.2)]);
  _bett(b, z, [() => Filter.hoch(2000), () => Filter.tief(5200)], (i) => 0.012);
  for (var i = 0; i < n; i++) {
    final s = math.sin(zweiPi * 100 * i / musikRate) * 0.012 + math.sin(zweiPi * 300 * i / musikRate) * 0.006;
    b.l[i] += s;
    b.r[i] = b.l[i];
  }
  return b..pegele(-27, decke: 0.8);
}

/// Neonschild: Summen der Röhre mit zitternden Obertönen, manchmal zündet
/// sie neu und knistert.
Bus quelleNeon() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5131), b = Bus(n);
  final zittern = RingKurve(z, n, 90);
  const aus = [(4.2, 0.06), (4.34, 0.10), (4.52, 0.05), (11.7, 0.08), (11.86, 0.16)];
  var g = 1.0;
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    g += ((aus.any((f) => t >= f.$1 && t < f.$1 + f.$2) ? 0.05 : 1) - g) * 0.02;
    var x = 0.0;
    for (var k = 1; k <= 14; k++) {
      final a = (k.isOdd ? 1.0 : 0.65) / math.pow(k, 0.6) * (k > 5 ? 0.5 + 0.9 * zittern.bei(i + k * 9001) : 1);
      x += math.sin(zweiPi * 100 * k * t + k * 0.7) * a;
    }
    b.l[i] += x * g * 0.05;
    b.r[i] = b.l[i];
  }
  for (final (ab, lang) in aus) {
    for (var k = 0; k < 7; k++) {
      b.mische(_knack(z, 0.5 * z.naechste(), f: 3200 + 3000 * z.naechste(), t60: 0.004, stoss: 8), _n(ab + lang * z.naechste()), g: 0.5);
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Kühlschrank oder Getränkeautomat: Der Kompressor brummt, das Blech
/// schwingt mit, in den Rohren gluckst es.
Bus quelleKuehlung() {
  const dauer = 17.0;
  final n = _n(dauer), z = KlangZufall(5141), b = Bus(n);
  final last = RingKurve(z, n, 6);
  // Leicht gegeneinander schwebende Töne, je Schleife ganze Schwingungen.
  final toene = [for (final (f, a) in [(49.0, 0.16), (98.0, 0.30), (98.35, 0.18), (147.0, 0.16), (196.0, 0.15), (294.1, 0.12), (392.3, 0.09), (588.0, 0.06), (735.2, 0.04)]) ((f * dauer).round() / dauer, a)];
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    var x = 0.0;
    for (final (f, a) in toene) {
      x += math.sin(zweiPi * f * t + f) * a;
    }
    b.l[i] += x * 0.3 * (0.8 + 0.25 * last.bei(i));
    b.r[i] = b.l[i];
  }
  _bett(b, z, [() => Filter.band(420, q: 0.7)], (i) => 0.16 * (0.7 + 0.4 * last.bei(i)));
  for (final x in [3.1, 9.6, 14.2]) {
    var t = x;
    for (var k = 0; k < 7; k++) {
      b.mische(_blase(z, 260 + 260 * z.naechste(), 0.12 * (0.4 + 0.6 * z.naechste()), 0.018), _n(t));
      t += 0.05 + 0.11 * z.naechste();
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Herd: Im Topf blubbert es, der Deckel klappert, Dampf zieht ab.
Bus quelleHerd() {
  const dauer = 18.0;
  final n = _n(dauer), z = KlangZufall(5151), b = Bus(n);
  final hitze = RingKurve(z, n, 14);
  _bett(b, z, [() => Filter.hoch(2400), () => Filter.tief(7500)], (i) => 0.10 * (0.5 + 0.6 * hitze.bei(i)));
  _bett(b, z, [() => Filter.band(240, q: 0.8)], (i) => 0.22 * (0.5 + 0.6 * hitze.bei(i)));
  var t = 0.0;
  while (t < dauer) {
    final a = 0.06 + 0.22 * math.pow(z.naechste(), 2);
    b.mische(_blase(z, 210 + 520 * math.pow(z.naechste(), 1.6), a, 0.010 + 0.016 * z.naechste()), _n(t));
    t += 0.012 + 0.085 * z.naechste() * (1.5 - hitze.bei(_n(t)));
  }
  // Der Deckel hebt sich und fällt zurück.
  for (final x in [2.6, 6.9, 7.3, 12.4, 15.8]) {
    for (var k = 0; k < 4; k++) {
      final p = Float64List(_n(0.12));
      final a = 0.05 * (1 - k * 0.2) * (0.6 + 0.4 * z.naechste());
      mode(p, 1720, a, 0.07);
      mode(p, 2960, a * 0.7, 0.05);
      mode(p, 4480, a * 0.4, 0.03);
      final q = Probe.mono(p);
      kanten(q, ein: 0.0003, aus: 0.02);
      b.mische(q, _n(x + k * (0.075 - 0.009 * k)));
    }
  }
  return b..pegele(-29, decke: 0.8);
}

/// Der Wasserhahn, den niemand ganz zudreht.
Bus quelleHahn() {
  const dauer = 23.0;
  final n = _n(dauer), z = KlangZufall(5161), b = Bus(n);
  var t = 0.35;
  while (t < dauer - 0.6) {
    // Der Tropfen schlägt auf Blech, dann klingt die Luftblase nach.
    final p = Float64List(_n(0.12));
    mode(p, 780 + 60 * z.rauschen(), 0.05, 0.06);
    mode(p, 1930 + 90 * z.rauschen(), 0.03, 0.03);
    for (var i = 0; i < 50; i++) {
      p[i] += z.rauschen() * 0.10 * (1 - i / 50);
    }
    final q = Probe.mono(p);
    kanten(q, ein: 0.0003, aus: 0.02);
    b.mische(q, _n(t));
    b.mische(_blase(z, 900 + 500 * z.naechste(), 0.16, 0.016), _n(t + 0.014));
    if (z.naechste() < 0.25) b.mische(_blase(z, 1300 + 500 * z.naechste(), 0.06, 0.01), _n(t + 0.09));
    t += 1.35 + 0.75 * z.naechste();
  }
  b.addiere(Raum.zimmer().hall(b), 0.25);
  return b..pegele(-31, decke: 0.7);
}

/// Brunnen: Ein dünner Strahl fällt ins Becken und plätschert.
Bus quelleBrunnen() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5171), b = Bus(n);
  final strahl = RingKurve(z, n, 40);
  _bett(b, z, [() => Filter.band(1700, q: 0.5), () => Filter.hoch(500)], (i) => 0.13 * (0.7 + 0.5 * strahl.bei(i)));
  var t = 0.0;
  while (t < dauer) {
    final a = 0.03 + 0.16 * math.pow(z.naechste(), 2.4);
    b.mische(_blase(z, 480 + 1900 * math.pow(z.naechste(), 1.4), a, 0.006 + 0.012 * z.naechste()), _n(t));
    t += 0.004 + 0.026 * z.naechste() * (1.5 - strahl.bei(_n(t)));
  }
  return b..pegele(-28, decke: 0.8);
}

/// Tonband ohne Aufnahme: Bandrauschen, der Motor läuft, einmal je Umdrehung
/// streift die Spule. Der Takt der Spulen geht in der Schleife auf.
Bus quelleBand() {
  const dauer = 9.6;
  final n = _n(dauer), z = KlangZufall(5181), b = Bus(n);
  _bett(b, z, [() => Filter.hoch(1800), () => Filter.tief(9000)], (i) => 0.5);
  _bett(b, z, [() => Filter.band(420, q: 0.7)], (i) => 0.12);
  _bett(b, z, [() => Filter.band(2600, q: 1.4)], (i) => 0.5 * math.pow(0.5 + 0.5 * math.sin(zweiPi * 6 * i / n), 14));
  return b..pegele(-34, decke: 0.8);
}

/// Netzbrummen mit seinen Obertönen, genau 50 Hz: Läuft ein Band zu schnell
/// oder zu langsam, verrät es sich hier zuerst.
Bus quelleBrummen() {
  const dauer = 4.0;
  final n = _n(dauer), b = Bus(n);
  for (var i = 0; i < n; i++) {
    final w = zweiPi * 50 * i / musikRate, atem = 1 + 0.06 * math.sin(zweiPi * 2 * i / n);
    final x = (0.5 * math.sin(w) + 0.8 * math.sin(2 * w + 0.4) + 0.42 * math.sin(3 * w + 1.1) + 0.5 * math.sin(4 * w + 2.0) + 0.16 * math.sin(6 * w) + 0.12 * math.sin(8 * w + 0.7) + 0.05 * math.sin(14 * w)) * atem;
    b.l[i] += 0.2 * x;
    b.r[i] += 0.2 * x;
  }
  return b..pegele(-30, decke: 0.8);
}

/// Umspulen, solange die Taste gedrückt ist: Das Band sirrt vorbei.
Bus quelleUmspulen() {
  const dauer = 3.0;
  final n = _n(dauer), z = KlangZufall(5191), b = Bus(n);
  _bett(b, z, [() => Filter.band(5000, q: 1.1)], (i) => 0.75 + 0.25 * math.sin(zweiPi * 48 * i / n));
  _bett(b, z, [() => Filter.band(1700, q: 0.6)], (i) => 0.5);
  for (var i = 0; i < n; i++) {
    final w = zweiPi * 420 * i / musikRate + 0.6 * math.sin(zweiPi * 48 * i / n);
    final x = 0.05 * math.sin(w) + 0.03 * math.sin(2 * w + 0.6) + 0.015 * math.sin(3 * w);
    b.l[i] += x;
    b.r[i] += x;
  }
  return b..pegele(-29, decke: 0.8);
}

/// Der Generator im Lager: ein Zylinder, der sich jede Umdrehung einzeln
/// überlegt, und dahinter das Summen der Lampen, die an ihm hängen.
Bus quelleGenerator() {
  const dauer = 16.0;
  final n = _n(dauer), z = KlangZufall(5171), b = Bus(n);
  final last = RingKurve(z, n, 5);
  // Zündungen: 9 in der Sekunde, jede fünfte etwa fällt matter aus.
  const zahl = 144;
  for (var k = 0; k < zahl; k++) {
    final ab = (k * n / zahl + 260 * z.rauschen()).round() % n, g = (z.naechste() < 0.2 ? 0.55 : 1.0) * (0.8 + 0.3 * last.bei(ab));
    final p = Float64List(_n(0.2)), f = Filter.band(330, q: 0.8);
    mode(p, 58, 0.8, 0.14);
    mode(p, 97, 0.6, 0.10);
    mode(p, 214, 0.35, 0.05);
    mode(p, 640, 0.10, 0.03);
    for (var i = 0; i < p.length; i++) {
      p[i] += 1.3 * f.schritt(z.rauschen()) * math.exp(-i / (0.02 * musikRate));
    }
    b.mische(Probe.mono(p), ab, g: 0.3 * g);
  }
  for (var i = 0; i < n; i++) {
    final t = i / musikRate;
    final x = 0.05 * math.sin(zweiPi * 100 * t) + 0.03 * math.sin(zweiPi * 200 * t) + 0.012 * math.sin(zweiPi * 600 * t);
    b.l[i] += x;
    b.r[i] += x;
  }
  // Etwas Blechernes klappert mit, wenn er sich anstrengt.
  for (var k = 0; k < zahl; k += 2) {
    final ab = k * n ~/ zahl + 900, m = last.bei(ab);
    if (m < 0.55) continue;
    final p = Float64List(_n(0.06));
    mode(p, 2350, 0.3, 0.03);
    mode(p, 3720, 0.2, 0.02);
    b.mische(Probe.mono(p), ab, g: 0.10 * m);
  }
  return b..pegele(-27, decke: 0.8);
}

/// Das Funkgerät: Rauschen, eine Pfeifstelle, die langsam durch die Tonleiter
/// kriecht, und sehr weit weg morst jemand. Es ist das Wetter.
Bus quelleFunk() {
  const dauer = 18.0;
  final n = _n(dauer), z = KlangZufall(5179), b = Bus(n);
  final schwund = RingKurve(z, n, 9), krabbeln = RingKurve(z, n, 60);
  _bett(b, z, [() => Filter.band(1500, q: 0.5), () => Filter.tief(3200)], (i) => 0.34 * (0.35 + 0.65 * schwund.bei(i)) * (0.7 + 0.5 * krabbeln.bei(i)));
  var ph = 0.0;
  for (var i = 0; i < n; i++) {
    // Beginnt und endet auf derselben Tonhöhe, dazwischen still.
    final u = i / n, f = 900 + 520 * math.sin(zweiPi * u) + 130 * math.sin(3 * zweiPi * u);
    ph += f / musikRate;
    final x = 0.028 * math.sin(zweiPi * ph) * math.pow(math.sin(math.pi * u), 2) * schwund.bei(i);
    b.l[i] += x;
    b.r[i] += x;
  }
  // WETTER, langsam gegeben.
  const zeichen = '.-- . - - . .-.';
  var t = 5.2;
  for (final c in zeichen.split('')) {
    if (c == ' ') {
      t += 0.24;
      continue;
    }
    final d = c == '.' ? 0.08 : 0.24, p = Float64List(_n(d));
    for (var i = 0; i < p.length; i++) {
      final s = i / musikRate;
      p[i] = math.sin(zweiPi * 740 * s) * weich(s / 0.006) * weich((d - s) / 0.006);
    }
    b.mische(Probe.mono(p), _n(t), g: 0.05);
    b.mische(Probe.mono(p), _n(t + 8.1), g: 0.03);
    t += d + 0.08;
  }
  return b..pegele(-30, decke: 0.8);
}

/// Kurzwelle zwischen den Sendern: Rauschen, das atmet, mit Knistern von
/// fernen Gewittern. Ohne Töne, denn wer sucht, soll jeden Ton für eine Spur halten.
Bus quelleRauschen() {
  final n = _n(9), b = Bus(n, ring: true), z = KlangZufall(8871);
  final schwund = RingKurve(z, n, 7), krabbeln = RingKurve(z, n, 70);
  _bett(b, z, [() => Filter.band(1700, q: 0.45), () => Filter.tief(3400), () => Filter.hoch(280)], (i) => 0.3 * (0.6 + 0.4 * schwund.bei(i)) * (0.75 + 0.4 * krabbeln.bei(i)));
  for (var k = 0; k < 46; k++) {
    b.mische(_knack(z, 0.05 + 0.2 * math.pow(z.naechste(), 3), f: 1400 + 1500 * z.naechste(), t60: 0.02), (z.naechste() * n).floor());
  }
  return b..pegele(-26, decke: 0.8);
}

/// Der Überlagerungston, wenn man neben einem Sender steht. Die Tonhöhe stellt
/// die App: Je näher, desto tiefer.
Bus quellePfeifton() {
  final n = _n(2), b = Bus(n, ring: true), z = KlangZufall(8872);
  final zittern = RingKurve(z, n, 24);
  for (var i = 0; i < n; i++) {
    // 2000 volle Schwingungen, dazu ein leiser Oberton: nahtlos.
    final w = zweiPi * 2000 * i / n, x = (0.3 * math.sin(w) + 0.05 * math.sin(2 * w)) * (0.86 + 0.14 * zittern.bei(i));
    b.l[i] = x;
    b.r[i] = x;
  }
  return b..pegele(-26, decke: 0.8);
}

/// Ein Glas am Ohr: Es rauscht wie eine Muschel, und das Haus brummt darin mit.
Bus quelleGlas() {
  final n = _n(8), b = Bus(n, ring: true), z = KlangZufall(8873);
  final atem = RingKurve(z, n, 5);
  _bett(b, z, [() => Filter.band(620, q: 3.2)], (i) => 0.5 * (0.7 + 0.3 * atem.bei(i)));
  _bett(b, z, [() => Filter.band(1480, q: 3.6)], (i) => 0.22 * (0.7 + 0.3 * atem.bei(i)));
  _bett(b, z, [() => Filter.tief(140)], (i) => 0.5);
  return b..pegele(-30, decke: 0.8);
}
