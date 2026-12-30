import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../stil/stil.dart';

/// Eine große Uhr für die Leinwand: ein Ring aus Lämpchen, die nacheinander ausgehen, und in der Mitte die Sekunden.
class Saaluhr extends StatelessWidget {
  const Saaluhr({super.key, required this.rest, required this.ganz, this.groesse = 300});
  final ValueListenable<double> rest;
  final int ganz;
  final double groesse;

  @override
  Widget build(BuildContext context) {
    final f = MFarben.von(context);
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: groesse,
        child: ValueListenableBuilder(
          valueListenable: rest,
          builder: (context, r, _) {
            final s = r.ceil(), knapp = s <= 10;
            return Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: _Lampenring((r / math.max(1, ganz)).clamp(0, 1), knapp ? const Color(0xFFFF7A5C) : f.akzent)),
                Center(
                  child: AnimatedScale(
                    scale: knapp && s.isOdd && !MediaQuery.disableAnimationsOf(context) ? 1.12 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: Text(s >= 100 ? '${s ~/ 60}:${'${s % 60}'.padLeft(2, '0')}' : '$s', style: MRohSchrift.titel.copyWith(fontSize: groesse * (s >= 100 ? 0.3 : 0.42), height: 1, color: knapp ? const Color(0xFFFF9C80) : const Color(0xFFFFF6E4))),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Lampenring extends CustomPainter {
  const _Lampenring(this.anteil, this.farbe);
  final double anteil;
  final Color farbe;

  static const _lampen = 36;
  int get _an => (anteil * _lampen).ceil();

  @override
  void paint(Canvas c, Size s) {
    final m = s.center(Offset.zero), r = s.width / 2;
    c
      ..drawCircle(m, r, Paint()..color = const Color(0xFF2A0F20))
      ..drawCircle(m, r * 0.8, Paint()..color = const Color(0xFF3D1730))
      ..drawCircle(
        m,
        r * 0.985,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.03
          ..color = const Color(0xFFC79539),
      );
    final an = _an;
    for (var i = 0; i < _lampen; i++) {
      final w = i / _lampen * math.pi * 2, o = m + Offset(math.sin(w), -math.cos(w)) * r * 0.89, hell = i < an;
      if (hell) c.drawCircle(o, r * 0.085, Paint()..color = farbe.withValues(alpha: 0.28));
      c.drawCircle(o, r * 0.047, Paint()..color = hell ? Color.lerp(farbe, Colors.white, 0.45)! : const Color(0xFF5A2A48));
    }
  }

  @override
  bool shouldRepaint(_Lampenring alt) => alt._an != _an || alt.farbe != farbe;
}
