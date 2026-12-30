import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'band.dart';

/// Wie jemand aussieht, wenn das Licht angeht.
enum Gestalt { mann, frau, kind, hund, gans, pferd }

/// Zeichnet [p] mit den Füßen auf [boden], [h] hoch. [schritt] ist der Stand der Beine
/// (0 bis 1, läuft mit jedem Schritt einmal durch), [rechts] die Blickrichtung.
void maleFigur(Canvas canvas, Person p, Offset boden, double h, {double schritt = 0, bool geht = false, bool rechts = true, double sicht = 1}) {
  if (sicht <= 0) return;
  final farbe = p.schuh.farbe, dunkel = Color.lerp(farbe, const Color(0xFF1B1014), 0.55)!, hell = Color.lerp(farbe, Colors.white, 0.28)!;
  Paint f(Color c) => Paint()..color = c.withValues(alpha: c.a * sicht);
  Paint s(Color c, double w) => f(c)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round;
  const haut = Color(0xFFF0C9A0), haar = Color(0xFF2A1A17);
  canvas
    ..save()
    ..translate(boden.dx, boden.dy)
    ..drawOval(Rect.fromCenter(center: Offset.zero, width: h * 0.46, height: h * 0.11), f(const Color(0x66000000)))
    ..scale((rechts ? 1 : -1) * h / 100, h / 100);
  final w = geht ? math.sin(schritt * math.pi * 2) : 0.0, wipp = geht ? (math.cos(schritt * math.pi * 4) - 1) * 1.1 : 0.0;
  switch (p.gestalt) {
    case Gestalt.hund:
      for (final (x, z) in const [(-15.0, 1.0), (-10.0, -1.0), (11.0, -1.0), (16.0, 1.0)]) {
        canvas.drawLine(Offset(x, -20), Offset(x + w * z * 5, -1), s(dunkel, 4.6));
      }
      canvas
        ..drawLine(const Offset(-18, -27), Offset(-27, -38 + w * 3), s(farbe, 4))
        ..drawRRect(RRect.fromLTRBR(-20, -33, 20, -16, const Radius.circular(9)), f(farbe))
        ..drawOval(const Rect.fromLTRB(12, -47, 30, -29), f(farbe))
        ..drawOval(const Rect.fromLTRB(24, -39, 37, -30), f(hell))
        ..drawOval(const Rect.fromLTRB(11, -47, 19, -30), f(dunkel))
        ..drawCircle(const Offset(36, -36), 1.8, f(haar))
        ..drawCircle(const Offset(25, -40), 1.4, f(haar));
    case Gestalt.pferd:
      // Ein Ringelspielpferd an seiner Stange.
      const gold = Color(0xFFE8B64C);
      canvas
        ..drawLine(const Offset(0, -104), const Offset(0, 0), s(gold, 2.4))
        ..translate(0, -12 + 5 * math.sin(schritt * math.pi * 2));
      for (final (x, z) in const [(-19.0, 1.0), (-13.0, -1.0), (13.0, -1.0), (20.0, 1.0)]) {
        canvas.drawLine(Offset(x, -26), Offset(x + z * 8, -6), s(dunkel, 5));
      }
      canvas
        ..drawLine(const Offset(-24, -36), const Offset(-35, -20), s(haar, 6))
        ..drawRRect(RRect.fromLTRBR(-25, -42, 25, -20, const Radius.circular(11)), f(farbe))
        ..drawLine(const Offset(20, -34), const Offset(31, -58), s(farbe, 12))
        ..drawOval(const Rect.fromLTRB(24, -68, 46, -54), f(farbe))
        ..drawLine(const Offset(16, -44), const Offset(27, -64), s(haar, 5))
        ..drawRRect(RRect.fromLTRBR(-9, -46, 9, -30, const Radius.circular(4)), f(const Color(0xFFB3261E)))
        ..drawCircle(const Offset(36, -62), 1.8, f(haar));
    case Gestalt.gans:
      const weiss = Color(0xFFF7F0E2), gelb = Color(0xFFE6952D);
      canvas
        ..drawLine(const Offset(-2, -12), Offset(-2 + w * 4, 0), s(gelb, 2.6))
        ..drawLine(const Offset(4, -12), Offset(4 - w * 4, 0), s(gelb, 2.6))
        ..drawPath(
            Path()
              ..moveTo(-26, -28)
              ..quadraticBezierTo(-18, -8, 4, -9)
              ..quadraticBezierTo(20, -10, 17, -27)
              ..quadraticBezierTo(4, -35, -10, -28)
              ..close(),
            f(weiss))
        ..drawLine(const Offset(13, -24), const Offset(17, -46), s(weiss, 6.5))
        ..drawCircle(const Offset(18, -48), 5.4, f(weiss))
        ..drawPath(Path()..addPolygon(const [Offset(22, -50), Offset(31, -47), Offset(22, -45)], true), f(gelb))
        ..drawCircle(const Offset(20, -49), 1.1, f(haar));
    case Gestalt.mann || Gestalt.frau || Gestalt.kind:
      final kind = p.gestalt == Gestalt.kind, frau = p.gestalt == Gestalt.frau;
      canvas.translate(0, wipp);
      if (kind) canvas.scale(0.72, 0.72);
      final huefte = frau ? -34.0 : -40.0;
      for (final z in const [-1.0, 1.0]) {
        final fuss = Offset(z * (2.6 + w.abs() * 1.5) + z * w * 9, -2 - math.max(0, z * w) * 4);
        canvas
          ..drawLine(Offset(z * 3.4, huefte), fuss, s(z < 0 ? const Color(0xFF241B24) : const Color(0xFF332733), 5.4))
          ..drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(fuss.dx - 4, fuss.dy - 2.5, 11.5, 5), const Radius.circular(2.4)), f(farbe));
      }
      final rumpf = Path();
      if (frau) {
        rumpf
          ..moveTo(-8, -72)
          ..lineTo(8, -72)
          ..lineTo(7, -54)
          ..quadraticBezierTo(17, -36, 16, -27)
          ..lineTo(-16, -27)
          ..quadraticBezierTo(-17, -36, -7, -54);
      } else {
        rumpf
          ..moveTo(-10, -74)
          ..lineTo(10, -74)
          ..quadraticBezierTo(13, -52, 12.5, -33)
          ..lineTo(-12.5, -33)
          ..quadraticBezierTo(-13, -52, -10, -74);
      }
      rumpf.close();
      canvas
        ..drawPath(rumpf, f(farbe))
        ..save()
        ..clipPath(rumpf)
        ..drawRect(const Rect.fromLTRB(-20, -80, -3, 0), f(dunkel.withValues(alpha: 0.55)))
        ..restore()
        // Arme: der vordere schwingt mit.
        ..drawLine(const Offset(6, -70), Offset(9 - w * 8, -46), s(hell, 5))
        ..drawCircle(Offset(9 - w * 8, -44.5), 2.8, f(haut))
        ..drawRect(const Rect.fromLTRB(-2.4, -79, 2.8, -71), f(haut));
      if (frau) {
        // Das Haar liegt hinter dem Gesicht, der Knoten im Nacken.
        canvas
          ..drawOval(const Rect.fromLTRB(-10, -98.5, 8, -78), f(haar))
          ..drawCircle(const Offset(-9.5, -91), 4.6, f(haar));
      }
      canvas.drawOval(frau ? const Rect.fromLTRB(-4.6, -93.5, 8.6, -77) : const Rect.fromLTRB(-7, -95, 8, -77), f(haut));
      if (kind) {
        canvas
          ..drawArc(const Rect.fromLTRB(-8.6, -98, 8.8, -80), math.pi, math.pi, true, f(dunkel))
          ..drawRect(const Rect.fromLTRB(2, -90.4, 13, -88.4), f(dunkel));
      } else if (!frau) {
        canvas
          ..drawRRect(RRect.fromLTRBAndCorners(-7.6, -103, 8, -90, topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), f(dunkel))
          ..drawRRect(RRect.fromLTRBR(-12, -91.5, 13, -88.6, const Radius.circular(1.4)), f(dunkel));
      }
      if (p.schuh.zweiter == 'stock') canvas.drawLine(Offset(9 - w * 8, -44), Offset(17 + w * 5, -1), s(const Color(0xFF5B3A20), 2.6));
      // Der lange weiße Stock pendelt vor den Füßen.
      if (p.schuh.zweiter == 'taststock') canvas.drawLine(Offset(9 - w * 8, -44), Offset(27 + w * 9, -1), s(const Color(0xFFF7F2E8), 2.2));
  }
  canvas.restore();
}
