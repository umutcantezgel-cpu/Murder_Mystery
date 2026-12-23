import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Zustand des virtuellen Joysticks (dynamischer Ursprung).
class JoystickState extends ChangeNotifier {
  static const double radius = 56;
  static const double deadZone = 0.14;

  int? pointer;
  Offset origin = Offset.zero;
  Offset knob = Offset.zero;

  bool get active => pointer != null;

  /// Richtung in Bildschirmkoordinaten, Länge 0..1 (mit Totzone).
  Offset get vector {
    if (!active) return Offset.zero;
    final v = knob / radius;
    final l = v.distance;
    if (l < deadZone) return Offset.zero;
    final k = ((l - deadZone) / (1 - deadZone)).clamp(0.0, 1.0);
    return v / l * k;
  }

  void start(int p, Offset at) {
    pointer = p;
    origin = at;
    knob = Offset.zero;
    notifyListeners();
  }

  void move(Offset at) {
    var d = at - origin;
    final l = d.distance;
    if (l > radius) {
      // Ursprung folgt dem Daumen, wenn er weit hinauszieht.
      final over = d / l * (l - radius);
      if (l > radius * 1.6) origin += over * 0.5;
      d = at - origin;
      final l2 = d.distance;
      if (l2 > radius) d = d / l2 * radius;
    }
    knob = d;
    notifyListeners();
  }

  void end() {
    pointer = null;
    knob = Offset.zero;
    notifyListeners();
  }
}

/// Zeichnet den Joystick (aktiv) bzw. einen dezenten Hinweis (Ruhe).
class JoystickPainter extends CustomPainter {
  final JoystickState joy;
  final Offset restPosition;
  final Color accent;

  /// Zeigt den ruhenden Joystick; am PC entfällt er.
  final bool ruhend;

  JoystickPainter(this.joy, this.restPosition, this.accent, {this.ruhend = true}) : super(repaint: joy);

  @override
  void paint(Canvas canvas, Size size) {
    if (!joy.active) {
      if (!ruhend) return;
      final o = restPosition;
      canvas.drawCircle(o, JoystickState.radius * 0.8, Paint()
        ..color = const Color(0x22FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5);
      canvas.drawCircle(o, 18, Paint()..color = const Color(0x1AFFFFFF));
      final tri = Paint()..color = const Color(0x30FFFFFF);
      for (var i = 0; i < 4; i++) {
        final a = i * math.pi / 2;
        final dir = Offset(math.cos(a), math.sin(a));
        final tip = o + dir * (JoystickState.radius * 0.8 - 8);
        final n = Offset(-dir.dy, dir.dx);
        canvas.drawPath(
          Path()
            ..moveTo(tip.dx, tip.dy)
            ..lineTo(tip.dx - dir.dx * 7 + n.dx * 5, tip.dy - dir.dy * 7 + n.dy * 5)
            ..lineTo(tip.dx - dir.dx * 7 - n.dx * 5, tip.dy - dir.dy * 7 - n.dy * 5)
            ..close(),
          tri,
        );
      }
      return;
    }
    // Aktiv: ein Kompass aus Messing, der Knauf folgt dem Daumen.
    final o = joy.origin;
    const r = JoystickState.radius;
    canvas.drawCircle(o, r + 6, Paint()..color = const Color(0x4D0E0A12));
    canvas.drawCircle(o, r, Paint()
      ..shader = const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xCCFFEDB8), Color(0xB3D9A441), Color(0x998A5A1C)])
          .createShader(Rect.fromCircle(center: o, radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2);
    final richtung = joy.vector;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a));
      // Der Strich in Laufrichtung leuchtet auf.
      final nah = richtung == Offset.zero ? 0.0 : math.max(0.0, (d.dx * richtung.dx + d.dy * richtung.dy) / richtung.distance);
      final hell = math.pow(nah, 8).toDouble();
      canvas.drawLine(o + d * (r - (i.isEven ? 11 : 8)), o + d * (r - 4), Paint()
        ..color = Color.lerp(const Color(0x66FFEDB8), const Color(0xFFFFF4D6), hell)!
        ..strokeWidth = (i.isEven ? 2.2 : 1.4) + hell
        ..strokeCap = StrokeCap.round);
    }
    final k = o + joy.knob;
    canvas.drawCircle(k.translate(0, 2.5), 25, Paint()..color = const Color(0x80000000));
    canvas.drawCircle(k, 24, Paint()
      ..shader = RadialGradient(center: const Alignment(-0.35, -0.45), radius: 1.1, colors: [const Color(0xFFFFE9AE), Color.lerp(const Color(0xFFD9A441), accent, 0.25)!, const Color(0xFF7A4E17)], stops: const [0, 0.5, 1])
          .createShader(Rect.fromCircle(center: k, radius: 24)));
    canvas.drawCircle(k, 17, Paint()
      ..color = const Color(0x4D5A3910)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6);
    canvas.drawCircle(k, 23.2, Paint()
      ..color = const Color(0xCC2A1A0A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(JoystickPainter old) => old.restPosition != restPosition || old.accent != accent;
}
