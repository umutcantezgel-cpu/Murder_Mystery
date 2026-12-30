import 'dart:math' as math;
import 'dart:ui' show Offset;

import 'handgriff.dart';

/// Wie sich ein Rohr anfühlt.
enum Waerme { warm, heiss, kalt, lau }

/// Ein Stück Rohr, das irgendwo abzweigt und irgendwo endet.
class Rohr {
  const Rohr(this.id, this.waerme, this.punkte, {this.staub = true});

  final String id;
  final Waerme waerme;
  final List<Offset> punkte;

  /// Liegt der Staub noch, wie er gefallen ist? Dann war hier niemand.
  final bool staub;
}

enum Leitungsereignis { nichts, knoten, abdruck, heiss, falsch, da }

/// Mit der Hand an der Rohrleitung entlang, während man nichts sieht. Vom großen Rad geht ein warmes Rohr bis zum Gießsaal.
/// Unterwegs zweigen andere ab: zu heiß, zu kalt oder ebenso warm, aber voll Staub. Wo schon jemand war, ist der Staub
/// abgewischt, und an den Biegungen stehen Abdrücke aus Ruß.
class LeitungSpiel {
  LeitungSpiel(this.szene) {
    for (final (i, r) in netz.indexed) {
      for (var n = 0; n < r.punkte.length - 1; n++) {
        stuecke.add((a: _knoten(r.punkte[n]), b: _knoten(r.punkte[n + 1]), rohr: i));
      }
    }
    _suche();
  }

  final Map<String, Object?> szene;

  /// Quer gezeichnet, hundert breit. Hochkant liegen x und y vertauscht.
  static const start = Offset(8, 42), ziel = Offset(92, 21);
  static const netz = [
    Rohr('weg', Waerme.warm, [start, Offset(8, 30), Offset(23, 30), Offset(23, 14), Offset(41, 14), Offset(41, 27), Offset(55, 27), Offset(55, 41), Offset(71, 41), Offset(71, 21), ziel], staub: false),
    Rohr('pfeife', Waerme.heiss, [Offset(8, 30), Offset(8, 9)]),
    Rohr('wasser', Waerme.kalt, [Offset(23, 30), Offset(34, 30), Offset(34, 46)]),
    Rohr('kuehlraum', Waerme.kalt, [Offset(41, 14), Offset(61, 14), Offset(61, 5)]),
    Rohr('kontor', Waerme.lau, [Offset(55, 27), Offset(64, 27)]),
    Rohr('kessel', Waerme.heiss, [Offset(55, 41), Offset(43, 41), Offset(43, 50)]),
    Rohr('probiersaal', Waerme.warm, [Offset(71, 41), Offset(94, 41), Offset(94, 32)]),
    Rohr('dach', Waerme.heiss, [Offset(71, 21), Offset(71, 5)]),
  ];

  /// Hier hat sich jemand mit einer rußigen Hand festgehalten.
  static const abdruecke = [Offset(23, 14), Offset(41, 27), Offset(55, 41), Offset(71, 21), ziel];

  final knoten = <Offset>[];
  final stuecke = <({int a, int b, int rohr})>[];
  final _vorher = <int, int>{};

  int _knoten(Offset o) {
    final i = knoten.indexOf(o);
    if (i >= 0) return i;
    knoten.add(o);
    return knoten.length - 1;
  }

  /// Von jedem Knoten aus der nächste auf dem Weg ans Ziel. Es gibt keine Kreise, also genau einen.
  void _suche() {
    final z = knoten.indexOf(ziel), reihe = [z];
    _vorher[z] = z;
    for (var i = 0; i < reihe.length; i++) {
      for (final s in stuecke) {
        final n = s.a == reihe[i] ? s.b : (s.b == reihe[i] ? s.a : -1);
        if (n < 0 || _vorher.containsKey(n)) continue;
        _vorher[n] = reihe[i];
        reihe.add(n);
      }
    }
  }

  /// Auf welchem Stück die Hand liegt, und wie weit darauf (null bis eins).
  int stueck = 0;
  double wo = 0;
  int fehler = 0, tipps = 0;
  double hitze = 0, vorbei = 0, gelaufen = 0;
  bool geschafft = false;
  final gefunden = <Offset>{};
  final gesagt = <String>{};

  /// Alle Stücke, über die die Hand schon gefahren ist, für die Spur im Nebel.
  final besucht = <int>{};

  Offset get ort => Offset.lerp(knoten[stuecke[stueck].a], knoten[stuecke[stueck].b], wo)!;
  Rohr get rohr => netz[stuecke[stueck].rohr];

  double _lang(int s) => (knoten[stuecke[s].a] - knoten[stuecke[s].b]).distance;

  /// Wie weit die Hand schon in einem Abzweig steckt, von seinem Anfang an gemessen.
  double get tief {
    if (rohr.id == 'weg') return 0;
    var d = 0.0;
    for (var i = 0; i < stuecke.length; i++) {
      if (stuecke[i].rohr != stuecke[stueck].rohr) continue;
      if (i == stueck) return d + wo * _lang(i);
      d += _lang(i);
    }
    return d;
  }

  /// Wie es sich dort anfühlt: am Abzweig noch wie das große Rohr, ein Stück weiter deutlich anders.
  double anteil(double tief) => ((tief - 1) / 5).clamp(0.0, 1.0);

