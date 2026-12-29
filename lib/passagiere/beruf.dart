import 'dart:math' as math;

import 'aussage.dart';

/// Wer mit Fahrkarte reist, hat einen Beruf, und jeder Beruf bemerkt am Tisch etwas anderes. Die Reihenfolge ist die, in
/// der sie nach und nach an Bord kommen. Namen, Regeln und Sätze stehen in `tool/passagiere/berufe.txt`.
enum Beruf {
  pianist,
  buchhalter,
  gouvernante,
  sterndeuter,
  zoellner,
  lotse,
  schneider,
  taenzer,
  fotograf,
  feinschmecker,
  dolmetscher,
  detektiv,
  anwalt,
  landvermesser,
  dichter,
  uhrmacher,
  schachmeister,
  standesbeamter,
  philosoph,
  hellseher,
  postbote,
  rechenkuenstler,
  oberin,
  lehrer;

  /// So viele kennt man bei der ersten Überfahrt.
  static const anfangs = 8;

  /// Sagt von sich aus nichts, sondern will gefragt werden: So viele Plätze zeigt man dafür.
  int get fragt => switch (this) { detektiv => 2, hellseher => 1, _ => 0 };

  /// Als Oberin gibt sich niemand aus.
  bool get unantastbar => this == oberin;
}

/// Alles, was jemand mit diesem Beruf auf Platz [wer] sagen könnte, wahr oder falsch. [merkmale] hat je Merkmal die Plätze.
List<Aussage> saetze(Beruf b, int wer, int n, int blinde, Map<Merkmal, List<int>> merkmale, math.Random w) {
  final andere = [for (var d = 1; d < n; d++) (wer + d) % n];
  List<int> ziehe(int k) => ([...andere]..shuffle(w)).take(k).toList()..sort();
  List<Aussage> zahlen(List<int> p, [Satzart art = Satzart.zahl]) => [for (var z = 0; z <= math.min(p.length, art == Satzart.falsche ? p.length : blinde); z++) Aussage(art, wer, plaetze: p, zahl: z)];
  switch (b) {
    case Beruf.pianist:
      return zahlen([(wer + n - 1) % n, (wer + 1) % n]);
    case Beruf.buchhalter:
      return [for (var i = 0; i < 5; i++) ...zahlen(ziehe(3))];
    case Beruf.gouvernante:
      return [for (final p in andere) Aussage(Satzart.zahl, wer, plaetze: [p])];
    case Beruf.anwalt:
      return [for (final p in andere) Aussage(Satzart.zahl, wer, plaetze: [p], zahl: 1)];
    case Beruf.sterndeuter:
      return [for (var d = 1; d <= n ~/ 2; d++) Aussage(Satzart.abstand, wer, zahl: d)];
    case Beruf.postbote:
      return [for (var d = 1; d < n; d++) Aussage(Satzart.abstandRechts, wer, zahl: d)];
    case Beruf.zoellner:
      return [for (var i = 0; i < 8; i++) Aussage(Satzart.zahl, wer, plaetze: ziehe(2), zahl: 1)];
    case Beruf.standesbeamter:
      return [for (var i = 0; i < 8; i++) Aussage(Satzart.zahl, wer, plaetze: ziehe(2))];
    case Beruf.lotse:
      final (r, l) = seiten(n);
      return [for (final z in const [-1, 0, 1]) Aussage(Satzart.vergleich, wer, plaetze: l, gegen: r, zahl: z)];
    case Beruf.schachmeister:
      final (h, d) = stuehle(n);
      return [for (final z in const [-1, 0, 1]) Aussage(Satzart.vergleich, wer, plaetze: h, gegen: d, zahl: z)];
    case Beruf.schneider:
      return [
        for (final MapEntry(key: m, value: p) in merkmale.entries)
          if ([for (final x in p) if (x != wer) x] case final q when q.length >= 2 && q.length <= math.min(5, n - 3))
            for (var z = 0; z <= math.min(q.length, blinde); z++) Aussage(Satzart.zahl, wer, plaetze: q, zahl: z, merkmal: m),
      ];
    case Beruf.taenzer:
      return blinde < 2 ? zahlen([(wer + n - 1) % n, (wer + 1) % n]) : [for (final z in const [0, 1]) Aussage(Satzart.paar, wer, zahl: z)];
    case Beruf.fotograf:
      return [for (var a = 1; a + 3 < n; a++) ...zahlen([for (var i = 0; i < 4; i++) (wer + a + i) % n])];
    case Beruf.feinschmecker:
      return [for (var i = 0; i < 8; i++) Aussage(Satzart.mindestens, wer, plaetze: ziehe(3), zahl: 1)];
    case Beruf.dolmetscher:
      return [for (var i = 0; i < 6; i++) for (final z in const [0, 1]) Aussage(Satzart.gleich, wer, plaetze: ziehe(2), zahl: z)];
    case Beruf.landvermesser:
      return [for (final z in const [-1, 0, 1]) Aussage(Satzart.richtung, wer, zahl: z)];
    case Beruf.uhrmacher:
      return zahlen(gegenueber(wer, n));
    case Beruf.philosoph:
      return [for (var i = 0; i < 10; i++) Aussage(Satzart.wenn, wer, plaetze: ziehe(2)..shuffle(w))];
    case Beruf.rechenkuenstler:
      return [for (var i = 0; i < 5; i++) for (final z in const [0, 1]) Aussage(Satzart.gerade, wer, plaetze: ziehe(math.min(5, n - 2)), zahl: z)];
    case Beruf.oberin:
      return [for (var i = 0; i < 6; i++) ...zahlen(ziehe(4))];
    case Beruf.lehrer:
      return [for (var i = 0; i < 5; i++) ...zahlen(ziehe(3), Satzart.falsche)];
    case Beruf.dichter:
    case Beruf.detektiv:
    case Beruf.hellseher:
      return [Aussage(Satzart.stumm, wer)];
  }
}

/// Steuerbord, also rechts am Tisch, und backbord. Bei ungerader Zahl gehört der Platz ganz unten zu keiner Seite.
(List<int>, List<int>) seiten(int n) => ([for (var i = 0; i < n ~/ 2; i++) i], [for (var i = n - n ~/ 2; i < n; i++) i]);

/// Die hellen und die dunklen Stühle, immer abwechselnd.
(List<int>, List<int>) stuehle(int n) => ([for (var i = 0; i < n; i += 2) i], [for (var i = 1; i < n; i += 2) i]);

/// Die drei Leute gegenüber, bei ungerader Zahl die zwei.
List<int> gegenueber(int wer, int n) => n.isEven ? [for (var d = -1; d <= 1; d++) (wer + n ~/ 2 + d) % n] : [(wer + n ~/ 2) % n, (wer + n ~/ 2 + 1) % n];
