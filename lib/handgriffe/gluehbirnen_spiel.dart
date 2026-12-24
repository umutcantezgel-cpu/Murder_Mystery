import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Die vier Seiten eines Schminkspiegels, an jeder sitzen sechs Glühbirnen.
enum Spiegelseite {
  oben,
  links,
  rechts,
  unten;

  static Spiegelseite von(Object? wort) => values.firstWhere((s) => s.name == wort, orElse: () => oben);
}

/// Eine Birne in ihrer Fassung.
class Birne {
  /// Wie weit sie schon herausgedreht ist, im Bogenmaß.
  double gedreht = 0;

  /// Was ein Antippen noch nachdreht.
  double schwung = 0;

  /// Sekunden, seit sie draußen ist.
  double weg = 0;

  bool get draussen => gedreht >= GluehbirnenSpiel.gewinde;
  bool get wackelt => !draussen && gedreht > GluehbirnenSpiel.gewinde * 0.72;
}

/// Die Birnen einer Seite links herum herausdrehen, eine nach der anderen, bis es dort dunkel ist.
class GluehbirnenSpiel extends ChangeNotifier {
  GluehbirnenSpiel(this.szene)
    : seite = Spiegelseite.von(szene['seite']),
      dunkel = {for (final s in (szene['dunkel'] as List?) ?? const []) Spiegelseite.von(s)};

  final Map<String, Object?> szene;
  final Spiegelseite seite;

  /// Seiten, an denen schon keine Birne mehr sitzt.
  final Set<Spiegelseite> dunkel;

  final birnen = List.generate(jeSeite, (_) => Birne());

  static const jeSeite = 6;

  /// Eine gute Umdrehung, dann ist sie draußen.
  static const gewinde = math.pi * 2.3;

  int tipps = 0, fehler = 0;

  /// Wie lange es nach der letzten Birne schon still ist.
  double ruhe = 0;
  double _verkehrt = 0;

  int get draussen => birnen.where((b) => b.draussen).length;
  bool get alle => draussen == jeSeite;
  bool get fertig => alle && ruhe >= 1.4;

  /// Dreht Birne [i] um [winkel]; links herum ist er kleiner als null. Meldet, ob sie dabei herausgeht, und `false`, wenn man sie nur fester schraubt.
  bool? drehe(int i, double winkel) {
    final b = birnen[i];
    if (b.draussen) return null;
    if (winkel > 0 && b.gedreht <= 0) {
      if ((_verkehrt += winkel) < 1.6) return null;
      _verkehrt = 0;
      fehler++;
      return false;
    }
    b.gedreht = (b.gedreht - winkel).clamp(0, gewinde);
    if (winkel < 0) _verkehrt = 0;
    notifyListeners();
    return b.draussen ? true : null;
  }

  /// Ein kurzer Griff dreht sie ein Stück weiter.
  void stosse(int i, [double weit = math.pi * 0.6]) {
    if (birnen[i].draussen) return;
    birnen[i].schwung += weit;
    notifyListeners();
  }

  /// Dreht die nächste Birne ganz heraus. Welche, steht in der Antwort.
  int? tipp() {
    // Die am weitesten gelockerte zuerst.
    int? wahl;
    for (var i = 0; i < jeSeite; i++) {
      final b = birnen[i];
      if (b.draussen || b.gedreht + b.schwung >= gewinde) continue;
      if (wahl == null || b.gedreht > birnen[wahl].gedreht) wahl = i;
    }
    if (wahl == null) return null;
    tipps++;
    stosse(wahl, gewinde);
    return wahl;
  }

  /// Ein Bild weiter. In [heraus] landet, welche Birnen dabei ausgehen.
  bool schritt(double dt, [List<int>? heraus]) {
    var lebt = false;
    for (final (i, b) in birnen.indexed) {
      if (b.draussen) {
        if (b.weg < 1) {
          b.weg = math.min(1, b.weg + dt * 1.8);
          lebt = true;
        }
      } else if (b.schwung > 0) {
        final w = math.min(b.schwung, dt * 8);
        b.schwung -= w;
        if (drehe(i, -w) == true) heraus?.add(i);
        lebt = true;
      } else if (b.wackelt) {
        lebt = true;
      }
    }
    if (alle && ruhe < 1.4) {
      ruhe += dt;
      lebt = true;
    }
    if (lebt) notifyListeners();
    return lebt;
  }

  /// Die Hand bewegt sich, ohne zu drehen.
  void beruehre() => notifyListeners();

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: alle,
    guete: !alle
        ? 0
        : tipps == 0
        ? 3
        : tipps < 4
        ? 2
        : 1,
    gefunden: {if (alle && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
