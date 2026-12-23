// Bildwerkstatt: das Gruppenfoto am Ende des Abends, je Akte und Personenzahl.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/foto_bogen_test.dart
//   →  build/bild/foto_<akte>_<n>.png   (AKTE=<id> und N=<zahl> für ein Bild,
//   FALSCH=1 für das Ende ohne Lösung)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/gruppenfoto.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final akte = Platform.environment['AKTE'], zahl = int.tryParse(Platform.environment['N'] ?? '');

  for (final fall in akte != null ? [akte] : const ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm']) {
    for (final n in zahl != null ? [zahl] : const [6, 12, 20]) {
      testWidgets('$fall $n', (t) async {
        t.view.physicalSize = const Size(780, 700);
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        if (n > PartySitzung(klassenDaten(fall)).maxRollen) return;
        final s = klassenSitzung(fall: fall, n: n, pfad: klassenDaten(fall).kanon.pfade.first);
        spieleBis(s, PartyPhase.ende);
        final rahmen = GlobalKey();
        await t.pumpWidget(RepaintBoundary(
          key: rahmen,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(akte: AkteStil.fuer(fall)),
            home: Scaffold(body: Padding(padding: const EdgeInsets.all(16), child: Align(alignment: Alignment.topCenter, child: Gruppenfoto.sitzung(s)))),
          ),
        ));
        for (var i = 0; i < 70; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
          final png = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/foto_${fall}_${'$n'.padLeft(2, '0')}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          b.dispose();
        });
        await t.pumpWidget(const SizedBox());
        s.dispose();
      });
    }
  }
}
