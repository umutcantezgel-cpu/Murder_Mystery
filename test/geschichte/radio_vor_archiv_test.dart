// Nach einer Akte läuft erst das Nachtradio, dann kommt das Archivkapitel, das von der Sendung spricht.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> oeffne(WidgetTester t, String ort, MetaStore meta) async {
    t.view.physicalSize = const Size(1280, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpWidget(MordakteApp(app: AppState(meta: meta..name = 'Test', scenarios: const {}), initialLocation: ort));
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('Die Folge steht vor dem Archivkapitel und führt danach dorthin', (t) async {
    final verzeichnis = (await t.runAsync(Ermittlungen.verzeichnis))!;
    final folge = (await t.runAsync(Radiofolge.laden))!.first;
    final meta = MetaStore.memory();
    final vorher = verzeichnis.kapitel.takeWhile((k) => k != folge.ab).toList();
    for (final k in vorher) {
      meta.schliesseErmittlung(k, sterne: 3, minuten: 40);
    }

    await oeffne(t, Routes.geschichte, meta);
    expect(find.byKey(ValueKey('radio-${folge.nr}')), findsNothing, reason: 'Die Akte ist noch offen');

    meta.schliesseErmittlung(folge.ab, sterne: 3, minuten: 40);
    await oeffne(t, Routes.geschichte, meta);
    final archiv = verzeichnis.danach(folge.ab)!;
    final radio = find.byKey(ValueKey('radio-${folge.nr}'));
    // Nach der Akte zeigt die Übersicht von selbst den Teil mit dem nächsten Kapitel.
    expect(radio, findsOneWidget);
    expect(t.getTopLeft(radio).dy, lessThan(t.getTopLeft(find.byKey(ValueKey('kapitel-$archiv'))).dy));

    await oeffne(t, Routes.geschichteRadio(folge.nr), meta);
    expect(find.text('Nächstes Kapitel'), findsNothing);
    meta.setzeGeschichte(folge.gehoert);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Nächstes Kapitel'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
