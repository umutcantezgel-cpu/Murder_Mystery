import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'auftritt.dart';

/// Alle um den Tisch, in der Mitte das Gerät, das zur nächsten Person rutscht.
class Weiterreichen extends StatelessWidget {
  const Weiterreichen({super.key, required this.leute, required this.zu, required this.ausser});
  final List<Platz> leute;

  /// Wer es bekommt; mit [ausser] stattdessen alle anderen, dann bleibt es in der Mitte.
  final int zu;
  final int? ausser;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder(
    tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.0, end: 1.0),
    duration: const Duration(milliseconds: 1100),
    curve: Curves.easeInOutCubic,
    builder: (context, t, _) => Tafelrunde(leute: leute, wichtig: zu, maler: (orte, kopf) => _Wegmaler(t, orte, kopf, ausser == null ? {zu} : {for (var i = 0; i < orte.length; i++) if (i != ausser) i}, ausser == null)),
  );
}

class _Wegmaler extends CustomPainter {
  const _Wegmaler(this.t, this.orte, this.kopf, this.wer, this.rutscht);
  final double t, kopf;
  final List<Offset> orte;
  final Set<int> wer;
  final bool rutscht;

  @override
  void paint(Canvas c, Size s) {
    final mitte = orte.reduce((a, b) => a + b) / orte.length.toDouble();
    for (final i in wer) {
      c.drawCircle(
        orte[i],
        kopf / 2 + 5,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..color = const Color(0xFFFFD36E).withValues(alpha: t),
      );
    }
    var wo = mitte, dreh = 0.0;
    if (rutscht) {
      final hin = orte[wer.single] - mitte, lang = hin.distance, frei = math.max(0.0, lang - kopf * 0.5 - 46), e = hin / lang;
      dreh = hin.direction + math.pi / 2;
      wo = mitte + e * frei * t;
      // Die Spur auf der Tischplatte.
      for (var d = 0.0; d < frei * t - 30; d += 16) {
        c.drawCircle(mitte + e * d, 3, Paint()..color = const Color(0x99FFF1D2));
      }
    }
    c
      ..save()
      ..translate(wo.dx, wo.dy)
      ..rotate(dreh * t);
    final huelle = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: 40, height: 66), const Radius.circular(8));
    c
      ..drawRRect(huelle.shift(const Offset(0, 4)), Paint()..color = const Color(0x66000000))
      ..drawRRect(huelle, Paint()..color = const Color(0xFF241A2C))
      ..drawRRect(huelle.deflate(4), Paint()..color = const Color(0xFFF3E6C8))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-9, -18, 9, -14), const Radius.circular(2)), Paint()..color = const Color(0xFFDB4A2B))
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTRB(-11, -8, 11, 14), const Radius.circular(3)), Paint()..color = const Color(0x33241A2C))
      ..restore();
  }

  @override
  bool shouldRepaint(_Wegmaler alt) => alt.t != t || alt.wer != wer;
}
