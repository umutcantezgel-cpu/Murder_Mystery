import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';
import 'fft.dart';
import 'grund.dart';

/// Stereo-Spur. Als Ring ([ring]) laufen Ausklänge und Hall über das Ende
/// hinaus in den Anfang: Die Schleife ist damit von selbst nahtlos.
class Bus {
  Bus(this.n, {this.ring = true}) : l = Float64List(n), r = Float64List(n);
  final int n;
  final bool ring;
  final Float64List l, r;

  /// Mischt [p] ab Probe [ab] mit Stärke [g] und Lage [lage] (−1 links … 1 rechts).
  void mische(Probe p, int ab, {double g = 1, double lage = 0}) {
    final w = (klemme(lage, -1, 1) + 1) * math.pi / 4;
    // Mono gleichstark verteilen; Stereo nur zur Seite neigen.
    final gl = p.istMono ? g * math.cos(w) * math.sqrt2 : g * math.min(1, math.sqrt2 * math.cos(w));
    final gr = p.istMono ? g * math.sin(w) * math.sqrt2 : g * math.min(1, math.sqrt2 * math.sin(w));
    final m = p.laenge;
    if (ring) {
      var j = ab % n;
      for (var i = 0; i < m; i++) {
        l[j] += p.l[i] * gl;
        r[j] += p.r[i] * gr;
        if (++j == n) j = 0;
      }
    } else {
      for (var i = math.max(0, -ab); i < m && ab + i < n; i++) {
        l[ab + i] += p.l[i] * gl;
        r[ab + i] += p.r[i] * gr;
      }
    }
  }

  void addiere(Bus b, [double g = 1]) {
    for (var i = 0; i < n; i++) {
      l[i] += b.l[i] * g;
      r[i] += b.r[i] * g;
    }
  }

  void staerke(double g) {
    for (var i = 0; i < n; i++) {
      l[i] *= g;
      r[i] *= g;
    }
  }

  /// Führt [f] über beide Kanäle. Im Ring läuft es zweimal (der erste Durchgang
  /// schwingt Filter und Kompressor ein), damit auch der Zustand nahtlos ist.
  void bearbeite((double, double) Function(double l, double r) f) {
    if (ring) {
      final ab = math.max(0, n - 4 * musikRate);
      for (var i = ab; i < n; i++) {
        f(l[i], r[i]);
      }
    }
    for (var i = 0; i < n; i++) {
      final (a, b) = f(l[i], r[i]);
      l[i] = a;
      r[i] = b;
    }
  }

  /// Filterkette, je Kanal eigene Zustände.
  void filtere(List<Filter Function()> kette) {
    final a = [for (final k in kette) k()], b = [for (final k in kette) k()];
    bearbeite((x, y) {
      for (final f in a) {
        x = f.schritt(x);
      }
      for (final f in b) {
        y = f.schritt(y);
      }
      return (x, y);
    });
  }

  /// Stereo-Tremolo (Röhrenverstärker, E-Piano): [hz], Tiefe 0..1.
  void tremolo(double hz, double tiefe, {bool stereo = true}) {
    // Im Ring auf ganze Schwingungen gerundet.
    final f = ring ? (hz * n / musikRate).round() * musikRate / n : hz;
    for (var i = 0; i < n; i++) {
      final s = math.sin(zweiPi * f * i / musikRate);
      l[i] *= 1 - tiefe * (0.5 + 0.5 * s);
      r[i] *= 1 - tiefe * (0.5 + 0.5 * (stereo ? -s : s));
    }
  }

  /// Chor: zwei modulierte Verzögerungen je Kanal.
  void chor({double tiefe = 0.0022, double hz = 0.6, double mix = 0.5}) {
    final f = ring ? math.max(1, (hz * n / musikRate).round()) * musikRate / n : hz;
    final tl = Float64List.fromList(l), tr = Float64List.fromList(r);
    double lies(Float64List q, double pos) {
      var p = pos;
      if (p < 0) {
        if (!ring) return 0;
        p += n;
      }
      final i = p.floor();
      final a = q[i % n], b = q[(i + 1) % n];
      return a + (b - a) * (p - i);
    }

    for (var i = 0; i < n; i++) {
      final t = zweiPi * f * i / musikRate;
      final d1 = (0.009 + tiefe * math.sin(t)) * musikRate, d2 = (0.013 + tiefe * math.sin(t + 2.1)) * musikRate;
      l[i] = tl[i] * (1 - mix * 0.5) + mix * lies(tl, i - d1) * 0.7 + mix * 0.35 * lies(tr, i - d2);
      r[i] = tr[i] * (1 - mix * 0.5) + mix * lies(tr, i - d2) * 0.7 + mix * 0.35 * lies(tl, i - d1);
    }
  }

