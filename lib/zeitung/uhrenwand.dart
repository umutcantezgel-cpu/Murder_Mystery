import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../stil/stil.dart';
import 'krimi_seite.dart' show Personenfoto;
import 'papier.dart';

/// Das Foto über „Der Mann, der jeden Dienstag starb“: der Uhrenladen. Keine Uhr zeigt dieselbe Zeit, und die große in der Mitte
/// steht auf zehn nach vier. Ab dem zweiten Teil warten drei Tassen auf dem Tisch, im letzten geht die große Uhr wieder, und es
/// hängen zwei Hüte da.
class Uhrenwand extends CustomPainter {
  const Uhrenwand({required this.teil, required this.schluss, required this.tasse, required this.reihen});
  final int teil, reihen;
  final bool schluss;

  /// Was in der dritten Tasse ist; `null`, solange es niemand eingesetzt hat.
  final int? tasse;

  static const _dunkel = Color(0xFF2A1D12), _blatt = Color(0xFFF4ECD8);

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(r)
      ..saveLayer(r, Paint()..colorFilter = Personenfoto.grau)
      ..drawRect(r, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFCDBE9F), Color(0xFFA8926D)]).createShader(r));
    for (var x = 0.0; x < size.width; x += 26) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 13, size.height), Paint()..color = const Color(0x14000000));
    }
    final tisch = size.height * (reihen == 1 ? 0.84 : 0.88), mitte = size.width / 2, breitMitte = size.height * (reihen == 1 ? 0.42 : 0.36);
    final z = math.Random(41), jeSeite = reihen == 1 ? 5 : 3, feld = (mitte - breitMitte / 2) / jeSeite, hoch = tisch / reihen;
    for (var reihe = 0; reihe < reihen; reihe++) {
      for (var i = 0; i < jeSeite * 2; i++) {
        final links = i < jeSeite, x = links ? (i + 0.5) * feld : mitte + breitMitte / 2 + (i - jeSeite + 0.5) * feld;
        final g = math.min(feld, hoch) * (0.3 + z.nextDouble() * 0.07), y = reihe * hoch + hoch * ((reihen > 1 && reihe == reihen - 1 ? 0.36 : 0.44) + (z.nextDouble() - 0.5) * 0.12);
        _uhr(canvas, Offset(x, y), g, (i * 5 + reihe * 3) % 4, z.nextInt(12), z.nextInt(12) * 5);
      }
    }
    _standuhr(canvas, Rect.fromLTRB(mitte - breitMitte / 2, size.height * 0.05, mitte + breitMitte / 2, tisch + 2));
    canvas
      ..drawRect(Rect.fromLTRB(0, tisch, size.width, size.height), Paint()..color = const Color(0xFF5B4228))
      ..drawRect(Rect.fromLTWH(0, tisch, size.width, 2.4), Paint()..color = const Color(0xFF8C6B45));
    if (teil > 0) _tassen(canvas, Offset(mitte + breitMitte * 0.95, tisch), size.height * (reihen == 1 ? 0.13 : 0.085));
    if (schluss) _huete(canvas, Offset(mitte - breitMitte * 1.1, tisch), size.height * (reihen == 1 ? 0.15 : 0.1));
    canvas.restore();
    maleRaster(canvas, r, farbe: const Color(0x2E1A1208), dicke: 1.5);
    canvas
      ..restore()
      ..drawRect(r.deflate(0.8), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.6..color = MDruck.tinte);
  }

  /// Rund, eckig, als Häuschen oder mit Pendel.
  void _uhr(Canvas c, Offset o, double g, int art, int stunde, int minute) {
    final holz = Paint()..color = [const Color(0xFF6E4C2C), const Color(0xFF3E2C1D), const Color(0xFF7D5A35), const Color(0xFF52361F)][art];
    final schatten = Paint()..color = const Color(0x44000000);
    switch (art) {
      case 0:
        c
          ..drawCircle(o + Offset(g * 0.12, g * 0.16), g * 1.12, schatten)
          ..drawCircle(o, g * 1.12, holz);
      case 1:
        final f = Rect.fromCenter(center: o, width: g * 2.15, height: g * 2.15);
        c
          ..drawRect(f.shift(Offset(g * 0.12, g * 0.16)), schatten)
          ..drawRect(f, holz);
      case 2:
        final haus = Path()
          ..moveTo(o.dx - g * 1.1, o.dy + g * 1.15)
          ..lineTo(o.dx - g * 1.1, o.dy - g * 0.75)
          ..lineTo(o.dx, o.dy - g * 1.65)
          ..lineTo(o.dx + g * 1.1, o.dy - g * 0.75)
          ..lineTo(o.dx + g * 1.1, o.dy + g * 1.15)
          ..close();
        c
          ..drawPath(haus.shift(Offset(g * 0.12, g * 0.16)), schatten)
          ..drawPath(haus, holz)
          ..drawPath(Path()..moveTo(o.dx - g * 1.4, o.dy - g * 0.6)..lineTo(o.dx, o.dy - g * 1.75)..lineTo(o.dx + g * 1.4, o.dy - g * 0.6), Paint()..color = _dunkel..style = PaintingStyle.stroke..strokeWidth = g * 0.2);
        for (final x in [-0.35, 0.35]) {
          c
            ..drawLine(o + Offset(g * x, g * 1.15), o + Offset(g * x, g * (1.75 + x * 0.5)), Paint()..color = _dunkel..strokeWidth = g * 0.07)
            ..drawOval(Rect.fromCenter(center: o + Offset(g * x, g * (1.9 + x * 0.5)), width: g * 0.24, height: g * 0.42), Paint()..color = _dunkel);
        }
      default:
        final f = RRect.fromRectAndRadius(Rect.fromLTRB(o.dx - g * 1.05, o.dy - g * 1.15, o.dx + g * 1.05, o.dy + g * 1.95), Radius.circular(g * 0.9));
        c
          ..drawRRect(f.shift(Offset(g * 0.12, g * 0.16)), schatten)
          ..drawRRect(f, holz)
          ..drawLine(o + Offset(0, g * 0.9), o + Offset(g * 0.22, g * 1.5), Paint()..color = const Color(0xFFE2CF9B)..strokeWidth = g * 0.08)
          ..drawCircle(o + Offset(g * 0.22, g * 1.55), g * 0.2, Paint()..color = const Color(0xFFE2CF9B));
    }
    _zifferblatt(c, o, g * 0.88, stunde * 60 + minute);
  }

  void _zifferblatt(Canvas c, Offset o, double g, int minuten) {
    c
      ..drawCircle(o, g, Paint()..color = _blatt)
      ..drawCircle(o, g, Paint()..color = _dunkel..style = PaintingStyle.stroke..strokeWidth = math.max(1, g * 0.06));
    for (var i = 0; i < 12; i++) {
      final w = i * math.pi / 6, r = Offset(math.sin(w), -math.cos(w));
      c.drawLine(o + r * g * (i % 3 == 0 ? 0.72 : 0.8), o + r * g * 0.9, Paint()..color = _dunkel..strokeWidth = math.max(0.8, g * (i % 3 == 0 ? 0.08 : 0.045)));
    }
    void zeiger(double w, double lang, double dick) => c.drawLine(o, o + Offset(math.sin(w), -math.cos(w)) * g * lang, Paint()..color = _dunkel..strokeWidth = math.max(1, g * dick)..strokeCap = StrokeCap.round);
    zeiger(minuten / 720 * math.pi * 2, 0.48, 0.13);
    zeiger(minuten % 60 / 60 * math.pi * 2, 0.72, 0.08);
    c.drawCircle(o, math.max(1.2, g * 0.09), Paint()..color = _dunkel);
  }

  /// Die große Uhr mit zwei Türchen. Im letzten Teil geht sie wieder: Dann ist es elf nach vier, und die Türchen stehen offen.
  void _standuhr(Canvas c, Rect f) {
    final b = f.width, o = Offset(f.center.dx, f.top + b * 0.62), holz = Paint()..color = const Color(0xFF4A2F1B);
    c
      ..drawRect(Rect.fromLTRB(f.left + b * 0.18, f.top + b * 0.3, f.right + b * 0.02, f.bottom), Paint()..color = const Color(0x44000000))
      ..drawPath(Path()..moveTo(f.left, f.top + b * 0.26)..quadraticBezierTo(f.center.dx, f.top - b * 0.22, f.right, f.top + b * 0.26)..close(), holz)
      ..drawRect(Rect.fromLTRB(f.left + b * 0.04, f.top + b * 0.24, f.right - b * 0.04, f.top + b * 1.12), holz)
      ..drawRect(Rect.fromLTRB(f.left + b * 0.16, f.top + b * 1.1, f.right - b * 0.16, f.bottom), holz)
      ..drawRect(Rect.fromLTRB(f.left, f.top + b * 1.08, f.right, f.top + b * 1.15), Paint()..color = const Color(0xFF6E4C2C));
    // Der Kasten mit dem Pendel.
    final kasten = Rect.fromLTRB(f.left + b * 0.27, f.top + b * 1.24, f.right - b * 0.27, f.bottom - b * 0.12);
    if (kasten.height > 0) {
      c
        ..drawRect(kasten, Paint()..color = const Color(0xFF1E140C))
        ..save()
        ..clipRect(kasten)
        ..translate(kasten.center.dx, kasten.top - b * 0.1)
        ..rotate(schluss ? 0.17 : 0)
        ..drawLine(Offset.zero, Offset(0, kasten.height * 0.72), Paint()..color = const Color(0xFFE2CF9B)..strokeWidth = b * 0.035)
        ..drawCircle(Offset(0, kasten.height * 0.76), b * 0.12, Paint()..color = const Color(0xFFE2CF9B))
        ..restore();
    }
    _zifferblatt(c, o, b * 0.36, schluss ? 251 : 250);
    // Zwei Türchen über dem Zifferblatt.
    for (final s in [-1.0, 1.0]) {
      final tuer = Rect.fromCenter(center: Offset(f.center.dx + s * b * 0.13, f.top + b * 0.15), width: b * 0.16, height: b * 0.17);
      c.drawRect(tuer, Paint()..color = schluss ? const Color(0xFF120C07) : const Color(0xFF8C6B45));
      if (schluss) c.drawCircle(tuer.center + Offset(0, b * 0.02), b * 0.055, Paint()..color = _blatt);
    }
  }

  void _tassen(Canvas c, Offset o, double g) {
    for (var i = 0; i < 3; i++) {
      final p = o + Offset(i * g * 1.9 + (i == 2 ? g * 0.7 : 0), 0);
      c
        ..drawOval(Rect.fromCenter(center: p - Offset(0, g * 0.04), width: g * 1.7, height: g * 0.24), Paint()..color = const Color(0xFFE9DFC8))
        ..drawCircle(p + Offset(g * 0.6, -g * 0.55), g * 0.24, Paint()..color = _blatt..style = PaintingStyle.stroke..strokeWidth = g * 0.11)
        ..drawPath(Path()..moveTo(p.dx - g * 0.6, p.dy - g * 0.95)..lineTo(p.dx + g * 0.6, p.dy - g * 0.95)..quadraticBezierTo(p.dx + g * 0.52, p.dy - g * 0.1, p.dx, p.dy - g * 0.1)..quadraticBezierTo(p.dx - g * 0.52, p.dy - g * 0.1, p.dx - g * 0.6, p.dy - g * 0.95)..close(), Paint()..color = _blatt);
      if (i == 2 && tasse == null) continue;
      c.drawOval(Rect.fromCenter(center: p - Offset(0, g * 0.95), width: g * 1.14, height: g * 0.2), Paint()..color = i < 2 ? const Color(0xFF9A6A33) : [const Color(0xFF3F2414), const Color(0xFFB9C08A), const Color(0xFFD8B45C)][tasse!]);
      // Dampf.
      for (final x in [-0.2, 0.2]) {
        c.drawPath(Path()..moveTo(p.dx + g * x, p.dy - g * 1.15)..relativeQuadraticBezierTo(g * 0.22, -g * 0.3, 0, -g * 0.55)..relativeQuadraticBezierTo(-g * 0.2, -g * 0.25, 0, -g * 0.5), Paint()..color = const Color(0x88FFFFFF)..style = PaintingStyle.stroke..strokeWidth = g * 0.09..strokeCap = StrokeCap.round);
      }
    }
  }

  /// Zwei Hüte nebeneinander auf dem Tisch.
  void _huete(Canvas c, Offset o, double g) {
    for (final (i, farbe) in const [Color(0xFF1C1611), Color(0xFF6B5A47)].indexed) {
      final p = o - Offset(i * g * 2.5, 0);
      c
        ..drawOval(Rect.fromCenter(center: p - Offset(0, g * 0.1), width: g * 2.3, height: g * 0.36), Paint()..color = farbe)
        ..drawRRect(RRect.fromRectAndCorners(Rect.fromLTRB(p.dx - g * 0.68, p.dy - g * 1.15, p.dx + g * 0.68, p.dy - g * 0.1), topLeft: Radius.circular(g * 0.45), topRight: Radius.circular(g * 0.45)), Paint()..color = farbe)
        ..drawRect(Rect.fromLTRB(p.dx - g * 0.68, p.dy - g * 0.42, p.dx + g * 0.68, p.dy - g * 0.18), Paint()..color = i == 0 ? const Color(0xFF6B5A47) : const Color(0xFF1C1611));
    }
  }

  @override
  bool shouldRepaint(Uhrenwand alt) => alt.teil != teil || alt.schluss != schluss || alt.tasse != tasse || alt.reihen != reihen;
}
