import 'dart:math' as math;

import 'package:mordakte_core/mordakte_core.dart';

import '../klang/klang.dart';
import 'scene/prop_painter.dart';
import 'szenen_erweiterung.dart';
import 'welt_szene.dart';

/// Wie ein Tier ausweicht, wenn man ihm zu nahe kommt.
enum Ausweichen {
  /// Fliegt auf und landet woanders oder kommt später wieder.
  fliegt,

  /// Ist mit ein paar Sätzen hinter dem nächsten Möbel verschwunden.
  huscht,

  /// Den nächsten Baum hinauf.
  klettert,

  /// Ein paar Sprünge zur Seite, dann sitzt es wieder da.
  huepft,

  /// Rollt sich ein und wartet, bis es ihm zu dumm wird.
  rollt,
}

class _Art {
  const _Art(this.bild, this.wie, {this.nah = 1.7, this.tempo = 3.4, this.weite = 0.5, this.sitzt = false});

  /// Name der Zeichnung in `Kleintiere`.
  final String bild;
  final Ausweichen wie;

  /// So nah lässt es einen heran, so schnell ist es weg, so weit trippelt es von selbst.
  final double nah, tempo, weite;

  /// Setzt sich auch auf Bänke, Tonnen und Statuen.
  final bool sitzt;
}

const _arten = {
  'taube': _Art('taube', Ausweichen.fliegt, nah: 1.4, sitzt: true),
  'spatz': _Art('spatz', Ausweichen.fliegt, nah: 1.6, sitzt: true),
  'dohle': _Art('dohle', Ausweichen.fliegt, nah: 1.8, sitzt: true),
  'rotkehlchen': _Art('rotkehlchen', Ausweichen.fliegt, nah: 1.3, sitzt: true),
  'moewe': _Art('moewe', Ausweichen.fliegt, nah: 1.0, sitzt: true),
  'eichhorn': _Art('eichhorn', Ausweichen.klettert, nah: 2.2, tempo: 4.6, weite: 0.9),
  'hase': _Art('hase', Ausweichen.huscht, nah: 2.6, tempo: 5.2, weite: 0.8),
  'maus': _Art('maus', Ausweichen.huscht, nah: 1.9, tempo: 4.2, weite: 0.7),
  'springmaus': _Art('springmaus', Ausweichen.huscht, nah: 2.2, tempo: 4.6, weite: 0.8),
  'eidechse': _Art('eidechse', Ausweichen.huscht, nah: 1.4, tempo: 4.8, weite: 0.4),
  'frosch': _Art('frosch', Ausweichen.huepft, nah: 1.2, tempo: 2.6, weite: 0.6),
  'igel': _Art('igel', Ausweichen.rollt, nah: 1.5, tempo: 0.7, weite: 1.4),
};

/// Wer wo lebt, das Wichtigste zuerst. Manche kommen in den Geschichten vor: die Dohlen
/// im Schornstein von Ravensmoor und im Burgturm, die Möwe am Blue Palm, die Eidechsen in der
/// Wüste, die Spatzen in den Pfützen der Kolonie, die Tauben im Schlosshof, der Igel im Hinterhof (im Winter schläft er).
List<String> _bewohner(String kulisse, {required bool schnee}) => switch ((kulisse, schnee)) {
      ('altstadt', true) => const ['taube', 'taube', 'spatz', 'spatz', 'taube', 'rotkehlchen'],
      ('altstadt', false) => const ['taube', 'taube', 'igel', 'spatz', 'spatz', 'taube', 'maus'],
      ('burg', _) => const ['dohle', 'dohle', 'rotkehlchen', 'dohle', 'maus'],
      ('burgsommer', _) => const ['dohle', 'dohle', 'spatz', 'spatz', 'eidechse', 'dohle'],
      ('schloss', _) => const ['taube', 'taube', 'igel', 'maus', 'taube', 'rotkehlchen', 'maus'],
      ('moor', _) => const ['dohle', 'dohle', 'frosch', 'igel', 'dohle', 'frosch', 'maus'],
      ('wueste', _) => const ['eidechse', 'springmaus', 'eidechse', 'spatz', 'spatz', 'eidechse'],
      ('tannenhoehe', _) => const ['rotkehlchen', 'eichhorn', 'hase', 'rotkehlchen'],
      ('bergbahnhof', _) => const ['dohle', 'dohle', 'rotkehlchen', 'hase', 'eichhorn'],
      ('motel', _) => const ['moewe', 'eidechse', 'eidechse', 'eidechse'],
      ('kleingarten', true) => const ['spatz', 'spatz', 'rotkehlchen', 'eichhorn', 'spatz', 'hase'],
      ('kleingarten', false) => const ['spatz', 'spatz', 'frosch', 'spatz', 'igel', 'eichhorn', 'spatz', 'frosch'],
      ('lagune', _) => const ['taube', 'moewe', 'taube', 'maus', 'moewe', 'taube'],
      ('hafen', _) => const ['moewe', 'moewe', 'taube', 'moewe', 'taube'],
      ('freibad', _) => const ['spatz', 'spatz', 'taube', 'spatz', 'eichhorn'],
      ('see', _) => const ['moewe', 'frosch', 'spatz', 'spatz', 'frosch', 'eichhorn'],
      _ => const [],
    };

