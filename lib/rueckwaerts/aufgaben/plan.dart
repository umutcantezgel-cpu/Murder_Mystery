import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Eine Person geht im Stockdunkeln durch ein fremdes Zimmer, die andere hat den Plan mit allen knarrenden Dielen, sieht
/// darauf aber niemanden gehen.
///
/// Züge: `geh x y` für einen Schritt in eine Richtung.
class Plan extends Aufgabe {
  Plan(super.saat, super.stufe) {
    for (var versuch = 0;; versuch++) {
      if (_lege(wuerfel(versuch))) break;
    }
    ort = start;
  }

  static const breit = 5;
  late final int hoch = math.min(7, 5 + stufe);
  final Map<(int, int), Moebel> moebel = {};
  final Set<(int, int)> knarrt = {};
  (int, int) start = (0, 0), ziel = (0, 0), ort = (0, 0);
  int schritte = 0;

  /// Die Dielen, die schon geknarrt haben, die letzte zuletzt.
  final List<(int, int)> geknarrt = [];

  bool _lege(math.Random z) {
    moebel.clear();
    knarrt.clear();
    start = (z.nextInt(breit), hoch - 1);
    ziel = (z.nextInt(breit), 0);
    final frei = [for (var y = 0; y < hoch; y++) for (var x = 0; x < breit; x++) if ((x, y) != start && (x, y) != ziel) (x, y)]..shuffle(z);
    final arten = [...Moebel.values, ...Moebel.values]..shuffle(z);
    for (var i = 0; i < 6 + stufe; i++) {
      moebel[frei[i]] = arten[i];
    }
    knarrt.addAll(frei.skip(6 + stufe).take(5 + stufe + (hoch - 5) * 2));
    final w = wegVon(start);
    return w != null && w.length >= hoch + 3;
  }

  bool begehbar((int, int) o) => o.$1 >= 0 && o.$1 < breit && o.$2 >= 0 && o.$2 < hoch && !moebel.containsKey(o);

  /// Der kürzeste leise Weg zum Ziel, ohne das Feld, auf dem man steht.
  List<(int, int)>? wegVon((int, int) von) {
    final her = <(int, int), (int, int)>{von: von}, reihe = [von];
    for (var i = 0; i < reihe.length; i++) {
      final o = reihe[i];
      if (o == ziel) {
        final weg = <(int, int)>[];
        for (var p = o; p != von; p = her[p]!) {
          weg.insert(0, p);
        }
        return weg;
      }
      for (final (dx, dy) in const [(0, -1), (1, 0), (-1, 0), (0, 1)]) {
        final n = (o.$1 + dx, o.$2 + dy);
        if (begehbar(n) && !knarrt.contains(n) && !her.containsKey(n)) {
          her[n] = o;
          reihe.add(n);
        }
      }
    }
    return null;
  }

  /// Möbel direkt neben einem Feld.
  Map<(int, int), Moebel> neben((int, int) o) => {
    for (final (dx, dy) in const [(0, -1), (1, 0), (0, 1), (-1, 0)])
      (dx, dy): ?moebel[(o.$1 + dx, o.$2 + dy)],
  };

  @override
  bool get fertig => ort == ziel;
  @override
  double get anteil => fertig ? 1 : klemm((start.$2 - ort.$2) / hoch, 0, 0.9);
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) { ['geh', final int x, final int y] => !fertig && rolle == 1 && x.abs() + y.abs() == 1 && begehbar((ort.$1 + x, ort.$2 + y)), _ => false };
  @override
  int tu(int rolle, List<Object?> was) {
    ort = (ort.$1 + (was[1]! as int), ort.$2 + (was[2]! as int));
    schritte++;
    if (!knarrt.contains(ort)) return 0;
    geknarrt.add(ort);
    return 1;
  }
}

class PlanPosten extends Posten {
  PlanPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Plan aufgabe;

  bool get geht => rolle == 1;
  late Offset _figur = _mitte(aufgabe.ort);
  int _schritte = 0, _geknarrt = 0;
  double _knarz = 9, _stoss = 9;
  (int, int) _wohin = (0, 0);

  double get _feld => math.min(74, 384 / aufgabe.hoch);
  Rect get _raum => Rect.fromCenter(center: const Offset(200, 200), width: _feld * Plan.breit, height: _feld * aufgabe.hoch);
  Offset _mitte((int, int) o) => _raum.topLeft + Offset((o.$1 + 0.5) * _feld, (o.$2 + 0.5) * _feld);

  @override
  List<String> get rufe => geht ? ['wohin', for (final m in aufgabe.neben(aufgabe.ort).values.toSet()) 'm_${m.name}'] : const ['links', 'rechts', 'hoch', 'runter', 'halt', 'wo'];

  @override
  void tick(double dt) {
    _knarz += dt;
    _stoss += dt;
    _figur += (_mitte(aufgabe.ort) - _figur) * klemm(dt * 9);
    if (aufgabe.schritte != _schritte) {
      _schritte = aufgabe.schritte;
      if (aufgabe.geknarrt.length != _geknarrt) {
        _geknarrt = aufgabe.geknarrt.length;
        _knarz = 0;
        funk.klang('knarz', 0.9);
      } else if (geht) {
        funk.klang('schritt', 0.5);
      }
    }
  }

