import 'dart:math' as math;

import 'handgriff.dart';

/// Büchsen durch eine alte Rohrpost schicken. Vom Hebel führt ein Rohr zur ersten
/// Weiche, jede Weiche lässt nach links oder rechts durch. Vor der ersten Büchse
/// stellt man alle, danach keine mehr: Jede Büchse stößt die Weichen, durch die sie
/// fährt, hinter sich um. Kommt eine falsch an, beginnt alles wieder, wie man es
/// gestellt hat.
class RohrpostSpiel {
  RohrpostSpiel(Map<String, Object?> szene)
    : weichen = [for (final w in szene.liste('weichen')) Weiche(w)],
      stationen = [for (final s in szene.liste('stationen')) Station(s)],
      buechsen = [for (final b in szene.liste('buechsen')) Buechse(b)] {
    anfang = [for (final w in weichen) w.steht];
    gestellt = [...anfang];
    jetzt = [...anfang];
  }

  final List<Weiche> weichen;
  final List<Station> stationen;
  final List<Buechse> buechsen;

  /// Wie die Weichen am Anfang stehen, wie man sie gestellt hat und wie sie gerade
  /// stehen: 0 links, 1 rechts.
  late final List<int> anfang;
  late List<int> gestellt, jetzt;

  /// Wo die Büchsen gelandet sind, die schon unterwegs waren.
  final List<String> angekommen = [];

  int _nr(String id) => weichen.indexWhere((w) => w.id == id);
  Station station(String id) => stationen.firstWhere((s) => s.id == id);

  /// Darf man gerade stellen?
  bool get offen => angekommen.isEmpty;
  bool get fertig => angekommen.length == buechsen.length;
  Buechse? get naechste => fertig ? null : buechsen[angekommen.length];

  void stelle(int i) {
    if (!offen || weichen[i].klemmt) return;
    gestellt[i] = 1 - gestellt[i];
    jetzt = [...gestellt];
  }

  /// Der Weg der nächsten Büchse: durch welche Weichen, auf welcher Seite hinaus, und wohin.
  ({List<(int, int)> weg, String ziel}) fahrt([List<int>? stand]) {
    final s = stand ?? jetzt, weg = <(int, int)>[];
    var i = 0;
    while (true) {
      weg.add((i, s[i]));
      final hin = weichen[i].nach(s[i]), n = _nr(hin);
      if (n < 0) return (weg: weg, ziel: hin);
      i = n;
    }
  }

  /// Die Büchse ist da: Hinter ihr ist alles umgestoßen. Wahr, wenn sie richtig ist.
  bool kommtAn() {
    final f = fahrt(), b = naechste!;
    for (final (i, _) in f.weg) {
      if (!weichen[i].klemmt) jetzt[i] = 1 - jetzt[i];
    }
    angekommen.add(f.ziel);
    return f.ziel == b.nach;
  }

  /// Wieder so, wie man es gestellt hat.
  void zurueck() {
    angekommen.clear();
    jetzt = [...gestellt];
  }

  void vonVorn() {
    gestellt = [...anfang];
    zurueck();
  }

  /// Wo alle Büchsen landen, wenn man die Weichen so stellt.
  List<String> probe(List<int> stand) {
    final s = [...stand];
    return [
      for (var k = 0; k < buechsen.length; k++)
        () {
          final f = fahrt(s);
          for (final (i, _) in f.weg) {
            if (!weichen[i].klemmt) s[i] = 1 - s[i];
          }
          return f.ziel;
        }(),
    ];
  }

  bool _passt(List<int> stand) {
    final p = probe(stand);
    return [for (final (k, b) in buechsen.indexed) p[k] == b.nach].every((x) => x);
  }

  bool get stimmt => _passt(gestellt);

  /// Alle Stellungen, bei denen jede Büchse ankommt, wo sie hinsoll.
  late final List<List<int>> loesungen = [
    for (final s in _alle()) if (_passt(s)) s,
  ];

