import 'dart:math' as math;
import 'dart:ui';

import '../aufgabe.dart';
import '../farben.dart';

/// Eine Person dreht am Rad, die andere hat das Ohr an der Tür.
///
/// Rolle null horcht. Züge: `nimm Nummer Stellung`.
class Safe extends Aufgabe {
  Safe(super.saat, super.stufe) {
    final z = wuerfel();
    var alt = 0;
    for (var i = 0; i < stellen; i++) {
      final neu = (alt + 5 + z.nextInt(weite - 10)) % weite;
      zahlen.add(neu);
      alt = neu;
    }
  }

  static const weite = 24;
  late final int stellen = 3 + stufe ~/ 2;
  final List<int> zahlen = [];
  int offen = 0, daneben = 0;

  static int abstand(int a, int b) => math.min((a - b) % weite, (b - a) % weite);
  int get gesucht => zahlen[math.min(offen, stellen - 1)];

  @override
  bool get fertig => offen >= stellen;
  @override
  double get anteil => offen / stellen;
  @override
  bool darf(int rolle, List<Object?> was) => switch (was) { ['nimm', final int n, final int s] => !fertig && rolle == 1 && n == offen && s >= 0 && s < weite, _ => false };
  @override
  int tu(int rolle, List<Object?> was) {
    if (was[2] == gesucht) {
      offen++;
      return 0;
    }
    daneben++;
    return 1;
  }
}

class SafePosten extends Posten {
  SafePosten(this.aufgabe, super.rolle, super.funk);
  @override
  final Safe aufgabe;
  bool get dreht => rolle == 1;

  int stand = 0;
  double winkel = 0, _gehalten = 0, _gut = 9, _pech = 9, _zeiger = 0, _klick = 9;
  double? _griff;
  int _offen = 0, _daneben = 0;

  @override
  List<String> get rufe => dreht ? const ['warm_frage'] : const ['kalt', 'warm', 'heiss', 'halt', 'zurueck'];

  static const _mitte = Offset(200, 196);
  static const _teil = 2 * math.pi / Safe.weite;

  @override
  void tick(double dt) {
    _gut += dt;
    _pech += dt;
    _klick += dt;
    if (aufgabe.offen != _offen) {
      _offen = aufgabe.offen;
      _gut = 0;
      funk.klang(aufgabe.fertig ? 'tresor' : 'schloss', 0.9);
    } else if (aufgabe.daneben != _daneben) {
      _daneben = aufgabe.daneben;
      _pech = 0;
      funk.klang('klemmt', 0.8);
    }
    if (dreht) {
      if (h.x != 0) {
        _gehalten -= dt;
        if (_gehalten <= 0) {
          _gehalten = 0.17;
          stelle(stand + h.x.round());
        }
      }
      if (_griff == null) {
        var d = -stand * _teil - winkel;
        d -= (d / (2 * math.pi)).round() * 2 * math.pi;
        winkel += d * klemm(dt * 14);
      }
      return;
    }
    // Je näher, desto unruhiger der Stift.
    final a = aufgabe.fertig ? 12 : Safe.abstand(stand, aufgabe.gesucht), soll = a == 0 ? 1.0 : (a > 6 ? 0.05 : 0.72 - a * 0.1);
    _zeiger += (soll + math.sin(t * 23) * 0.03 + math.sin(t * 9.1) * (a > 6 ? 0.02 : 0.05) - _zeiger) * klemm(dt * 9);
  }

  void stelle(int neu) {
    final s = neu % Safe.weite;
    if (s == stand) return;
    stand = s;
    funk.klang('rad', 0.5);
    zeig(['r', stand]);
  }

  void nimm() => funk.tu(['nimm', aufgabe.offen, stand]);

  @override
  void wink(List<Object?> was) {
    if (was case ['r', final num s] when !dreht) {
      if (stand == s) return;
      stand = s.toInt() % Safe.weite;
      final a = Safe.abstand(stand, aufgabe.gesucht);
      _klick = 0;
      funk.klang(a == 0 ? 'stift' : 'rad', a == 0 ? 1 : 0.35);
    }
  }

