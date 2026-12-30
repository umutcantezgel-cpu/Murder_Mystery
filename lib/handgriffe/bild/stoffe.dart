import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'stift.dart';

/// Gewebe aus der Nähe: jeder Stoff eine Kachel, die sich nahtlos wiederholt. Maße in Hundertsteln der Büste.
class Stoffe {
  Stoffe(this.dichte);

  /// Bildpunkte je Hundertstel in den Kacheln.
  final double dichte;
  final _kacheln = <(String, int), (ui.Image, Size)>{};

  void dispose() {
    for (final (b, _) in _kacheln.values) {
      b.dispose();
    }
    _kacheln.clear();
  }

  static const _groessen = {
    'strick': Size(12, 10),
    'zopf': Size(26, 18),
    'cord': Size(13, 9),
    'baumwolle': Size(9.6, 9.6),
    'jeans': Size(9.6, 9.6),
    'leder': Size(30, 30),
    'filz': Size(24, 24),
    'daune': Size(80, 15),
    'karo': Size(14, 14),
    'fischgrat': Size(12, 6),
    'glatt': Size(40, 40),
  };

  static Iterable<String> get alle => _groessen.keys;

  /// Pinsel, der Flächen mit diesem Stoff füllt. [dreh] legt ihn schräg.
  Paint pinsel(String stoff, Color farbe, {double dreh = 0, Offset um = Offset.zero, double mass = 1}) {
    final (bild, g) = _kacheln[(stoff, farbe.toARGB32())] ??= _webe(stoff, farbe);
    final m = Matrix4.translationValues(um.dx, um.dy, 0)
      ..rotateZ(dreh)
      ..scaleByDouble(g.width / bild.width * mass, g.height / bild.height * mass, 1, 1);
    return Paint()..shader = ui.ImageShader(bild, TileMode.repeated, TileMode.repeated, m.storage, filterQuality: FilterQuality.medium);
  }

  (ui.Image, Size) _webe(String stoff, Color f) {
    final g = _groessen[stoff] ?? _groessen['baumwolle']!, px = Size((g.width * dichte).roundToDouble(), (g.height * dichte).roundToDouble());
    final bild = rastere(px, (c) {
      c.scale(px.width / g.width, px.height / g.height);
      final s = Stift(c, 7);
      switch (stoff) {
        case 'strick':
          _strick(c, g, f);
        case 'zopf':
          _zopf(c, g, f);
        case 'cord':
          _cord(c, g, f, s);
        case 'jeans':
          _jeans(c, g, f, s);
        case 'leder':
          _leder(c, g, f, s);
        case 'filz':
          _filz(c, g, f, s);
        case 'daune':
          _daune(c, g, f);
        case 'karo':
          _karo(c, g, f);
        case 'fischgrat':
          _fischgrat(c, g, f);
        case 'glatt':
          _glatt(c, g, f);
        default:
          _leinwand(c, g, f);
      }
    });
    return (bild, g);
  }

  static Paint _z(Color f, double b, {bool rund = true}) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = rund ? StrokeCap.round : StrokeCap.butt
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = b
    ..color = f;

  static void _grund(Canvas c, Size g, Color f) => c.drawRect((Offset.zero & g).inflate(1), Paint()..color = f);

  /// Eine Masche, wie ein kleines V aus zwei Blättern.
  static void _masche(Canvas c, double x, double y, double b, double h, Color f) {
    for (final v in const [-1.0, 1.0]) {
      final blatt = Path()
        ..moveTo(x + v * b * 0.03, y + h * 1.12)
        ..quadraticBezierTo(x + v * b * 0.1, y + h * 0.32, x + v * b * 0.4, y - h * 0.12)
        ..quadraticBezierTo(x + v * b * 0.6, y + h * 0.1, x + v * b * 0.44, y + h * 0.56)
        ..quadraticBezierTo(x + v * b * 0.26, y + h, x + v * b * 0.03, y + h * 1.12)
        ..close();
      c
        ..drawPath(blatt, Paint()..color = v < 0 ? ton(f, 0.1) : ton(f, -0.04))
        ..drawPath(
          Path()
            ..moveTo(x + v * b * 0.13, y + h * 0.82)
            ..quadraticBezierTo(x + v * b * 0.2, y + h * 0.36, x + v * b * 0.4, y + h * 0.1),
          _z(ton(f, v < 0 ? 0.34 : 0.17), b * 0.07),
        );
    }
  }

