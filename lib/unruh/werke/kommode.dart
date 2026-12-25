import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Welche Schublade: an welcher Stelle, mit welcher Nummer, oder wie bei einem früheren Zug.
enum Wahl { stelle, nummer, stelleWie, nummerWie }

typedef Ladenregel = ({Wahl wahl, int wert});

/// Eine Kommode mit vier Schubladen, deren Nummern bei jedem Zug anders hängen. Was sie anzeigt, entscheidet, welche
/// aufgeht, und das Handbuch fragt gern nach dem, was vorhin war.
class Kommodenbuch {
  Kommodenbuch(Rng r) {
    regeln = [
      for (var zug = 0; zug < zuege; zug++)
        [
          for (var i = 0; i < laden; i++)
            switch (r.nextInt(zug == 0 ? 2 : 5)) {
              0 => (wahl: Wahl.stelle, wert: r.nextInt(laden)),
              1 => (wahl: Wahl.nummer, wert: r.nextInt(laden)),
              2 || 3 => (wahl: Wahl.stelleWie, wert: r.nextInt(zug)),
              _ => (wahl: Wahl.nummerWie, wert: r.nextInt(zug)),
            },
        ],
    ];
  }

  static const laden = 4, zuege = 4;

  /// Je Zug und Anzeige eine Regel.
  late final List<List<Ladenregel>> regeln;
}

class Kommodenfach extends Fach {
  Kommodenfach(this._buch, Rng r, this.schritte) : super(Werk.kommode) {
    for (var i = 0; i < schritte; i++) {
      final n = [for (var k = 0; k < Kommodenbuch.laden; k++) k];
      r.shuffle(n);
      runden.add((anzeige: r.nextInt(Kommodenbuch.laden), nummern: n));
    }
  }

  final Kommodenbuch _buch;

  /// Je Zug, was angezeigt wird und welche Nummer an welcher Stelle hängt, alles von null an gezählt.
  final List<({int anzeige, List<int> nummern})> runden = [];
  int zug = 0;

  ({int anzeige, List<int> nummern}) get jetzt => runden[zug.clamp(0, schritte - 1)];

  /// Die Stelle, die im Zug [n] stimmt.
  int stelleIn(int n) {
    final (:anzeige, :nummern) = runden[n];
    final (:wahl, :wert) = _buch.regeln[n][anzeige];
    return switch (wahl) {
      Wahl.stelle => wert,
      Wahl.nummer => nummern.indexOf(wert),
      Wahl.stelleWie => stelleIn(wert),
      Wahl.nummerWie => nummern.indexOf(runden[wert].nummern[stelleIn(wert)]),
    };
  }

  @override
  final int schritte;
  @override
  int get stand => zug;
  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < Kommodenbuch.laden;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (was.first != stelleIn(zug)) return Antwort.falsch;
    return ++zug == schritte ? offen() : Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [stelleIn(zug)]);
}
