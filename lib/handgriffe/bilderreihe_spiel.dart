import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein gemaltes Bild und was man sieht, wenn man es sich genau ansieht.
class Reihenbild {
  Reihenbild(Map<String, Object?> d) : motiv = d.text('id'), text = d.text('text'), wer = d.text('wer'), wasser = d.zahl('wasser'), hand = d.ja('hand'), rand = d.ja('rand'), fleck = d.ja('fleck');

  final String motiv, text, wer;

  /// Nur für Blätter: wie voll der Eimer ist, von null bis eins. Darüber läuft er über.
  final double wasser;

  /// Auch nur für Blätter: eine weiße Hand am linken Rand, etwas Hingekritzeltes, ein Fleck vom Käse.
  final bool hand, rand, fleck;
}

/// Bilder ohne Datum. Auf jedem wächst etwas, und danach bringt man sie in die richtige Reihenfolge. In der Szene stehen sie
/// schon richtig, gemischt wird hier.
class BilderreiheSpiel extends ChangeNotifier {
  BilderreiheSpiel(this.szene) {
    bilder = [for (final d in szene.liste('bilder')) Reihenbild(d)];
    folge = mischeFest(bilder.length, '${szene.text('id')} ${szene.text('bild')}');
    // Am Anfang ist keins an seinem Platz.
    final n = bilder.length;
    for (var i = 0; i < n && n > 1; i++) {
      if (folge[i] != i) continue;
      final k = (i + 1) % n;
      folge[i] = folge[k];
      folge[k] = i;
    }
  }

  final Map<String, Object?> szene;
  late final List<Reihenbild> bilder;

  /// Welches Bild an welchem Platz ist.
  late final List<int> folge;

  /// Wo das Bild in der Hand gerade hinkäme. Die anderen machen dort schon Platz.
  int? _hand, _platz;

  /// Schon aus der Nähe angesehen.
  final gesehen = <int>{};

  /// Was ein Tipp hervorhebt, und wohin es gehört.
  int? gezeigt;
  int fehler = 0, tipps = 0;
  bool geschafft = false, bewegt = false;

  /// Sekunden seit dem Schluss: Dann laufen die Bilder einmal durch wie ein Daumenkino.
  double vorbei = 0;

  /// So lange bleibt jedes Bild im Daumenkino stehen.
  static const takt = 0.62;

  /// Das Bild, das im Daumenkino gerade dran ist, minus eins davor und danach.
  int get kino => !geschafft || vorbei < 0.5 || vorbei >= kinoEnde ? -1 : math.min(bilder.length - 1, (vorbei - 0.5) ~/ takt);
  double get kinoEnde => 0.5 + takt * bilder.length + 0.7;
  bool get fertig => geschafft && vorbei >= kinoEnde;

  int get richtig => [for (var i = 0; i < folge.length; i++) if (folge[i] == i) i].length;

  /// Die Ordnung, wie man sie gerade sieht.
  List<int> get sicht => switch ((_hand, _platz)) {
    (final h?, final p?) => [...folge]
      ..remove(h)
      ..insert(p, h),
    _ => folge,
  };

  void siehAn(int bild) {
    gesehen.add(bild);
    notifyListeners();
  }

  /// [bild] schwebt über [platz]. Wahr, wenn die anderen dafür rücken.
  bool halte(int bild, int platz) {
    if (geschafft || _hand == bild && _platz == platz) return false;
    _hand = bild;
    _platz = platz.clamp(0, folge.length - 1);
    notifyListeners();
    return true;
  }

  /// Losgelassen. Wahr, wenn sich die Ordnung geändert hat.
  bool lege() {
    final h = _hand, p = _platz;
    _hand = _platz = null;
    if (h == null || p == null || folge[p] == h) return false;
    folge
      ..remove(h)
      ..insert(p, h);
    bewegt = true;
    if (gezeigt == h && folge[h] == h) gezeigt = null;
    notifyListeners();
    return true;
  }

  void lasse() {
    _hand = _platz = null;
    notifyListeners();
  }

  bool pruefe() {
    if (richtig == folge.length) {
      geschafft = true;
      gezeigt = null;
    } else {
      fehler++;
    }
    notifyListeners();
    return geschafft;
  }

  /// Zeigt das erste Bild, das noch nicht an seinem Platz ist, und liefert ihn. Steht alles richtig, kommt nichts.
  int? tipp() {
    tipps++;
    gezeigt = [for (var i = 0; i < folge.length; i++) if (folge[i] != i) i].firstOrNull;
    notifyListeners();
    return gezeigt;
  }

  void schritt(double dt) {
    if (!geschafft || fertig) return;
    vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps * 2 + fehler;
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 1 ? 3 : (l <= 4 ? 2 : 1));
  }
}
