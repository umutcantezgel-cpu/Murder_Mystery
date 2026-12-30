// Malt Plakat und Hintergrund von „Einbruch rückwärts“ für die Startseite:
//   flutter test --no-pub tool/bild/rueckwaerts_plakat_test.dart
//   →  build/plakate/rueckwaerts.png (freigestellt, 1200 × 800) und build/kulissen/rueckwaerts_1.png (1600 × 900)
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/rueckwaerts/dinge.dart';
import 'package:mordakte/rueckwaerts/farben.dart';
import 'package:mordakte/rueckwaerts/leute.dart';
import 'package:mordakte/rueckwaerts/wachbild.dart';

import '../../test/party_widgets/hilfe.dart' show echteSchriften;

Future<void> _speichere(String datei, Size s, void Function(Canvas) male) async {
  final r = ui.PictureRecorder();
  male(Canvas(r));
  final b = await r.endRecording().toImage(s.width.round(), s.height.round()), png = await b.toByteData(format: ui.ImageByteFormat.png);
  File(datei)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

const _holz = Color(0xFFB9743F), _holzD = Color(0xFF7E4A2B), _stoff = Color(0xFFD9566B), _stoffD = Color(0xFFA93A55);

/// Ein Vorhang, vom Wind nach außen geweht. [q] ist die Seite.
void _vorhang(Canvas c, double q) => c.um(const Offset(600, 0), 0, spiegel: q < 0, () {
  final p = Path()
    ..moveTo(196, 40)
    ..cubicTo(300, 30, 400, 40, 470, 34)
    ..cubicTo(500, 200, 420, 330, 520, 470)
    ..cubicTo(560, 540, 500, 600, 440, 590)
    ..cubicTo(360, 580, 340, 470, 290, 380)
    ..cubicTo(250, 300, 214, 200, 196, 40)
    ..close();
  c.form(p, _stoff, schatten: _stoffD, licht: const Offset(-12, -8));
  for (final x in const [270.0, 340.0, 408.0]) {
    c.zug(
      Path()
        ..moveTo(x, 44)
        ..cubicTo(x + 34, 200, x + 6, 330, x + 72, 470 + (408 - x) * 0.2),
      9,
      _stoffD,
    );
  }
});

/// Eine Taschenlampe in der Hand, das Licht geht nach oben.
void _lampe(Canvas c, Offset m, double dreh) => c.um(m, dreh, gross: 1.5, () {
  c.block(const Rect.fromLTRB(-20, -66, 20, 70), const Color(0xFF3F4C8E), rund: 9);
  c.block(const Rect.fromLTRB(-34, -112, 34, -62), const Color(0xFF55649F), rund: 9);
  c.kasten(const Rect.fromLTRB(-34, -120, 34, -106), Nacht.lampe, 6);
  c.block(const Rect.fromLTRB(-8, -38, 8, -18), Nacht.rot, rund: 6, licht: Offset.zero);
});

void _funkgeraet(Canvas c, Offset m, double dreh) => c.um(m, dreh, gross: 1.5, () {
  c.strich(const Offset(30, -80), const Offset(30, -176), 9, const Color(0xFF2C3566));
  c.ball(const Offset(30, -180), 9, Nacht.rot);
  c.block(const Rect.fromLTRB(-46, -88, 46, 76), const Color(0xFF3F4C8E), rund: 14);
  c.kasten(const Rect.fromLTRB(-32, -72, 32, -34), const Color(0xFFBFE8D0), 6);
  for (var i = 0; i < 4; i++) {
    c.strich(Offset(-26, -18.0 + i * 11), Offset(26, -18.0 + i * 11), 5, const Color(0xFF2C3566));
  }
  for (var i = 0; i < 3; i++) {
    c.drawArc(Rect.fromCircle(center: const Offset(30, -180), radius: 26.0 + i * 18), -0.62, 1.24, false, stift(Nacht.lampe, 7));
    c.drawArc(Rect.fromCircle(center: const Offset(30, -180), radius: 26.0 + i * 18), math.pi - 0.62, 1.24, false, stift(Nacht.lampe, 7));
  }
});

void _himmel(Canvas c, Rect r, Offset mond, double gross) {
  c.verlauf(r, const [Color(0xFF16204F), Color(0xFF2E4396), Color(0xFF6678C8)]);
  c.schein(mond, gross * 3.2, const Color(0x88F3EBC6));
  c.kreis(mond, gross, Nacht.mond);
  for (final (x, y, g) in const [(-0.3, -0.2, 0.2), (0.35, 0.25, 0.26), (0.1, -0.5, 0.12)]) {
    c.kreis(mond + Offset(x * gross, y * gross), g * gross, const Color(0xFFE2D7A6));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(echteSchriften);

  test('Plakat', () async {
    await _speichere('build/plakate/rueckwaerts.png', const Size(1200, 800), (c) {
      final bogen = RRect.fromRectAndCorners(const Rect.fromLTRB(292, 24, 908, 640), topLeft: const Radius.circular(270), topRight: const Radius.circular(270));
      c.drawRRect(bogen.inflate(34), fuell(_holzD));
      c.drawRRect(bogen.inflate(26), fuell(_holz));
      c.save();
      c.clipRRect(bogen);
      _himmel(c, bogen.outerRect, const Offset(738, 176), 92);
      for (final (x, y, r) in const [(350.0, 250.0, 7.0), (470.0, 110.0, 9.0), (352.0, 330.0, 6.0), (860.0, 330.0, 7.0), (584.0, 66.0, 6.0)]) {
        c.funkel(Offset(x, y), r * 1.6, Nacht.mond);
      }
      // Dächer.
      for (final (x, y, b) in const [(330.0, 470.0, 150.0), (838.0, 450.0, 170.0), (470.0, 520.0, 120.0)]) {
        c.flaeche(
          Path()
            ..moveTo(x - b * 0.7, 660)
            ..lineTo(x - b * 0.7, y + 60)
            ..lineTo(x, y)
            ..lineTo(x + b * 0.7, y + 60)
            ..lineTo(x + b * 0.7, 660)
            ..close(),
          const Color(0xFF1B2559),
        );
        c.kasten(Rect.fromCenter(center: Offset(x - 10, y + 92), width: 30, height: 36), Nacht.lampe, 3);
      }
      c.restore();
      c.block(const Rect.fromLTRB(96, 22, 1104, 46), _holz, rund: 12, schatten: _holzD);
      for (final x in const [92.0, 1108.0]) {
        c.ball(Offset(x, 34), 24, Nacht.lampe, schatten: const Color(0xFFB07F2A));
      }
      _vorhang(c, 1);
      _vorhang(c, -1);
      // Oma steigt ein.
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 0, 1200, 640));
      maleOma(c, const Offset(612, 330), 2.05, blick: -0.5, nick: -0.2, koerper: 170);
      c.restore();
      // Das Fensterbrett liegt vor ihr.
      c.block(const Rect.fromLTRB(226, 628, 974, 690), _holz, rund: 12, schatten: _holzD);
      katze(c, const Offset(836, 596), gross: 1.5, links: true);
      // Das Licht der Lampe fällt auf das, was zurück soll.
      c.um(const Offset(262, 606), -0.3, () {
        c.drawPath(
          Path()
            ..moveTo(0, -46)
            ..lineTo(460, -170)
            ..lineTo(460, 150)
            ..lineTo(0, 46)
            ..close(),
          Paint()..shader = ui.Gradient.linear(Offset.zero, const Offset(450, 0), const [Color(0xAAFFD873), Color(0x00FFD873)]),
        );
      });
      // Vor sich her schiebt sie das Ding, das heute zurückmuss.
      c.save();
      c.clipRect(const Rect.fromLTRB(260, 0, 940, 690));
      c.schein(const Offset(470, 520), 190, const Color(0x99FFD873));
      c.restore();
      maleDing(c, null, const Offset(468, 634), 1.9);
      handschuh(c, const Offset(570, 596), Haltung.flach, dreh: -1.15, gross: 0.95, arm: 90, aermel: oma.kleid, aermelDunkel: const Color(0xFF5C3670));
      handschuh(c, const Offset(664, 474), Haltung.zeig, dreh: -0.12, gross: 0.86, arm: 150, aermel: oma.kleid, aermelDunkel: const Color(0xFF5C3670));
      // Zwei, die unten warten: einer leuchtet, einer funkt.
      c.save();
      c.clipRect(const Rect.fromLTRB(0, 0, 1200, 800));
      _lampe(c, const Offset(116, 668), 1.2);
      handschuh(c, const Offset(104, 716), Haltung.faust, dreh: 0.42, gross: 1.35, arm: 260);
      _funkgeraet(c, const Offset(1020, 640), -0.22);
      handschuh(c, const Offset(1040, 726), Haltung.faust, dreh: -0.4, gross: 1.35, links: true, arm: 260);
      c.restore();
      schrift(c, 'Pst!', const Offset(420, 250), 84, Nacht.lampe, plakat: true);
    });
  });

  test('Das schlafende Haus', () async {
    await _speichere('build/kulissen/rueckwaerts_1.png', const Size(1600, 900), (c) {
      c.scale(4);
      const r = Rect.fromLTRB(0, 0, 400, 225);
      _himmel(c, r, const Offset(322, 48), 22);
      for (final (x, y) in const [(40.0, 30.0), (96.0, 62.0), (168.0, 22.0), (236.0, 44.0), (274.0, 92.0), (374.0, 104.0), (20.0, 100.0)]) {
        c.funkel(Offset(x, y), 3.4, Nacht.mond);
      }
      // Eine Häuserreihe, in der alle schlafen, und nur in einem Fenster wandert ein Licht.
      final z = math.Random(5);
      for (final (i, (x, b, h)) in const [(0.0, 74.0, 96.0), (74.0, 60.0, 124.0), (134.0, 88.0, 104.0), (222.0, 66.0, 138.0), (288.0, 58.0, 100.0), (346.0, 60.0, 118.0)].indexed) {
        final oben = 225 - h, f = const [Color(0xFF26326F), Color(0xFF1F2A5F), Color(0xFF2C397C), Color(0xFF222D66), Color(0xFF2A3676), Color(0xFF1F2A5F)][i];
        c.kasten(Rect.fromLTRB(x, oben, x + b, 226), f);
        c.flaeche(
          Path()
            ..moveTo(x - 4, oben)
            ..lineTo(x + b / 2, oben - 26)
            ..lineTo(x + b + 4, oben)
            ..close(),
          const Color(0xFF151D47),
        );
        c.kasten(Rect.fromLTRB(x + b * 0.68, oben - 28, x + b * 0.82, oben - 6), const Color(0xFF151D47));
        for (var e = 0; oben + 14 + e * 32 < 190; e++) {
          for (var s = 0; s < (b > 70 ? 3 : 2); s++) {
            final w = Rect.fromLTWH(x + 9 + s * (b - 12) / (b > 70 ? 3 : 2), oben + 12 + e * 32, 13, 18), an = i == 3 && e == 1 && s == 1;
            if (an) c.schein(w.center, 40, const Color(0xBBFFD873));
            c.kasten(w.inflate(1.6), const Color(0xFF131A40));
            c.kasten(w, an ? Nacht.lampe : const Color(0xFF3A4A92));
            c.strich(w.topCenter, w.bottomCenter, 1.2, const Color(0xFF131A40));
            if (!an && z.nextInt(3) == 0) c.kasten(Rect.fromLTRB(w.left, w.top, w.right, w.top + 9), const Color(0xFF4F60AC));
          }
        }
      }
      c.verlauf(const Rect.fromLTRB(0, 170, 400, 225), const [Color(0x000B1028), Color(0xCC0B1028)]);
    });
  });
}
