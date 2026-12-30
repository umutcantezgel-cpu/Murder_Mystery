// Bildwerkstatt: „Die Generalprobe“, ihre Mäuse und das Käseblatt. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test --no-pub tool/bild/generalprobe_test.dart   →  build/bild/probe_<was>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/generalprobe/maeuse.dart';
import 'package:mordakte/generalprobe/probe.dart';
import 'package:mordakte/generalprobe/probe_seite.dart';
import 'package:mordakte/generalprobe/saal.dart';
import 'package:mordakte/generalprobe/vorrat.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../../test/bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../../test/generalprobe/hilfe.dart';
import '../../test/party_widgets/hilfe.dart';

final _rahmen = GlobalKey();

class _Tafel extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    c.drawRect(Offset.zero & s, Paint()..color = const Color(0xFF3A1B31));
    for (final (i, h) in Mausding.values.indexed) {
      final m = Offset(90 + (i % 6) * 170, 210 + (i ~/ 6) * 220);
      maleSitz(c, m + const Offset(0, 6), 160);
      maleMaus(c, m, 160, hat: h, klatscht: i.isEven ? 1 : 0);
    }
    for (var i = 0; i < 6; i++) {
      final m = Offset(90 + i * 170, 640);
      maleSitz(c, m + const Offset(0, 6), 160);
      if (i < 5) maleMaus(c, m, 160, fell: i, klatscht: i / 4, schlaeft: i == 3);
    }
    for (var i = 0; i < 20; i++) {
      final m = Offset(30 + i * 50, 720);
      maleSitz(c, m + const Offset(0, 2), 44);
      maleMaus(c, m, 42, fell: i, klatscht: i.isEven ? 1 : 0, schlaeft: i % 5 == 3);
    }
  }

  @override
  bool shouldRepaint(_Tafel alt) => false;
}

