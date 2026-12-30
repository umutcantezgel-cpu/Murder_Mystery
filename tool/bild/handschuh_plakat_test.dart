// Malt Plakat und Hintergrund zum Fehdehandschuh und alle Waffen auf einem Blatt:
//   flutter test --no-pub tool/bild/handschuh_plakat_test.dart
//   →  build/plakate/handschuh.png (freigestellt, 1200 × 800), build/kulissen/handschuh_1.png (1600 × 900), build/bild/handschuh_waffen.png
// Danach als WebP nach assets/plakate/ und assets/kulissen/ legen und tool/bild/plakate_klein.sh laufen lassen.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/pinsel.dart';
import 'package:mordakte/handschuh/bild.dart';
import 'package:mordakte/handschuh/waffe.dart';

import '../../test/party_widgets/hilfe.dart' show echteSchriften;

Future<void> _speichere(String datei, Size s, void Function(Canvas) male) async {
  final r = ui.PictureRecorder();
  male(Canvas(r));
  final b = await r.endRecording().toImage(s.width.round(), s.height.round()), png = await b.toByteData(format: ui.ImageByteFormat.png);
  File(datei)
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(echteSchriften);

  test('Waffen', () async {
    await _speichere('build/bild/handschuh_waffen.png', const Size(1300, 700), (c) {
      c.kasten(const Rect.fromLTRB(0, 0, 1300, 700), const Color(0xFF3A4660));
      for (final (i, w) in Waffe.values.indexed) {
        c.um(Offset(90 + i % 5 * 150.0, 100 + i ~/ 5 * 150.0), 0, gross: 1.2, () => maleWaffe(c, w));
      }
      final rot = fechtfarben[0], blau = fechtfarben[1];
      maleFehdehandschuh(c, const Offset(990, 300), gross: 2.4, jetzt: 4, finger: [(links: rot, rechts: null), (links: null, rechts: blau), (links: rot, rechts: blau), weisserFinger, weisserFinger], waffen: const [Waffe.monokel, Waffe.uhr, Waffe.torte, null, null]);
      c.um(const Offset(100, 440), 0, gross: 2, () => maleHelm(c));
      c.um(const Offset(420, 460), 0, () => maleFlorett(c, 260, rot));
      maleWappen(c, const Offset(560, 580), 1.3);
    });
  });

  test('Saal', () => _speichere('build/kulissen/handschuh_1.png', const Size(1600, 900), (c) => maleSaal(c, const Rect.fromLTWH(0, 0, 1600, 900))));

  test('Plakat', () async {
    await _speichere('build/plakate/handschuh.png', const Size(1200, 800), (c) {
      // Zwei gekreuzte Klingen, dahinter der Schlag, vorn der Handschuh, der gerade ankommt.
      const m = Offset(600, 400);
      final strahlen = Path();
      for (var i = 0; i < 28; i++) {
        final w = i * math.pi / 14, r = i.isEven ? 392.0 : 318.0, p = m + Offset(math.cos(w) * r * 1.28, math.sin(w) * r);
        i == 0 ? strahlen.moveTo(p.dx, p.dy) : strahlen.lineTo(p.dx, p.dy);
      }
      strahlen.close();
      c.form(strahlen, Bunt.goldHell, schatten: Bunt.gold, licht: const Offset(-10, -8));
      final innen = Path()..addOval(Rect.fromCenter(center: m, width: 700, height: 560));
      c.flaeche(innen, const Color(0xFF53627A));
      c.save();
      c.clipPath(innen);
      maleSaal(c, const Rect.fromLTRB(170, 90, 1030, 690));
      c.restore();
      c.um(const Offset(214, 706), -0.56, gross: 2.1, () => maleFlorett(c, 390, fechtfarben[0]));
      c.um(const Offset(986, 706), math.pi + 0.56, gross: 2.1, () => maleFlorett(c, 390, fechtfarben[1]));
      maleFehdehandschuh(c, const Offset(608, 474), gross: 3.7, dreh: 0.14, finger: [for (var i = 0; i < 5; i++) weisserFinger]);
      for (final (x, y, r) in const [(300.0, 150.0, 44.0), (902.0, 128.0, 52.0), (212.0, 430.0, 30.0), (1000.0, 420.0, 34.0)]) {
        c.funkel(Offset(x, y), r, Bunt.weiss);
      }
    });
  });
}
