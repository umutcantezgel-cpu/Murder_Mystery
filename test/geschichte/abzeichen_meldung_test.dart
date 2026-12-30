import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/abzeichen_meldung.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Das Nachtradio hat so viele Folgen, wie die Meldung glaubt', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect((await Radiofolge.laden()).map((f) => f.gehoert), [for (var i = 1; i <= AbzeichenMeldung.radiofolgen; i++) 'folge_$i']);
  });

  Future<void> starte(WidgetTester t, MetaStore meta, Size groesse) async {
    t.view
      ..physicalSize = groesse
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MordakteApp(app: AppState(meta: meta, scenarios: const {}), initialLocation: Routes.profile));
    await t.pump(AbzeichenMeldung.zumStart);
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> beende(WidgetTester t) async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  }

  for (final (name, groesse) in const [('Handy', Size(360, 740)), ('PC', Size(1280, 800))]) {
    testWidgets('Ein neues Abzeichen meldet sich einmal und geht wieder: $name', (t) async {
      final meta = MetaStore.memory()..name = 'Test';
      // Was es vor dieser Fassung gab, meldet sich nicht.
      meta.setzeGeschichte(Abzeichen.gericht.tat);
      await starte(t, meta, groesse);
      expect(find.byType(AbzeichenSchild), findsNothing);
      expect(meta.gemeldet, {'gericht'});

      meta.setzeGeschichte(Abzeichen.phantom.tat);
      await t.pump(AbzeichenMeldung.danach);
      await t.pump(const Duration(milliseconds: 500));
      expect(t.widget<AbzeichenSchild>(find.byType(AbzeichenSchild)).abzeichen, Abzeichen.phantom);
      expect(Rect.fromLTWH(0, 0, groesse.width, groesse.height).contains(t.getRect(find.byType(AbzeichenSchild)).bottomRight), isTrue);
      expect(t.takeException(), isNull);

      await t.pump(AbzeichenMeldung.dauer);
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(AbzeichenSchild), findsNothing);

      // Was eine Seite selbst zeigt, kommt nicht noch einmal.
      expect(neueAbzeichen(meta, () => meta.setzeGeschichte(Abzeichen.reihum.tat)), {Abzeichen.reihum});
      await t.pump(AbzeichenMeldung.danach);
      await t.pump(const Duration(milliseconds: 500));
      expect(find.byType(AbzeichenSchild), findsNothing);
      await beende(t);
    });
  }

  testWidgets('Mehrere kommen nacheinander, höchstens drei', (t) async {
    final meta = MetaStore.memory()..name = 'Test';
    await starte(t, meta, const Size(1280, 800));
    for (final a in const [Abzeichen.phantom, Abzeichen.gericht, Abzeichen.ablage, Abzeichen.reihum]) {
      meta.setzeGeschichte(a.tat);
    }
    await t.pump(AbzeichenMeldung.danach);
    final gesehen = <Abzeichen>[];
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(seconds: 1));
      gesehen.addAll([for (final s in t.widgetList<AbzeichenSchild>(find.byType(AbzeichenSchild))) s.abzeichen]);
      await t.pump(AbzeichenMeldung.dauer - const Duration(seconds: 1));
    }
    expect(gesehen, hasLength(AbzeichenMeldung.hoechstens));
    expect(meta.gemeldet, {'phantom', 'gericht', 'ablage', 'reihum'});
    await beende(t);
  });
}
