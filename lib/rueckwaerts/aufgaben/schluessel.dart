import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Ein Schrank mit zwei Schlössern an zwei Enden. Beide Schlüssel müssen im selben Augenblick herum, und in welche
/// Richtung, steht jeweils nur an der anderen Seite.
///
/// Züge: `dreh Nummer Richtung Zeit` (Millisekunden seit Beginn), `zurueck Nummer`, wenn die andere Person nicht kam.
class Schluessel extends Aufgabe {
  Schluessel(super.saat, super.stufe) {
    final z = wuerfel();
    for (var i = 0; i < zahl; i++) {
      richtungen.add([z.nextBool() ? 1 : -1, z.nextBool() ? 1 : -1]);
    }
  }

  late final int zahl = 4 + stufe;

  /// So weit dürfen die beiden auseinander sein. Eine träge Verbindung ist darin schon enthalten.
  double get spielraum => 1.0 - stufe * 0.08;

  /// Minus eins ist links herum. Je Schloss für Rolle null und eins.
  final List<List<int>> richtungen = [];
  int offen = 0, fehlversuche = 0;
  final List<({int richtung, int zeit})?> gedreht = [null, null];

  /// Womit der letzte Versuch scheiterte, für ein Wort dazu.
  bool falscheRichtung = false;

  List<int> get jetzt => richtungen[math.min(offen, zahl - 1)];
  @override
  bool get fertig => offen >= zahl;
  @override
  double get anteil => offen / zahl;
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) {
    ['dreh', final int nr, final int r, final int zeit] => !fertig && nr == offen && (r == 1 || r == -1) && zeit >= 0 && gedreht[rolle] == null,
    ['zurueck', final int nr] => !fertig && nr == offen && gedreht[rolle] != null && gedreht[1 - rolle] == null,
    _ => false,
  };
  @override
  int tu(int rolle, List<Object?> was) {
    if (was.first == 'zurueck') {
      gedreht[rolle] = null;
      falscheRichtung = false;
      fehlversuche++;
      return 1;
    }
    gedreht[rolle] = (richtung: was[2]! as int, zeit: was[3]! as int);
    final a = gedreht[0], b = gedreht[1];
    if (a == null || b == null) return 0;
    falscheRichtung = a.richtung != jetzt[0] || b.richtung != jetzt[1];
    final gut = !falscheRichtung && (a.zeit - b.zeit).abs() <= spielraum * 1000;
    gedreht[0] = gedreht[1] = null;
    if (!gut) {
      fehlversuche++;
      return 1;
    }
    offen++;
    return 0;
  }
}

class SchluesselPosten extends Posten {
  SchluesselPosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Schluessel aufgabe;
  double winkel = 0, _ziel = 0, _gut = 9, _pech = 9;

  /// Läuft, solange jemand „Drei, zwei, eins“ zählt.
  double? zaehlt;
  int _offen = 0, _fehl = 0;
  double? _gedrehtUm;
  Offset? _griff;
  static const takt = 0.62;

  /// Bei drei Takten ist „Jetzt“.
  static const jetzt = takt * 3;
  bool get wartet => aufgabe.gedreht[rolle] != null || _gedrehtUm != null;

  @override
  List<String> get rufe => const ['links', 'rechts', 'zaehl'];

  @override
  void tick(double dt) {
    _gut += dt;
    _pech += dt;
    if (zaehlt case final z?) {
      final neu = z + dt;
      if ((neu / takt).floor() != (z / takt).floor() && neu < jetzt + takt) funk.klang(neu >= jetzt ? 'glocke' : 'tick', 0.8);
      zaehlt = neu > jetzt + 1.2 ? null : neu;
    }
    if (aufgabe.offen != _offen || aufgabe.fehlversuche != _fehl) {
      final gut = aufgabe.offen != _offen;
      funk.klang(gut ? 'schloss' : 'klemmt', 0.9);
      gut ? _gut = 0 : _pech = 0;
      _offen = aufgabe.offen;
      _fehl = aufgabe.fehlversuche;
      _gedrehtUm = null;
      _ziel = 0;
      if (!gut) zaehlt = null;
    }
    if (_gedrehtUm case final um? when t - um > 2.2 && aufgabe.gedreht[rolle] != null) {
      _gedrehtUm = t;
      funk.tu(['zurueck', aufgabe.offen]);
    }
    winkel += (_ziel - winkel) * klemm(dt * 12);
  }

