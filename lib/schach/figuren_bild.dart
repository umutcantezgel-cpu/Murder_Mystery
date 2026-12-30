import 'dart:ui';

import 'regeln.dart';

/// Die Schachfiguren als kleine gedrechselte Holzfiguren, mit Code gezeichnet.
///
/// Jede steht in einem Feld von 100 mal 100 und wird einmal als Bild aufgenommen, danach nur noch hingestellt.
abstract final class Figurenbild {
  static final Map<(Figur, bool, int), Picture> _bilder = {};

  /// Stellt [f] in das Feld [ziel].
  static void male(Canvas c, Rect ziel, Figur f, {required bool weiss, double deckung = 1}) {
    final bild = _bilder[(f, weiss, 0)] ??= _aufnahme(f, weiss);
    c.save();
    if (deckung < 1) c.saveLayer(ziel.inflate(8), Paint()..color = Color.fromRGBO(0, 0, 0, deckung));
    c
      ..translate(ziel.left, ziel.top)
      ..scale(ziel.width / 100)
      ..drawPicture(bild);
    if (deckung < 1) c.restore();
    c.restore();
  }

  static Picture _aufnahme(Figur f, bool weiss) {
    final rec = PictureRecorder();
    _zeichne(Canvas(rec), f, weiss);
    return rec.endRecording();
  }

