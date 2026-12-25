import 'dart:math' as math;

import 'vorrat.dart';

/// Ein Gespräch am Pult: was gefragt wurde, was im Gästebuch steht und wie viele Sterne es noch gibt.
class Gespraech {
  Gespraech(this.zimmer, [Map<String, Object?>? stand]) {
    if (stand == null) return;
    List<int> zahlen(String k) => [if (stand[k] case final List l) ...l.whereType<int>()];
    for (final i in zahlen('gefragt')) {
      if (i < zimmer.fragen.length && sichtbar(i)) stelle(i);
    }
    winke = ((stand['winke'] as int?) ?? 0).clamp(0, zimmer.winke.length);
    verworfen.addAll(zahlen('verworfen').where((i) => i > 0 && i <= zimmer.falsch.length));
  }

  final Zimmer zimmer;

  /// Nummern der gestellten Fragen, in der Reihenfolge.
  final List<int> gefragt = [];
  final Set<int> funde = {};
  int winke = 0;

  /// Falsche Erklärungen, die man schon hatte (ab eins, null ist die richtige).
  final Set<int> verworfen = {};
  bool geloest = false;

  Map<String, Object?> get stand => {'nr': zimmer.nummer, 'gefragt': gefragt, 'winke': winke, 'verworfen': [...verworfen]};

  bool sichtbar(int frage) => funde.containsAll(zimmer.fragen[frage].nach);

  /// Stellt eine Frage. Sagt, ob dabei etwas Neues ins Gästebuch kam.
  bool stelle(int nr) {
    if (gefragt.contains(nr)) return false;
    gefragt.add(nr);
    return switch (zimmer.fragen[nr].fund) { final f? => funde.add(f), null => false };
  }

  /// So viele Fragen kosten nichts.
  int get frei => zimmer.funde.length + 5;
  int get nochFrei => math.max(0, frei - gefragt.length);

  int get sterne => math.max(1, 3 - verworfen.length - winke - (gefragt.length > frei ? 1 : 0));

  String? wink() => winke >= zimmer.winke.length ? null : zimmer.winke[winke++];

  /// Die vier Erklärungen, für jedes Zimmer anders gemischt. Null ist die richtige.
  late final List<int> erklaerungen = [for (var i = 0; i <= zimmer.falsch.length; i++) i]..shuffle(math.Random(zimmer.nummer * 7 + 1));
  String erklaerung(int i) => i == 0 ? zimmer.richtig : zimmer.falsch[i - 1].text;

  /// Sagt, ob es stimmt. Was falsch war, ist danach vom Tisch.
  bool rate(int i) {
    if (i == 0) return geloest = true;
    verworfen.add(i);
    return false;
  }
}
