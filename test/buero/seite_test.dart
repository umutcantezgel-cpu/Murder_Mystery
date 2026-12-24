// Dein Büro auf seiner Seite: Besuch klopft, man redet, es steht im Gästebuch, und beim Einrichten geht ein Wunsch in Erfüllung.
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/buero/buch.dart';
import 'package:mordakte/buero/einrichten.dart';
import 'package:mordakte/buero/seite.dart';
import 'package:mordakte/buero/stand.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show Pt, Tuning;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../tool/ermittlung/tasten.dart';
import '../party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  Future<MetaStore> oeffne(WidgetTester t, {bool eingezogen = true, Size groesse = const Size(1280, 720)}) async {
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    final meta = (await t.runAsync(MetaStore.load))!;
    if (eingezogen) meta.schliesseErmittlung(BueroSeite.ab, sterne: 3, minuten: 20);
    final router = GoRouter(
      initialLocation: '/buero',
      routes: [
        GoRoute(path: '/buero', builder: (_, _) => BueroSeite(jetzt: DateTime(2026, 5, 4, 11))),
        GoRoute(path: Routes.ermittlung, builder: (_, s) => Text('${s.pathParameters['akte']}_${s.pathParameters['nr']}')),
      ],
    );
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp.router(
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          theme: buildMordakteTheme(),
          builder: (_, kind) => Tastatur(zurueck: router.routerDelegate.popRoute, child: kind!),
          routerConfig: router,
        ),
      ),
    );
    return meta;
  }

  Future<void> warte(WidgetTester t, bool Function() bis) async {
    for (var i = 0; i < 200 && !bis(); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(bis(), isTrue);
  }

  Future<void> ende(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  }

  testWidgets('Herr Kubin klopft, bekommt eine Antwort und steht danach im Gästebuch', (t) async {
    final meta = await oeffne(t);
    final BueroSeiteState seite = t.state(find.byType(BueroSeite));
    await warte(t, () => seite.karte != null);
    await warte(t, () => find.textContaining('Es klopft').evaluate().isNotEmpty);
    expect(seite.karte!.anwesend, contains('kubin'));

    seite.karte!.onPerson('kubin');
    await t.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 12 && find.byKey(const ValueKey('antwort-1')).evaluate().isEmpty; i++) {
      await t.tap(find.byKey(const ValueKey('gespraech-weiter')));
      await t.pump(const Duration(milliseconds: 300));
    }
    // Eine Frage lässt sich nicht wegdrücken.
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const ValueKey('antwort-1')));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(const ValueKey('gespraech-weiter')));
    await t.pump(const Duration(milliseconds: 300));
    expect(seite.blatt, Bueroblatt.keines);
    expect((meta.buero['besucht']! as Map), {'einzug': 1});

    seite.auf(Bueroblatt.buch);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(Gaestebuch), findsOneWidget);
    expect(find.textContaining('wie Torten'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(Gaestebuch), findsNothing);
    await ende(t);
  });

  testWidgets('Einrichten am Controller: X in die Schublade, A stellt hin, das Kreuz rückt, X räumt weg', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    Eingabe.pad.value = true;
    addTearDown(() {
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    await oeffne(t);
    final BueroSeiteState seite = t.state(find.byType(BueroSeite));
    await warte(t, () => seite.karte != null);
    await t.pump(const Duration(seconds: 1));
    await taste(t, LogicalKeyboardKey.keyL);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(EinrichtenSeite), findsOneWidget);
    expect(primaryFocus!.debugLabel, 'Einrichten');
    final b = seite.leben!.buero;

    // Ein Sessel, eine Lampe, was auch immer schon zu haben ist: aus der Schublade ins Zimmer.
    await taste(t, LogicalKeyboardKey.keyL);
    expect(primaryFocus!.debugLabel, isNot('Einrichten'));
    final neu = b.katalog.alle.values.firstWhere((m) => find.byKey(ValueKey('moebel-${m.id}')).evaluate().isNotEmpty && b.zuHaben(m) && b.stehenVon(m) == 0 && !m.teppich);
    expect(await geheZu(t, find.byKey(ValueKey('moebel-${neu.id}'))), isTrue);
    await taste(t, LogicalKeyboardKey.enter);
    expect(b.stehenVon(neu), 1);
    expect(primaryFocus!.debugLabel, 'Einrichten');

    // Nehmen, ein Stück weiter wieder abstellen.
    Pt ort() => b.steht.firstWhere((s) => s.moebel.id == neu.id).ort;
    final vorher = ort();
    await taste(t, LogicalKeyboardKey.enter);
    for (final k in [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowUp]) {
      await taste(t, k);
      await taste(t, LogicalKeyboardKey.enter);
      if (ort() != vorher) break;
    }
    expect(ort(), isNot(vorher));

    // Mit X zu seinem Blatt, B zurück, noch einmal X und wegräumen.
    await taste(t, LogicalKeyboardKey.keyL);
    await taste(t, LogicalKeyboardKey.escape);
    expect(primaryFocus!.debugLabel, 'Einrichten');
    expect(find.byType(EinrichtenSeite), findsOneWidget);
    await taste(t, LogicalKeyboardKey.keyL);
    expect(await geheZu(t, find.byKey(const ValueKey('weg'))), isTrue);
    await taste(t, LogicalKeyboardKey.enter);
    expect(b.stehenVon(neu), 0);
    expect(primaryFocus!.debugLabel, 'Einrichten');

    // B im Zimmer ist fertig.
    await taste(t, LogicalKeyboardKey.escape);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(EinrichtenSeite), findsNothing);
    await ende(t);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Eine Lampe neben Marlies’ Schreibtisch: Sie bedankt sich und zahlt mit Sternen', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await oeffne(t);
    final BueroSeiteState seite = t.state(find.byType(BueroSeite));
    await warte(t, () => seite.karte != null);
    final b = seite.leben!.buero, tisch = b.steht.firstWhere((s) => s.moebel.id == 'marlies_schreibtisch'), lampe = b.katalog['stehlampe']!;
    await t.pump(const Duration(seconds: 1));
    await t.sendKeyEvent(LogicalKeyboardKey.keyC);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(EinrichtenSeite), findsOneWidget);
    final (x, y) = b.plan.platzFuer(lampe, b.steht, x: tisch.x, y: tisch.y)!;
    expect(b.stelle(lampe, x, y), isTrue);
    final vorher = b.uebrig;
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const ValueKey('fertig')));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Jetzt sehe ich, was ich geschrieben habe'), findsOneWidget);
    expect(b.uebrig, vorher + Buero.wunschlohn);
    debugDefaultTargetPlatformOverride = null;
    await ende(t);
  });

  testWidgets('Hinsetzen und wieder aufstehen', (t) async {
    await oeffne(t);
    final BueroSeiteState seite = t.state(find.byType(BueroSeite));
    await warte(t, () => seite.karte != null);
    final k = seite.karte!, sessel = seite.leben!.buero.steht.firstWhere((s) => s.moebel.id == 'dein_stuhl');
    expect(k.dingAktion(sessel.x, sessel.y)!.aktion, 'Hinsetzen');
    k.onStueck(sessel);
    await t.pump(const Duration(milliseconds: 400));
    expect(k.sitztAuf(sessel), isTrue);
    expect(seite.blatt, Bueroblatt.ansehen);
    seite.auf(Bueroblatt.keines);
    await t.pump(const Duration(milliseconds: 400));
    expect(k.dingAktion(sessel.x, sessel.y)!.aktion, 'Aufstehen');
    k.onStueck(sessel);
    expect(k.sitztAuf(sessel), isFalse);
    expect(k.raster.canStand(k.wo.$1, k.wo.$2, Tuning.playerRadius), isTrue);
    await ende(t);
  });

  testWidgets('Vor dem ersten Kapitel ist zu, und der Knopf führt hin', (t) async {
    await oeffne(t, eingezogen: false, groesse: const Size(390, 844));
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining('Öffnet, wenn'), findsOneWidget);
    await t.tap(find.byType(MKnopf).first);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text(BueroSeite.ab), findsOneWidget);
    await ende(t);
  });
}
