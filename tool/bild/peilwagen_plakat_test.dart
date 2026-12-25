// Malt Plakat und Hintergrund von „Der Peilwagen“ für die Startseite:
//   flutter test --no-pub tool/bild/peilwagen_plakat_test.dart
//   →  build/plakate/peilwagen.png (freigestellt, 1200 × 800) und build/kulissen/peilwagen_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/peilwagen/leute.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

import '../../test/schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  Future<void> lege(WidgetTester t, String datei, Size g, Widget bild) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    final rahmen = GlobalKey();
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: RepaintBoundary(key: rahmen, child: bild)));
    await t.pump(const Duration(milliseconds: 50));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File(datei)
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }

  Widget kopf(String wer, Rect fenster, double g, Offset ab) => Positioned.fromRect(
    rect: fenster,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: OverflowBox(maxWidth: g, maxHeight: g, alignment: Alignment.topLeft, child: Transform.translate(offset: ab, child: Portrait(look: aussehen(wer), size: g, background: false))),
    ),
  );

  testWidgets(
    'Plakat',
    (t) => lege(
      t,
      'build/plakate/peilwagen.png',
      const Size(1200, 800),
      Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _Hinten())),
          const Positioned.fill(child: CustomPaint(painter: _Wagen())),
          kopf('sperl', const Rect.fromLTRB(470, 432, 640, 556), 176, const Offset(-2, -10)),
          kopf('vrba', const Rect.fromLTRB(716, 432, 850, 556), 176, const Offset(-22, -10)),
          const Positioned.fill(child: CustomPaint(painter: _Glas())),
        ],
      ),
    ),
  );
  testWidgets('Gasse', (t) => lege(t, 'build/kulissen/peilwagen_1.png', const Size(1600, 900), const CustomPaint(size: Size(1600, 900), painter: _Gasse())));
}

