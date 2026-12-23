// Bildwerkstatt: Bewegungen der Figuren als Bildfolge (Gehen, Stehen, Gesten),
// je Zeile eine Bewegung in einer Richtung. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/gang_bogen_test.dart  →  build/bild/gang.png
// AKTE=<id> und FIGUR=<nummer> wählen die Person.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Bewegungen', () async {
    final akte = Platform.environment['AKTE'] ?? 'gewoelbe';
    final nr = int.parse(Platform.environment['FIGUR'] ?? '2');
    final j = jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map<String, dynamic>;
    final look = FigureLook.fromLook(LookDef.fromJson(renderLook((j['figuren'] as List)[nr] as Map<String, Object?>)));
    final fig = FigurePainter();
    const skala = 3.0, spalte = 46.0, zeile = 84.0, spalten = 12;
    final zeilen = <void Function(Canvas c, Offset o, int i)>[
      for (final w in const [math.pi / 4, 0.0, -math.pi / 4, -math.pi / 2, -math.pi * 3 / 4])
        (c, o, i) => fig.standing(c, o, look, facing: w, walk: i * 2 * math.pi / spalten, moveAmt: 1),
      (c, o, i) => fig.standing(c, o, look, facing: math.pi / 4, ruhe: 1 + i * 0.5),
      for (final t in Taetigkeit.values.skip(1))
        (c, o, i) => fig.standing(c, o, look, facing: math.pi / 4, ruhe: 1, taetigkeit: t, taetigkeitsGrad: math.min(1, i / 3), taetigkeitsZeit: i * 0.4),
    ];
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    final breite = spalte * spalten * skala, hoehe = zeile * zeilen.length * skala;
    c.drawRect(Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFF5A5058));
    c.scale(skala);
    for (var z = 0; z < zeilen.length; z++) {
      for (var i = 0; i < spalten; i++) {
        zeilen[z](c, Offset((i + 0.5) * spalte, (z + 1) * zeile - 6), i);
      }
    }
    final bild = await rec.endRecording().toImage(breite.round(), hoehe.round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/gang.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
