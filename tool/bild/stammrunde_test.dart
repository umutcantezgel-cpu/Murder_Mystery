// Bildwerkstatt: „Die Stammrunde“.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/stammrunde_test.dart   →  build/bild/stamm_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, SPRACHE=en, SPIELE=12 so viele stehen schon im Buch, LEUTE=5.
import 'dart:io';
// ignore_for_file: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stammrunde/seite.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/maulwurf/maulwurf_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';
import '../../test/stammrunde/stamm_hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Die Stammrunde', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    int zahl(String was, int sonst) => int.parse(_umgebung[was] ?? '$sonst');
    final tafel = Grossetafel(vorratVonPlatte(_spr).alibi, maulwurfvorrat(_spr)), meta = MetaStore.memory(), n = zahl('SPIELE', 12);
    if (n > 0) {
      meta.stammrunde.nenne(stammvorrat(_spr).namen.first);
      fuelleBuch(meta, tafel, n, leute: zahl('LEUTE', 5));
      meta.stammrunde.merkeGefeiert(meta.stammrunde.runden.length - 1);
    }
    var nr = 0;
    Future<void> bild(String was) async {
      await t.pump(const Duration(milliseconds: 1700));
      await t.pump(const Duration(milliseconds: 400));
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/stamm_${'${++nr}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Future<void> rolle(String was) async {
      final wo = find.byType(Scrollable).evaluate().where((e) => (e.widget as Scrollable).axisDirection == AxisDirection.down);
      if (wo.isEmpty) return;
      final p = ((wo.last as StatefulElement).state as ScrollableState).position;
      for (var i = 1; i < 4 && p.pixels < p.maxScrollExtent - 4; i++) {
        p.jumpTo(math.min(p.maxScrollExtent, p.pixels + p.viewportDimension * 0.85));
        await bild('${was}_$i');
      }
    }

    Future<void> tipp(String key) async {
      final f = find.byKey(ValueKey(key));
      if (f.evaluate().isEmpty) return debugPrint('Knopf fehlt: $key');
      await t.ensureVisible(f.first);
      await t.pump();
      await t.tap(f.first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    }

    await t.pumpWidget(
      RepaintBoundary(
        key: _rahmen,
        child: ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: StammrundeSeite(zurueck: '/', tafel: tafel, vorrat: stammvorrat(_spr), saat: 5)),
        ),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    if (n > 0) {
      await bild('pokalgang');
      await rolle('pokalgang');
      await tipp('stamm-rede');
      await bild('rede');
      await tipp('stamm-rede-fertig');
      for (var i = 0; i < 30; i++) {
        await tipp('stamm-klatschen');
        if (i == 12) await bild('klatschen');
        if (find.byKey(const ValueKey('stamm-klatschen')).evaluate().isEmpty) break;
      }
      await t.pump(const Duration(seconds: 7));
      await bild('beifall');
      await tipp('stamm-weiter');
      if (find.byKey(const ValueKey('stamm-weiter')).evaluate().isNotEmpty) {
        await bild('neues');
        await tipp('stamm-weiter');
      }
    }
    await bild('zimmer');
    await rolle('zimmer');
    if (n > 0) {
      for (final wo in ['buch', 'pokal', 'vorhaben', 'leute']) {
        await tipp('stamm-$wo');
        await bild(wo);
        await rolle(wo);
        await tipp('stamm-zurueck');
      }
      await tipp('stamm-was');
      await bild('wahl');
      await rolle('wahl');
      await tipp('stamm-zurueck');
      await tipp('stamm-fremd');
      await bild('fremd');
      await tipp('stamm-zurueck');
      await tipp('stamm-bild');
      await bild('abendbild');
      await t.binding.handlePopRoute();
      await t.pump(const Duration(seconds: 1));
    }
    await tipp(n > 0 ? 'stamm-umsetzen' : 'stamm-wer');
    await bild('wer');
    await rolle('wer');
    rundenuhr = DateTime.now;
  });
}
