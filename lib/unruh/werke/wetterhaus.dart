import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Ein Wetterhäuschen mit Mond und Kalenderblatt. Das Handbuch hat eine Tafel mit Stunden und eine Liste, an welchen
/// Tagen die Uhr vor- oder nachgeht.
class Wetterbuch {
  Wetterbuch(Rng r) {
    final alle = [for (var i = 1; i <= 12; i++) i];
    r.shuffle(alle);
    tafel = [for (var m = 0; m < monde; m++) alle.sublist(m * figuren, (m + 1) * figuren)];
    final tage = [for (var i = 0; i < 7; i++) i];
    r.shuffle(tage);
    // Drei Tage gehen richtig, zwei vor, zwei nach.
    versatz = List.filled(7, 0);
    for (final (i, t) in tage.take(4).indexed) {
      versatz[t] = (i.isEven ? 1 : -1) * (1 + r.nextInt(3));
    }
  }

  /// Vier Monde. Die Frau mit dem Sonnenhut, der Mann mit dem Schirm, oder beide sind drinnen.
  static const monde = 4, figuren = 3;
  late final List<List<int>> tafel;

  /// Je Wochentag, von Montag an, wie viele Stunden dazukommen.
  late final List<int> versatz;

  int stunde(int mond, int figur, int tag) => (tafel[mond][figur] + versatz[tag] - 1) % 12 + 1;
}

class Wetterfach extends Fach {
  Wetterfach(Wetterbuch buch, Rng r) : super(Werk.wetterhaus) {
    mond = r.nextInt(Wetterbuch.monde);
    figur = r.nextInt(Wetterbuch.figuren);
    tag = r.nextInt(7);
    stunde = buch.stunde(mond, figur, tag);
  }

  late final int mond, figur, tag, stunde;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 1 && was.first <= 12;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) => was.first == stunde ? offen() : Antwort.falsch;
  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [stunde]);
}