  static void _strick(Canvas c, Size g, Color f) {
    _grund(c, g, ton(f, -0.46));
    const b = 3.0, h = 2.5;
    for (var r = -1; r <= g.height / h; r++) {
      for (var k = -1; k <= g.width / b; k++) {
        _masche(c, (k + 0.5) * b, r * h, b, h, f);
      }
    }
  }

  static void _zopf(Canvas c, Size g, Color f) {
    _grund(c, g, ton(f, -0.42));
    // Links und rechts linke Maschen, kleine Buckel im Schatten.
    for (final x in const [1.5, 24.5]) {
      for (var y = 0.0; y < g.height; y += 2.25) {
        c.drawOval(Rect.fromCenter(center: Offset(x + ((y / 2.25).round().isEven ? 0.5 : -0.5), y + 1.1), width: 2, height: 1.3), Paint()..color = ton(f, -0.2));
      }
    }
    for (final x in const [4.4, 21.6]) {
      for (var r = -1; r <= g.height / 2.25; r++) {
        _masche(c, x, r * 2.25, 2.7, 2.25, ton(f, -0.05));
      }
    }
    // Zwei dicke Stränge, die sich umeinander winden.
    final h = g.height;
    Offset strang(double y, double v) => Offset(13 + v * 3.3 * math.cos(2 * math.pi * y / h), y);
    void stueck(double von, double bis, double v) {
      final p = Path()..moveTo(strang(von, v).dx, von);
      for (var y = von; y <= bis; y += 0.5) {
        p.lineTo(strang(y, v).dx, y);
      }
      c
        ..drawPath(p, _z(ton(f, -0.58), 6.9, rund: false))
        ..drawPath(p, _z(ton(f, -0.08), 5.7, rund: false));
      for (var y = von - 0.6; y < bis; y += 1.5) {
        final a = strang(y, v), q = strang(y + 0.5, v) - strang(y - 0.5, v), w = math.atan2(q.dy, q.dx) - math.pi / 2;
        c
          ..save()
          ..translate(a.dx, a.dy)
          ..rotate(w);
        _masche(c, -1.35, 0, 2.7, 1.7, ton(f, 0.1));
        _masche(c, 1.35, 0, 2.7, 1.7, ton(f, -0.02));
        c.restore();
      }
      c.drawPath(p.shift(const Offset(-1.6, 0)), _z(const Color(0x1FFFFFFF), 1.5, rund: false));
    }
    for (final o in [-h, 0.0, h]) {
      stueck(o, o + h / 2, 1);
      stueck(o + h / 2, o + h, -1);
      stueck(o, o + h / 2, -1);
      stueck(o + h / 2, o + h, 1);
    }
  }

  static void _cord(Canvas c, Size g, Color f, Stift s) {
    const b = 2.6;
    for (var x = 0.0; x < g.width; x += b) {
      final r = Rect.fromLTWH(x, -1, b, g.height + 2);
      c
        ..drawRect(r.inflate(0.02), Paint()..shader = ui.Gradient.linear(r.centerLeft, r.centerRight, [ton(f, -0.52), ton(f, 0.02), ton(f, 0.2), ton(f, -0.06), ton(f, -0.52)], const [0, 0.24, 0.45, 0.72, 1]))
        ..drawLine(Offset(x, -1), Offset(x, g.height + 1), _z(ton(f, -0.66), 0.42));
      // Der Flor legt sich in kleinen Büscheln.
      for (var y = 0.0; y < g.height; y += 0.9) {
        final v = 0.12 * math.sin(y * 2 * math.pi / g.height * 3 + x);
        c.drawLine(Offset(x + 0.6, y + v), Offset(x + 2, y + 0.24 - v), _z(((y / 0.9).round() + (x / b).round()).isEven ? const Color(0x26FFFFFF) : const Color(0x26000000), 0.3));
      }
    }
  }

