// Bildwerkstatt: beliebige Plätze beliebiger Kapitel, mit dem Detektiv davor. Keine Behauptungen; nur zum Ansehen.
//   ORT='abendfrieden_04@16.5/23.5;abendfrieden_06@16.5/21.4+ereignis:e_bahnen' flutter test --no-pub tool/bild/kapitelort_bogen_test.dart  →  build/bild/kapitelort.png
// Statt x/y geht auch der Name eines Platzes. Nach dem `+` stehen Merkmale, die schon gelten (ein `ereignis:` geschieht wirklich, samt neuer Plätze der Leute).
// BILDER=3 PAUSE=2 macht je Platz mehrere Bilder mit so vielen Sekunden dazwischen, B und H geben die Größe.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show Platz;
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';

import '../../test/schriften.dart';

void main() {
  final e = Platform.environment, orte = (e['ORT'] ?? 'abendfrieden_04@16.5/23.5').split(';'), je = int.parse(e['BILDER'] ?? '1'), pause = double.parse(e['PAUSE'] ?? '2');
  final groesse = Size(double.parse(e['B'] ?? '800'), double.parse(e['H'] ?? '450'));

  testWidgets('Bogen', (t) async {
    await t.runAsync(ladeSchriften);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    final bilder = <ui.Image>[];
    for (final ort in orte) {
      final [wo, ...merkmale] = ort.split('+');
      final [kapitel, platz] = wo.split('@');
      final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade(kapitel, mitgenommen: const {})))!;
      final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
      for (final m in merkmale) {
        final er = g.kapitel.ereignisse.where((x) => 'ereignis:${x.id}' == m).firstOrNull;
        er == null ? stand.merke(m) : stand.geschieht(er);
      }
      final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {})..versetze(platz.contains('/') ? Platz.kachel(double.parse(platz.split('/').first), double.parse(platz.split('/').last)) : Platz.aus(platz));
      final game = MordakteGame(session: karte), rahmen = GlobalKey();
      await t.pumpWidget(RepaintBoundary(key: rahmen, child: Directionality(textDirection: TextDirection.ltr, child: GameWidget(key: ValueKey(ort), game: game))));
      for (var i = 0; i < je; i++) {
        for (var s = 0.0; s < (i == 0 ? 3 : pause); s += 0.033) {
          await t.pump(const Duration(milliseconds: 33));
        }
        await t.runAsync(() async => bilder.add(await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()));
      }
      await t.pumpWidget(const SizedBox());
      await karte.dispose();
      stand.dispose();
    }
    await t.runAsync(() async {
      final spalten = bilder.length == 1 ? 1 : 2, rec = ui.PictureRecorder(), c = Canvas(rec);
      for (final (i, b) in bilder.indexed) {
        c.drawImage(b, Offset((i % spalten) * groesse.width, (i ~/ spalten) * groesse.height), Paint());
      }
      final alles = await rec.endRecording().toImage(groesse.width.toInt() * spalten, groesse.height.toInt() * (bilder.length / spalten).ceil());
      File('build/bild/kapitelort.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await alles.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
    });
  }, timeout: const Timeout(Duration(minutes: 3)));
}
