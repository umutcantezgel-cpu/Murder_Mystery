import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Ein halber Satz auf dem Papier und das Ding, das den Rest verrät.
class Halbsatz {
  Halbsatz(Map<String, Object?> j, this.nr, {required bool strich})
    : halb = '${j['halb'] ?? ''}',
      rest = '${j['rest'] ?? ''}',
      alt = '${j['alt'] ?? ''}',
      dazu = '${j['dazu'] ?? ''}',
      wer = '${j['wer'] ?? ''}',
      name = '${j['name'] ?? ''}',
      steht = '${j['alt'] ?? ''}'.isNotEmpty
          ? Steht.falsches
          : strich
          ? Steht.strich
          : Steht.nichts {
    if (steht == Steht.nichts) punkte = 3;
  }

  final int nr;
  final String halb, rest, alt, dazu, wer, name;

  /// Was hinter dem halben Satz steht: nichts, ein dicker Strich, etwas, das jemand sich selbst dazugedacht hat, oder was du geschrieben hast.
  Steht steht;

  /// Wie viel davon schon wegradiert ist, null bis eins.
  double weg = 0;

  /// Wie weit der Stift ist, null bis eins, und welches Ding er abschreibt.
  double lauf = 0;
  Beleg? beleg;
  bool stolpert = false, fest = false;

  /// Ist der Strich fort, kommen die Pünktchen, eines nach dem anderen.
  double punkte = 0;

  /// Endet er mit drei Pünktchen, sieht man sie auch.
  bool get offenes => halb.contains('…');

  /// So steht es auf dem Papier, ohne Anführungszeichen und Pünktchen am Rand.
  static String blank(String t) => t.replaceAll(RegExp(r'^[„“"]?\s*…?\s*|\s*…?\s*[“”"]?$'), '').trim();
}

enum Steht { nichts, strich, falsches, eigenes }

/// Etwas, das du gefunden hast. Darauf steht, wie ein Satz weitergeht.
class Beleg {
  Beleg(this.nr, this.zu, this.text, this.bild, this.farbe);

  final int nr;

  /// Zu welchem Satz es gehört. Minus eins: zu keinem.
  final int zu;
  final String text, bild, farbe;

  /// Der Satz, an dem es gerade abgeschrieben wird oder steht.
  Halbsatz? an;
}

enum Nachtrag { sauber, erst, schreibt, stimmt, stolpert, alles }

/// Halbe Sätze, die jemand für ganze gehalten hat. Den Strich darunter wegradieren, warten, und dann weiterschreiben, was wirklich gemeint war.
class NachtragenSpiel extends ChangeNotifier {
  NachtragenSpiel(this.szene) {
    final roh = [for (final s in (szene['saetze'] as List?) ?? const []) (s as Map).cast<String, Object?>()];
    saetze = [for (final (i, s) in roh.indexed) Halbsatz(s, i, strich: szene['strich'] == true)];
    final alle = [
      for (final (i, s) in roh.indexed) (i, '${s['rest']}', '${s['bild'] ?? 'zettel'}', '${s['farbe'] ?? ''}'),
      for (final s in (szene['uebrig'] as List?) ?? const []) (-1, '${(s as Map)['text']}', '${s['bild'] ?? 'zettel'}', '${s['farbe'] ?? ''}'),
    ];
    // Gemischt, aber nie so, dass alles schon in der richtigen Reihe liegt.
    final r = math.Random((szene['saat'] as int?) ?? 7);
    for (var k = 0; k < 20; k++) {
      alle.shuffle(r);
      if ([for (final (i, a) in alle.indexed) a.$1 == i].where((x) => x).length <= 1) break;
    }
    belege = [for (final (i, a) in alle.indexed) Beleg(i, a.$1, a.$2, a.$3, a.$4)];
  }

  final Map<String, Object?> szene;
  late final List<Halbsatz> saetze;
  late final List<Beleg> belege;

  int fehler = 0, tipps = 0;
  bool geschafft = false, fertig = false;

  /// Seit alles steht.
  double seit = 0;

  /// Bis die Schrift ganz dasteht, in Sekunden.
  static double dauer(String t) => 0.7 + t.length * 0.018;

  bool voll(Halbsatz s) => s.steht != Steht.nichts;

  /// Hier kann man radieren.
  bool radierbar(Halbsatz s) => !s.fest && voll(s) && (s.steht != Steht.eigenes || s.stolpert);

  /// [wieviel] vom Ganzen wegreiben.
  Nachtrag? reibe(Halbsatz s, double wieviel) {
    if (geschafft || !radierbar(s)) return null;
    s.weg = math.min(1, s.weg + wieviel);
    notifyListeners();
    if (s.weg < 1) return null;
    final eigenes = s.steht == Steht.eigenes;
    s
      ..steht = Steht.nichts
      ..weg = 0
      ..lauf = 0
      ..stolpert = false
      ..punkte = eigenes ? 3 : 0;
    s.beleg?.an = null;
    s.beleg = null;
    return Nachtrag.sauber;
  }

  /// Abschreiben, was auf [b] steht.
  Nachtrag? schreibe(Beleg b, Halbsatz s) {
    if (geschafft || s.fest || b.an != null) return null;
    if (voll(s)) return Nachtrag.erst;
    s
      ..steht = Steht.eigenes
      ..weg = 0
      ..lauf = 0
      ..punkte = 3
      ..beleg = b;
    b.an = s;
    notifyListeners();
    return Nachtrag.schreibt;
  }

  /// Ein Bild weiter. [mit] sagt, was dabei fertig geworden ist. Wahr, solange sich etwas bewegt.
  bool schritt(double dt, void Function(Nachtrag was, Halbsatz? s) mit, {double eile = 1}) {
    var lebt = false;
    for (final s in saetze) {
      if (s.steht == Steht.nichts && s.punkte < 3) {
        s.punkte = math.min(3, s.punkte + dt * 2.6);
        lebt = true;
      }
      if (s.steht == Steht.eigenes && !s.fest && !s.stolpert) {
        lebt = true;
        s.lauf = math.min(1, s.lauf + dt * eile / dauer(s.beleg!.text));
        if (s.lauf < 1) continue;
        if (s.beleg!.zu == s.nr) {
          s.fest = true;
          mit(Nachtrag.stimmt, s);
          if (saetze.every((s) => s.fest)) {
            geschafft = true;
            seit = 0;
          }
        } else {
          s.stolpert = true;
          fehler++;
          mit(Nachtrag.stolpert, s);
        }
        notifyListeners();
      }
    }
    if (geschafft && !fertig) {
      lebt = true;
      seit += dt;
      if (seit > 2.4) {
        fertig = true;
        mit(Nachtrag.alles, null);
        notifyListeners();
      }
    }
    return lebt;
  }

  /// Was der Tipp als Nächstes anfasst.
  (Halbsatz?, Beleg?) get glimmt {
    if (geschafft || saetze.any((s) => s.steht == Steht.eigenes && !s.fest && !s.stolpert)) return (null, null);
    for (final s in saetze) {
      if (s.stolpert) return (s, null);
    }
    for (final s in saetze) {
      if (!s.fest && s.steht == Steht.nichts) return (s, belege.firstWhere((b) => b.zu == s.nr));
    }
    final s = saetze.where((s) => !s.fest).firstOrNull;
    return (s, null);
  }

  Nachtrag? tipp() {
    final (s, b) = glimmt;
    if (s == null) return null;
    tipps++;
    return b == null ? reibe(s, 1) : schreibe(b, s);
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: (3 - fehler ~/ 2 - tipps ~/ 3).clamp(0, 3), gefunden: const {});
}
