// Bildwerkstatt: „Die Fuchsjagd“ auf Handy und PC. Keine Behauptungen; nur zum Ansehen. Aufruf:
//   GERAET=handy,pc SPRACHE=en NUR=uebersicht,vor,peilen,fahren,unterwegs,fuchs,film,blatt JAGD=5 flutter test --no-pub tool/bild/fuchsjagd_bogen_test.dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart' as app;
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/peilwagen/funk.dart';
import 'package:mordakte/peilwagen/jagd_haus.dart';
import 'package:mordakte/peilwagen/jagd_seite.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../../test/peilwagen/jagd_test.dart' show Jaeger;
import '../../test/schriften.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 640), 'quer': Size(844, 390), 'pc': Size(1600, 900), 'laptop': Size(1280, 720)};

void main() {
  final geraet = Platform.environment['GERAET']?.split(',') ?? const ['handy', 'pc'];
  final nur = Platform.environment['NUR']?.split(',');
  final nr = int.parse(Platform.environment['JAGD'] ?? '1'), sprache = Platform.environment['SPRACHE'] ?? 'de';

  setUpAll(() async {
    app.sprache.value = sprache;
    await ladeSchriften();
    final symbole = File('${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    await (FontLoader('MaterialIcons')..addFont(Future.value(ByteData.sublistView(symbole.readAsBytesSync())))).load();
    await Peilbuch.laden();
    await Funkzeiten.laden();
    Aufnahmen.instanz.da = (_) => false;
  });

  for (final MapEntry(key: name, value: groesse) in _geraete.entries) {
    if (!geraet.contains(name)) continue;
    testWidgets(name, (t) async {
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      final meta = MetaStore.memory(), rahmen = GlobalKey(), j = Jaeger(t);
      for (var i = 1; i < nr; i++) {
        meta.merkePeilung(JagdHaus.kennung(i), 1 + i % 3, null);
      }
      Future<void> bild(String was) async {
        if (nur != null && !nur.contains(was)) return;
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 60));
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final d = await b.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/fuchsjagd/${was}_$name${sprache == 'de' ? '' : '_$sprache'}.png')
            ..parent.createSync(recursive: true)
            ..writeAsBytesSync(d!.buffer.asUint8List());
        });
      }

      Future<void> zeige() async {
        await t.pumpWidget(
          ChangeNotifierProvider.value(
            value: meta,
            child: RepaintBoundary(
              key: rahmen,
              child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: JagdHaus(key: UniqueKey(), zurueck: '/', zufall: math.Random(nr))),
            ),
          ),
        );
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
        await t.pump(const Duration(milliseconds: 400));
      }

      await zeige();
      await bild('uebersicht');
      await j.druecke('jagd-beginnen');
      await t.pump(const Duration(milliseconds: 700));
      await bild('vor');
      while (j.da('peil-skip') || j.da('peil-weiter')) {
        await j.druecke(j.da('peil-skip') ? 'peil-skip' : 'peil-weiter');
        await t.pump(const Duration(milliseconds: 500));
      }
      final tisch = t.widget<JagdSeite>(find.byType(JagdSeite)).tisch;
      await bild('peilen');
      if (j.da('plan-ganz')) {
        await j.druecke('plan-ganz');
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        await bild('ganz');
        await j.druecke('plan-ganz');
      }
      await j.peile();
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await bild('fahren');
      await j.fahre();
      await t.pump(const Duration(milliseconds: 500));
      await bild('unterwegs');
      await t.pump(const Duration(seconds: 2));
      await bild('runde2');
      await j.jage();
      for (var i = 0; i < tisch.jagd.spur.length * 3 + 4; i++) {
        await t.pump(const Duration(milliseconds: 600));
      }
      await bild('film');
      await j.druecke('jagd-ergebnis');
      while (j.da('peil-skip') || j.da('peil-weiter')) {
        await j.druecke(j.da('peil-skip') ? 'peil-skip' : 'peil-weiter');
        await t.pump(const Duration(milliseconds: 500));
      }
      await bild('blatt');
      await zeige();
      await j.druecke('fliehen-2');
      await t.pump(const Duration(milliseconds: 600));
      await bild('fuchs');
      await j.sende();
      await t.pump(const Duration(seconds: 3));
      await bild('fuchs2');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 12));
    });
  }
}