  @override
  void gerufen(String ruf) {
    if (ruf == 'zaehl') zaehlt = 0;
  }

  /// Wer selbst zählt, sieht es auch.
  void zaehle() {
    zaehlt = 0;
    funk.rufe('zaehl');
  }

  void drehe(int richtung) {
    if (wartet || aufgabe.fertig) return;
    _ziel = richtung * math.pi / 2;
    _gedrehtUm = t;
    funk.klang('dreh', 0.8);
    funk.tu(['dreh', aufgabe.offen, richtung, (t * 1000).round()]);
  }

  @override
  void druck(Offset? wo) {
    if (wo == null) return;
    if ((wo - _mitte).distance < 104) {
      _griff = wo;
    } else if (wo.dy > 130) {
      drehe(wo.dx < 200 ? -1 : 1);
    }
  }

  @override
  void zug(Offset wo, Offset weg) {
    final g = _griff;
    if (g == null || wartet) return;
    var d = (wo - _mitte).direction - (g - _mitte).direction;
    if (d > math.pi) d -= 2 * math.pi;
    if (d < -math.pi) d += 2 * math.pi;
    winkel = _ziel = d.clamp(-math.pi / 2, math.pi / 2);
    if (d.abs() > 0.75) {
      _griff = null;
      drehe(d < 0 ? -1 : 1);
    }
  }

  @override
  void los() {
    // Nur angetippt: links oder rechts vom Schlüssel zählt auch.
    if (_griff case final g? when !wartet) {
      if (winkel.abs() < 0.12 && (g.dx - 200).abs() > 14) {
        drehe(g.dx < 200 ? -1 : 1);
      } else {
        _ziel = 0;
      }
    }
    _griff = null;
  }

  @override
  void wisch(Seite s) {
    if (s.x != 0) drehe(s.x.round());
  }

  static const _mitte = Offset(200, 262);

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF3B2A33));
    for (var x = (ganz.left / 66).floor() * 66.0; x < ganz.right; x += 66) {
      c.kasten(Rect.fromLTRB(x + 2, ganz.top, x + 63, ganz.bottom), const Color(0xFF47323A), 3);
      c.zug(
        Path()
          ..moveTo(x + 20, ganz.top)
          ..cubicTo(x + 34, 90, x + 12, 230, x + 26, ganz.bottom),
        2,
        const Color(0xFF3B2A33),
      );
    }
    for (final y in const [-8.0, 398.0]) {
      c.kasten(Rect.fromLTRB(ganz.left, y - 12, ganz.right, y + 12), const Color(0xFF6E5A3A));
      for (var x = (ganz.left / 66).floor() * 66.0; x < ganz.right; x += 66) {
        c.ball(Offset(x + 33, y), 6, const Color(0xFFC9A35A));
      }
    }
  }

  @override
  void male(Canvas c, Rect ganz) {
    if (aufgabe.fertig && _gut > 0.8) return;
    // Oben ein Zettel: So herum muss die andere Person.
    zettel(c, const Rect.fromLTRB(96, 14, 304, 128), dreh: rolle == 0 ? -0.02 : 0.02);
    final r = aufgabe.jetzt[1 - rolle];
    c.drawArc(const Rect.fromLTRB(158, 34, 242, 118), r > 0 ? math.pi * 1.05 : -math.pi * 0.05, r * math.pi * 1.0, false, stift(Nacht.rot, 11));
    c.um(Offset(r > 0 ? 242 : 158, 82), 0, () => c.flaeche(Path()..addPolygon(const [Offset(-20, -6), Offset(20, -6), Offset(0, 20)], true), Nacht.rot));
    c.drawCircle(const Offset(200, 84), 9, stift(Nacht.tinte, 5));
    c.strich(const Offset(200, 93), const Offset(200, 114), 5, Nacht.tinte);
    // Das eigene Schloss.
    c.ball(_mitte + const Offset(0, 6), 114, const Color(0xFF1D1418), schatten: const Color(0xFF1D1418));
    c.ball(_mitte, 110, const Color(0xFFC9A35A));
    c.drawCircle(_mitte, 92, stift(const Color(0xFF8D6B33), 4));
    for (var i = 0; i < 8; i++) {
      final w = i * math.pi / 4 + math.pi / 8;
      c.ball(_mitte + Offset(math.cos(w), math.sin(w)) * 101, 4.5, const Color(0xFF8D6B33));
    }
    c.kreis(_mitte, 26, Nacht.tinte);
    c.um(_mitte, winkel + (_pech < 0.4 ? math.sin(_pech * 70) * 0.08 : 0), () {
      c.block(const Rect.fromLTRB(-10, -24, 10, 40), const Color(0xFFE9E4D6), rund: 4, schatten: const Color(0xFFA59E8C));
      c.drawCircle(const Offset(0, 62), 25, stift(const Color(0xFFA59E8C), 15));
      c.drawCircle(const Offset(-1, 61), 25, stift(const Color(0xFFE9E4D6), 11));
    });
    if (!wartet) {
      pfeil(c, const Offset(46, 262), math.pi, 0.8, Nacht.lampe);
      pfeil(c, const Offset(354, 262), 0, 0.8, Nacht.lampe);
    }
    if (zaehlt case final z?) {
      final n = (z / takt).floor(), an = 1 - klemm((z / takt - n) * 0.9);
      for (var i = 0; i < 3; i++) {
        final m = Offset(152 + i * 48.0, 160);
        c.kreis(m, 17, i < 3 - n ? Nacht.glut : Nacht.tinte);
        c.drawCircle(m, 17, stift(Nacht.lampe, 3));
      }
      if (n >= 3) c.drawCircle(_mitte, 118 + (1 - an) * 34, stift(Nacht.lampe.withValues(alpha: an), 12));
    }
    if (_gut < 0.7) c.drawCircle(_mitte, 114 + _gut * 90, stift(Nacht.gruen.withValues(alpha: 1 - _gut / 0.7), 14));
    if (_pech < 0.7) c.drawCircle(_mitte, 118, stift(Nacht.rot.withValues(alpha: 1 - _pech / 0.7), 12));
    for (var i = 0; i < aufgabe.zahl; i++) {
      final m = Offset(200 + (i - (aufgabe.zahl - 1) / 2) * 30, 392);
      c.kreis(m, 10, const Color(0xFF2A1D22));
      c.kreis(m, 7, i < aufgabe.offen ? Nacht.gruen : const Color(0xFF6E5A3A));
    }
  }
}

