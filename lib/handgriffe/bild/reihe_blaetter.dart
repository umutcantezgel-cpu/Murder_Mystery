import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../../game/scene/figure_painter.dart';
import '../bilderreihe_spiel.dart';
import 'stift.dart';

/// Blätter aus einem Zeichenblock: jemand, der wartet, und daneben ein Eimer, in den es tropft. Alles mit Buntstift,
/// dreißig breit, achtunddreißig hoch.
abstract final class Reihenblaetter {
  static final _figuren = FigurePainter();
  static const _blei = Color(0xFF4A4650), _wasser = Color(0xFF3F86C4), _boden = 32.0;

  static void male(Canvas c, Reihenbild b, int i, LookDef? Function(String) look) {
    final s = Stift(c, 11 + i * 5);
    // Der Saal, schnell hingeworfen: Fußleiste, eine Säule, ein Bilderrahmen.
    _zug(s, [const Offset(1, 28.4), const Offset(29, 28)], const Color(0x774A4650));
    _zug(s, [const Offset(1, 29.2), const Offset(29, 28.9)], const Color(0x554A4650));
    for (var k = 0; k < 16; k++) {
      _zug(s, [Offset(2 + k * 1.75, 31.4 + (k % 3) * 1.4), Offset(5 + k * 1.75, 30.9 + (k % 3) * 1.4)], const Color(0x33806A50));
    }
    _zug(s, const [Offset(18.6, 4), Offset(27.4, 3.8), Offset(27.2, 12.4), Offset(18.8, 12.6), Offset(18.6, 4)], const Color(0x994A4650));
    _zug(s, const [Offset(19.6, 5), Offset(26.4, 4.9), Offset(26.2, 11.4), Offset(19.8, 11.5), Offset(19.6, 5)], const Color(0x664A4650));
    for (var k = 0; k < 9; k++) {
      _zug(s, [Offset(20 + k * 0.7, 11.2), Offset(20.6 + k * 0.7, 5.4 + (k % 4) * 1.1)], [const Color(0x66C89A4A), const Color(0x665A8A6A), const Color(0x66A85A4A)][(k + i) % 3], breite: 0.3);
    }
    _eimer(c, s, b.wasser);
    // Wer da wartet.
    final wer = look(b.wer) ?? LookDef(coat: const ['#5a6a8a', '#8a5a6a', '#5a7a5a', '#8a7a4a'][i % 4], outfit: i.isOdd ? 'dress' : 'suit');
    _mensch(c, s, b.motiv, wer);
    // Die weiße Hand am Rand. Milo hat sie mitgemalt, weil sie da war.
    if (b.hand) _handschuh(s, 17.5 + i * 0.5);
    if (b.rand) {
      // Ganz klein am Rand steht etwas.
      s.schrift(const Rect.fromLTWH(1.8, 6.4, 5, 3.2), 3, const Color(0xBB4A4650), breite: 0.12);
    }
    if (b.fleck) {
      // Dieses hier ist auf den Käse gefallen.
      c.drawPath(s.klecks(const Offset(25.4, 35.4), 3, 2.1), Paint()..color = const Color(0x55E8B83A));
      s.linie(s.klecks(const Offset(25.4, 35.4), 3, 2.1), const Color(0x66C08A20), 0.16);
    }
    // Gerissene Löcher von der Spirale, oben.
    for (var x = 2.0; x < 29; x += 1.9) {
      s.kreis(Offset(x, 1.15), 0.36, const Color(0x668A7A60));
    }
  }

  /// Ein Strich mit dem Stift, nie ganz gerade.
  static void _zug(Stift s, List<Offset> o, Color f, {double breite = 0.2}) {
    final p = Path()..moveTo(o.first.dx, o.first.dy);
    for (var k = 1; k < o.length; k++) {
      final a = o[k - 1], e = o[k], m = Offset.lerp(a, e, 0.5)! + Offset(s.z.zwischen(-0.18, 0.18), s.z.zwischen(-0.18, 0.18));
      p.quadraticBezierTo(m.dx, m.dy, e.dx + s.z.zwischen(-0.1, 0.1), e.dy + s.z.zwischen(-0.1, 0.1));
    }
    s.linie(p, f, breite);
  }

