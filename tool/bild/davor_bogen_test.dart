// Bildwerkstatt: der Detektiv vor einem Möbel der langen Geschichte, zweimal (gleich danach und etwas später).
//   DING=standspiegel,schminktisch,punschkessel flutter test --no-pub tool/bild/davor_bogen_test.dart     # build/bild/davor.png
// Mit KAPITEL=<id,…> sucht es nur in diesen Kapiteln, NAH=<f> für den Ausschnitt (Vorgabe 1).
// ignore_for_file: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';

import '../../test/schriften.dart';

void main() {
  final env = Platform.environment, dinge = (env['DING'] ?? 'standspiegel,schminktisch').split(','), nur = env['KAPITEL']?.split(',');

  testWidgets('Bogen', (t) async {
    await t.runAsync(ladeSchriften);
    const groesse = Size(640, 400);
    t.view.physicalSize = groesse * 2;
    t.view.devicePixelRatio = 2;
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!, bilder = <ui.Image>[];
    for (final ding in dinge) {
      for (final id in nur ?? alle.kapitel) {
        final g = (await t.runAsync(() async => alle.lade(id, mitgenommen: const {})))!;
        final p = g.daten.szenario.map.props.where((p) => (p.gestalt ?? p.type) == ding).firstOrNull;
        if (p == null) continue;
        final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
        final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
        final vorn = [(0.5, 1.5), (1.5, 0.5), (0.2, 1.5), (1.5, 0.2), (0.8, 1.5), (1.5, 0.8)].where((o) => karte.raster.canStand(p.x + o.$1, p.y + o.$2)).firstOrNull;
        debugPrint('$ding: $id ${p.x}/${p.y} vorn $vorn');
        if (vorn == null) {
          await karte.dispose();
          continue;
        }
        karte.stelleDetektiv(p.x + vorn.$1, p.y + vorn.$2, facing: vorn.$1 > vorn.$2 ? 3.14 : -1.57);
        final game = MordakteGame(session: karte), rahmen = GlobalKey();
        await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(ding), game: game))));
        for (final sekunden in const [1.2, 0.5]) {
          for (var s = 0.0; s < sekunden; s += 0.05) {
            await t.pump(const Duration(milliseconds: 50));
          }
          await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 2)));
        }
        await t.pumpWidget(const SizedBox());
        await karte.dispose();
        stand.dispose();
        break;
      }
    }
    await t.runAsync(() async {
      final nah = double.parse(env['NAH'] ?? '2'), b = groesse.width * 2 / nah, h = groesse.height * 2 / nah;
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      for (final (i, bild) in bilder.indexed) {
        c.drawImageRect(bild, Rect.fromCenter(center: Offset(bild.width / 2, bild.height / 2), width: b, height: h), Rect.fromLTWH((i % 2) * 800, (i ~/ 2) * 500, 800, 500), Paint()..filterQuality = FilterQuality.medium);
      }
      final aus = await rec.endRecording().toImage(1600, 500 * (bilder.length / 2).ceil());
      File('build/bild/davor.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync((await aus.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
