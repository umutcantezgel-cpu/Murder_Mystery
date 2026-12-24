// Bildwerkstatt: frische Aufgaben des Rätselkabinetts. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/kabinett_bogen_test.dart   →  build/bild/kabinett_<art>_<stufe>.png
//   GERAET=pc quer, NUR=lampen,reihe nur diese Arten, STUFE=5, SAAT=7, SPRACHE=en.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/thema.dart';

import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc';

void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final sprache = _umgebung['SPRACHE'] ?? 'de', stufe = int.parse(_umgebung['STUFE'] ?? '3'), saat = int.parse(_umgebung['SAAT'] ?? '1');
  final w = Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, sprache);
  for (final art in _umgebung['NUR']?.split(',') ?? w.frische) {
    testWidgets(art, (t) async {
      t.view.physicalSize = (_pc ? const Size(1280, 720) : const Size(390, 844)) * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: _rahmen,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildMordakteTheme(),
          locale: Locale(sprache),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          home: Scaffold(
            body: HandgriffSzene(
              szene: w.baue(art, saat, stufe),
              leute: (id) => switch (w.leute[id]) { null => null, final p => (name: p.name, rolle: p.text, look: p.look) },
              onFertig: (_) {},
              onZurueck: () {},
            ),
          ),
        ),
      ));
      for (var i = 0; i < 16; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/kabinett_${art}_$stufe${_pc ? '_pc' : ''}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
