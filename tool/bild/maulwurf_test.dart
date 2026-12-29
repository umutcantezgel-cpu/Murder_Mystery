// Bildwerkstatt: „Maulwurf im Haus“, an einem Gerät oder jeder am eigenen.
// Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/maulwurf_test.dart   →  build/bild/maulwurf_<nr>_<was>[_pc][_en].png
//   GERAET=pc quer, KLEIN=1 kleines Handy, LEUTE=6, SPRACHE=en, SAAT=7, STUFE=2, LUST=0.9 wie gern gepatzt wird. NETZ=1: jeder am eigenen Gerät.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/maulwurf/maulwurf_seite.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/tisch.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/alibi/tischgast.dart';
import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/geschichte/bank_hilfe.dart';
import '../../test/maulwurf/maulwurf_hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey(), _umgebung = Platform.environment;
final _pc = _umgebung['GERAET'] == 'pc', _klein = _umgebung['KLEIN'] == '1', _spr = _umgebung['SPRACHE'] ?? 'de';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Maulwurf im Haus', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    sprache.value = _spr;
    t.view.physicalSize = (_pc ? const Size(1440, 900) : (_klein ? const Size(360, 640) : const Size(390, 844))) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    int zahl0(String was, int sonst) => int.parse(_umgebung[was] ?? '$sonst');
    final alibi = vorratVonPlatte(_spr).alibi, vorrat = maulwurfvorrat(_spr), meta = MetaStore.memory(), tafel = Grossetafel(alibi, vorrat), saat = zahl0('SAAT', 4), zahl = zahl0('LEUTE', 7);
    final gaeste = tafel.leute.keys.take(zahl).toList();
    meta.alibi.merkeTisch([for (final g in gaeste) (g, tafel.leute[g]!.name)], 3, meta.alibi.arten);
    meta.maulwurf.merkeStart(const [], zahl0('STUFE', 1), vonVorn: true);
    final da = <String>{};
    Future<void> bild(String was) async {
      if (!da.add(was)) return;
      await t.runAsync(() async {
        final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: _pc ? 1 : 1.5);
        final png = await b.toByteData(format: ui.ImageByteFormat.png);
        File('build/bild/maulwurf_${'${da.length}'.padLeft(2, '0')}_$was${_pc ? '_pc' : ''}${_spr == 'de' ? '' : '_$_spr'}.png')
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
    final w = math.Random(saat), netz = _umgebung['NETZ'] == '1', s = Maulwurfspiel(t, w, netz: netz, zeige: bild, lust: double.parse(_umgebung['LUST'] ?? '0.6'));
    Future<void> rolle() async {
      final wo = find.byType(Scrollable).evaluate().where((e) => (e.widget as Scrollable).axisDirection == AxisDirection.down);
      if (wo.isEmpty) return;
      final p = (((wo.last as StatefulElement).state) as ScrollableState).position;
      for (var i = 1; i < 6 && p.pixels < p.maxScrollExtent - 4; i++) {
        p.jumpTo(math.min(p.maxScrollExtent, p.pixels + p.viewportDimension * 0.85));
        await s.warte(2);
        await bild('ende_$i');
      }
    }

    if (netz) {
      final b = (await t.runAsync(() => Bankrunde.starten(gaeste: [for (final g in gaeste.skip(1)) (tafel.leute[g]!.name, tafel.leute[g]!.look)])))!;
      b.ben.beginne(RundenKapitel.spiel(RundenKapitel.maulwurf));
      await t.pumpWidget(app(AkteThema(akte: 'maulwurf', child: MaulwurfTisch(runde: b.ben, vorrat: vorrat, saat: saat))));
      final andere = [for (final g in b.gaeste) Tischgast<Maulwurftisch>(g.runde, RundenKapitel.maulwurf, () => Maulwurftisch(vorrat.fassung, vorrat.orte.length))];
      await s.bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.maulwurf), 'alle wissen, wohin');
      for (final g in andere) {
        g.setzDich();
      }
      await s.bis(() => s.tisch.sitze.length == zahl, 'alle sitzen');
      await bild('aufstellung');
      await s.tippe('maul-los');
      await s.bis(() => andere.every((g) => g.tisch.laeuft) && s.tisch.laeuft, 'es geht los');
      while (s.tisch.laeuft) {
        final nr = s.tisch.schritt, phase = s.tisch.phase;
        if (s.tisch.fehlen.contains(s.tisch.platz(b.ben.ich))) await s.meinZug();
        if (s.tisch.schritt == nr) {
          await s.warte(4);
          await bild('wartet_${phase.name}');
        }
        for (final g in andere) {
          if (zugVon(g.tisch, g.id, w, lust: s.lust) case final was? when phase != Maulwurfphase.jagd || s.tisch.graeber.first == g.platz) g.folge.bestehe(was);
        }
        await s.bis(() => s.tisch.schritt > nr && andere.every((g) => g.tisch.schritt == s.tisch.schritt), 'weiter nach $phase');
      }
      await s.warte(60, 120);
      await bild('ende');
      await rolle();
      await t.pumpWidget(const SizedBox());
      await t.runAsync(b.schliessen);
    } else {
      await t.pumpWidget(app(MaulwurfSeite(zurueck: '/', leute: alibi, vorrat: vorrat, saat: saat)));
      await s.warte(5);
      await bild('start');
      await s.tippe('maul-los');
      await s.spiele();
      await bild('ende');
      await rolle();
      await s.tippe('maul-teilen');
      await s.warte(6);
      await bild('teilen');
      await t.pumpWidget(const SizedBox());
    }
  });
}