Paint _v(int c) => Paint()..color = Color(c);
Paint _s(int c, double w) => _v(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;
Paint _lauf(Offset a, Offset b, List<int> c) => Paint()..shader = ui.Gradient.linear(a, b, [for (final x in c) Color(x)], [for (var i = 0; i < c.length; i++) i / (c.length - 1)]);

/// Ein Wiener Zinshaus von vorn. [licht]: welche Fenster brennen.
void _haus(Canvas c, Rect r, int wand, Set<int> licht, {int spalten = 4, int stock = 5, double dach = 46}) {
  c
    ..drawPath(
      Path()
        ..moveTo(r.left - 6, r.top)
        ..lineTo(r.left + 16, r.top - dach)
        ..lineTo(r.right - 16, r.top - dach)
        ..lineTo(r.right + 6, r.top)
        ..close(),
      _v(0xFF1B2B36),
    )
    ..drawRect(r, _lauf(r.topLeft, r.bottomLeft, [wand, Color.lerp(Color(wand), const Color(0xFF070E14), 0.45)!.toARGB32()]))
    ..drawRect(Rect.fromLTRB(r.left - 8, r.top - 4, r.right + 8, r.top + 8), _v(0xFF4C6472));
  final b = r.width / spalten, h = r.height / stock;
  for (var i = 0; i < spalten * stock; i++) {
    final m = Offset(r.left + (i % spalten + 0.5) * b, r.top + (i ~/ spalten + 0.52) * h), an = licht.contains(i);
    final f = Rect.fromCenter(center: m, width: b * 0.44, height: h * 0.6);
    if (an) c.drawRect(f.inflate(7), _v(0x33FFC873)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    c
      ..drawRect(f, _v(an ? 0xFFFFD487 : 0xFF12222C))
      ..drawRect(f, _s(an ? 0xFF6B4A24 : 0xFF31485a, 2.4))
      ..drawLine(f.topCenter, f.bottomCenter, _s(an ? 0xFF6B4A24 : 0xFF31485a, 2))
      ..drawRect(Rect.fromLTRB(f.left - 4, f.bottom, f.right + 4, f.bottom + 4), _v(0xFF55707F));
  }
}

/// Der Mond, die Häuser mit den Fenstern, hinter denen gesendet wird, und die Straße.
class _Hinten extends CustomPainter {
  const _Hinten();

  @override
  void paint(Canvas c, Size g) {
    const m = Offset(560, 322);
    c.drawCircle(m, 306, Paint()..shader = ui.Gradient.radial(const Offset(520, 280), 330, const [Color(0xFFFFE9B8), Color(0xFFF3BE62), Color(0xFFD98A34)], const [0.0, 0.62, 1]));
    _haus(c, const Rect.fromLTRB(28, 298, 262, 716), 0xFF2D4654, const {5, 14}, stock: 5);
    _haus(c, const Rect.fromLTRB(262, 378, 440, 716), 0xFF24394A, const {7}, spalten: 3, stock: 4);
    _haus(c, const Rect.fromLTRB(918, 254, 1172, 716), 0xFF2A4352, const {2, 9, 17}, stock: 5);
    // Antennen auf den Dächern, und wer sendet, von dem gehen Bögen aus.
    for (final (x, y) in const [(94.0, 252.0), (350.0, 332.0), (1046.0, 208.0)]) {
      c
        ..drawLine(Offset(x, y), Offset(x, y - 74), _s(0xFF8AA3B0, 5))
        ..drawLine(Offset(x - 24, y - 62), Offset(x + 24, y - 62), _s(0xFF8AA3B0, 4))
        ..drawLine(Offset(x - 16, y - 46), Offset(x + 16, y - 46), _s(0xFF8AA3B0, 4));
      for (var i = 0; i < 3; i++) {
        c.drawArc(Rect.fromCircle(center: Offset(x, y - 74), radius: 24.0 + 19 * i), -math.pi * 0.92, math.pi * 0.84, false, _s(0xFF8FE0C8, 6 - i * 1.2)..color = const Color(0xFF8FE0C8).withValues(alpha: 0.95 - 0.25 * i));
      }
    }
    c
      ..drawRRect(RRect.fromLTRBR(8, 712, 1192, 794, const Radius.circular(14)), _lauf(const Offset(0, 712), const Offset(0, 794), const [0xFF6F8490, 0xFF35464F]))
      ..drawLine(const Offset(18, 715), const Offset(1182, 715), _s(0xFFE4EEF2, 6));
    for (var x = 40.0; x < 1170; x += 96) {
      c.drawLine(Offset(x, 758), Offset(x + 48, 758), _s(0x66E4EEF2, 5));
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Der graue Kastenwagen mit dem Ring auf dem Dach.
class _Wagen extends CustomPainter {
  const _Wagen();

  @override
  void paint(Canvas c, Size g) {
    // Der Ring: Er steht quer zum Mond, damit man ihn als Ring sieht.
    const ring = Offset(566, 200);
    c
      ..drawLine(const Offset(566, 320), const Offset(566, 398), _s(0xFF1A242B, 26))
      ..drawLine(const Offset(566, 320), const Offset(566, 398), _s(0xFF7E929E, 14))
      ..drawCircle(ring, 132, _s(0xFF1A242B, 34))
      ..drawCircle(ring, 132, _s(0xFFB9C9D1, 22))
      ..drawArc(Rect.fromCircle(center: ring, radius: 137), -2.6, 1.5, false, _s(0xFFF4FAFC, 6))
      ..drawLine(ring - const Offset(0, 130), ring + const Offset(0, 130), _s(0xFF52666F, 9))
      ..drawCircle(ring, 13, _v(0xFFD8452E))
      ..drawRRect(RRect.fromLTRBR(534, 372, 598, 404, const Radius.circular(8)), _v(0xFF4E626D));
    // Karosserie.
    final form = Path()
      ..moveTo(330, 700)
      ..lineTo(330, 450)
      ..quadraticBezierTo(330, 398, 384, 398)
      ..lineTo(802, 398)
      ..quadraticBezierTo(850, 398, 874, 444)
      ..lineTo(908, 556)
      ..quadraticBezierTo(958, 566, 962, 612)
      ..lineTo(962, 700)
      ..close();
    c
      ..drawPath(form.shift(const Offset(0, 8)), _v(0x66070E14)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12))
      ..drawPath(form, _lauf(const Offset(0, 398), const Offset(0, 700), const [0xFFA9BAC3, 0xFF7D919C, 0xFF56707D]))
      ..drawPath(form, _s(0xFF1A242B, 7));
    c.save();
    c.clipPath(form);
    c
      ..drawRect(const Rect.fromLTRB(320, 584, 980, 606), _v(0xFFE9A84C))
      ..drawRect(const Rect.fromLTRB(320, 606, 980, 612), _v(0xFF1A242B))
      ..drawRect(const Rect.fromLTRB(320, 398, 980, 418), _v(0xFFEFF6F8))
      ..drawRect(const Rect.fromLTRB(320, 676, 980, 710), _v(0xFF2A3942));
    c.restore();
    // Fenster: Im Kasten brennt Licht.
    for (final r in const [Rect.fromLTRB(470, 432, 640, 556), Rect.fromLTRB(716, 432, 850, 556)]) {
      c
        ..drawRRect(RRect.fromRectAndRadius(r.inflate(8), const Radius.circular(20)), _v(0xFF1A242B))
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), _lauf(r.topLeft, r.bottomLeft, const [0xFFFFD98E, 0xFFC27B33]));
    }
    // Türen, Griffe, das Posthorn.
    c
      ..drawLine(const Offset(678, 420), const Offset(678, 676), _s(0xFF1A242B, 4))
      ..drawLine(const Offset(444, 420), const Offset(444, 676), _s(0xFF1A242B, 4))
      ..drawRRect(RRect.fromLTRBR(692, 622, 730, 632, const Radius.circular(5)), _v(0xFFEFF6F8))
      ..drawArc(Rect.fromCircle(center: const Offset(560, 642), radius: 20), 0.3, 5.6, false, _s(0xFFE9A84C, 8))
      ..drawLine(const Offset(576, 654), const Offset(608, 660), _s(0xFFE9A84C, 8));
    for (var i = 0; i < 5; i++) {
      c.drawLine(Offset(356, 470 + i * 17), Offset(420, 470 + i * 17), _s(0xFF3A4C57, 6));
    }
    // Räder, Scheinwerfer.
    for (final x in const [440.0, 850.0]) {
      c
        ..drawCircle(Offset(x, 700), 64, _v(0xFF141C22))
        ..drawCircle(Offset(x, 700), 50, _v(0xFF26343E))
        ..drawCircle(Offset(x, 700), 30, _v(0xFFC9D6DC))
        ..drawCircle(Offset(x, 700), 12, _v(0xFF7D919C));
    }
    c
      ..drawPath(
        Path()
          ..moveTo(956, 612)
          ..lineTo(1190, 566)
          ..lineTo(1190, 716)
          ..lineTo(956, 648)
          ..close(),
        Paint()..shader = ui.Gradient.linear(const Offset(956, 0), const Offset(1190, 0), const [Color(0xCCFFE3A0), Color(0x00FFE3A0)]),
      )
      ..drawCircle(const Offset(946, 630), 21, _v(0xFF1A242B))
      ..drawCircle(const Offset(946, 630), 15, _v(0xFFFFF0C4));
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Spiegelungen auf den Scheiben und Schnee, der in der Laterne steht.
class _Glas extends CustomPainter {
  const _Glas();

  @override
  void paint(Canvas c, Size g) {
    for (final r in const [Rect.fromLTRB(470, 432, 640, 556), Rect.fromLTRB(716, 432, 850, 556)]) {
      c
        ..save()
        ..clipRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)))
        ..drawPath(
          Path()
            ..moveTo(r.left + 12, r.top)
            ..lineTo(r.left + 54, r.top)
            ..lineTo(r.left + 6, r.bottom)
            ..lineTo(r.left - 36, r.bottom)
            ..close(),
          _v(0x40FFFFFF),
        )
        ..restore()
        ..drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(16)), _s(0xFF1A242B, 6));
    }
    final z = math.Random(5);
    for (var i = 0; i < 70; i++) {
      final o = Offset(30 + z.nextDouble() * 1140, 60 + z.nextDouble() * 640), r = 2 + z.nextDouble() * 4;
      // Nicht ins Gesicht.
      if (!const Rect.fromLTRB(455, 420, 865, 570).contains(o)) c.drawCircle(o, r, _v(0xDDF4FAFC));
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Die Gasse, in der alle schlafen, nur einer nicht.
class _Gasse extends CustomPainter {
  const _Gasse();

  @override
  void paint(Canvas c, Size g) {
    c.drawRect(Offset.zero & g, _lauf(Offset.zero, const Offset(0, 900), const [0xFF0A1A26, 0xFF1D4358, 0xFF33596A]));
    final z = math.Random(11);
    for (var i = 0; i < 90; i++) {
      c.drawCircle(Offset(z.nextDouble() * 1600, z.nextDouble() * 420), 1 + z.nextDouble() * 1.6, _v(0x99F4FAFC));
    }
    c.drawCircle(const Offset(1240, 170), 74, Paint()..shader = ui.Gradient.radial(const Offset(1220, 150), 90, const [Color(0xFFFFF0C8), Color(0xFFE9C278)]));
    _haus(c, const Rect.fromLTRB(40, 300, 350, 770), 0xFF2D4654, const {7}, stock: 5);
    _haus(c, const Rect.fromLTRB(350, 380, 590, 770), 0xFF24394A, const {}, spalten: 3, stock: 4);
    _haus(c, const Rect.fromLTRB(590, 250, 940, 770), 0xFF304B59, const {13}, spalten: 5, stock: 5);
    _haus(c, const Rect.fromLTRB(940, 360, 1200, 770), 0xFF223747, const {4}, spalten: 3, stock: 4);
    _haus(c, const Rect.fromLTRB(1200, 310, 1570, 770), 0xFF2B4452, const {}, spalten: 5, stock: 5);
    c
      ..drawRect(const Rect.fromLTRB(0, 766, 1600, 900), _lauf(const Offset(0, 766), const Offset(0, 900), const [0xFF6A7F8A, 0xFF2A3942]))
      ..drawLine(const Offset(0, 768), const Offset(1600, 768), _s(0xFFDCE8ED, 7));
    for (final x in const [196.0, 1180.0]) {
      c
        ..drawLine(Offset(x, 790), Offset(x, 520), _s(0xFF101A20, 12))
        ..drawCircle(Offset(x, 505), 90, Paint()..shader = ui.Gradient.radial(Offset(x, 505), 90, const [Color(0x88FFD487), Color(0x00FFD487)]))
        ..drawCircle(Offset(x, 505), 17, _v(0xFFFFE9B8));
    }
    for (var i = 0; i < 150; i++) {
      c.drawCircle(Offset(z.nextDouble() * 1600, z.nextDouble() * 860), 1.4 + z.nextDouble() * 3, _v(0xAAF4FAFC));
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
