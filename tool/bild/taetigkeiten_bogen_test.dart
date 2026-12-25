// Bildwerkstatt: Was Figuren mit den Händen tun, von vorn, schräg, seitlich, von hinten und im Sitzen.
// Aufruf: [WAS=putzen,fegen] flutter test tool/bild/taetigkeiten_bogen_test.dart  →  build/bild/taetigkeiten.png
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Tätigkeiten', () async {
    final figuren = (jsonDecode(File('content/party/schlosskeller/figuren.json').readAsStringSync())['figuren'] as List).cast<Map<String, dynamic>>();
    final looks = [for (final f in figuren.take(10)) FigureLook.fromLook(LookDef.fromJson(renderLook(f.cast<String, Object?>())))];
    final was = Platform.environment['WAS']?.split(',') ?? [for (final t in Taetigkeit.values.skip(Taetigkeit.putzen.index)) t.name];
    const skala = 4.0, spalte = 52.0, zeile = 78.0;
    // Blickrichtung, Zeit, sitzt
    const bilder = [(math.pi / 4, 0.6, false), (0.0, 1.5, false), (math.pi / 2, 2.3, false), (-math.pi / 4, 3.1, false), (math.pi, 0.9, false), (0.0, 0.4, true), (math.pi / 2, 1.9, true)];
    final breite = spalte * bilder.length * skala, hoehe = zeile * was.length * skala;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..drawRect(Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFF3A3540));
    final fig = FigurePainter();
    for (final (r, name) in was.indexed) {
      for (final (k, (blick, zeit, sitzt)) in bilder.indexed) {
        c.save();
        c.scale(skala);
        fig.standing(c, Offset(spalte * k + spalte / 2, zeile * r + zeile - 8), looks[(r + k) % looks.length],
            facing: blick, ruhe: 1.0 + r, sitz: sitzt ? 11 : null, taetigkeit: Taetigkeit.values.byName(name), taetigkeitsGrad: 1, taetigkeitsZeit: zeit);
        c.restore();
      }
    }
    final bild = await rec.endRecording().toImage(breite.round(), hoehe.round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/taetigkeiten.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