void main() {
  setUpAll(echteSchriften);

  Future<void> bild(WidgetTester t, String was) => t.runAsync(() async {
    final b = await (_rahmen.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1.5);
    final png = await b.toByteData(format: ui.ImageByteFormat.png);
    File('build/bild/probe_$was.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
    b.dispose();
  });

  testWidgets('Alle Mäuse', (t) async {
    t.view.physicalSize = const Size(1040, 740);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: _rahmen, child: CustomPaint(painter: _Tafel(), child: const SizedBox.expand())));
    await bild(t, 'maeuse');
  });

  testWidgets('Der Saal, halb voll und voll', (t) async {
    t.view.physicalSize = const Size(1000, 660);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final (n, stamm) in [(14, 1), (39, 5), (60, 12)]) {
      await t.pumpWidget(MaterialApp(home: RepaintBoundary(key: _rahmen, child: Center(child: Saalbild(key: ValueKey(n), maeuse: n, saat: n, stamm: Mausding.values.take(stamm).toList())))));
      await t.pump(const Duration(milliseconds: 200));
      await bild(t, 'saal_$n');
      await t.pump(const Duration(seconds: 7));
    }
  });

  // SPRACHE=en, GERAET=klein|handy|pc, NUR=zettel (ohne zu spielen)
  final welt = Platform.environment, spr = welt['SPRACHE'] ?? 'de', geraet = welt['GERAET'] ?? 'handy';
  testWidgets('Eine ganze Probe', (t) async {
    // Weiche Schatten wie auf einem Gerät. Am Ende muss es wieder sein wie vorher.
    debugDisableShadows = false;
    final groesse = switch (geraet) { 'klein' => const Size(320, 568), 'pc' => const Size(1440, 810), _ => const Size(390, 844) };
    t.view.physicalSize = groesse * 1.5;
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    sprache.value = spr;
    final meta = MetaStore.memory()..name = 'Ben', v = Probenvorrat.ausText(File('content/generalprobe/vorrat.json').readAsStringSync(), spr);
    // Schon ein paar Proben hinter sich, gleich kommt jemand Neues.
    meta.bunterabend.merkeProbe(Probe(Probenplan.frei(3, 1), const [90, 80, 60, 100, 40, 70]));
    meta.bunterabend.merkeProbe(Probe(Probenplan.frei(5, 1), const [100, 90, 90, 100, 90, 60]));
    final weg = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => GeneralprobeSeite(zurueck: '/', vorrat: v, abend: vorratVonPlatte(spr)))]);
    await t.pumpWidget(RepaintBoundary(
      key: _rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: Locale(spr), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
      ),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 1));
    var n = 0;
    Future<void> seiten(String was, {int hoechstens = 5}) async {
      await bild(t, '${geraet}_${spr}_${'${n++}'.padLeft(2, '0')}_$was');
      final rollt = find.byType(Scrollable).evaluate().map((e) => (e as StatefulElement).state as ScrollableState).where((s) => s.position.axis == Axis.vertical && s.position.maxScrollExtent > 20).firstOrNull;
      if (rollt == null) return;
      for (var i = 1; i < hoechstens && rollt.position.pixels < rollt.position.maxScrollExtent - 1; i++) {
        rollt.position.jumpTo((rollt.position.pixels + rollt.position.viewportDimension * 0.85).clamp(0, rollt.position.maxScrollExtent));
        await t.pump(const Duration(milliseconds: 200));
        await bild(t, '${geraet}_${spr}_${'${n++}'.padLeft(2, '0')}_$was');
      }
    }

    await tippe(t, 'probe-gast-opernglas'.replaceAll('opernglas', v.gaeste[1].id));
    final seite = t.state<GeneralprobeSeiteState>(find.byType(GeneralprobeSeite));
    Scrollable.of(t.element(find.byType(Probenzettel))).position.jumpTo(0);
    await t.pump(const Duration(milliseconds: 400));
    await seiten('zettel');
    if (welt['NUR'] == 'zettel') {
      debugDisableShadows = true;
      return;
    }
    seite.beginne(Probenplan.frei(int.parse(welt['SAAT'] ?? '11'), 1));
    await t.pump(const Duration(seconds: 1));
    final plan = seite.probe!.plan;
    for (final (i, art) in plan.nummern.indexed) {
      if (i < 2) await seiten('ansage_${art.name}', hoechstens: 1);
      await tippe(t, 'probe-auf');
      await spieleNummer(t, art, plan.saatFuer(i), schlecht: i == 2);
      await bild(t, '${geraet}_${spr}_${'${n++}'.padLeft(2, '0')}_gleich_${art.name}');
      await t.pump(const Duration(milliseconds: 1200));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await t.pump(const Duration(milliseconds: 600));
      await seiten('danach_${art.name}');
      await t.pump(const Duration(seconds: 5));
      await tippe(t, 'probe-weiter');
    }
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(milliseconds: 200));
    await seiten('schluss', hoechstens: 8);
    await t.pump(const Duration(seconds: 7));
    debugDisableShadows = true;
  });

  testWidgets('Alle Übungen der Reihe nach, nur das Ergebnis', (t) async {
    t.view.physicalSize = const Size(390, 844) * 1.5;
    t.view.devicePixelRatio = 1.5;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben', v = Probenvorrat.ausText(File('content/generalprobe/vorrat.json').readAsStringSync(), 'de');
    final weg = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => GeneralprobeSeite(zurueck: '/', vorrat: v, abend: vorratVonPlatte('de')))]);
    await t.pumpWidget(RepaintBoundary(key: _rahmen, child: ChangeNotifierProvider.value(value: meta, child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg))));
    await t.pump(const Duration(seconds: 1));
    final seite = t.state<GeneralprobeSeiteState>(find.byType(GeneralprobeSeite));
    for (final Nummernart art in probenNummern) {
      seite.beginne(Probenplan.uebung(art, 77, 2));
      await t.pump();
      await spieleNummer(t, art, seite.probe!.plan.saatFuer(0));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 600));
      }
      await bild(t, 'uebung_${art.name}');
      await tippe(t, 'probe-zurueck');
      await t.pump(const Duration(seconds: 6));
    }
  });
}
