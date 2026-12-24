import 'handgriff.dart';

/// Ein Tier mit etwas Leckerem ans Ziel locken. Das Feld besteht aus Zeilen:
/// `.` Gras, `n` Brennnesseln, `s` Stein, `b` Beet, `w` Wasser, `e` Erdbeere,
/// `A` wo das Tier sitzt, `Z` das Ziel.
///
/// Das Tier schaut nur geradeaus: nach oben, unten, links und rechts, bis ihm
/// etwas die Sicht nimmt. Es läuft zum nächsten Leckerbissen, den es sieht. Sieht
/// es dabei auch nur einmal eine Erdbeere, ist der Leckerbissen vergessen.
class LockenSpiel {
  LockenSpiel(Map<String, Object?> szene) : zeilen = szene.worte('feld'), genug = szene.ganz('blaetter', 8) {
    start = _suche('A');
    platz = start;
    hand = genug;
  }

  final List<String> zeilen;

  /// So viele Leckerbissen gibt es.
  final int genug;
  late final int start;
  late int platz, hand;

  /// Was ausgelegt ist und noch nicht gefressen.
  final List<int> liegt = [];

  int get breite => zeilen.isEmpty ? 0 : zeilen.first.length;
  int get hoehe => zeilen.length;
  int get felder => breite * hoehe;
  int feld(int x, int y) => y * breite + x;
  (int, int) ort(int f) => (f % breite, f ~/ breite);
  String was(int f) => zeilen[f ~/ breite][f % breite];
  int _suche(String was) => zeilen.join().indexOf(was);

  static const richtungen = [(1, 0), (0, 1), (-1, 0), (0, -1)];

  bool frei(int f) => '.AZ'.contains(was(f));
  bool ziel(int f) => was(f) == 'Z';
  bool get amZiel => ziel(platz);

  /// Die Felder von [von] aus in Richtung [r], bis etwas im Weg steht. Eine Erdbeere gehört noch dazu.
  List<int> blick(int von, int r) {
    final (dx, dy) = richtungen[r];
    var (x, y) = ort(von);
    final aus = <int>[];
    while (true) {
      x += dx;
      y += dy;
      if (x < 0 || y < 0 || x >= breite || y >= hoehe) return aus;
      final f = feld(x, y);
      if (was(f) == 'e') return aus..add(f);
      if (!frei(f)) return aus;
      aus.add(f);
    }
  }

  /// Welche Erdbeere man von [von] aus sieht, die nächste zuerst.
  int? beere(int von) {
    int? best, weit;
    for (var r = 0; r < 4; r++) {
      final b = blick(von, r);
      if (b.isNotEmpty && was(b.last) == 'e' && (weit == null || b.length < weit)) {
        best = b.last;
        weit = b.length;
      }
    }
    return best;
  }

  /// Der nächste Leckerbissen in Sicht.
  int? get lockt {
    int? best, weit;
    for (var r = 0; r < 4; r++) {
      for (final (i, f) in blick(platz, r).indexed) {
        if (!liegt.contains(f) || (weit != null && i >= weit)) continue;
        best = f;
        weit = i;
      }
    }
    return best;
  }

  /// Felder zwischen [von] und [nach], samt [nach]. Beide liegen in einer Reihe.
  List<int> strecke(int von, int nach) {
    for (var r = 0; r < 4; r++) {
      final b = blick(von, r), i = b.indexOf(nach);
      if (i >= 0) return b.sublist(0, i + 1);
    }
    return const [];
  }

  bool darf(int f) => frei(f) && f != platz && !liegt.contains(f) && hand > 0;

  void lege(int f) {
    liegt.add(f);
    hand--;
  }

  void nimm(int f) {
    if (liegt.remove(f)) hand++;
  }

  /// Wohin es von [von] zum Leckerbissen auf [nach] wirklich läuft: die Felder der
  /// Reihe nach und, wenn es unterwegs eine Erdbeere sieht, diese.
  (List<int>, int?) lauf(int von, int nach) {
    final weg = <int>[];
    for (final f in strecke(von, nach)) {
      weg.add(f);
      if (ziel(f)) return (weg, null);
      if (beere(f) case final e?) return ([...weg, ...strecke(f, e)], e);
    }
    return (weg, null);
  }

  void vonVorn() {
    platz = start;
    hand = genug;
    liegt.clear();
  }

  /// Der kürzeste Weg ans Ziel von [von] aus: die Felder, auf die man nacheinander etwas legt.
  List<int>? weg([int? von]) {
    final a = von ?? platz, vorher = <int, int>{a: a}, reihe = [a], erdbeere = <int, bool>{};
    for (var i = 0; i < reihe.length; i++) {
      final f = reihe[i];
      if (ziel(f)) {
        final aus = <int>[];
        for (var k = f; k != a; k = vorher[k]!) {
          aus.insert(0, k);
        }
        return aus;
      }
      for (var r = 0; r < 4; r++) {
        // Sieht es unterwegs eine Erdbeere, kommt es in dieser Richtung nicht weiter.
        for (final n in blick(f, r)) {
          if (!frei(n) || !ziel(n) && (erdbeere[n] ??= beere(n) != null)) break;
          if (!vorher.containsKey(n)) {
            vorher[n] = f;
            reihe.add(n);
          }
          if (ziel(n)) break;
        }
      }
    }
    return null;
  }

  List<int> get stand => [platz, hand, ...liegt];
  void uebernimm(Object? v) {
    if (v is! List || v.length < 2 || v.any((x) => x is! num)) return;
    final z = [for (final x in v) (x as num).toInt()];
    if (z.first < 0 || z.first >= felder || !frei(z.first) || z.skip(2).any((f) => f < 0 || f >= felder || !frei(f))) return;
    platz = z.first;
    hand = z[1].clamp(0, genug);
    liegt
      ..clear()
      ..addAll(z.skip(2));
  }
}
