import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/leitung.dart';
import 'package:mordakte/handgriffe/leitung_spiel.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

/// Der Weg an der warmen Leitung (`handgriff: "leitung"`), quer und am Handy, dazu die ganze Wand ohne Nebel. Nur zum Ansehen.
/// Aufruf: flutter test --no-pub tool/bild/leitung_bogen_test.dart   →  build/bild/leitung_quer_*.png und leitung_hoch_*.png
void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  for (final hoch in [false, true]) {
    testWidgets(hoch ? 'hoch' : 'quer', (t) async {
      final k = GlobalKey();
      t.view.physicalSize = hoch ? const Size(390, 844) : const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: k,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(body: HandgriffSzene(szene: const {'handgriff': 'leitung', 'titel': 'Zwei Minuten'}, onFertig: (_) {}, onZurueck: () {})),
        ),
      ));
      final s = (t.state(find.byType(Leitung)) as dynamic).spiel as LeitungSpiel;
      for (final (n, ziele) in const [
        [Offset(8, 30), Offset(16, 30)],
        [Offset(23, 30), Offset(23, 14), Offset(41, 14), Offset(49, 14)],
        [Offset(41, 14), Offset(41, 27), Offset(55, 27), Offset(55, 41), Offset(71, 41), Offset(77, 41)],
        [Offset(71, 41), Offset(71, 21), LeitungSpiel.ziel],
      ].indexed) {
        for (final z in ziele) {
          s.zieh(z, 200);
        }
        for (var i = 0; i < 40; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        final b = await t.runAsync(() async => (await (await (k.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage()).toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        File('build/bild/leitung_${hoch ? 'hoch' : 'quer'}_$n.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(b!);
      }
    });
  }
}
