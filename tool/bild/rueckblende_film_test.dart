// Bildwerkstatt: die Rückblende im Finale mit Uhr und Zeitleiste, wie sie auf
// der Zeitung liegt. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/rueckblende_film_test.dart
//   →  build/bild/film_<nr>.png   (PFAD=<id> für einen anderen Täter-Pfad,
//   VON und BIS in Sekunden der Vorführung, TEILE=<n> Bilder)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/rueckblende_ansicht.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Rückblende', (t) async {
    t.view.physicalSize = const Size(700, 640);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final s = klassenSitzung(n: 6, pfad: Platform.environment['PFAD'] ?? 'ahmet');
    spieleBis(s, PartyPhase.finale);
    final rahmen = GlobalKey();
    await t.pumpWidget(RepaintBoundary(
      key: rahmen,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildMordakteTheme(akte: AkteStil.fuer('schlosskeller')),
        home: Scaffold(body: RueckblendeAnsicht(sitzung: s)),
      ),
    ));
    final k = t.widget<GameView>(find.byType(GameView)).session as PartyKartenSession;
    var uhr = 0.0;
    // ignore: invalid_use_of_visible_for_testing_member
    k.testUhr = () => uhr;
    final von = double.parse(Platform.environment['VON'] ?? '0'), bis = double.parse(Platform.environment['BIS'] ?? '${k.regie!.gesamt}');
    final teile = int.parse(Platform.environment['TEILE'] ?? '8');
    // ignore: avoid_print
    print('Vorführung ${k.regie!.gesamt.toStringAsFixed(1)} s, Wendepunkte ${{for (final m in k.regie!.momente.entries) m.key.name: k.regie!.echtZu(m.value).toStringAsFixed(1)}}');
    k.springe(0);
    uhr = (von - 3).clamp(0, 999);
    for (var i = 0; i < teile; i++) {
      final ziel = von + (bis - von) * (i + 0.5) / teile;
      while (uhr < ziel) {
        uhr += 0.05;
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.runAsync(() async {
        final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/film_${'$i'.padLeft(2, '0')}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });
}
