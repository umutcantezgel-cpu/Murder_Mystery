// Das Titelbild am Rechner: Jede Taste und jeder Klick führt in die Detektei, Vollbild und Lautstärke nicht.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/beschattung/auftrag.dart';
import 'package:mordakte/detektei/akte_bausteine.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/filmplakat.dart';
import 'package:mordakte/detektei/titelbild.dart';
import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/karten/katalog_laden.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_core/runden.dart' show AbendErgebnis, KartenKatalog;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late KartenKatalog katalog;
  // Einmal in echter Zeit laden: Der gemerkte Katalog bliebe sonst in der Uhr des ersten Tests hängen.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    katalog = await ladeKartenKatalog();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> oeffne(WidgetTester t, {Size groesse = const Size(1280, 800), MetaStore? meta, String ort = Routes.titel}) async {
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(AktenKatalog.laden);
    await t.runAsync(Geschichte.laden);
    await t.runAsync(Einsaetze.kennungen);
    await t.runAsync(Beschattungen.kennungen);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(
      MordakteApp(
        app: AppState(meta: (meta ?? MetaStore.memory())..name = 'Test', scenarios: const {}),
        initialLocation: ort,
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> warte(WidgetTester t) async {
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  testWidgets('Die Vorschau wechselt durch alle Akten', (t) async {
    for (final g in const [Size(1280, 800), Size(1024, 700), Size(2560, 1080)]) {
      await oeffne(t, groesse: g);
      final akten = (await t.runAsync(AktenKatalog.laden))!;
      final gesehen = <String>{};
      for (var i = 0; i < akten.length; i++) {
        gesehen.add(t.widget<MAktentitel>(find.byType(MAktentitel).last).titel);
        await t.pump(TitelbildSeite.takt);
        await t.pump(const Duration(seconds: 1));
      }
      expect(gesehen, {for (final a in akten) a.titel}, reason: '$g');
      expect(find.text('Mordakte'), findsOneWidget);
      expect(t.takeException(), isNull);
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Taste und Klick führen in die Detektei, Vollbild und Umschalt nicht', (t) async {
    await oeffne(t);
    for (final k in [LogicalKeyboardKey.f11, LogicalKeyboardKey.shiftLeft, LogicalKeyboardKey.audioVolumeUp]) {
      await t.sendKeyEvent(k);
      await warte(t);
      expect(find.byType(TitelbildSeite), findsOneWidget, reason: k.debugName);
    }
    for (final k in [LogicalKeyboardKey.enter, LogicalKeyboardKey.escape, LogicalKeyboardKey.keyM, null]) {
      await oeffne(t);
      k == null ? await t.tapAt(const Offset(200, 700)) : await t.sendKeyEvent(k);
      await warte(t);
      expect(find.byType(DetekteiSeite), findsOneWidget, reason: k?.debugName ?? 'Klick');
      expect(find.byType(TitelbildSeite), findsNothing, reason: k?.debugName ?? 'Klick');
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Nach einem Abend stehen Haken und bestes Ergebnis beim Film', (t) async {
    final meta = MetaStore.memory()..initKarten(katalog);
    void abend(String id, String akte, String ende, int punkte) => meta.verbucheAbend(
      abendId: id,
      katalog: katalog,
      punkte: punkte,
      ergebnis: AbendErgebnis(akte: akte, salz: id, spielerId: 'me', rolle: 'klasse:forensic', pfad: 'x', anklageRichtig: ende == 'ende_meister', ende: ende),
    );
    abend('a', 'schlosskeller', 'ende_justizirrtum', 5);
    abend('b', 'schlosskeller', 'ende_meister', 8);
    abend('c', 'ravensmoor', 'ende_justizirrtum', 4);
    DetekteiSeite.zuletzt = 'schlosskeller';
    await oeffne(t, meta: meta, ort: Routes.detektei);
    await warte(t);
    expect(find.text('Gelöst, am besten 8 von 9'), findsOneWidget);
    expect([for (final p in t.widgetList<Filmplakat>(find.byType(Filmplakat, skipOffstage: false))) if (p.geloest) p.akte], ['schlosskeller']);
    await t.tap(find.byKey(const ValueKey('plakat-ravensmoor')));
    await warte(t);
    expect(find.text('4 von 9 Punkten'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Gelöst ist eine Akte nur mit richtigem Ende, ohne Bewegung steht das Titelbild still', (t) async {
    expect(akteGeloest(null), isFalse);
    expect(akteGeloest(const AkteStand(gespielt: 1, enden: ['ende_fehlurteil'])), isFalse);
    expect(akteGeloest(const AkteStand(gespielt: 1, enden: ['ende_meister'])), isTrue);
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await oeffne(t);
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(find.byType(DetekteiSeite), findsOneWidget);
  });
}
