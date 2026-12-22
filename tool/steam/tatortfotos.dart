// Malt die Tatortfotos der Akten groß als PNG nach build/steam/, für die Steam-Bilder.
// Aufruf: flutter test tool/steam/tatortfotos.dart   (danach node tool/steam/bilder.mjs)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/akte_bausteine.dart';
import 'package:mordakte/detektei/akten.dart';

void main() {
  for (final id in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm']) {
    testWidgets('Tatortfoto $id', (tester) async {
      final flaeche = GlobalKey();
      await tester.pumpWidget(Center(
        child: RepaintBoundary(
          key: flaeche,
          child: SizedBox(width: 480, height: 320, child: AkteDeckel(akte: AkteInfo(id: id, titel: id, untertitel: '', ton: ''))),
        ),
      ));
      await tester.runAsync(() async {
        final bild = await (flaeche.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
        final daten = await bild.toByteData(format: ui.ImageByteFormat.png);
        final datei = File('build/steam/$id.png')..createSync(recursive: true);
        datei.writeAsBytesSync(daten!.buffer.asUint8List());
      });
    });
  }
}
