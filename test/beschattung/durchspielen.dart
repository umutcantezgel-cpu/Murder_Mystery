import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/beschattung/auftrag.dart';
import 'package:mordakte/beschattung/beschattung_seite.dart';
import 'package:mordakte/beschattung/strasse.dart';
import 'package:mordakte/beschattung/uebersicht.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'hilfe.dart';

/// Spielt einen Auftrag über seine echten Seiten, vom ersten Satz bis zum
/// Album, und ruft [bild] an jeder Station. [wahl]: welche Entscheidung.
Future<MetaStore> spieleDurch(WidgetTester t, Beschattungsauftrag a, {GlobalKey? rahmen, Future<void> Function(String name)? bild, int wahl = 0, bool falschAntworten = false}) async {
  SharedPreferences.setMockInitialValues({});
  final meta = (await t.runAsync(MetaStore.load))!;
  final wege = GoRouter(
    initialLocation: '/beschattungen',
    routes: [
      GoRoute(path: '/beschattungen', builder: (_, _) => const BeschattungenSeite()),
      GoRoute(path: '/beschattung/:id', builder: (_, s) => BeschattungSeite(key: ValueKey(s.pathParameters['id']), id: s.pathParameters['id']!)),
    ],
  );
  rootBundle.clear();
  Beschattungen.vergiss();
  await t.pumpWidget(
    RepaintBoundary(
      key: rahmen,
      child: ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          locale: const Locale('de'),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          theme: buildMordakteTheme(),
          routerConfig: wege,
        ),
      ),
    ),
  );
  Future<void> warte([int n = 5]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump(const Duration(milliseconds: 80));
    }
  }

  Future<void> warteAuf(Finder f) async {
    for (var i = 0; i < 80 && f.evaluate().isEmpty; i++) {
      await warte(1);
    }
    expect(f, findsWidgets);
  }

  Future<void> tippe(Object was) async {
    final f = was is Finder ? was : find.byKey(ValueKey(was as String));
    await t.ensureVisible(f.first);
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(f.first);
    await warte(3);
  }

  await warteAuf(find.byKey(ValueKey('auftrag-${auftraege().first.id}')));
  await bild?.call('1_auswahl');
  wege.push('/beschattung/${a.id}');
  await warteAuf(find.byKey(const ValueKey('gespraech-weiter')));
  // Noch ist nichts entschieden: Es gelten die Zeilen ohne Merker.
  final gesagt = [for (final z in a.anfang) if (z.wenn?.startsWith('!') ?? true) z.text];
  for (final (i, satz) in gesagt.indexed) {
    if (i == 1) await bild?.call('2_gespraech');
    expect(find.text(satz), findsOneWidget);
    await tippe('gespraech-weiter');
  }
  await bild?.call('3_bereit');
  await tippe('los');
  await warteAuf(find.byType(StrassenSpiel));
  final spiel = t.state<StrassenSpielState>(find.byType(StrassenSpiel));
  final nochOffen = {for (final x in a.wichtige) x.id};
  for (var nr = 0; nr < a.abschnitte.length; nr++) {
    for (var i = 0; i < 40 && spiel.karte.abschnittNr != nr; i++) {
      await warte(1);
    }
    await warte(4);
    if (nr == 0) await bild?.call('4_einblendung');
    if (nr == 0) {
      // „Zurück“ fragt auch vor dem Losgehen, und wer bleibt, steht wieder davor.
      await t.binding.handlePopRoute();
      await warte(3);
      await tippe(find.text('Dranbleiben'));
      expect(find.text('Dranbleiben'), findsNothing);
      expect(find.text(a.abschnitte.first.einblendung.first), findsOneWidget);
    }
    spiel.beginne();
    // Beim ersten Mal wartet die Straße, bis man sich rührt.
    spiel.karte.verfolge();
    await t.pump(const Duration(milliseconds: 33));
    final k = spiel.karte, probe = Probespieler.auf(k, abstand: 7.4);
    expect(k.abschnittNr, nr);
    while (k.gang.ende == null) {
      bool lohnt() => k.gang.alle.any((l) => nochOffen.contains(l.moment) && k.gang.guete(l, probe.x, probe.y) >= 2);
      probe.spiele(halt: lohnt);
      k.setzeDetektiv(probe.x, probe.y, facing: probe.blick);
      if (k.gang.ende != null) break;
      // Die Kamera kommt nach, solange die Zeit steht.
      k.halte(true);
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 33));
      }
      k.halte(false);
      await t.pump(const Duration(milliseconds: 33));
      await t.tap(find.byKey(const ValueKey('kamera')));
      await t.pump(const Duration(milliseconds: 33));
      expect(k.sucher, isTrue);
      final wer = k.gang.alle.where((l) => nochOffen.contains(l.moment) && k.gang.guete(l, probe.x, probe.y) >= 2).firstOrNull;
      if (wer != null) spiel.zieleAuf(k.imBild(wer));
      await t.pump(const Duration(milliseconds: 33));
      if (k.aufnahmen.isEmpty) await bild?.call('5_sucher');
      // Am PC mit der Taste, die danebensteht.
      Future<void>? fertig;
      if (t.view.physicalSize.width > 1000) {
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      } else {
        fertig = spiel.ausloesen();
      }
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 16));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      }
      if (fertig case final f?) await t.runAsync(() => f);
      await t.pump(const Duration(milliseconds: 33));
      final da = k.aufnahmen.last.augenblicke.keys.toSet();
      expect(da.intersection(nochOffen), isNotEmpty, reason: 'Das Bild zeigt nichts von $nochOffen');
      nochOffen.removeAll(da);
      if (k.sucher) await t.tap(find.byKey(const ValueKey('kamera-weg')));
      await t.pump(const Duration(milliseconds: 33));
    }
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 33));
    }
  }
  expect(nochOffen, isEmpty);

  await warteAuf(find.byKey(const ValueKey('antwort-0')));
  for (final (i, f) in a.wand.indexed) {
    if (i == 0) await bild?.call('6_wand');
    if (falschAntworten) await tippe('antwort-${f.antworten.indexWhere((x) => !x.richtig)}');
    await tippe('antwort-${f.antworten.indexWhere((x) => x.richtig)}');
    if (f.beweis.isNotEmpty) {
      if (i == 0) await bild?.call('7_beweis');
      await tippe(find.byWidgetPredicate((w) => w is Abzug && f.belegtVon(w.aufnahme.leute, w.aufnahme.augenblicke)));
    }
    if (i == 0) await bild?.call('8_beleg');
    await tippe('wand-weiter');
  }
  if (a.wahl.isNotEmpty) {
    await bild?.call('9_wahl');
    await tippe('wahl-$wahl');
  }
  while (find.byKey(const ValueKey('gespraech-weiter')).evaluate().isNotEmpty) {
    await tippe('gespraech-weiter');
  }
  await warte();
  await bild?.call('10_ergebnis');
  expect(meta.beschattungErledigt(a.id), isTrue);
  await warte(10);
  await t.sendKeyEvent(LogicalKeyboardKey.escape);
  wege.go('/beschattungen');
  await warte(8);
  await bild?.call('11_auswahl');
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 12));
  return meta;
}
