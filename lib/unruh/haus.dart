import 'package:mordakte_core/mordakte_core.dart' show Rng;

import 'werk.dart';

/// Die sechs Zimmer im Haus Unruh, je vier Schränke.
enum Zimmer { flur, kueche, stube, bibliothek, wintergarten, dachboden }

/// Womit ein Schrank gebaut wird. Die Kennung geht mit jedem Spiel übers Netz: `h1` bis `h24` im Haus, `f1` bis `f4` frei
/// nach Schwierigkeit, `t2026-12-24` der Schrank des Tages.
class Bauplan {
  const Bauplan._(this.kennung, {required this.auflage, required this.werke, required this.stufe, required this.mal, this.fehler = 3, this.seiten = Werk.values});

  final String kennung;

  /// Welche Auflage des Handbuchs dazugehört; `null` heißt bei jedem Spiel eine neue.
  final int? auflage;
  final List<Werk> werke;

  /// Von 1 bis 4.
  final int stufe;

  /// So viel länger als ein eingespieltes Paar darf es dauern.
  final double mal;

  /// Beim wievielten Fehler der Schrank zubleibt.
  final int fehler;

  /// Was im Handbuch steht. Anfangs nur, was man schon kennt.
  final List<Werk> seiten;

  /// Von 0 an, `null` außerhalb des Hauses.
  int? get nummer => kennung.startsWith('h') ? int.parse(kennung.substring(1)) - 1 : null;
  String? get tag => kennung.startsWith('t') ? kennung.substring(1) : null;
  /// Der Schrank des Tages ist überall derselbe.
  int? get saat => tag == null ? null : Rng.hashString(kennung);
  int? get frei => kennung.startsWith('f') ? int.parse(kennung.substring(1)) : null;

  static const jeZimmer = 4;
  static Zimmer zimmerVon(int nummer) => Zimmer.values[nummer ~/ jeZimmer];

  static const _s = Werk.schnuere, _z = Werk.zeichen, _p = Werk.papagei, _g = Werk.glocke, _l = Werk.maus, _a = Werk.ahnen;
  static const _k = Werk.kommode, _r = Werk.rohrpost, _m = Werk.mosaik, _h = Werk.hebel, _o = Werk.spieluhr, _w = Werk.wetterhaus;

  static const List<List<Werk>> _haus = [
    // Flur: eins nach dem anderen kennenlernen.
    [_s], [_s, _z], [_r, _s], [_z, _r, _s],
    // Küche
    [_g, _s], [_l, _z], [_g, _r, _l], [_s, _z, _g, _l],
    // Gute Stube
    [_a, _s], [_o, _g], [_p, _a], [_o, _p, _a, _r],
    // Bibliothek
    [_k, _z], [_h, _l], [_m, _p], [_k, _h, _m, _s],
    // Wintergarten
    [_w, _g, _a], [_m, _w, _o], [_h, _p, _k, _z], [_l, _w, _m, _r, _s],
    // Dachboden
    [_p, _g, _o, _h, _a], [_k, _l, _z, _w, _r], [_s, _m, _p, _a, _g], [_s, _z, _k, _p, _w, _h],
  ];

  static final List<Bauplan> haus = [
    for (final (i, w) in _haus.indexed)
      Bauplan._(
        'h${i + 1}',
        auflage: 1 + i ~/ jeZimmer,
        werke: w,
        stufe: switch (i) { < 4 => 1, < 10 => 2, < 17 => 3, _ => 4 },
        mal: 2.6 - i * 0.05,
        fehler: i < 2 * jeZimmer ? 4 : 3,
        seiten: [for (final x in Werk.values) if (_haus.take(i + 1).any((s) => s.contains(x))) x],
      ),
  ];

  static const freieStufen = 4;

  /// Ein frischer Schrank: mit jeder Stufe mehr Fächer und weniger Zeit.
  static Bauplan freier(int stufe) => Bauplan._('f$stufe', auflage: null, werke: const [], stufe: stufe, mal: const [2.4, 1.9, 1.5, 1.2][stufe - 1]);

  /// Für alle derselbe, und schon beim zweiten Fehler ist er zu.
  static Bauplan des(String tag) => Bauplan._('t$tag', auflage: null, werke: const [], stufe: 3, mal: 1.8, fehler: 2);

  static Bauplan? von(Object? kennung) {
    if (kennung is! String || kennung.isEmpty) return null;
    final rest = kennung.substring(1), n = int.tryParse(rest);
    return switch (kennung[0]) {
      'h' when n != null && n >= 1 && n <= haus.length => haus[n - 1],
      'f' when n != null && n >= 1 && n <= freieStufen => freier(n),
      't' when RegExp(r'^\d{4}-\d\d-\d\d$').hasMatch(rest) => des(rest),
      _ => null,
    };
  }

  /// So viele Fächer hat ein frischer Schrank.
  int get faecher => werke.isNotEmpty ? werke.length : const [3, 4, 5, 6][stufe - 1];
}
