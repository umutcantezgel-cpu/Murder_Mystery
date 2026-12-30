// Malt Plakat und Hintergrund von „Der Butler war’s!“ für die Startseite:
//   flutter test --no-pub tool/bild/butler_plakat_test.dart
//   →  build/plakate/butler.png (freigestellt, 1200 × 800) und build/kulissen/butler_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart';

import '../../test/party_widgets/hilfe.dart' show echteSchriften;

Future<void> _speichere(String datei, Size s, void Function(Canvas) male) async {
  final r = ui.PictureRecorder();
  male(Canvas(r));
  final b = await r.endRecording().toImage(s.width.round(), s.height.round()), png = await b.toByteData(format: ui.ImageByteFormat.png);
  File(datei)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void _glocke(Canvas c, Offset m, double g, double w, {bool klingt = false}) {
  if (klingt) c.schein(m + Offset(0, 40 * g), 90 * g, const Color(0x88FFE9A8));
  c.um(m, w, gross: g, () {
    c.ball(Offset(-w * 14, 62), 9, Bunt.goldDunkel);
    c.form(
      Path()
        ..moveTo(-10, 8)
        ..cubicTo(-22, 18, -20, 44, -34, 58)
        ..lineTo(34, 58)
        ..cubicTo(20, 44, 22, 18, 10, 8)
        ..close(),
      Bunt.gold,
      schatten: Bunt.goldDunkel,
      licht: const Offset(-8, -5),
    );
    c.block(const Rect.fromLTRB(-7, -4, 7, 12), Bunt.goldDunkel, rund: 4);
  });
  if (!klingt) return;
  for (final q in const [-1.0, 1.0]) {
    for (var i = 0; i < 2; i++) {
      c.drawArc(Rect.fromCircle(center: m + Offset(0, 38 * g), radius: (52 + i * 16) * g), q < 0 ? math.pi - 0.45 : -0.45, 0.9, false, stift(Bunt.goldHell, 5 * g));
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(echteSchriften);

  test('Plakat', () async {
    await _speichere('build/plakate/butler.png', const Size(1200, 800), (c) {
      // Ein Torbogen mit Tapete, davor die ganze Gesellschaft, und alle zeigen auf einen.
      final bogen = RRect.fromRectAndCorners(const Rect.fromLTRB(70, 14, 1130, 800), topLeft: const Radius.circular(300), topRight: const Radius.circular(300));
      c.save();
      c.clipRRect(bogen);
      c.um(Offset.zero, 0, gross: 2.4, () => zimmer(c, const Rect.fromLTRB(20, 0, 480, 340), Zimmer.salon, horizont: 330));
      c.schein(const Offset(600, 380), 520, const Color(0x55FFF1C8));
      for (final (i, (x, y, g)) in const [(196.0, 330.0, 1.5), (390.0, 262.0, 1.5), (812.0, 262.0, 1.5), (1006.0, 330.0, 1.5)].indexed) {
        gast(c, gaeste[const [0, 1, 7, 6][i]], Offset(x, y), gross: g, miene: const [Miene.streng, Miene.streng, Miene.schreck, Miene.streng][i], blick: x < 600 ? 0.9 : -0.9);
      }
      c.restore();
      c.drawRRect(bogen.deflate(4), stift(Bunt.gold, 10));
      // Der Butler, das Tablett hoch über dem Kopf, darauf ein Turm, der noch steht.
      handschuh(c, const Offset(706, 352), Haltung.flach, dreh: -0.12, gross: 1.35, arm: 260);
      gast(c, stiller, const Offset(600, 440), gross: 2.15, miene: Miene.schreck, blick: 0.2);
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 0, 1200, 800));
      // Weiße Handschuhe aus allen Richtungen.
      for (final (x, y, w) in const [(268.0, 560.0, 1.32), (232.0, 706.0, 1.12), (936.0, 552.0, -1.32), (968.0, 700.0, -1.12)]) {
        handschuh(c, Offset(x, y), Haltung.zeig, dreh: w, gross: 1.25, links: w < 0, arm: 300);
      }
      c.restore();
      for (final q in const [-1.0, 1.0]) {
        for (var i = 0; i < 3; i++) {
          final w = q < 0 ? math.pi + 0.42 - i * 0.42 : -0.42 + i * 0.42, m = Offset(600 + q * 130, 610);
          c.strich(m + Offset(math.cos(w) * 34, math.sin(w) * 34), m + Offset(math.cos(w) * 74, math.sin(w) * 74), 11, Bunt.goldHell);
        }
      }
      // Oben klingelt es.
      c.strich(const Offset(96, 86), const Offset(1104, 86), 6, Bunt.goldDunkel);
      _glocke(c, const Offset(250, 86), 1.35, 0.42, klingt: true);
      _glocke(c, const Offset(950, 86), 1.35, -0.42, klingt: true);
      c.um(const Offset(600, 262), 0, gross: 2.1, () {
        tablett(c, Offset.zero, 170, dreh: -0.05);
        tasse(c, const Offset(-46, 1), 0.8, dreh: -0.06, rand: Bunt.rot);
        tasse(c, const Offset(6, -2), 0.8, dreh: -0.04);
        tasse(c, const Offset(52, -5), 0.8, dreh: 0.1, rand: Bunt.gold);
        tasse(c, const Offset(-18, -36), 0.8, dreh: -0.18, rand: Bunt.gold);
        tasse(c, const Offset(32, -40), 0.8, dreh: 0.24, rand: Bunt.rot);
      });
    });
  });

  test('Der Flur mit den Klingeln', () async {
    await _speichere('build/kulissen/butler_1.png', const Size(1600, 900), (c) {
      c.scale(4);
      const r = Rect.fromLTRB(0, 0, 400, 225);
      zimmer(c, r, Zimmer.salon, horizont: 172);
      c.strich(const Offset(0, 18), const Offset(400, 18), 2.4, Bunt.goldDunkel);
      for (var i = 0; i < 9; i++) {
        _glocke(c, Offset(22 + i * 44.5, 18), 0.46, const [0.0, 0.05, 0.42, -0.04, 0.0, 0.03, -0.42, 0.0, -0.03][i], klingt: i == 2 || i == 6);
      }
      for (final (x, b) in const [(60.0, 0), (340.0, 4)]) {
        rahmen(c, Rect.fromCenter(center: Offset(x, 112), width: 62, height: 78), () {
          c.kasten(Rect.fromCenter(center: Offset(x, 112), width: 62, height: 78), const Color(0xFF6B4058));
          gast(c, gaeste[b], Offset(x, 114), gross: 0.36, miene: Miene.streng);
        });
      }
      tisch(c, r, 176, links: 112, rechts: 288);
      for (final x in const [146.0, 200.0, 254.0]) {
        haube(c, Offset(x, 182), 46);
      }
    });
  });
}
