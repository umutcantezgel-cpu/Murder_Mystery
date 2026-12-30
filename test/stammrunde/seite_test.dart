// „Die Stammrunde“ über echte Tipper: sich setzen, ein Spiel eintragen, feiern, blättern.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/kasse/karte.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/maulwurf/vorrat.dart' show Grossetafel;
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stammrunde/buch.dart';
import 'package:mordakte/stammrunde/feier.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stammrunde/seite.dart';
import 'package:mordakte/stammrunde/stand.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../maulwurf/maulwurf_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'stamm_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  setUp(() => rundenuhr = () => DateTime(2026, 3, 4, 20, 30));
  tearDown(() {
    rundenuhr = DateTime.now;
    rootBundle.clear();
  });
  final tafel = Grossetafel(vorratVonPlatte('de').alibi, maulwurfvorrat('de')), vorrat = stammvorrat();
  Finder k(String key) => find.byKey(ValueKey(key));

  Future<GoRouter> zeige(WidgetTester t, MetaStore meta, {Size groesse = const Size(360, 640), String ort = Routes.stammrunde}) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final weg = GoRouter(
      initialLocation: ort,
      routes: [
        GoRoute(path: Routes.stammrunde, builder: (_, s) => StammrundeSeite(key: ValueKey(s.uri.toString()), zurueck: '/', spiel: s.uri.queryParameters['spiel'], tafel: tafel, vorrat: vorrat, saat: 5)),
        GoRoute(path: '/spiel', builder: (_, _) => const Scaffold(body: Column(children: [Pokalzeile()]))),
        GoRoute(path: '/:rest(.*)', builder: (_, _) => const Scaffold(body: Text('anderswo'))),
      ],
    );
    addTearDown(weg.dispose);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 400));
    return weg;
  }

  Future<void> tippe(WidgetTester t, String key) async {
    expect(k(key), findsWidgets, reason: key);
    await t.ensureVisible(k(key).first);
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(k(key).first);
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(t.takeException(), isNull, reason: key);
  }

  for (final (name, groesse) in const [('Handy', Size(360, 640)), ('PC', Size(1280, 720))]) {
    testWidgets('Der erste Abend: hinsetzen, Halma eintragen, Rede halten, nachlesen ($name)', (t) async {
      final meta = MetaStore.memory();
      final weg = await zeige(t, meta, groesse: groesse);
      expect(k('stamm-was'), findsNothing);
      await tippe(t, 'stamm-wer');
      await t.enterText(find.byType(TextField).first, 'Mia');
      await tippe(t, 'stamm-sitzen');
      final da = meta.stammrunde.heute(rundentag);
      expect((da.length, da.first.name), (4, 'Mia'), reason: 'zum Anfang stehen vier Stühle da');
      for (var i = 0; i < 20 && find.byType(Einlasskarte).evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(Einlasskarte), findsWidgets);
      await tippe(t, 'stamm-zurueck');

      await tippe(t, 'stamm-fremd');
      await t.enterText(k('stamm-fremdname'), 'Halma');
      await tippe(t, 'stamm-sieg-mia');
      await tippe(t, 'stamm-eintragen');
      final r = meta.stammrunde.runden.single;
      expect((r.spiel, r.titel, r.tag, meta.stammrunde.lauf.halter), (Spielrunde.fremd, 'Halma', '2026-03-04', 'mia'));
      await t.pump(const Duration(seconds: 2));
      await tippe(t, 'stamm-rede');
      expect(find.byType(Redezettel), findsOneWidget);
      await tippe(t, 'stamm-rede-fertig');
      for (var i = 0; i < 9; i++) {
        await t.tap(k('stamm-klatschen'));
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.pump(const Duration(seconds: 7));
      expect(meta.stammrunde.runden.single.beifall, 1);
      await tippe(t, 'stamm-weiter');
      // Der erste Abend bringt gleich etwas ins Zimmer.
      expect(meta.stammrunde.lauf.geschafft.keys, containsAll([Vorhaben.anfang, Vorhaben.fremd]));
      await tippe(t, 'stamm-weiter');
      expect(k('stamm-zimmer'), findsOneWidget);

      await tippe(t, 'stamm-buch');
      expect(find.byType(Buchblatt), findsOneWidget);
      expect(find.textContaining('Halma', findRichText: true), findsWidgets);
      await tippe(t, 'stamm-zurueck');
      for (final wo in ['pokal', 'vorhaben', 'leute']) {
        await tippe(t, 'stamm-$wo');
        await tippe(t, 'stamm-zurueck');
      }
      await tippe(t, 'stamm-schluss');
      expect((meta.stammrunde.heute(rundentag).length, k('stamm-was').evaluate().length), (0, 0));

      // Beim nächsten Besuch wird nicht noch einmal gefeiert.
      weg.go('/anderswo');
      await t.pump(const Duration(milliseconds: 500));
      weg.go(Routes.stammrunde);
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
      expect(k('stamm-zimmer'), findsOneWidget);
      // Die Musik kommt erst wieder hoch, wenn der Schriftführer ausgeredet hat.
      await t.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('Nach einem Spiel führt die Zeile am Ende ins Zimmer, und dort geht der Pokal über den Tisch', (t) async {
    final meta = MetaStore.memory();
    const a = (name: 'Mia', look: LookDef()), b = (name: 'Ben', look: LookDef());
    final weg = await zeige(t, meta, ort: '/spiel');
    expect(k('zur-stammrunde'), findsNothing);
    meldeRunde(meta, spiel: 'alibi', leute: [a, b], sieger: [0]);
    meldeRunde(meta, spiel: 'geruecht', leute: [b, a], sieger: [0]);
    await t.pump(const Duration(milliseconds: 100));
    await tippe(t, 'zur-stammrunde');
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(milliseconds: 400));
    expect((k('stamm-rede').evaluate().length, meta.stammrunde.lauf.halter, meta.stammrunde.gefeiert), (1, 'ben', 2));
    await t.pump(const Duration(seconds: 2));
    // Wer nicht reden mag, muss nicht.
    await tippe(t, 'stamm-weiter');
    expect(meta.stammrunde.runden.last.beifall, isNull);
    weg.go('/anderswo');
    await t.pump(const Duration(milliseconds: 500));
  });

  testWidgets('Von „Gesucht!“ kommt man direkt zur Frage, wer gewonnen hat', (t) async {
    final meta = MetaStore.memory();
    await zeige(t, meta, ort: '${Routes.stammrunde}?spiel=gesucht');
    // Es sitzt noch niemand da: erst hinsetzen.
    await tippe(t, 'stamm-sitzen');
    expect(k('stamm-fremdname'), findsNothing, reason: 'das Spiel steht schon fest');
    for (final m in meta.stammrunde.heute(rundentag)) {
      await tippe(t, 'stamm-sieg-${m.id}');
    }
    await tippe(t, 'stamm-eintragen');
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.titel, meta.stammrunde.runden.single.sieger.length), ('gesucht', null, 4));
    await t.pump(const Duration(seconds: 2));
  });
}
