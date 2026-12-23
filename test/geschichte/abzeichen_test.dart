import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/geschichte/zustellung.dart';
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

  test('Kapitel, Sterne und Taten zählen', () {
    final kapitel = [for (final a in ['geschichte', 'siegel', 'ravensmoor']) for (var i = 1; i <= 3; i++) '${a}_0$i'];
    final m = MetaStore.memory()..name = 'Test';
    expect(verlieheneAbzeichen(m, kapitel), isEmpty);

    // Die Archivkapitel sind keine Akte.
    for (final k in kapitel.take(3)) {
      m.schliesseErmittlung(k, sterne: 2, minuten: 40);
    }
    expect(verlieheneAbzeichen(m, kapitel), {Abzeichen.schrank});

    for (final k in kapitel.skip(3).take(3)) {
      m.schliesseErmittlung(k, sterne: 3, minuten: 40);
    }
    expect(verlieheneAbzeichen(m, kapitel), {Abzeichen.schrank, Abzeichen.akte, Abzeichen.haelfte, Abzeichen.sterne});
    final stand = abzeichenStand(m, kapitel: kapitel, folgen: const ['folge_1', 'folge_2'], post: const ['post_a', 'post_b']);
    expect(stand[Abzeichen.himmel], (da: 15, von: 100));
    expect(stand[Abzeichen.ganz], (da: 6, von: 9));

    m
      ..setzeGeschichte(Abzeichen.verhoer.tat)
      ..setzeGeschichte('folge_1')
      ..setzeGeschichte('post_b');
    final danach = abzeichenStand(m, kapitel: kapitel, folgen: const ['folge_1', 'folge_2'], post: const ['post_a', 'post_b']);
    expect(danach[Abzeichen.verhoer], (da: 1, von: 1));
    expect(danach[Abzeichen.radio], (da: 1, von: 2));
    expect(danach[Abzeichen.post], (da: 1, von: 10));
  });

  for (final (name, groesse, skala) in const [('Handy', Size(360, 740), 1.0), ('Handy mit großer Schrift', Size(360, 740), 2.0), ('PC', Size(1280, 800), 1.0)]) {
    testWidgets('Die Seite zeigt alle Abzeichen: $name', (t) async {
      t.view
        ..physicalSize = groesse
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = skala;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final kapitel = (await t.runAsync(Ermittlungen.verzeichnis))!.kapitel;
      final meta = MetaStore.memory()..name = 'Test';
      meta.schliesseErmittlung(kapitel.first, sterne: 3, minuten: 40);
      await t.pumpWidget(MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.geschichteAbzeichen));
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 300));
      }
      expect(find.byType(Dienstmarke, skipOffstage: false), findsNWidgets(Abzeichen.values.length));
      expect([for (final m in t.widgetList<Dienstmarke>(find.byType(Dienstmarke, skipOffstage: false))) if (m.da) m.abzeichen], [Abzeichen.schrank, Abzeichen.sterne]);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