  Iterable<List<int>> _alle() sync* {
    final frei = [for (final (i, w) in weichen.indexed) if (!w.klemmt) i];
    for (var z = 0; z < 1 << frei.length; z++) {
      final s = [...anfang];
      for (final (k, i) in frei.indexed) {
        s[i] = z >> k & 1;
      }
      yield s;
    }
  }

  /// Stellt eine Weiche so, wie die nächstliegende Lösung sie braucht. `null`, wenn alle stimmen.
  int? hilf() {
    if (loesungen.isEmpty) return null;
    int fern(List<int> l) => [for (final (i, x) in l.indexed) if (x != gestellt[i]) i].length;
    final gut = loesungen.reduce((a, b) => fern(b) < fern(a) ? b : a), i = [for (var k = 0; k < gut.length; k++) k].where((k) => gut[k] != gestellt[k]).firstOrNull;
    if (i == null) return null;
    zurueck();
    stelle(i);
    return i;
  }

  List<int> get stand => [...gestellt];
  void uebernimm(Object? v) {
    if (v is! List || v.length != weichen.length || v.any((x) => x is! num || x < 0 || x > 1)) return;
    gestellt = [for (final (i, w) in weichen.indexed) w.klemmt ? w.steht : (v[i] as num).toInt()];
    zurueck();
  }
}

/// Ein Punkt der Wand in Hundertsteln, `y` zählt von oben.
typedef Punkt = (double, double);

List<Punkt> _punkte(Object? v) => [
  for (final p in v is List ? v : const [])
    if (p case [final num x, final num y]) (x.toDouble(), y.toDouble()),
];

class Weiche {
  Weiche(Map<String, Object?> d)
    : id = d.text('id'),
      ort = (d.zahl('x'), d.zahl('y')),
      links = d.text('links'),
      rechts = d.text('rechts'),
      linksUeber = _punkte(d['links_ueber']),
      rechtsUeber = _punkte(d['rechts_ueber']),
      klemmt = d.ja('klemmt'),
      steht = d.text('steht') == 'rechts' ? 1 : 0;

  final String id, links, rechts;
  final Punkt ort;

  /// Knicke, über die das Rohr geht. Ohne sie läuft es quer und dann hinauf.
  final List<Punkt> linksUeber, rechtsUeber;

  /// Festgerostet: Sie lässt sich nicht stellen, und auch keine Büchse stößt sie um.
  final bool klemmt;
  final int steht;

  String nach(int seite) => seite == 0 ? links : rechts;
  List<Punkt> ueber(int seite) => seite == 0 ? linksUeber : rechtsUeber;
}

class Station {
  Station(Map<String, Object?> d) : id = d.text('id'), name = d.text('name'), ort = (d.zahl('x'), d.zahl('y')), still = d.ja('still');

  final String id, name;
  final Punkt ort;

  /// Stillgelegt und ohne Schild, bis eine Büchse dort landet.
  final bool still;
}

class Buechse {
  Buechse(Map<String, Object?> d) : nach = d.text('nach'), name = d.text('name'), text = d.text('text'), offen = d.ja('offen');

  final String nach, name, text;

  /// Niemand weiß, wo sie ankommt. Das findet man erst heraus.
  final bool offen;
}

/// Der Weg eines Rohrs von [von] nach [hin]: quer, dann hinauf, oder über die Knicke.
List<Punkt> rohrweg(Punkt von, Punkt hin, List<Punkt> ueber) => [
  von,
  if (ueber.isEmpty) (hin.$1, von.$2) else ...ueber,
  hin,
];

/// Wie lang ein Rohr ist, in Hundertsteln.
double rohrlaenge(List<Punkt> p) => [for (var i = 1; i < p.length; i++) math.sqrt(math.pow(p[i].$1 - p[i - 1].$1, 2) + math.pow(p[i].$2 - p[i - 1].$2, 2))].fold(0, (a, b) => a + b);