  static void _eimer(Canvas c, Stift s, double voll) {
    const o = Offset(22.6, _boden), h = 8.6, unten = 2.9, oben = 3.9;
    double halb(double t) => unten + (oben - unten) * t;
    final wand = vieleck([o + const Offset(-unten, 0), o + const Offset(-oben, -h), o + const Offset(oben, -h), o + const Offset(unten, 0)]);
    if (voll > 1) {
      // Er hat aufgegeben.
      final pf = s.klecks(o + const Offset(-1.2, 1), 9, 2.5, unruhe: 0.14);
      c.drawPath(pf, Paint()..color = _wasser.withValues(alpha: 0.3));
      s.linie(pf, _wasser, 0.28);
      for (final (x, r) in const [(-5.0, 1.0), (2.0, 1.4), (-1.0, 0.8)]) {
        s.linie(ovalPfad(o + Offset(x, 1.2), r * 2, r * 0.7), _wasser.withValues(alpha: 0.7), 0.16);
      }
    }
    c.drawPath(wand, Paint()..color = const Color(0x22707A88));
    final t = voll.clamp(0.0, 1.0);
    if (t > 0) {
      // Milo malt, was drin ist, auch wenn man es von der Seite nicht sieht.
      final y = o.dy - h * t, w = halb(t), nass = vieleck([o + const Offset(-unten, 0), Offset(o.dx - w, y), Offset(o.dx + w, y), o + const Offset(unten, 0)]);
      c
        ..drawPath(nass, Paint()..color = _wasser.withValues(alpha: 0.32))
        ..save()
        ..clipPath(nass);
      for (var x = -14.0; x < 6; x += 0.62) {
        _zug(s, [o + Offset(x, 0.4), o + Offset(x + h, -h - 0.4)], _wasser.withValues(alpha: 0.75), breite: 0.24);
      }
      c.restore();
      final welle = Path()..moveTo(o.dx - w, y);
      for (var k = 0; k < 6; k++) {
        final a = o.dx - w + (k + 0.5) * w / 3, e = o.dx - w + (k + 1) * w / 3;
        welle.quadraticBezierTo(a, y + (k.isEven ? -0.35 : 0.35), e, y);
      }
      s.linie(welle, const Color(0xFF2A6CA8), 0.34);
    }
    // Der Rand als Oval, zwei Reifen und der Henkel.
    for (final d in const [Offset.zero, Offset(0.12, -0.1)]) {
      _zug(s, [o + const Offset(-unten, 0) + d, o + const Offset(-oben, -h) + d], _blei, breite: 0.28);
      _zug(s, [o + const Offset(unten, 0) + d, o + const Offset(oben, -h) + d], _blei, breite: 0.28);
      _zug(s, [o + const Offset(-unten, 0) + d, o + const Offset(0, 0.4) + d, o + const Offset(unten, 0) + d], _blei, breite: 0.28);
    }
    s
      ..linie(ovalPfad(o + const Offset(0, -h), oben * 2, 1.7), _blei, 0.28)
      ..linie(Path()..moveTo(o.dx - oben, o.dy - h)..quadraticBezierTo(o.dx - 4.6, o.dy - h - 5.4, o.dx + 0.4, o.dy - h - 4.8)..quadraticBezierTo(o.dx + 5, o.dy - h - 4.4, o.dx + oben, o.dy - h), _blei.withValues(alpha: 0.7), 0.22);
    if (voll > 1) {
      for (final x in const [-3.4, 1.6, 3.5]) {
        _zug(s, [o + Offset(x, -h + 0.6), o + Offset(x * 0.86, -h * 0.5), o + Offset(x * 0.8, -0.3)], _wasser, breite: 0.5);
      }
    }
    // Der Tropfen, jedes Mal mit angezeichnet, und „Plitsch“ als Strahlenkranz.
    final q = o + Offset(0.4, -h - 7.6);
    c.drawPath(
      Path()
        ..moveTo(q.dx, q.dy - 1.1)
        ..quadraticBezierTo(q.dx + 1, q.dy + 0.5, q.dx, q.dy + 0.9)
        ..quadraticBezierTo(q.dx - 1, q.dy + 0.5, q.dx, q.dy - 1.1),
      Paint()..color = _wasser,
    );
    for (final (a, r) in const [(-0.5, 3.0), (0.0, 3.4), (0.5, 3.0)]) {
      final m = o + const Offset(0.4, -h - 0.2);
      _zug(s, [m + Offset(math.sin(a) * 1.6, -math.cos(a) * 1.6), m + Offset(math.sin(a) * r, -math.cos(a) * r)], _wasser.withValues(alpha: 0.8), breite: 0.22);
    }
  }

