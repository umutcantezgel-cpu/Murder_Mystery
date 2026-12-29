import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was gerade geschehen ist, damit man es hört und liest.
enum Krapfending { vor, zurueck, gebissen, gegessen, senf, neu, uebrig, fertig }

/// Einer in der Reihe. [id] nennt auch das Bild: `zucker`, `glasur`, `streusel`, `ohne`, `kirsche`, `schoko`, `kokos`.
class Krapfen {
  Krapfen(Map<String, Object?> d) : id = d.text('id'), text = d.text('text');

  final String id;

  /// Was man denkt, wenn er aufgegessen ist.
  final String text;
}

/// Eine Reihe Krapfen, und in einem ist Senf. Jemand weiß, in welchem, und gibt Hinweise. Man isst die harmlosen auf, einen nach dem
/// anderen, bis nur noch der eine daliegt. Wer in den falschen beißt, fängt vor einem neuen Blech von vorn an.
class KrapfenSpiel extends ChangeNotifier {
  KrapfenSpiel(this.szene) {
    reihe = [for (final d in szene.liste('krapfen')) Krapfen(d)];
    senf = reihe.indexWhere((k) => k.id == szene.text('senf'));
    bisse = List.filled(reihe.length, 0);
  }

  final Map<String, Object?> szene;
  late final List<Krapfen> reihe;
  late final int senf;

  /// Wie oft jeder schon angebissen ist. Nach dreimal ist er weg.
  late final List<int> bisse;
  static const ganz = 3;

  /// Wer gerade vor einem auf der Serviette liegt.
  int? vorn;
  int fehler = 0, tipps = 0;

  /// Auf wen der Tipp zeigt.
  int? glimmt;

  /// Wer gerade in der Hand ist. Dann sieht man es jemandem im Gesicht an.
  int? hand;

  /// Seit wann es brennt.
  double? scharf;
  bool geschafft = false;
  double seit = 0;

  bool weg(int i) => bisse[i] >= ganz;
  bool inDerReihe(int i) => !weg(i) && vorn != i;
  int get gegessen => bisse.where((b) => b >= ganz).length;

  /// Ob jemand gerade die Luft anhält, weil man dem Falschen zu nahe kommt.
  bool get heikel => scharf == null && !geschafft && (hand ?? vorn) == senf;

  /// Legt [i] vor sich hin. Ein angebissener wird aufgegessen, vorher kommt kein anderer dran.
  Krapfending? nimm(int i) {
    if (scharf != null || geschafft || !inDerReihe(i) || (vorn != null && bisse[vorn!] > 0)) return null;
    vorn = i;
    if (glimmt == i) glimmt = null;
    notifyListeners();
    return Krapfending.vor;
  }

  /// Doch lieber nicht: Was noch heil ist, darf zurück.
  Krapfending? leg() {
    final v = vorn;
    if (v == null || bisse[v] > 0 || scharf != null) return null;
    vorn = null;
    notifyListeners();
    return Krapfending.zurueck;
  }

  Krapfending? beiss() {
    final v = vorn;
    if (v == null || scharf != null || geschafft) return null;
    bisse[v]++;
    notifyListeners();
    if (v == senf) {
      scharf = 0;
      fehler++;
      glimmt = null;
      return Krapfending.senf;
    }
    if (bisse[v] < ganz) return Krapfending.gebissen;
    vorn = null;
    if (gegessen < reihe.length - 1) return Krapfending.gegessen;
    geschafft = true;
    glimmt = null;
    return Krapfending.uebrig;
  }

  static const brennt = 3.6, stille = 2.6;
  bool get fertig => geschafft && seit > stille;

  Krapfending? schritt(double dt) {
    notifyListeners();
    if (geschafft) {
      final war = fertig;
      seit += dt;
      return fertig && !war ? Krapfending.fertig : null;
    }
    if (scharf == null) return null;
    scharf = scharf! + dt;
    if (scharf! < brennt) return null;
    scharf = null;
    vorn = null;
    bisse.fillRange(0, bisse.length, 0);
    return Krapfending.neu;
  }

  /// Erst leuchtet einer, den man essen kann, dann liegt er vor einem.
  Krapfending? tipp() {
    if (geschafft || scharf != null) return null;
    tipps++;
    if (vorn == senf) return leg();
    if (vorn != null) return beiss();
    if (glimmt case final i?) return nimm(i);
    glimmt = [for (var i = 0; i < reihe.length; i++) i].firstWhere((i) => i != senf && inDerReihe(i));
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: geschafft, guete: math.max(1, 3 - fehler - (tipps > 2 ? 1 : 0)));
}
