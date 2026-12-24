import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'handgriff.dart';

/// Etwas, das Strom will.
class Verbraucher {
  Verbraucher(Map<String, Object?> j) : id = j.text('id'), name = j.text('name'), braucht = ((j['braucht'] as num?) ?? 1).toDouble(), text = j.text('text');

  /// Der Name sagt auch, was auf dem Schild leuchtet: `kette`, `kessel`, `kuehlschrank`, `treppe`, `strahler`, `verstaerker`.
  final String id, name, text;
  final double braucht;
}

enum Stromereignis { nichts, knall, geschafft }

/// Ein alter Sicherungskasten. Kein Schild sagt, wer wie viel braucht: Das sieht man erst an der Nadel.
/// Ist es zu viel, knallt es, und man dreht eine neue Sicherung hinein.
class SicherungenSpiel extends ChangeNotifier {
  SicherungenSpiel(this.szene);

  final Map<String, Object?> szene;
  late final verbraucher = [for (final v in szene.liste('verbraucher')) Verbraucher(v)];
  late final double grenze = ((szene['grenze'] as num?) ?? 10).toDouble();

  /// So viele Dinge sollen am Ende laufen.
  late final int anzahl = ((szene['anzahl'] as num?) ?? 4).toInt();
  late final an = List.filled(verbraucher.length, false);
  late final _gesehen = List.filled(verbraucher.length, false);

  /// Die Anzeige läuft dem Strom hinterher und pendelt nach.
  double nadel = 0, _nadelTempo = 0;

  /// Wie heiß die Sicherung ist. Bei eins knallt es.
  double hitze = 0;

  /// Wie weit die neue Sicherung schon hineingedreht ist, null bis eins. Nur gefragt, wenn sie durchgebrannt ist.
  double gedreht = 1;
  double seitKnall = 99, ruhe = 0, vorbei = 0;
  int geknallt = 0, tipps = 0;
  bool geschafft = false;
  int? gezeigt;

  bool get heil => gedreht >= 1;
  bool get fertig => geschafft && vorbei > 1;
  int get laufen => an.where((a) => a).length;

  /// Was gerade fließen würde.
  double get last => [for (final (i, v) in verbraucher.indexed) if (an[i]) v.braucht].fold(0, (a, b) => a + b);
  double get strom => heil ? last : 0;
  bool leuchtet(int i) => heil && an[i];

  /// Legt den Schalter um. Liefert den Text, wenn das Ding zum ersten Mal läuft.
  String? schalte(int i) {
    if (geschafft) return null;
    an[i] = !an[i];
    if (gezeigt == i) gezeigt = null;
    ruhe = 0;
    notifyListeners();
    if (!an[i] || !heil || _gesehen[i]) return null;
    _gesehen[i] = true;
    return verbraucher[i].text;
  }

  /// Dreht an der Sicherung, [winkel] im Bogenmaß. Anderthalb Umdrehungen, die Hälfte davon hinaus.
  void drehe(double winkel) {
    if (heil) return;
    gedreht = math.min(1, gedreht + winkel.abs() / (3 * math.pi));
    if (heil) hitze = 0;
    notifyListeners();
  }

  /// Was am Ende laufen darf. Es gibt genau eine Antwort, sonst ist die Aufgabe falsch gestellt.
  late final Set<int> loesung = () {
    final n = verbraucher.length;
    for (var m = 0; m < 1 << n; m++) {
      final wahl = {for (var i = 0; i < n; i++) if (m >> i & 1 == 1) i};
      if (wahl.length == anzahl && wahl.fold(0.0, (a, i) => a + verbraucher[i].braucht) <= grenze) return wahl;
    }
    return const <int>{};
  }();

  /// Zeigt auf einen Schalter, der falsch steht: erst die Vielfraße.
  void tipp() {
    if (geschafft) return;
    tipps++;
    int? wer;
    for (var i = 0; i < an.length; i++) {
      if (an[i] && !loesung.contains(i)) wer ??= i;
    }
    for (var i = 0; i < an.length; i++) {
      if (!an[i] && loesung.contains(i)) wer ??= i;
    }
    gezeigt = wer;
    notifyListeners();
  }

  Stromereignis schritt(double dt) {
    seitKnall += dt;
    _nadelTempo += ((strom - nadel) * 90 - _nadelTempo * 9) * dt;
    nadel = (nadel + _nadelTempo * dt).clamp(0.0, 40.0);
    if (geschafft) {
      vorbei += dt;
      notifyListeners();
      return Stromereignis.nichts;
    }
    final zuViel = strom - grenze;
    hitze = zuViel > 0 ? hitze + dt * (0.55 + 0.3 * zuViel) : math.max(0, hitze - dt * 0.8);
    if (hitze >= 1) {
      hitze = 0;
      gedreht = 0;
      geknallt++;
      seitKnall = 0;
      notifyListeners();
      return Stromereignis.knall;
    }
    if (heil && zuViel <= 0 && laufen == anzahl) {
      ruhe += dt;
      if (ruhe > 1.1) {
        geschafft = true;
        gezeigt = null;
        notifyListeners();
        return Stromereignis.geschafft;
      }
    } else {
      ruhe = 0;
    }
    notifyListeners();
    return Stromereignis.nichts;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : geknallt <= 1 && tipps == 0
        ? 3
        : geknallt <= 4 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
