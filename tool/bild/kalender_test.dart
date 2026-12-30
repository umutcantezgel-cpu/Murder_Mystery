// Bildwerkstatt: „Der Abreißkalender“. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/kalender_test.dart   →  build/bild/kalender_<was>.png
//   GROESSE=1536x730 das Bild (sonst Handy, 390x844), SPRACHE=en, TAG=2027-01-31, WAS=neu,reif,rueck,falsch,buch
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/kalender/kalender_seite.dart';
import 'package:mordakte/kalender/tagewerk.dart';
import 'package:mordakte/kalender/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/kalender/kalender_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

void main() {
  final u = Platform.environment, spr = u['SPRACHE'] ?? 'de', tag = DateTime.parse(u['TAG'] ?? '2027-01-09');
  setUpAll(() async {
    await echteSchriften();
    await echteSymbole();
  });

  for (final groesse in (u['GROESSE'] ?? '390x844,1536x730').split(',')) {
    for (final was in (u['WAS'] ?? 'neu,reif,rueck,falsch,buch').split(',')) {
      testWidgets('Kalender $groesse $was', (t) async {
        rootBundle.clear();
        SharedPreferences.setMockInitialValues({});
        sprache.value = spr;
        Nachtkalender.uhr = () => tag;
        addTearDown(() => Nachtkalender.uhr = DateTime.now);
        final [b, h] = [for (final z in groesse.split('x')) double.parse(z)];
        t.view.physicalSize = Size(b, b < 1000 ? h * 1.9 : h) * 2;
        t.view.devicePixelRatio = 2;
        addTearDown(t.view.reset);
        final m = MetaStore.memory()..name = 'Ben', rahmen = GlobalKey(), l = lookupL(Locale(spr));
        final alt = switch (was) { 'neu' => 0, 'buch' => 17, _ => 5 };
        await t.runAsync(() async {
          final v = await Kalenderblaetter.laden();
          await Stadt.laden();
          for (var i = 0; i < alt; i++) {
            final d = tag.subtract(Duration(days: alt - i));
            m.kalender.merkeAbgerissen(Nachtkalender.schreibe(d));
            final f = v.funde[i], wahl = i % 4 == 2 ? (f.richtig + 1) % 3 : f.richtig;
            if (i != 9) m.kalender.merkeAntwort(i, wahl, stimmt: wahl == f.richtig);
          }
          if (was != 'neu') erledige(m, Tagewerk.zettel(l, m).first.id);
          if (was == 'buch') {
            for (final w in Tagewerk.zettel(l, m)) {
              erledige(m, w.id);
            }
          }
          if (was != 'neu' && was != 'reif') m.kalender.merkeAbgerissen(Nachtkalender.schreibe(tag));
          if (was == 'falsch') m.kalender.merkeAntwort(alt, (v.funde[alt].richtig + 1) % 3, stimmt: false);
        });
        await t.pumpWidget(
          RepaintBoundary(
            key: rahmen,
            child: ChangeNotifierProvider.value(
              value: m,
              child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: const KalenderSeite(zurueck: '/')),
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
        if (was == 'buch') t.widget<MKnopf>(find.byKey(const ValueKey('kal-buch'))).onPressed!();
        if (was == 'falsch' && find.byKey(const ValueKey('kal-rueckseite')).evaluate().isNotEmpty) t.widget<MKnopf>(find.byKey(const ValueKey('kal-rueckseite'))).onPressed!();
        await warte();
        await t.runAsync(() async {
          final bild = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          final png = await bild.toByteData(format: ui.ImageByteFormat.png);
          File('build/bild/kalender_${groesse}_$was${spr == 'de' ? '' : '_$spr'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
          bild.dispose();
        });
      });
    }
  }
}
