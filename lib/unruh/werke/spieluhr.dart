import 'package:mordakte_core/mordakte_core.dart' show Rng;

import '../werk.dart';

/// Eine Spieluhr mit fünf Tönen. Im Handbuch stehen acht Lieder als Punkte auf vier Linien und zu jedem ein Tier.
class Liederbuch {
  Liederbuch(Rng r) {
    final lieder = <List<int>>[];
    while (lieder.length < anzahl) {
      // Zu jedem zweiten Lied gibt es ein Geschwister, das nur in einem Ton anders ist.
      final neu = lieder.length.isOdd ? [...lieder.last] : [for (var i = 0; i < toene; i++) r.nextInt(hoehen)];
      if (lieder.length.isOdd) {
        final i = r.nextInt(toene);
        neu[i] = (neu[i] + 1 + r.nextInt(hoehen - 1)) % hoehen;
      }
      if (neu.toSet().length > 1 && !lieder.any((l) => l.join() == neu.join())) lieder.add(neu);
    }
    final t = [for (var i = 0; i < anzahl; i++) i];
    r.shuffle(t);
    final reihe = [for (var i = 0; i < anzahl; i++) i];
    r.shuffle(reihe);
    this.lieder = [for (final i in reihe) lieder[i]];
    tiere = t;
  }

  static const anzahl = 8, toene = 5, hoehen = 4;
  late final List<List<int>> lieder;

  /// Zu jedem Lied die Nummer des Tiers im Vorrat.
  late final List<int> tiere;
}

class Spieluhrfach extends Fach {
  Spieluhrfach(Liederbuch buch, Rng r) : super(Werk.spieluhr) {
    final i = r.nextInt(Liederbuch.anzahl);
    lied = buch.lieder[i];
    tier = buch.tiere[i];
  }

  late final List<int> lied;
  late final int tier;

  @override
  bool darf(Seite seite, List<int> was) => seite == Seite.schrank && was.length == 1 && was.first >= 0 && was.first < Liederbuch.anzahl;
  @override
  Antwort tu(Seite seite, List<int> was, int rest) => was.first == tier ? offen() : Antwort.falsch;
  @override
  (Seite, List<int>) loesung(int rest) => (Seite.schrank, [tier]);
}