/// Darauf sitzt gern ein Vogel.
const _sitzplaetze = {
  'party_bank', 'regentonne', 'barrel', 'crate', 'geraetekiste', 'muellcontainer', 'futtertrog', 'statue', 'schubkarre', //
  'ziehbrunnen', 'brunnen_geleucht', 'wasserkanister', 'car',
};

const _baeume = {'tree', 'akazie', 'palme'};

class _Tier {
  _Tier(this.id, this.art, this.x, this.y, this.blick);
  final String id;
  final _Art art;
  double x, y, z = 0, blick, schritt = 0;

  /// Woher und wohin es unterwegs ist, und wie weit schon (0 bis 1).
  ({double x, double y, double z}) von = (x: 0, y: 0, z: 0);
  ({double x, double y, double z})? nach;
  double weg = 0, dauer = 1, bogen = 0;

  /// Von hier ist es zuletzt geflohen.
  (double, double)? zuletzt;

  /// Das Möbel, auf dem es sitzt.
  (int, int)? auf;

  /// Danach ist es nicht mehr zu sehen, bis [pause] vorbei ist.
  bool fort = false, verschwindet = false;
  double pause = 3, kugel = 0;

  bool get unterwegs => nach != null;
}

/// Eine Szene, in der draußen Tiere wohnen. Sie melden nichts: Der Renderer sieht sie mit jedem Bild.
mixin TiereSzene on WeltSzene implements SzenenKleines {
  Freilandtiere? _tiere;
  final Set<String> _gerufen = {};
  static const _rufe = {'dohle': 'szene_kraehenhoch', 'moewe': 'szene_moewe', 'taube': 'szene_fluegel'};

  /// Nach jedem Umbau der Karte neu. [meiden] sind Plätze, an denen es etwas zu tun gibt.
  void besiedle(ScenarioDef welt, {required int samen, bool nachts = false, Iterable<(double, double)> meiden = const []}) =>
      _tiere = Freilandtiere(welt, raster, samen: samen, schnee: daten.szenario.theme.verschneit, nachts: nachts, meiden: [for (final h in welt.hotspots) (h.x + 0.5, h.y + 0.5), ...meiden]);

  @override
  List<Kleines> get kleines => _tiere?.bilder ?? const [];

  void tiereSchritt(double sekunden) {
    final t = _tiere;
    if (t == null || bewegungReduziert) return;
    t.schritt(sekunden, detektivX, detektivY);
    final wer = t.holeLaut();
    if (wer == null) return;
    // Beim ersten Mal ruft es selbst, danach raschelt es nur noch.
    if (_rufe[wer] case final ruf? when _gerufen.add(wer)) {
      Klang.instanz.einmal(ruf, laut: 0.55);
    } else {
      Klang.instanz.spiele('blatt', laut: 0.3, tonhoehe: 1.5);
    }
  }
}

