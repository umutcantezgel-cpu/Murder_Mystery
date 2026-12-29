// Der Weg durch einen Nachteinsatz mit der echten Oberfläche: Auftrag, Haus,
// Meldungen, Entscheidung, Ergebnis. Mit Fingern und mit Tasten.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/einsatz/einsatz_seite.dart';
import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/game/input/erste_schritte.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'roboter.dart';

void main() {
  Future<MetaStore> meta(WidgetTester t) async {
    SharedPreferences.setMockInitialValues({});
    return (await t.runAsync(MetaStore.load))!;
  }

  Widget app(MetaStore meta, Widget kind) => ChangeNotifierProvider.value(
    value: meta,
    child: MaterialApp(locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, theme: buildMordakteTheme(), home: kind),
  );

  Future<void> laufe(WidgetTester t, [double s = 0.6]) async {
    for (var i = 0; i < s * 30; i++) {
      await t.pump(const Duration(milliseconds: 33));
    }
  }

  void geraet(WidgetTester t, Size s) {
    t.view.physicalSize = s;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  // Die Kopfleiste lag einmal unsichtbar über der ganzen Karte und fing jeden Klick ab.
  for (final (name, groesse, pc) in const [('PC', Size(1280, 720), true), ('Handy', Size(390, 844), false)]) {
    testWidgets('Ein Tipp auf den Boden: Die Figur läuft hin ($name)', (t) async {
      geraet(t, groesse);
      if (pc) debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      final m = await meta(t);
      final e = einsaetzeVon('ravensmoor').firstWhere((e) => e.nr == 1);
      await t.pumpWidget(app(m, EinsatzSpiel(einsatz: e, daten: klassenDaten('ravensmoor'), merker: const {}, onFertig: (_) {}, onRaus: () {})));
      await laufe(t, 6);
      final spiel = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
      // Beim allerersten Mal steht da, wie es geht; danach nie wieder.
      final erst = find.textContaining(pc ? 'Klick auf den Boden' : 'Tipp auf den Boden'), dann = find.textContaining('ein rundes Zeichen');
      expect((erst.evaluate().length, dann.evaluate().length), (1, 0));
      final vorher = spiel.eigenePosition, ziel = vorher.translate(-1.8, 0.5);
      await t.tapAt(spiel.worldToScreen(ziel.dx, ziel.dy));
      await laufe(t, 2);
      expect((spiel.eigenePosition - ziel).distance, lessThan(0.3), reason: 'von $vorher');
      expect((erst.evaluate().length, dann.evaluate().length), (0, 1));
      spiel.gehandelt.value = true;
      await laufe(t);
      expect(dann, findsNothing);
      expect(m.hinweisOffen(ErsteSchritte.laufen) || m.hinweisOffen(ErsteSchritte.tun), isFalse);
      await t.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('Auftrag lesen, hineinschleichen, abbrechen', (t) async {
    geraet(t, const Size(390, 844));
    final m = await meta(t);
    final wege = GoRouter(
      initialLocation: '/einsatz/ravensmoor_1',
      routes: [
        GoRoute(
          path: '/einsatz/:id',
          builder: (_, s) => EinsatzSeite(id: s.pathParameters['id']!),
        ),
        GoRoute(path: '/einsaetze', builder: (_, _) => const Text('Auswahl')),
      ],
    );
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: m,
        child: MaterialApp.router(locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, theme: buildMordakteTheme(), routerConfig: wege),
      ),
    );
    for (var i = 0; i < 20 && find.text('Hineinschleichen').evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Ein Umschlag zu viel'), findsOneWidget);
    await t.tap(find.text('Hineinschleichen'));
    await laufe(t);
    final karte = t.state<EinsatzSpielState>(find.byType(EinsatzSpiel)).karte;
    expect(karte.geduckt, isFalse);
    await t.tap(find.byKey(const ValueKey('ducken')));
    await laufe(t, 0.2);
    expect(karte.geduckt, isTrue);
    await t.binding.handlePopRoute();
    await laufe(t);
    expect(find.text('Weiterschleichen'), findsOneWidget);
    final zeit = karte.sekunden;
    await laufe(t);
    expect(karte.sekunden, zeit, reason: 'Solange gefragt wird, steht die Zeit');
    await t.tap(find.text('Weiterschleichen'));
    await laufe(t);
    expect(karte.sekunden, greaterThan(zeit));
    await t.binding.handlePopRoute();
    await laufe(t);
    await t.tap(find.text('Abbrechen'));
    await laufe(t);
    expect(find.byType(EinsatzSpiel), findsNothing);
    await t.tap(find.text('Zurück'));
    await laufe(t);
    expect(find.text('Auswahl'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Viermal erwischt: Erledigtes bleibt, die Wachen werden müder, und man darf wieder hinein', (t) async {
    geraet(t, const Size(390, 844));
    final m = await meta(t);
    final e = einsaetzeVon('ravensmoor').firstWhere((e) => e.nr == 1);
    await t.pumpWidget(app(m, EinsatzSpiel(einsatz: e, daten: klassenDaten('ravensmoor'), merker: const {}, onFertig: (_) {}, onRaus: () {})));
    await laufe(t);
    final karte = t.state<EinsatzSpielState>(find.byType(EinsatzSpiel)).karte;
    karte.erledige(karte.aufgaben.first);
    await laufe(t, 0.3);
    await t.tap(find.text('Weiter'));
    await laufe(t, 0.3);
    var (weit, nachsicht) = (karte.wache.sichtweite, karte.wache.nachsicht);
    for (var i = 0; i < 4; i++) {
      karte.wache.fange();
      await laufe(t, 2);
      expect(find.text('Erwischt'), findsOneWidget);
      if (i == 0) {
        // „Zurück“ fragt auch hier, und wer bleibt, steht wieder davor.
        await t.binding.handlePopRoute();
        await laufe(t, 0.3);
        await t.tap(find.text('Weiterschleichen'));
        await laufe(t, 0.3);
        expect(find.text('Erwischt'), findsOneWidget);
      }
      await t.tap(find.text('Noch einmal'));
      await laufe(t, 0.5);
      expect(karte.wache.sichtweite, lessThan(weit));
      expect(karte.wache.nachsicht, greaterThan(nachsicht));
      (weit, nachsicht) = (karte.wache.sichtweite, karte.wache.nachsicht);
    }
    expect(karte.steht, isFalse);
    expect(karte.erledigt, {karte.aufgaben.first.id});
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Mit Tasten: ducken, Münze, Meldung, Entscheidung, hinaus', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    geraet(t, const Size(1280, 800));
    final m = await meta(t);
    EinsatzErgebnis? ergebnis;
    final e = einsaetzeVon('ravensmoor').firstWhere((e) => e.nr == 2);
    await t.pumpWidget(app(m, EinsatzSpiel(einsatz: e, daten: klassenDaten('ravensmoor'), merker: const {}, onFertig: (r) => ergebnis = r, onRaus: () {})));
    await laufe(t);
    final karte = t.state<EinsatzSpielState>(find.byType(EinsatzSpiel)).karte;
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await laufe(t, 0.5);
    }

    await taste(LogicalKeyboardKey.keyC);
    expect(karte.geduckt, isTrue);
    await taste(LogicalKeyboardKey.keyF);
    expect(karte.muenzen, 2);
    // Das Spiel hält an, bis die Meldung weg ist; Enter drückt „Weiter“.
    for (final id in ['speiseplan', 'samen', 'wachbuch']) {
      karte.send(Interact(id));
      await laufe(t, 0.3);
      expect(find.text('Weiter'), findsOneWidget, reason: id);
      await taste(LogicalKeyboardKey.enter);
      expect(find.text('Weiter'), findsNothing, reason: id);
    }
    karte.send(Interact('vergleich'));
    await laufe(t, 0.3);
    final szene = t.widget<HandgriffSzene>(find.byType(HandgriffSzene));
    // Escape legt weg, der Einsatz läuft weiter.
    szene.onZurueck?.call();
    await laufe(t, 0.3);
    expect(find.byType(HandgriffSzene), findsNothing);
    karte.send(Interact('vergleich'));
    await laufe(t, 0.3);
    t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(const HandgriffErgebnis(geschafft: true, guete: 3));
    await laufe(t);
    await taste(LogicalKeyboardKey.enter);
    expect(find.text('Was machst du damit?'), findsOneWidget);
    await taste(LogicalKeyboardKey.enter);
    expect(m.einsatzMerker, {'rm_bluete'});
    await taste(LogicalKeyboardKey.enter);
    expect(karte.fertig, isTrue);
    karte.send(const Interact('ausgang'));
    await laufe(t);
    expect(ergebnis, isNotNull);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
