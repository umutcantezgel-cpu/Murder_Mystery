import 'dart:math' as math;
import 'dart:ui';

import 'bild/hochzeitsbild.dart';
import 'handgriff.dart';

/// Wessen Blick man folgt.
class Blick {
  Blick(Map<String, Object?> d) : id = d.text('id'), name = d.text('name'), text = d.text('text');

  final String id, name, text;

  Offset get augen => Hochzeitsbild.gaeste[id]!.augen;
  double get winkel => Hochzeitsbild.winkel(id);

  /// Geht dieser Blick aus dem Bild hinaus?
  bool get hinaus => Hochzeitsbild.gaeste[id]!.nach.isEmpty;
}

/// Zwei Aufgaben an einem Bild. Erst legt man an jedes Auge einen Faden, bis er
/// durch die Pupille geht, und sucht, wo sich die Fäden treffen. Später (`rand`)
/// rollt man den abgeschnittenen Streifen aus und legt ihn an.
class BlickeSpiel {
  BlickeSpiel(Map<String, Object?> szene) : rand = szene.ja('rand'), leute = [for (final b in szene.liste('blicke')) if (Hochzeitsbild.gaeste.containsKey(b.text('id'))) Blick(b)] {
    // Jeder Faden hängt am Anfang nach oben, weit weg vom Blick.
    faeden = [for (var i = 0; i < leute.length; i++) -math.pi / 2 + (i % 3 - 1) * 0.5];
  }

  final bool rand;
  final List<Blick> leute;

  /// Wohin jeder Faden gerade zeigt, im Bogenmaß.
  late final List<double> faeden;
  final Set<int> fest = {};
  bool getroffen = false;

  /// Wie weit der Streifen ausgerollt ist, 0 bis 1.
  double auf = 0;
  bool angelegt = false;

  /// Linke obere Ecke des Streifens im Bild. Dort, wo er hingehört, ist sie [platz].
  Offset streifen = start;

  static const start = Offset(150, 119), platz = Offset(Hochzeitsbild.schnitt, 0);

  /// So weit daneben hält der Faden noch von selbst.
  static const fang = 7 * math.pi / 180, treffer = 12.0;

  static double abstand(double a, double b) => ((a - b + math.pi) % (2 * math.pi) - math.pi).abs();

  bool get alleFest => fest.length == leute.length;
  bool get ausgerollt => auf >= 1;
  bool get fertig => rand ? angelegt : getroffen;

  /// Der nächste Mensch, dessen Faden noch hängt.
  int? naechster([int ab = 0]) {
    for (var i = 0; i < leute.length; i++) {
      final k = (ab + i) % leute.length;
      if (!fest.contains(k)) return k;
    }
    return null;
  }

  bool passt(int i) => abstand(faeden[i], leute[i].winkel) <= fang;

  /// Lässt den Faden los. Wahr, wenn er durch die Pupille geht und bleibt.
  bool halte(int i) {
    if (fest.contains(i) || !passt(i)) return false;
    lege(i);
    return true;
  }

  void lege(int i) {
    faeden[i] = leute[i].winkel;
    fest.add(i);
  }

  bool tippe(Offset ort) => getroffen = alleFest && (ort - Hochzeitsbild.hund).distance <= treffer;

  void rolle(double um) => auf = (auf + um).clamp(0, 1);

  bool get liegtAn => (streifen - platz).dx.abs() < 4.5 && (streifen - platz).dy.abs() < 3.5;

  bool lasseLos() {
    if (!ausgerollt || !liegtAn) return false;
    streifen = platz;
    return angelegt = true;
  }

  List<int> get stand => rand ? [if (ausgerollt) 1, if (angelegt) 2] : [...fest, if (getroffen) 99];

  void uebernimm(Object? vorher) {
    if (vorher is! List) return;
    if (rand) {
      auf = vorher.contains(1) ? 1 : 0;
      angelegt = vorher.contains(2);
      streifen = angelegt ? platz : start;
      return;
    }
    fest.clear();
    for (final i in vorher) {
      if (i is int && i >= 0 && i < leute.length) lege(i);
    }
    getroffen = alleFest && vorher.contains(99);
  }
}
