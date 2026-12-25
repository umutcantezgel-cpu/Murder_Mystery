import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Ein Labyrinth mit 6 mal 6 Feldern. Am Schrank sieht man nur die Maus, den Käse und zwei Reißnägel, im Handbuch die Wände.
class Labyrinth {
  Labyrinth(Rng r, this.naegel) {
    final offen = <int>{};
    void grabe(int feld) {
      offen.add(feld);
      final wege = [0, 1, 2, 3];
      r.shuffle(wege);
      for (final w in wege) {
        final n = nachbar(feld, w);
        if (n == null || offen.contains(n)) continue;
        _reisse(feld, w);
        grabe(n);
      }
    }

    grabe(r.nextInt(groesse * groesse));
    // Ein paar Durchgänge mehr, damit es nicht nur einen Weg gibt.
    for (var i = 0; i < 4; i++) {
      final feld = r.nextInt(groesse * groesse), w = r.nextInt(4);
      if (nachbar(feld, w) != null) _reisse(feld, w);
    }
  }

  static const groesse = 6;

  /// Zwei Felder, an denen man dieses Labyrinth erkennt.
  final List<int> naegel;

  /// Je Feld vier Bits: oben, rechts, unten, links ist offen.
  final List<int> _offen = List.filled(groesse * groesse, 0);

  void _reisse(int feld, int w) {
    _offen[feld] |= 1 << w;
    _offen[nachbar(feld, w)!] |= 1 << ((w + 2) % 4);
  }

  bool frei(int feld, int richtung) => _offen[feld] & (1 << richtung) != 0;

  /// 0 oben, 1 rechts, 2 unten, 3 links.
  static int? nachbar(int feld, int richtung) {
    final x = feld % groesse + const [0, 1, 0, -1][richtung], y = feld ~/ groesse + const [-1, 0, 1, 0][richtung];
    return x < 0 || y < 0 || x >= groesse || y >= groesse ? null : y * groesse + x;
  }

  /// Der kürzeste Weg als Liste von Richtungen.
  List<int> weg(int von, int nach) {
    final her = <int, (int, int)>{von: (von, -1)}, schlange = [von];
    for (var i = 0; i < schlange.length && !her.containsKey(nach); i++) {
      for (var w = 0; w < 4; w++) {
        if (!frei(schlange[i], w)) continue;
        final n = nachbar(schlange[i], w)!;
        if (her.containsKey(n)) continue;
        her[n] = (schlange[i], w);
        schlange.add(n);
      }
    }
    final aus = <int>[];
    for (var f = nach; f != von; f = her[f]!.$1) {
      aus.add(her[f]!.$2);
    }
    return aus.reversed.toList();
  }
}

class Mausebuch {
  Mausebuch(Rng r) {
    final felder = [for (var i = 0; i < Labyrinth.groesse * Labyrinth.groesse; i++) i];
    r.shuffle(felder);
    gaenge = [for (var i = 0; i < anzahl; i++) Labyrinth(r, [felder[i * 2], felder[i * 2 + 1]])];
  }

  static const anzahl = 6;
  late final List<Labyrinth> gaenge;
}

class Mausefach extends Fach {
  Mausefach(Mausebuch buch, Rng r, int stufe) : super(Werk.maus) {
    gang = r.pick(buch.gaenge);
    final (von, bis) = switch (stufe) { 1 => (4, 7), 2 => (5, 9), 3 => (7, 12), _ => (9, 40) };
    const alle = Labyrinth.groesse * Labyrinth.groesse;
    for (var i = 0; i < 400; i++) {
      maus = r.nextInt(alle);
      kaese = r.nextInt(alle);
      final n = maus == kaese ? 0 : gang.weg(maus, kaese).length;
      if (n >= von && n <= bis) break;
    }
  }

  late final Labyrinth gang;
  late int maus, kaese;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < 4 && Labyrinth.nachbar(maus, was.first) != null;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (!gang.frei(maus, was.first)) return Antwort.falsch;
    maus = Labyrinth.nachbar(maus, was.first)!;
    return maus == kaese ? offen() : Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [gang.weg(maus, kaese).first]);
}
