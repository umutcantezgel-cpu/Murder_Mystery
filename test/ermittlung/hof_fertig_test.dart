// ignore_for_file: invalid_use_of_protected_member
// Hinter einem Fenster bleibt die Welt im Browser stehen, aber erst, wenn sie fertig ist. Ein
// Rechner ohne Grafikkarte schafft in dieser Zeit nur wenige Bilder: Betrat man den Hof und eine
// Szene begann, standen Stücke mit und ohne Licht der Fenster nebeneinander. Ragte eine Wand hinein,
// die sich gerade senkte und aus dem Bild geriet, blieb es dabei.
import 'dart:ui' show FrameTiming;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/stil/schonung.dart';

void main() {
  setUp(() => Schonung.an = true);
  tearDown(() => Schonung.an = false);

  testWidgets('Der Hof ist fertig gemalt, bevor er hinter einer Szene stehen bleibt', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
    final game = MordakteGame(session: karte)..kameraPassend = true;
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<void> bild(int ms) async {
      final jetzt = t.binding.currentSystemFrameTimeStamp.inMicroseconds;
      t.binding.platformDispatcher.onReportTimings!([
        FrameTiming(vsyncStart: jetzt, buildStart: jetzt, buildFinish: jetzt, rasterStart: jetzt, rasterFinish: jetzt + 50000, rasterFinishWallTime: jetzt + 50000),
      ]);
      await t.pump(Duration(milliseconds: ms));
    }

    for (var i = 0; i < 300 && !game.bereit.value; i++) {
      await bild(50);
    }
    expect(game.bereit.value, isTrue);
    for (var i = 0; i < 60; i++) {
      await bild(50);
    }
    final hof = g.daten.szenario.map.rooms.firstWhere((r) => r.outdoor);
    karte.stelleDetektiv(hof.x + hof.w * 0.4, hof.y + hof.h * 0.7);
    game.verdeckt = true;
    var meiste = 0;
    for (var i = 0; i < 100; i++) {
      await bild(300);
      if (game.ueberholteStuecke > meiste) meiste = game.ueberholteStuecke;
    }
    expect(meiste, greaterThan(3), reason: 'im Hof fällt Licht aus den Fenstern dazu');
    expect(game.ueberholteStuecke, 0);
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });
}
