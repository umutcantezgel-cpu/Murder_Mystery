// Zeigt die Tiere in den Kapiteln: je Kapitel der Platz um das erste Tier, dann, wie sie ausweichen.
//   KAPITEL=ravensmoor_01,siegel_01 flutter test --no-pub tool/bild/tiere_welt_bogen_test.dart     # build/bild/tiere_welt.png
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
  final kapitel = (Platform.environment['KAPITEL'] ?? 'ravensmoor_01,abendfrieden_01').split(',');

  testWidgets('Bogen', (t) async {
    await t.runAsync(ladeSchriften);
    const groesse = Size(800, 450);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    final bilder = <ui.Image>[];
    for (final id in kapitel) {
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(id, mitgenommen: const {})))!;
      final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
      final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      final tiere = [for (final k in karte.kleines) if (k.id.startsWith('tier/')) k];
      debugPrint('$id: ${[for (final k in tiere) '${k.art} ${k.x.toStringAsFixed(1)}/${k.y.toStringAsFixed(1)}'].join('  ')}');
      // Dorthin, wo ringsum am meisten los ist, aber mit etwas Abstand.
      var best = (karte.wo.dx, karte.wo.dy), punkte = -1.0;
      for (var y = 0; y < karte.scenario!.map.height; y++) {
        for (var x = 0; x < karte.scenario!.map.width; x++) {
          if (!karte.raster.canStand(x + 0.5, y + 0.5)) continue;
          final d = [for (final k in tiere) (Offset(k.x, k.y) - Offset(x + 0.5, y + 0.5)).distance];
          if (d.any((d) => d < 2.7)) continue;
          final p = d.where((d) => d < 5).length + 0.0;
          if (p > punkte) (best, punkte) = ((x + 0.5, y + 0.5), p);
        }
      }
      karte.stelleDetektiv(best.$1, best.$2);
      final game = MordakteGame(session: karte), rahmen = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(id), game: game))));
      Future<void> bildNach(double sekunden) async {
        for (var s = 0.0; s < sekunden; s += 0.033) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()));
      }

      await bildNach(2.5);
      final nah = (tiere..sort((a, b) => (Offset(a.x, a.y) - karte.wo).distance.compareTo((Offset(b.x, b.y) - karte.wo).distance))).firstOrNull;
      if (nah != null) karte.stelleDetektiv(nah.x + 0.9, nah.y);
      await bildNach(0.45);
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      stand.dispose();
    }
    await t.runAsync(() async {
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      for (final (i, b) in bilder.indexed) {
        c.drawImage(b, Offset((i % 2) * groesse.width, (i ~/ 2) * groesse.height), Paint());
      }
      final b = await rec.endRecording().toImage((groesse.width * 2).round(), (groesse.height * (bilder.length / 2).ceil()).round());
      File('build/bild/tiere_welt.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  });
}
