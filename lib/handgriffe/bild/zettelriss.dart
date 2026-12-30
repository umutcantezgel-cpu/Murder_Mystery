import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../../stil/stil.dart';
import '../handgriff.dart';
import '../maschine_spiel.dart';
import 'geraet.dart' show maleHolz;
import 'maschinen.dart';
import 'stift.dart';

/// Ein Brief, der ein Zettel wird: knicken, mit dem Daumennagel darüber, wieder auf, abreißen, umdrehen, und dann mit brauner
/// Tinte auf die Rückseite schreiben. Die obere Hälfte bleibt liegen. Die Zeilen kommen aus der Szene (`zeilen`): zwei für
/// die obere Hälfte, zwei für die untere, zwei für die Rückseite.
class Zettelriss extends Maschinenbild {
  Zettelriss(Rect frei, Size g) : super(frei, g, const Size(50, 86), const Size(106, 60));

  /// Die Mitte vom Falz.
  Offset get _falz => hoch ? const Offset(25, 40) : const Offset(46, 29);
  Offset get _fass => hoch ? const Offset(41, 78) : const Offset(94, 14);
  Offset get _feder => hoch ? const Offset(6, 78) : const Offset(90, 42);
  double get _b => hoch ? 40 : 60;
  double get _h => hoch ? 27 : 22;

  /// Wohin die untere Hälfte rückt, wenn sie ab ist.
  Offset get _weg => Offset(hoch ? 0 : 1.5, hoch ? 3.4 : 3);

  @override
  late final teile = {
    'falz': Maschinenteil(_falz + Offset(0, _h - 3), weg: Offset(0, -_h * 1.5), griff: 9),
    'daumen': Maschinenteil(_falz + Offset(-_b / 2 + 4, 0), weg: Offset(_b - 8, 0), griff: 8),
    'riss': Maschinenteil(_falz + Offset(-_b / 2 + 3, 2), weg: Offset(_b - 6, 0), griff: 8),
    'wenden': Maschinenteil(_falz + _weg + Offset(0, _h / 2), griff: 11),
    'feder': Maschinenteil(_feder, weg: _fass - _feder + const Offset(0, -1), griff: 9, naehe: 8),
    'zeile1': Maschinenteil(_falz + _weg + Offset(-_b / 2 + 5, _h * 0.36), weg: Offset(_b - 12, -1.6), griff: 8),
    'zeile2': Maschinenteil(_falz + _weg + Offset(-_b / 2 + 5, _h * 0.72), weg: Offset(_b - 12, -1.6), griff: 8),
  };

  @override
  bool da(String teil, MaschinenSpiel s) => switch (teil) {
    'falz' => s.wert('riss') == 0,
    'daumen' => s.wert('falz') >= 1 && s.wert('daumen') < 1,
    'riss' => s.wert('daumen') >= 1 && s.wert('falz') <= 0.02 && s.wert('riss') < 1,
    'wenden' => s.wert('riss') >= 1 && s.wert('wenden') < 1,
    'zeile1' => s.wert('feder') >= 1 && s.wert('zeile1') < 1,
    'zeile2' => s.wert('zeile1') >= 1 && s.wert('zeile2') < 1,
    _ => true,
  };

  @override
  String klang(String teil) => switch (teil) { 'riss' => 'hand_blatt', 'daumen' => 'hand_kratzen', 'feder' => 'hand_platsch', 'zeile1' || 'zeile2' => 'feder', 'wenden' => 'zettel', _ => 'blatt' };

  static const _papier = Color(0xFFF3E8CD), _tinte = Color(0xFF74401F), _haut = Color(0xFFE0AE8E);