  @override
  void wisch(Seite s) {
    if (!dreht || s.x == 0) return;
    stelle(stand + s.x.round());
    _gehalten = 0.34;
  }

  @override
  void druck(Offset? wo) {
    if (!dreht) return;
    if (wo == null || knopf.inflate(6).contains(wo)) return nimm();
    if ((wo - _mitte).distance < 190) _griff = (wo - _mitte).direction - winkel;
  }

  @override
  void zug(Offset wo, Offset weg) {
    if (_griff case final g?) {
      winkel = (wo - _mitte).direction - g;
      stelle((-winkel / _teil).round());
    }
  }

  @override
  void los() => _griff = null;

  static const knopf = Rect.fromLTRB(120, 344, 280, 396);

  @override
  Object get hintenVon => 0;
  @override
  void maleHinten(Canvas c, Rect ganz) {
    c.kasten(ganz, const Color(0xFF2F3B4E));
    c.verlauf(ganz, const [Color(0xFF3C4A61), Color(0xFF1E2736)]);
    for (var y = (ganz.top / 74).floor() * 74.0; y < ganz.bottom; y += 74) {
      for (final x in [ganz.left + 16, ganz.right - 16]) {
        c.ball(Offset(x, y + 37), 7, const Color(0xFF7C8BA3));
      }
    }
    if (dreht) {
      c.ball(_mitte + const Offset(0, 7), 166, const Color(0xFF141B27), schatten: const Color(0xFF141B27));
      c.ball(_mitte, 160, const Color(0xFF8FA0BA));
    } else {
      // Ein Schnitt durch die Tür: ein Gehäuse mit Stiften.
      c.block(const Rect.fromLTRB(40, 20, 360, 300), const Color(0xFF55637A), rund: 18);
      c.kasten(const Rect.fromLTRB(56, 36, 344, 284), const Color(0xFF1B2230), 12);
    }
  }

  @override
  void male(Canvas c, Rect ganz) => dreht ? _rad(c, ganz) : _ohr(c, ganz);

  void _rad(Canvas c, Rect ganz) {
    c.um(_mitte, winkel, () {
      c.kreis(Offset.zero, 138, const Color(0xFF1B2230));
      for (var i = 0; i < Safe.weite; i++) {
        c.um(Offset.zero, i * _teil, () => c.strich(const Offset(0, -134), Offset(0, i % 6 == 0 ? -104 : (i.isEven ? -114 : -122)), i % 6 == 0 ? 7 : 4, i == 0 ? Nacht.rot : Nacht.papier));
      }
      c.ball(Offset.zero, 88, const Color(0xFFB9C6DA));
      for (var i = 0; i < 6; i++) {
        c.um(Offset.zero, i * math.pi / 3, () => c.block(const Rect.fromLTRB(-13, -96, 13, -58), const Color(0xFF9AA9C0), rund: 9));
      }
      c.ball(Offset.zero, 34, const Color(0xFF7C8BA3));
      c.kreis(const Offset(0, -72), 6, Nacht.rot);
    });
    c.flaeche(Path()..addPolygon([_mitte + const Offset(-17, -174), _mitte + const Offset(17, -174), _mitte + const Offset(0, -140)], true), Nacht.lampe);
    c.block(knopf, Nacht.gruen, rund: 14);
    c.zug(
      Path()
        ..moveTo(184, 371)
        ..lineTo(196, 383)
        ..lineTo(218, 357),
      8,
      Nacht.tinte,
    );
    _lichter(c, ganz);
  }

