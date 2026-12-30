// „Die Generalprobe“: der Zettel für jeden Tag, die Kritik im Käseblatt, und eine ganze Probe mit echten Fingern.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/generalprobe/maeuse.dart';
import 'package:mordakte/generalprobe/probe.dart';
import 'package:mordakte/generalprobe/probe_seite.dart';
import 'package:mordakte/generalprobe/saal.dart';
import 'package:mordakte/generalprobe/vorrat.dart';
import 'package:mordakte/kalender/tagewerk.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';

import '../bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../party_widgets/hilfe.dart';
import 'hilfe.dart';

Probenvorrat probenvorrat(String sprache) => Probenvorrat.ausText(File('content/generalprobe/vorrat.json').readAsStringSync(), sprache);

void main() {
  setUpAll(echteSchriften);

  test('Jeder Tag hat sechs verschiedene Nummern, und alle acht kommen vor', () {
    final gesehen = <Nummernart>{}, zettel = <String>{};
    for (var i = 0; i < 400; i++) {
      final tag = Nachtkalender.schreibe(DateTime(2026, 12, 30 + i)), p = Probenplan.fuerTag(tag);
      expect(p.nummern.toSet().length, Probenplan.nummernzahl);
      expect(p.nummern, Probenplan.fuerTag(tag).nummern);
      expect({for (var n = 0; n < 6; n++) p.saatFuer(n)}.length, 6);
      gesehen.addAll(p.nummern);
      zettel.add(p.nummern.map((n) => n.name).join());
    }
    expect(gesehen, probenNummern.toSet());
    expect(zettel.length, greaterThan(300));
    // Für alle dasselbe, auf jedem Gerät und in jeder Fassung.
    expect(Probenplan.fuerTag('2026-12-31').nummern.map((n) => n.name).join(' '), 'fehlt glas teilen zwoelf applaus tat');
  });

  test('Wer es kann, bekommt zehn Mäuse, wer danebenliegt, keine', () {
    int wert(Nummernart a, int x) => Probe.maeuseFuer(Probe.bewerte(a, x, 7));
    final n = Glas(7).zahl;
    expect([wert(Nummernart.glas, n), wert(Nummernart.glas, (n * 1.3).round()), wert(Nummernart.glas, n * 3)], [10, inInclusiveRange(4, 6), 0]);
    expect([wert(Nummernart.zwoelf, -60), wert(Nummernart.zwoelf, 700), wert(Nummernart.zwoelf, -4000)], [10, inInclusiveRange(5, 7), 0]);
    expect([wert(Nummernart.tat, 2200), wert(Nummernart.tat, 20000)], [10, 0]);
    final t = Torte(7);
    expect(wert(Nummernart.teilen, t.packe((winkel: 0.3, stelle: 0.71))), 0);
    expect([wert(Nummernart.fehlt, 2500), wert(Nummernart.fehlt, 30000)], [10, 0]);
    expect(wert(Nummernart.monokel, Monokel.miss([for (var i = 0; i <= 90; i++) (x: math.cos(i * 0.07) / 2, y: math.sin(i * 0.07) / 2)]).rund!.antwort), 10, reason: 'ein Kreis');
    expect([wert(Nummernart.applaus, 20), wert(Nummernart.applaus, 400)], [10, 0]);
    for (final a in probenNummern) {
      for (final x in [-99999, -1, 0, 1, 5000, 999999]) {
        if (a == Nummernart.monokel || a == Nummernart.teilen || a == Nummernart.butler) continue;
        expect(Probe.bewerte(a, x, 7), inInclusiveRange(0, 100));
      }
    }
  });

  test('Das Käseblatt bespricht jede Probe, und jede Stammmaus kommt einmal', () {
    for (final sprache in ['de', 'en']) {
      final v = probenvorrat(sprache), titel = <String>{};
      expect({for (final g in v.gaeste) g.hat}, Mausding.values.toSet());
      expect([for (final g in v.gaeste) g.ab], [for (final g in v.gaeste) g.ab]..sort());
      for (var saat = 0; saat < 300; saat++) {
        final plan = saat % 9 == 0 ? Probenplan.uebung(probenNummern[saat % 8], saat, 1) : Probenplan.frei(saat, 1);
        final p = Probe(plan, [for (var i = 0; i < plan.nummern.length; i++) (saat * 7 + i * 13) % 101]), k = v.kritik(p);
        expect((p.fertig, k.saetze.length), (true, plan.uebung ? 3 : 4));
        expect(v.kritik(p), isNot(same(k)));
        expect(v.kritik(p).titel, k.titel);
        titel.add(k.titel);
      }
      expect(titel.length, greaterThan(12));
      expect(v.naechster(0)!.ab, 40);
      expect(v.naechster(99999), isNull);
    }
  });

  testWidgets('Das Programm von heute, von der Ansage bis zum Käseblatt', (t) async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben', l = await L.delegate.load(const Locale('de')), tag = Nachtkalender.schreibe(Nachtkalender.heute);
    expect(Tagewerk.heute(l, meta).any((w) => w.id == 'probe'), isFalse, reason: 'erst, wenn man die Probe kennt');
    final weg = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => GeneralprobeSeite(zurueck: '/', vorrat: probenvorrat('de'), abend: vorratVonPlatte('de')))]);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await t.pump(const Duration(seconds: 1));
    final seite = t.state<GeneralprobeSeiteState>(find.byType(GeneralprobeSeite)), plan = Probenplan.fuerTag(tag);
    await tippe(t, 'probe-gast-broesel');
    expect(find.text('Tante Brösel'), findsNothing, reason: 'sie kommt erst noch');
    await tippe(t, 'probe-los');
    for (final (i, art) in plan.nummern.indexed) {
      expect(seite.probe!.art, art);
      if (i == 1) {
        // Zwischendurch zum Programm und wieder zurück: nichts ist verloren.
        await t.binding.handlePopRoute();
        await t.pump(const Duration(milliseconds: 600));
        await tippe(t, 'probe-weiter');
      }
      await tippe(t, 'probe-auf');
      await spieleNummer(t, art, plan.saatFuer(i), schlecht: i == 2);
      await t.pump(const Duration(milliseconds: 1200));
      expect(t.takeException(), isNull, reason: art.name);
      expect(seite.probe!.beifall.keys.last, art);
      expect(find.byType(Mausreihe), findsOneWidget, reason: art.name);
      await t.pump(const Duration(seconds: 6));
      await tippe(t, 'probe-weiter');
    }
    final p = seite.probe!;
    // Beim Glas rät der Test immer die Mitte.
    for (final MapEntry(key: art, value: b) in p.beifall.entries) {
      if (art != Nummernart.glas && art != plan.nummern[2]) expect(Probe.maeuseFuer(b), greaterThanOrEqualTo(8), reason: art.name);
    }
    expect(find.byType(Saalbild), findsOneWidget);
    expect(find.text('${p.maeuse} von 60 Mäusen'), findsWidgets);
    expect((meta.bunterabend.proben, meta.bunterabend.maeuse), (1, p.maeuse));
    expect(meta.bunterabend.probentag(tag), p.beifall.values.toList());
    expect(find.byKey(const ValueKey('probe-gastkarte-broesel')), p.maeuse >= 40 ? findsOneWidget : findsNothing);
    expect(Tagewerk.heute(l, meta).firstWhere((w) => w.id == 'probe').fertig, isTrue);
    await t.pump(const Duration(seconds: 7));

    // Das Programm von heute ist gespielt. Eine Übung zählt nur für den besten Beifall.
    await tippe(t, 'probe-zurueck');
    expect(find.byKey(const ValueKey('probe-los')), findsNothing);
    final fehlt = probenNummern.firstWhere((n) => !plan.nummern.contains(n));
    expect(meta.bunterabend.bester(fehlt), isNull);
    await tippe(t, 'probe-uebe-${fehlt.name}');
    await spieleNummer(t, fehlt, seite.probe!.plan.saatFuer(0));
    await t.pump(const Duration(milliseconds: 1200));
    expect(meta.bunterabend.proben, 1);
    expect(meta.bunterabend.bester(fehlt), isNotNull);
    await tippe(t, 'probe-zurueck');
    expect(find.byKey(const ValueKey('probe-zettel')), findsOneWidget);
    await t.pump(const Duration(seconds: 6));
  });
}