  /// Wandernde Echos (links, rechts, links …), jedes dumpfer als das vorige.
  void echo(double sekunden, {double rueck = 0.4, int zahl = 6, double mix = 0.35, double dumpf = 2600}) {
    final d = (sekunden * musikRate).round();
    var ql = Float64List.fromList(l), qr = Float64List.fromList(r);
    var g = mix;
    for (var k = 1; k <= zahl; k++) {
      final q = Bus(n, ring: ring);
      for (var i = 0; i < n; i++) {
        var j = i - d;
        if (j < 0) {
          if (!ring) continue;
          j += n;
        }
        // Kreuzweise: ergibt das Wandern.
        q.l[i] = qr[j];
        q.r[i] = ql[j];
      }
      q.filtere([() => Filter.tief(dumpf), () => Filter.hoch(180)]);
      for (var i = 0; i < n; i++) {
        l[i] += q.l[i] * g;
        r[i] += q.r[i] * g;
      }
      ql = q.l;
      qr = q.r;
      g *= rueck;
    }
  }

  /// Bandsättigung: rundet Spitzen, gibt Wärme.
  void saettige(double druck) {
    final k = 1 / math.log(1 + druck);
    double f(double x) => x >= 0 ? math.log(1 + druck * x) * k : -math.log(1 - druck * x) * k;
    // Einheitsverstärkung für kleine Pegel.
    final g = math.log(1 + druck) / druck;
    for (var i = 0; i < n; i++) {
      l[i] = f(l[i]) * g;
      r[i] = f(r[i]) * g;
    }
  }

  /// Weicher Summenkompressor.
  void verdichte({double schwelle = 0.2, double rate = 2, double an = 0.02, double los = 0.25}) {
    final ka = math.exp(-1 / (an * musikRate)), kl = math.exp(-1 / (los * musikRate));
    var h = 0.0;
    bearbeite((x, y) {
      final p = math.max(x.abs(), y.abs());
      h = p > h ? p + (h - p) * ka : p + (h - p) * kl;
      final g = h > schwelle ? math.pow(h / schwelle, 1 / rate - 1).toDouble() : 1.0;
      return (x * g, y * g);
    });
  }

  /// Blendet Anfang ([ein]) und Ende ([aus], in Sekunden) weich auf Stille.
  void blende({double ein = 0.003, double aus = 1}) {
    final e = math.max(1, (ein * musikRate).round()), a = math.min(n, math.max(1, (aus * musikRate).round()));
    for (var i = 0; i < e && i < n; i++) {
      l[i] *= weich(i / e);
      r[i] *= weich(i / e);
    }
    for (var i = 0; i < a; i++) {
      final g = weich(i / a);
      l[n - 1 - i] *= g;
      r[n - 1 - i] *= g;
    }
  }

  double get spitze {
    var s = 0.0;
    for (var i = 0; i < n; i++) {
      s = math.max(s, math.max(l[i].abs(), r[i].abs()));
    }
    return s;
  }

  /// Lautheit nach BS.1770 (K-Bewertung, Fenster 400 ms, Tore −70 und −10).
  double lautheit() {
    final a = [Filter.hochRegal(1500, 4), Filter.hoch(38, q: 0.5)];
    final b = [Filter.hochRegal(1500, 4), Filter.hoch(38, q: 0.5)];
    final block = (0.4 * musikRate).round(), schritt = block ~/ 4;
    final e = Float64List(n + 1);
    for (var i = 0; i < n; i++) {
      final x = a[1].schritt(a[0].schritt(l[i])), y = b[1].schritt(b[0].schritt(r[i]));
      e[i + 1] = e[i] + x * x + y * y;
    }
    final werte = <double>[];
    for (var i = 0; i + block <= n; i += schritt) {
      werte.add((e[i + block] - e[i]) / block);
    }
    if (werte.isEmpty) werte.add(e[n] / n);
    double db(double v) => v <= 1e-12 ? -120 : -0.691 + 10 * math.log(v) / math.ln10;
    double mittel(Iterable<double> w) => w.isEmpty ? 0 : w.reduce((p, q) => p + q) / w.length;
    final laut = werte.where((v) => db(v) > -70).toList();
    final tor = db(mittel(laut)) - 10;
    return db(mittel(laut.where((v) => db(v) > tor)));
  }

