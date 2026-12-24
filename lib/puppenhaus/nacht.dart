/// Eine Nacht im Puppenhaus: Fünf Puppen gehen durch sechs Zimmer, eine nimmt etwas mit und lügt darüber.
///
/// Die Zimmer liegen in drei Stockwerken zu zweit nebeneinander:
///
///     0 1   oben
///     2 3   Mitte
///     4 5   unten
library;

/// Was jemand sagt oder was eine Spur beweist.
enum Art {
  /// „Um acht war ich in der Küche.“ `a` ist das Zimmer.
  war,

  /// „Um neun war Cora bei mir.“ `a` ist die Puppe.
  mit,

  /// „Um zehn war ich ganz allein.“
  allein,

  /// „Um zehn waren wir zu dritt.“ `a` ist die Anzahl.
  zahl,

  /// „In der Küche war ich den ganzen Abend nicht.“ `a` ist das Zimmer.
  nie,

  /// „Von neun bis zehn habe ich mich nicht vom Fleck gerührt.“
  blieb,

  /// „Um neun war Cora bei mir in der Küche.“ `a` ist die Puppe, `b` das Zimmer.
  sah,

  /// Spur: Um neun war niemand in der Küche. `a` ist das Zimmer.
  leer,

  /// Spur: Um neun waren genau drei Puppen in der Küche. `a` ist das Zimmer, `b` die Anzahl.
  tassen,

  /// Spur: Wer es war, kam geradewegs aus der Küche. `a` ist das Zimmer.
  kamAus,

  /// Spur: Wer es war, ging danach in die Küche. `a` ist das Zimmer.
  gingNach,

  /// Spur: Eine Tür ist den ganzen Abend zu. `a` ist ihre Nummer in [Haus.tueren].
  zu;

  bool get spur => index >= leer.index;
}

/// Ein Satz. [wer] ist die Puppe, die ihn sagt, oder -1 bei einer Spur.
class Satz {
  const Satz(this.wer, this.art, {this.t = 0, this.a = 0, this.b = 0});
  final int wer, t, a, b;
  final Art art;

  /// Sagt der Satz etwas über den Augenblick [zeit]? Dann kann er gelogen sein, wenn die Puppe es war.
  bool betrifft(int zeit) => switch (art) {
        Art.nie => true,
        Art.blieb => t == zeit || t + 1 == zeit,
        _ => t == zeit,
      };

  @override
  bool operator ==(Object other) => other is Satz && other.wer == wer && other.art == art && other.t == t && other.a == a && other.b == b;
  @override
  int get hashCode => Object.hash(wer, art, t, a, b);
  @override
  String toString() => '$wer:${art.name}(t$t, $a, $b)';
}

/// Wo jede Puppe zu jeder Zeit steht: `wege[puppe][zeit]`.
typedef Wege = List<List<int>>;

abstract final class Haus {
  static const zimmer = 6, zeiten = 4, meistePuppen = 6;

  /// Wo überhaupt Türen und Treppen sein können. Welche davon ein Haus hat, steht als Bitmuster in [Nacht.tueren].
  static const tueren = [(0, 1), (2, 3), (4, 5), (0, 2), (1, 3), (2, 4), (3, 5)];
  static const alleTueren = 127, alleZimmer = 63;

  /// Zu jedem Zimmer die Zimmer, die man bis zur nächsten vollen Stunde erreicht, als Bitmuster; dazu gehört es selbst.
  static List<int> nachbarn(int offen) {
    final aus = [for (var r = 0; r < zimmer; r++) 1 << r];
    for (final (i, (a, b)) in tueren.indexed) {
      if (offen >> i & 1 == 0) continue;
      aus[a] |= 1 << b;
      aus[b] |= 1 << a;
    }
    return aus;
  }
}

/// Eine fertige Nacht mit allem, was man zum Lösen braucht, und der Lösung.
class Nacht {
  const Nacht({required this.haus, required this.tueren, required this.ding, required this.ort, required this.wann, required this.saetze, required this.wege, required this.dieb, required this.zeit});

  /// Nummer des Hauses und des Dings darin, das verschwindet.
  final int haus, ding;

  /// Die Türen dieses Hauses als Bitmuster. Was heute klemmt, steht als Spur dabei.
  final int tueren;

  /// Das Zimmer, aus dem es verschwindet.
  final int ort;

  /// Die Uhrzeiten, die infrage kommen: eine, in schweren Nächten zwei.
  final List<int> wann;
  final List<Satz> saetze;

  /// Die Lösung.
  final Wege wege;
  final int dieb, zeit;

  int get puppen => wege.length;

  /// Die Türen, die heute wirklich aufgehen.
  int get offen => saetze.fold(tueren, (o, s) => s.art == Art.zu ? o & ~(1 << s.a) : o);
}

/// Stimmt der Satz, wenn alles so steht? `null`, solange noch zu wenig Puppen stehen, um es zu sagen.
bool? stimmt(Satz s, List<List<int?>> wege, {int? dieb, int? zeit}) {
  int? bei(int p, int t) => wege[p][t];
  bool? gleich(int? x, int? y) => x == null || y == null ? null : x == y;

  /// Genau [n] Puppen in [zimmer], die sprechende mitgezählt.
  bool? genau(int? zimmer, int t, int n) {
    if (zimmer == null) return null;
    var da = 0, offen = 0;
    for (final w in wege) {
      if (w[t] == null) offen++;
      if (w[t] == zimmer) da++;
    }
    if (da > n || da + offen < n) return false;
    return offen == 0 ? da == n : null;
  }

  switch (s.art) {
    case Art.war:
      return gleich(bei(s.wer, s.t), s.a);
    case Art.mit:
      return gleich(bei(s.wer, s.t), bei(s.a, s.t));
    case Art.allein:
      return genau(bei(s.wer, s.t), s.t, 1);
    case Art.zahl:
      return genau(bei(s.wer, s.t), s.t, s.a);
    case Art.nie:
      if (wege[s.wer].contains(s.a)) return false;
      return wege[s.wer].contains(null) ? null : true;
    case Art.blieb:
      return gleich(bei(s.wer, s.t), bei(s.wer, s.t + 1));
    case Art.sah:
      final ich = gleich(bei(s.wer, s.t), s.b), sie = gleich(bei(s.a, s.t), s.b);
      if (ich == false || sie == false) return false;
      return ich == null || sie == null ? null : true;
    case Art.leer:
      return genau(s.a, s.t, 0);
    case Art.tassen:
      return genau(s.a, s.t, s.b);
    case Art.kamAus:
      return dieb == null || zeit == null || zeit == 0 ? null : gleich(bei(dieb, zeit - 1), s.a);
    case Art.gingNach:
      return dieb == null || zeit == null || zeit == Haus.zeiten - 1 ? null : gleich(bei(dieb, zeit + 1), s.a);
    case Art.zu:
      final (a, b) = Haus.tueren[s.a];
      for (final w in wege) {
        for (var t = 0; t < Haus.zeiten - 1; t++) {
          if ((w[t] == a && w[t + 1] == b) || (w[t] == b && w[t + 1] == a)) return false;
        }
      }
      return null;
  }
}