  @override
  void druck(Offset? wo) {
    if (!geht || wo == null) return;
    final d = wo - _mitte(aufgabe.ort);
    if (d.distance < _feld * 0.3) return;
    d.dx.abs() > d.dy.abs() ? geh(d.dx.sign.toInt(), 0) : geh(0, d.dy.sign.toInt());
  }

  @override
  void wisch(Seite s) {
    if (geht) geh(s.x.round(), s.y.round());
  }

  void geh(int x, int y) {
    final was = ['geh', x, y];
    if (aufgabe.darf(rolle, was)) return funk.tu(was);
    _stoss = 0;
    _wohin = (x, y);
    funk.klang('stoss', 0.5);
  }

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    if (geht) {
      c.kasten(ganz, const Color(0xFF070A1C));
      return;
    }
    // Der Plan: eine Blaupause, wie Oma sie gezeichnet hat.
    c.kasten(ganz, const Color(0xFF2A4C8C));
    for (var x = (ganz.left / 20).floor() * 20.0; x < ganz.right; x += 20) {
      c.strich(Offset(x, ganz.top), Offset(x, ganz.bottom), 0.8, const Color(0xFF3C62A8));
    }
    for (var y = (ganz.top / 20).floor() * 20.0; y < ganz.bottom; y += 20) {
      c.strich(Offset(ganz.left, y), Offset(ganz.right, y), 0.8, const Color(0xFF3C62A8));
    }
    final a = aufgabe, r = _raum;
    for (var y = 0; y < a.hoch; y++) {
      for (var x = 0; x < Plan.breit; x++) {
        c.drawRect(Rect.fromCenter(center: _mitte((x, y)), width: _feld, height: _feld), stift(const Color(0x88DCE9FF), 1.4));
      }
    }
    c.drawRect(r.inflate(5), stift(const Color(0xFFDCE9FF), 6));
    for (final MapEntry(key: o, value: m) in a.moebel.entries) {
      maleMoebel(c, m, _mitte(o), _feld / 74, const Color(0xFF8FB4F0));
    }
    for (final o in a.knarrt) {
      final m = _mitte(o), g = _feld / 74;
      c.kasten(Rect.fromCenter(center: m, width: _feld - 8, height: _feld - 8), const Color(0x33FF8A70), 6);
      c.zug(Path()..addPolygon([for (var i = 0; i < 6; i++) m + Offset((i * 9 - 22.5) * g, (i.isEven ? -9 : 9) * g)], false), 5 * g, const Color(0xFFFF9C86));
    }
    // Wo es losgeht, und wohin es soll.
    c.um(_mitte(a.start), 0, gross: _feld / 74, () => pfeil(c, Offset.zero, -math.pi / 2, 0.8, Nacht.lampe));
    final z = _mitte(a.ziel), k = 15 * _feld / 74;
    c.strich(z - Offset(k, k), z + Offset(k, k), 8, Nacht.gruen);
    c.strich(z + Offset(-k, k), z + Offset(k, -k), 8, Nacht.gruen);
  }

  @override
  void male(Canvas c, Rect ganz) {
    final a = aufgabe;
    if (!geht) {
      if (_knarz < 2.2 && a.geknarrt.isNotEmpty) {
        final o = _mitte(a.geknarrt.last);
        for (var i = 0; i < 3; i++) {
          final w = (_knarz * 1.1 + i * 0.33) % 1;
          c.drawCircle(o, 10 + w * _feld, stift(Bunt.weiss.withValues(alpha: (1 - w) * klemm(2.2 - _knarz)), 5));
        }
      }
      return;
    }
    // Nur das eigene Feld und die Nachbarn sind zu ahnen.
    final o = a.ort, licht = _figur;
    c.schein(licht, _feld * 2.1, const Color(0x55FFE08A));
    for (final (dx, dy) in const [(0, 0), (0, -1), (1, 0), (0, 1), (-1, 0)]) {
      final n = (o.$1 + dx, o.$2 + dy), drin = n.$1 >= 0 && n.$1 < Plan.breit && n.$2 >= 0 && n.$2 < a.hoch;
      final r = Rect.fromCenter(center: _mitte(n), width: _feld - 5, height: _feld - 5);
      if (!drin) {
        // Eine Wand.
        c.kasten(r.deflate(6), const Color(0xFF1A2148), 3);
        for (var i = -1; i <= 1; i++) {
          c.strich(r.center + Offset(-18, i * 13.0), r.center + Offset(18, i * 13.0), 2.4, const Color(0xFF34427F));
        }
        continue;
      }
      c.kasten(r, dx == 0 && dy == 0 ? const Color(0xFF7A5A3C) : const Color(0xFF3E3040), 5);
      for (var i = 1; i < 4; i++) {
        c.strich(Offset(r.left + 3, r.top + r.height * i / 4), Offset(r.right - 3, r.top + r.height * i / 4), 1.4, const Color(0x66000000));
      }
      if (a.geknarrt.contains(n)) c.zug(Path()..addPolygon([for (var i = 0; i < 5; i++) r.center + Offset(i * 9 - 18.0, i.isEven ? -7 : 7)], false), 3.4, const Color(0xAAFF8A70));
      if (a.moebel[n] case final m?) maleMoebel(c, m, _mitte(n), _feld / 80, const Color(0xFFB08A5E));
      if (n == a.ziel) {
        final z = _mitte(n);
        c.strich(z - const Offset(15, 15), z + const Offset(15, 15), 8, Nacht.gruen);
        c.strich(z + const Offset(-15, 15), z + const Offset(15, -15), 8, Nacht.gruen);
      } else if ((dx != 0 || dy != 0) && !a.moebel.containsKey(n)) {
        pfeil(c, _mitte(n), Offset(dx.toDouble(), dy.toDouble()).direction, 0.42, const Color(0x77FFD873));
      }
    }
    // Zwei Socken von oben: Schuhe wären zu laut.
    final stoss = _stoss < 0.25 ? math.sin(_stoss * 4 * math.pi) * 9 : 0.0, auf = _figur + Offset(_wohin.$1 * stoss, _wohin.$2 * stoss), lauf = (_mitte(o) - _figur).distance;
    for (final s in const [-1.0, 1.0]) {
      final heb = lauf > 4 ? math.sin(t * 16) * 6 * s : 0.0;
      c.block(Rect.fromCenter(center: auf + Offset(s * 11, heb), width: 17, height: 34), Nacht.rot, rund: 9);
      c.kasten(Rect.fromCenter(center: auf + Offset(s * 11, heb + 9), width: 17, height: 5), Nacht.papier);
      c.kasten(Rect.fromCenter(center: auf + Offset(s * 11, heb + 1), width: 17, height: 5), Nacht.papier);
    }
    if (_knarz < 0.8) {
      for (var i = 0; i < 2; i++) {
        c.drawCircle(licht, 26 + (_knarz + i * 0.2) * 90, stift(Nacht.rot.withValues(alpha: klemm(1 - _knarz / 0.8)), 7));
      }
    }
  }
}

