import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Einschenkereignis { verschuettet, zuVoll, gut, geschafft }

/// Eine Tasse und wie voll sie werden soll.
class Tasse {
  Tasse(Map<String, Object?> m) : id = m.text('id'), name = m.text('name'), ziel = m.zahl('ziel', 0.8), text = m.text('text');

  final String id, name, text;
  final double ziel;

  /// Wie voll sie ist, eins ist der Rand, und seit wann es stimmt.
  double stand = 0, seit = 0;
  bool gut = false;

  bool get zuVoll => stand > ziel + EinschenkSpiel.genau;
  bool get passt => (stand - ziel).abs() <= EinschenkSpiel.genau;
}

/// Einschenken: die Kanne über eine Tasse halten, neigen und rechtzeitig wieder aufhören.
/// Je leerer die Kanne wird, desto weiter muss man sie neigen. Was zu viel ist, trinkt man ab.
class EinschenkSpiel extends ChangeNotifier {
  EinschenkSpiel(this.szene) : tassen = [for (final t in szene.liste('tassen')) Tasse(t)] {
    _gesamt = tassen.fold(0.0, (a, t) => a + t.ziel);
  }

  final Map<String, Object?> szene;
  final List<Tasse> tassen;
  late final double _gesamt;

  /// So genau muss es sein, und so schnell steigt es bei ganz geneigter Kanne.
  static const genau = 0.075, tempo = 0.62;

  /// Wie weit die Kanne geneigt ist und wie stark es gerade fließt, 0 bis 1.
  double neigung = 0, strom = 0;

  /// Was schon aus der Kanne ist und was davon danebenging, in Tassen.
  double geflossen = 0, daneben = 0;
  double _gemeldet = 0, _still = 0, vorbei = 0;
  int tipps = 0;

  /// Ab dieser Neigung fließt es.
  double get schwelle => 0.24 + 0.28 * (geflossen / _gesamt).clamp(0, 1);

  /// Was noch in der Kanne ist, eins bis null. Ein kleiner Rest bleibt immer.
  double get rest => (1 - 0.85 * geflossen / _gesamt).clamp(0.05, 1);

  bool get geschafft => tassen.every((t) => t.gut);
  bool get fertig => geschafft && vorbei >= 0.8;

  /// Die nächste Tasse, die noch nicht stimmt.
  int? get naechste {
    final i = tassen.indexWhere((t) => !t.gut);
    return i < 0 ? null : i;
  }

  void neige(double n) {
    neigung = geschafft ? 0 : n.clamp(0, 1);
    notifyListeners();
  }

  /// Einen Schluck abtrinken. Wahr, wenn es dort etwas abzutrinken gab.
  bool schluck(int i) {
    final t = tassen[i];
    if (!t.zuVoll) return false;
    t.stand = math.max(t.ziel, t.stand - 0.13);
    notifyListeners();
    return true;
  }

  /// Ein Bild weiter. [unter] ist die Tasse unter dem Strahl.
  List<Einschenkereignis> schritt(double dt, {int? unter}) {
    final was = <Einschenkereignis>[];
    final soll = neigung <= schwelle ? 0.0 : (neigung - schwelle) / (1 - schwelle);
    strom += (soll - strom) * math.min(1, dt * 10);
    if (strom < 0.015 && soll == 0) strom = 0;
    final menge = strom * tempo * dt;
    if (menge > 0) {
      geflossen += menge;
      var ueber = menge;
      if (unter != null) {
        final t = tassen[unter], warZuVoll = t.zuVoll;
        ueber = math.max(0, t.stand + menge - 1);
        t
          ..stand = math.min(1, t.stand + menge)
          ..gut = false;
        if (t.zuVoll && !warZuVoll) was.add(Einschenkereignis.zuVoll);
      }
      daneben += ueber;
      if (daneben > _gemeldet + 0.08) {
        _gemeldet = daneben + 0.2;
        was.add(Einschenkereignis.verschuettet);
      }
    }
    // Erst wenn es nicht mehr läuft, zählt es.
    _still = strom == 0 ? _still + dt : 0;
    if (_still > 0.25) {
      for (final t in tassen) {
        if (!t.gut && t.passt) {
          t
            ..gut = true
            ..seit = 0;
          was.add(Einschenkereignis.gut);
          if (geschafft) was.add(Einschenkereignis.geschafft);
        }
      }
    }
    for (final t in tassen) {
      t.seit += dt;
    }
    if (geschafft) vorbei += dt;
    notifyListeners();
    return was;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && daneben < 0.1
        ? 3
        : tipps < 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
