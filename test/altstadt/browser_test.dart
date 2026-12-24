// Im Browser malt jedes Bild die ganze Seite neu. Hinter dem Tagesblatt und dem
// Notizbuch steht die Stadt darum still, und der Sucher bestellt keine Bilder,
// solange niemand den Rahmen schiebt.
import 'dart:ui' show FrameTiming;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/beschattung/kamera.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/stil/schonung.dart';

import '../party_widgets/hilfe.dart';
import 'seiten.dart';

void main() {
  setUpAll(echteSchriften);
  setUp(() => Schonung.an = true);
  tearDown(() => Schonung.an = false);

  testWidgets('Die Stadt ruht hinter Blättern, der Sucher auch, und das Foto gelingt', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t);
    await p.warteAuf(find.byKey(const ValueKey('los')));
    MordakteGame spiel() => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    Future<int> bilder(int n) async {
      final vorher = spiel().gezeichnet;
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 17));
      }
      return spiel().gezeichnet - vorher;
    }

    // Der Ort entsteht in Schritten, der nächste kommt erst, wenn der Browser ein fertiges Bild meldet.
    for (var i = 0; i < 400 && !spiel().bereit.value; i++) {
      final jetzt = t.binding.currentSystemFrameTimeStamp.inMicroseconds;
      t.binding.platformDispatcher.onReportTimings!([
        FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt, rasterStart: jetzt, rasterFinish: jetzt + 50000, rasterFinishWallTime: jetzt + 50000),
      ]);
      await bilder(1);
    }
    expect(spiel().bereit.value, isTrue);
    await bilder(200);
    expect(await bilder(40), 0, reason: 'hinter dem Tagesblatt');
    await p.hinaus();
    expect(await bilder(60), greaterThan(8), reason: 'auf der Straße lebt sie');

    // Auf der Straße geht immer jemand, die Karte bestellt also ihr nächstes Bild. Mehr darf nicht laufen.
    int bestellt() => t.binding.transientCallbackCount;

    await p.tippe('kamera');
    await bilder(60);
    expect(bestellt(), lessThanOrEqualTo(1), reason: 'der Sucher bestellt selbst nichts');
    Rect rahmen() => t.widget<Sucher>(find.byType(Sucher)).rahmen;
    final vorher = rahmen();
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowLeft);
    await bilder(12);
    expect(bestellt(), greaterThanOrEqualTo(2), reason: 'jetzt gleitet der Rahmen');
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowLeft);
    await bilder(40);
    expect(rahmen().left, lessThan(vorher.left - 20));
    expect(bestellt(), lessThanOrEqualTo(1));

    var fertig = false;
    final foto = p.seite.ausloesen().then((_) => fertig = true);
    for (var i = 0; i < 100 && !fertig; i++) {
      await p.warte(1);
    }
    expect(fertig, isTrue);
    await foto;
    expect(find.byType(Abzug), findsOneWidget);
    final bild = t.widget<Abzug>(find.byType(Abzug)).aufnahme.bild!;
    expect((bild.width, bild.height), (560, 420));
    await p.warte(60);

    p.seite.auf(Auflagenart.notizbuch);
    await p.warte();
    await bilder(200);
    expect(await bilder(40), 0, reason: 'hinter dem Notizbuch');
    await p.tippe('notizbuch-zu');
    expect(await bilder(60), greaterThan(8), reason: 'danach geht es weiter');
    await p.schliesse();
  });
}