/// Leben unter freiem Himmel: Vögel, die auffliegen, wenn man kommt, ein Eichhörnchen, das den
/// Baum hinaufläuft, ein Igel, der sich einrollt. Die Tiere hängen an nichts, melden nichts und
/// sagen nichts über den Fall. Wer eine Weile still bleibt, zu dem trauen sie sich näher heran.
class Freilandtiere {
  Freilandtiere(ScenarioDef welt, this._raster, {required int samen, required bool schnee, bool nachts = false, Iterable<(double, double)> meiden = const []}) : _zufall = math.Random(samen) {
    _besiedle(welt, meiden.toList(), schnee: schnee, nachts: nachts);
  }

  final TileGrid _raster;
  final math.Random _zufall;
  final List<_Tier> _tiere = [];

  /// Freie Kacheln draußen, Möbel zum Daraufsitzen, Bäume und Verstecke.
  final List<(double, double)> _boden = [];
  final List<PropDef> _oben = [], _baum = [], _versteck = [];

  List<Kleines> _bilder = const [];
  List<Kleines> get bilder => _bilder;

  int get zahl => _tiere.length;

  /// Wer gerade zu hören war (sein Bild): wird einmal abgeholt.
  String? _laut;
  String? holeLaut() {
    final l = _laut;
    _laut = null;
    return l;
  }

  /// Freie Kacheln je Tier und höchstens so viele.
  static const _platzJeTier = 7, _hoechstens = 8;

  void _besiedle(ScenarioDef welt, List<(double, double)> meiden, {required bool schnee, required bool nachts}) {
    final m = welt.map, raeume = [for (final r in m.rooms) if (r.outdoor) r];
    bool frei(double x, double y) => _raster.canStand(x, y, 0.3) && meiden.every((p) => dist(p.$1, p.$2, x, y) > 1.1);
    final wasser = {for (final p in m.props) if (p.type == 'becken') (p.x, p.y)};
    for (final r in raeume) {
      for (var y = r.y; y < r.y + r.h; y++) {
        for (var x = r.x; x < r.x + r.w; x++) {
          if (frei(x + 0.5, y + 0.5) && !wasser.contains((x, y))) _boden.add((x + 0.5, y + 0.5));
        }
      }
    }
    for (final p in m.props) {
      if (!raeume.any((r) => p.x >= r.x && p.x < r.x + r.w && p.y >= r.y && p.y < r.y + r.h)) continue;
      if (_baeume.contains(p.type)) {
        _baum.add(p);
      } else if (p.spec.blocks) {
        _versteck.add(p);
        if (_sitzplaetze.contains(p.type) && meiden.every((o) => dist(o.$1, o.$2, p.x + 0.5, p.y + 0.5) > 1.1)) _oben.add(p);
      }
    }
    if (_boden.length < 6) return;
    // Nachts schlafen die Vögel. Nur die Möwe nicht, die hat noch zu tun.
    final wer = [for (final n in _bewohner(welt.theme.backdrop, schnee: schnee)) if (!nachts || n == 'moewe' || _arten[n]!.wie != Ausweichen.fliegt) n];
    final anzahl = (_boden.length / _platzJeTier).ceil().clamp(1, _hoechstens);
    (double, double)? schar;
    for (final (i, name) in wer.take(anzahl).indexed) {
      final art = _arten[name]!;
      if (art.wie == Ausweichen.klettert && _baum.isEmpty) continue;
      // Vögel einer Art sitzen beieinander, alle anderen verteilen sich.
      final (x, y) = i > 0 && wer[i - 1] == name && schar != null ? _nahe(schar, 1.8) : _weitWegVonAllen();
      schar = (x, y);
      final t = _Tier('tier/$i/$name', art, x, y, _zufall.nextDouble() * 2 * math.pi - math.pi)..pause = 1 + _zufall.nextDouble() * 5;
      if (art.sitzt && _oben.isNotEmpty && _zufall.nextDouble() < 0.45) _setzeAuf(t, _oben[_zufall.nextInt(_oben.length)]);
      _tiere.add(t);
    }
    _male();
  }

  (double, double) _streue((double, double) p) => (p.$1 + (_zufall.nextDouble() - 0.5) * 0.36, p.$2 + (_zufall.nextDouble() - 0.5) * 0.36);

