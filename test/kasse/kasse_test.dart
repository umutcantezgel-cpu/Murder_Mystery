// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/programm.dart';
import 'package:mordakte/kasse/angebot.dart';
import 'package:mordakte/kasse/karte.dart';
import 'package:mordakte/kasse/dose.dart';
import 'package:mordakte/kasse/kasse_seite.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

const _akten = {'schlosskeller': 20, 'gewoelbe': 20, 'ravensmoor': 8, 'nachtexpress': 8, 'blue_palm': 8, 'sendeschluss': 8, 'abendfrieden': 8, 'siegel': 8, 'zartbitter': 8, 'maskenball': 8};

/// Was auch neun und mehr Leute in einer halben Stunde spielen.
const _kurz = {'hotel', 'gesucht'};

void main() {
  setUpAll(ladeSchriften);

  group('Was Kassandra hinlegt', () {
    final alle = Kassenbuch.alle(_akten), wuensche = [
      for (var n = 1; n <= Wunsch.viele; n++)
        for (final z in Zeit.values)
          for (final x in Lust.values)
            for (final jeder in [false, true]) Wunsch(leute: n, zeit: z, lust: x, jeder: jeder),
    ];

    test('Zu jedem Wunsch gibt es Karten, jede für genau diese Runde, und keine zweimal', () {
      for (final w in wuensche) {
        for (var saat = 0; saat < 5; saat++) {
          final karten = Kassenbuch.lege(w, alle, saat: saat, akten: _akten.keys.toSet());
          expect(karten.length, inInclusiveRange(2, 3), reason: w.alsText);
          // Ab neun Leuten gibt es die großen Abende, und wer keinen ganzen Abend hat, geht zum Nachtportier oder hält sich das Handy an die Stirn.
          if (w.leute == Wunsch.viele && w.zeit != Zeit.abend) expect({for (final k in karten) k.film}.intersection(_kurz), isNotEmpty, reason: w.alsText);
          expect({for (final k in karten) k.film}, hasLength(karten.length), reason: w.alsText);
          for (final k in karten) {
            expect(k.fuer(w), isTrue, reason: '${w.alsText} ${k.id}');
            if (w.leute < Wunsch.viele) expect(k.stufe(w), lessThan(3), reason: '${w.alsText} ${k.id}');
          }
          // Was ganz passt, liegt zuerst.
          expect([for (final k in karten) k.stufe(w)], orderedEquals([for (final k in karten) k.stufe(w)]..sort()));
        }
      }
    });

    test('Die erste Karte ist immer eine, die in die Zeit passt', () {
      for (final w in wuensche) {
        expect(Kassenbuch.lege(w, alle, saat: 1, akten: _akten.keys.toSet()).first.zeiten, contains(w.zeit), reason: w.alsText);
      }
    });

    test('Reihum braucht ein Krimiabend fünf Leute: eine ermittelt, vier spielen. Sind es weniger, ermitteln alle zusammen', () {
      for (final w in wuensche.where((w) => !w.jeder && w.leute > 1)) {
        for (final a in alle.where((a) => _akten.containsKey(a.film) && a.fuer(w))) {
          expect(a.zusammen, w.leute < 5, reason: '${w.alsText} ${a.id}');
          expect(a.zu(w.leute), w.leute < 5 ? '/abend/neu?akte=${a.film}&weise=solo' : '/abend/neu?akte=${a.film}&weise=reihum&leute=${w.leute}');
        }
      }
      expect({for (final a in alle) a.id}, hasLength(alle.length), reason: 'jede Karte hat ihre eigene Kennung');
    });

    test('„Andere Karten“ legt andere hin, solange es noch welche gibt', () {
      const w = Wunsch();
      final erste = Kassenbuch.lege(w, alle, saat: 1), zweite = Kassenbuch.lege(w, alle, saat: 2, gesehen: {for (final k in erste) k.id});
      expect(zweite, hasLength(3));
      expect({for (final k in erste) k.id}.intersection({for (final k in zweite) k.id}), isEmpty);
    });

    test('Der Wunsch übersteht den Spielstand, und Unsinn darin schadet nicht', () {
      for (final w in wuensche) {
        expect(Wunsch.ausText(w.alsText), w);
      }
      for (final unsinn in [null, '', 'x', '99.nie.nichts.7', '4.abend']) {
        expect(Wunsch.ausText(unsinn).leute, inInclusiveRange(1, Wunsch.viele), reason: '$unsinn');
      }
    });
  });

  test('Ein Abschnitt übersteht den Spielstand, Unlesbares fällt weg, und die Dose läuft nicht über', () {
    final meta = MetaStore.memory(), a = Abriss(karte: 'unruh:unruh:jeder', leute: 5, tag: DateTime(2026, 12, 25, 21, 40));
    final b = Abriss.ausText(a.alsText)!;
    expect((b.karte, b.leute, b.tag), (a.karte, 5, DateTime(2026, 12, 25)));
    for (final unsinn in ['', 'gestern 3 alibi::jeder', '2026-12-25 0 alibi::jeder', '2026-12-25 3', '2026-12-25 3 ']) {
      expect(Abriss.ausText(unsinn), isNull, reason: unsinn);
    }
    for (var i = 0; i < Abriss.hoechstens + 5; i++) {
      meta.merkeAbriss(Abriss(karte: 'k$i', leute: 1, tag: DateTime(2026)).alsText, hoechstens: Abriss.hoechstens);
    }
    expect(meta.abrisse, hasLength(Abriss.hoechstens));
    expect(meta.abrisse.first, endsWith('k${Abriss.hoechstens + 4}'));
  });

  group('An der Kasse', () {
    late MetaStore meta;
    String pfad(WidgetTester t) => GoRouter.of(t.element(find.byType(Navigator).first)).state.uri.toString();

    Future<AppState> starte(WidgetTester t, String ort, {Size groesse = const Size(390, 844), String? kasse}) async {
      SharedPreferences.setMockInitialValues({});
      rootBundle.clear();
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      DetekteiSeite.zuletzt = null;
      meta = MetaStore.memory()..name = 'Ben';
      if (kasse != null) meta.merkeKasse(kasse);
      final state = AppState(meta: meta, scenarios: const {});
      await t.runAsync(() async {
        await Programm.laden();
        await t.pumpWidget(MordakteApp(app: state, initialLocation: ort));
      });
      await warte(t);
      return state;
    }

    testWidgets('Von der Startseite an die Kasse, drei Antworten, eine Karte abreißen', (t) async {
      final state = await starte(t, Routes.start, groesse: const Size(1536, 730));
      await t.tap(find.byKey(const ValueKey('zur-kasse')));
      await warte(t);
      expect(pfad(t), Routes.kasse);
      expect(find.byType(Einlasskarte), findsNWidgets(3));
      expect(find.byKey(const ValueKey('geraet-jeder')), findsNothing, reason: 'allein fragt niemand nach Geräten');
      for (final wahl in ['leute-4', 'zeit-abend', 'lust-lachen', 'geraet-jeder']) {
        await t.tap(find.byKey(ValueKey(wahl)));
        await warte(t, 6);
      }
      expect(find.text('zu viert'), findsWidgets);
      expect(meta.kasse, '4.abend.lachen.1');
      // Auch fett steht „Den ganzen Abend“ ganz in seiner Kachel.
      final wort = t.renderObject<RenderBox>(find.descendant(of: find.byKey(const ValueKey('zeit-abend')), matching: find.byType(RichText)).last);
      expect(wort.getMaxIntrinsicHeight(wort.size.width), lessThanOrEqualTo(wort.size.height));
      final karte = t.widget<Einlasskarte>(find.byKey(const ValueKey('karte-0')));
      expect(karte.druck.leute, 'zu viert');
      expect(karte.druck.womit, 'Jeder am eigenen');

      // Ein kleiner Ruck reicht nicht: Die Lochreihe hält, und der Abschnitt schnellt zurück.
      final mitte = t.getCenter(find.byKey(const ValueKey('karte-0')));
      await t.dragFrom(mitte, const Offset(40, 0));
      await warte(t);
      expect(pfad(t), Routes.kasse);
      await t.dragFrom(mitte, const Offset(190, 0));
      await warte(t);
      expect(pfad(t), isNot(Routes.kasse));
      expect(meta.zuletztGespielt, karte.druck.film);
      await schluss(t, state);
    });

    testWidgets('Am Handy: Die Kasse weiß noch, was zuletzt galt, und legt auf Wunsch andere Karten hin', (t) async {
      final state = await starte(t, Routes.kasse, kasse: '1.kurz.knobeln.0', groesse: const Size(390, 1700));
      Set<String> liegen() => {for (final k in t.widgetList<Einlasskarte>(find.byType(Einlasskarte))) k.druck.titel};
      final vorher = liegen();
      expect(vorher, hasLength(3));
      await t.tap(find.byKey(const ValueKey('kasse-andere')));
      await warte(t);
      expect(liegen().intersection(vorher), isEmpty);
      await t.tap(find.byKey(const ValueKey('karte-1')));
      await warte(t);
      expect(pfad(t), isNot(Routes.kasse));
      await schluss(t, state);
    });

    testWidgets('Der Abschnitt kommt in die Keksdose, und von dort geht es noch einmal in dasselbe Spiel', (t) async {
      final state = await starte(t, Routes.kasse, kasse: '5.kurz.lachen.0', groesse: const Size(1536, 730));
      expect(find.byKey(const ValueKey('kasse-dose')), findsNothing);
      final titel = t.widget<Einlasskarte>(find.byKey(const ValueKey('karte-0'))).druck.titel;
      await t.tap(find.byKey(const ValueKey('karte-0')));
      await warte(t);
      final dort = pfad(t);
      expect(dort, isNot(Routes.kasse));
      expect(find.byKey(const ValueKey('kasse-dose')), findsNothing);
      GoRouter.of(t.element(find.byType(Navigator).first)).go(Routes.kasse);
      await warte(t);
      // Inzwischen steht jemand allein da: In der Dose bleibt es der Abend zu fünft.
      await t.tap(find.byKey(const ValueKey('leute-1')));
      await warte(t);
      await t.tap(find.byKey(const ValueKey('kasse-dose')));
      await warte(t);
      expect(find.byKey(const ValueKey('abriss-1')), findsNothing);
      expect(find.descendant(of: find.byKey(const ValueKey('abriss-0')), matching: find.textContaining('zu fünft')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('^${RegExp.escape(titel)}')), findsWidgets);
      await t.tap(find.byKey(const ValueKey('abriss-0')));
      await warte(t);
      expect(pfad(t), dort);
      expect(meta.abrisse, hasLength(2));
      expect(find.byKey(const ValueKey('abriss-0')), findsNothing);
      await schluss(t, state);
    });

    testWidgets('Was Kassandra schon weiß, fragt niemand noch einmal: Leute und Spielweise kommen mit', (t) async {
      final state = await starte(t, '${Routes.alibi}?leute=6', groesse: const Size(1536, 1400));
      expect(find.byType(TextField), findsNWidgets(6));
      GoRouter.of(t.element(find.byType(Navigator).first)).go('${Routes.kabinett}?turnier=1&leute=5');
      await warte(t, 20);
      expect(find.byType(TextField), findsNWidgets(5));
      GoRouter.of(t.element(find.byType(Navigator).first)).go('${Routes.bunterabendReihum}?leute=3');
      await warte(t, 20);
      expect(find.byType(TextField), findsNWidgets(3));
      GoRouter.of(t.element(find.byType(Navigator).first)).go('${Routes.abendNeuMit('ravensmoor', weise: 'reihum')}&leute=7');
      await warte(t, 30);
      expect(find.text('6 Personen sitzen am Tisch'), findsOneWidget);
      expect(find.text('Dazu ermittelt eine Person. Zusammen seid ihr 7.'), findsOneWidget);
      await schluss(t, state);
    });

    testWidgets('Jede Karte führt auf eine Seite, die es gibt', (t) async {
      final wege = {for (final a in Kassenbuch.alle(_akten)) ?a.weg};
      final state = await starte(t, Routes.kasse);
      for (final weg in wege) {
        GoRouter.of(t.element(find.byType(KasseSeite))).go(weg);
        await warte(t, 5);
        expect(pfad(t), startsWith(weg.split('?').first), reason: weg);
        expect(t.takeException(), isNull, reason: weg);
        GoRouter.of(t.element(find.byType(Navigator).first)).go(Routes.kasse);
        await warte(t, 8);
        expect(find.byType(KasseSeite), findsOneWidget, reason: 'zurück von $weg');
      }
      await schluss(t, state);
    });
  });
}

/// Räumt ab. Kassandras letzter Satz wartet ohne Ton noch seine Lesezeit ab.
Future<void> schluss(WidgetTester t, AppState state) async {
  await t.pumpWidget(const SizedBox.shrink());
  await t.pump(const Duration(seconds: 8));
  state.dispose();
}

Future<void> warte(WidgetTester t, [int mal = 14]) async {
  for (var i = 0; i < mal; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
    await t.pump(const Duration(milliseconds: 80));
  }
}
