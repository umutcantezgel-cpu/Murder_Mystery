/// Was sich über einen Tisch sagen lässt. Alles hängt nur daran, wer blind mitfährt und wer etwas Falsches sagt, beides als
/// Bitmaske über die Plätze. So lassen sich beim Auslosen Tausende Möglichkeiten durchrechnen.
enum Satzart {
  /// Unter diesen Plätzen sind es genau so viele.
  zahl,

  /// Unter diesen Plätzen sind es mindestens so viele.
  mindestens,

  /// Unter diesen Plätzen ist es eine gerade Zahl (`zahl` 0) oder eine ungerade (1).
  gerade,

  /// Bis zum nächsten blinden Passagier sind es so viele Plätze, egal in welche Richtung.
  abstand,

  /// Dasselbe, aber nur rechts herum gezählt.
  abstandRechts,

  /// Von hier aus sitzt der nächste links herum näher (-1), rechts herum (1), oder beide gleich weit (0).
  richtung,

  /// Unter `plaetze` sitzen mehr als unter `gegen` (1), weniger (-1) oder gleich viele (0).
  vergleich,

  /// Zwei blinde Passagiere sitzen nebeneinander (1) oder eben nicht (0).
  paar,

  /// Beide Plätze sind gleich (1), also beide blind oder beide nicht, oder verschieden (0).
  gleich,

  /// Wenn der erste blind mitfährt, dann auch der zweite.
  wenn,

  /// So viele von ihnen sagen etwas Falsches, ob blind oder nicht.
  falsche,

  /// Nichts, was weiterhilft.
  stumm,
}

/// Woran man die Leute am Tisch erkennt, auch auf einem kleinen Bild.
enum Merkmal { hut, brille, bart, rot, grau }

int bits(int m) {
  var n = 0;
  for (; m != 0; m &= m - 1) {
    n++;
  }
  return n;
}

int maske(Iterable<int> plaetze) => plaetze.fold(0, (m, p) => m | 1 << p);

class Aussage {
  const Aussage(this.art, this.wer, {this.plaetze = const [], this.gegen = const [], this.zahl = 0, this.merkmal});
  final Satzart art;

  /// Der Platz, von dem aus gezählt wird.
  final int wer;
  final List<int> plaetze, gegen;
  final int zahl;

  /// Nur für die Worte: wonach die Leute in [plaetze] ausgesucht sind.
  final Merkmal? merkmal;

  /// So viele Plätze sind es von [wer] in Schritten von [schritt] bis zum nächsten ohne Karte, null, wenn da keiner ist.
  static int naechster(int wer, int schritt, int blind, int n) {
    for (var d = 1; d < n; d++) {
      if (blind >> ((wer + schritt * d) % n) & 1 == 1) return d;
    }
    return 0;
  }

  /// Stimmt der Satz, wenn die Plätze in [blind] blind mitfahren und die in [falsch] etwas Falsches sagen?
  bool gilt(int blind, int falsch, int n) => switch (art) {
    Satzart.zahl => bits(blind & maske(plaetze)) == zahl,
    Satzart.mindestens => bits(blind & maske(plaetze)) >= zahl,
    Satzart.gerade => bits(blind & maske(plaetze)).isOdd == (zahl == 1),
    Satzart.abstand => _nah(blind, n) == zahl,
    Satzart.abstandRechts => naechster(wer, 1, blind, n) == zahl,
    Satzart.richtung => naechster(wer, n - 1, blind, n).compareTo(naechster(wer, 1, blind, n)) == zahl,
    Satzart.vergleich => bits(blind & maske(plaetze)).compareTo(bits(blind & maske(gegen))) == zahl,
    Satzart.paar => (blind & (blind << 1 | blind >> (n - 1)) & ((1 << n) - 1) != 0) == (zahl == 1),
    Satzart.gleich => ((blind >> plaetze[0] ^ blind >> plaetze[1]) & 1 == 0) == (zahl == 1),
    Satzart.wenn => blind >> plaetze[0] & 1 == 0 || blind >> plaetze[1] & 1 == 1,
    Satzart.falsche => bits(falsch & maske(plaetze)) == zahl,
    Satzart.stumm => true,
  };

  int _nah(int blind, int n) {
    final r = naechster(wer, 1, blind, n), l = naechster(wer, n - 1, blind, n);
    return r < l ? r : l;
  }

  /// Dieselbe Prüfung für viele Stände: Die Masken sind schon ausgerechnet.
  bool Function(int blind, int falsch) pruefer(int n) {
    final m = maske(plaetze), g = maske(gegen);
    return switch (art) {
      Satzart.zahl => (b, _) => bits(b & m) == zahl,
      Satzart.mindestens => (b, _) => bits(b & m) >= zahl,
      Satzart.gerade => (b, _) => bits(b & m).isOdd == (zahl == 1),
      Satzart.vergleich => (b, _) => bits(b & m).compareTo(bits(b & g)) == zahl,
      Satzart.falsche => (_, f) => bits(f & m) == zahl,
      _ => (b, f) => gilt(b, f, n),
    };
  }

  /// Alle Plätze, um die es in dem Satz geht.
  List<int> betrifft(int n) => switch (art) {
    Satzart.abstand => zahl == 0 ? const [] : {(wer + zahl) % n, (wer - zahl + n) % n}.toList(),
    Satzart.abstandRechts => zahl == 0 ? const [] : [(wer + zahl) % n],
    Satzart.vergleich => [...plaetze, ...gegen],
    _ => plaetze,
  };

  Map<String, Object?> toJson() => {'a': art.index, 'w': wer, if (plaetze.isNotEmpty) 'p': plaetze, if (gegen.isNotEmpty) 'g': gegen, 'z': zahl, if (merkmal case final m?) 'm': m.name};
  factory Aussage.aus(Map j) => Aussage(Satzart.values[j['a'] as int], j['w'] as int, plaetze: [...?(j['p'] as List?)?.cast<int>()], gegen: [...?(j['g'] as List?)?.cast<int>()], zahl: j['z'] as int, merkmal: j['m'] == null ? null : Merkmal.values.byName(j['m'] as String));
}