  @override
  void hinten(Canvas c, Rect alles) {
    final s = Stift(c, 1411), z = s.z;
    // Die lange Tafel, mit einem Tuch und den Krümeln von neun Leuten.
    maleHolz(s, Path()..addRect(alles.inflate(2)), const Color(0xFF7A4A2C), h: 0);
    final t = Path()..addRect(hoch ? Rect.fromLTRB(alles.left - 1, 6, alles.right + 1, alles.bottom + 2) : Rect.fromLTRB(4, alles.top - 2, 104, alles.bottom + 2));
    s.koerper(t, const Color(0xFFE6DCCA), h: 1, glanz: 0.12, tief: 0.12);
    c
      ..save()
      ..clipPath(t);
    for (var y = alles.top; y < alles.bottom; y += 1.1) {
      s.strich(Offset(alles.left, y), Offset(alles.right, y), const Color(0x0E604028), 0.2);
    }
    for (var i = 0; i < 6; i++) {
      final a = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom));
      s.linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + 12, a.dy + z.zwischen(-3, 3), a.dx + 26, a.dy + z.zwischen(-4, 4)), const Color(0x14604028), 1.6);
    }
    for (var i = 0; i < 34; i++) {
      final o = Offset(z.zwischen(alles.left, alles.right), z.zwischen(alles.top, alles.bottom)), r = z.zwischen(0.2, 0.55);
      s.koerper(s.klecks(o, r, r * 0.8, ecken: 6, eckig: true), const Color(0xFF4A2614), h: 0.14);
    }
    c.restore();
    _maleTasse(s, hoch ? const Offset(8, 9) : const Offset(9, 9), 6.4);
    _malePraline(s, hoch ? const Offset(42, 8.6) : const Offset(10, 47));
    _maleFass(c, s);
  }

  void _maleTasse(Stift s, Offset o, double r) {
    s
      ..koerper(kreisPfad(o, r * 1.5), const Color(0xFFF7F2E8), h: 0.7, glanz: 0.2)
      ..linie(kreisPfad(o, r * 1.36), const Color(0xFFB98A3A), 0.3)
      ..linie(Path()..addArc(Rect.fromCenter(center: o + Offset(r * 1.12, r * 0.4), width: r * 0.9, height: r * 0.8), -1.6, 3.4), const Color(0xFFF0E8DA), 1.1)
      ..koerper(kreisPfad(o, r), const Color(0xFFFAF5EA), h: 0.8, glanz: 0.3)
      ..koerper(kreisPfad(o, r * 0.84), const Color(0xFF5B2F1B), h: 0, glanz: 0.22, tief: 0.3)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: r * 0.6), 3.6, 1.2), const Color(0x66FFE0C0), 0.6);
  }

  /// Eine halbe Praline. Die andere Hälfte ist auch eine ganze.
  void _malePraline(Stift s, Offset o) {
    s
      ..koerper(s.klecks(o, 5, 4.2, unruhe: 0.05), const Color(0xFFA32B34), h: 0.4, glanz: 0.2)
      ..koerper(Path()..addArc(Rect.fromCircle(center: o + const Offset(-0.6, 0), radius: 3), math.pi * 0.5, math.pi)..close(), const Color(0xFF55291A), h: 0.8, glanz: 0.4)
      ..koerper(Path()..addArc(Rect.fromCircle(center: o + const Offset(1, 0.3), radius: 3), -math.pi * 0.5, math.pi)..close(), const Color(0xFF55291A), h: 0.8, glanz: 0.4)
      ..strich(o + const Offset(-0.7, -2.6), o + const Offset(-0.7, 2.6), const Color(0xFFE8C49A), 0.5)
      ..strich(o + const Offset(1.1, -2.3), o + const Offset(1.1, 2.9), const Color(0xFFE8C49A), 0.5);
  }

  void _maleFass(Canvas c, Stift s) {
    final o = _fass;
    s
      ..koerper(eckPfad(o, 12, 12, 2.4), const Color(0xFF9DB6B4), h: 1.4, glanz: 0.4, tief: 0.4)
      ..koerper(kreisPfad(o, 4.6), const Color(0xFFC3D4D0), h: 0.7, glanz: 0.5)
      ..koerper(kreisPfad(o, 3.4), const Color(0xFF3B1C0E), h: 0, glanz: 0.2)
      ..linie(Path()..addArc(Rect.fromCircle(center: o, radius: 2.4), 3.5, 1.1), const Color(0x88FFD8B0), 0.4)
      ..linie(Path()..moveTo(o.dx - 5, o.dy - 4.6)..lineTo(o.dx - 2, o.dy - 5), const Color(0xAAFFFFFF), 0.5);
  }

  final _satz = <String, TextPainter>{};

  TextPainter _wort(String t, double grad, Color f) => _satz['$t|$grad|${f.toARGB32()}'] ??= TextPainter(
    text: TextSpan(text: t, style: TextStyle(fontFamily: MSchriftFamilie.papierHand, fontSize: grad, height: 1, fontWeight: FontWeight.w600, color: f)),
    textDirection: TextDirection.ltr,
  )..layout();

  void _maleZeile(Canvas c, String t, Offset o, double breit, double grad, {double bis = 1}) {
    if (t.isEmpty || bis <= 0) return;
    final p = _wort(t, grad, _tinte), k = math.min(1.0, breit / p.width);
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-0.03)
      ..scale(k);
    if (bis < 1) c.clipRect(Rect.fromLTWH(-1, -grad, breit / k * bis + 1, grad * 3));
    p.paint(c, Offset.zero);
    c.restore();
  }

  @override
  void vorn(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final s = Stift(c, 1413), z = spiel.szene.worte('zeilen'), f = spiel.wert('falz'), riss = spiel.wert('riss'), ab = riss >= 1, gewendet = spiel.wert('wenden') >= 1;
    String zeile(int i) => i < z.length ? z[i] : '';
    final x = _b / 2, grad = hoch ? 3.9 : 4.7;
    // Die obere Hälfte bleibt, wo sie ist.
    c
      ..save()
      ..translate(_falz.dx, _falz.dy);
    final oben = _haelfte(-1, riss);
    s.schatten(oben, h: 0.8);
    _maleBlatt(c, s, oben);
    _maleZeile(c, zeile(0), Offset(-x + 4, -_h + 5), _b - 8, grad);
    _maleZeile(c, zeile(1), Offset(-x + 4, -_h + 5 + grad * 1.7), _b - 8, grad);
    c.restore();

    // Die untere: umgeklappt, halb abgerissen oder ganz für sich.
    final wackel = 0.4 * math.sin(l.t * 36) * (l.wackelt['riss'] ?? 0), dreh = ab ? 0.0 : -0.05 * riss;
    c
      ..save()
      ..translate(_falz.dx + (ab ? _weg.dx : 0) + wackel, _falz.dy + (ab ? _weg.dy : 0));
    if (f > 0.02 && !ab) {
      _maleKlappe(c, s, f, zeile);
    } else {
      // Beim Reißen hängt sie nur noch rechts am Blatt.
      if (!ab) {
        c
          ..translate(x, 0)
          ..rotate(dreh)
          ..translate(-x, 0);
      }
      final u = ab && gewendet && !l.ruhig ? (l.runde / 0.5).clamp(0.0, 1.0) : 1.0, breit = gewendet ? math.cos(math.pi * (1 - u)).abs().clamp(0.03, 1.0) : 1.0, hinten = gewendet && u > 0.5;
      c.scale(breit, 1);
      final p = _haelfte(1, riss);
      s.schatten(p, h: ab ? 1.2 : 0.8);
      _maleBlatt(c, s, p, hinten: hinten);
      if (hinten) {
        _maleZeile(c, zeile(4), Offset(-x + 4, _h * 0.36 - grad * 0.8), _b - 9, grad, bis: spiel.wert('zeile1'));
        _maleZeile(c, zeile(5), Offset(-x + 4, _h * 0.72 - grad * 0.8), _b - 9, grad, bis: spiel.wert('zeile2'));
      } else {
        _maleZeile(c, zeile(2), Offset(-x + 4, 3.4), _b - 8, grad);
        _maleZeile(c, zeile(3), Offset(-x + 4, 3.4 + grad * 1.7), _b - 8, grad);
      }
    }
    c.restore();
    if (spiel.wert('daumen') > 0 && !ab) s.strich(_falz + Offset(-x, 0), _falz + Offset(-x + _b * spiel.wert('daumen'), 0), const Color(0x885A3A1C), 0.3);
    final j = spiel.jetzt?.teil;
    if (j == 'daumen') _maleDaumen(s, _falz + Offset(-x + 4 + (_b - 8) * spiel.wert('daumen'), 0));
    if (j == 'riss') _maleDaumen(s, _falz + Offset(-x + 3 + (_b - 6) * riss, 1.4), zwei: true);
    _maleFeder(c, s, spiel, l, grad);
  }

  void _maleBlatt(Canvas c, Stift s, Path p, {bool hinten = false}) {
    final b = p.getBounds(), f = hinten ? ton(_papier, 0.12) : _papier;
    c.drawPath(p, Paint()..shader = ui.Gradient.linear(b.topLeft, b.bottomRight, [ton(f, 0.3), f, ton(f, -0.1)], const [0, 0.5, 1]));
    c
      ..save()
      ..clipPath(p);
    final q = Stift(c, hinten ? 1421 : 1423);
    for (var i = 0; i < 60; i++) {
      final o = Offset(q.z.zwischen(b.left, b.right), q.z.zwischen(b.top, b.bottom));
      q.strich(o, o + Offset(q.z.zwischen(-1, 1), q.z.zwischen(-0.4, 0.4)), i.isEven ? const Color(0x12503A20) : const Color(0x30FFFFFF), 0.08);
    }
    c.restore();
    s.linie(p, ton(f, -0.4).withValues(alpha: 0.5), 0.12);
  }

  late final _zacken = [for (var i = 0; i <= 40; i++) 0.45 * math.sin(i * 2.1) * math.sin(i * 0.7) + (i % 3) * 0.12];

  /// Die obere (-1) oder untere (1) Hälfte. So weit, wie gerissen ist, hat der Falz einen unruhigen Rand.
  Path _haelfte(int seite, double riss) {
    final x = _b / 2, p = Path()..moveTo(-x, seite * _h)..lineTo(-x, _zacken[0] * (riss > 0 ? 1 : 0));
    for (var i = 1; i <= 40; i++) {
      final u = i / 40;
      p.lineTo(-x + _b * u, u <= riss ? _zacken[i] : 0);
    }
    return p
      ..lineTo(x, seite * _h)
      ..close();
  }

  /// Der untere Teil, nach oben geklappt.
  void _maleKlappe(Canvas c, Stift s, double f, String Function(int) zeile) {
    final x = _b / 2, k = math.cos(f * math.pi), y = _h * k, d = 2.4 * math.sin(f * math.pi);
    final p = Path()..addPolygon([Offset(-x, 0), Offset(x, 0), Offset(x + d, y - d), Offset(-x - d, y - d)], true);
    s.schatten(p, h: 0.6 + 2.4 * math.sin(f * math.pi));
    _maleBlatt(c, s, p, hinten: k < 0);
    if (k > 0) {
      final grad = hoch ? 3.9 : 4.7;
      c
        ..save()
        ..scale(1, k);
      _maleZeile(c, zeile(2), Offset(-x + 4, 3.4), _b - 8, grad);
      _maleZeile(c, zeile(3), Offset(-x + 4, 3.4 + grad * 1.7), _b - 8, grad);
      c.restore();
    } else {
      c.drawPath(p, Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, y), const [Color(0x33604020), Color(0x00604020)], const [0, 0.25]));
    }
  }

  /// Ein Daumen. Beim Reißen sind es zwei Finger.
  void _maleDaumen(Stift s, Offset o, {bool zwei = false}) {
    final q = o + const Offset(0.4, 1);
    if (zwei) s.koerper(gedreht(eckPfad(const Offset(0, 9), 5.2, 20, 2.6), 0.5, q + const Offset(3.4, 1)), ton(_haut, -0.08), h: 1.2, glanz: 0.18);
    s
      ..koerper(gedreht(eckPfad(const Offset(0, 9.4), 6.4, 21, 3.2), -0.35, q), _haut, h: 1.6, glanz: 0.22, tief: 0.26)
      ..koerper(gedreht(eckPfad(const Offset(0, 1.6), 3.8, 4, 1.7), -0.35, q), const Color(0xFFF3CDB6), h: 0, glanz: 0.4)
      ..linie(gedreht(Path()..moveTo(-1.6, 3.6)..quadraticBezierTo(0, 4.3, 1.6, 3.6), -0.35, q), const Color(0x66904A30), 0.24)
      ..linie(gedreht(Path()..moveTo(-2, 9)..quadraticBezierTo(0, 9.7, 2, 9), -0.35, q), const Color(0x44904A30), 0.26);
  }

  void _maleFeder(Canvas c, Stift s, MaschinenSpiel spiel, Maschinenlage l, double grad) {
    var o = wo('feder', spiel, l);
    final j = spiel.jetzt?.teil;
    if (j == 'zeile1' || j == 'zeile2') {
      final t = teile[j]!;
      o = t.ort + t.weg * spiel.wert(j!) + Offset(0, spiel.wert(j) > 0 ? 0.5 * math.sin(spiel.wert(j) * 60) : 0);
    } else if (spiel.wert('zeile2') >= 1) {
      o = _fass + const Offset(0, -1);
    }
    c
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(hoch && o == _feder ? -0.12 : -0.95);
    s
      ..koerper(eckPfad(const Offset(14, 0), 20, 1.5, 0.7), const Color(0xFF8A2F2A), h: 1.2, glanz: 0.4)
      ..metall(eckPfad(const Offset(4.4, 0), 3, 1.8, 0.4), const Color(0xFFC9A04A), h: 0.7)
      ..metall(Path()..moveTo(-0.2, 0)..quadraticBezierTo(1.6, -1.1, 3.4, -0.8)..lineTo(3.4, 0.8)..quadraticBezierTo(1.6, 1.1, -0.2, 0)..close(), const Color(0xFFA9AEB2), h: 0.5);
    if (spiel.wert('feder') >= 1) s.koerper(Path()..moveTo(-0.3, 0)..quadraticBezierTo(0.8, -0.8, 1.9, -0.6)..lineTo(1.9, 0.6)..quadraticBezierTo(0.8, 0.8, -0.3, 0)..close(), const Color(0xFF3B1C0E), h: 0, glanz: 0.3);
    c.restore();
  }

  @override
  void licht(Canvas c, MaschinenSpiel spiel, Maschinenlage l) {
    final o = ecke + (_falz + Offset(hoch ? -6 : -12, -10)) * m;
    c
      ..drawRect(Offset.zero & g, Paint()..shader = ui.Gradient.radial(o, 88 * m, const [Color(0x00281408), Color(0x77281408)], const [0.35, 1]))
      ..drawCircle(o, 60 * m, Paint()..blendMode = BlendMode.plus..shader = ui.Gradient.radial(o, 60 * m, const [Color(0x10FFD9A0), Color(0x00FFD9A0)]));
  }
}
