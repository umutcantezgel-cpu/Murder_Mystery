// Der Abreißkalender: Inhalt, Spielstand, die drei Zettel, das Abreißen und das Fundbuch.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/altstadt/stadt.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/programm.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/kalender/blatt.dart';
import 'package:mordakte/kalender/stand.dart';
import 'package:mordakte/kalender/tagewerk.dart';
import 'package:mordakte/kalender/vorrat.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';
import 'kalender_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ladeSchriften);
  var tag = DateTime(2027, 1, 9);
  setUp(() {
    tag = DateTime(2027, 1, 9);
    Nachtkalender.uhr = () => tag;
  });
  tearDown(() {
    Nachtkalender.uhr = DateTime.now;
    sprache.value = 'de';
  });

  test('Jedes Fundstück ist gezeichnet, drei bekannte Leute wollen es, und die richtige Stelle verrät nichts', () async {
    for (final spr in ['de', 'en']) {
      sprache.value = spr;
      final v = await Kalenderblaetter.laden(), leute = (await Stadt.laden()).leute;
      expect(v.funde.length, greaterThanOrEqualTo(48));
      expect(leute.containsKey('kolb'), isTrue);
      for (final f in v.funde) {
        expect(fundstuecke.containsKey(f.bild), isTrue, reason: f.bild);
        expect({for (final p in f.leute) p.wer}, hasLength(3), reason: f.titel);
        for (final p in f.leute) {
          expect(leute.containsKey(p.wer), isTrue, reason: '${f.titel}: ${p.wer}');
          expect(p.text.trim(), isNotEmpty);
        }
      }
      final stellen = [for (var i = 0; i < 3; i++) v.funde.where((f) => f.richtig == i).length];
      expect(stellen.every((n) => n >= v.funde.length ~/ 6), isTrue, reason: '$stellen');
      expect(v.sprueche.toSet(), hasLength(v.sprueche.length));
      expect(v.spruch(DateTime(2027, 3, 1)), isNot(v.spruch(DateTime(2027, 3, 2))));
      expect(v.spruch(DateTime(2027, 3, 1)).name, isNull);
      expect({for (final t in [DateTime(2027, 3, 26), DateTime(2027, 3, 29), DateTime(2026, 3, 29), DateTime(2027, 10, 31), DateTime(2026, 12, 31), DateTime(2028, 2, 29)]) v.spruch(t).name}, hasLength(6));
    }
  });

  test('Feiertage stehen rot im Kalender', () {
    expect([ostern(2024), ostern(2026), ostern(2027), ostern(2038)], [DateTime.utc(2024, 3, 31), DateTime.utc(2026, 4, 5), DateTime.utc(2027, 3, 28), DateTime.utc(2038, 4, 25)]);
    for (final t in [DateTime(2027), DateTime(2027, 3, 26), DateTime(2027, 5, 6), DateTime(2027, 5, 17), DateTime(2027, 12, 26), DateTime(2027, 1, 3)]) {
      expect(roterTag(t), isTrue, reason: '$t');
    }
    for (final t in [DateTime(2026, 12, 30), DateTime(2026, 12, 31), DateTime(2027, 3, 25), DateTime(2027, 5, 7)]) {
      expect(roterTag(t), isFalse, reason: '$t');
    }
  });

  test('Mond und Tag im Jahr stimmen', () {
    // Neumond am 7. Januar 2027 abends, Vollmond am 20. Mai 2027 mittags (UTC).
    expect(mondphase(DateTime(2027, 5, 20)), closeTo(0.5, 0.03));
    expect(mondphase(DateTime(2027, 1, 8)), lessThan(0.05));
    expect((tagImJahr(DateTime(2027, 12, 31)), tagImJahr(DateTime(2028, 12, 31)), tageImJahr(2028)), (365, 366, 366));
  });

  test('Der Spielstand zählt Blätter und erste Antworten, jedes nur einmal', () {
    final m = MetaStore.memory();
    m.kalender.merkeAbgerissen('2027-01-09');
    m.kalender.merkeAbgerissen('2027-01-09');
    m.kalender.merkeAntwort(0, 2, stimmt: true);
    m.kalender.merkeAntwort(0, 1, stimmt: false);
    final Kalenderstand k = m.kalender;
    expect((k.blaetter, k.zuletzt, k.antwort(0), k.sterne), (1, '2027-01-09', 2, 2));
    expect(k.richtig, {0});
    expect((k.fund(48), k.gesammelt(48)), (0, 1));
    // Kaputte Angaben kippen den Kalender nicht um.
    final wirr = Kalenderstand({'blaetter': 3.0, 'antworten': {'x': 1, '2': 'a', '1': 0}, 'richtig': ['q', 1]});
    expect((wirr.blaetter, wirr.antwort(1), wirr.antwort(2)), (3, 0, null));
    expect(wirr.richtig, {1});
  });

  test('Drei verschiedene Zettel an jedem Tag, und alle kommen in vier Wochen einmal vor', () {
    final l = lookupL(const Locale('de')), m = MetaStore.memory(), gesehen = <String>{};
    for (var i = 0; i < 28; i++) {
      tag = DateTime(2027, 2, 1 + i);
      final z = Tagewerk.zettel(l, m);
      expect({for (final t in z) t.id}, hasLength(3));
      expect(z.any((t) => t.fertig), isFalse);
      expect(z.every((t) => t.id != 'schrank' && t.id != 'sender' && t.id != 'jagd' && t.id != 'kurz' && t.id != 'brett' && t.id != 'dienst'), isTrue, reason: 'erst, wenn man das Spiel kennt');
      gesehen.addAll([for (final t in z) t.id]);
    }
    expect(gesehen, {'zug', 'fall', 'wort', 'nacht', 'tisch', 'runde', 'band'});
    for (final id in ['fall', 'wort', 'zug', 'nacht', 'tisch', 'runde', 'band', 'schrank', 'sender', 'kurz']) {
      erledige(m, id);
    }
    m.merkeSendung('probe', 2);
    for (final t in [...Tagewerk.heute(l, m), Tagewerk.kreuzwort(l, m)]) {
      expect(t.fertig, !const {'jagd', 'brett', 'dienst'}.contains(t.id), reason: t.id); // die hat niemand gespielt
      expect(fundstuecke.containsKey(t.bild), isTrue, reason: t.bild);
    }
  });

  group('An der Wand', () {
    late MetaStore meta;
    String pfad(WidgetTester t) => GoRouter.of(t.element(find.byType(Navigator).first)).state.uri.toString();

    Future<void> warte(WidgetTester t, [int n = 14]) async {
      for (var i = 0; i < n; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 80));
      }
    }

    Future<AppState> starte(WidgetTester t, String ort, {Size groesse = const Size(1536, 730), void Function(MetaStore)? vorher}) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      DetekteiSeite.zuletzt = null;
      meta = MetaStore.memory()..name = 'Ben';
      vorher?.call(meta);
      final state = AppState(meta: meta, scenarios: const {});
      await t.runAsync(() async {
        await Programm.laden();
        await Kalenderblaetter.laden();
        await Stadt.laden();
        await t.pumpWidget(MordakteApp(app: state, initialLocation: ort));
      });
      await warte(t);
      return state;
    }

    Future<void> schluss(WidgetTester t, AppState state) async {
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 6));
      state.dispose();
    }

    for (final (name, groesse) in const [('PC', Size(1536, 730)), ('Handy', Size(390, 844))]) {
      testWidgets('$name: Von der Startseite zum Kalender, das Blatt hält bis zur ersten Aufgabe, dann kommt die Rückseite', (t) async {
        final state = await starte(t, Routes.start, groesse: groesse);
        await t.tap(find.byKey(const ValueKey('zum-kalender')));
        await warte(t);
        expect(pfad(t), Routes.heute);
        final blatt = find.byType(Abreisskalender);
        final ort = t.getCenter(blatt) + const Offset(0, 20);
        if (groesse.width < 600) {
          // Nach oben gewischt rollt die Seite, auch über dem Kalender.
          final vorher = t.getTopLeft(blatt).dy;
          await t.dragFrom(ort, const Offset(0, -120));
          await warte(t, 6);
          expect(t.getTopLeft(blatt).dy, lessThan(vorher - 60));
          await t.dragFrom(const Offset(195, 760), const Offset(0, 300));
          await warte(t, 6);
          expect(t.getTopLeft(blatt).dy, closeTo(vorher, 1));
        }
        await t.dragFrom(ort, const Offset(0, 260));
        await warte(t);
        expect(meta.kalender.blaetter, 0, reason: 'noch nichts erledigt');
        expect(find.text('Noch hält es. Erledige erst einen der drei Zettel.'), findsOneWidget);

        final zettel = Tagewerk.zettel(lookupL(const Locale('de')), meta);
        erledige(meta, zettel[1].id);
        await warte(t, 4);
        // Ein kleiner Ruck reicht nicht.
        await t.dragFrom(ort, const Offset(0, 40));
        await warte(t);
        expect(meta.kalender.blaetter, 0);
        await t.dragFrom(ort, const Offset(0, 320));
        await warte(t, 18);
        expect((meta.kalender.blaetter, meta.kalender.zuletzt), (1, '2027-01-09'));
        final fund = Kalenderblaetter.da!.funde.first;
        expect(find.text(fund.titel), findsOneWidget);
        expect(find.byKey(const ValueKey('kal-warum')), findsNothing);
        final wer = find.byKey(ValueKey('kal-wer-${fund.richtig}'));
        await t.ensureVisible(wer);
        await warte(t, 4);
        await t.tap(wer);
        await warte(t);
        expect(find.text(fund.warum), findsOneWidget);
        expect(meta.kalender.richtig, {0});
        // Ein zweiter Tipp ändert nichts mehr.
        await t.tap(find.byKey(ValueKey('kal-wer-${(fund.richtig + 1) % 3}')), warnIfMissed: false);
        await warte(t, 4);
        expect(meta.kalender.antwort(0), fund.richtig);

        await t.ensureVisible(find.byKey(const ValueKey('kal-buch')));
        await warte(t, 4);
        await t.tap(find.byKey(const ValueKey('kal-buch')));
        await warte(t);
        expect(find.byKey(const ValueKey('kal-fach-0')), findsOneWidget);
        expect(find.byKey(const ValueKey('kal-fach-1')), findsNothing);
        expect(t.takeException(), isNull);
        await schluss(t, state);
      });
    }

    testWidgets('Ein Zettel führt in sein Spiel und von dort zurück an die Wand', (t) async {
      final state = await starte(t, Routes.heute);
      final erster = Tagewerk.zettel(lookupL(const Locale('de')), meta).first;
      await t.tap(find.byKey(ValueKey('werk-${erster.id}')));
      await warte(t);
      expect(pfad(t), '${erster.ziel}${erster.ziel.contains('?') ? '&' : '?'}aus=heute');
      // Manche Spiele gehen erst auf ihre eigene Übersicht zurück.
      for (var i = 0; i < 3 && pfad(t) != Routes.heute; i++) {
        await t.binding.handlePopRoute();
        await warte(t);
      }
      expect(pfad(t), Routes.heute);
      await schluss(t, state);
    });

    testWidgets('Wer Tage verpasst hat, sieht den Kalender nachblättern und verliert nichts', (t) async {
      final state = await starte(
        t,
        Routes.heute,
        vorher: (m) => m.kalender
          ..merkeAbgerissen('2027-01-05')
          ..merkeGesehen('2027-01-05'),
      );
      await warte(t, 40);
      expect(meta.kalender.blaetter, 1);
      expect(meta.kalender.gesehen, '2027-01-09');
      final oben = t.widgetList<Kalenderblatt>(find.byType(Kalenderblatt)).last;
      expect(oben.tag, DateTime(2027, 1, 9));
      expect(t.takeException(), isNull);
      await schluss(t, state);
    });

    testWidgets('Mit doppelter Schrift am kleinen Handy läuft nichts über', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final state = await starte(
        t,
        Routes.heute,
        groesse: const Size(320, 568),
        vorher: (m) {
          for (var i = 1; i < 9; i++) {
            m.kalender.merkeAbgerissen('2027-01-0$i');
          }
          erledige(m, Tagewerk.zettel(lookupL(const Locale('de')), m).first.id);
        },
      );
      expect(t.takeException(), isNull);
      for (final knopf in ['kal-abreissen', 'kal-buch', 'kal-aufgaben']) {
        await t.ensureVisible(find.byKey(ValueKey(knopf)));
        await warte(t, 4);
        await t.tap(find.byKey(ValueKey(knopf)));
        await warte(t);
        expect(t.takeException(), isNull, reason: knopf);
      }
      await schluss(t, state);
    });
  });
}
