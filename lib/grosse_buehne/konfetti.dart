import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Papierschnipsel, die einmal von der Decke fallen. Danach ist Ruhe, damit am Fernseher nichts endlos rechnet.
class Konfetti extends StatefulWidget {
  const Konfetti({super.key, required this.farben, this.dauer = const Duration(seconds: 7)});
  final List<Color> farben;
  final Duration dauer;

  @override
  State<Konfetti> createState() => _KonfettiState();
}

class _KonfettiState extends State<Konfetti> with SingleTickerProviderStateMixin {
  late final _fall = AnimationController(vsync: this, duration: widget.dauer);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_fall.isAnimating && !_fall.isCompleted && !MediaQuery.disableAnimationsOf(context)) _fall.forward();
  }

  @override
  void dispose() {
    _fall.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(child: RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: _Schnipsel(_fall, widget.farben))));
}

class _Schnipsel extends CustomPainter {
  _Schnipsel(this.fall, this.farben) : super(repaint: fall);
  final Animation<double> fall;
  final List<Color> farben;

  @override
  void paint(Canvas c, Size s) {
    if (fall.value == 0 || fall.value >= 1) return;
    final w = math.Random(11), t = fall.value, p = Paint();
    for (var i = 0; i < 170; i++) {
      final x0 = w.nextDouble(), wann = w.nextDouble() * 0.45, tempo = 1.5 + w.nextDouble(), schwung = w.nextDouble() * 6.28, dreh = 6 + w.nextDouble() * 14, g = 9 + w.nextDouble() * 11, farbe = farben[w.nextInt(farben.length)];
      final y = (t - wann) * tempo * 1.25;
      if (y < 0 || y > 1.05) continue;
      c
        ..save()
        ..translate(s.width * x0 + 46 * math.sin(schwung + y * 7), s.height * y - 20)
        ..rotate(schwung + y * dreh)
        ..scale(1, math.cos(schwung + y * dreh * 1.6).abs() * 0.85 + 0.15);
      c
        ..drawRect(Rect.fromCenter(center: Offset.zero, width: g, height: g * 0.62), p..color = farbe)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Schnipsel alt) => false;
}