  (double, double) _nahe((double, double) o, double weite) {
    final da = [for (final p in _boden) if (dist(p.$1, p.$2, o.$1, o.$2) <= weite && _tiere.every((t) => dist(t.x, t.y, p.$1, p.$2) > 0.6)) p];
    return _streue(da.isEmpty ? o : da[_zufall.nextInt(da.length)]);
  }

  (double, double) _weitWegVonAllen() {
    var best = _boden[_zufall.nextInt(_boden.length)], weit = -1.0;
    for (var i = 0; i < 6; i++) {
      final p = _boden[_zufall.nextInt(_boden.length)];
      final d = _tiere.fold(1e9, (m, t) => math.min<double>(m, dist(t.x, t.y, p.$1, p.$2)));
      if (d > weit) (best, weit) = (p, d);
    }
    return _streue(best);
  }

  bool _besetzt(PropDef p) => _tiere.any((t) => t.auf == (p.x, p.y));

  void _setzeAuf(_Tier t, PropDef p) {
    if (_besetzt(p)) return;
    t
      ..x = p.x + 0.5
      ..y = p.y + 0.5
      ..z = PropPainter.topZ(p)
      ..auf = (p.x, p.y);
  }

  double _still = 0, _px = 0, _py = 0;
  bool _bekannt = false;

  /// Einen Augenblick weiter. ([px], [py]) ist der Detektiv.
  void schritt(double dt, double px, double py) {
    if (_tiere.isEmpty || dt <= 0) return;
    final ging = _bekannt ? dist(px, py, _px, _py) / dt : 0.0;
    _bekannt = true;
    _px = px;
    _py = py;
    _still = ging > 0.2 ? 0 : _still + dt;
    // Wer rennt, scheucht alles auf; wer still bleibt, stört niemanden.
    final scheu = ging > 4.2 ? 1.7 : (_still > 3 ? 0.35 : 1.0);
    for (final t in _tiere) {
      if (t.unterwegs) {
        _weiter(t, dt);
      } else if (t.fort) {
        t.pause -= dt;
        if (t.pause <= 0) _komme(t);
      } else {
        t.pause -= dt;
        t.kugel = math.max(0, t.kugel - dt);
        if (dist(t.x, t.y, px, py) < t.art.nah * scheu) {
          _weiche(t);
        } else if (t.pause <= 0) {
          _trippele(t);
        }
      }
    }
    _male();
  }

  void _gehe(_Tier t, double x, double y, {double z = 0, double? tempo, double bogen = 0, bool verschwindet = false}) {
    final d = math.max(0.05, dist(t.x, t.y, x, y));
    t
      ..von = (x: t.x, y: t.y, z: t.z)
      ..nach = (x: x, y: y, z: z)
      ..weg = 0
      ..dauer = math.max(0.12, d / (tempo ?? t.art.tempo))
      ..bogen = bogen
      ..auf = null
      ..verschwindet = verschwindet;
    if (d > 0.06) t.blick = math.atan2(y - t.y, x - t.x);
  }

  void _weiter(_Tier t, double dt) {
    final v = t.von, n = t.nach!;
    t.weg = math.min(1, t.weg + dt / t.dauer);
    final w = t.weg;
    t
      ..x = v.x + (n.x - v.x) * w
      ..y = v.y + (n.y - v.y) * w
      ..z = v.z + (n.z - v.z) * w + math.sin(w * math.pi) * t.bogen
      ..schritt += dt * t.art.tempo * 0.9;
    if (w < 1) return;
    t.nach = null;
    if (t.verschwindet) {
      t
        ..fort = true
        ..verschwindet = false
        ..pause = 9 + _zufall.nextDouble() * 12;
    } else {
      t
        ..pause = 2 + _zufall.nextDouble() * 6
        ..auf = n.z > 0 ? (n.x.floor(), n.y.floor()) : null;
    }
  }

  bool _freierWeg(double ax, double ay, double bx, double by) {
    final n = (dist(ax, ay, bx, by) / 0.25).ceil();
    for (var i = 1; i <= n; i++) {
      if (!_raster.canStand(ax + (bx - ax) * i / n, ay + (by - ay) * i / n, 0.2)) return false;
    }
    return true;
  }