  static void _handschuh(Stift s, double y) {
    final p = Path()
      ..moveTo(0, y)
      ..lineTo(2.2, y - 0.2)
      ..quadraticBezierTo(4.4, y - 0.4, 4.9, y + 0.4)
      ..quadraticBezierTo(5.1, y + 0.9, 4.2, y + 0.9)
      ..quadraticBezierTo(5.2, y + 1.3, 4.6, y + 1.8)
      ..quadraticBezierTo(5, y + 2.4, 4, y + 2.5)
      ..quadraticBezierTo(4, y + 3.1, 3, y + 3)
      ..lineTo(2.1, y + 2.9)
      ..lineTo(0, y + 3.1);
    s.c.drawPath(Path.from(p)..close(), Paint()..color = const Color(0xFFFFFFFF));
    s
      ..linie(p, _blei, 0.26)
      ..linie(Path()..moveTo(1.5, y - 0.1)..lineTo(1.4, y + 3), _blei, 0.22)
      ..linie(Path()..moveTo(2.4, y - 0.2)..quadraticBezierTo(2.6, y - 1.5, 3.6, y - 1.2)..quadraticBezierTo(4, y - 0.8, 3.4, y - 0.3), _blei, 0.24);
    for (var k = 0; k < 4; k++) {
      s.strich(Offset(0, y + 0.4 + k * 0.7), Offset(1.3, y + 0.2 + k * 0.7), const Color(0x994A4650), 0.18);
    }
  }