  /// Lautsprecher von Handys geben unter 450 Hz kaum etwas wieder. Liegt dort
  /// zu viel, kommen Obertöne der tiefen Anteile dazu, bis der Rest höchstens
  /// [abstand] dB leiser ist als das Ganze; das Ohr ergänzt den Grundton.
  void obertoene({double abstand = 7}) {
    Bus hoch(Bus b) => b..filtere([() => Filter.hoch(450), () => Filter.hoch(450)]);
    final oben = hoch(Bus(n, ring: ring)..addiere(this));
    final soll = lautheit() - abstand, ist = oben.lautheit();
    if (ist >= soll) return;
    final neu = Bus(n, ring: ring);
    final an = 1 - math.exp(-1 / (0.002 * musikRate)), ab = 1 - math.exp(-1 / (0.05 * musikRate));
    for (final (von, nach) in [(l, neu.l), (r, neu.r)]) {
      final tief = Filter.tief(420);
      var h = 0.0;
      for (var i = 0; i < n; i++) {
        final x = tief.schritt(von[i]), a = x.abs();
        h += (a - h) * (a > h ? an : ab);
        if (h < 1e-6) continue;
        final u = klemme(x / h, -3, 3), s = 3 * u;
        nach[i] = h * (s / math.sqrt(1 + s * s) + 0.35 * u * u);
      }
    }
    neu.filtere([() => Filter.tief(2600)]);
    hoch(neu);
    double kraft(double db) => math.pow(10, db / 10).toDouble();
    addiere(neu, math.sqrt((kraft(soll) - kraft(ist)) / kraft(neu.lautheit())));
  }

  /// Bringt den Bus auf [ziel] LUFS; Spitzen über [decke] fängt ein
  /// vorausschauender Begrenzer ab.
  void pegele(double ziel, {double decke = 0.89}) {
    staerke(math.pow(10, (ziel - lautheit()) / 20).toDouble());
    begrenze(decke);
  }

  void begrenze(double decke) {
    if (spitze <= decke) return;
    final v = (0.004 * musikRate).round();
    // Nötige Dämpfung je Probe, mit Vorschau als gleitendes Minimum.
    final g = Float64List(n);
    for (var i = 0; i < n; i++) {
      final p = math.max(l[i].abs(), r[i].abs());
      g[i] = p > decke ? decke / p : 1;
    }
    final m = Float64List(n);
    final los = math.exp(-1 / (0.08 * musikRate));
    var h = 1.0;
    final schlange = <int>[];
    var kopf = 0;
    double hol(int i) => i < n ? g[i] : (ring ? g[i - n] : 1);
    for (var i = -2 * musikRate < -n ? -n : -2 * musikRate; i < n; i++) {
      if (i < 0 && !ring) continue;
      final neu = i + v;
      while (schlange.length > kopf && hol((schlange.last + n) % n) >= hol((neu + n) % n)) {
        schlange.removeLast();
      }
      schlange.add(neu);
      while (schlange[kopf] < i) {
        kopf++;
      }
      final z = hol((schlange[kopf] + n) % n);
      h = z < h ? z + (h - z) * 0.985 : z + (h - z) * los;
      if (i >= 0) m[i] = math.min(h, g[i]);
    }
    for (var i = 0; i < n; i++) {
      l[i] *= m[i];
      r[i] *= m[i];
    }
  }
}

/// Faltungshall mit künstlicher Raumantwort: gefiltertes Rauschen, dessen Höhen
/// schneller ausklingen, dazu wenige frühe Rückwürfe.
class Raum {
  Raum._(this._l, this._r);
  final Float64List _l, _r;

  /// Kleines Zimmer mit Teppich und Bücherregal.
  factory Raum.zimmer() => Raum.neu(0.7, vor: 0.006, dumpf: 0.45, samen: 901);

  /// Salon, kleiner Saal.
  factory Raum.saal() => Raum.neu(1.9, vor: 0.016, dumpf: 0.55, samen: 902);

  /// Gewölbe, Kapelle.
  factory Raum.gewoelbe() => Raum.neu(4.2, vor: 0.028, dumpf: 0.6, samen: 903);

  /// [t60] Nachhall bei 1 kHz; [dumpf] 0..1: wie viel schneller die Höhen vergehen.
  factory Raum.neu(double t60, {double vor = 0.01, double dumpf = 0.5, int samen = 900, double hell = 1}) {
    final n = ((t60 * 1.15 + vor) * musikRate).ceil();
    final aus = [Float64List(n), Float64List(n)];
    const baender = [160.0, 320.0, 640.0, 1280.0, 2560.0, 5120.0, 10240.0];
    for (var k = 0; k < 2; k++) {
      final z = KlangZufall(samen * 7 + k * 131);
      final p = aus[k];
      final ab = (vor * musikRate).round();
      for (final f in baender) {
        // Tiefe klingen etwas länger, Höhen kürzer.
        final okt = math.log(f / 1000) / math.ln2;
        final t = t60 * (okt < 0 ? 1 + 0.08 * -okt : math.pow(1 - dumpf * 0.42, okt).toDouble());
        final bp = Filter.band(f, q: 1.2), bp2 = Filter.band(f, q: 1.2);
        final fall = math.pow(10, -3 / (t * musikRate)).toDouble();
        var g = (f < 250 ? 0.5 : 1.0) * (f > 4000 ? hell * 0.8 : 1.0) * math.sqrt(1000 / f).clamp(0.45, 1.4);
        for (var i = ab; i < n; i++) {
          final an = weich((i - ab) / (0.012 * musikRate));
          p[i] += bp2.schritt(bp.schritt(z.rauschen())) * g * an;
          g *= fall;
        }
      }
      // Frühe Rückwürfe.
      for (var e = 0; e < 7; e++) {
        final j = ab + ((0.004 + 0.045 * z.naechste()) * musikRate * math.min(1.6, 0.6 + t60 * 0.4)).round();
        if (j < n) p[j] += (z.naechste() < 0.5 ? -1 : 1) * (0.55 - 0.05 * e);
      }
      final hp = Filter.hoch(130);
      hp.lauf(p);
      // Gleiche Energie für jeden Raum.
      var e = 0.0;
      for (final v in p) {
        e += v * v;
      }
      final s = 1 / math.sqrt(e);
      for (var i = 0; i < n; i++) {
        p[i] *= s;
      }
    }
    return Raum._(aus[0], aus[1]);
  }

