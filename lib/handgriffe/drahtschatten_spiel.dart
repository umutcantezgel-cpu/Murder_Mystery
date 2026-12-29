import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';
import 'pinnwand.dart' show mischeFest;

/// Ein Knäuel aus Draht: was sein Schatten zeigt und was dazu auf dem Zettel steht.
class Drahtfigur {
  Drahtfigur(Map<String, Object?> d) : id = d.text('id'), motiv = d.text('motiv'), text = d.text('text'), gut = d.text('gut'), frueh = d.text('frueh');

  final String id, motiv, text;

  /// Was jemand sagt, wenn man es erkennt, und wenn seine Zeile zu weit oben steht.
  final String gut, frueh;
}

/// Was gerade geschehen ist, damit man es hört.
enum Drahtding { genommen, erkannt, bogen, gelegt, falsch, fertig }

/// Drahtknäuel ins Lampenlicht halten und drehen, bis ihr Schatten ein Bild wird. Hat man alle erkannt, bringt man ihre Zeilen in die
/// richtige Reihenfolge und stempelt.
class DrahtschattenSpiel extends ChangeNotifier {
  DrahtschattenSpiel(this.szene) {
    figuren = [for (final d in szene.liste('figuren')) Drahtfigur(d)];
    final z = math.Random(szene.text('id').codeUnits.fold(11, (a, b) => a! * 31 + b & 0xffff));
    tisch = mischeFest(figuren.length, '${szene.text('id')} draht');
    // Nie so, dass man schon etwas ahnt, und nie so, dass man fast da ist.
    gier = [for (var i = 0; i < figuren.length; i++) (z.nextBool() ? 1 : -1) * (1.15 + z.nextDouble() * 0.75)];
    nick = [for (var i = 0; i < figuren.length; i++) (z.nextBool() ? 1 : -1) * (0.4 + z.nextDouble() * 0.45)];
  }

  final Map<String, Object?> szene;
  late final List<Drahtfigur> figuren;

  /// In dieser Reihenfolge stehen die Knäuel auf dem Tisch.
  late final List<int> tisch;
  late final List<double> gier, nick;

  /// Muss man am Ende noch ordnen?
  bool get mitOrdnung => szene['ordnen'] != false;

  /// So nah, und man erkennt es. So nah, und der Draht dreht sich von selbst das letzte Stück. So schnell. So weit kippt er höchstens.
  static const nah = 0.075, fang = 0.3, zug = 5.0, kipp = 1.25, schluss = 1.9, zeigt = 2.4;

  /// Welches Knäuel im Licht ist.
  int? hand;
  bool dreht = false, geschafft = false;
  double seit = 0;
  final erkannt = <int>[];

  /// Wie die Zeilen auf dem Blatt stehen.
  final blatt = <int>[];
  int tipps = 0, fehler = 0;
  int? falsch;
  int _hilfe = 0;
  (double, double)? _ziel;

  int get stand => erkannt.length;
  bool get alle => erkannt.length == figuren.length;
  bool get ordnet => alle && mitOrdnung && hand == null && !geschafft;
  bool get fertig => geschafft && seit > schluss;

  /// Was noch auf dem Tisch steht.
  Iterable<int> get uebrig => tisch.where((i) => !erkannt.contains(i) && i != hand);

  /// Wie weit das Knäuel [i] noch vom Bild weg ist. Von hinten gilt auch, das ist dasselbe Bild im Spiegel.
  (double, double) rest(int i) {
    final h = (gier[i] / math.pi).round() * math.pi;
    return (gier[i] - h, nick[i]);
  }

  double weit(int i) {
    final (a, b) = rest(i);
    return math.sqrt(a * a + b * b);
  }

  /// Knäuel [i] ins Licht halten. Das vorige geht zurück auf den Tisch, oder, wenn man es erkannt hat, auf das Blatt.
  Drahtding? nimm(int i) {
    if (geschafft || i == hand || erkannt.contains(i)) return null;
    hand = i;
    _hilfe = 0;
    _ziel = null;
    seit = 0;
    notifyListeners();
    return Drahtding.genommen;
  }

