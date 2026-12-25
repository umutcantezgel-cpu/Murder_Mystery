import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Der Papagei sagt ein Wort. Das Handbuch weiß, welches Schildchen dann zählt, und zu jedem Schildchen eine Reihe von
/// Wörtern: Das erste davon, das im Käfig hängt, wird gedrückt. Alle Wörter klingen fast gleich.
class Papageienbuch {
  Papageienbuch(Rng r) {
    platz = [for (var i = 0; i < woerter; i++) r.nextInt(schilder)];
    reihen = [
      for (var i = 0; i < woerter; i++)
        () {
          final rest = [for (var k = 0; k < woerter; k++) if (k != i) k];
          r.shuffle(rest);
          return [...rest.take(laenge - 1)]..insert(3 + r.nextInt(laenge - 3), i);
        }(),
    ];
  }

  static const woerter = 28, schilder = 6, laenge = 10;

  /// Zu jedem Wort des Papageis die Stelle des Schildchens, das man vorliest.
  late final List<int> platz;
  late final List<List<int>> reihen;
}

class Papageienfach extends Fach {
  Papageienfach(this._buch, Rng r, this.schritte) : super(Werk.papagei) {
    final gesagt = <int>{};
    for (var i = 0; i < schritte; i++) {
      late int wort;
      do {
        wort = r.nextInt(Papageienbuch.woerter);
      } while (!gesagt.add(wort));
      final alle = [for (var k = 0; k < Papageienbuch.woerter; k++) k];
      r.shuffle(alle);
      final schilder = alle.take(Papageienbuch.schilder).toList(), reihe = _buch.reihen[schilder[_buch.platz[wort]]];
      // Mindestens ein Wort vor dem vorgelesenen soll auch da hängen, sonst drückt man einfach das.
      if (!reihe.takeWhile((w) => w != schilder[_buch.platz[wort]]).any(schilder.contains)) {
        final wohin = (_buch.platz[wort] + 1 + r.nextInt(Papageienbuch.schilder - 1)) % Papageienbuch.schilder;
        schilder[wohin] = reihe[r.nextInt(2)];
      }
      runden.add((wort: wort, schilder: schilder));
    }
  }

  final Papageienbuch _buch;
  final List<({int wort, List<int> schilder})> runden = [];
  int runde = 0;

  /// Was gerade zu sehen ist, auch wenn das Fach schon offen ist.
  ({int wort, List<int> schilder}) get jetzt => runden[runde.clamp(0, schritte - 1)];

  int get richtige {
    final (:wort, :schilder) = jetzt;
    final reihe = _buch.reihen[schilder[_buch.platz[wort]]];
    return schilder.indexOf(reihe.firstWhere(schilder.contains));
  }

  @override
  final int schritte;
  @override
  int get stand => runde;
  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < Papageienbuch.schilder;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (was.first != richtige) return Antwort.falsch;
    return ++runde == schritte ? offen() : Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [richtige]);
}