/// Oma hat den Plan und sagt an.
class PlanAnsage extends Kopf {
  PlanAnsage(this.p, super.saat);
  @override
  final PlanPosten p;
  double _wann = 1.6;
  int _schritte = 0;

  @override
  void gerufen(String ruf) => _wann = math.min(_wann, t + 0.7);

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.schritte != _schritte) {
      _schritte = a.schritte;
      _wann = t + 0.55;
      if (a.geknarrt.lastOrNull == a.ort) sagBald('plan_knarrt', 3);
    }
    if (t < _wann || a.fertig) return;
    _wann = t + 6;
    final weg = a.wegVon(a.ort);
    if (weg == null || weg.isEmpty) return;
    p.funk.rufe(_richtung(a.ort, weg.first));
  }
}

String _richtung((int, int) von, (int, int) nach) => switch ((nach.$1 - von.$1, nach.$2 - von.$2)) { (-1, _) => 'links', (1, _) => 'rechts', (_, -1) => 'hoch', _ => 'runter' };

/// Oma geht: Sie tut genau, was man ruft, und erzählt, woran sie sich gerade festhält.
class PlanGang extends Kopf {
  PlanGang(this.p, super.saat);
  @override
  final PlanPosten p;
  final _folge = <String>[];
  double _wann = 1.4;
  int _gesagtBei = -1;

  @override
  void gerufen(String ruf) {
    switch (ruf) {
      case 'halt':
        _folge.clear();
      case 'wo':
        _folge.clear();
        _erzaehl();
      default:
        if (_folge.length < 3) _folge.add(ruf);
        _wann = math.max(_wann, t + 0.35);
    }
  }

  void _erzaehl() {
    final n = p.aufgabe.neben(p.aufgabe.ort).values.toSet().toList();
    _gesagtBei = p.aufgabe.schritte;
    if (n.isEmpty) return sag('plan_leer');
    p.funk.rufe('m_${n[z.nextInt(n.length)].name}');
  }

  @override
  void denke(double dt) {
    if (t < _wann) return;
    final a = p.aufgabe;
    if (_folge.isEmpty) {
      if (_gesagtBei != a.schritte) {
        _erzaehl();
        _wann = t + 0.6;
      }
      return;
    }
    final (x, y) = switch (_folge.removeAt(0)) { 'links' => (-1, 0), 'rechts' => (1, 0), 'hoch' => (0, -1), _ => (0, 1) };
    _wann = t + 0.75;
    if (!a.darf(1, ['geh', x, y])) {
      _folge.clear();
      p.geh(x, y);
      final m = a.moebel[(a.ort.$1 + x, a.ort.$2 + y)];
      return m == null ? sag('plan_wand') : p.funk.rufe('m_${m.name}');
    }
    if (a.knarrt.contains((a.ort.$1 + x, a.ort.$2 + y))) sagBald('plan_knarrt', 3);
    p.geh(x, y);
  }
}
