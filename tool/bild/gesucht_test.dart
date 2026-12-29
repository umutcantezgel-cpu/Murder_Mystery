// Bildwerkstatt: „Gesucht!“, ein ganzes Spiel mit zwei Banden.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/gesucht_test.dart   →  build/bild/gesucht_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer und ohne Sensor, KLEIN=1 kleines Handy, SPRACHE=en, BANDEN=4, SAAT=3.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/gesucht/gesucht_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Gesucht!', variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final handy = _pc ? null : Handy();
    var zahl = 0;
    Future<void> bild(String was, {int schritte = 12}) async {
      for (var i = 0; i < schritte; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/gesucht_${'${++zahl}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> tippe(String key) async {
      final f = find.byKey(ValueKey(key));
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await t.pump();
    }

    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: MetaStore.memory(),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildMordakteTheme(),
            locale: Locale(_spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: GesuchtSeite(zurueck: '/', leute: gesichter(_spr), vorrat: gesuchtvorrat(_spr), saat: int.parse(_umgebung['SAAT'] ?? '1')),
          ),
        ),
      ),
    );
    await bild('wand');
    for (final (i, y) in const [700.0, 700.0].indexed) {
      await t.drag(find.byType(Scrollable).first, Offset(0, -y));
      await bild('wand_${i + 2}');
    }
    await tippe('gesucht-banden-${_umgebung['BANDEN'] ?? '2'}');
    await tippe('gesucht-runden-1');
    await tippe('gesucht-los');
    await bild('bereit');
    if (find.byKey(const ValueKey('gesucht-auftrag')).evaluate().isNotEmpty) await tippe('gesucht-auftrag');
    await bild('bereit_auftrag');

    /// Eine Runde: [ja] Treffer und zweimal weiter.
    Future<void> runde(int ja, {bool bilder = false}) async {
      await tippe('gesucht-bereit-los');
      if (bilder) await bild('anlegen', schritte: 2);
      handy?.halte(Handy.aufrecht);
      if (_pc) await t.pump(const Duration(milliseconds: 100));
      if (!_pc) await t.pump(const Duration(milliseconds: 950));
      if (bilder) await bild('zaehlt', schritte: 1);
      await t.pump(const Duration(milliseconds: 2400));
      if (bilder) await bild('wort', schritte: 1);
      for (var i = 0; i < ja + 2; i++) {
        final richtig = i % 4 != 2;
        if (_pc) {
          await t.sendKeyEvent(richtig ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft);
        } else {
          handy!.halte(richtig ? Handy.boden : Handy.decke);
        }
        await t.pump();
        if (bilder && i == 0) await bild('richtig', schritte: 0);
        if (bilder && i == 2) await bild('weiter', schritte: 0);
        await t.pump(const Duration(milliseconds: 500));
        handy?.halte(Handy.aufrecht);
        await t.pump(const Duration(milliseconds: 500));
        if (bilder && i == 4) await bild('wort_2', schritte: 0);
      }
      if (bilder) {
        await tippe('gesucht-pause');
        await bild('pause', schritte: 1);
        await tippe('gesucht-weiterspielen');
        handy?.halte(Handy.aufrecht);
        await t.pump(const Duration(milliseconds: 1000));
        handy?.halte(Handy.aufrecht);
      }
      for (var i = 0; i < 70; i++) {
        await t.pump(const Duration(seconds: 1));
        if (find.byKey(const ValueKey('gesucht-pruefen')).evaluate().isNotEmpty) break;
        if (bilder && i == 54) await bild('knapp', schritte: 0);
      }
    }

    await runde(7, bilder: true);
    await bild('pruefen');
    await tippe('gesucht-eintragen');
    await bild('bereit_zwei');
    for (var i = 1; i < int.parse(_umgebung['BANDEN'] ?? '2'); i++) {
      await runde(3 + i);
      await tippe('gesucht-eintragen');
    }
    await bild('ende');
    await tippe('gesucht-steckbrief');
    await bild('steckbrief');
    handy?.weg();
  });
}
