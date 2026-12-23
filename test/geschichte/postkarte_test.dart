import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geschichte/postkarte.dart';
import 'package:mordakte/party/datei_knopf.dart';
import 'package:mordakte/party/datei_teilen.dart';
import 'package:share_plus/share_plus.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  testWidgets('Ein gelöstes Kapitel geht als Bild an das Teilen des Systems', (t) async {
    final alt = dateiTeilenUeber;
    addTearDown(() => dateiTeilenUeber = alt);
    ShareParams? geteilt;
    dateiTeilenUeber = (p) async {
      geteilt = p;
      return const ShareResult('', ShareResultStatus.success);
    };
    await zeigeImThema(t, (_) => Scaffold(body: Builder(builder: (c) => Center(child: TextButton(onPressed: () => zeigePostkarte(c, id: 'ravensmoor_02', nr: 2, titel: 'Zehn nach elf', sterne: 3, siegel: true), child: const Text('auf'))))), groesse: const Size(360, 640));
    await t.tap(find.text('auf'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Kapitel 2 gelöst'), findsOneWidget);
    await t.ensureVisible(find.byType(DateiKnopf));
    await t.pump();
    await t.tap(find.byType(DateiKnopf));
    for (var i = 0; i < 60 && geteilt == null; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(geteilt?.fileNameOverrides, ['mordakte-ravensmoor-02.png']);
    await t.runAsync(() async {
      final Uint8List bytes = await geteilt!.files!.single.readAsBytes();
      final bild = (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;
      expect((bild.width, bild.height), (1080, 1350));
      bild.dispose();
    });
    expect(t.takeException(), isNull);
  });
}
