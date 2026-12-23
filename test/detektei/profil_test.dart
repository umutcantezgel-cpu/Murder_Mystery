// Profil (/profile) als Personalakte: Dienstausweis, Dienstakte, Klassen als Karteikarten
// mit ihrer Wirkung auf der Karte des Abends (und in welchen Akten sie wirkt), Garderobe,
// Erfolge, Ton und Plattenkiste; der Name lässt sich auf der Karteikarte ändern. Kein Überlauf bei 320 und
// 390 px, auch mit doppelter Schrift.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/klang/klang.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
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

  for (final breite in [320.0, 390.0]) {
    for (final schrift in [1.0, 2.0]) {
      testWidgets('Profil: $breite px, Schrift $schrift, ohne Überlauf', (tester) async {
        final (state, _) = await oeffnen(tester, breite: breite, schrift: schrift);
        for (final text in ['Profil', 'Dienstausweis', 'Test', 'Dienstakte', 'Klassen', 'Hüte', 'Mäntel', 'Erfolge', 'Ton', 'Musik', 'Erzähler', 'Geräusche', 'Atmosphäre', 'Plattenkiste']) {
          expect(find.text(text, skipOffstage: false), findsOneWidget, reason: text);
        }
        expect(find.text('Zurück'), findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
        state.dispose();
      });
    }
  }

  testWidgets('Ton: die Regler stellen Musik, Stimme, Geräusche und Atmosphäre, aus sperrt sie', (tester) async {
    final (state, _) = await oeffnen(tester);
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

  testWidgets('Eine Klasse antippen wählt sie und stempelt sie „Gewählt“', (tester) async {
    final (state, meta) = await oeffnen(tester);
    final gewaehlt = find.byWidgetPredicate((w) => w is MStempel && w.text == 'Gewählt', skipOffstage: false);
    expect(meta.loadout.cls, 'forensic');
    expect(gewaehlt, findsOneWidget, reason: 'Die gewählte Klasse trägt den Stempel');
    final profiler = find.text('Profiler', skipOffstage: false);
    await tester.ensureVisible(profiler);
    await tester.tap(profiler);
    await tester.pump(const Duration(milliseconds: 600));
    expect(meta.loadout.cls, 'profiler');
    expect(gewaehlt, findsOneWidget, reason: 'Der Stempel wandert mit der Wahl');
    expect((tester.getRect(gewaehlt).center.dy - tester.getRect(profiler.last).center.dy).abs(), lessThan(60), reason: 'Der Stempel liegt auf der Karte des Profilers');
    expect(profiler, findsNWidgets(2), reason: 'Auch der Dienstausweis nennt jetzt die Klasse');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Klassen erklären ihre Wirkung auf der Karte des Abends, nicht die alte Engine (M6)', (tester) async {
    final (state, _) = await oeffnen(tester);
    for (final text in [
      'Spurenblick: Suchstellen und Erkundungsorte leuchten schon von weitem.',
      'Menschenkenner: Du siehst Gesprächspartner und ihre Stimmung sofort.',
      'Ortskundig: Türen, verschlossene Türen und Treppen sind umrandet.',
      'Gerüchte: Im Vorbeigehen schnappst du Gerüchte auf.',
      'Laufschritt: Du läufst auf der Karte schneller.',
    ]) {
      expect(find.text(text, skipOffstage: false), findsOneWidget, reason: text);
    }
    expect(find.text('Diese Fähigkeit ändert nie Fakten, Punkte oder Würfel.', skipOffstage: false), findsNWidgets(5));
    for (final alt in ['Vier statt drei Herzen.', 'Erkennt Lügen im Verhör.', 'Wiederbelebt doppelt so schnell.']) {
      expect(find.text(alt, skipOffstage: false), findsNothing, reason: 'Text der klassischen Engine: $alt');
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Das Profil sagt, in welchen Akten die Fähigkeiten wirken (M6)', (tester) async {
    final (state, _) = await oeffnen(tester);
    final akten = await tester.runAsync(AktenKatalog.laden);
    final mit = [for (final a in akten!) if (a.hat('klassen')) a.titel];
    expect(mit, ['Spuk im Schlosskeller', 'Sendeschluss 1961', 'Mord im Abendfrieden', 'Das rote Siegel']);
    expect(find.text('Wirkt nur in diesen Akten: ${mit.join(', ')}.', skipOffstage: false), findsOneWidget);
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