  static void _leinwand(Canvas c, Size g, Color f) {
    _grund(c, g, ton(f, -0.32));
    const z = 0.8;
    for (var i = 0; i < 12; i++) {
      for (var k = 0; k < 12; k++) {
        final quer = (i + k).isEven, m = Offset((k + 0.5) * z, (i + 0.5) * z);
        c.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: m, width: quer ? 0.86 : 0.62, height: quer ? 0.62 : 0.86), const Radius.circular(0.26)),
          Paint()..color = ton(f, quer ? 0.08 : -0.08),
        );
      }
    }
  }

  static void _jeans(Canvas c, Size g, Color f, Stift s) {
    _grund(c, g, ton(f, -0.12));
    for (var k = -9.6; k < 19.2; k += 1.2) {
      c
        ..drawLine(Offset(k, 9.6 + 0.6), Offset(k + 9.6 + 0.6, 0), _z(ton(f, 0.17), 0.58, rund: false))
        ..drawLine(Offset(k + 0.5, 9.6 + 0.6), Offset(k + 9.6 + 1.1, 0), _z(ton(f, -0.36), 0.24, rund: false));
    }
    for (var i = 0; i < 64; i++) {
      final x = s.z.naechste() * 8.6 + 0.5, y = s.z.naechste() * 8.6 + 0.5;
      c.drawLine(Offset(x - 0.26, y + 0.26), Offset(x + 0.26, y - 0.26), _z(ton(f, 0.4).withValues(alpha: 0.5), 0.22));
    }
  }

  static void _leder(Canvas c, Size g, Color f, Stift s) {
    _grund(c, g, f);
    void wiederholt(Offset m, double r, void Function(Offset o) male) {
      for (final dx in const [-1, 0, 1]) {
        for (final dy in const [-1, 0, 1]) {
          final o = m + Offset(dx * g.width, dy * g.height);
          if (o.dx > -r && o.dy > -r && o.dx < g.width + r && o.dy < g.height + r) male(o);
        }
      }
    }

    // Narben: lauter kleine, unregelmäßige Felder mit einem Glanz darauf.
    for (var i = 0; i < 420; i++) {
      final m = Offset(s.z.naechste() * g.width, s.z.naechste() * g.height), b = 0.9 + s.z.naechste() * 1.1, h = 0.7 + s.z.naechste() * 0.9, w = s.z.naechste() * 3, hell = s.z.naechste();
      wiederholt(m, 2.4, (o) {
        final p = gedreht(ovalPfad(Offset.zero, b, h), w, o);
        c
          ..drawPath(p, _z(ton(f, -0.4), 0.24))
          ..drawPath(p, Paint()..color = ton(f, -0.06 + 0.12 * hell))
          ..drawCircle(o + Offset(-b * 0.16, -h * 0.2), 0.16, Paint()..color = const Color(0x38FFFFFF));
      });
    }
  }

  static void _filz(Canvas c, Size g, Color f, Stift s) {
    _grund(c, g, f);
    for (var i = 0; i < 620; i++) {
      final x = s.z.naechste() * g.width, y = s.z.naechste() * g.height, w = s.z.naechste() * 6.3, l = 1 + s.z.naechste() * 1.6, t = s.z.naechste() * 0.5 - 0.27;
      for (final (dx, dy) in [(0.0, 0.0), (-g.width, 0.0), (0.0, -g.height), (-g.width, -g.height)]) {
        final o = Offset(x + dx, y + dy);
        c.drawPath(
          Path()
            ..moveTo(o.dx, o.dy)
            ..quadraticBezierTo(o.dx + math.cos(w) * l * 0.5 + 0.4, o.dy + math.sin(w) * l * 0.5, o.dx + math.cos(w + 0.5) * l, o.dy + math.sin(w + 0.5) * l),
          _z(ton(f, t).withValues(alpha: 0.7), 0.2),
        );
      }
    }
  }

  /// Gesteppt und voller Federn: dicke Wülste.
  static void _daune(Canvas c, Size g, Color f) {
    final r = Offset.zero & g;
    c.drawRect(r.inflate(1), Paint()..shader = ui.Gradient.linear(Offset.zero, Offset(0, g.height), [ton(f, -0.4), ton(f, 0.16), ton(f, 0.26), ton(f, 0.02), ton(f, -0.34)], const [0, 0.16, 0.34, 0.68, 1]));
    for (var x = 3.0; x < g.width; x += 6.2) {
      final k = 1.6 + (x * 7 % 3);
      c
        ..drawPath(
          Path()
            ..moveTo(x, 0)
            ..quadraticBezierTo(x + 0.9, k, x - 0.4, k * 1.9),
          _z(const Color(0x30000000), 0.55),
        )
        ..drawPath(
          Path()
            ..moveTo(x + 2.6, g.height)
            ..quadraticBezierTo(x + 1.7, g.height - k, x + 3, g.height - k * 1.8),
          _z(const Color(0x2A000000), 0.5),
        );
    }
    c.drawLine(const Offset(-1, 0), Offset(g.width + 1, 0), _z(ton(f, -0.6), 0.7));
  }

  static void _karo(Canvas c, Size g, Color f) {
    _leinwand(c, const Size(9.6, 9.6), f);
    for (final o in const [Offset(9.6, 0), Offset(0, 9.6), Offset(9.6, 9.6)]) {
      c
        ..save()
        ..translate(o.dx, o.dy)
        ..clipRect(const Rect.fromLTWH(0, 0, 9.6, 9.6));
      _leinwand(c, const Size(9.6, 9.6), f);
      c.restore();
    }
    final dunkel = Paint()..color = ton(f, -0.62).withValues(alpha: 0.5), hell = Paint()..color = ton(f, 0.75).withValues(alpha: 0.6);
    c
      ..drawRect(const Rect.fromLTWH(1.5, -1, 5, 17), dunkel)
      ..drawRect(const Rect.fromLTWH(-1, 1.5, 17, 5), dunkel)
      ..drawRect(const Rect.fromLTWH(10, -1, 0.8, 17), hell)
      ..drawRect(const Rect.fromLTWH(-1, 10, 17, 0.8), hell);
  }

  static void _fischgrat(Canvas c, Size g, Color f) {
    _grund(c, g, ton(f, -0.1));
    for (var y = -6.0; y < 12; y += 1.2) {
      c
        ..drawLine(Offset(0, y), Offset(3, y + 3), _z(ton(f, 0.26), 0.5, rund: false))
        ..drawLine(Offset(3, y + 3), Offset(6, y), _z(ton(f, 0.12), 0.5, rund: false))
        ..drawLine(Offset(6, y), Offset(9, y + 3), _z(ton(f, 0.26), 0.5, rund: false))
        ..drawLine(Offset(9, y + 3), Offset(12, y), _z(ton(f, 0.12), 0.5, rund: false));
    }
  }

  /// Glatter Kunststoff mit weichem Schimmer.
  static void _glatt(Canvas c, Size g, Color f) {
    _grund(c, g, f);
    for (var i = 0; i < 3; i++) {
      for (final o in [0.0, -g.height, g.height]) {
        final y = i * 13.3 + 5 + o;
        c.drawPath(
          Path()
            ..moveTo(-2, y)
            ..cubicTo(g.width * 0.3, y - 4 + i, g.width * 0.7, y + 4 - i, g.width + 2, y),
          _z(i.isEven ? const Color(0x20FFFFFF) : const Color(0x1A000000), 4.5),
        );
      }
    }
  }
}
