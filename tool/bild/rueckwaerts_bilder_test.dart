// Bildwerkstatt: die zwölf alten Fotos, die zwölf Dinge, Oma und ihre Kundschaft aus „Einbruch rückwärts“.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/rueckwaerts_bilder_test.dart   →  build/bild/rueckwaerts_fotos.png, …_dinge.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/rueckwaerts/altesfoto.dart';
import 'package:mordakte/rueckwaerts/dinge.dart';
import 'package:mordakte/rueckwaerts/farben.dart';
import 'package:mordakte/rueckwaerts/leute.dart';
import 'package:mordakte/rueckwaerts/wachbild.dart';

Future<void> _lege(String name, Size g, void Function(Canvas c) malt) async {
  final r = ui.PictureRecorder();
  malt(Canvas(r));
  final b = await r.endRecording().toImage(g.width.round(), g.height.round()), png = await b.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Bilder', () async {
    await _lege('rueckwaerts_fotos', const Size(1640, 880), (c) {
      c.drawPaint(fuell(const Color(0xFF26235A)));
      for (var i = 0; i < 12; i++) {
        c.save();
        c.translate(10 + (i % 4) * 408, 10 + (i ~/ 4) * 290);
        maleFoto(c, i);
        c.restore();
      }
    });
    await _lege('rueckwaerts_dinge', const Size(1640, 900), (c) {
      c.drawPaint(fuell(const Color(0xFF2B3A78)));
      for (var i = 0; i < 13; i++) {
        maleDing(c, i == 12 ? null : i, Offset(120 + (i % 7) * 230, 200 + (i ~/ 7) * 220), 1.5, t: 0.4);
      }
      for (var i = 0; i < 12; i++) {
        c.save();
        c.clipRect(Rect.fromLTWH(10 + i * 124, 470, 118, 200));
        gast(c, wirte[i], Offset(70 + i * 124, 560), gross: 0.8);
        c.restore();
      }
      c.save();
      c.clipRect(const Rect.fromLTRB(10, 690, 400, 900));
      maleOma(c, const Offset(150, 790), 1);
      c.restore();
    });
  });
}
