import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../unruh/bild/holz.dart';

/// Eisen heißt noch nicht erzählt, silber in der Runde gehört, gold selbst gelöst.
enum Schluesselart { eisen, silber, gold }

const _fahnen = [Color(0xFF8E2B3A), Color(0xFF2E6E8E), Color(0xFF3E7D54), Color(0xFF8A5A2B), Color(0xFF6A4A86)];

List<Color> _metall(Schluesselart a) => switch (a) {
  Schluesselart.eisen => const [Color(0xFF8B8580), Color(0xFF5C5753), Color(0xFF34302D)],
  Schluesselart.silber => const [Color(0xFFF6F8FA), Color(0xFFB9C3CC), Color(0xFF74808B)],
  Schluesselart.gold => const [Color(0xFFFFF0B8), Color(0xFFE9B540), Color(0xFF9C6A14)],
};

/// Ein Zimmerschlüssel, der mit dem Ring nach oben in [r] hängt. Daran ein Lederanhänger, wenn [fahne] sagt, in welcher Farbe.
void maleSchluessel(Canvas c, Rect r, Schluesselart art, {int? fahne}) {
  // Gemalt in 40 × 100, der Haken ist oben in der Mitte.
  final g = r.height / 100;
  c
    ..save()
    ..translate(r.center.dx, r.top)
    ..scale(g);
  final farben = _metall(art), metall = Paint()..shader = ui.Gradient.linear(const Offset(-12, 0), const Offset(12, 0), farben, const [0, 0.5, 1]);
  void teil(void Function(Paint) male) {
    c
      ..save()
      ..translate(2, 3);
    male(Paint()..color = const Color(0x66000000));
    c.restore();
    male(metall);
  }

  if (fahne != null) {
    final f = _fahnen[fahne % _fahnen.length];
    c
      ..save()
      ..translate(3, 8)
      ..rotate(-0.42);
    final leder = RRect.fromRectAndRadius(const Rect.fromLTWH(-9, 10, 18, 46), const Radius.circular(8));
    c
      ..drawRRect(leder.shift(const Offset(2, 3)), Paint()..color = const Color(0x66000000))
      ..drawLine(Offset.zero, const Offset(0, 14), Paint()..color = farben[1]..strokeWidth = 2.4)
      ..drawRRect(leder, Paint()..color = f)
      ..drawRRect(leder.deflate(2.6), Paint()..style = PaintingStyle.stroke..strokeWidth = 1.3..color = const Color(0x88FFF0CC))
      ..restore();
  }
  teil((p) {
    c
      ..drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addOval(const Rect.fromLTWH(-15, 0, 30, 32))
          ..addOval(const Rect.fromLTWH(-8, 7, 16, 17)),
        p,
      )
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-7, 31, 14, 6), const Radius.circular(2)), p)
      ..drawRect(const Rect.fromLTWH(-3.6, 36, 7.2, 58), p)
      ..drawRect(const Rect.fromLTWH(3, 72, 14, 7), p)
      ..drawRect(const Rect.fromLTWH(3, 84, 11, 8), p)
      ..drawRect(const Rect.fromLTWH(12, 72, 5, 12), p);
  });
  c
    ..drawArc(const Rect.fromLTWH(-12, 3, 24, 26), 3.5, 1.3, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round..color = const Color(0x99FFFFFF))
    ..restore();
}

/// Der Haken mit dem Schlüssel für das Brett.
class Schluesselbild extends CustomPainter {
  const Schluesselbild(this.art, {this.fahne, this.leer = false});
  final Schluesselart art;
  final int? fahne;
  final bool leer;

  @override
  void paint(Canvas c, Size s) {
    if (!leer) maleSchluessel(c, Rect.fromLTRB(0, s.height * 0.04, s.width, s.height), art, fahne: fahne);
    maleSchraube(c, Offset(s.width / 2, s.height * 0.05), s.height * 0.045);
    c.drawArc(Rect.fromCenter(center: Offset(s.width / 2, s.height * 0.08), width: s.height * 0.1, height: s.height * 0.12), 0, 3.14, false, Paint()..style = PaintingStyle.stroke..strokeWidth = s.height * 0.03..color = Holz.messing);
  }

  @override
  bool shouldRepaint(Schluesselbild alt) => alt.art != art || alt.fahne != fahne || alt.leer != leer;
}
