// Bildwerkstatt: die Zustellungen der großen Geschichte, je die Seite und jede Aufgabe zum Anfassen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: NUR=<id> flutter test tool/bild/zustellung_bogen_test.dart   →  build/bild/post_<id>_<n>.png
//   GERAET=pc quer, SPRACHE=en englisch, ohne NUR alle.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/geschichte/zustellung.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc';

Future<void> _bild(WidgetTester t, String name) => t.runAsync(() async {
  final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
  final png = await b.toByteData(format: ui.ImageByteFormat.png);
  File('build/bild/post_$name.png')
    ..createSync(recursive: true)
    ..writeAsBytesSync(png!.buffer.asUint8List());
  b.dispose();
});

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    sprache.value = _umgebung['SPRACHE'] ?? 'de';
  });

  testWidgets('Zustellungen', (t) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final alle = (await t.runAsync(Zustellung.laden))!;
    for (final z in alle.where((z) => (_umgebung['NUR'] ?? z.id) == z.id)) {
      final meta = MetaStore.memory()..name = 'Test';
      // Alles gelöst bis auf den letzten Schritt: So stehen Fragen, Auflösungen und Knopf auf einem Bild.
      for (var i = 0; i < z.schritte.length - 1; i++) {
        meta.setzeGeschichte(z.schritt(i));
      }
      t.view.physicalSize = _pc ? const Size(1280, 2600) : const Size(390, 5200);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(RepaintBoundary(key: _rahmen, child: MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.geschichtePost(z.id))));
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 300));
      }
      for (var i = 0; i < z.spuren.length; i++) {
        await t.tap(find.byKey(ValueKey('spur-$i')));
        await t.pump(const Duration(milliseconds: 500));
      }
      await t.pump(const Duration(milliseconds: 500));
      await _bild(t, '${z.id}_seite');
      t.view.physicalSize = _pc ? const Size(1280, 720) : const Size(390, 844);
      for (final (i, s) in z.schritte.indexed) {
        if (s.aufgabe case final a?) {
          await t.pumpWidget(const SizedBox.shrink());
          await t.pumpWidget(RepaintBoundary(
            key: _rahmen,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: buildMordakteTheme(),
              locale: Locale(sprache.value),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              home: Scaffold(body: HandgriffSzene(szene: a.szene, onFertig: (_) {}, onZurueck: () {})),
            ),
          ));
          for (var k = 0; k < 20; k++) {
            await t.pump(const Duration(milliseconds: 60));
          }
          await _bild(t, '${z.id}_${i + 1}');
        }
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 20));
  });
}
