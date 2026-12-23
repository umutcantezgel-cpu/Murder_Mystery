import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/kapitelwand.dart';

import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Zu jedem Kapitel gibt es ein Foto', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final fehlt = [for (final k in (await Ermittlungen.verzeichnis()).kapitel) if (!File(Kapitelbild.pfad(k)).existsSync()) k];
    expect(fehlt, isEmpty, reason: 'AKTE=<akte> flutter test tool/bild/kapitelbilder_test.dart, dann bash tool/bild/kapitelbilder.sh <kapitel>');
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
    await t.tap(find.text('Noch einmal ermitteln'));
    await warte();
    expect(GoRouter.of(t.element(find.byType(Navigator).first)).state.uri.toString(), Routes.ermittlungVon(kapitel[1]));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });
}
