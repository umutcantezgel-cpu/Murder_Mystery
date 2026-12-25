// Bildwerkstatt: „Die Abendkasse“. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/kasse_test.dart   →  build/bild/kasse_<was>.png
//   GROESSE=1536x730 das Bild (sonst Handy, 390x844), SPRACHE=en, WUNSCH=4.abend.lachen.0 was gesagt ist, SAAT=7 andere Karten,
//   DOSE=14 so viele Abschnitte in der Keksdose, und sie steht offen.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/programm.dart';
import 'package:mordakte/kasse/angebot.dart';
import 'package:mordakte/kasse/dose.dart';
import 'package:mordakte/kasse/kasse_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  final u = Platform.environment, spr = u['SPRACHE'] ?? 'de', saat = int.parse(u['SAAT'] ?? '3'), dose = int.parse(u['DOSE'] ?? '0');
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  for (final groesse in (u['GROESSE'] ?? '390x844,1536x730').split(',')) {
    for (final wunsch in (u['WUNSCH'] ?? '1.kurz.egal.0,4.abend.lachen.0,3.stunde.knobeln.1').split(',')) {
      testWidgets('Abendkasse $groesse $wunsch', (t) async {
        rootBundle.clear();
        SharedPreferences.setMockInitialValues({});
        sprache.value = spr;
        final [b, h] = [for (final z in groesse.split('x')) double.parse(z)];
        final schmal = b < 1000;
        t.view.physicalSize = Size(b, schmal ? h * 1.9 : h) * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final meta = MetaStore.memory()
          ..name = 'Ben'
          ..merkeKasse(wunsch), rahmen = GlobalKey();
        await t.runAsync(Programm.laden);
        final handel = Kassenbuch.alle({for (final a in Programm.da!.akten) a.id: a.maxRollen ?? 8});
        for (var i = 0; i < dose; i++) {
          final a = handel[(i * 11 + saat) % handel.length];
          meta.merkeAbriss(Abriss(karte: a.id, leute: a.von + i % (a.bis - a.von + 1), tag: DateTime(2026, 11, 3 + i * 4)).alsText, hoechstens: Abriss.hoechstens);
        }
        await t.pumpWidget(
          RepaintBoundary(
            key: rahmen,
            child: ChangeNotifierProvider.value(
              value: meta,
              child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: KasseSeite(zurueck: '/', saat: saat)),
            ),
          ),
        );
        Future<void> warte() async {
          for (var i = 0; i < 14; i++) {
            await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
            await t.pump(const Duration(milliseconds: 80));
          }
        }

        await warte();
        if (dose > 0) {
          t.widget<MKnopf>(find.byKey(const ValueKey('kasse-dose'))).onPressed!();
          await warte();
        }
        await t.runAsync(() async {
          final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await bild.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/kasse_${groesse}_$wunsch${dose > 0 ? '_dose' : ''}${spr == 'de' ? '' : '_$spr'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          bild.dispose();
        });
      });
    }
  }
}
