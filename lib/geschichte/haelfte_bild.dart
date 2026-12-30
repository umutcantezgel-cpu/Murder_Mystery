import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../ui/pfade.dart';
import 'schattenriss.dart';

/// Das Bild der großen Geschichte: Brandts Schattenriss, mitten durchgerissen. Links liegt die
/// Hälfte mit Hut und Mantelkragen, rechts fehlt das Gesicht; nur ein gestrichelter Umriss sagt,
/// wo es war. Ein roter Faden führt aus dem Bild. Füllt den Platz, unten bündig.
class HaelfteBild extends StatelessWidget {
  const HaelfteBild({super.key, this.gezogen = 1});

  /// Wie weit der Faden schon gezogen ist, 0 bis 1.
  final double gezogen;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: CustomPaint(painter: HaelfteMaler(gezogen: gezogen), size: Size.infinite),
  );
}

/// Der Maler dazu, auch für die Bilder der Shopseite (tool/steam/figuren.dart).
class HaelfteMaler extends CustomPainter {
  const HaelfteMaler({this.faden = true, this.gezogen = 1});

  /// Der rote Faden vom Blatt bis an den rechten Rand.
  final bool faden;
  final double gezogen;

  static const _papier = Color(0xFFF1E9DA);
  static const _schwarz = Color(0xFF121013);
  
  /// Das Rot des Fadens, der durch die ganze Geschichte führt.
  static const rot = Color(0xFFD5162F);

  /// Der Riss: eine gezackte Linie von oben nach unten um die Mitte des Kopfes.
  static Path _riss(double x, double oben, double unten, int samen, double weite) {
    final z = math.Random(samen);
    final p = Path()..moveTo(x + (z.nextDouble() - 0.5) * weite, oben);
    for (var y = oben; y < unten;) {
      y += 1.6 + z.nextDouble() * 4.2;
      p.lineTo(x + math.sin(y * 0.09) * weite * 0.7 + (z.nextDouble() - 0.5) * weite, math.min(y, unten));
    }
    return p;
  }

  static Path _links(Path riss, double oben, double unten, double links) => Path.from(riss)
    ..lineTo(links, unten)
    ..lineTo(links, oben)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    // Das Feld des Schattenrisses ist 100 × 125; das Blatt steht unten über den Rand hinaus.
    final m = math.min(size.width / 118, size.height / 128);
    canvas
      ..save()
      ..translate(size.width / 2 - 52 * m, size.height - 121 * m)
      ..scale(m);
    final profil = schattenrisse['brandt']!;
    final kopf = SchattenrissMaler.kopf(profil);
    final stuecke = [for (final s in profil.zusatz) _stueck(s)];
    final alles = stuecke.fold(kopf, (a, b) => verschneide(PathOperation.union, a, b));

    // Was fehlt: der Umriss der rechten Hälfte, nur gestrichelt.
    final riss = _riss(53, -4, 130, 11, 3.4);
    final linkeSeite = _links(riss, -4, 130, -40);
    canvas
      ..save()
      ..clipPath(verschneide(PathOperation.difference, Path()..addRect(const Rect.fromLTRB(-60, -20, 180, 140)), linkeSeite));
    final strich = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x73FFFFFF);
    for (final x in alles.computeMetrics()) {
      for (var d = 0.0; d < x.length; d += 4.4) {
        canvas.drawPath(x.extractPath(d, d + 2.4), strich);
      }
    }
    canvas.restore();

    // Das Blatt: erst sein Schatten, dann der helle Faserrand des Risses, dann die Fläche.
    canvas
      ..save()
      ..translate(3, 0)
      ..rotate(-0.035);
    final blatt = verschneide(PathOperation.intersect, linkeSeite, Path()..addRect(const Rect.fromLTRB(-2, 0, 80, 130)));
    final faser = verschneide(PathOperation.intersect, _links(_riss(55.2, -4, 130, 29, 2.8), -4, 130, -40), Path()..addRect(const Rect.fromLTRB(-2, 0, 80, 130)));
    canvas
      ..drawPath(
        faser.shift(const Offset(1.4, 1.8)),
        Paint()
          ..color = const Color(0x99000000)
          ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 3),
      )
      ..drawPath(faser, Paint()..color = Colors.white)
      ..drawPath(blatt, Paint()..shader = ui.Gradient.linear(const Offset(0, 0), const Offset(40, 125), const [_papier, Color(0xFFD9CCB4)]))
      ..save()
      ..clipPath(blatt)
      ..drawPath(alles, Paint()..color = _schwarz);
    for (final (i, s) in profil.zusatz.indexed) {
      if (s.luft) canvas.drawPath(stuecke[i], Paint()..color = _papier);
    }
    canvas
      ..restore()
      ..restore();

    // Der Faden: vom Blatt quer durch das, was fehlt, und aus dem Bild.
    if (!faden) return canvas.restore();
    final ganz = Path()
      ..moveTo(41, 60)
      ..cubicTo(58, 71, 74, 49, 92, 55)
      ..cubicTo(108, 60, 118, 45, 170, 38);
    final linie = gezogen >= 1 ? ganz : ganz.computeMetrics().fold(Path(), (p, m) => p..addPath(m.extractPath(0, m.length * gezogen), Offset.zero));
    canvas
      ..drawPath(
        linie.shift(const Offset(0.6, 1.4)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..color = const Color(0x80000000)
          ..maskFilter = const ui.MaskFilter.blur(BlurStyle.normal, 1),
      )
      ..drawPath(
        linie,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.95
          ..strokeCap = StrokeCap.round
          ..color = rot,
      )
      ..drawCircle(const Offset(41.4, 60.8), 2.2, Paint()..color = const Color(0x80000000))
      ..drawCircle(const Offset(41, 60), 2, Paint()..color = rot)
      ..drawCircle(const Offset(40.4, 59.3), 0.6, Paint()..color = const Color(0xCCFFFFFF))
      ..restore();
  }

  static Path _stueck(Papierstueck s) => s.eckig ? (Path()..addPolygon(s.punkte, !s.offen)) : SchattenrissMaler.kurve(s.punkte, zu: !s.offen);

  @override
  bool shouldRepaint(HaelfteMaler alt) => alt.faden != faden || alt.gezogen != gezogen;
}
