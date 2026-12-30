import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart' show Rng, RngRandom;

/// Zeit in der Jagd: Minuten seit Montag null Uhr.
abstract final class Uhr {
  static const stunde = 60, tag = 24 * stunde;

  /// So fängt jede Jagd an: Montag, acht Uhr.
  static const anfang = 8 * stunde;

  static int amTag(int zeit) => zeit % tag;
  static int tagNr(int zeit) => zeit ~/ tag;
  static String schreibe(int zeit) => '${(amTag(zeit) ~/ 60).toString().padLeft(2, '0')}:${(zeit % 60).toString().padLeft(2, '0')}';

  /// Wie hell es ist, von null (Nacht) bis eins (Mittag).
  static double licht(int zeit) {
    final h = amTag(zeit) / 60;
    double rampe(double von, double bis) => ((h - von) / (bis - von)).clamp(0.0, 1.0);
    return math.min(rampe(5, 8), 1 - rampe(18.5, 21.5));
  }

  /// Wie rot der Himmel ist, morgens und abends.
  static double glut(int zeit) {
    final h = amTag(zeit) / 60;
    double um(double mitte, double breit) => (1 - (h - mitte).abs() / breit).clamp(0.0, 1.0);
    return math.max(um(6.3, 1.8), um(20, 1.9));
  }
}

/// Wo in einer Stadt jemand etwas gesehen haben kann, und wann dort offen ist.
enum Ortsart {
  cafe(8, 23),
  markt(6, 14),
  museum(10, 18),
  hafen(5, 20),
  laden(9, 19),
  theater(15, 24),
  park(7, 21),
  turm(9, 19),
  amt(9, 17),
  bahnhof(0, 24);

  const Ortsart(this.von, this.bis);
  final int von, bis;

  bool offen(int zeit) => Uhr.amTag(zeit) >= von * 60 && Uhr.amTag(zeit) < bis * 60;

  /// Wann als Nächstes aufgemacht wird. Ist gerade offen, dann jetzt.
  int naechstes(int zeit) => offen(zeit) ? zeit : Uhr.tagNr(zeit) * Uhr.tag + von * 60 + (Uhr.amTag(zeit) >= von * 60 ? Uhr.tag : 0);
}

enum Zugart { bummelzug, eilzug, nachtzug, schiff }

/// Eine Abfahrt aus dem Kursbuch.
typedef Fahrt = ({String von, String nach, int ab, int an, Zugart art, int gleis});

/// Die Himmelsrichtungen, im Uhrzeigersinn ab Norden.
enum Richtung { nord, nordost, ost, suedost, sued, suedwest, west, nordwest }

/// Wer mit wem verbunden ist, und das Kursbuch dazu. Es gilt für alle Jagden dasselbe, man kann es also lernen.
class Netz {
  Netz(this.lage, this.orte, Iterable<(String, String, bool)> strecken) {
    for (final (a, b, schiff) in strecken) {
      // Zwei Städte können durch Bahn und Schiff verbunden sein, dann gilt die erste Angabe.
      _nachbarn.putIfAbsent(a, () => {}).putIfAbsent(b, () => schiff);
      _nachbarn.putIfAbsent(b, () => {}).putIfAbsent(a, () => schiff);
    }
  }

  final Map<String, ({double x, double y})> lage;

  /// Je Stadt die drei Arten von Orten, an denen man fragen kann.
  final Map<String, List<Ortsart>> orte;

  /// Wann in dieser Stadt der erste Ort aufmacht.
  int offenAb(String stadt, int zeit) => [for (final o in orte[stadt]!) o.naechstes(zeit)].reduce(math.min);
  final Map<String, Map<String, bool>> _nachbarn = {};

  /// Eine Einheit auf der Karte in Kilometern, siehe `tool/elstern/karte.py`.
  static const kilometer = 3.472;

  List<String> nachbarn(String stadt) => _nachbarn[stadt]!.keys.toList();
  bool verbunden(String a, String b) => _nachbarn[a]!.containsKey(b);
  bool uebersWasser(String a, String b) => _nachbarn[a]![b]!;
  Iterable<(String, String, bool)> get strecken sync* {
    for (final a in _nachbarn.entries) {
      for (final b in a.value.entries) {
        if (a.key.compareTo(b.key) < 0) yield (a.key, b.key, b.value);
      }
    }
  }

