import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'handgriff.dart';

/// Was an einer Puppe hängt und sie schief zieht: ein Säbel, eine Laterne, Stiefel. Es steht, wo es wiegt.
enum Schwimmlast {
  saebel(-6.6, 3.2, 25),
  laterne(7.4, 2.4, 21),
  stiefel(0, 11.6, 24),
  eimer(-7.4, 4.4, 34),
  fernrohr(6.6, -1.6, 16),
  orden(2.6, -1.2, 14);

  const Schwimmlast(this.x, this.y, this.schwer);

  final double x, y, schwer;
}

/// Eine Puppe mit Weste: wie sie aussieht, was sie trägt, wie viele Korken im Korb liegen.
class Schwimmer {
  Schwimmer(Map<String, Object?> d)
    : art = d.text('art', 'kartoffel'),
      name = d.text('name'),
      text = d.text('text'),
      gut = d.text('gut'),
      korken = d.zahl('korken', 4).round(),
      lasten = [for (final l in (d['lasten'] as List?) ?? const []) ?Schwimmlast.values.asNameMap()['$l']];

  final String art, name;

  /// Was man über sie weiß, und was dasteht, wenn sie schwimmt.
  final String text, gut;
  final int korken;
  final List<Schwimmlast> lasten;
}

enum Schwimmphase { packen, senkt, schwimmt, ergebnis, hebt }

/// Wie es ausgeht: aufrecht mit der Nase über dem Wasser, oder eben nicht.
enum Schwimmlage { gut, schief, tief, sinkt }

enum Schwimmding { korken, heraus, leer, platsch, blase, gut, schlecht, oben, naechster, geschafft }

/// Eine Kugel in der Puppe: wo sie sitzt, wie groß sie ist, wie viel Wasser sie verdrängt und was sie wiegt.
typedef _Kugel = ({double x, double y, double r, double voll, double schwer});

/// Der Leib im Wasser. Höhe [y] ist die Mitte der Puppe über (negativ) oder unter dem Wasserspiegel, [w] die Neigung.
class Schwimmkoerper {
  Schwimmkoerper(Schwimmer s, Set<int> korken)
    : _teile = [
        ..._leib,
        for (final l in s.lasten) (x: l.x, y: l.y, r: 1.4, voll: 3, schwer: l.schwer + 3),
        for (final k in korken) (x: taschen[k].$1, y: taschen[k].$2, r: 1.9, voll: 40, schwer: 7),
      ];

  /// Sechs Taschen: Schulter, Brust und Gürtel, links und rechts.
  static const taschen = [(-4.6, -4.4), (4.6, -4.4), (-5.4, 0.2), (5.4, 0.2), (-4.6, 4.8), (4.6, 4.8)];

  /// In den Füßen steckt Sand. Darum steht sie aufrecht, solange die Korken oben sitzen und die schwere Seite einen mehr hat.
  static const _leib = <_Kugel>[
    (x: 0, y: -10, r: 4.2, voll: 60, schwer: 42),
    (x: 0, y: -2.6, r: 4.6, voll: 84, schwer: 62),
    (x: 0, y: 3.6, r: 4.6, voll: 80, schwer: 76),
    (x: -2, y: 9.8, r: 2.4, voll: 26, schwer: 54),
    (x: 2, y: 9.8, r: 2.4, voll: 26, schwer: 54),
  ];

  /// Die Nase sitzt mitten im Gesicht. So tief ist das Becken.
  static const nase = -9.4, grund = 17.5, zug = 34.0;

  final List<_Kugel> _teile;
  double y = -13, w = kippt, vy = 9, vw = 0;

  /// Ein kleiner Schubs beim Hineinlassen: Was nur auf der Kippe steht, soll auch kippen.
  static double kippt = 0.07;

  /// Kein Zipfel schaut mehr heraus, und es geht weiter hinunter.
  bool _unter = false;

  /// Der Schwerpunkt, um den sie sich dreht.
  double get mx => _mx;
  double get my => _my;

