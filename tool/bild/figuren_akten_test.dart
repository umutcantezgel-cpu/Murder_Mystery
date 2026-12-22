// Bildwerkstatt: alle Figuren aller Akten von vorn, schräg und von hinten, groß
// genug zum Ansehen der Kleidung. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/figuren_akten_test.dart  →  build/bild/figuren_akten.png
// Eine Akte allein: AKTE=ravensmoor
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Figuren aller Akten', () async {
    final nur = Platform.environment['AKTE'];
    final looks = [
      for (final akte in const ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm'])
        if (nur == null || nur == akte)
          for (final f in _figuren(akte)) FigureLook.fromLook(LookDef.fromJson(renderLook(f.cast<String, Object?>()))),
    ];
    const skala = 4.0, spalte = 40.0, zeile = 74.0, ansichten = 3, jeZeile = 4;
    final zeilen = (looks.length / jeZeile).ceil();
    final breite = spalte * ansichten * jeZeile * skala, hoehe = zeile * zeilen * skala;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFF5A5058));
    c.scale(skala);
    final fig = FigurePainter();
    for (var i = 0; i < looks.length; i++) {
      final x = (i % jeZeile) * spalte * ansichten, y = (i ~/ jeZeile) * zeile + zeile - 5;
      // Zum Betrachter, schräg, vom Betrachter weg.
      for (final (k, w) in const [math.pi / 4, 0.0, -math.pi * 3 / 4].indexed) {
        fig.standing(c, Offset(x + spalte * (k + 0.5), y), looks[i], facing: w, ruhe: 1.0 + i);
      }
    }
    final bild = await rec.endRecording().toImage(breite.round(), hoehe.round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/figuren_akten.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

List<Map<String, dynamic>> _figuren(String akte) {
  final j = jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map<String, dynamic>;
  return [j['detektiv'] as Map<String, dynamic>, ...(j['figuren'] as List).cast<Map<String, dynamic>>()];
}
