// Bildwerkstatt: die Treffpunkte der Partyspiele („Jeder am eigenen Handy“). Keine Behauptungen; nur zum Ansehen.
//   GERAET=handy,pc,klein NUR=alibi,unruh SPRACHE=en flutter test --no-pub tool/bild/treffpunkt_test.dart  →  build/bild/treff_*.png
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/ablage.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/partyspiel.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/party_widgets/hilfe.dart';

const _geraete = {'handy': Size(390, 844), 'klein': Size(360, 640), 'pc': Size(1440, 900), 'quer': Size(844, 390)};

void main() {
  final env = Platform.environment, spr = env['SPRACHE'] ?? 'de';
  setUpAll(() async {
    HttpOverrides.global = null;
    await echteSchriften();
    await echteSymbole();
  });
  // BLICK=gast,wirt zeigt die beiden Seiten am Tisch, mit drei Leuten an einem Relais auf diesem Rechner.
  for (final geraet in (env['GERAET'] ?? 'handy').split(',')) {
    for (final blick in (env['BLICK'] ?? '').split(',').where((b) => b.isNotEmpty)) {
      testWidgets('$geraet $blick', (t) => _tisch(t, geraet, blick, spr, env['NUR'] ?? 'vogelfrei'));
    }
    if (env['BLICK'] != null) continue;
    for (final ziel in ['', for (final p in Partyspiel.values) p.id]) {
      if (env['NUR'] case final n? when !n.split(',').contains(ziel)) continue;
      testWidgets('$geraet $ziel', (t) async {
        SharedPreferences.setMockInitialValues({});
        sprache.value = spr;
        t.view.physicalSize = _geraete[geraet]!;
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        final rahmen = GlobalKey(), meta = MetaStore.memory()..name = ziel == 'alibi' ? null : 'Ben';
        await t.pumpWidget(RepaintBoundary(
          key: rahmen,
          child: ChangeNotifierProvider.value(
            value: meta,
            child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: GemeinsamSeite(ziel: ziel == '' ? null : ziel)),
          ),
        ));
        for (var i = 0; i < 24; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 80));
        }
        await t.runAsync(() async {
          final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
          File('build/bild/treff_${geraet}_${ziel == '' ? 'geschichte' : ziel}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          b.dispose();
        });
      });
    }
  }
}

Future<void> _tisch(WidgetTester t, String geraet, String blick, String spr, String ziel) async {
  SharedPreferences.setMockInitialValues({});
  sprache.value = spr;
  t.view.physicalSize = _geraete[geraet]!;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final rahmen = GlobalKey(), meta = MetaStore.memory()..name = 'Ben';
  Future<void> warte([int mal = 8]) async {
    for (var i = 0; i < mal; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> bild(String name) async {
    await t.runAsync(() async {
      final b = await (rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
      File('build/bild/tisch_${geraet}_${blick}_$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync((await b.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      b.dispose();
    });
  }

  const looks = {
    'Ben': LookDef(coat: '#4A5568', skin: '#E8BE96', hair: '#3A2A1E', gender: 'male'),
    'Mira': LookDef(coat: '#7A3B4E', skin: '#E3B48C', hair: '#2B1B14', gender: 'female'),
    'Ole': LookDef(coat: '#3F6B4E', skin: '#F0C9A4', hair: '#B07A3A', gender: 'male'),
  };
  final leute = <String, Ermittlungsrunde>{};
  late final PhoenixAttrappe relais;
  await t.runAsync(() async {
    relais = await PhoenixAttrappe.starten();
    final relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    RundenAblage.relayZumPruefen = relay;
    final wirt = blick == 'wirt' ? 'Ben' : 'Mira';
    final w = leute[wirt] = Ermittlungsrunde(await Gruppe.oeffnen(relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(wirt, looks[wirt]!)), name: wirt, look: looks[wirt]!);
    for (final name in looks.keys.where((n) => n != wirt)) {
      leute[name] = Ermittlungsrunde(await Gruppe.beitreten(w.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, looks[name]!)), name: name, look: looks[name]!);
      for (var i = 0; i < 50 && w.gruppe.klopfendeJetzt.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      w.gruppe.aufnehmen(w.gruppe.klopfendeJetzt.first.id);
    }
  });
  Ermittlungsrunde.laufend.value = leute['Ben'];
  await t.pumpWidget(RepaintBoundary(
    key: rahmen,
    child: ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: GemeinsamSeite(ziel: ziel)),
    ),
  ));
  await warte();
  leute['Mira']!
    ..plane(ziel)
    ..wuensche('bunterabend');
  leute['Ole']!.wuensche('bunterabend');
  await warte();
  await bild('1');
  final tafel = find.byType(Wunschtafel);
  if (tafel.evaluate().isNotEmpty) {
    await t.ensureVisible(find.byKey(const ValueKey('wunsch-bunterabend')));
    await warte(3);
    await t.tap(find.byKey(const ValueKey('wunsch-bunterabend')));
    await warte(6);
    await bild('2');
  }
  await t.pumpWidget(const SizedBox.shrink());
  for (final r in leute.values) {
    unawaited(r.verlassen());
  }
  unawaited(relais.schliessen());
  await warte(3);
  await t.pump(const Duration(seconds: 60));
}
