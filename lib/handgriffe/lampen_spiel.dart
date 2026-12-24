import 'handgriff.dart';

/// Lampen in einem Stollen aufhängen, bis kein Winkel dunkel bleibt. Das Feld
/// besteht aus Zeilen: `.` Gang, `#` Fels, `0` bis `4` Fels mit Kreidestrichen,
/// `A` Eingang und `Z` Ausgang.
///
/// Eine Lampe scheint geradeaus in alle vier Richtungen bis zum Fels. Keine darf
/// eine andere anscheinen. Die Striche sagen, wie viele Lampen direkt daneben
/// hängen. In Eingang und Ausgang hängt keine, hell muss es dort trotzdem sein.
class LampenSpiel {
  LampenSpiel(Map<String, Object?> szene) : zeilen = szene.worte('feld') {
    marken = List.filled(felder, leer);
  }

  final List<String> zeilen;

  /// Was auf jedem Feld ist: [leer], [lampe] oder [kreuz].
  late final List<int> marken;
  static const leer = 0, lampe = 1, kreuz = 2;

  int get breite => zeilen.isEmpty ? 0 : zeilen.first.length;
  int get hoehe => zeilen.length;
  int get felder => breite * hoehe;
  int feld(int x, int y) => y * breite + x;
  (int, int) ort(int f) => (f % breite, f ~/ breite);
  String was(int f) => zeilen[f ~/ breite][f % breite];

  static const richtungen = [(1, 0), (0, 1), (-1, 0), (0, -1)];

  bool gang(int f) => '.AZ'.contains(was(f));

  /// Darf hier eine Lampe hängen?
  bool haken(int f) => was(f) == '.';

  /// Die Kreidestriche an diesem Fels.
  int? striche(int f) => int.tryParse(was(f));

  List<int> neben(int f) {
    final (x, y) = ort(f);
    return [
      for (final (dx, dy) in richtungen)
        if (x + dx >= 0 && y + dy >= 0 && x + dx < breite && y + dy < hoehe) feld(x + dx, y + dy),
    ];
  }

  /// Alles, was eine Lampe auf [f] anscheint, ohne [f] selbst.
  late final List<List<int>> schein = [for (var f = 0; f < felder; f++) gang(f) ? _schein(f) : const []];
  List<int> _schein(int f) {
    final aus = <int>[];
    for (final (dx, dy) in richtungen) {
      var (x, y) = ort(f);
      while (true) {
        x += dx;
        y += dy;
        if (x < 0 || y < 0 || x >= breite || y >= hoehe || !gang(feld(x, y))) break;
        aus.add(feld(x, y));
      }
    }
    return aus;
  }

  List<int> get lampen => [for (var f = 0; f < felder; f++) if (marken[f] == lampe) f];
  bool hell(int f) => marken[f] == lampe || schein[f].any((g) => marken[g] == lampe);
  bool blendet(int f) => marken[f] == lampe && schein[f].any((g) => marken[g] == lampe);
  int daneben(int f) => neben(f).where((g) => marken[g] == lampe).length;

  /// Noch dunkle Stellen im Gang.
  int get dunkel => [for (var f = 0; f < felder; f++) if (gang(f) && !hell(f)) f].length;
  bool get stimmt => dunkel == 0 && !lampen.any(blendet) && [for (var f = 0; f < felder; f++) if (striche(f) case final n?) daneben(f) == n].every((x) => x);

  /// Leer, Lampe, Kreidekreuz, wieder leer.
  void weiter(int f) => marken[f] = (marken[f] + 1) % 3;
  void vonVorn() => marken.fillRange(0, felder, leer);

  /// Der Weg vom Eingang zum Ausgang.
  late final List<int> weg = _weg();
  List<int> _weg() {
    final a = zeilen.join().indexOf('A'), z = zeilen.join().indexOf('Z');
    if (a < 0 || z < 0) return const [];
    final vorher = <int, int>{z: z}, reihe = [z];
    for (var i = 0; i < reihe.length; i++) {
      for (final n in neben(reihe[i])) {
        if (gang(n) && !vorher.containsKey(n)) {
          vorher[n] = reihe[i];
          reihe.add(n);
        }
      }
    }
    if (!vorher.containsKey(a)) return const [];
    final aus = [a];
    while (aus.last != z) {
      aus.add(vorher[aus.last]!);
    }
    return aus;
  }

  /// Alle Lösungen, höchstens [hoechstens] viele. Ein Rätsel hat genau eine.
  List<List<int>> loesungen({int hoechstens = 2}) {
    final aus = <List<int>>[], an = List.filled(felder, false), aushaken = List.filled(felder, false);
    bool passt() {
      for (var f = 0; f < felder; f++) {
        if (striche(f) case final n?) {
          final um = neben(f).where(haken), da = um.where((g) => an[g]).length, frei = um.where((g) => !an[g] && !aushaken[g]).length;
          if (da > n || da + frei < n) return false;
        } else if (gang(f) && !an[f] && !schein[f].any((g) => an[g])) {
          if ((!haken(f) || aushaken[f]) && !schein[f].any((g) => haken(g) && !aushaken[g])) return false;
        }
      }
      return true;
    }

    void suche() {
      if (aus.length >= hoechstens || !passt()) return;
      // Die Stelle, die noch dunkel ist und die wenigsten Haken hat, zuerst.
      List<int>? eng;
      for (var f = 0; f < felder; f++) {
        if (!gang(f) || an[f] || schein[f].any((g) => an[g])) continue;
        final wo = [f, ...schein[f]].where((g) => haken(g) && !aushaken[g]).toList();
        if (eng == null || wo.length < eng.length) eng = wo;
      }
      if (eng == null) {
        aus.add([for (var f = 0; f < felder; f++) if (an[f]) f]);
        return;
      }
      final gesperrt = <int>[];
      for (final g in eng) {
        final neu = [for (final s in schein[g]) if (haken(s) && !aushaken[s]) s];
        an[g] = true;
        aushaken[g] = true;
        for (final s in neu) {
          aushaken[s] = true;
        }
        suche();
        an[g] = false;
        for (final s in neu) {
          aushaken[s] = false;
        }
        // Danach gilt: hier hängt keine.
        gesperrt.add(g);
      }
      for (final g in gesperrt) {
        aushaken[g] = false;
      }
    }

    suche();
    return aus;
  }

  late final List<int> loesung = loesungen(hoechstens: 1).firstOrNull ?? const [];

  List<int> get stand => [...marken];
  void uebernimm(Object? v) {
    if (v is! List || v.length != felder || v.any((x) => x is! num || x < 0 || x > 2)) return;
    for (var f = 0; f < felder; f++) {
      marken[f] = haken(f) ? (v[f] as num).toInt() : leer;
    }
  }
}
