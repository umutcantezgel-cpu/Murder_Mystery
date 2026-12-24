import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';

import 'brief_spiel.dart' show Briefstelle;
import 'handgriff.dart';

/// Durchgedrückte Schrift freireiben: Der Stift liegt flach und schwärzt das Blatt,
/// nur die Rillen bleiben weiß. Ist genug frei, liest man und tippt an, was etwas verrät.
///
/// Gerechnet wird in den Maßen des Blatts, dessen Mitte im Ursprung liegt.
class SchraffurSpiel extends ChangeNotifier {
  SchraffurSpiel(this.szene) {
    final v = switch (szene.text('format', 'hoch')) {
      'quer' => 1.4,
      'quadrat' => 1.0,
      'streifen' => 2.2,
      _ => 0.78,
    };
    blatt = Rect.fromCenter(center: Offset.zero, width: 40 * math.sqrt(v), height: 40 / math.sqrt(v));
    stellen = [for (final s in szene.liste('stellen')) Briefstelle(s.text('id'), s.text('worte'), s.text('name'), s.text('text'), noetig: s['noetig'] != false)];
    _spalten = (blatt.width / zelle).ceil();
    _reihen = (blatt.height / zelle).ceil();
    _frei = List.filled(_spalten * _reihen, false);
  }

  final Map<String, Object?> szene;
  late final Rect blatt;
  late final List<Briefstelle> stellen;

  /// So breit liegt die Mine auf (halbe Breite), und so fein wird gezählt.
  static const mine = 2.7, zelle = 1.5, genug = 0.86;

  late final int _spalten, _reihen;
  late final List<bool> _frei;

  /// Zellen, in denen Schrift steht, je Zeile.
  List<List<int>> _schrift = const [];

  /// Wo geschrieben steht, sagt der Satz: ein Kasten je Zeile.
  void beschrifte(List<Rect> zeilen) {
    _schrift = [
      for (final r in zeilen)
        [
          for (var y = 0; y < _reihen; y++)
            for (var x = 0; x < _spalten; x++)
              if (r.contains(_mitte(y * _spalten + x))) y * _spalten + x,
        ],
    ]..removeWhere((z) => z.isEmpty);
  }

  Offset _mitte(int i) => blatt.topLeft + Offset((i % _spalten + 0.5) * zelle, (i ~/ _spalten + 0.5) * zelle);

  /// Freigerieben ist alles, was der Stift berührt hat, dazu, was ein Tipp ergänzt.
  bool gelegt = false;
  int tipps = 0, fehler = 0;
  Briefstelle? tippStelle;

  /// 0 beim Reiben, wächst bis 1, wenn der Rest des Blatts von selbst dunkel wird.
  double ganz = 0;

  /// Wie viel der Schrift schon zu lesen ist, 0 bis 1.
  double get anteil {
    final n = _schrift.fold(0, (a, z) => a + z.length);
    return n == 0 ? 0 : _schrift.fold(0, (a, z) => a + z.where((i) => _frei[i]).length) / n;
  }

  bool get fertig => gelegt && stellen.every((s) => s.gefunden || !s.noetig);

  /// Reibt von [a] nach [b]. Wahr, wenn dabei Neues zum Vorschein kam.
  bool reibe(Offset a, Offset b) {
    if (gelegt) return false;
    final n = math.max(1, ((b - a).distance / (mine * 0.6)).ceil());
    var neu = false;
    for (var k = 0; k <= n; k++) {
      final p = Offset.lerp(a, b, k / n)! - blatt.topLeft;
      for (var y = math.max(0, ((p.dy - mine) / zelle).floor()); y < math.min(_reihen, (p.dy + mine) / zelle); y++) {
        for (var x = math.max(0, ((p.dx - mine) / zelle).floor()); x < math.min(_spalten, (p.dx + mine) / zelle); x++) {
          if (_frei[y * _spalten + x] || (Offset((x + 0.5) * zelle, (y + 0.5) * zelle) - p).distance > mine) continue;
          neu = _frei[y * _spalten + x] = true;
        }
      }
    }
    if (anteil >= genug) gelegt = true;
    notifyListeners();
    return neu;
  }

  bool schritt(double dt) {
    if (!gelegt || ganz >= 1) return tippStelle != null;
    ganz = math.min(1, ganz + dt * 1.3);
    notifyListeners();
    return true;
  }

  /// Beim Reiben: die nächste Zeile, die noch fehlt, als Weg von links nach rechts. Beim Lesen: `null`, dann steht [tippStelle].
  (Offset, Offset)? tipp() {
    if (gelegt) {
      final s = stellen.where((s) => !s.gefunden && s.noetig).firstOrNull;
      if (s != null && tippStelle != s) tipps++;
      tippStelle = s;
      notifyListeners();
      return null;
    }
    final z = _schrift.where((z) => z.any((i) => !_frei[i])).firstOrNull;
    if (z == null) return null;
    tipps++;
    final m = z.map(_mitte), y = m.fold(0.0, (a, p) => a + p.dy) / z.length;
    return (Offset(m.fold(double.infinity, (a, p) => math.min(a, p.dx)), y), Offset(m.fold(double.negativeInfinity, (a, p) => math.max(a, p.dx)), y));
  }

  void finde(Briefstelle s) {
    s.gefunden = true;
    if (tippStelle == s) tippStelle = null;
    notifyListeners();
  }

  void irre() => fehler++;

  /// Der Stift schwebt nur, aber er bewegt sich.
  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: fertig,
    guete: !fertig
        ? 0
        : tipps == 0 && fehler < 2
        ? 3
        : tipps < 3 && fehler < 4
        ? 2
        : 1,
    gefunden: {
      if (gelegt && szene.text('id').isNotEmpty) szene.text('id'),
      for (final s in stellen)
        if (s.gefunden) s.id,
    },
  );
}
