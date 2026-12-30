import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../maschine_spiel.dart';
import 'maschinen.dart';
import 'stift.dart';

/// Der Bauch vom großen Schokoladenkessel mit seinem Hahn, von vorn. Das Rad geht so schwer, dass man sich mit der Brust
/// dagegenstemmt. Dahinter klebt etwas in der Schokolade: warm machen, herausziehen, blank reiben und umdrehen.
class GrosserHahn extends Maschinenbild {
  GrosserHahn(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  Offset get _rad => hoch ? const Offset(25, 27) : const Offset(38, 25);
  double get _r => hoch ? 14 : 15;

  /// Wo der Knopf klebt, unten rechts hinter dem Rad, und wo er am Ende liegt.
  Offset get _klebt => _rad + (hoch ? const Offset(9, 20) : const Offset(15, 17));
  Offset get _tuch => hoch ? const Offset(16, 70) : const Offset(86, 41);
  Offset get _haken => hoch ? const Offset(43, 72) : const Offset(97, 12);

  static const double _k = 6.2;

  @override
  late final teile = {
    'rad': Maschinenteil(_rad, griff: _r + 2),
    'laterne': Maschinenteil(_haken, weg: _klebt + const Offset(1, 9) - _haken, griff: 7, naehe: 10),
    'waerme': Maschinenteil(_klebt, griff: 7),
    'knopf': Maschinenteil(_klebt, weg: _tuch - _klebt, griff: 6.5, naehe: 12),
    'reiben': Maschinenteil(_tuch, griff: 8, flecken: [
      for (var y = -4.5; y <= 4.5; y += 2.25)
        for (var x = -4.5; x <= 4.5; x += 2.25)
          if (x * x + y * y < 26) _tuch + Offset(x, y),
    ]),
    'wenden': Maschinenteil(_tuch, griff: 8),
    'glocke': Maschinenteil(_rad + Offset(hoch ? 0 : 0, -_r - 6), griff: 4.5),
  };

  @override
  double get lappen => 3.6;

  @override
  bool da(String teil, MaschinenSpiel s) {
    if (teil == 'glocke') return true;
    final i = s.schritte.indexWhere((x) => x.teile.contains(teil));
    return i >= 0 && switch (teil) { 'rad' => s.wert('rad') < 1, 'laterne' => s.wert('laterne') < 1, _ => i <= s.stand };
  }

  @override
  String klang(String teil) => switch (teil) {
    'laterne' => 'regung_glas',
    'knopf' => 'muenze',
    'glocke' => 'gloeckchen',
    _ => 'rasten',
  };

  @override
  String antwort(String teil) => teil == 'glocke' ? 'gloeckchen' : 'ruettel';

  @override
  String wischklang(String teil) => 'hand_streichen';

  static const _kupfer = Color(0xFFB8693C), _schoko = Color(0xFF43241A), _messing = Color(0xFFD9A441);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 811), z = s.z;
    c.drawRect(alles, Paint()..color = const Color(0xFF7F8B86));
    // Kacheln an der Wand.
    for (var y = alles.top; y < alles.bottom; y += 6.4) {
      for (var x = alles.left; x < alles.right; x += 6.4) {
        s.koerper(eckPfad(Offset(x + 3.2, y + 3.2), 6.1, 6.1, 0.4), Color.lerp(const Color(0xFFC9D2CC), const Color(0xFFA9B5AE), z.naechste())!, h: 0, glanz: 0.16, tief: 0.1, kante: 0.1);
      }
    }
    final boden = hoch ? 56.0 : 50.0;
    // Der Bauch vom Kessel, aus Kupfer, mit Nieten.
    final b = Path()
      ..moveTo(_rad.dx - 60, alles.top - 2)
      ..lineTo(_rad.dx + (hoch ? 60 : 42), alles.top - 2)
      ..cubicTo(_rad.dx + (hoch ? 58 : 42), _rad.dy + 6, _rad.dx + 22, _rad.dy + 17, _rad.dx, _rad.dy + 17)
      ..cubicTo(_rad.dx - 30, _rad.dy + 17, _rad.dx - 58, _rad.dy + 6, _rad.dx - 60, alles.top - 2)
      ..close();
    s.schatten(b, h: 3, staerke: 0.6);
    final r = b.getBounds();
    c.drawPath(b, Paint()..shader = ui.Gradient.linear(r.topLeft, r.bottomRight, [ton(_kupfer, -0.25), ton(_kupfer, 0.3), _kupfer, ton(_kupfer, -0.5)], const [0, 0.34, 0.6, 1]));
    c
      ..save()
      ..clipPath(b);
    for (var i = 0; i < 46; i++) {
      final o = Offset(z.zwischen(r.left, r.right), z.zwischen(r.top, r.bottom));
      s.hauch(o, z.zwischen(2, 5), i.isEven ? const Color(0x18FFD9B0) : const Color(0x1A3A1404));
    }
    for (var x = r.left + 3; x < r.right; x += 5.2) {
      s.metall(kreisPfad(Offset(x, _rad.dy - 14.5 + math.pow((x - _rad.dx) / 40, 2) * -4), 0.8), ton(_kupfer, 0.1), h: 0.4);
    }
    c.restore();
    s.linie(b, ton(_kupfer, -0.6), 0.3);
    // Der Boden, und darauf die Kante der Schokolade, die Valentin noch nicht abgehoben hat.
    c.drawRect(Rect.fromLTRB(alles.left, boden, alles.right, alles.bottom), Paint()..shader = ui.Gradient.linear(Offset(0, boden), Offset(0, alles.bottom), const [Color(0xFF7A6A54), Color(0xFF3E3226)]));
    for (var x = alles.left; x < alles.right; x += 12) {
      s.strich(Offset(x, boden), Offset(x + (x - 40) * 0.5, alles.bottom), const Color(0x44251A10), 0.3);
    }
    // Der Stutzen unter dem Rad.
    s
      ..metall(eckPfad(_rad + const Offset(0, 15.5), 11, 9, 1), ton(_messing, -0.18), h: 1.4)
      ..metall(eckPfad(_rad + const Offset(0, 21), 8, 5, 0.6), ton(_messing, -0.3), h: 0.8)
      ..koerper(ovalPfad(_rad + const Offset(0, 23.6), 6.6, 1.7), const Color(0xFF22120B), h: 0);
    // Was herauslief, wurde an der Wand hart: ein Wulst mit Nasen.
    final w = Path()
      ..moveTo(_rad.dx - 5, _rad.dy + 23)
      ..cubicTo(_rad.dx - 6, boden - 2, _rad.dx - 20, boden + 1, _rad.dx - 30, boden + 2.4)
      ..lineTo(_rad.dx + 34, boden + 2.4)
      ..cubicTo(_rad.dx + 27, boden - 1, _klebt.dx + 9, _klebt.dy + 6, _klebt.dx + 6, _klebt.dy - 3)
      ..cubicTo(_klebt.dx + 3, _klebt.dy - 8, _klebt.dx - 5, _klebt.dy - 6, _klebt.dx - 5, _klebt.dy)
      ..cubicTo(_klebt.dx - 6, _klebt.dy + 3, _rad.dx + 5, _rad.dy + 27, _rad.dx + 4.4, _rad.dy + 23)
      ..close();
    s.koerper(w, _schoko, h: 1, glanz: 0.28, tief: 0.24, kante: 0.2);
    s
      ..linie(Path()..moveTo(_rad.dx - 3, _rad.dy + 25)..quadraticBezierTo(_rad.dx - 5, boden - 2, _rad.dx - 15, boden + 0.4), const Color(0x55FFE6CC), 0.8)
      ..linie(Path()..moveTo(_klebt.dx - 2, _klebt.dy - 4.4)..quadraticBezierTo(_klebt.dx + 2.6, _klebt.dy - 6, _klebt.dx + 4.6, _klebt.dy - 1), const Color(0x55FFE6CC), 0.7);
    // Ein sauberes Tuch.
    c
      ..save()
      ..translate(_tuch.dx, _tuch.dy)
      ..rotate(-0.07);
    final t = s.blatt(hoch ? 27 : 29, 22, wellig: 0.5);
    s.koerper(t, const Color(0xFFF0EBDD), h: 0.8, glanz: 0.1, tief: 0.12, kante: 0.12);
    for (final v in const [-9.2, -8.0]) {
      s.strich(Offset(-13, v), Offset(13, v + 0.2), const Color(0x99B4553A), 0.35);
    }
    s.linie(Path()..moveTo(-13, 2)..quadraticBezierTo(0, 0.4, 13, 3), const Color(0x1F3A2A1A), 0.8);
    c.restore();
    // Der Haken für die Laterne.
    if (!hoch) s.strang(Path()..moveTo(_haken.dx, _haken.dy - 11)..quadraticBezierTo(_haken.dx + 2.6, _haken.dy - 9, _haken.dx, _haken.dy - 7), const Color(0xFF3E3A36), 0.9, h: 0.6);
  }

  /// Ein Westenknopf aus Messing: vorn eine kleine Flamme, hinten zwei Löcher mit Bindfaden.
  static void maleFlammenknopf(Stift s, double r, {bool hinten = false, double schmutz = 0}) {
    s
      ..metall(kreisPfad(Offset.zero, r), _messing, h: r * 0.16, kante: r * 0.03)
      ..linie(kreisPfad(Offset.zero, r * 0.84), ton(_messing, -0.4), r * 0.05)
      ..linie(kreisPfad(Offset(-r * 0.02, -r * 0.03), r * 0.84), ton(_messing, 0.4).withValues(alpha: 0.7), r * 0.025);
    if (hinten) {
      s.koerper(kreisPfad(Offset.zero, r * 0.72), ton(_messing, -0.26), h: 0, glanz: 0.1, tief: 0.3, kante: 0);
      for (final x in [-r * 0.2, r * 0.2]) {
        s.kreis(Offset(x, 0), r * 0.1, const Color(0xFF2A1A0A));
      }
      const g = Color(0xFFD9C79A);
      s
        ..strang(Path()..moveTo(-r * 0.2, 0)..quadraticBezierTo(0, -r * 0.12, r * 0.2, 0), g, r * 0.12, h: 0.2)
        ..strang(Path()..moveTo(r * 0.2, 0)..cubicTo(r * 0.5, r * 0.3, r * 0.4, r * 0.9, r * 0.75, r * 1.25), g, r * 0.09, h: 0.3)
        ..strang(Path()..moveTo(-r * 0.2, 0)..cubicTo(-r * 0.3, r * 0.5, 0, r * 0.8, -r * 0.2, r * 1.3), g, r * 0.09, h: 0.3);
      for (final (x, y) in [(0.75, 1.25), (-0.2, 1.3)]) {
        for (var i = -1; i <= 1; i++) {
          s.strich(Offset(x * r, y * r), Offset((x + 0.07 * i) * r, (y + 0.16) * r), g, r * 0.03);
        }
      }
      return;
    }
    final f = Path()
      ..moveTo(0, r * 0.56)
      ..cubicTo(-r * 0.52, r * 0.5, -r * 0.5, -r * 0.02, -r * 0.2, -r * 0.2)
      ..cubicTo(-r * 0.2, r * 0.02, -r * 0.08, r * 0.02, -r * 0.02, -r * 0.08)
      ..cubicTo(r * 0.06, -r * 0.3, -r * 0.1, -r * 0.44, r * 0.06, -r * 0.62)
      ..cubicTo(r * 0.12, -r * 0.34, r * 0.5, -r * 0.1, r * 0.42, r * 0.22)
      ..cubicTo(r * 0.36, r * 0.48, r * 0.16, r * 0.56, 0, r * 0.56)
      ..close();
    s
      ..linie(f.shift(Offset(r * 0.03, r * 0.04)), ton(_messing, 0.55), r * 0.07)
      ..koerper(f, ton(_messing, -0.34), h: 0, glanz: 0.2, tief: 0.3, kante: r * 0.03)
      ..linie(Path()..moveTo(0, r * 0.42)..cubicTo(-r * 0.2, r * 0.3, -r * 0.06, r * 0.1, r * 0.06, 0)..cubicTo(r * 0.04, r * 0.16, r * 0.26, r * 0.24, r * 0.12, r * 0.4), ton(_messing, 0.3), r * 0.05);
    s.linie(Path()..addArc(Rect.fromCircle(center: Offset.zero, radius: r * 0.92), math.pi * 1.05, math.pi * 0.5), const Color(0xAAFFFFFF), r * 0.05);
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 813), warm = spiel.jetzt?.teil == 'waerme' ? (spiel.wartet / spiel.jetzt!.sek).clamp(0.0, 1.0) : spiel.wert('waerme') > 0 || spiel.wert('knopf') > 0 ? 1.0 : 0.0;
    // Die Glocke über dem Rad.
    final g = teile['glocke']!.ort, schwingt = l.ruhig ? 0.0 : 0.35 * math.sin(l.t * 16) * (l.wackelt['glocke'] ?? 0);
    s.strich(g + const Offset(0, -6), g + const Offset(0, -3), const Color(0xFF4A3A26), 0.6);
    c
      ..save()
      ..translate(g.dx, g.dy - 3)
      ..rotate(schwingt);
    s
      ..metall(Path()..moveTo(-1, 0)..cubicTo(-2.2, 1.2, -1.9, 3.4, -3.4, 5)..lineTo(3.4, 5)..cubicTo(1.9, 3.4, 2.2, 1.2, 1, 0)..close(), _messing, h: 0.8)
      ..metall(kreisPfad(const Offset(0, 5.6), 0.9), ton(_messing, -0.2), h: 0.3);
    c.restore();
    // Was hinter dem Rad klebt. Erst sieht man nur ein Stück Rand.
    if (spiel.wert('knopf') <= 0 && l.frei['knopf'] == null) {
      c
        ..save()
        ..translate(_klebt.dx, _klebt.dy);
      if (warm > 0) s.hauch(Offset.zero, 6.5, Color.fromRGBO(255, 196, 120, 0.4 * warm));
      c
        ..rotate(0.5)
        ..save()
        ..scale(1, 0.8);
      maleFlammenknopf(s, 2.6);
      c.restore();
      // Die Schokolade darüber, die weich wird und wegläuft.
      final d = s.klecks(Offset(-0.5 + 1.4 * warm, 0.9 + 2.2 * warm), 3.1, 2.5 - 1.3 * warm, unruhe: 0.12);
      s.koerper(d, ton(_schoko, 0.05 + 0.1 * warm), h: 0.4, glanz: 0.3 + 0.3 * warm, tief: 0.2);
      c.restore();
    }
    _maleRad(c, s, spiel, l);
    // Der Knopf, unterwegs oder auf dem Tuch, wo man ihn groß sieht.
    final frei = l.frei['knopf'], am = spiel.wert('knopf') >= 1;
    if (am || frei != null) {
      final o = wo('knopf', spiel, l), nah = am ? 1.0 : (1 - (o - _tuch).distance / (_klebt - _tuch).distance).clamp(0.0, 1.0);
      final w = spiel.wert('wenden'), dreht = spiel.geschafft || w >= 1;
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..scale((2.8 + (_k - 2.8) * nah) / _k)
        ..rotate(am ? 0.12 : 0.5);
      maleFlammenknopf(s, _k, hinten: dreht);
      if (!dreht) {
        // Schokolade, bis sie weggerieben ist.
        final sauber = spiel.sauber['reiben'] ?? const <int>{}, z = s.z;
        for (final (i, f) in teile['reiben']!.flecken.indexed) {
          final p = s.klecks(f - _tuch + Offset(z.zwischen(-0.6, 0.6), z.zwischen(-0.6, 0.6)), 1.9, 1.7, unruhe: 0.2);
          if (spiel.wert('reiben') < 1 && !sauber.contains(i)) c.drawPath(p, Paint()..color = ton(_schoko, 0.04 * (i % 4)).withValues(alpha: 0.94));
        }
      }
      c.restore();
    }
    // Die Laterne.
    final o = wo('laterne', spiel, l) + Offset(0.5 * math.sin(l.t * 40) * (l.wackelt['laterne'] ?? 0), 0);
    if (spiel.wert('knopf') >= 1 && spiel.wert('laterne') >= 1) {
      _maleLaterne(c, s, _haken, l);
    } else {
      _maleLaterne(c, s, o, l);
    }
    if (spiel.jetzt?.art == Bedienung.wischen && l.hand == 'reiben') {
      final q = (l.lampe - ecke) / m;
      s.koerper(s.klecks(q, 4.2, 3.4, ecken: 9, unruhe: 0.12), const Color(0xFFE6DFCC), h: 1.2, glanz: 0.12, tief: 0.24);
    }
  }

  void _maleRad(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l) {
    final w = (l.winkel['rad'] ?? 0) * 0.35 + 0.5 * math.sin(l.t * 40) * 0.02 * (l.wackelt['rad'] ?? 0), rot = const Color(0xFF9A2F24);
    c
      ..save()
      ..translate(_rad.dx, _rad.dy)
      ..rotate(w + (spiel.wert('rad') >= 1 ? 0.6 : 0));
    final ring = Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: _r))
      ..addOval(Rect.fromCircle(center: Offset.zero, radius: _r - 2.7));
    s.schatten(ring, h: 2.6, staerke: 0.55);
    for (var i = 0; i < 5; i++) {
      final d = i * 2 * math.pi / 5 - math.pi / 2;
      s.koerper(gedreht(Path()..moveTo(2.6, -1.7)..lineTo(_r - 2, -1)..lineTo(_r - 2, 1)..lineTo(2.6, 1.7)..close(), d), rot, h: 1.8, glanz: 0.3, tief: 0.35);
    }
    s.koerper(ring, rot, h: 0, glanz: 0.35, tief: 0.4, kante: 0.24);
    for (var i = 0; i < 15; i++) {
      final d = Offset.fromDirection(i * 2 * math.pi / 15, _r - 1.35);
      s.hauch(d, 1, const Color(0x33FFE0D0));
    }
    s
      ..metall(kreisPfad(Offset.zero, 4.1), _messing, h: 1.4)
      ..metall(vieleck([for (var i = 0; i < 6; i++) Offset.fromDirection(i * math.pi / 3, 2.1)]), ton(_messing, -0.12), h: 0.7);
    c.restore();
  }

  void _maleLaterne(Canvas c, Stift s, Offset o, Maschinenlage l) {
    final f = l.ruhig ? 1.0 : 0.94 + 0.06 * math.sin(l.t * 9) * math.sin(l.t * 3.1);
    s
      ..hauch(o, 15, Color.fromRGBO(255, 196, 110, 0.28 * f))
      ..strang(Path()..moveTo(o.dx - 3.4, o.dy - 4)..cubicTo(o.dx - 3, o.dy - 9.4, o.dx + 3, o.dy - 9.4, o.dx + 3.4, o.dy - 4), const Color(0xFF6E6A62), 0.7)
      ..metall(vieleck([o + const Offset(-4.4, -3), o + const Offset(-1.6, -6), o + const Offset(1.6, -6), o + const Offset(4.4, -3)]), const Color(0xFF7A766C), h: 0.8)
      ..koerper(eckPfad(o + const Offset(0, 0.8), 7, 7.6, 0.3), const Color(0xFFE59A3C), h: 0.8, glanz: 0.3, tief: 0.3)
      ..hauch(o + const Offset(0, 1.4), 3.6 * f, const Color(0xFFFFF4D2))
      ..strich(o + const Offset(0, -3), o + const Offset(0, 4.6), const Color(0xFF6E6A62), 0.6)
      ..metall(eckPfad(o + const Offset(0, 5.4), 8.8, 2, 0.4), const Color(0xFF7A766C), h: 0.8);
  }
}