  List<({int s, double wo, Offset nach})> get _wege {
    final hier = <({int s, double wo, Offset nach})>[], k = wo < 0.001 ? stuecke[stueck].a : (wo > 0.999 ? stuecke[stueck].b : -1);
    if (k < 0) return [(s: stueck, wo: wo, nach: knoten[stuecke[stueck].a]), (s: stueck, wo: wo, nach: knoten[stuecke[stueck].b])];
    for (final (i, s) in stuecke.indexed) {
      if (s.a == k) hier.add((s: i, wo: 0, nach: knoten[s.b]));
      if (s.b == k) hier.add((s: i, wo: 1, nach: knoten[s.a]));
    }
    return hier;
  }

  /// Das nahe Ende des Stücks, wenn dort ein Rohr in Richtung [d] abgeht.
  ({int s, double wo, Offset nach})? _ecke(Offset d) {
    if (wo < 0.001 || wo > 0.999 || d.distance < 0.6) return null;
    final s = stuecke[stueck], p = ort;
    for (final k in [s.a, s.b]) {
      if ((knoten[k] - p).distance > 3.4) continue;
      for (final (i, x) in stuecke.indexed) {
        if (i == stueck || x.a != k && x.b != k) continue;
        final e = knoten[x.a == k ? x.b : x.a] - knoten[k];
        if ((e.dx * d.dx + e.dy * d.dy) / (e.distance * d.distance) > 0.7) return (s: stueck, wo: wo, nach: knoten[k]);
      }
    }
    return null;
  }

  /// Bewegt die Hand höchstens [weit] auf [hin] zu, immer am Rohr entlang. Falsch, wenn es nicht näher geht.
  (bool, Leitungsereignis) zieh(Offset hin, double weit) {
    var bewegt = false;
    var was = Leitungsereignis.nichts;
    for (var i = 0; i < 6 && weit > 0.001 && !geschafft; i++) {
      final p = ort;
      ({int s, double wo, Offset nach})? best;
      var gut = 0.06;
      for (final w in _wege) {
        final d = w.nach - p;
        if (d.distance < 0.001) continue;
        final e = d / d.distance, vor = (hin - p).dx * e.dx + (hin - p).dy * e.dy;
        if (vor > gut) {
          gut = vor;
          best = w;
        }
      }
      if (best == null) {
        // Knapp an der Biegung vorbei: Sie rutscht von selbst um die Ecke.
        final e = _ecke(hin - p);
        if (e == null) break;
        (best, gut) = (e, (e.nach - p).distance);
      }
      stueck = best.s;
      wo = best.wo;
      final rest = (best.nach - p).distance, geht = math.min(math.min(weit, gut), rest), l = _lang(stueck);
      final zumEnde = knoten[stuecke[stueck].b] == best.nach;
      wo = (wo + (zumEnde ? geht : -geht) / l).clamp(0.0, 1.0);
      if (rest - geht < 0.01) wo = zumEnde ? 1 : 0;
      weit -= geht;
      gelaufen += geht;
      besucht.add(stueck);
      bewegt = true;
      final e = _pruefe();
      if (e != Leitungsereignis.nichts) was = e;
      if (e == Leitungsereignis.da) break;
    }
    return (bewegt, was);
  }

  Leitungsereignis _pruefe() {
    final p = ort;
    for (final a in abdruecke) {
      if ((a - p).distance < 1.6 && gefunden.add(a) && a != ziel) return Leitungsereignis.abdruck;
    }
    if ((ziel - p).distance < 0.5) {
      geschafft = true;
      return Leitungsereignis.da;
    }
    if (rohr.waerme != Waerme.heiss && tief > 7 && gesagt.add(rohr.id)) {
      fehler++;
      return Leitungsereignis.falsch;
    }
    return wo < 0.001 || wo > 0.999 ? Leitungsereignis.knoten : Leitungsereignis.nichts;
  }

  /// Zu lange auf einem heißen Rohr, und die Hand zuckt zurück zum Abzweig.
  Leitungsereignis schritt(double dt) {
    if (geschafft) {
      vorbei += dt;
      return Leitungsereignis.nichts;
    }
    final h = rohr.waerme == Waerme.heiss ? anteil(tief) : 0.0;
    hitze = (hitze + (h > 0.25 ? dt * h * 2.6 : -dt * 1.6)).clamp(0.0, 1.0);
    if (hitze < 1) return Leitungsereignis.nichts;
    zurueck();
    hitze = 0;
    fehler++;
    return Leitungsereignis.heiss;
  }

  /// Zurück an den Abzweig, an dem das falsche Rohr anfängt.
  void zurueck() {
    final anfang = netz[stuecke[stueck].rohr].punkte.first;
    stueck = stuecke.indexWhere((s) => s.rohr == 0 && (knoten[s.a] == anfang || knoten[s.b] == anfang));
    wo = knoten[stuecke[stueck].a] == anfang ? 0 : 1;
  }

  /// Der nächste Knoten auf dem richtigen Weg. Mitten im Stück ist es das Ende, das näher am Ziel liegt.
  Offset get weiter {
    final s = stuecke[stueck];
    if (wo < 0.001) return knoten[_vorher[s.a]!];
    if (wo > 0.999) return knoten[_vorher[s.b]!];
    return knoten[_vorher[s.a] == s.b ? s.b : s.a];
  }

  HandgriffErgebnis get ergebnis => HandgriffErgebnis(
    geschafft: geschafft,
    guete: !geschafft
        ? 0
        : fehler == 0 && tipps == 0
        ? 3
        : fehler <= 3 && tipps <= 2
        ? 2
        : 1,
    gefunden: {if (geschafft && szene.text('id').isNotEmpty) szene.text('id')},
  );
}
