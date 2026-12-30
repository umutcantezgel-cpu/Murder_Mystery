import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart' show MSchriftFamilie;
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz, maleText;
import 'maschinen.dart';
import 'stift.dart';

/// Eine Wächteruhr in ihrer Ledertasche, eine Laterne und ein Papier voller Löcher. Aufschließen, aufklappen, das Papier vor das
/// Licht halten und drehen: Eine Runde ist eine Stunde, außen fängt der Abend an. Jedes Loch ist ein Augenblick, in dem jemand
/// den Schlüssel gedreht hat. Hält man es vor die Laterne, stehen dieselben Löcher als Sterne an der Wand.
class Waechteruhr extends Maschinenbild {
  Waechteruhr(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  Offset get _licht => hoch ? const Offset(25, 25) : const Offset(72, 30);
  double get _r => hoch ? 19.5 : 21;
  Offset get _uhr => hoch ? const Offset(16, 66) : const Offset(24, 27);
  double get _u => hoch ? 12 : 15;
  Offset get _maerz => hoch ? const Offset(39.5, 62) : const Offset(98, 47);
  double get _mr => hoch ? 8.4 : 7.6;
  Offset get _nagel => hoch ? const Offset(39, 76) : const Offset(46, 50);
  Offset get _loch => _uhr + Offset(_u * 0.98, 0);

  /// Wo ein Augenblick auf dem Papier sitzt: Stunden seit Mitternacht, gemessen am Rand.
  static Offset _bei(double stunde, double r) => Offset.fromDirection(-math.pi / 2 + (stunde - 21 - 40 / 60) * 2 * math.pi, r * (0.86 - (stunde - 20) * 0.066));

  static double _min(int h, double m) => h + m / 60;

  /// Alle Löcher dieser Nacht. Zwei im Nebel einzeln, achtzehn auf einem Haufen.
  static final List<double> nacht = [
    _min(20, 4), _min(21, 1), _min(21, 6), _min(21, 9), //
    _min(21, 31), _min(21, 32), for (var i = 0; i < 18; i++) _min(21, 47.7 + i * 0.13), //
    _min(22, 6), _min(22, 7), _min(22, 8), _min(22, 21), _min(22, 57), _min(23, 11), _min(23, 24), _min(24, 1), _min(24, 26), _min(24, 58), //
    _min(25, 20), _min(25, 56), _min(26, 6), _min(26, 13), _min(26, 57), _min(26, 58), _min(27, 6), _min(27, 11),
  ];

  /// So sieht ein Nebel aus, bei dem jemand die ganze Zeit am Rad steht. Der damals dauerte zwölf Minuten.
  static final List<double> maerz = [_min(20, 6), _min(21, 1), _min(21, 5), for (var i = 0; i < 12; i++) _min(21, 30.6 + i), _min(22, 20), _min(23, 2), _min(24, 1), _min(26, 4), _min(26, 11)];

  @override
  late final teile = {
    'schluessel': Maschinenteil(_nagel, weg: _loch - _nagel, griff: 6.5, naehe: 7),
    'schloss': Maschinenteil(_loch, griff: 7),
    'deckel': Maschinenteil(_uhr + Offset(_u * 0.5, 0), weg: Offset(-_u * 1.1, 0), griff: _u * 0.8),
    'scheibe': Maschinenteil(_uhr, weg: _licht - _uhr, griff: _u * 0.9, naehe: 11),
    'dreh': Maschinenteil(_licht, griff: _r * 1.05),
    'einzeln': Maschinenteil(_licht + _bei(_min(21, 31.5), _r), griff: 4.6),
    'haufen': Maschinenteil(_licht + _bei(_min(21, 48.8), _r), griff: 4.6),
    'luecke': Maschinenteil(_licht + _bei(_min(21, 40), _r), griff: 6),
    'maerz': Maschinenteil(_maerz, griff: _mr),
  };

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'maerz') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    if (i < 0) return false;
    return switch (teil) {
      'schloss' || 'dreh' || 'einzeln' || 'haufen' || 'luecke' => i <= s.stand,
      _ => s.wert(teil) < 1,
    };
  }

  @override
  String klang(String teil) => switch (teil) {
    'schluessel' => 'regung_glas',
    'schloss' => 'rasten',
    'deckel' => 'hand_beschlag1',
    'scheibe' => 'hand_blatt',
    _ => 'stiftfall',
  };

  static const _messing = Color(0xFFC79A4A), _leder = Color(0xFF6E4327), _papier = Color(0xFFEFE3C6);

  void _schluessel(Stift s, Offset o, double w, {double k = 1}) {
    s.c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(w)
      ..scale(k);
    final p = Path()
      ..addPath(eckPfad(const Offset(-0.6, 0), 7, 1, 0.4), Offset.zero)
      ..addPath(eckPfad(const Offset(-3.2, 1.2), 1, 1.9, 0.2), Offset.zero)
      ..addPath(eckPfad(const Offset(-1.6, 1), 0.8, 1.4, 0.2), Offset.zero);
    s
      ..metall(p, _messing, h: 0.7)
      ..linie(Path()..addOval(Rect.fromCenter(center: const Offset(4.6, 0), width: 4.2, height: 3.6)), ton(_messing, -0.3), 1.3)
      ..linie(Path()..addOval(Rect.fromCenter(center: const Offset(4.6, -0.1), width: 4.2, height: 3.6)), ton(_messing, 0.16), 0.8);
    s.c.restore();
  }

  /// Das Papier: Ringe für die Stunden, Striche für die Minuten, dazu die Löcher. [hell]: Es hängt vor dem Licht.
  void _papierbild(Canvas c, double r, List<double> loecher, {required double hell, double t = 0}) {
    final s = Stift(c, 77), rund = kreisPfad(Offset.zero, r);
    if (hell > 0) {
      s.schatten(rund, h: 1.4, staerke: 0.9);
      c.drawPath(rund, Paint()..shader = ui.Gradient.radial(Offset.zero, r, [Color.lerp(_papier, const Color(0xFFFFD98A), hell)!, Color.lerp(_papier, const Color(0xFFDB9A4C), hell)!, Color.lerp(_papier, const Color(0xFF7B4A24), hell)!], const [0, 0.55, 1]));
    } else {
      s.papier(rund, _papier, h: 0.5);
    }
    final druck = Color.lerp(const Color(0xAA6A4A3A), const Color(0xCC4A2412), hell)!;
    for (var h = 0; h < 9; h++) {
      c.drawCircle(Offset.zero, r * (0.893 - h * 0.066), Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.005
        ..color = druck.withValues(alpha: 0.4));
    }
    for (var m = 0; m < 60; m++) {
      final d = Offset.fromDirection(-math.pi / 2 + (m - 40) * math.pi / 30), gross = m % 5 == 0;
      s.strich(d * r * (gross ? 0.915 : 0.94), d * r * 0.965, druck, r * (gross ? 0.012 : 0.006));
      if (m % 15 == 0) s.strich(d * r * 0.3, d * r * 0.9, druck.withValues(alpha: 0.28), r * 0.006);
    }
    c.drawCircle(Offset.zero, r * 0.07, Paint()..color = hell > 0 ? const Color(0xFFFFF3CF) : const Color(0xFF3A2A20));
    for (final (i, x) in loecher.indexed) {
      final o = _bei(x, r);
      if (hell > 0) {
        final flackert = 0.85 + 0.15 * math.sin(t * 5 + i * 1.7);
        c
          ..drawCircle(o, r * 0.05, Paint()..shader = ui.Gradient.radial(o, r * 0.05, [Color.fromRGBO(255, 240, 196, 0.75 * hell * flackert), const Color(0x00FFF0C4)]))
          ..drawCircle(o, r * 0.0165, Paint()..color = Color.fromRGBO(255, 253, 240, hell));
      } else {
        c.drawCircle(o, r * 0.019, Paint()..color = const Color(0xFF3A2418));
      }
    }
  }

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 511), z = s.z;
    var y = alles.top;
    while (y < alles.bottom) {
      final h = z.zwischen(8, 10.5);
      maleHolz(s, Path()..addRect(Rect.fromLTWH(alles.left, y, alles.width, h - 0.3)), Color.lerp(const Color(0xFF58483A), const Color(0xFF6A5644), z.naechste())!, h: 0.2);
      y += h;
    }
    // Der Riemen und der Nagel für die Uhr.
    s.strang(Path()..moveTo(_uhr.dx - _u * 0.8, _uhr.dy - _u * 0.6)..quadraticBezierTo(_uhr.dx - 1, _uhr.dy - _u * 1.7, _uhr.dx, _uhr.dy - _u * 1.62)..quadraticBezierTo(_uhr.dx + 1, _uhr.dy - _u * 1.7, _uhr.dx + _u * 0.8, _uhr.dy - _u * 0.6), _leder, 2.2, h: 0.6);
    s.metall(kreisPfad(_uhr - Offset(0, _u * 1.62), 0.9), const Color(0xFF8C8478), h: 0.6);
    // Die Ledertasche, mit einer Naht rundherum.
    s.koerper(kreisPfad(_uhr, _u * 1.16), _leder, h: 1.8, glanz: 0.2, tief: 0.35);
    for (var i = 0; i < 44; i++) {
      final a = i * math.pi / 22;
      s.strich(_uhr + Offset.fromDirection(a, _u * 1.09), _uhr + Offset.fromDirection(a + 0.07, _u * 1.09), const Color(0xAAE0B98A), 0.3);
    }
    s
      ..metall(kreisPfad(_uhr, _u), _messing, h: 0.7)
      ..kreis(_uhr, _u * 0.9, const Color(0xFF2B2019));
    // Der Nagel für den kleinen Schlüssel.
    s.metall(kreisPfad(_nagel - const Offset(0, 6), 0.6), const Color(0xFF8C8478), h: 0.4);
    // Das Papier vom März, mit einem Reißnagel an die Wand gesteckt.
    c
      ..save()
      ..translate(_maerz.dx, _maerz.dy)
      ..rotate(0.03);
    _papierbild(c, _mr, maerz, hell: 0);
    maleText(c, 'III', Offset(0, _mr * 0.16), _mr * 0.2, const Color(0xFF8A2F22), schrift: MSchriftFamilie.papierHand, dick: FontWeight.w700);
    c.restore();
    s.metall(kreisPfad(_maerz - Offset(0, _mr * 0.82), 0.75), const Color(0xFFB54A3A), h: 0.5);
    c.drawRect(alles, Paint()..shader = ui.Gradient.radial(_licht, alles.longestSide * 0.74, const [Color(0x33FFC67A), Color(0x33140C10), Color(0xD00A0710)], const [0, 0.5, 1]));
  }

  void _laterne(Canvas c, Stift s, double t) {
    final o = _licht, k = _r / 21, f = 0.9 + 0.1 * math.sin(t * 7) * math.sin(t * 3.1);
    s.strich(o - Offset(0, 40 * k), o - Offset(0, 25 * k), const Color(0xFF2A211C), 0.8);
    s
      ..linie(Path()..addArc(Rect.fromCenter(center: o - Offset(0, 19 * k), width: 15 * k, height: 15 * k), math.pi, math.pi), const Color(0xFF7A6A54), 1.1)
      ..metall(vieleck([o + Offset(-6 * k, -21 * k), o + Offset(6 * k, -21 * k), o + Offset(11 * k, -14 * k), o + Offset(-11 * k, -14 * k)]), const Color(0xFF6B5C48), h: 1)
      ..koerper(eckPfad(o + Offset(0, 1 * k), 19 * k, 30 * k, 1), const Color(0xFF6A3E18), h: 1.2);
    c.drawRect(Rect.fromCenter(center: o + Offset(0, k), width: 17 * k, height: 28 * k), Paint()..shader = ui.Gradient.radial(o + Offset(0, 3 * k), 17 * k, [Color.fromRGBO(255, 236, 170, f), const Color(0xFFF2A648), const Color(0xFF7A3E16)], const [0, 0.45, 1]));
    final fl = Path()
      ..moveTo(o.dx, o.dy - (7 + 1.4 * f) * k)
      ..cubicTo(o.dx + 4.6 * k, o.dy + 1 * k, o.dx + 3.6 * k, o.dy + 8 * k, o.dx, o.dy + 8 * k)
      ..cubicTo(o.dx - 3.6 * k, o.dy + 8 * k, o.dx - 4.6 * k, o.dy + 1 * k, o.dx, o.dy - (7 + 1.4 * f) * k);
    c.drawPath(fl, Paint()..color = const Color(0xFFFFF4C8));
    s
      ..strich(o + Offset(0, -13 * k), o + Offset(0, 15 * k), const Color(0xFF5A4A38), 0.9)
      ..metall(eckPfad(o + Offset(0, 18 * k), 23 * k, 4 * k, 1), const Color(0xFF6B5C48), h: 1);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 512), t = l.ruhig ? 0.0 : l.t;
    double w(String x) => spiel.wert(x);
    _laterne(c, s, t);
    // Im Gehäuse: das Papier, der Stift, der die Löcher sticht, und der Deckel mit dem Zifferblatt.
    final auf = Curves.easeInOut.transform(w('deckel').clamp(0, 1)), traegt = l.hand == 'scheibe', haengt = w('scheibe') >= 1;
    if (auf > 0) {
      c.save();
      c.clipPath(kreisPfad(_uhr, _u * 0.9));
      if (haengt || traegt) {
        for (final (a, r) in const [(0.4, 0.34), (2.6, 0.26), (4.4, 0.2)]) {
          final o = _uhr + Offset.fromDirection(a, _u * 0.42);
          s.metall(kreisPfad(o, _u * r), const Color(0xFFA9823E), h: 0.3);
          s.metall(kreisPfad(o, _u * r * 0.3), const Color(0xFF7A6030), h: 0.2);
        }
      } else {
        c
          ..save()
          ..translate(_uhr.dx, _uhr.dy)
          ..rotate(math.pi);
        _papierbild(c, _u * 0.86, nacht, hell: 0);
        c.restore();
      }
      c.restore();
      s.metall(eckPfad(_uhr + Offset(_u * 0.72, 0), _u * 0.5, 1.2, 0.5), const Color(0xFFB9BCC0), h: 0.5);
    }
    // Der Deckel dreht sich um sein Scharnier links und wird dabei schmal.
    final breit = math.cos(auf * math.pi);
    c
      ..save()
      ..translate(_uhr.dx - _u * 0.96, _uhr.dy)
      ..scale(breit.abs() < 0.03 ? 0.03 : breit, 1)
      ..translate(_u * 0.96, 0);
    s.metall(kreisPfad(Offset.zero, _u * 0.96), ton(_messing, breit < 0 ? -0.18 : 0.05), h: 0.8);
    if (breit > 0) {
      s.koerper(kreisPfad(Offset.zero, _u * 0.72), const Color(0xFFF4EDDC), h: 0, glanz: 0.2, tief: 0.1);
      for (var i = 0; i < 12; i++) {
        final d = Offset.fromDirection(i * math.pi / 6);
        s.strich(d * _u * 0.6, d * _u * 0.68, const Color(0xFF2A211C), i % 3 == 0 ? 0.7 : 0.35);
      }
      s
        ..strich(Offset.zero, Offset.fromDirection(-math.pi / 2 + (3 + 15 / 60) * math.pi / 6, _u * 0.38), const Color(0xFF1E1814), 1)
        ..strich(Offset.zero, Offset.fromDirection(-math.pi / 2 + (15 + (l.ruhig ? 0 : t / 60)) * math.pi / 30, _u * 0.56), const Color(0xFF1E1814), 0.6)
        ..kreis(Offset.zero, 0.8, _messing);
    } else {
      s.linie(Path()..addOval(Rect.fromCircle(center: Offset.zero, radius: _u * 0.8)), const Color(0x66402A12), 0.4);
    }
    c.restore();
    // Das Schloss sitzt am Rand.
    s
      ..metall(kreisPfad(_loch, 2.5), ton(_messing, 0.1), h: 0.6)
      ..kreis(_loch, 0.8, const Color(0xFF1C140E))
      ..koerper(eckPfad(_loch + const Offset(0, 1), 0.7, 1.8, 0.2), const Color(0xFF1C140E), h: 0);
    if (w('schluessel') < 1) {
      _schluessel(s, wo('schluessel', spiel, l), l.hand == 'schluessel' ? 0 : -math.pi / 2 + 0.05 * math.sin(t * 1.6));
    } else if (auf < 0.05) {
      _schluessel(s, _loch + const Offset(3.4, 0), 0, k: 1);
    }
    // Das Papier unterwegs und vor dem Licht.
    if (traegt || haengt) {
      final o = haengt ? _licht : wo('scheibe', spiel, l), nah = haengt ? 1.0 : (1 - (o - _licht).distance / (_licht - _uhr).distance).clamp(0.0, 1.0);
      final u = w('dreh'), gedreht = l.winkel['dreh'] ?? 0, winkel = haengt ? (gedreht >= 0 ? math.pi * (1 + u) : math.pi * (1 - u)) : math.pi;
      final r = ui.lerpDouble(_u * 0.86, _r, haengt ? 1 : nah)!, hell = haengt ? 1.0 : math.pow(nah, 3).toDouble() * 0.9;
      if (haengt) _sterne(c, winkel, t);
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..rotate(winkel);
      _papierbild(c, r, nacht, hell: hell, t: t);
      c.restore();
      if (haengt) {
        // Der Zeiger aus Draht: Unter ihm steht zwanzig vor zehn, die Mitte vom Nebel.
        s.metall(vieleck([_licht + Offset(-1.3, -_r * 1.1), _licht + Offset(1.3, -_r * 1.1), _licht + Offset(0, -_r * 0.965)]), const Color(0xFFD9583E), h: 0.5);
        void ring(String teil, double g, double mal) {
          if (w(teil) <= 0) return;
          final m = teile[teil]!.ort;
          s.linie(Path()..addOval(Rect.fromCenter(center: m, width: g * mal, height: g)), const Color(0xEEB02A1C), 0.55);
        }

        ring('einzeln', 4.6, 1);
        ring('haufen', 5, 1);
        if (w('luecke') > 0) {
          final von = -math.pi / 2 - 7.2 * math.pi / 30, bis = -math.pi / 2 + 6.6 * math.pi / 30, rr = _bei(_min(21, 40), _r).distance;
          final p = Path()..addArc(Rect.fromCircle(center: _licht, radius: rr), von, bis - von);
          s
            ..linie(p, const Color(0x55B02A1C), 3.6)
            ..linie(p, const Color(0xEEB02A1C), 0.5);
        }
      }
    }
  }

  /// Dieselben Löcher, groß an der Wand.
  void _sterne(Canvas c, double winkel, double t) {
    for (final (i, x) in nacht.indexed) {
      final o = _bei(x, _r), p = _licht + Offset.fromDirection(o.direction + winkel, o.distance * 2.05 + 3), a = 0.34 + 0.12 * math.sin(t * 1.9 + i * 2.3);
      c.drawCircle(p, 1.7, Paint()..shader = ui.Gradient.radial(p, 1.7, [Color.fromRGBO(255, 226, 160, a), Color.fromRGBO(255, 214, 140, a * 0.5), const Color(0x00FFD68C)], const [0, 0.4, 1]));
    }
  }
}
