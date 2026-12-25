// Zeigt, was nach einer Berührung durch die Luft fliegt, je Art zu fünf Zeiten.
//   [WAS=noten,falter] flutter test --no-pub tool/bild/regungen_bogen_test.dart     # build/bild/regungen.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/palette.dart';
import 'package:mordakte/game/scene/prop_painter.dart';
import 'package:mordakte/game/scene/regungen.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Regungen', () async {
    final was = Platform.environment['WAS']?.split(',');
    final arten = [for (final a in Regungsart.values) if (was == null || was.contains(a.name)) a];
    const breit = 130.0, hoch = 120.0, s = 1.5, spalten = 10;
    final zeilen = (arten.length / 2).ceil();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)
      ..scale(s)
      ..drawRect(Rect.fromLTWH(0, 0, breit * spalten, hoch * zeilen), Paint()..color = const Color(0xFF4A4652));
    final maler = PropPainter(ScenePalette.fallback);
    const ding = {
      Regungsart.blaetter: 'tree', Regungsart.schnee: 'tree', Regungsart.bluetenblaetter: 'bush', Regungsart.tropfen: 'sink', Regungsart.noten: 'piano',
      Regungsart.falter: 'bush', Regungsart.staub: 'barrel', Regungsart.schall: 'car', Regungsart.papier: 'desk', Regungsart.spritzer: 'puddle', Regungsart.funken: 'crate',
    };
    for (final (i, a) in arten.indexed) {
      for (var k = 0; k < 5; k++) {
        final o = Offset((i % 2 * 5 + k + 0.5) * breit, (i ~/ 2 + 1) * hoch - 28);
        final p = PropDef(type: ding[a] ?? 'crate', x: 0, y: 0);
        c.save();
        c.translate(o.dx, o.dy - 16);
        maler.paint(c, p, east: true);
        c.restore();
        RegungsMaler.male(c, o, PropPainter.topZ(p) * 40, a, a.dauer * (0.1 + k * 0.19), 7 + i);
      }
    }
    final b = await rec.endRecording().toImage((breit * spalten * s).round(), (hoch * zeilen * s).round());
    File('build/bild/regungen.png')
      ..parent.createSync(recursive: true)
      ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
  });
}
