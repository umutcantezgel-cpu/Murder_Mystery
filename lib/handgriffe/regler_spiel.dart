import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

enum Reglerereignis { hoert, pfeift, tick, nochmal, geschafft }

/// Einen schweren Regler hochschieben, bis die Nadel im Grünen steht, und sie dort halten, bis der Sekundenzeiger oben ist.
/// Am anderen Ende atmet jemand, mal lauter, mal leiser, und die Nadel atmet mit.
class ReglerSpiel extends ChangeNotifier {
  ReglerSpiel(this.szene);

  final Map<String, Object?> szene;

  /// Der Sekundenzeiger beginnt hier, und so lange muss die Nadel vorher im Grünen gestanden haben.
  static const start = 44.0, ruhe = 2.4;

  /// Das Grüne auf der Skala und die Stelle, ab der es pfeift. Die Mitte des Grünen ist auch die richtige Höhe für den Regler.
  static const gruenAb = 0.45, gruenBis = 0.71, pfeifAb = 0.9;

  /// So schnell gibt der Regler höchstens nach, hinauf und hinunter, in Weglängen je Sekunde.
  static const hinauf = 0.24, hinunter = 0.7;

  double sekunde = start, stand = 0, nadel = 0, gehalten = 0;

  /// Wohin die Hand ihn schieben will.
  double ziel = 0;
  bool laeuft = false, inHand = false, geschafft = false;
  int tipps = 0, runden = 0;
  double _t = 0, _unruhe = 1, _seitPfiff = 9, _seitGruen = 9, vorbei = 0;
  bool _gehoert = false, _hilft = false;

  bool get fertig => geschafft && vorbei >= 1;
  bool get imGruenen => nadel >= gruenAb && nadel <= gruenBis;

  /// Wie schwer er gerade geht, 0 bis 1. Dann zittert er unter dem Finger.
  double get last => inHand ? ((ziel - stand) / 0.2).clamp(0, 1) : 0;

  /// Wie laut es gerade atmet; eins ist normal.
  double get atem => 1 + _unruhe * (0.23 * math.sin(_t * 0.95) + 0.07 * math.sin(_t * 2.6 + 1));

  void fass() {
    inHand = laeuft = true;
    ziel = stand;
    _hilft = false;
    notifyListeners();
  }

  /// Schiebt um [um] Weglängen, nach oben positiv. Weiter als eine Handbreit voraus geht es nicht.
  void schiebe(double um) {
    if (geschafft) return;
    if (!inHand) fass();
    ziel = (ziel + um).clamp(math.max(0, stand - 0.3), math.min(1, stand + 0.22));
    notifyListeners();
  }

  void lasse() {
    inHand = false;
    if (!_hilft) ziel = stand;
  }

  /// Ein Tipp: Die Hand findet die richtige Höhe, und am anderen Ende wird es ruhiger.
  void tipp() {
    tipps++;
    laeuft = _hilft = true;
    inHand = false;
    _unruhe *= 0.45;
    ziel = (gruenAb + gruenBis) / 2;
    notifyListeners();
  }

  List<Reglerereignis> schritt(double dt) {
    final was = <Reglerereignis>[];
    _t += dt;
    _seitPfiff += dt;
    if (geschafft) {
      vorbei += dt;
    } else {
      final d = ziel - stand;
      stand += d.clamp(-hinunter * dt, hinauf * dt);
      if (!_gehoert && stand > 0.2) {
        _gehoert = true;
        was.add(Reglerereignis.hoert);
      }
    }
    // Die Nadel ist träge, wie echte Nadeln es sind.
    nadel += ((stand * atem).clamp(0, 1.1) - nadel) * math.min(1, dt * 7);
    if (!geschafft) {
      if (imGruenen) {
        gehalten = math.min(ruhe, gehalten + dt);
        _seitGruen = 0;
      } else {
        gehalten = math.max(0, gehalten - dt * 0.8);
        _seitGruen += dt;
      }
      if (nadel > pfeifAb) {
        // Es pfeift, und jeder zieht dann von allein zurück.
        ziel = math.min(ziel, 0.78);
        if (_seitPfiff > 3.5) {
          _seitPfiff = 0;
          was.add(Reglerereignis.pfeift);
        }
      }
      if (laeuft) {
        final war = sekunde.floor();
        sekunde += dt;
        if (sekunde.floor() > war) was.add(Reglerereignis.tick);
        if (sekunde >= 60) {
          if (gehalten >= ruhe - 0.05 && _seitGruen < 0.5) {
            sekunde = 60;
            geschafft = true;
            was.add(Reglerereignis.geschafft);
          } else {
            sekunde = start;
            runden++;
            was.add(Reglerereignis.nochmal);
          }
        }
      }
    }
    notifyListeners();
    return was;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : tipps == 0 && runden == 0
        ? 3
        : tipps < 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
