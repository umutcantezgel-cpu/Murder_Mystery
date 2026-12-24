// Bildwerkstatt: alle Dinge vom Tisch des Geräuschemachers auf einem Blatt. Nur zum Ansehen. Aufruf:
//   flutter test --no-pub tool/bild/auf_sendung_dinge_test.dart  →  build/bild/auf_sendung/dinge.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/ding_bild.dart';
import 'package:mordakte/auf_sendung/tisch.dart';

import '../../test/schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  testWidgets('dinge', (t) async {
    t.view.physicalSize = const Size(1400, 800);
    t.view.devicePixelRatio = 1;
    final rahmen = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: rahmen,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(color: const Color(0xFF5B3A22), child: Wrap(children: [for (final d in Dinge.alle) SizedBox(width: 200, height: 200, child: Center(child: DingBild(d, groesse: 180)))])),
      ),
    ));
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      final d = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/auf_sendung/dinge.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(d!.buffer.asUint8List());
    });
  });
}