  /// Ein paar Schritte von selbst, damit niemand wie angenagelt sitzt.
  void _trippele(_Tier t) {
    t.pause = 3 + _zufall.nextDouble() * 6;
    // Wer lange still sitzt, bekommt Besuch, von einem nach dem anderen.
    if (_still > 5 && t.art.wie == Ausweichen.fliegt && _tiere.every((n) => n.fort || dist(n.x, n.y, _px, _py) > 2.6)) {
      final nah = [for (final p in _boden) if (dist(p.$1, p.$2, _px, _py) case final d when d > 1.2 && d < 2.6) p];
      if (nah.isNotEmpty && dist(t.x, t.y, _px, _py) < 16) {
        final (x, y) = _streue(nah[_zufall.nextInt(nah.length)]);
        return _gehe(t, x, y, tempo: 4, bogen: 1.8);
      }
    }
    if (t.auf != null || t.kugel > 0) {
      t.blick += (_zufall.nextDouble() - 0.5) * 2;
      return;
    }
    for (var i = 0; i < 4; i++) {
      final a = _zufall.nextDouble() * 2 * math.pi, w = t.art.weite * (0.5 + _zufall.nextDouble() * 0.5);
      final x = t.x + math.cos(a) * w, y = t.y + math.sin(a) * w;
      if (dist(x, y, _px, _py) < t.art.nah || !_freierWeg(t.x, t.y, x, y) || !_draussen(x, y)) continue;
      return _gehe(t, x, y, tempo: t.art.wie == Ausweichen.rollt ? 0.4 : 1.1);
    }
  }

  bool _draussen(double x, double y) => _boden.any((p) => (p.$1 - x).abs() <= 0.5 && (p.$2 - y).abs() <= 0.5);

  void _weiche(_Tier t) {
    if (t.auf == null) t.zuletzt = (t.x, t.y);
    switch (t.art.wie) {
      case Ausweichen.fliegt:
        // Einer fliegt auf, und die ganze Schar geht mit.
        for (final n in _tiere) {
          if (n.art.wie == Ausweichen.fliegt && !n.unterwegs && !n.fort && dist(n.x, n.y, t.x, t.y) < 2.2) _fliegeAuf(n);
        }
        _laut = t.art.bild;
      case Ausweichen.klettert:
        final b = _naechstes(_baum, t);
        if (b == null || dist(b.x + 0.5, b.y + 0.5, t.x, t.y) > 6) return _verstecke(t);
        _gehe(t, b.x + 0.62, b.y + 0.62, z: 1.9, verschwindet: true);
        _laut = t.art.bild;
      case Ausweichen.huscht:
        _verstecke(t);
      case Ausweichen.huepft:
        final ziele = [for (final p in _boden) if (dist(p.$1, p.$2, _px, _py) > dist(t.x, t.y, _px, _py) + 0.8 && dist(p.$1, p.$2, t.x, t.y) < 3 && _freierWeg(t.x, t.y, p.$1, p.$2)) p];
        if (ziele.isEmpty) return _verstecke(t);
        final (x, y) = ziele[_zufall.nextInt(ziele.length)];
        _gehe(t, x, y);
      case Ausweichen.rollt:
        t
          ..kugel = 3.5
          ..pause = math.max(t.pause, 4);
    }
  }

  void _fliegeAuf(_Tier t) {
    final weit = [for (final p in _boden) if (dist(p.$1, p.$2, _px, _py) > 6 && dist(p.$1, p.$2, t.x, t.y) < 14) p];
    if (weit.isNotEmpty && _zufall.nextDouble() < 0.6) {
      final (x, y) = _streue(weit[_zufall.nextInt(weit.length)]);
      return _gehe(t, x, y, tempo: 4.4, bogen: 2.1);
    }
    // Übers Dach davon, vom Detektiv weg.
    final a = math.atan2(t.y - _py, t.x - _px) + (_zufall.nextDouble() - 0.5) * 0.9;
    _gehe(t, t.x + math.cos(a) * 7, t.y + math.sin(a) * 7, z: 8, tempo: 4.4, verschwindet: true);
  }

