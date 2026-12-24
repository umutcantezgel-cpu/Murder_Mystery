import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../stil/mappe/material.dart' show MaterialZufall;
import 'abdruck_spiel.dart' show samenAus;
import 'handgriff.dart';

/// Ein Zwerg im Regal und das Schild, das er bis eben um den Hals hatte.
class Regalzwerg {
  Regalzwerg(this.art, {required this.schild, required this.gut, required this.nummer});

  /// Was er anstellt, siehe `Zwergenbild.arten`.
  final String art;
  final String schild, gut;
  final int nummer;

  /// Seit wann das Schild wieder hängt und wie sehr er noch wackelt.
  double seit = 0, wackelt = 0;
  bool haengt = false;
  Rect ort = Rect.zero;
}

/// Zwölf Zwerge, zwölf Schilder, und keiner sagt, was er angestellt hat.
class ZwergeSpiel extends ChangeNotifier {
  ZwergeSpiel(this.szene) {
    for (final z in szene.liste('zwerge')) {
      zwerge.add(Regalzwerg(z.text('id'), schild: z.text('text'), gut: z.text('gut'), nummer: (z['nr'] as num?)?.toInt() ?? 0));
    }
    stapel = [for (var i = 0; i < zwerge.length; i++) i];
    final z = MaterialZufall(samenAus(szene.text('id', 'zwerge')));
    for (var i = stapel.length - 1; i > 0; i--) {
      final k = (z.naechste() * (i + 1)).floor().clamp(0, i), alt = stapel[i];
      stapel[i] = stapel[k];
      stapel[k] = alt;
    }
  }

  final Map<String, Object?> szene;
  final zwerge = <Regalzwerg>[];

  /// Die Schilder, die noch unten liegen. Das erste liegt oben und ist zu lesen.
  late final List<int> stapel;
  int tipps = 0, daneben = 0, reihen = 1, spalten = 1;
  int? hilft;
  double vorbei = 0, blaettert = 1;
  Rect regal = Rect.zero, brett = Rect.zero;

  int get gesamt => zwerge.length;
  int get gehaengt => zwerge.where((z) => z.haengt).length;
  bool get geschafft => stapel.isEmpty;
  bool get fertig => geschafft && vorbei > 1.6;
  Regalzwerg? get dran => stapel.isEmpty ? null : zwerge[stapel.first];

  /// Teilt den Platz auf: erst das Schild, das man gerade in der Hand hat (oben, auf breiten Schirmen links), dann das Regal.
  /// Ganz unten bleibt Luft für das, was man denkt.
  void stelleAuf(Rect frei) {
    final steht = frei.height > frei.width, hoch = steht ? math.min(14.0, frei.height * 0.23) : math.min(11.0, frei.width * 0.09), breit = steht ? math.min(frei.width - 4, hoch * 3.5) : hoch * 2.9;
    final platz = steht ? Rect.fromLTRB(frei.left, frei.top + hoch + 3, frei.right, frei.bottom - 9) : Rect.fromLTRB(frei.left + breit + 4, frei.top + 1, frei.right - 7, frei.bottom - 4);
    var beste = 0.0;
    for (var n = 2; n <= zwerge.length; n++) {
      final r = (zwerge.length / n).ceil(), z = math.min(platz.width / n / 13, platz.height / r / 20);
      if (z <= beste || zwerge.length % n != 0) continue;
      beste = z;
      spalten = n;
      reihen = r;
    }
    final b = math.min(platz.width, spalten * beste * 15.5), h = math.min(platz.height, reihen * beste * 22);
    regal = Rect.fromCenter(center: platz.center, width: b, height: h);
    for (final (i, z) in zwerge.indexed) {
      z.ort = Rect.fromLTWH(regal.left + i % spalten * b / spalten, regal.top + i ~/ spalten * h / reihen, b / spalten, h / reihen);
    }
    brett = Rect.fromCenter(center: steht ? Offset(frei.center.dx, frei.top + 1 + hoch / 2) : Offset(frei.left + 1 + breit / 2, platz.center.dy), width: breit, height: hoch);
  }

  int? bei(Offset p) {
    final i = zwerge.indexWhere((z) => z.ort.contains(p));
    return i < 0 ? null : i;
  }

  /// Legt das oberste Schild nach hinten.
  void weiter() {
    if (stapel.length < 2) return;
    stapel.add(stapel.removeAt(0));
    hilft = null;
    blaettert = 0;
    notifyListeners();
  }

  /// Hängt das oberste Schild dem Zwerg [i] um. Wahr, wenn es seins ist.
  bool haenge(int i) {
    if (stapel.isEmpty || zwerge[i].haengt) return false;
    if (stapel.first != i) {
      daneben++;
      zwerge[i].wackelt = 1;
      notifyListeners();
      return false;
    }
    stapel.removeAt(0);
    zwerge[i]
      ..haengt = true
      ..seit = 0
      ..wackelt = 0.6;
    hilft = null;
    blaettert = 0;
    notifyListeners();
    return true;
  }

  void tipp() {
    if (stapel.isEmpty) return;
    tipps++;
    hilft = stapel.first;
    notifyListeners();
  }

  void schritt(double dt) {
    blaettert = math.min(1, blaettert + dt / 0.28);
    for (final z in zwerge) {
      z
        ..seit += dt
        ..wackelt = math.max(0, z.wackelt - dt / 0.8);
    }
    if (geschafft) vorbei += dt;
    notifyListeners();
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && daneben < 3
        ? 3
        : tipps < 3 && daneben < 7
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
