// Bildwerkstatt: „Das Gerücht“, an einem Gerät zu dritt, viert oder mehr.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/geruecht_test.dart   →  build/bild/geruecht_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=6, SPRACHE=en, SAAT=7 anderer Satz. NETZ=1: jeder am eigenen Gerät, dieses ist das erste.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/geruecht_seite.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/geruecht/teile.dart';
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte, zugFuer;
import '../../test/geruecht/geruecht_hilfe.dart';
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Das Gerücht', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final leute = vorratVonPlatte(_spr).alibi, vorrat = geruechtvorrat(_spr), meta = MetaStore.memory(), saat = int.parse(_umgebung['SAAT'] ?? '4'), zahl = int.parse(_umgebung['LEUTE'] ?? '4');
    final gaeste = leute.leute.keys.take(zahl).toList();
    meta.alibi.merkeTisch([for (final g in gaeste) (g, leute.leute[g]!.name)], 3, meta.alibi.arten);
    final da = <String>{};
    Future<void> bild(String was) async {
      if (!da.add(was)) return;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/geruecht_${'${da.length}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
        b.dispose();
      });
    }

    Widget app(Widget seite) => RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(_spr), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
      ),
    );
    final w = math.Random(saat);
    if (_umgebung['NETZ'] == '1') {
      final b = (await t.runAsync(() => Bankrunde.starten(gaeste: [for (final g in gaeste.skip(1)) (leute.leute[g]!.name, leute.leute[g]!.look)])))!;
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.geruecht));
      final s = Geruechtspiel(t, vorrat, w, netz: true, zeige: bild, bilder: (s) => Geruechtekueche.bilder[s.wer % 7]);
      await t.pumpWidget(app(AkteThema(akte: 'geruecht', child: GeruechtrundeTisch(runde: b.ben, vorrat: vorrat))));
      final andere = [for (final g in b.gaeste) Tischgast<Geruechttisch>(g.runde, RundenKapitel.geruecht, () => Geruechttisch(vorrat.fassung))];
      await s.bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.geruecht), 'alle wissen, wohin');
      for (final g in andere) {
        g.setzDich();
      }
      await s.bis(() => s.tisch.sitze.length == zahl, 'alle sitzen');
      await bild('aufstellung');
      await s.tippe('geruecht-los');
      await s.bis(() => andere.every((g) => g.tisch.laeuft) && s.tisch.laeuft, 'es geht los');
      while (s.tisch.laeuft) {
        final nr = s.tisch.schritt, phase = s.tisch.phase;
        if (s.tisch.fehlen.contains(s.tisch.platz(b.ben.ich))) await s.meinZug();
        if (s.tisch.schritt == nr) await bild('wartet_${phase.name}');
        for (final g in andere) {
          if (phase == Geruechtphase.lesen && s.tisch.leute[s.tisch.vorleser].id != g.id) continue;
          if (zugFuer(g.tisch, g.id, w) case final was?) g.folge.bestehe(was);
        }
        await s.bis(() => s.tisch.schritt > nr && andere.every((g) => g.tisch.schritt == s.tisch.schritt), 'weiter nach $phase');
      }
      await s.warte(20);
      await bild('ende');
      await t.pumpWidget(const SizedBox());
      return t.runAsync(b.schliessen);
    }
    await t.pumpWidget(app(GeruechtSeite(zurueck: '/', leute: leute, vorrat: vorrat)));
    await t.pump(const Duration(milliseconds: 600));
    await bild('start');
    final s = Geruechtspiel(t, vorrat, w, zeige: bild, bilder: (s) => Geruechtekueche.bilder[s.wer % 7]);
    await s.tippe('geruecht-los');
    await s.spiele();
    await bild('ende');
    await s.tippe('geruecht-raus');
    await s.warte(8);
    await bild('mappe');
    await t.pumpWidget(const SizedBox());
  });
}
