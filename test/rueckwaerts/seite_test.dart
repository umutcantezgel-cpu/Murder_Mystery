// „Einbruch rückwärts“ über die Oberfläche: alle zwölf Nächte allein mit Oma, unterbrochen, geübt, und zu zweit und zu dritt an eigenen Geräten.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/rueckwaerts/aufgabe.dart';
import 'package:mordakte/rueckwaerts/nacht.dart';
import 'package:mordakte/rueckwaerts/rueckwaerts_seite.dart';
import 'package:mordakte/rueckwaerts/runde_seite.dart';
import 'package:mordakte/rueckwaerts/vorrat.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'mitspieler.dart';

void main() {
  setUpAll(echteSchriften);
  final vorrat = nachtvorrat();

  void buehne(WidgetTester t, [Size groesse = const Size(360, 640)]) {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget app(MetaStore meta, {Widget? seite, GoRouter? weg}) => ChangeNotifierProvider.value(
    value: meta,
    child: weg != null
        ? MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg)
        : MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
  );

  Widget spiel({Key? key, int saat = 8, DateTime? tag}) => RueckwaertsSeite(key: key, zurueck: '/', vorrat: vorrat, saat: saat, tag: tag);

  for (final (von, bis) in const [(0, 4), (4, 8), (8, 12)]) {
    testWidgets('Nacht ${von + 1} bis $bis allein mit Oma am Funkgerät', (t) async {
      buehne(t, von == 4 ? const Size(1280, 800) : const Size(360, 640));
      final meta = MetaStore.memory(), s = Nachtspieler(t);
      for (var i = 0; i < von; i++) {
        final p = vorrat.nacht(i, 1);
        meta.rueckwaerts.merke(Nachttisch(vorrat.gespraech)
          ..wende((von: 'a', was: const ['sitz', ['a', 'A'], [Nachttisch.oma, 'Oma']]))
          ..wende((von: 'a', was: ['los', p.kennung, p.saat, Nachtvorrat.fassung, p.stationen])));
      }
      await t.pumpWidget(app(meta, seite: spiel()));
      await s.tippe('einbruch-nacht');
      for (var i = von; i < bis; i++) {
        expect(s.nacht.plan.kennung, 'n$i');
        await s.durch();
        expect(meta.rueckwaerts.sterneFuer(i), s.nacht.sterne);
        expect(meta.rueckwaerts.angefangen, isNull);
        if (i + 1 < bis) await s.tippe('nacht-naechste');
      }
      expect(meta.rueckwaerts.geschafft, bis);
      if (bis == 12) {
        await s.tippe('nacht-album');
        await s.tippe('einbruch-foto-3');
        await s.tippe('einbruch-foto-weiter');
        expect(s.zeigt('einbruch-foto-seite-4'), isTrue);
      }
      debugPrint('${s.dauer.length} Zimmer, ${s.dauer.fold(0.0, (a, d) => a + d.$2) ~/ 60} Minuten, ${s.geweckt} Mal geweckt');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1)); // Oma verstummt, die Musik kommt wieder hoch
    });
  }

  testWidgets('Mitten in der Nacht unterbrochen: Es geht vor derselben Tür weiter', (t) async {
    buehne(t);
    final meta = MetaStore.memory(), s = Nachtspieler(t);
    await t.pumpWidget(app(meta, seite: spiel()));
    await s.tippe('einbruch-nacht');
    await s.tippe('nacht-bereit-vorher');
    await s.zimmer();
    await s.zimmer();
    final plan = s.nacht.plan;
    await t.pumpWidget(app(meta, seite: spiel(key: UniqueKey(), saat: 99)));
    await s.tippe('einbruch-mitten');
    expect((s.nacht.plan.saat, s.nacht.station, s.nacht.phase), (plan.saat, 2, Nachtphase.karte));
    await s.durch();
    expect(meta.rueckwaerts.geschafft, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1)); // Oma verstummt, die Musik kommt wieder hoch
  });

  testWidgets('Omas Keller, der Auftrag des Tages und irgendein Haus', (t) async {
    buehne(t, const Size(844, 390));
    final meta = MetaStore.memory(), s = Nachtspieler(t);
    await t.pumpWidget(app(meta, seite: spiel()));
    await s.tippe('einbruch-keller');
    for (final a in Art.values) {
      await s.tippe('einbruch-uebe-${a.name}');
      await s.durch();
      await s.tippe('nacht-keller');
    }
    expect(meta.rueckwaerts.arten, Art.values.length);
    expect(meta.rueckwaerts.geschafft, 0);
    await t.pumpWidget(app(meta, seite: spiel(key: UniqueKey(), tag: DateTime(2026, 12, 30))));
    await s.warte();
    await s.durch();
    expect(meta.rueckwaerts.tag('2026-12-30'), isNotNull);
    await s.tippe('nacht-nochmal');
    await s.durch();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1)); // Oma verstummt, die Musik kommt wieder hoch
  });

  for (final gaeste in [1, 2]) {
    testWidgets('Zu ${gaeste == 1 ? 'zweit' : 'dritt'} an eigenen Geräten', (t) async {
      buehne(t);
      final meta = MetaStore.memory()..name = 'Ben';
      final b = (await t.runAsync(() => Bankrunde.starten(gaeste: [('Mira', const LookDef()), ('Ole', const LookDef())].take(gaeste).toList())))!;
      final andere = [for (final g in b.gaeste) Nachtgast(g.runde, vorrat)];
      final weg = GoRouter(initialLocation: '/treffen', routes: [
        GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.rueckwaerts)),
        GoRoute(path: '/tisch', builder: (_, _) => NachtrundeSeite(vorrat: vorrat)),
      ]);
      b.ben.beiKapitel = (_) => weg.go('/tisch');
      await t.pumpWidget(app(meta, weg: weg));
      final s = Nachtspieler(t, netz: true, nebenher: (dt) {
        for (final a in andere) {
          a.vergeht(dt);
        }
      });
      await s.tippe('ins-fremde-haus');
      await s.bis(() => andere.every((g) => g.runde.kapitel?.id == RundenKapitel.rueckwaerts), 'alle wissen, wohin');
      for (final a in andere) {
        a.setzDich();
      }
      await s.bis(() => t.state<NachtrundeState>(find.byType(Nachtrunde)).tisch.sitze.length == gaeste + 1, 'alle sitzen');
      await s.tippe('nacht-start');
      await s.bis(() => andere.every((a) => a.tisch.laeuft), 'es geht los');
      for (var halt = 0; halt < 40 && s.nacht.phase != Nachtphase.morgen; halt++) {
        for (final a in andere) {
          a.vergeht(0);
        }
        await s.warte(2);
        if (s.nacht.fehlen.contains(s.spiel.widget.platz)) {
          await s.tippe('nacht-bereit-${s.nacht.phase.name}');
        }
        if (s.nacht.phase == Nachtphase.spiel || s.spiel.schicht != null) await s.zimmer();
      }
      expect(s.nacht.phase, Nachtphase.morgen);
      await s.warte(5);
      expect(meta.rueckwaerts.geschafft, 1);
      expect(meta.rueckwaerts.zuZweit, 1);
      expect(meta.stammrunde.runden.single.spiel, RundenKapitel.rueckwaerts);
      debugPrint('Zu ${gaeste + 1}: ${s.dauer}, ${s.geweckt} Mal geweckt');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1)); // Oma verstummt, die Musik kommt wieder hoch
      await t.runAsync(b.schliessen);
    });
  }
}
