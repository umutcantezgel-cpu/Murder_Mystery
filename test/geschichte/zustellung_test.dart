// Jede Zustellung lässt sich zu Ende bringen: Spuren lesen, Fragen beantworten, Aufgaben anfassen, Walter losschicken.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/geschichte/zustellung.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Jede Zustellung kommt an', (t) async {
    t.view.physicalSize = const Size(1280, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> ruhe([int n = 3]) async {
      for (var i = 0; i < n; i++) {
        await t.pump(const Duration(milliseconds: 400));
      }
    }

    final alle = (await t.runAsync(Zustellung.laden))!;
    for (final z in alle) {
      final meta = MetaStore.memory()..name = 'Test';
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpWidget(MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.geschichtePost(z.id)));
      for (var i = 0; i < 4; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await ruhe(1);
      }
      for (var i = 0; i < z.spuren.length; i++) {
        await t.tap(find.byKey(ValueKey('spur-$i')));
        await ruhe(1);
      }
      for (final (i, s) in z.schritte.indexed) {
        final blatt = find.byKey(ValueKey('schritt-$i'));
        expect(blatt, findsOneWidget, reason: '${z.id}: Schritt ${i + 1} fehlt');
        if (s.frage case final f?) {
          await t.tap(find.descendant(of: blatt, matching: find.byKey(ValueKey('antwort-${f.loesung}'))));
          await ruhe(1);
          await t.tap(find.descendant(of: blatt, matching: find.byIcon(Icons.search_rounded)));
        } else {
          final knopf = find.descendant(of: blatt, matching: find.byKey(const ValueKey('anfassen')));
          await t.tap(knopf);
          await ruhe();
          // Zurück und noch einmal hinein: Ohne Ergebnis bleibt der Schritt offen.
          t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onZurueck!();
          await ruhe();
          expect(meta.geschichteGetan(z.schritt(i)), isFalse);
          await t.tap(knopf);
          await ruhe();
          expect(t.takeException(), isNull, reason: '${z.id}: Schritt ${i + 1}');
          t.widget<HandgriffSzene>(find.byType(HandgriffSzene)).onFertig(const HandgriffErgebnis(geschafft: true, guete: 3));
        }
        await ruhe();
        expect(meta.geschichteGetan(z.schritt(i)), isTrue, reason: '${z.id}: Schritt ${i + 1}');
      }
      await t.tap(find.text('Walter losschicken'));
      await ruhe();
      expect(meta.geschichteGetan(z.zugestellt), isTrue);
      expect(find.byKey(const ValueKey('post-antwort')), findsOneWidget);
    }
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 20));
  });
}
