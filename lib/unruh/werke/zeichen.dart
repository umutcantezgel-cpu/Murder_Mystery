import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Tasten mit rätselhaften Bildern. Im Handbuch steht nur eine Reihe, in der alle vier vorkommen, und so herum drückt man.
class Zeichenbuch {
  Zeichenbuch(Rng r) {
    final alle = [for (var i = 0; i < zeichen; i++) i];
    // Jedes Zeichen kommt vor, und ähnliche Paare stehen möglichst in verschiedenen Reihen.
    r.shuffle(alle);
    reihen = [for (var i = 0; i < spalten; i++) <int>[]];
    for (final (i, z) in alle.indexed) {
      reihen[i % spalten].add(z);
    }
    for (final reihe in reihen) {
      while (reihe.length < laenge) {
        final z = r.nextInt(zeichen);
        if (!reihe.contains(z)) reihe.add(z);
      }
      r.shuffle(reihe);
    }
  }

  static const zeichen = 24, spalten = 5, laenge = 7;
  late final List<List<int>> reihen;

  Iterable<List<int>> mit(Iterable<int> was) => reihen.where((r) => was.every(r.contains));
}

class Zeichenfach extends Fach {
  Zeichenfach(Zeichenbuch buch, Rng r) : super(Werk.zeichen) {
    late List<int> reihe;
    do {
      reihe = r.pick(buch.reihen);
      final gemischt = [...reihe];
      r.shuffle(gemischt);
      tasten = gemischt.take(4).toList();
    } while (buch.mit(tasten).length != 1);
    folge = [for (final z in reihe) if (tasten.contains(z)) tasten.indexOf(z)];
  }

  late List<int> tasten;

  /// Die Stellen der Tasten in der richtigen Reihenfolge.
  late final List<int> folge;
  int gedrueckt = 0;

  bool sitzt(int taste) => folge.indexOf(taste) < gedrueckt;

  @override
  int get stand => gedrueckt;
  @override
  int get schritte => 4;
  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < 4 && !sitzt(was.first);
  @override
  Antwort tu(Seite seite, List<int> was, int rest) {
    if (was.first != folge[gedrueckt]) return Antwort.falsch;
    return ++gedrueckt == 4 ? offen() : Antwort.weiter;
  }

  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [folge[gedrueckt]]);
}
