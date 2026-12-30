import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/nachtradio.dart';
import 'package:mordakte/geschichte/zustellung.dart';
import 'package:mordakte/hotel/stand.dart';
import 'package:mordakte/kasse/kasse_seite.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stammrunde/stand.dart' show Vorhaben;
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/werk.dart' show Seite;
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

  test('Auch Altstadt, Nacht und Spieltisch zählen mit', () {
    final m = MetaStore.memory()..name = 'Test';
    ({int da, int von}) von(Abzeichen a) => abzeichenStand(m, kapitel: const [])[a]!;
    expect([for (final a in Abzeichen.values) if (a.gruppe == Abzeichengruppe.stadt || a.gruppe == Abzeichengruppe.tisch) von(a).da], everyElement(0));

    m.sichereAltstadt({
      'erledigt': ['a', 'b'],
      'motive': ['x'],
      'kanal': {'gefunden': ['k1', 'k2', 'k3']},
      'schach': {'bilanz': {'berta': [0, 2, 0], 'karl': [1, 0, 0]}},
    });
    expect([for (final a in const [Abzeichen.gefallen, Abzeichen.album, Abzeichen.magnet, Abzeichen.matt]) von(a)], [(da: 2, von: 20), (da: 1, von: 40), (da: 3, von: 25), (da: 1, von: 1)]);

    for (var i = 0; i < 3; i++) {
      m.alibi.merkeEnde('2026-12-2$i');
      m.geruecht.merkeEnde('2026-12-2$i');
    }
    m
      ..setzeGeschichte(Abzeichen.reihum.tat)
      ..hotel.merke(1, 3)
      ..hotel.merke(Hotelstand.letzter, 3)
      ..unruh.merke('h1', 2)
      ..unruh.lies(0, Seite.values);
    expect([for (final a in const [Abzeichen.gelogen, Abzeichen.schlagzeile, Abzeichen.regal, Abzeichen.portier, Abzeichen.schluessel, Abzeichen.hausfriede, Abzeichen.briefpaar]) von(a).da], [3, 3, 4, 2, 1, 1, 2]);
    // Die Zahlen in den Texten stimmen noch.
    expect((von(Abzeichen.hausfriede).von, von(Abzeichen.briefpaar).von, von(Abzeichen.hinterzimmer).von), (Bauplan.haus.length, Bauplan.haus.length * 2, Vorhaben.values.length));
    expect(von(Abzeichen.orkan), (da: 0, von: 12));
  });

  test('Oben steht, wem am wenigsten fehlt', () {
    final m = MetaStore.memory()..name = 'Test';
    List<Abzeichen> nah() => fastGeschafft(abzeichenStand(m, kapitel: const ['ravensmoor_01']));
    expect(nah(), [Abzeichen.schrank, Abzeichen.ankunft, Abzeichen.donner]);
    m
      ..alibi.merkeEnde('2026-12-20')
      ..alibi.merkeEnde('2026-12-21')
      ..geruecht.merkeEnde('2026-12-21');
    expect(nah(), [Abzeichen.gelogen, Abzeichen.regal, Abzeichen.schlagzeile]);
  });

  testWidgets('Ein Abzeichen führt dorthin, wo es das gibt, und von dort wieder zurück', (t) async {
    t.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MordakteApp(app: AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {}), initialLocation: Routes.geschichteAbzeichenAusProfil));
    Future<void> warte() async {
      for (var i = 0; i < 6; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
        await t.pump(const Duration(milliseconds: 300));
      }
    }

    await warte();
    final regal = find.text('Einmal quer durchs Regal');
    await t.ensureVisible(regal);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(regal);
    await warte();
    expect(find.byType(KasseSeite), findsOneWidget);
    GoRouter.of(t.element(find.byType(KasseSeite))).go(Routes.detektei);
    await warte();
    expect(t.widget<AbzeichenSeite>(find.byType(AbzeichenSeite)).zurueck, Routes.profilErfolge);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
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
      expect(find.byType(Dienstmarke, skipOffstage: false), findsNWidgets(Abzeichen.values.length + 3)); // drei stehen oben unter „Fast geschafft“
      expect([for (final m in t.widgetList<Dienstmarke>(find.byType(Dienstmarke, skipOffstage: false))) if (m.da) m.abzeichen], [Abzeichen.schrank, Abzeichen.sterne]);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 1));
    });
  }
}
