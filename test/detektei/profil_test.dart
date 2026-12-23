// Profil (/profile): der eigene Detektiv groß im Raum, dazu vier Reiter. „Detektiv“ mit Kleidung, Gesicht, Haaren
// und Klassen (mit ihrer Wirkung auf der Karte des Abends), „Erfolge“ mit Dienstakte und Medaillen, „Musik“ und
// „Einstellungen“. Was man antippt, trägt die Figur sofort; der Name lässt sich ändern. Kein Überlauf bei 320 und
// 390 px, auch mit doppelter Schrift.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/nacht_seite.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/klang/klang.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<(AppState, MetaStore)> oeffnen(WidgetTester tester, {double breite = 390, double schrift = 1}) async {
    tester.view.physicalSize = Size(breite, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = schrift;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final meta = MetaStore.memory()..name = 'Test';
    final state = AppState(meta: meta, scenarios: const {});
    await tester.runAsync(() async {
      // Echte Ladezeit für die Kampagne (siehe akte_seite_test): Das Profil nennt die Akten mit Klassen.
      await AktenKatalog.laden();
      await tester.pumpWidget(MordakteApp(app: state, initialLocation: Routes.profile));
    });
    for (var i = 0; i < 100 && find.textContaining('Spuk im Schlosskeller', skipOffstage: false).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    return (state, meta);
  }

  Future<void> tippe(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pump();
    await tester.tap(f);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Future<void> reiter(WidgetTester tester, String name) =>
      tippe(tester, find.descendant(of: find.byKey(const ValueKey('profil-reiter')), matching: find.text(name)));

  Finder fach(int i) => find.byKey(ValueKey('fach-$i'));

  for (final breite in [320.0, 390.0]) {
    for (final schrift in [1.0, 2.0]) {
      testWidgets('Profil: $breite px, Schrift $schrift, ohne Überlauf', (tester) async {
        final (state, _) = await oeffnen(tester, breite: breite, schrift: schrift);
        void stehtDa(List<String> texte) {
          for (final text in texte) {
            expect(find.text(text, skipOffstage: false), findsWidgets, reason: text);
          }
          expect(tester.takeException(), isNull, reason: '$texte');
        }

        stehtDa(['Profil', 'Test', 'Hüte', 'Mäntel', 'Schal', 'Zurück']);
        await tippe(tester, fach(1));
        stehtDa(['Züge', 'Hautton', 'Bart', 'Brille']);
        await tippe(tester, fach(2));
        stehtDa(['Frisur', 'Haarfarbe']);
        await tippe(tester, fach(3));
        stehtDa(['Profiler']);
        await reiter(tester, 'Erfolge');
        stehtDa(['Dienstakte', 'Medaillen']);
        await reiter(tester, 'Musik');
        stehtDa(['Plattenkiste']);
        await reiter(tester, 'Einstellungen');
        stehtDa(['Ton', 'Erzähler', 'Geräusche', 'Atmosphäre']);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        state.dispose();
      });
    }
  }

  testWidgets('Ton: die Regler stellen Musik, Stimme, Geräusche und Atmosphäre, aus sperrt sie', (tester) async {
    final (state, _) = await oeffnen(tester);
    await reiter(tester, 'Einstellungen');
    final k = Klang.instanz;
    final vorher = k.lautstaerke.value;
    final musik = k.musikLautstaerke.value;
    final stimme = k.stimmeLautstaerke.value;
    addTearDown(() => k.setzeLautstaerke(effekte: vorher.$1, atmosphaere: vorher.$2, musik: musik, stimme: stimme));
    final regler = find.byType(Slider, skipOffstage: false);
    expect(regler, findsNWidgets(4));
    await tester.ensureVisible(regler.first);
    await tester.pump(const Duration(milliseconds: 300));
    // Ganz nach links: die Musik verstummt, der Rest bleibt; dann Stimme und Geräusche.
    await tester.drag(regler.first, const Offset(-600, 0));
    await tester.pump();
    expect(k.musikLautstaerke.value, 0);
    expect(k.lautstaerke.value, vorher);
    await tester.drag(regler.at(1), const Offset(-600, 0));
    await tester.pump();
    expect(k.stimmeLautstaerke.value, 0);
    expect(k.lautstaerke.value, vorher);
    await tester.drag(regler.at(2), const Offset(-600, 0));
    await tester.pump();
    expect(k.lautstaerke.value.$1, 0);
    expect(k.lautstaerke.value.$2, vorher.$2);
    await tester.drag(regler.last, const Offset(600, 0));
    await tester.pump();
    expect(k.lautstaerke.value.$2, 1);
    expect(tester.widget<Slider>(regler.first).onChanged, isNotNull);
    await k.schalten(false);
    await tester.pump();
    expect(tester.widget<Slider>(regler.first).onChanged, isNull, reason: 'Ton aus: Regler gesperrt');
    await k.schalten(true);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Eine Klasse antippen wählt sie, Rang und Name darüber ziehen mit', (tester) async {
    final (state, meta) = await oeffnen(tester);
    await tippe(tester, fach(3));
    expect(meta.loadout.cls, 'forensic');
    await tippe(tester, find.byKey(const ValueKey('klasse-profiler')));
    expect(meta.loadout.cls, 'profiler');
    expect(tester.widget<Text>(find.byKey(const ValueKey('profil-klasse'), skipOffstage: false)).data, 'Profiler');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Was man antippt, trägt der eigene Detektiv sofort, und es bleibt gespeichert', (tester) async {
    final (state, meta) = await oeffnen(tester);
    LookDef ich() => tester.widget<Buesten>(find.byType(Buesten, skipOffstage: false)).looks.single;
    final vorher = ich();
    await tippe(tester, find.byKey(const ValueKey('hut-cap')));
    expect(ich().hat, 'cap');
    expect((ich().skin, ich().hair, ich().feature), (vorher.skin, vorher.hair, vorher.feature), reason: 'Unter dem neuen Hut steckt derselbe Mensch');
    await tippe(tester, fach(1));
    await tippe(tester, find.byKey(const ValueKey('bart-2')));
    await tippe(tester, find.byKey(const ValueKey('haut-5')));
    await tippe(tester, fach(2));
    await tippe(tester, find.byKey(const ValueKey('frisur-locken')));
    expect((ich().skin, ich().feature), (Gesicht.haeute[5], 'Locken, Vollbart, ohne Brille, Schal'));
    await tippe(tester, fach(0));
    await tippe(tester, find.byKey(const ValueKey('hut-top')));
    expect(ich().hat, 'cap', reason: 'Der Zylinder ist erst ab einem höheren Rang zu haben');
    final wieder = Loadout.fromJson(meta.loadout.toJson());
    expect(wieder.gesicht.toJson(), meta.loadout.gesicht.toJson());
    // Alte Spielstände kennen kein Gesicht, kaputte Werte fallen auf die Vorgabe zurück.
    expect(Loadout.fromJson({'cls': 'profiler', 'coat': 1, 'hat': 'cap'}).gesicht.toJson(), const Gesicht().toJson());
    expect(Gesicht.fromJson({'haut': 99, 'frisur': 'irokese'}).toJson(), const Gesicht().toJson());
    await tippe(tester, find.byKey(const ValueKey('profil-wuerfeln')));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Klassen erklären ihre Wirkung auf der Karte des Abends, nicht die alte Engine (M6)', (tester) async {
    final (state, _) = await oeffnen(tester);
    await tippe(tester, fach(3));
    for (final text in [
      'Spurenblick: Suchstellen und Erkundungsorte leuchten schon von weitem.',
      'Menschenkenner: Du siehst Gesprächspartner und ihre Stimmung sofort.',
      'Ortskundig: Türen, verschlossene Türen und Treppen sind umrandet.',
      'Gerüchte: Im Vorbeigehen schnappst du Gerüchte auf.',
      'Laufschritt: Du läufst auf der Karte schneller.',
    ]) {
      expect(find.text(text, skipOffstage: false), findsOneWidget, reason: text);
    }
    expect(find.text('Diese Fähigkeit ändert nie Fakten, Punkte oder Würfel.', skipOffstage: false), findsOneWidget);
    for (final alt in ['Vier statt drei Herzen.', 'Erkennt Lügen im Verhör.', 'Wiederbelebt doppelt so schnell.']) {
      expect(find.text(alt, skipOffstage: false), findsNothing, reason: 'Text der klassischen Engine: $alt');
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Alle Akten haben Klassen: Das Profil nennt keine Ausnahmen (M6)', (tester) async {
    final (state, _) = await oeffnen(tester);
    final akten = await tester.runAsync(AktenKatalog.laden);
    expect([for (final a in akten!) if (!a.hat('klassen')) a.titel], isEmpty);
    expect(find.textContaining('Wirkt nur in', skipOffstage: false), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Name antippen öffnet die Karteikarte; Speichern ändert den Namen', (tester) async {
    final (state, meta) = await oeffnen(tester, breite: 320, schrift: 2);
    await tester.tap(find.text('Test'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Name ändern'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Marlowe');
    await tester.tap(find.text('Speichern'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(meta.name, 'Marlowe');
    expect(find.text('Name ändern'), findsNothing);
    expect(find.text('Marlowe'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });
}
