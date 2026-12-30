import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';
import '../../test/party_widgets/hilfe.dart';

// Eine Schneefährte (`handgriff: "faehrte"`) quer und hoch ansehen, von der ersten Laterne bis zum Nachspielen:
// SZENE=<JSON-Datei der Szene> flutter test --no-pub tool/bild/faehrte_bogen_test.dart, Bilder in build/bild/.
void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final k = GlobalKey();
  for (final hoch in [false, true]) {
    testWidgets('$hoch', (t) async {
      final szene = jsonDecode(File(Platform.environment['SZENE']!).readAsStringSync()) as Map<String, Object?>;
      t.view.physicalSize = hoch ? const Size(390, 844) : const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      await t.pumpWidget(RepaintBoundary(key: k, child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: Scaffold(body: HandgriffSzene(szene: szene, onFertig: (_) {}, onZurueck: () {})))));
      await t.pump(const Duration(milliseconds: 100));
      var n = 0;
      Future<void> bild() async {
        final b = await t.runAsync(() async {
          final i = await (k.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          return (await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        });
        File('build/bild/faehrte_${hoch ? 'h' : 'q'}_${n++}.png').writeAsBytesSync(b!);
      }
      await bild();
      for (var i = 0; i < 40; i++) {
        final tipp = find.text('Tipp');
        if (tipp.evaluate().isEmpty) break;
        await t.tap(tipp);
        for (var j = 0; j < 12; j++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        if (i == 7 || i == 11 || i == 13 || i == 15) await bild();
      }
      for (var j = 0; j < 200; j++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await bild();
    });
  }
}