  late final double _masse = _teile.fold(0, (a, t) => a + t.schwer), _mx = _teile.fold(0.0, (a, t) => a + t.schwer * t.x) / _masse, _my = _teile.fold(0.0, (a, t) => a + t.schwer * t.y) / _masse;
  late final double _voll = _teile.fold(0.0, (a, t) => a + t.voll);
  late final double _traege = _teile.fold(0.0, (a, t) => a + t.schwer * (math.pow(t.x - _mx, 2) + math.pow(t.y - _my, 2) + t.r * t.r));

  void schritt(double dt) {
    final c = math.cos(w), s = math.sin(w);
    var f = _masse * zug, m = 0.0, nass = 0.0;
    for (final t in _teile) {
      final dx = t.x - _mx, dy = t.y - _my, tiefe = y + (t.x * s + t.y * c);
      // Wie viel von der Kugel im Wasser steckt.
      final h = ((tiefe + t.r) / (2 * t.r)).clamp(0.0, 1.0), unter = h * h * (3 - 2 * h), auf = t.voll * unter * zug;
      f -= auf;
      m -= auf * (dx * c - dy * s);
      nass += unter * t.voll;
    }
    // Ist sie erst ganz unter Wasser, saugt sich der Stoff voll, und es geht schnell.
    _unter = f > 0 && nass > _voll * 0.98;
    if (_unter) f *= 7;
    final brems = 0.6 + nass / 170;
    vy += (f / _masse - vy * brems) * dt;
    vw += (m / _traege - vw * (0.4 + nass / 300)) * dt;
    y += vy * dt;
    w += vw * dt;
    if (y > grund) {
      y = grund;
      vy = vy > 1 ? -vy * 0.15 : 0;
    }
  }

  bool get ruhig => vy.abs() < 0.2 && vw.abs() < 0.02;

  Schwimmlage get lage {
    if (_unter || y > grund - 1.5) return Schwimmlage.sinkt;
    final a = math.atan2(math.sin(w), math.cos(w)).abs();
    if (a > 0.13) return Schwimmlage.schief;
    return y + nase * math.cos(w) > 0 ? Schwimmlage.tief : Schwimmlage.gut;
  }

  /// Rechnet zu Ende, wie es ausgeht.
  static Schwimmlage probe(Schwimmer s, Set<int> korken) {
    final k = Schwimmkoerper(s, korken);
    for (var i = 0; i < 2000 && (i < 240 || !k.ruhig); i++) {
      k.schritt(1 / 100);
    }
    return k.lage;
  }
}

/// Puppen in Westen stecken und ins Wasser lassen, bis jede aufrecht schwimmt und die Nase draußen hat.
class SchwimmprobeSpiel extends ChangeNotifier {
  SchwimmprobeSpiel(this.szene) : schwimmer = [for (final p in szene.liste('puppen')) Schwimmer(p)];

  final Map<String, Object?> szene;
  final List<Schwimmer> schwimmer;

  int stand = 0, fehler = 0, tipps = 0;
  Schwimmphase phase = Schwimmphase.packen;

  /// In welchen Taschen gerade Korken stecken.
  final korken = <int>{};
  Schwimmkoerper? koerper;
  Schwimmlage? lage;

  /// Wohin der Tipp zeigt.
  int? glimmt;
  double seit = 0, _ruht = 0;
  bool _nass = false;
  final _faellig = <Schwimmding>[];

  Schwimmer get puppe => schwimmer[math.min(stand, schwimmer.length - 1)];
  int get uebrig => puppe.korken - korken.length;
  bool get geschafft => stand >= schwimmer.length;
  bool get fertig => geschafft && seit > 1;

  static const senkzeit = 0.9, hebezeit = 0.8;

  /// Einen Korken in die Tasche stecken oder wieder herausnehmen.
  bool stecke(int i) {
    if (phase == Schwimmphase.ergebnis && lage != Schwimmlage.gut) hebe();
    if (phase != Schwimmphase.packen && phase != Schwimmphase.hebt || geschafft || lage == Schwimmlage.gut) return false;
    if (korken.remove(i)) {
      _faellig.add(Schwimmding.heraus);
    } else if (uebrig > 0) {
      korken.add(i);
      _faellig.add(Schwimmding.korken);
    } else {
      _faellig.add(Schwimmding.leer);
      notifyListeners();
      return false;
    }
    if (glimmt == i) glimmt = null;
    notifyListeners();
    return true;
  }

