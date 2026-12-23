import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ui/pfade.dart';

/// Das Bild der Nachteinsätze: Mitten in der Nacht steht eine Tür offen, darin jemand mit Hut und
/// langem Mantel. Das Licht fällt heraus und mit ihm ein sehr langer Schatten. Füllt den Platz,
/// unten bündig.
class NachtBild extends StatelessWidget {
  const NachtBild({super.key});

  @override
  Widget build(BuildContext context) => const RepaintBoundary(
    child: CustomPaint(painter: NachtMaler(), size: Size.infinite),
  );
}

/// Der Maler dazu. Das Feld ist 120 × 128, der Boden beginnt bei 98.
class NachtMaler extends CustomPainter {
  const NachtMaler();

  static const _hell = Color(0xFFFFF0C2);
  static const _licht = Color(0xFFFFC65C);
  static const _tief = Color(0xFFE98A2B);
  static const _schwarz = Color(0xFF0B0A12);
  static const _boden = 98.0;

  /// Vorn stehend, die Füße bei (0, 0), gut 78 hoch: Hut, Kragen, Mantel, Beine.
  static final Path _figur = [
    // Krempe und Krone mit Kniff.
    Path()
      ..moveTo(-13.4, -60.6)
      ..cubicTo(-9, -57.2, 9, -57.2, 13.4, -60.6)
      ..cubicTo(11.4, -62.6, 9.4, -63.4, 7.6, -63.6)
      ..cubicTo(7.6, -69, 7, -75.4, 5, -77)
      ..cubicTo(3.2, -78.2, 1.8, -76, 0, -76)
      ..cubicTo(-1.8, -76, -3.2, -78.2, -5, -77)
      ..cubicTo(-7, -75.4, -7.6, -69, -7.6, -63.6)
      ..cubicTo(-9.4, -63.4, -11.4, -62.6, -13.4, -60.6)
      ..close(),
    // Kopf und Hals.
    Path()..addOval(const Rect.fromLTWH(-5.6, -66, 11.2, 14.6)),
    Path()..addRect(const Rect.fromLTRB(-3.4, -54, 3.4, -46)),
    // Hochgeschlagener Kragen, Schultern, Mantel bis unters Knie.
    Path()
      ..moveTo(-8.2, -56.6)
      ..lineTo(-2.2, -49.4)
      ..lineTo(2.2, -49.4)
      ..lineTo(8.2, -56.6)
      ..lineTo(8.6, -49.6)
      ..cubicTo(12.6, -48.4, 14.6, -46.4, 15.2, -42)
      ..cubicTo(16, -35, 16.8, -29, 16.8, -23.6)
      ..cubicTo(16.6, -20.8, 13.8, -20.8, 13.2, -23.2)
      ..lineTo(11.4, -32)
      ..cubicTo(11.6, -24, 12.6, -17, 14, -10.6)
      ..cubicTo(6, -8.4, -6, -8.4, -14, -10.6)
      ..cubicTo(-12.6, -17, -11.6, -24, -11.4, -32)
      ..lineTo(-13.2, -23.2)
      ..cubicTo(-13.8, -20.8, -16.6, -20.8, -16.8, -23.6)
      ..cubicTo(-16.8, -29, -16, -35, -15.2, -42)
      ..cubicTo(-14.6, -46.4, -12.6, -48.4, -8.6, -49.6)
      ..close(),
    for (final s in const [-1.0, 1.0])
      Path()
        ..moveTo(s * 1.3, -12)
        ..lineTo(s * 6.8, -12)
        ..lineTo(s * 6.2, -2.4)
        ..cubicTo(s * 8.6, -1.6, s * 9.6, -0.4, s * 9.2, 0.6)
        ..lineTo(s * 1.7, 0.6)
        ..close(),
  ].reduce((a, b) => verschneide(PathOperation.union, a, b));

  /// Die Katze, die auch hinein will. Sitzt, die Ohren gespitzt.
  static final Path _katze = [
    Path()
      ..moveTo(-4.6, 0)
      ..cubicTo(-5.4, -5, -4, -8.6, -2, -10.6)
      ..lineTo(2.4, -10.6)
      ..cubicTo(4.6, -8.4, 5.6, -4.6, 5, 0)
      ..close(),
    Path()..addOval(const Rect.fromLTWH(-3.5, -15.6, 7.4, 6.4)),
    for (final s in const [-1.0, 1.0]) Path()..addPolygon([Offset(0.2 + s * 3.5, -12.4), Offset(0.2 + s * 3.3, -17.8), Offset(0.2 + s * 0.6, -15)], true),
  ].reduce((a, b) => verschneide(PathOperation.union, a, b));