  /// Nur der Hallanteil von [b], im Ring mit umlaufendem Ausklang.
  Bus hall(Bus b) {
    final n = b.n, m = _l.length;
    final g = zweierpotenz(n + m);
    final fft = Fft(g);
    final xr = Float64List(g), xi = Float64List(g), hr = Float64List(g), hi = Float64List(g);
    for (var i = 0; i < n; i++) {
      // Leicht über Kreuz, damit seitliche Instrumente den Raum füllen.
      xr[i] = 0.75 * b.l[i] + 0.25 * b.r[i];
      xi[i] = 0.25 * b.l[i] + 0.75 * b.r[i];
    }
    for (var i = 0; i < m; i++) {
      hr[i] = _l[i];
      hi[i] = _r[i];
    }
    fft.vor(xr, xi);
    fft.vor(hr, hi);
    final yr = Float64List(g), yi = Float64List(g);
    for (var k = 0; k < g; k++) {
      final j = (g - k) & (g - 1);
      // Zwei reelle Signale in einer Transformation: auftrennen, falten, fügen.
      final ar = 0.5 * (xr[k] + xr[j]), ai = 0.5 * (xi[k] - xi[j]);
      final br = 0.5 * (xi[k] + xi[j]), bi = -0.5 * (xr[k] - xr[j]);
      final cr = 0.5 * (hr[k] + hr[j]), ci = 0.5 * (hi[k] - hi[j]);
      final dr = 0.5 * (hi[k] + hi[j]), di = -0.5 * (hr[k] - hr[j]);
      final pr = ar * cr - ai * ci, pi = ar * ci + ai * cr;
      final qr = br * dr - bi * di, qi = br * di + bi * dr;
      yr[k] = pr - qi;
      yi[k] = pi + qr;
    }
    fft.zurueck(yr, yi);
    final aus = Bus(n, ring: b.ring);
    for (var i = 0; i < n + m; i++) {
      if (i < n) {
        aus.l[i] += yr[i];
        aus.r[i] += yi[i];
      } else if (b.ring) {
        aus.l[i % n] += yr[i];
        aus.r[i % n] += yi[i];
      }
    }
    return aus;
  }
}

/// Stereo-WAV, 16 Bit, mit leisem Zittern (Dither) gegen Körnung in Ausklängen.
Uint8List wavStereo16(Bus b, {int samen = 4711}) {
  final n = b.n;
  final d = ByteData(44 + n * 4);
  void kennung(int o, String s) {
    for (var i = 0; i < 4; i++) {
      d.setUint8(o + i, s.codeUnitAt(i));
    }
  }

  kennung(0, 'RIFF');
  d.setUint32(4, 36 + n * 4, Endian.little);
  kennung(8, 'WAVE');
  kennung(12, 'fmt ');
  d.setUint32(16, 16, Endian.little);
  d.setUint16(20, 1, Endian.little);
  d.setUint16(22, 2, Endian.little);
  d.setUint32(24, musikRate, Endian.little);
  d.setUint32(28, musikRate * 4, Endian.little);
  d.setUint16(32, 4, Endian.little);
  d.setUint16(34, 16, Endian.little);
  kennung(36, 'data');
  d.setUint32(40, n * 4, Endian.little);
  final z = KlangZufall(samen);
  int wert(double v) => (klemme(v, -1, 1) * 32766 + (z.naechste() - z.naechste()) * 0.7).round().clamp(-32768, 32767);
  for (var i = 0; i < n; i++) {
    d.setInt16(44 + i * 4, wert(b.l[i]), Endian.little);
    d.setInt16(46 + i * 4, wert(b.r[i]), Endian.little);
  }
  return d.buffer.asUint8List();
}
