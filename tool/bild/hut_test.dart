// Bildwerkstatt: „Der Hut“ aus „Gesucht!“, von den Zetteln bis zum Steckbrief.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/hut_test.dart   →  build/bild/hut_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy oder kleiner Bildschirm, SPRACHE=en, SAAT=7.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/gesucht/gesucht_hilfe.dart';
import '../../test/gesucht/hut_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _um = Platform.environment, _pc = _um['GERAET'] == 'pc', _klein = _um['KLEIN'] == '1', _spr = _um['SPRACHE'] ?? 'de';
final _rahmen = GlobalKey();

void main() {
  setUpAll(echteSchriften);

  testWidgets('Der Hut', variant: TargetPlatformVariant.only(_pc ? TargetPlatform.windows : TargetPlatform.android), (t) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? (_klein ? const Size(1280, 720) : const Size(1440, 900)) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory();
    var zahl = 0;
    Future<void> bild(String was) => t.runAsync(() async {
      final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5), png = await b.toByteData(format: ui.ImageByteFormat.png);
      File('build/bild/hut_${'${++zahl}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    });
    final s = Hutspieler(t, saat: int.parse(_um['SAAT'] ?? '7'), zeige: bild);
    Future<void> runter(double wie) async {
      final p = (find.byType(Scrollable).evaluate().where((e) => (e.widget as Scrollable).axisDirection == AxisDirection.down).first as StatefulElement).state as ScrollableState;
      p.position.jumpTo((p.position.pixels + wie).clamp(0, p.position.maxScrollExtent));
      await s.warte(3);
    }

    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: GesuchtSeite(zurueck: '/', vorrat: gesuchtvorrat(_spr), leute: gesichter(_spr), saat: 4)),
        ),
      ),
    );
    await s.warte(6);
    await runter(260);
    await bild('wand');
    await s.tippe('gesucht-hut');
    await s.warte(4);
    await bild('leer');
    await runter(900);
    await bild('leer_unten');
    await runter(-9000);
    await t.enterText(find.byKey(const ValueKey('hut-feld')), _spr == 'de' ? 'Oma auf dem Trampolin' : 'Grandma on the trampoline');
    await s.warte(6);
    await bild('geschrieben');
    await t.tap(find.byKey(const ValueKey('hut-rein')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 330));
    await bild('fliegt');
    await s.warte(6);
    await s.schreibe(_spr == 'de' ? 'Unser Keller' : 'Our cellar');
    await s.schreibe(_spr == 'de' ? 'Der Nachbar mit dem Laubbläser' : 'The neighbour with the leaf blower');
    await s.warte(8);
    await runter(-9000);
    await bild('weitergeben');
    await s.tippe('hut-auffuellen');
    await s.warte(8);
    await runter(-9000);
    await bild('voll');
    await s.tippe('hut-los');
    await s.spiele();
    await runter(-9000);
    await bild('ende');
    await runter(560);
    await bild('ende_unten');
    await s.tippe('hut-nochmal');
    await s.tippe('hut-schublade');
    await bild('schublade');
  });
}