  @override
  void paint(Canvas canvas, Size size) {
    final m = (size.width / 112).clamp(0.0, size.height / 129);
    canvas
      ..save()
      ..translate(size.width / 2 - 60 * m, size.height - 126 * m)
      ..scale(m);
    const tuer = Rect.fromLTRB(37, 9, 85, _boden);

    // Der Schein um die Tür.
    canvas.drawRect(
      tuer.inflate(5),
      Paint()
        ..color = _licht.withValues(alpha: 0.5)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // Das Licht auf dem Boden, nach vorn breiter und schwächer.
    final teppich = Path()
      ..moveTo(tuer.left, _boden)
      ..lineTo(tuer.right, _boden)
      ..lineTo(118, 140)
      ..lineTo(4, 140)
      ..close();
    canvas.drawPath(teppich, Paint()..shader = ui.Gradient.linear(const Offset(0, _boden), const Offset(0, 138), [_licht.withValues(alpha: 0.9), _tief.withValues(alpha: 0.12)]));

    // Zarge und offene Tür.
    canvas
      ..drawRect(tuer.inflate(2.6).intersect(const Rect.fromLTRB(0, 0, 120, _boden)), Paint()..color = const Color(0xFF2B2340))
      ..drawRect(tuer, Paint()..shader = ui.Gradient.radial(const Offset(61, 46), 62, const [_hell, _licht, _tief], const [0, 0.5, 1]));
    final blatt = Path()
      ..moveTo(tuer.left, tuer.top)
      ..lineTo(17, 1)
      ..lineTo(17, 112)
      ..lineTo(tuer.left, _boden)
      ..close();
    canvas.drawPath(blatt, Paint()..shader = ui.Gradient.linear(const Offset(17, 0), const Offset(37, 0), const [Color(0xFF17142A), Color(0xFF3A2F4E)]));
    final fuellung = Paint()..color = const Color(0x55000000);
    // Drei Felder, perspektivisch zur Angel hin schmaler.
    double y(double x, double t) => ui.lerpDouble(1 + (x - 17) / 20 * 8, 112 - (x - 17) / 20 * 14, t)!;
    for (final (a, b) in const [(0.06, 0.3), (0.36, 0.6), (0.66, 0.94)]) {
      canvas.drawPath(Path()..addPolygon([Offset(20.5, y(20.5, a)), Offset(33.5, y(33.5, a)), Offset(33.5, y(33.5, b)), Offset(20.5, y(20.5, b))], true), fuellung);
    }
    canvas
      ..drawLine(const Offset(37, 9), const Offset(37, _boden), Paint()..color = _hell..strokeWidth = 0.7)
      ..drawCircle(const Offset(19.6, 60), 1.5, Paint()..color = _licht);

    // Der Schatten fällt nach vorn, lang und weich.
    const fuss = Offset(61, _boden + 1.6);
    canvas
      ..save()
      ..clipPath(teppich)
      ..translate(fuss.dx, fuss.dy)
      ..transform((Matrix4.identity()..scaleByDouble(1.35, -0.95, 1, 1)).storage)
      ..drawPath(
        _figur,
        Paint()
          ..color = _schwarz.withValues(alpha: 0.72)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 0.7),
      )
      ..restore();

    // Gegenlicht: ein heller Saum, dann die Gestalt.
    canvas
      ..save()
      ..translate(fuss.dx, fuss.dy)
      ..drawPath(
        _figur,
        Paint()
          ..color = _hell
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.2),
      )
      ..drawPath(_figur, Paint()..color = _schwarz)
      ..restore()
      ..save()
      ..translate(80, _boden + 3)
      ..drawPath(_katze, Paint()..color = _schwarz)
      ..drawPath(
        Path()
          ..moveTo(4, -1)
          ..cubicTo(9, -0.5, 12, -3, 10, -7)
          ..cubicTo(9, -9, 10, -10.4, 11.6, -10),
        Paint()
          ..color = _schwarz
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.7,
      )
      ..restore()
      ..restore();
  }

  @override
  bool shouldRepaint(NachtMaler alt) => false;
}