  void _ohr(Canvas c, Rect ganz) {
    for (var i = 0; i < aufgabe.stellen; i++) {
      final x = 200 + (i - (aufgabe.stellen - 1) / 2) * 78, fertig = i < aufgabe.offen, hier = i == aufgabe.offen, w = fertig ? 1.0 : (hier ? _zeiger : 0.0);
      c.kasten(Rect.fromLTRB(x - 24, 56, x + 24, 266), const Color(0xFF0E131D), 8);
      // Oben die Feder, unten der Stift: Hebt er sich ganz, ist die Zahl gefunden.
      final y = 236 - w * 116;
      c.zug(Path()..addPolygon([for (var k = 0; k <= 10; k++) Offset(x + (k.isEven ? -12 : 12), 62 + (y - 40 - 62) * k / 10)], false), 3, const Color(0xFF7C8BA3));
      final f = fertig ? Nacht.gruen : (hier ? Color.lerp(const Color(0xFF7FA6E8), Nacht.glut, klemm(w * 1.3))! : const Color(0xFF55637A));
      c.block(Rect.fromLTRB(x - 15, y - 40, x + 15, y + 22), f, rund: 8);
      c.strich(Offset(x - 24, 98), Offset(x + 24, 98), 3, fertig ? Nacht.gruen : const Color(0xFFD9A54A));
    }
    // Das Ohr am Blech, mit Hörrohr.
    c.ball(const Offset(200, 352), 40, const Color(0xFFE8B48F));
    c.zug(Path()..addArc(const Rect.fromLTRB(180, 328, 222, 376), 2.4, 4.4), 6, const Color(0xFFB87E5C));
    final an = klemm(1 - _klick * 3);
    for (var i = 0; i < 3; i++) {
      c.drawArc(Rect.fromCircle(center: const Offset(200, 352), radius: 52 + i * 14), -math.pi * 0.75, math.pi * 0.5, false, stift(Nacht.lampe.withValues(alpha: an * (1 - i * 0.25)), 5));
    }
    _lichter(c, ganz);
  }

  void _lichter(Canvas c, Rect ganz) {
    if (_gut < 0.8) c.drawRect(ganz.deflate(8), stift(Nacht.gruen.withValues(alpha: 1 - _gut / 0.8), 16));
    if (_pech < 0.7) c.drawRect(ganz.deflate(8), stift(Nacht.rot.withValues(alpha: 1 - _pech / 0.7), 16));
  }
}

/// Oma horcht und sagt, wie warm es ist. Bei „Halt!“ ist man meist schon einen Strich zu weit.
class SafeHorcht extends Kopf {
  SafeHorcht(this.p, super.saat);
  @override
  final SafePosten p;
  int _stand = 0, _offen = 0;
  double _bald = -1;
  String _zuletzt = '';

  @override
  void gerufen(String ruf) {
    _zuletzt = '';
    _bald = t + 0.3;
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.offen != _offen) {
      _offen = a.offen;
      _zuletzt = '';
      if (!a.fertig) sag('safe_eins');
    }
    if (p.stand != _stand) {
      _stand = p.stand;
      if (_bald < 0) _bald = t + 0.22;
    }
    if (_bald < 0 || t < _bald || a.fertig) return;
    _bald = -1;
    final d = Safe.abstand(p.stand, a.gesucht), wort = d == 0 ? 'halt' : (d <= 2 ? 'heiss' : (d <= 5 ? 'warm' : 'kalt'));
    if (wort != _zuletzt) p.funk.rufe(wort);
    _zuletzt = wort;
  }
}

/// Oma dreht, Strich für Strich, bis jemand „Halt!“ ruft.
class SafeDreht extends Kopf {
  SafeDreht(this.p, super.saat);
  @override
  final SafePosten p;
  int _richtung = 1, _offen = 0;
  double _wann = 1.2, _nimmt = -1;

  @override
  void gerufen(String ruf) {
    switch (ruf) {
      case 'halt':
        _nimmt = t + 1.6;
      case 'zurueck':
        p.stelle(p.stand - _richtung);
        _nimmt = t + 1.4;
      case 'heiss':
        _wann = math.max(_wann, t + 0.8);
    }
  }

  @override
  void denke(double dt) {
    final a = p.aufgabe;
    if (a.offen != _offen) {
      _offen = a.offen;
      _richtung = -_richtung;
      _wann = t + 1.4;
      sag('safe_eins');
    }
    if (a.fertig) return;
    if (_nimmt >= 0) {
      if (t < _nimmt) return;
      _nimmt = -1;
      _wann = t + 1.2;
      return p.nimm();
    }
    if (t < _wann) return;
    _wann = t + 0.62;
    p.stelle(p.stand + _richtung);
  }
}