  double entfernung(String a, String b) {
    final p = lage[a]!, q = lage[b]!;
    return math.sqrt(math.pow(p.x - q.x, 2) + math.pow(p.y - q.y, 2)) * kilometer;
  }

  Richtung richtung(String von, String nach) {
    final p = lage[von]!, q = lage[nach]!, winkel = math.atan2(q.x - p.x, p.y - q.y);
    return Richtung.values[(winkel / (math.pi / 4)).round() % 8];
  }

  /// So lange dauert es im Eilzug, in Minuten. Ein Bummelzug braucht ein Viertel länger.
  int dauer(String a, String b) {
    final schiff = uebersWasser(a, b), km = entfernung(a, b) * 1.2;
    return ((km / (schiff ? 60 : 78) * 60 + 30) / 10).round() * 10;
  }

  final _plan = <(String, String), List<({int minute, int dauer, Zugart art, int gleis})>>{};

  /// Was jeden Tag von [von] nach [nach] fährt.
  List<({int minute, int dauer, Zugart art, int gleis})> plan(String von, String nach) => _plan.putIfAbsent((von, nach), () {
    final w = RngRandom(Rng(Rng.hashString('kursbuch $von $nach'))), grund = dauer(von, nach);
    int um(int h, int streu) => h * 60 + w.nextInt(streu * 12) * 5;
    ({int minute, int dauer, Zugart art, int gleis}) zug(int minute, Zugart art) => (minute: minute, dauer: switch (art) { Zugart.bummelzug => (grund * 0.125).round() * 10, _ => grund }, art: art, gleis: 1 + w.nextInt(9));
    if (uebersWasser(von, nach)) {
      return [zug(um(7, 3), Zugart.schiff), if (grund < 14 * 60) zug(um(13, 3), Zugart.schiff), zug(um(19, 4), Zugart.schiff)];
    }
    return [
      zug(um(6, 3), w.nextInt(3) == 0 ? Zugart.bummelzug : Zugart.eilzug),
      zug(um(10, 3), w.nextInt(2) == 0 ? Zugart.bummelzug : Zugart.eilzug),
      if (grund < 9 * 60) zug(um(14, 3), w.nextInt(2) == 0 ? Zugart.bummelzug : Zugart.eilzug),
      if (grund < 5 * 60) zug(um(17, 3), Zugart.eilzug),
      zug(um(20, 3), grund >= 5 * 60 ? Zugart.nachtzug : Zugart.bummelzug),
    ];
  });

  /// Alles, was ab [zeit] in den nächsten vierundzwanzig Stunden abfährt, der Reihe nach.
  List<Fahrt> abfahrten(String stadt, int zeit) {
    final aus = [
      for (final ziel in nachbarn(stadt))
        for (final z in plan(stadt, ziel)) _fahrt(stadt, ziel, zeit, z),
    ];
    return aus..sort((a, b) => a.ab != b.ab ? a.ab.compareTo(b.ab) : a.nach.compareTo(b.nach));
  }

  Fahrt _fahrt(String von, String nach, int zeit, ({int minute, int dauer, Zugart art, int gleis}) z) {
    var ab = Uhr.tagNr(zeit) * Uhr.tag + z.minute;
    if (ab < zeit) ab += Uhr.tag;
    return (von: von, nach: nach, ab: ab, an: ab + z.dauer, art: z.art, gleis: z.gleis);
  }

  /// Womit man von [von] nach [nach] am frühesten ankommt, und was als Nächstes dorthin fährt.
  Fahrt schnellste(String von, String nach, int zeit) => [for (final z in plan(von, nach)) _fahrt(von, nach, zeit, z)].reduce((a, b) => b.an < a.an ? b : a);
  Fahrt naechste(String von, String nach, int zeit) => [for (final z in plan(von, nach)) _fahrt(von, nach, zeit, z)].reduce((a, b) => b.ab < a.ab ? b : a);
}
