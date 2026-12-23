import 'dart:math' as math;
import 'dart:typed_data';

import '../zufall.dart';

/// Abtastrate der Musik und der Stereo-Klänge.
const int musikRate = 44100;

const double zweiPi = 2 * math.pi;

/// Frequenz einer MIDI-Note (A4 = 69 = 440 Hz).
double frequenz(num midi) => 440.0 * math.pow(2, (midi - 69) / 12).toDouble();

/// MIDI-Note einer Frequenz.
double midiVon(double f) => 69 + 12 * math.log(f / 440) / math.ln2;

double klemme(double v, double a, double b) => v < a ? a : (v > b ? b : v);

/// Weicher Anstieg 0..1 (Kosinus).
double weich(double x) => x <= 0 ? 0 : (x >= 1 ? 1 : 0.5 - 0.5 * math.cos(math.pi * x));

/// Zweikanaliger Klang vor dem Mischen. Mono-Klänge teilen sich einen Puffer.
class Probe {
  Probe(this.l, this.r);
  factory Probe.neu(double sekunden) {
    final n = (sekunden * musikRate).ceil();
    return Probe(Float64List(n), Float64List(n));
  }
  factory Probe.mono(Float64List p) => Probe(p, p);

  final Float64List l, r;
  int get laenge => l.length;
  bool get istMono => identical(l, r);
}

/// Biquad nach dem RBJ-Kochbuch, mit freier Abtastrate der Musik.
class Filter {
  Filter._(this._b0, this._b1, this._b2, this._a1, this._a2);
  double _b0, _b1, _b2, _a1, _a2;
  double _z1 = 0, _z2 = 0;

  static (double, double, double) _w(double f, double q) {
    final w = zweiPi * klemme(f, 5, musikRate * 0.48) / musikRate;
    return (math.cos(w), math.sin(w), math.sin(w) / (2 * q));
  }

  factory Filter.tief(double f, {double q = 0.707}) {
    final (c, _, a) = _w(f, q);
    final n = 1 + a;
    return Filter._((1 - c) / 2 / n, (1 - c) / n, (1 - c) / 2 / n, -2 * c / n, (1 - a) / n);
  }

  factory Filter.hoch(double f, {double q = 0.707}) {
    final (c, _, a) = _w(f, q);
    final n = 1 + a;
    return Filter._((1 + c) / 2 / n, -(1 + c) / n, (1 + c) / 2 / n, -2 * c / n, (1 - a) / n);
  }

  /// Bandpass mit Spitze 1.
  factory Filter.band(double f, {double q = 1}) {
    final (c, _, a) = _w(f, q);
    final n = 1 + a;
    return Filter._(a / n, 0, -a / n, -2 * c / n, (1 - a) / n);
  }

  /// Glocke mit [db] Anhebung oder Absenkung.
  factory Filter.glocke(double f, double db, {double q = 1}) {
    final (c, _, a) = _w(f, q);
    final g = math.pow(10, db / 40).toDouble();
    final n = 1 + a / g;
    return Filter._((1 + a * g) / n, -2 * c / n, (1 - a * g) / n, -2 * c / n, (1 - a / g) / n);
  }

  factory Filter.tiefRegal(double f, double db) => _regal(f, db, -1);
  factory Filter.hochRegal(double f, double db) => _regal(f, db, 1);

  static Filter _regal(double f, double db, int s) {
    final (c, _, a) = _w(f, 0.707);
    final g = math.pow(10, db / 40).toDouble();
    final w = 2 * math.sqrt(g) * a;
    final n = (g + 1) + s * -1 * (g - 1) * c + w;
    return Filter._(
      g * ((g + 1) + s * (g - 1) * c + w) / n,
      -2.0 * s * g * ((g - 1) + s * (g + 1) * c) / n,
      g * ((g + 1) + s * (g - 1) * c - w) / n,
      2.0 * s * ((g - 1) - s * (g + 1) * c) / n,
      ((g + 1) - s * (g - 1) * c - w) / n,
    );
  }

  /// Übernimmt die Kennwerte von [f], behält aber den Zustand (gleitende Filter).
  void stimme(Filter f) {
    _b0 = f._b0;
    _b1 = f._b1;
    _b2 = f._b2;
    _a1 = f._a1;
    _a2 = f._a2;
  }

  double schritt(double x) {
    final y = _b0 * x + _z1;
    _z1 = _b1 * x - _a1 * y + _z2;
    _z2 = _b2 * x - _a2 * y;
    return y;
  }

  void lauf(Float64List p) {
    for (var i = 0; i < p.length; i++) {
      p[i] = schritt(p[i]);
    }
  }
}

/// Einpoliger Tiefpass (billig, weich).
class Glatt {
  Glatt(double f) : k = 1 - math.exp(-zweiPi * f / musikRate);
  double k;
  double y = 0;
  double schritt(double x) => y += k * (x - y);
}

