import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/stil/thema.dart';
import '../../test/party_widgets/hilfe.dart';

/// Bildwerkstatt: einzelne Nahaufnahmen aus den Akten, am PC (1280 mal 720) oder am Handy (HOCH=1).
/// Keine Behauptungen; nur zum Ansehen.
/// Aufruf: SZENEN='content/handgriffe/nachtexpress.json|Im Klavier;…' flutter test tool/bild/nahaufnahme_bogen_test.dart
///   →  build/bild/zz_TITEL.png
/// AKTE=zartbitter gibt die Akte dazu (nötig für `tathergang`). OHNE=1 lässt den Pinsel liegen, ZIEH='640,300>900,300' schiebt vorher etwas beiseite.
void main() {
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });
  final k = GlobalKey();
  for (final z in (Platform.environment['SZENEN'] ?? '').split(';')) {
    testWidgets(z, (t) async {
      final [datei, titel] = z.split('|');
      Map<String, Object?>? szene;
      void suche(Object? o) {
        if (o is Map) {
          if (o['titel'] == titel && o['handgriff'] != null) szene ??= o.cast<String, Object?>();
          o.values.forEach(suche);
        } else if (o is List) {
          o.forEach(suche);
        }
      }
      suche(jsonDecode(File(datei).readAsStringSync()));
      t.view.physicalSize = Platform.environment['HOCH'] == '1' ? const Size(390, 844) : const Size(1280, 720);
      t.view.devicePixelRatio = 1;
      final akte = Platform.environment['AKTE'], daten = akte == null ? null : await t.runAsync(() => PartyDaten.laden(rootBundle, fall: akte));
      await t.pumpWidget(RepaintBoundary(key: k, child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: Scaffold(body: HandgriffSzene(szene: szene!, daten: daten, onFertig: (_) {}, onZurueck: () {})))));
      await t.pump(const Duration(milliseconds: 100));
      for (final z in (Platform.environment['ZIEH'] ?? '').split(' ').where((x) => x.isNotEmpty)) {
        final p = [for (final q in z.split('>')) Offset(double.parse(q.split(',')[0]), double.parse(q.split(',')[1]))];
        final g = await t.startGesture(p[0]);
        await g.moveTo(Offset.lerp(p[0], p[1], 0.5)!);
        await g.moveTo(p[1]);
        await t.pump(const Duration(milliseconds: 50));
        await g.up();
        await t.pump(const Duration(milliseconds: 300));
      }
      // LAMPE="x,y" hält die Taschenlampe dorthin, LUPE="x,y" die Lupe.
      TestGesture? maus;
      for (final (feld, name) in const [('LAMPE', 'Lampe'), ('LUPE', 'Lupe')]) {
        final wo = Platform.environment[feld]?.split(',').map(double.parse).toList();
        if (wo == null || find.text(name).evaluate().isEmpty) continue;
        await t.tap(find.text(name));
        await t.pump(const Duration(milliseconds: 300));
        if (maus == null) {
          maus = await t.createGesture(kind: ui.PointerDeviceKind.mouse);
          await maus.addPointer(location: Offset(wo[0], wo[1]));
        }
        await maus.moveTo(Offset(wo[0] + 1, wo[1]));
        await t.pump(const Duration(milliseconds: 600));
      }
      if (Platform.environment['OHNE'] == null && find.text('Pinsel').evaluate().isNotEmpty) {
        await t.tap(find.text('Pinsel'));
        final g = await t.startGesture(const Offset(300, 300));
        await g.moveTo(const Offset(600, 340));
        await g.moveTo(const Offset(700, 300));
        await g.up();
      }
      await t.pump(const Duration(milliseconds: 300));
      await t.runAsync(() async {
        final b = await (k.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        final p = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/zz_${titel.replaceAll(' ', '_')}.png').writeAsBytesSync(p!.buffer.asUint8List());
      });
      await t.pump(const Duration(seconds: 12));
    });
  }
}
