import 'dart:math' as math;
import 'dart:ui';

import '../ui/pfade.dart';
import 'bild/stift.dart' show MaterialZufall;

/// Wo zwei Schnipsel aneinander liegen.
class Naht {
  Naht(this.a, this.b, this.mitte, this.richtung, this.laenge);

  final int a, b;
  final Offset mitte;

  /// Winkel der Risskante.
  final double richtung;
  final double laenge;
}

/// Zerlegt einen Umriss in Schnipsel: immer wieder quer durch, so wie man ein
/// Blatt in der Hand zerreißt, oder mit der Schere.
class Zerlegung {
  Zerlegung(Path umriss, int anzahl, {required int samen, this.gerissen = true}) : _z = MaterialZufall(samen) {
    _teile(umriss, anzahl);
    _suche();
  }

  final MaterialZufall _z;
  final bool gerissen;
  final List<Path> formen = [];

  /// Alle Risskanten als Linienzüge, jede nur so lang wie das Stück, das sie teilt.
  final List<List<Offset>> kanten = [];
  final List<Naht> naehte = [];

  void _teile(Path p, int n) {
    if (n <= 1) {
      formen.add(p);
      return;
    }
    final b = p.getBounds(), erste = n ~/ 2, quer = b.width > b.height * _z.zwischen(0.86, 1.16);
    final anteil = erste / n + _z.zwischen(-0.05, 0.05), neigung = _z.zwischen(-0.22, 0.22);
    final o = quer ? Offset(b.left + b.width * anteil, b.center.dy) : Offset(b.center.dx, b.top + b.height * anteil);
    final d = quer ? Offset(math.sin(neigung), math.cos(neigung)) : Offset(math.cos(neigung), math.sin(neigung));
    final halb = b.longestSide * 0.75 + 2;
    final k = kante(o - d * halb, o + d * halb);
    // Die Seite links oder oberhalb der Kante, weit über das Blatt hinaus.
    final weg = (quer ? const Offset(-1, 0) : const Offset(0, -1)) * halb * 2;
    final seite = Path()..addPolygon([...k, k.last + weg, k.first + weg], true);
    kanten.add([for (final q in k) if (p.contains(q)) q]);
    _teile(verschneide(PathOperation.intersect, p, seite), erste);
    _teile(verschneide(PathOperation.difference, p, seite), n - erste);
  }

  /// Eine Kante von [a] nach [e]: gerissen und fransig oder sanft geschnitten.
  List<Offset> kante(Offset a, Offset e) {
    final l = (e - a).distance, n = Offset(-(e - a).dy, (e - a).dx) / l;
    var hoehen = [0.0, for (var i = 0; i < 4; i++) _z.zwischen(-1, 1) * l * (gerissen ? 0.022 : 0.012), 0.0];
    var staerke = l * 0.012;
    while (l / (hoehen.length - 1) > (gerissen ? 0.4 : 0.8)) {
      final neu = <double>[];
      for (var i = 0; i < hoehen.length - 1; i++) {
        // Ohne Fransen bleibt die Kurve glatt, weil nur gemittelt wird.
        neu
          ..add(gerissen || i == 0 ? hoehen[i] : (hoehen[i - 1] + 2 * hoehen[i] + hoehen[i + 1]) / 4)
          ..add((hoehen[i] + hoehen[i + 1]) / 2 + (gerissen ? _z.zwischen(-1, 1) * staerke : 0));
      }
      hoehen = [...neu, hoehen.last];
      staerke *= 0.62;
    }
    return [for (var i = 0; i < hoehen.length; i++) Offset.lerp(a, e, i / (hoehen.length - 1))! + n * hoehen[i]];
  }

  void _suche() {
    final kaesten = [for (final f in formen) f.getBounds()];
    int bei(Offset p) {
      for (var i = 0; i < formen.length; i++) {
        if (kaesten[i].contains(p) && formen[i].contains(p)) return i;
      }
      return -1;
    }

    final funde = <(int, int), List<Offset>>{};
    for (final k in kanten) {
      for (var i = 1; i < k.length; i += 2) {
        final d = k[i] - k[i - 1], n = Offset(-d.dy, d.dx) / d.distance * 0.3;
        final a = bei(k[i] + n), b = bei(k[i] - n);
        if (a >= 0 && b >= 0 && a != b) funde.putIfAbsent((math.min(a, b), math.max(a, b)), () => []).add(k[i]);
      }
    }
    funde.forEach((paar, p) {
      final l = (p.last - p.first).distance;
      if (l < 1.5) return;
      naehte.add(Naht(paar.$1, paar.$2, p[p.length ~/ 2], (p.last - p.first).direction, l));
    });
  }
}