  PropDef? _naechstes(List<PropDef> was, _Tier t) {
    PropDef? best;
    var weit = double.infinity;
    for (final p in was) {
      final d = dist(p.x + 0.5, p.y + 0.5, t.x, t.y) + (dist(p.x + 0.5, p.y + 0.5, _px, _py) < 1.2 ? 4 : 0);
      if (d < weit) (best, weit) = (p, d);
    }
    return best;
  }

  /// Hinter das nächste Möbel, von dort ist es nicht mehr zu sehen.
  void _verstecke(_Tier t) {
    final v = _naechstes(_versteck.isEmpty ? _baum : _versteck, t);
    if (v == null) return _fliehe(t);
    _gehe(t, v.x + 0.5, v.y + 0.5, verschwindet: true);
    _laut = t.art.bild;
  }

  void _fliehe(_Tier t) {
    var best = _boden.first, weit = -1.0;
    for (final p in _boden) {
      final d = dist(p.$1, p.$2, _px, _py) - dist(p.$1, p.$2, t.x, t.y) * 0.4;
      if (d > weit && _freierWeg(t.x, t.y, p.$1, p.$2)) (best, weit) = (p, d);
    }
    if (weit >= 0) _gehe(t, best.$1, best.$2);
  }

  /// Zurück: angeflogen, aus dem Versteck oder den Stamm herunter. Bleibt der Detektiv still, auch ganz nah an ihn heran.
  void _komme(_Tier t) {
    final zahm = _still > 5 && _boden.any((p) => dist(p.$1, p.$2, _px, _py) < 3), nah = zahm ? 1.3 : math.max(3.2, t.art.nah + 1.4);
    t.pause = 4;
    if (t.art.wie == Ausweichen.fliegt) {
      final orte = [for (final p in _boden) if (dist(p.$1, p.$2, _px, _py) > nah && (!zahm || dist(p.$1, p.$2, _px, _py) < 4)) p];
      if (orte.isEmpty) return;
      final oben = [for (final p in _oben) if (!_besetzt(p) && dist(p.x + 0.5, p.y + 0.5, _px, _py) > nah) p];
      final a = _zufall.nextDouble() * 2 * math.pi;
      if (t.art.sitzt && oben.isNotEmpty && _zufall.nextDouble() < 0.4) {
        final p = oben[_zufall.nextInt(oben.length)];
        _landeVon(t, a, p.x + 0.5, p.y + 0.5, PropPainter.topZ(p));
      } else {
        final (x, y) = _streue(orte[_zufall.nextInt(orte.length)]);
        _landeVon(t, a, x, y, 0);
      }
      return;
    }
    // Es sitzt noch in seinem Versteck.
    final raus = [for (final p in _boden) if (dist(p.$1, p.$2, t.x, t.y) < 1.8 && dist(p.$1, p.$2, _px, _py) > nah) p];
    if (raus.isEmpty) {
      if (t.zuletzt case final z? when dist(z.$1, z.$2, _px, _py) > nah) {
        raus.add(z);
      } else {
        return;
      }
    }
    final (x, y) = raus[_zufall.nextInt(raus.length)];
    t.fort = false;
    _gehe(t, x, y, tempo: t.art.tempo * 0.4);
  }

  void _landeVon(_Tier t, double a, double x, double y, double z) {
    t
      ..fort = false
      ..x = x - math.cos(a) * 7
      ..y = y - math.sin(a) * 7
      ..z = 8;
    _gehe(t, x, y, z: z, tempo: 4);
  }

  void _male() => _bilder = [
        for (final t in _tiere)
          if (!t.fort)
            Kleines(
              t.id, t.art.bild, t.x, t.y,
              z: t.z,
              blick: t.blick,
              schritt: t.schritt,
              tut: t.unterwegs ? (t.art.wie == Ausweichen.fliegt && (t.bogen > 0 || t.nach!.z != t.von.z) ? 'fliegt' : 'laeuft') : (t.kugel > 0 ? 'kugel' : 'sitzt'),
              stuetze: t.auf,
            ),
      ];
}
