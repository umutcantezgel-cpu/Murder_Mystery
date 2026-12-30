import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/stil/kino.dart' show Kulissenbild;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/rueckblick.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/kapitelwand.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/geschichte/zustellung.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

void main() {
  setUpAll(() async {
    await ladeSchriften();
    // Einmal vorab: Was in der Uhr eines Tests geladen wird, käme im nächsten nie an.
    await (Ermittlungen.verzeichnis(), Geschichte.laden(), Radiofolge.laden(), Zustellung.laden()).wait;
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Zu jedem Kapitel gibt es ein Foto', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fehlt = [for (final k in (await Ermittlungen.verzeichnis()).kapitel) if (!File(Kapitelbild.pfad(k)).existsSync()) k];
    expect(fehlt, isEmpty, reason: 'AKTE=<akte> flutter test tool/bild/kapitelbilder_test.dart, dann bash tool/bild/kapitelbilder.sh <kapitel>');
  });

  test('Hinter dem Titel jedes Kapitels steht sein eigener Ort', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fehlt = [for (final k in (await Ermittlungen.verzeichnis()).kapitel) if (k.startsWith('geschichte_') && !File(Kulissenbild.pfad(k, 1)).existsSync()) k];
    expect(fehlt, isEmpty, reason: 'bash tool/bild/titelkulissen.sh <kapitel>');
  });

  testWidgets('Ein Foto antippen nimmt es in die Hand, der Knopf darunter öffnet das Kapitel', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> warte() async {
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 300));
      }
    }

    final kapitel = (await t.runAsync(Ermittlungen.verzeichnis))!.kapitel;
    final meta = MetaStore.memory()..name = 'Test';
    // Mitten im zweiten Teil: zwei Kapitel gelöst, das dritte ist dran, das vierte noch dunkel.
    for (final k in kapitel.take(3)) {
      meta.schliesseErmittlung(k, sterne: 2, minuten: 40);
    }
    await t.pumpWidget(MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.geschichte));
    await warte();
    Finder foto(int i) => find.byKey(ValueKey('kapitel-${kapitel[i]}'));
    expect(find.descendant(of: foto(1), matching: find.byIcon(Icons.star_rounded)), findsNWidgets(2));
    expect(find.descendant(of: foto(3), matching: find.text('Als Nächstes')), findsOneWidget);

    await t.ensureVisible(foto(4));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(foto(4), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(Fotoabzug), findsNothing, reason: 'Noch versiegelt');

    await t.ensureVisible(foto(1));
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(foto(1));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(Fotoabzug), findsOneWidget);
    // Gelöste Kapitel laufen auf Wunsch noch einmal als Filmstreifen durch.
    await t.ensureVisible(find.text('Was bisher geschah'));
    await t.tap(find.text('Was bisher geschah'));
    await warte();
    expect(find.byType(RueckblickFenster), findsOneWidget);
    await t.tap(find.text('Überspringen'));
    await warte();
    expect(find.byType(RueckblickFenster), findsNothing);
    expect(find.byType(Fotoabzug), findsOneWidget, reason: 'Danach liegt wieder das Foto da');
    await t.ensureVisible(find.text('Noch einmal ermitteln'));
    await t.tap(find.text('Noch einmal ermitteln'));
    await warte();
    expect(GoRouter.of(t.element(find.byType(Navigator).first)).state.uri.toString(), Routes.ermittlungVon(kapitel[1]));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });

  for (final (kuerzel, wort) in const [('de', 'Personenkartei'), ('en', 'Card Index')]) {
    testWidgets('Die Kopfzeile passt in jedes Fenster: $kuerzel', (t) async {
      t.view.devicePixelRatio = 1;
      sprache.value = kuerzel;
      addTearDown(t.view.reset);
      addTearDown(() => sprache.value = 'de');
      // Am Handy stehen die Fächer im Blatt, sobald ein Kapitel gelöst ist.
      final meta = MetaStore.memory()
        ..name = 'Test'
        ..schliesseErmittlung('geschichte_01', sterne: 2, minuten: 60);
      await t.pumpWidget(MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.geschichte));
      for (final breite in const [360.0, 900.0, 1000.0, 1080.0, 1120.0, 1280.0, 1464.0, 1920.0]) {
        t.view.physicalSize = Size(breite, breite < 600 ? 760 : breite * 0.6);
        for (var i = 0; i < 4; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
          await t.pump(const Duration(milliseconds: 300));
        }
        expect(t.takeException(), isNull, reason: 'Fenster $breite');
        expect(find.byIcon(Icons.contact_page_outlined), findsOneWidget, reason: 'Fenster $breite');
      }
      expect(find.text(wort), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
