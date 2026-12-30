import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'band.dart';

/// Was auf dem Zettel eines Bandes steht: wem jede Spur gehört und die Antworten auf Poldis Fragen.
class Zettel extends ChangeNotifier {
  Zettel(this.band, this.ton) : spuren = band.spuren ? ton.spuren.length : 0;
  final Band band;
  final Tonband ton;

  /// So viele Spuren wollen Schuhe.
  final int spuren;

  /// Wer auf welcher Spur geht; Antwort, Zahl oder Millisekunde je Frage; Reihenfolge je Frage.
  Map<int, String> wer = const {};
  final Map<int, int> antwort = {};
  final Map<int, List<int>> folge = {};

  /// Die gewählte Stelle im Raum und das geschriebene Wort je Frage.
  final Map<int, (double x, double y)> ort = {};
  final Map<int, String> wort = {};

  /// Wessen Schuhe man in der Hand hat.
  String? hand;

  /// Wie oft der Zettel falsch war, und was beim letzten Mal nicht stimmte.
  int fehler = 0;
  Set<int> falscheSpuren = const {}, falscheFragen = const {};
  bool gezeigt = false, geloest = false;

  void nimm(String? person) {
    hand = person;
    notifyListeners();
  }

  void setze(int spur, String? person) {
    wer = {...wer}..remove(spur);
    if (person != null) wer = {...wer, spur: person};
    falscheSpuren = {...falscheSpuren}..remove(spur);
    hand = null;
    notifyListeners();
  }

  void antworte(int frage, int? wert) {
    wert == null ? antwort.remove(frage) : antwort[frage] = wert;
    falscheFragen = {...falscheFragen}..remove(frage);
    notifyListeners();
  }

  /// Tippt man in der Reihe etwas an, kommt es hinten dazu; noch einmal, und es fällt mit allem danach weg.
  void tippeAn(int frage, int i) {
    final r = [...?folge[frage]];
    r.contains(i) ? r.removeRange(r.indexOf(i), r.length) : r.add(i);
    folge[frage] = r;
    falscheFragen = {...falscheFragen}..remove(frage);
    notifyListeners();
  }

  void zeigeAuf(int frage, (double, double) stelle) {
    ort[frage] = stelle;
    falscheFragen = {...falscheFragen}..remove(frage);
    notifyListeners();
  }

  void schreibe(int frage, String text) {
    wort[frage] = text;
    falscheFragen = {...falscheFragen}..remove(frage);
    notifyListeners();
  }

  bool get voll =>
      wer.length == spuren &&
      [
        for (final (i, f) in band.fragen.indexed)
          switch (f.art) {
            Frageart.reihe => (folge[i]?.length ?? 0) == f.antworten.length,
            Frageart.ort => ort.containsKey(i),
            Frageart.wort => (wort[i] ?? '').isNotEmpty,
            _ => antwort.containsKey(i),
          },
      ].every((b) => b);

  bool _stimmt(int i) {
    final f = band.fragen[i];
    return switch (f.art) {
      Frageart.wahl || Frageart.zahl => antwort[i] == f.richtig,
      Frageart.stelle => ((antwort[i] ?? -99999) - f.richtig).abs() <= f.spiel,
      Frageart.ort => ort[i] != null && (ort[i]!.$1 - f.ziel.$1).abs() <= f.nah && (ort[i]!.$2 - f.ziel.$2).abs() <= f.nah,
      Frageart.wort => (wort[i] ?? '') == f.wort.replaceAll('J', 'I'),
      Frageart.reihe => listEquals([for (final x in folge[i] ?? const <int>[]) f.antworten[x].text.de], [for (final a in f.antworten) a.text.de]),
    };
  }

  /// Vergleicht den Zettel mit dem Band. Gibt zurück, wie viele Angaben falsch sind.
  int pruefe() {
    falscheSpuren = {for (var i = 0; i < spuren; i++) if (wer[i] != ton.spuren[i].person) i};
    falscheFragen = {for (var i = 0; i < band.fragen.length; i++) if (!_stimmt(i)) i};
    gezeigt = false;
    final n = falscheSpuren.length + falscheFragen.length;
    n == 0 ? geloest = true : fehler++;
    notifyListeners();
    return n;
  }

  void zeige() {
    gezeigt = true;
    fehler++;
    notifyListeners();
  }

  int get sterne => math.max(1, 3 - fehler);

  /// In welcher Folge die Antworten von [frage] stehen: gemischt, aber jedes Mal gleich.
  List<int> gemischt(int frage) {
    final n = band.fragen[frage].antworten.length, aus = [for (var i = 0; i < n; i++) i];
    var saat = 7 + frage * 31;
    for (final c in band.id.codeUnits) {
      saat = (saat * 33 + c) & 0x3fffffff;
    }
    final z = math.Random(saat);
    for (var i = n - 1; i > 0; i--) {
      final j = z.nextInt(i + 1), h = aus[i];
      aus[i] = aus[j];
      aus[j] = h;
    }
    // Eine Reihe darf nicht schon richtig dastehen.
    if (band.fragen[frage].art == Frageart.reihe && n > 1 && [for (var i = 0; i < n; i++) aus[i] == i].every((b) => b)) return [...aus.skip(1), aus.first];
    return aus;
  }
}