class SchluesselKopf extends Kopf {
  SchluesselKopf(this.p, super.saat);
  @override
  final SchluesselPosten p;
  int? _meine;
  int _nr = -1, _fehl = 0;
  double _wann = 1, _dreht = -1, _nachfrage = 0;
  bool _gesagt = false;

  @override
  void gerufen(String ruf) {
    switch (ruf) {
      case 'links':
        _meine = -1;
      case 'rechts':
        _meine = 1;
      case 'zaehl':
        _dreht = p.t + SchluesselPosten.jetzt + 0.05 + z.nextDouble() * 0.18;
    }
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.fertig) return;
    if (_nr != a.offen || _fehl != a.fehlversuche) {
      final neu = _nr != a.offen;
      if (!neu) sagBald(a.falscheRichtung ? 'schluessel_falsch' : 'schluessel_spaet', 3);
      _nr = a.offen;
      _fehl = a.fehlversuche;
      _wann = t + (neu ? 1.0 : 1.8);
      _gesagt = false;
      _dreht = -1;
      if (neu || a.falscheRichtung) _meine = null;
      return;
    }
    if (_dreht >= 0) {
      if (p.t < _dreht) return;
      _dreht = -1;
      if (_meine case final r?) {
        p.drehe(r);
      } else {
        sagBald('schluessel_wohin', 3);
      }
      return;
    }
    if (t < _wann || p.wartet) return;
    if (!_gesagt) {
      _gesagt = true;
      _nachfrage = t + 7;
      p.funk.rufe(a.jetzt[1 - p.rolle] < 0 ? 'links' : 'rechts');
      _wann = t + 1.7;
      return;
    }
    if (_meine != null) {
      // Weiß sie Bescheid und niemand zählt, zählt sie selbst.
      p.zaehle();
      _dreht = p.t + SchluesselPosten.jetzt + z.nextDouble() * 0.12;
      _wann = t + 6;
    } else if (t > _nachfrage) {
      _nachfrage = t + 7;
      sag('schluessel_wohin');
      p.funk.rufe(a.jetzt[1 - p.rolle] < 0 ? 'links' : 'rechts');
    }
  }
}