/// Resonantes Zustandsfilter, je Probe verstellbar (Synthesizer).
class Leiter {
  double _a = 0, _b = 0;
  double tief(double x, double f, double q) {
    final g = math.tan(math.pi * klemme(f, 20, musikRate * 0.45) / musikRate);
    final k = 1 / q;
    final a1 = 1 / (1 + g * (g + k));
    final a2 = g * a1;
    final v3 = x - _b;
    final v1 = a1 * _a + a2 * v3;
    final v2 = _b + a2 * _a + g * a2 * v3;
    _a = 2 * v1 - _a;
    _b = 2 * v2 - _b;
    return v2;
  }
}

/// Bandbegrenzter Sägezahn und Puls (PolyBLEP).
class Schwinger {
  Schwinger([this.phase = 0]);
  double phase;

  static double _blep(double t, double dt) {
    if (t < dt) {
      final x = t / dt;
      return x + x - x * x - 1;
    }
    if (t > 1 - dt) {
      final x = (t - 1) / dt;
      return x * x + x + x + 1;
    }
    return 0;
  }

  double saege(double f) {
    final dt = f / musikRate;
    phase += dt;
    if (phase >= 1) phase -= 1;
    return 2 * phase - 1 - _blep(phase, dt);
  }

  double puls(double f, double breite) {
    final dt = f / musikRate;
    phase += dt;
    if (phase >= 1) phase -= 1;
    var v = phase < breite ? 1.0 : -1.0;
    v += _blep(phase, dt);
    var t2 = phase - breite;
    if (t2 < 0) t2 += 1;
    v -= _blep(t2, dt);
    return v - (2 * breite - 1);
  }

  double sinus(double f) {
    phase += f / musikRate;
    if (phase >= 1) phase -= 1;
    return math.sin(zweiPi * phase);
  }
}

/// Addiert eine gedämpfte Sinusschwingung (Mode) nach [ziel]: Frequenz [f],
/// Stärke [a], Nachhall [t60] in Sekunden. Rekursion ohne Sinusaufruf je Probe.
void mode(Float64List ziel, double f, double a, double t60, {double phase = 0, int ab = 0, int? bis}) {
  if (f <= 0 || f > musikRate * 0.46 || a.abs() < 1e-7 || t60 <= 0) return;
  final w = zweiPi * f / musikRate;
  final r = math.pow(10, -3 / (t60 * musikRate)).toDouble();
  final c = 2 * r * math.cos(w), d = -r * r;
  // y[-1] und y[-2] so, dass y[n] = a r^n sin(w n + phase).
  var y1 = a / r * math.sin(phase - w);
  var y2 = a / (r * r) * math.sin(phase - 2 * w);
  // Bis −100 dB unter Vollpegel.
  final ende = math.min(bis ?? ziel.length, ab + (t60 * musikRate * (5 + math.log(a.abs()) / math.ln10) / 3).ceil());
  final n = math.min(ende, ziel.length);
  for (var i = ab; i < n; i++) {
    final y = c * y1 + d * y2;
    ziel[i] += y;
    y2 = y1;
    y1 = y;
  }
}

/// Ausklang ab dem Loslassen: ab [los] Sekunden in [tau] Sekunden weg.
void daempfe(Probe p, double los, double tau) {
  final ab = (los * musikRate).round();
  final k = math.exp(-1 / (tau * musikRate));
  void lauf(Float64List x) {
    var g = 1.0;
    for (var i = math.max(0, ab); i < x.length; i++) {
      x[i] *= g;
      g *= k;
    }
  }

  lauf(p.l);
  if (!p.istMono) lauf(p.r);
}

/// Anfang weich einblenden und die letzten Proben ausblenden (kein Knacken).
void kanten(Probe p, {double ein = 0.002, double aus = 0.01}) {
  final e = math.max(1, (ein * musikRate).round()), a = math.max(1, (aus * musikRate).round());
  void lauf(Float64List x) {
    for (var i = 0; i < e && i < x.length; i++) {
      x[i] *= weich(i / e);
    }
    for (var i = 0; i < a && i < x.length; i++) {
      x[x.length - 1 - i] *= weich(i / a);
    }
  }

  lauf(p.l);
  if (!p.istMono) lauf(p.r);
}

/// Langsam wandernder Zufall in [-1, 1] (für Tonhöhe, Bogen, Atem).
class Wanderer {
  Wanderer(this._z, double hz) : _n = math.max(1, (musikRate / hz).round()) {
    _a = _z.rauschen();
    _b = _z.rauschen();
    _i = (_z.naechste() * _n).floor();
  }
  final KlangZufall _z;
  final int _n;
  late double _a, _b;
  late int _i;
  double schritt() {
    if (_i >= _n) {
      _i = 0;
      _a = _b;
      _b = _z.rauschen();
    }
    final t = _i++ / _n;
    return _a + (_b - _a) * (t * t * (3 - 2 * t));
  }
}

/// Rosa Rauschen (Voss/Kellet), etwa ±1.
class RosaRauschen {
  RosaRauschen(this._z);
  final KlangZufall _z;
  double _b0 = 0, _b1 = 0, _b2 = 0;
  double schritt() {
    final w = _z.rauschen();
    _b0 = 0.99765 * _b0 + w * 0.0990460;
    _b1 = 0.96300 * _b1 + w * 0.2965164;
    _b2 = 0.57000 * _b2 + w * 1.0526913;
    return (_b0 + _b1 + _b2 + w * 0.1848) * 0.22;
  }
}