  /// Drehen, solange man zieht, im Bogenmaß.
  Drahtding? drehe(double dg, double dn) {
    final i = hand;
    if (i == null || erkannt.contains(i)) return null;
    dreht = true;
    _ziel = null;
    gier[i] += dg;
    nick[i] = (nick[i] + dn).clamp(-kipp, kipp);
    notifyListeners();
    return weit(i) < nah ? _erkenne(i) : null;
  }

  void los() => dreht = false;

  Drahtding _erkenne(int i) {
    erkannt.add(i);
    if (mitOrdnung) blatt.add(i);
    seit = 0;
    notifyListeners();
    return Drahtding.erkannt;
  }

  /// Zeile von Platz [a] nach Platz [b] ziehen, die anderen rücken.
  Drahtding? ziehe(int a, int b) {
    if (!ordnet || a == b) return null;
    blatt.insert(b, blatt.removeAt(a));
    falsch = null;
    _hilfe = 0;
    notifyListeners();
    return Drahtding.gelegt;
  }

  /// Der Stempel. Stimmt etwas nicht, zeigt [falsch] die erste Zeile, die zu früh kommt.
  Drahtding? stempel() {
    if (!ordnet) return null;
    seit = 0;
    for (final (n, i) in blatt.indexed) {
      if (n == i) continue;
      falsch = i;
      fehler++;
      notifyListeners();
      return Drahtding.falsch;
    }
    geschafft = true;
    notifyListeners();
    return Drahtding.fertig;
  }

  /// Ein Bild weiter.
  Drahtding? schritt(double dt) {
    seit += dt;
    if (geschafft) {
      if (seit < schluss + 0.5) notifyListeners();
      return null;
    }
    final i = hand;
    if (i == null) return null;
    final (a, b) = rest(i);
    if (erkannt.contains(i)) {
      // Das letzte Stück ganz gerade, dann einen Augenblick ansehen, dann aufs Blatt.
      final k = 1 - math.exp(-dt * 9);
      gier[i] -= a * k;
      nick[i] -= b * k;
      notifyListeners();
      if (seit < zeigt) return null;
      return lege();
    }
    if (dreht) return null;
    final (za, zb) = _ziel ?? (0.0, 0.0);
    final da = a - za, db = b - zb, w = math.sqrt(da * da + db * db);
    if (_ziel == null && w > fang) return null;
    if (w < 0.01) {
      _ziel = null;
      return null;
    }
    // Je näher, desto stärker zieht es.
    final k = math.min(1.0, dt * (_ziel == null ? zug * (1.2 - w / fang) : 3.2));
    gier[i] -= da * k;
    nick[i] -= db * k;
    notifyListeners();
    return weit(i) < nah ? _erkenne(i) : null;
  }

  /// Das erkannte Bild weglegen.
  Drahtding? lege() {
    if (hand == null || !erkannt.contains(hand)) return null;
    hand = null;
    seit = 0;
    if (alle && !mitOrdnung) geschafft = true;
    notifyListeners();
    return geschafft ? Drahtding.fertig : (alle ? Drahtding.bogen : Drahtding.gelegt);
  }

  /// Erst dreht sich das Knäuel den halben Weg, dann ganz. Beim Ordnen rückt jeder Tipp eine Zeile an ihren Platz.
  Drahtding? tipp() {
    if (geschafft) return null;
    tipps++;
    if (ordnet) {
      final n = [for (var n = 0; n < blatt.length; n++) if (blatt[n] != n) n].firstOrNull;
      return n == null ? stempel() : ziehe(blatt.indexOf(n), n);
    }
    if (hand == null) return nimm(uebrig.first);
    final i = hand!;
    if (erkannt.contains(i)) return lege();
    final (a, b) = rest(i);
    // Beim zweiten Mal bis ganz nah heran, den Rest zieht der Draht allein.
    _ziel = _hilfe++ == 0 && weit(i) > 0.5 ? (a * 0.42, b * 0.42) : (0.0, 0.0);
    dreht = false;
    notifyListeners();
    return null;
  }

  HandgriffErgebnis get ergebnis {
    final l = tipps + math.max(0, fehler - 1);
    return HandgriffErgebnis(geschafft: geschafft, guete: l <= 0 ? 3 : (l <= 4 ? 2 : 1));
  }
}