  static void _mensch(Canvas c, Stift s, String motiv, LookDef l) {
    const o = Offset(11.4, _boden), k = 0.4, r = Rect.fromLTWH(0, 0, 30, 38);
    final (tat, blick) = switch (motiv) {
      'zollstock' => (Taetigkeit.geben, 0.5),
      'faecher' || 'telefon' => (Taetigkeit.winken, math.pi / 4),
      'fliege' => (Taetigkeit.lachen, math.pi / 4),
      'buch' => (Taetigkeit.zeitung, math.pi / 4),
      'wischer' => (Taetigkeit.geben, 0.6),
      _ => (Taetigkeit.verschraenkt, math.pi / 4),
    };
    // Buntstift: die Farben blasser, und das Papier scheint in Strichen durch.
    c
      ..saveLayer(r, Paint()..colorFilter = const ColorFilter.matrix([0.66, 0.06, 0.02, 0, 74, 0.06, 0.66, 0.02, 0, 72, 0.06, 0.06, 0.62, 0, 66, 0, 0, 0, 1, 0]))
      ..save()
      ..translate(o.dx, o.dy)
      ..scale(k);
    _figuren.standing(c, Offset.zero, FigureLook.fromLook(l), facing: blick, ruhe: 0, shadow: false, taetigkeit: tat, taetigkeitsGrad: 1, taetigkeitsZeit: 1.2);
    c.restore();
    for (var x = -30.0; x < 32; x += 0.8) {
      c.drawLine(
        Offset(x + s.z.zwischen(-0.1, 0.1), 38),
        Offset(x + 26 + s.z.zwischen(-0.1, 0.1), 0),
        Paint()
          ..strokeWidth = 0.24
          ..blendMode = BlendMode.srcATop
          ..color = const Color(0x55FFFFFF),
      );
    }
    c.restore();
    Offset q(double x, double y) => o + Offset(x, -y);
    switch (motiv) {
      case 'zollstock':
        // Der Zollstock, halb aufgeklappt, und natürlich misst er den Rahmen.
        const gelb = Color(0xFFE0B23A);
        for (final (a, e) in [(q(2.6, 11.8), q(6.4, 14.6)), (q(6.4, 14.6), q(8.6, 20.4)), (q(8.6, 20.4), q(12.6, 21.4))]) {
          s
            ..strich(a, e, _blei, 0.9)
            ..strich(a, e, gelb, 0.62);
          for (var t = 0.12; t < 1; t += 0.16) {
            final m = Offset.lerp(a, e, t)!, n = Offset(-(e - a).dy, (e - a).dx) / (e - a).distance * 0.3;
            s.strich(m - n, m, _blei, 0.1);
          }
        }
      case 'faecher':
        // Der Fächer, rot mit Punkten.
        final m = q(l.build == 'small' ? 5.2 : 5.6, l.build == 'small' ? 17.4 : 19.6);
        final p = Path()..moveTo(m.dx, m.dy);
        for (var w = -1.0; w <= 1.01; w += 0.25) {
          p.lineTo(m.dx + math.sin(w + 0.5) * 5.6, m.dy - math.cos(w + 0.5) * 5.6);
        }
        p.close();
        c.drawPath(p, Paint()..color = const Color(0xDDE0705A));
        s.linie(p, _blei, 0.24);
        for (var w = -0.75; w <= 0.8; w += 0.25) {
          s
            ..strich(m, m + Offset(math.sin(w + 0.5) * 5.4, -math.cos(w + 0.5) * 5.4), const Color(0x884A4650), 0.14)
            ..kreis(m + Offset(math.sin(w + 0.62) * 4.4, -math.cos(w + 0.62) * 4.4), 0.32, const Color(0xFFFFF0D0));
        }
        for (final d in const [Offset(-4.6, 24.4), Offset(-5.4, 22.2)]) {
          s.linie(Path()..moveTo(q(d.dx, d.dy).dx, q(d.dx, d.dy).dy)..relativeQuadraticBezierTo(1, 0.6, 0.6, 1.6), const Color(0x994A4650), 0.18);
        }
      case 'telefon':
        // Der Hörer am Ohr und die Schnur, die aus dem Bild läuft.
        final a = q(3.6, 21.6), e = q(3.2, 16.4);
        s
          ..linie(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + 1.9, (a.dy + e.dy) / 2, e.dx, e.dy), const Color(0xFF3A3A44), 1)
          ..kreis(a, 0.95, const Color(0xFF3A3A44))
          ..kreis(e, 0.95, const Color(0xFF3A3A44));
        final schnur = Path()..moveTo(e.dx, e.dy);
        for (var n = 0; n < 9; n++) {
          schnur.relativeCubicTo(1.3, -0.5, 1.1, 1.1, -0.5, 1.2);
        }
        s.linie(schnur, _blei, 0.24);
      case 'fliege':
        // Die Fliege, die nie gerade sitzt.
        final m = q(0.1, 15);
        final p = vieleck([m, m + const Offset(-1.9, -1.3), m + const Offset(-1.8, 1), m, m + const Offset(1.8, -0.9), m + const Offset(1.9, 1.4)]);
        c.drawPath(p, Paint()..color = const Color(0xFFD8583A));
        s
          ..linie(p, _blei, 0.2)
          ..kreis(m, 0.42, const Color(0xFFB03A20));
        for (final d in const [Offset(-3.4, 16.4), Offset(3.6, 14.2)]) {
          s.linie(Path()..moveTo(q(d.dx, d.dy).dx, q(d.dx, d.dy).dy)..relativeQuadraticBezierTo(d.dx.sign * 0.7, 0.8, 0, 1.7), const Color(0xAA4A4650), 0.18);
        }
      case 'buch':
        // Das Buch vor der Zeitung: ein Einband, etwas zu groß geraten.
        final m = q(0.1, 11.6);
        for (final x in const [-1.0, 1.0]) {
          final p = vieleck([m + const Offset(0, 2), m + Offset(4.6 * x, 1.2), m + Offset(4.6 * x, -3.2), m + const Offset(0, -2.4)]);
          c.drawPath(p, Paint()..color = const Color(0xFF7A9A6A));
          s.linie(p, _blei, 0.24);
          for (var n = 0; n < 6; n++) {
            s.strich(m + Offset((0.6 + n * 0.7) * x, 1.6), m + Offset((0.6 + n * 0.7) * x, -2.4), const Color(0x3330502A), 0.16);
          }
        }
      case 'wischer':
        // Der Wischer, und unten hat er schon zu tun.
        final a = q(3.6, 17), e = q(7.4, -1.6);
        s
          ..strich(a, e, _blei, 0.8)
          ..strich(a, e, const Color(0xFFC89A5A), 0.52);
        for (var n = 0; n < 9; n++) {
          _zug(s, [e, e + Offset(-2.4 + n * 0.62, 2.1 + (n % 3) * 0.3)], n.isEven ? const Color(0xFF8AA0B4) : _blei, breite: 0.34);
        }
    }
  }
}
