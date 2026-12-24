// Bildwerkstatt: sitzende Figuren auf Stuhl, Klappstuhl, Bank und Sessel, in allen vier Richtungen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/sitzen_bogen_test.dart  →  build/bild/sitzen.png   (ORT=<ort> nimmt dessen Figuren)
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/figure_painter.dart';
import 'package:mordakte/game/scene/palette.dart';
import 'package:mordakte/game/scene/prop_painter.dart';
import 'package:mordakte/game/scene/sitze.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Sitzbogen', () async {
    final ort = Platform.environment['ORT'] ?? 'museum_herbst';
    final figuren = (jsonDecode(File('content/ermittlung/orte/$ort/figuren.json').readAsStringSync())['figuren'] as List).cast<Map<String, dynamic>>();
    final looks = [for (final f in figuren.take(12)) FigureLook.fromLook(LookDef.fromJson(renderLook(f.cast<String, Object?>())))];
    const sitze = [('chair', null), ('chair', 'klappstuhl'), ('party_bank', null), ('armchair', null), ('sofa', null), ('chair', 'korbsessel')];
    const skala = 3.0, spalte = 92.0, zeile = 92.0;
    final rec = ui.PictureRecorder(), c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, spalte * 8 * skala, zeile * sitze.length * skala), Paint()..color = const Color(0xFF6B6258));
    c.scale(skala);
    final fig = FigurePainter(), props = PropPainter(ScenePalette.fallback);
    var n = 0;
    for (var r = 0; r < sitze.length; r++) {
      final p = PropDef(type: sitze[r].$1, gestalt: sitze[r].$2, x: 0, y: 0);
      for (var k = 0; k < 8; k++) {
        c.save();
        c.translate(spalte * k + spalte / 2, zeile * r + 48);
        final east = k.isOdd, rueck = k % 4 >= 2;
        final sitz = Sitzplatz.auf(p, east: east, rueck: rueck)!;
        void moebel() => props.paint(c, p, east: east, rueck: rueck);
        void figur(SitzTeil teil) => fig.standing(c, Iso.toScreen(0.5, 0.5), looks[n % looks.length], facing: sitz.blick, ruhe: 1.0 + n, sitz: sitz.hoehe, teil: teil, kopf: sitz.blick + (k < 4 ? 0 : 1.1), shadow: false,
            taetigkeit: k < 4 ? Taetigkeit.keine : const [Taetigkeit.notiz, Taetigkeit.tasse, Taetigkeit.reden, Taetigkeit.verschraenkt][k - 4], taetigkeitsGrad: k < 4 ? 0 : 1, taetigkeitsZeit: 0.8);
        if (sitz.davor) {
          figur(SitzTeil.beine);
          moebel();
          figur(SitzTeil.rumpf);
          c.clipPath(sitz.lehne(0, 0));
          moebel();
        } else {
          moebel();
          figur(SitzTeil.ganz);
        }
        c.restore();
        n++;
      }
    }
    final bild = await rec.endRecording().toImage((spalte * 8 * skala).round(), (zeile * sitze.length * skala).round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/sitzen.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
