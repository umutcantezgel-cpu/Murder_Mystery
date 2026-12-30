// „Gesucht!“ mit einem Gerät für jeden: die Regeln in vielen ausgelosten Spielen und eine Partie über echte Tipper.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/gesucht/gemeinsam/seite.dart';
import 'package:mordakte/gesucht/gemeinsam/tisch.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/tischgast.dart';
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'gesucht_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final v = gesuchtvorrat('de'), fassung = Fahndungstisch.fassungVon(v);
  const namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanna', 'Ida', 'Jon', 'Kai', 'Lea'];

  Fahndungstisch tisch(int n, {int durchgaenge = 1, int saat = 3, bool einGeraet = false, List<String> kennt = const []}) {
    final t = Fahndungstisch(fassung);
    expect(t.wende((von: 'p0', was: ['sitz', for (var i = 0; i < n; i++) ['p$i', namen[i]]])), isTrue);
    expect(t.wende((von: 'p0', was: ['los', saat, durchgaenge, 45, 1, einGeraet ? 1 : 0, kennt, fassung])), isTrue);
    return t;
  }

  bool zug(Fahndungstisch t, int wer, String was, [List<Object?> rest = const []]) => t.wende((von: 'p$wer', was: [was, t.schritt, ...rest]));

  test('Zwei bis zwölf Leute: Jede Person rät gleich oft, und alle anderen haben verschiedene Vorschriften', () {
    for (var n = 2; n <= 12; n++) {
      for (final wieOft in [1, 2]) {
        final t = tisch(n, durchgaenge: wieOft, saat: n * 31 + wieOft), w = math.Random(n), geraten = <int, int>{};
        while (t.laeuft) {
          geraten[t.raet] = (geraten[t.raet] ?? 0) + 1;
          expect(t.angebot.toSet().length, 3);
          expect(t.angebot.where((f) => fassung[f + 1] < 0).length, lessThan(2));
          expect(t.vorschriften.keys.toSet(), t.redner.toSet());
          expect(t.vorschriften.values.toSet().length, n - 1, reason: 'zwei dürfen dasselbe');
          final anderer = t.redner.first;
          expect(zug(t, anderer, 'fach', [t.angebot.first]), isFalse, reason: 'nur wer rät, sucht aus');
          expect(zug(t, t.raet, 'fach', [t.angebot[w.nextInt(3)]]), isTrue);
          final worte = w.nextInt(9);
          for (var k = 0; k < worte; k++) {
            expect(zug(t, t.raet, 'wort', [k, 1]), isFalse, reason: 'ob es stimmt, sagen die anderen');
            final gut = w.nextBool();
            expect(zug(t, gut ? anderer : t.raet, 'wort', [k, gut ? 1 : 0]), isTrue);
            expect(zug(t, t.redner.last, 'wort', [k, 1]), isFalse, reason: 'zweimal getippt zählt einmal');
          }
          final vorher = t.leute[t.raet].punkte, raet = t.raet;
          expect(zug(t, anderer, 'um'), isTrue);
          expect(t.treffer.length, worte + 1, reason: 'das letzte Wort steht mit auf der Liste');
          expect(t.leute[raet].punkte - vorher, t.richtige);
          expect(zug(t, raet, 'stern', [raet]), isFalse, reason: 'niemand lobt sich selbst');
          expect(zug(t, raet, 'stern', [n == 2 ? -1 : anderer]), isTrue);
        }
        expect(geraten.values.toSet(), {wieOft});
        expect(geraten.length, n);
        expect(t.leute.fold(0, (s, m) => s + m.punkte), t.leute.fold(0, (s, m) => s + m.erraten + 2 * m.sterne));
      }
    }
  });

  test('Was jemand schon kennt, kommt zuletzt, und wer geht oder kommt, hält nichts auf', () {
    final kennt = Fahndungstisch.packe([for (final f in v.faecher) {for (var i = 0; i < f.begriffe.length - 5; i++) i}]);
    final t = tisch(4, kennt: kennt);
    zug(t, t.raet, 'fach', [t.angebot.first]);
    expect(t.stapel.take(5).toSet(), {for (var i = 55; i < 60; i++) i});
    // Wer rät, ist plötzlich weg.
    final weg = t.raet;
    t.wende((von: 'p${t.redner.first}', was: ['sitz', for (var i = 0; i < 4; i++) if (i != weg) ['p$i', namen[i]]]));
    expect((t.phase, t.raet == weg), (Fahndungsphase.fach, false));
    // Jemand Neues kommt und rät in diesem Durchgang noch.
    t.wende((von: 'p${t.raet}', was: ['sitz', for (var i = 0; i < 6; i++) if (i != weg) ['p$i', namen[i]]]));
    final dran = <int>{};
    while (t.laeuft) {
      dran.add(t.raet);
      expect(zug(t, t.redner.first, 'ohne'), isTrue, reason: 'Wer trödelt, wird übersprungen');
    }
    expect(dran, {0, 1, 2, 3, 4, 5}..remove(weg));
  });

  test('An einem Gerät kommt alles auf einmal zurück', () {
    final t = tisch(3, einGeraet: true);
    expect(t.vorschriften, isEmpty);
    zug(t, t.raet, 'fach', [t.angebot.last]);
    expect(zug(t, t.raet, 'um'), isFalse);
    final s = t.stapel;
    expect(zug(t, t.raet, 'stirn', [[s[0], 1], [s[1], 0], [s[2], 1]]), isTrue);
    expect((t.phase, t.richtige, t.leute[t.raet].punkte), (Fahndungsphase.stern, 2, 2));
  });

  testWidgets('Zu viert über echte Tipper: aussuchen, beschreiben, raten, den Stern vergeben', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Ida', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Fahndungstisch>(g.runde, RundenKapitel.gesucht, () => Fahndungstisch(fassung))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.gesucht)),
      GoRoute(path: '/tisch', builder: (_, _) => FahndungsrundeSeite(vorrat: v)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    Future<void> warte([int mal = 1]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> bis(bool Function() da, String was, [int mal = 200]) async {
      for (var i = 0; i < mal && !da(); i++) {
        await warte();
      }
      expect(da(), isTrue, reason: was);
    }

    Finder knopf(String key) => find.byKey(ValueKey(key));
    Future<void> tippe(String key) async {
      await bis(() => knopf(key).evaluate().isNotEmpty, 'Knopf $key');
      await t.ensureVisible(knopf(key));
      await warte(2);
      await t.tap(knopf(key));
      await warte(2);
    }

    Fahndungstisch meiner() => t.state<FahndungsrundeTischState>(find.byType(FahndungsrundeTisch)).tisch;
    await tippe('an-die-wand');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.gesucht), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 4), 'alle sitzen');
    await tippe('fahnd-los');
    await bis(() => gaeste.every((g) => g.tisch.laeuft) && meiner().laeuft, 'es geht los');
    final ich = b.ben.ich;
    var geraten = 0, beschrieben = 0;
    while (meiner().laeuft) {
      final tisch = meiner(), meins = tisch.platz(ich)!, dran = tisch.raet == meins, schritt = tisch.schritt;
      Tischgast<Fahndungstisch> gast(int platz) => gaeste.firstWhere((g) => g.id == tisch.leute[platz].id);
      final andere = tisch.redner.firstWhere((i) => i != meins);
      if (dran) {
        expect(knopf('fahnd-vorschrift'), findsNothing);
        await tippe('fahnd-fach-${tisch.angebot.first}');
      } else {
        expect(knopf('fahnd-vorschrift'), findsOneWidget);
        gast(tisch.raet).ziehe('fach', tisch.angebot.first);
      }
      await bis(() => meiner().phase == Fahndungsphase.raten && gaeste.every((g) => g.tisch.schritt == schritt + 1), 'die Schublade ist offen');
      final f = v.faecher[meiner().fach], raten = meiner().schritt;
      await bis(() => t.any(find.text('Spitz die Ohren!')) || t.any(find.text('Augen auf!')) || t.any(knopf('fahnd-wort')), 'die Uhr läuft');
      if (dran) {
        geraten++;
        expect(knopf('fahnd-wort'), findsNothing, reason: 'wer rät, sieht das Wort nie');
        for (final wort in f.begriffe) {
          expect(find.text(wort), findsNothing);
        }
        gast(andere).ziehe('wort', 0, 1);
        await bis(() => meiner().treffer.length == 1, 'ein Treffer');
        await warte(9);
        await tippe('fahnd-weiter');
        await bis(() => meiner().treffer.length == 2, 'weiter');
      } else {
        beschrieben++;
        await bis(() => find.text(f.begriffe[meiner().begriff!]).evaluate().isNotEmpty, 'das Wort steht da');
        await tippe('fahnd-richtig');
        await bis(() => meiner().treffer.length == 1, 'ein Treffer');
        await warte(9);
        await tippe('fahnd-schwer');
        await bis(() => meiner().treffer.length == 2, 'zu schwer');
      }
      // Bis die Uhr um ist, von allein.
      await bis(() => meiner().schritt > raten, 'die Zeit ist um', 700);
      expect((meiner().phase, meiner().richtige), (Fahndungsphase.stern, 1));
      await bis(() => gaeste.every((g) => g.tisch.schritt == meiner().schritt), 'überall gleich');
      final stern = meiner().schritt;
      dran ? await tippe('fahnd-stern-an-$andere') : gast(tisch.raet).ziehe('stern', andere);
      await bis(() => meiner().schritt > stern && gaeste.every((g) => g.tisch.schritt == meiner().schritt), 'der Stern ist vergeben');
    }
    await warte(6);
    expect((geraten, beschrieben), (1, 3));
    expect(knopf('fahnd-ende'), findsOneWidget);
    for (final g in gaeste) {
      expect([for (final p in g.tisch.rangfolge) (p.id, p.punkte)], [for (final p in meiner().rangfolge) (p.id, p.punkte)]);
    }
    expect(meta.gesucht.spiele, 1);
    expect(v.faecher.fold(0, (n, f) => n + meta.gesucht.gesehen(f.id).length), greaterThan(8), reason: 'was zu lesen war, kommt so bald nicht wieder');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
