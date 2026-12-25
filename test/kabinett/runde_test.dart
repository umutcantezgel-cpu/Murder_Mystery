import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/gemeinsam/seite.dart';
import 'package:mordakte/kabinett/gemeinsam/streich.dart';
import 'package:mordakte/kabinett/gemeinsam/tisch.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'runde_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final roh = jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json;

  testWidgets('Ben knobelt mit zwei anderen um die Wette, über echte Verbindungen, mit Streichen und ablaufender Zeit', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    // Die Uhr tickt nur, wenn wir es wollen: So hängt nichts davon ab, wie schnell der Rechner gerade ist.
    final uhr = StreamController<void>.broadcast(sync: true);
    addTearDown(uhr.close);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    // Ole spielt auf Englisch mit.
    final mira = Wettgast(b.gaeste[0].runde, Werkstatt(roh, 'de')), ole = Wettgast(b.gaeste[1].runde, Werkstatt(roh, 'en')), gaeste = [mira, ole];

    Future<void> bis(bool Function() da, String was, {int mal = 250, int ms = 60}) async {
      for (var i = 0; i < mal && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(Duration(milliseconds: ms));
      }
      expect(da(), isTrue, reason: was);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: was);
    }

    bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
    Future<void> tippe(String key) async {
      await bis(() => zeigt(key), 'Knopf $key');
      final wo = find.byKey(ValueKey(key));
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(wo);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: key);
    }

    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.kabinett)),
      GoRoute(path: '/tisch', builder: (_, _) => WettrundeSeite(werkstatt: Werkstatt(roh, 'de'), sekunden: uhr.stream)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await tippe('an-den-schrank');
    expect(b.ben.gruppe.maxLeute, 8);
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.kabinett), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    final l = L.of(t.element(find.byType(WettrundeTisch)));
    await tippe('wette-wahl-${l.kab_turnier_runden}-3');
    await tippe('wette-los');
    final seite = t.state<WettrundeTischState>(find.byType(WettrundeTisch)), tisch = seite.tisch, ich = b.ben.ich;
    await bis(() => gaeste.every((g) => g.tisch.laeuft) && tisch.laeuft, 'es geht los');

    Future<void> ticke(int mal) async {
      for (var i = 0; i < mal; i++) {
        uhr.add(null);
        await t.pump(const Duration(milliseconds: 30));
      }
      expect(t.takeException(), isNull);
    }

    /// Drei, zwei, eins.
    Future<void> zaehlAn() async {
      await ticke(2);
      expect(find.byType(HandgriffSzene), findsNothing);
      await ticke(1);
      expect(find.byType(HandgriffSzene), findsOneWidget);
    }

    Future<void> loeseSelbst(int guete) async {
      t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(HandgriffErgebnis(geschafft: true, guete: guete));
    }

    while (tisch.laeuft) {
      final nr = tisch.schritt;
      Future<void> weiter(String was) => bis(() => tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == tisch.schritt), was);
      switch (tisch.phase) {
        case Wettphase.aussuchen:
          if (tisch.waehlt == ich) {
            await tippe('wette-lade-1');
          } else {
            await tippe('wette-lade-2');
            expect(tisch.schritt, nr, reason: 'nur ein Wunsch');
            gaeste.firstWhere((g) => g.id == tisch.waehlt).ziehe('lade', 2);
          }
          await weiter('Schublade auf');
        case Wettphase.loesen when tisch.runde == 0:
          // Mira ist als Erste fertig und schickt Unsinn. Danach löst Ben, dann schickt er selbst etwas an Ole.
          await zaehlAn();
          ole.runde.winke(['streich', nr, 'licht', 1]);
          mira.ziehe('geloest', 3, 12);
          await bis(() => tisch.gefunden, 'Mira hat es');
          for (var i = 0; i < 3; i++) {
            mira.runde.winke(['streich', nr, Streich.values[i].name, i]);
          }
          await bis(() => find.byType(Streichbild).evaluate().isNotEmpty, 'ein Streich');
          await bis(() => find.byType(Streichbild).evaluate().isEmpty, 'zwei Streiche, dann ist Ruhe', mal: 400);
          await loeseSelbst(3);
          await bis(() => zeigt('streich-fleck'), 'fertig');
          final bekommen = <Object?>[];
          void merke(String von, Object? was) => bekommen.add(was);
          ole.runde.hoereWinke(merke);
          await tippe('streich-fleck');
          await tippe('streich-tier');
          expect(t.widget<MKnopf>(find.byKey(const ValueKey('streich-licht'))).onPressed, isNull, reason: 'zwei je Runde');
          await bis(() => bekommen.length == 2, 'Ole sieht sie');
          ole.runde.hoereWeg(merke);
          ole.ziehe('geloest', 1, 70);
          await weiter('alle fertig');
          expect((meta.kabinett.frisch(tisch.aufgabe.art), tisch.leute[tisch.platz(ich)!].zug?.guete), (tisch.aufgabe.stufe, 3));
        case Wettphase.loesen when tisch.runde == 1:
          // Alle anderen haben es, Ben schafft es nicht mehr rechtzeitig.
          await zaehlAn();
          for (final g in gaeste) {
            g.ziehe('geloest', 2, 20);
          }
          await bis(() => tisch.leute.where((m) => m.zug != null).length == 2, 'beide haben es');
          await ticke(tisch.frist);
          expect(find.byType(HandgriffSzene), findsOneWidget, reason: 'die letzte Sekunde zählt noch');
          await ticke(1);
          expect(tisch.leute[tisch.platz(ich)!].zug!.guete, 0);
          await weiter('Stand');
        case Wettphase.loesen:
          await zaehlAn();
          await loeseSelbst(3);
          for (final g in gaeste) {
            g.ziehe('geloest', 1, 300);
          }
          await weiter('alle fertig');
        case Wettphase.stand:
          for (final g in gaeste) {
            g.ziehe('fertig');
          }
          await tippe('wette-weiter');
          await weiter('nächste Schublade');
        case Wettphase.ende:
          break;
      }
    }
    await bis(() => zeigt('wette-ende'), 'Siegerehrung');
    for (final g in gaeste) {
      expect([for (final m in g.tisch.leute) (m.punkte, m.sekunden)], [for (final m in tisch.leute) (m.punkte, m.sekunden)]);
    }
    await tippe('wette-nochmal');
    await bis(() => gaeste.every((g) => g.tisch.laeuft), 'Revanche');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
