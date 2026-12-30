import 'dart:math' as math;

import 'torte.dart' show Punkt;

/// Wie rund ein Strich geworden ist. Gemessen wird gegen den Kreis, der ihm am nächsten kommt.
class Rundung {
  const Rundung._(this.mitte, this.radius, this.daneben, this.form);
  final Punkt mitte;
  final double radius;

  /// Tausendstel, die zum vollkommenen Kreis fehlen.
  final int daneben;

  /// Der Umriss als acht Abstände von der Mitte, jeder eine Stufe von 0 bis 31, bei drei Uhr angefangen.
  final List<int> form;

  /// Alles in einer Zahl: hinten, was fehlt, davor die Form. Das passt auch im Browser noch genau.
  int get antwort => form.reversed.fold(0, (n, s) => n * _stufen + s) * 1000 + daneben;
}

/// Warum ein Strich noch kein Monokel ist.
enum Strichfehler { offen, klein }

/// Ein Kreis in einem Zug.
abstract final class Monokel {
  /// Der Rand des Bildes liegt bei eins. Kleiner passt es auf kein Auge.
  static const kleinster = 0.2;

  /// So viele Grad müssen es mindestens sein, und so scharf wird gemessen.
  static const _rundum = 300, _streng = 3.0;
  static const _faecher = 72;

  static int daneben(int antwort) => antwort % 1000;

  /// Die acht Abstände, im Verhältnis zum Halbmesser.
  static List<double> form(int antwort) {
    var n = antwort ~/ 1000;
    return [
      for (var i = 0; i < 8; i++)
        () {
          final s = n % _stufen;
          n = n ~/ _stufen;
          return _eng + s * _weite / (_stufen - 1);
        }(),
    ];
  }

  static bool gueltig(int antwort) => antwort >= 0 && antwort < _alle;

  /// Ein sauberer Strich, so wie ihn die Tests und die Bilder brauchen.
  static int ausgedacht(int daneben, List<double> form) => Rundung._((x: 0, y: 0), 1, daneben, [for (final f in form) _stufe(f)]).antwort;

  static int _stufe(double f) => ((f - _eng) / _weite * (_stufen - 1)).round().clamp(0, _stufen - 1);

  /// Der Abstand von der Mitte in Richtung [winkel], weich durch die acht Stellen gelegt.
  static double abstand(List<double> form, double winkel) {
    final t = (winkel / (2 * math.pi) * 8) % 8, i = t.floor(), u = t - i;
    double f(int k) => form[(i + k) % 8];
    final a = f(7), b = f(0), c = f(1), d = f(2);
    return b + u * ((c - a) / 2 + u * (a - 2.5 * b + 2 * c - d / 2 + u * (1.5 * (b - c) + (d - a) / 2)));
  }

  /// Misst den Strich. Zählt er nicht, steht in [fehler], warum.
  static ({Rundung? rund, Strichfehler? fehler}) miss(List<Punkt> strich) {
    const offen = (rund: null, fehler: Strichfehler.offen), klein = (rund: null, fehler: Strichfehler.klein);
    final p = _gleichmaessig(strich);
    if (p == null) return klein;
    final kreis = _kreis(p);
    if (kreis == null) return offen;
    final (m, r) = kreis;
    final summe = List.filled(_faecher, 0.0), fehl = List.filled(_faecher, 0.0), zahl = List.filled(_faecher, 0);
    for (final e in p) {
      final dx = e.x - m.x, dy = e.y - m.y, d = math.sqrt(dx * dx + dy * dy), i = ((math.atan2(dy, dx) / (2 * math.pi) + 1) % 1 * _faecher).floor() % _faecher;
      summe[i] += d;
      fehl[i] += (d - r).abs();
      zahl[i]++;
    }
    if (zahl.where((n) => n > 0).length * 360 < _rundum * _faecher) return offen;
    if (r < kleinster) return klein;
    // Wo nichts gemalt ist, geht es geradewegs vom einen Ende zum anderen, und die Lücke kostet extra.
    final weit = List.filled(_faecher, 0.0);
    var alles = 0.0;
    for (var i = 0; i < _faecher; i++) {
      if (zahl[i] > 0) {
        weit[i] = summe[i] / zahl[i];
        alles += fehl[i] / zahl[i] / r;
        continue;
      }
      var vor = 1, nach = 1;
      while (zahl[(i - vor) % _faecher] == 0) {
        vor++;
      }
      while (zahl[(i + nach) % _faecher] == 0) {
        nach++;
      }
      final a = (i - vor) % _faecher, b = (i + nach) % _faecher;
      weit[i] = (summe[a] / zahl[a] * nach + summe[b] / zahl[b] * vor) / (vor + nach);
      alles += (weit[i] - r).abs() / r + 0.1;
    }
    final stellen = [
      for (var i = 0; i < 8; i++)
        () {
          const breit = 2;
          var s = 0.0;
          for (var k = -breit; k <= breit; k++) {
            s += weit[(i * _faecher ~/ 8 + k) % _faecher];
          }
          return _stufe(s / (2 * breit + 1) / r);
        }(),
    ];
    return (rund: Rundung._(m, r, (alles / _faecher * _streng * 1000).round().clamp(0, 999), stellen), fehler: null);
  }

  /// Gleich weit auseinander, damit langsames Malen nicht mehr zählt als schnelles.
  static List<Punkt>? _gleichmaessig(List<Punkt> strich) {
    const n = 360;
    var lang = 0.0;
    for (var i = 1; i < strich.length; i++) {
      lang += _weg(strich[i - 1], strich[i]);
    }
    if (lang < kleinster) return null;
    final aus = <Punkt>[strich.first];
    var i = 1, rest = lang / n, a = strich.first;
    while (i < strich.length && aus.length < n) {
      final d = _weg(a, strich[i]);
      if (d < rest) {
        rest -= d;
        a = strich[i++];
        continue;
      }
      final t = rest / d;
      a = (x: a.x + (strich[i].x - a.x) * t, y: a.y + (strich[i].y - a.y) * t);
      aus.add(a);
      rest = lang / n;
    }
    return aus;
  }

  static double _weg(Punkt a, Punkt b) => math.sqrt((a.x - b.x) * (a.x - b.x) + (a.y - b.y) * (a.y - b.y));

  /// Der Kreis mit den kleinsten Abstandsquadraten.
  static (Punkt, double)? _kreis(List<Punkt> p) {
    final n = p.length, mx = p.fold(0.0, (s, e) => s + e.x) / n, my = p.fold(0.0, (s, e) => s + e.y) / n;
    var xx = 0.0, yy = 0.0, xy = 0.0, xz = 0.0, yz = 0.0, z = 0.0;
    for (final e in p) {
      final x = e.x - mx, y = e.y - my, q = x * x + y * y;
      xx += x * x;
      yy += y * y;
      xy += x * y;
      xz += x * q;
      yz += y * q;
      z += q;
    }
    final det = xx * yy - xy * xy;
    // Ein gerader Strich hat keine Mitte.
    if (det.abs() < 1e-6 * z * z) return null;
    final a = (xz * yy - yz * xy) / det / 2, b = (yz * xx - xz * xy) / det / 2;
    return ((x: mx + a, y: my + b), math.sqrt(a * a + b * b + z / n));
  }
}

const _stufen = 32, _eng = 0.6, _weite = 0.8;
const _alle = 1000 * 1099511627776;