  static void _zeichne(Canvas c, Figur f, bool weiss) {
    final (hell, holz, dunkel, rand) = weiss
        ? (const Color(0xFFFFF6E2), const Color(0xFFE9D3A6), const Color(0xFFB98F5C), const Color(0xFF54361F))
        : (const Color(0xFF9A6B4C), const Color(0xFF5B3527), const Color(0xFF2B1712), const Color(0xFF140A08));
    // Schatten auf dem Brett
    c.drawOval(const Rect.fromLTRB(20, 79, 88, 97), Paint()..color = const Color(0x59000000)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    final fuellung = Paint()..shader = Gradient.linear(const Offset(24, 0), const Offset(78, 0), [holz, hell, holz, dunkel], const [0, 0.3, 0.62, 1]);
    final linie = Paint()
      ..color = rand
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    void teil(Path p) => c
      ..drawPath(p, fuellung)
      ..drawPath(p, linie);
    Path ring(double x0, double y0, double x1, double y1, [double r = 5]) => Path()..addRRect(RRect.fromLTRBR(x0, y0, x1, y1, Radius.circular(r)));

    switch (f) {
      case Figur.bauer:
        teil(Path()
          ..moveTo(43, 48)
          ..cubicTo(42, 62, 34, 68, 32, 78)
          ..lineTo(68, 78)
          ..cubicTo(66, 68, 58, 62, 57, 48)
          ..close());
        teil(ring(36, 45, 64, 52, 4));
        teil(Path()..addOval(Rect.fromCircle(center: const Offset(50, 33), radius: 13.5)));
      case Figur.turm:
        teil(Path()
          ..moveTo(36, 40)
          ..cubicTo(37, 56, 33, 68, 29, 78)
          ..lineTo(71, 78)
          ..cubicTo(67, 68, 63, 56, 64, 40)
          ..close());
        teil(Path()
          ..moveTo(28, 16)
          ..lineTo(38, 16)
          ..lineTo(38, 23)
          ..lineTo(45, 23)
          ..lineTo(45, 16)
          ..lineTo(55, 16)
          ..lineTo(55, 23)
          ..lineTo(62, 23)
          ..lineTo(62, 16)
          ..lineTo(72, 16)
          ..lineTo(70, 40)
          ..lineTo(30, 40)
          ..close());
      case Figur.laeufer:
        teil(Path()
          ..moveTo(42, 50)
          ..cubicTo(42, 62, 33, 68, 30, 78)
          ..lineTo(70, 78)
          ..cubicTo(67, 68, 58, 62, 58, 50)
          ..close());
        teil(ring(35, 47, 65, 54, 4));
        teil(Path()
          ..moveTo(50, 12)
          ..cubicTo(60, 20, 66, 30, 64, 38)
          ..cubicTo(63, 44, 58, 47, 50, 47)
          ..cubicTo(42, 47, 37, 44, 36, 38)
          ..cubicTo(34, 30, 40, 20, 50, 12)
          ..close());
        c.drawLine(const Offset(54, 23), const Offset(47, 35), linie);
        teil(Path()..addOval(Rect.fromCircle(center: const Offset(50, 10), radius: 5)));
      case Figur.springer:
        teil(Path()
          ..moveTo(31, 78)
          ..cubicTo(31, 65, 44, 58, 47, 47)
          ..cubicTo(41, 51, 33, 54, 26, 52)
          ..cubicTo(20, 49, 20, 43, 25, 38)
          ..cubicTo(31, 32, 33, 22, 42, 17)
          ..lineTo(43, 7)
          ..lineTo(52, 14)
          ..cubicTo(68, 17, 76, 36, 73, 56)
          ..cubicTo(72, 65, 70, 71, 70, 78)
          ..close());
        // Mähne, Auge, Nüster
        c.drawPath(
          Path()
            ..moveTo(54, 20)
            ..cubicTo(65, 28, 68, 42, 65, 60),
          linie,
        );
        final punkt = Paint()..color = rand;
        c
          ..drawCircle(const Offset(42, 28), 3.2, punkt)
          ..drawCircle(const Offset(27, 44), 1.8, punkt);
      case Figur.dame:
        teil(Path()
          ..moveTo(40, 52)
          ..cubicTo(41, 64, 31, 69, 28, 78)
          ..lineTo(72, 78)
          ..cubicTo(69, 69, 59, 64, 60, 52)
          ..close());
        teil(Path()
          ..moveTo(23, 23)
          ..lineTo(34, 34)
          ..lineTo(37, 16)
          ..lineTo(46, 32)
          ..lineTo(50, 12)
          ..lineTo(54, 32)
          ..lineTo(63, 16)
          ..lineTo(66, 34)
          ..lineTo(77, 23)
          ..lineTo(66, 50)
          ..lineTo(34, 50)
          ..close());
        teil(ring(31, 48, 69, 55, 4));
        for (final p in const [Offset(23, 21), Offset(37, 14), Offset(50, 10), Offset(63, 14), Offset(77, 21)]) {
          teil(Path()..addOval(Rect.fromCircle(center: p, radius: 4)));
        }
      case Figur.koenig:
        teil(Path()
          ..moveTo(40, 52)
          ..cubicTo(41, 64, 31, 69, 28, 78)
          ..lineTo(72, 78)
          ..cubicTo(69, 69, 59, 64, 60, 52)
          ..close());
        teil(Path()
          ..moveTo(46.5, 3)
          ..lineTo(53.5, 3)
          ..lineTo(53.5, 8.5)
          ..lineTo(60, 8.5)
          ..lineTo(60, 15)
          ..lineTo(53.5, 15)
          ..lineTo(53.5, 24)
          ..lineTo(46.5, 24)
          ..lineTo(46.5, 15)
          ..lineTo(40, 15)
          ..lineTo(40, 8.5)
          ..lineTo(46.5, 8.5)
          ..close());
        teil(Path()
          ..moveTo(50, 27)
          ..cubicTo(58, 18, 74, 21, 74, 34)
          ..cubicTo(74, 42, 67, 47, 65, 50)
          ..lineTo(35, 50)
          ..cubicTo(33, 47, 26, 42, 26, 34)
          ..cubicTo(26, 21, 42, 18, 50, 27)
          ..close());
        c.drawLine(const Offset(50, 28), const Offset(50, 46), linie);
        teil(ring(31, 48, 69, 55, 4));
    }
    teil(ring(26, 75, 74, 83));
    teil(ring(21, 82, 79, 92, 5));
    // Ein Glanzlicht links, wo die Laterne steht
    c.drawLine(const Offset(30, 86), const Offset(44, 86), Paint()..color = hell.withValues(alpha: 0.8)..strokeWidth = 2.4..strokeCap = StrokeCap.round);
  }
}