  /// Einen Korken von einer Tasche in die andere tragen.
  void trage(int von, int nach) {
    if (von == nach || !korken.contains(von) || korken.contains(nach)) return;
    korken
      ..remove(von)
      ..add(nach);
    if (glimmt == nach || glimmt == von) glimmt = null;
    _faellig.add(Schwimmding.korken);
    notifyListeners();
  }

  /// Die Kurbel: hinunter, oder wieder herauf.
  void kurbele() {
    if (geschafft) return;
    if (phase == Schwimmphase.packen) {
      phase = Schwimmphase.senkt;
      seit = 0;
      lage = null;
    } else if (phase == Schwimmphase.ergebnis) {
      hebe();
    }
    notifyListeners();
  }

  void hebe() {
    if (phase != Schwimmphase.ergebnis) return;
    phase = Schwimmphase.hebt;
    seit = 0;
    notifyListeners();
  }

  /// Alle Verteilungen, bei denen die Puppe schwimmt.
  static List<Set<int>> loesungen(Schwimmer s) => [
    for (var m = 0; m < 64; m++)
      if ({for (var i = 0; i < 6; i++) if (m & (1 << i) != 0) i} case final k when k.length <= s.korken && Schwimmkoerper.probe(s, k) == Schwimmlage.gut) k,
  ];
  late final _gut = <int, List<Set<int>>>{};

  /// Zeigt auf eine Tasche, die sich ändern muss: erst dorthin, wo einer zu viel ist.
  void tipp() {
    if (geschafft) return;
    if (phase == Schwimmphase.ergebnis) hebe();
    tipps++;
    final alle = _gut[stand] ??= loesungen(puppe);
    if (alle.isEmpty) return;
    int fern(Set<int> k) => k.difference(korken).length + korken.difference(k).length;
    final ziel = alle.reduce((a, b) => fern(b) < fern(a) ? b : a);
    glimmt = korken.difference(ziel).firstOrNull ?? ziel.difference(korken).firstOrNull;
    notifyListeners();
  }

  List<Schwimmding> schritt(double dt) {
    seit += dt;
    switch (phase) {
      case Schwimmphase.senkt:
        if (seit >= senkzeit) {
          phase = Schwimmphase.schwimmt;
          koerper = Schwimmkoerper(puppe, {...korken});
          seit = _ruht = 0;
          _nass = false;
        }
      case Schwimmphase.schwimmt:
        final k = koerper!;
        for (var i = 0; i < 4; i++) {
          k.schritt(dt.clamp(0.0, 0.05) / 4);
        }
        if (!_nass && k.y > -9) {
          _nass = true;
          _faellig.add(Schwimmding.platsch);
        }
        _ruht = k.ruhig ? _ruht + dt : 0;
        if (_ruht > 0.5 && seit > 1.6 || seit > 8) {
          lage = k.lage;
          phase = Schwimmphase.ergebnis;
          seit = 0;
          if (lage != Schwimmlage.gut) fehler++;
          _faellig.add(lage == Schwimmlage.gut ? Schwimmding.gut : Schwimmding.schlecht);
          if (lage == Schwimmlage.sinkt) _faellig.add(Schwimmding.blase);
        }
      case Schwimmphase.ergebnis:
        for (var i = 0; i < 4; i++) {
          koerper!.schritt(dt.clamp(0.0, 0.05) / 4);
        }
        if (lage == Schwimmlage.gut && seit > 3.4) hebe();
      case Schwimmphase.hebt:
        if (seit >= hebezeit) {
          phase = Schwimmphase.packen;
          koerper = null;
          seit = 0;
          _faellig.add(Schwimmding.oben);
          if (lage == Schwimmlage.gut) {
            stand++;
            korken.clear();
            glimmt = null;
            _faellig.add(geschafft ? Schwimmding.geschafft : Schwimmding.naechster);
          }
          lage = null;
        }
      case Schwimmphase.packen:
        break;
    }
    notifyListeners();
    if (_faellig.isEmpty) return const [];
    final aus = [..._faellig];
    _faellig.clear();
    return aus;
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(geschafft: true, guete: tipps == 0 && fehler <= schwimmer.length + 1 ? 3 : (tipps < 3 ? 2 : 1));
}
