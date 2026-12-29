// „Gesucht!“ über die echten Seiten: mit dem Handy an der Stirn, mit Tasten und mit einer Pause mittendrin.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/geraet/schwerkraft.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/gesucht/runde.dart';
import 'package:mordakte/gesucht/teile.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';
import 'gesucht_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  tearDown(() => Schwerkraft.statt = null);

  Future<MetaStore> zeige(WidgetTester t, {int? heute, Size groesse = const Size(360, 640)}) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory();
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(
          theme: buildMordakteTheme(),
          locale: const Locale('de'),
          supportedLocales: L.supportedLocales,
          localizationsDelegates: L.localizationsDelegates,
          home: GesuchtSeite(zurueck: '/', heute: heute, leute: gesichter(), vorrat: gesuchtvorrat(), saat: 1),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    return meta;
  }

  Finder k(String key) => find.byKey(ValueKey(key));
  Future<void> tippe(WidgetTester t, String key) async {
    await t.ensureVisible(k(key));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(k(key));
    await t.pump(const Duration(milliseconds: 100));
  }

  StirnrundeState runde(WidgetTester t) => t.state(find.byType(Stirnrunde));

  /// Lässt die Uhr ablaufen.
  Future<void> abwarten(WidgetTester t) async {
    for (var i = 0; i < 80 && k('gesucht-pruefen').evaluate().isEmpty; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(k('gesucht-pruefen'), findsOneWidget);
  }

  testWidgets('Das Riesenwort reißt kein Wort auseinander', (t) async {
    for (final (wort, breite) in const [('EIN SELFIE MACHEN', 356.0), ('AUF ZEHENSPITZEN SCHLEICHEN', 356.0), ('MIT MMMM', 300.0), ('MIT IIIIII', 300.0)]) {
      await t.pumpWidget(MaterialApp(home: Center(child: SizedBox(width: breite, height: 620, child: Riesenwort(wort)))));
      final absatz = t.renderObject<RenderParagraph>(find.descendant(of: find.byType(Riesenwort), matching: find.byType(RichText)));
      for (final w in wort.split(' ')) {
        final ab = wort.indexOf(w), kaesten = absatz.getBoxesForSelection(TextSelection(baseOffset: ab, extentOffset: ab + w.length));
        expect({for (final k in kaesten) k.top.round()}, hasLength(1), reason: '$w steht auf zwei Zeilen');
      }
    }
  });

  testWidgets('Ein ganzes Spiel mit dem Handy an der Stirn', (t) async {
    final handy = Handy();
    final meta = await zeige(t);
    await tippe(t, 'gesucht-runden-1');
    await tippe(t, 'gesucht-los');

    for (final nicken in const [3, 1]) {
      await tippe(t, 'gesucht-bereit-los');
      handy.halte(Handy.hand);
      await t.pump(const Duration(seconds: 3));
      expect(k('gesucht-wort'), findsNothing, reason: 'In der Hand geht es noch nicht los');
      handy.halte(Handy.aufrecht);
      await t.pump(const Duration(milliseconds: 950));
      await t.pump(const Duration(milliseconds: 2500));
      expect(k('gesucht-wort'), findsOneWidget);
      expect(t.widget<RotatedBox>(find.descendant(of: find.byType(Stirnrunde), matching: find.byType(RotatedBox)).first).quarterTurns, 1);
      for (var i = 0; i < nicken; i++) {
        final vorher = runde(t).begriff;
        handy.halte(Handy.boden);
        await t.pump(const Duration(milliseconds: 500));
        handy.halte(Handy.aufrecht);
        await t.pump(const Duration(milliseconds: 100));
        expect(runde(t).begriff, isNot(vorher));
      }
      handy.halte(Handy.decke);
      await t.pump(const Duration(milliseconds: 500));
      handy.halte(Handy.aufrecht);
      expect([for (final w in runde(t).treffer) w.richtig], [for (var i = 0; i < nicken; i++) true, false]);
      await abwarten(t);
      // Im letzten Augenblick rief es doch noch jemand.
      if (nicken == 3) await tippe(t, 'gesucht-treffer-4');
      await tippe(t, 'gesucht-eintragen');
    }
    expect(k('gesucht-steckbrief'), findsOneWidget);
    expect(find.text('wegen 4 Treffern an einem Abend'), findsOneWidget);
    expect(meta.gesucht.spiele, 1);
    expect(meta.gesucht.sterne, 3);
    await tippe(t, 'gesucht-nochmal');
    expect(k('gesucht-bereit'), findsOneWidget);
    handy.weg();
  });

  testWidgets('Am Rechner mit Pfeiltasten, eine Bande, mit Pause und vorzeitigem Ende', variant: TargetPlatformVariant.only(TargetPlatform.windows), (t) async {
    await zeige(t, heute: 2, groesse: const Size(1280, 800));
    await tippe(t, 'gesucht-los');
    expect(find.text('Ihr seid dran'), findsOneWidget);
    await tippe(t, 'gesucht-bereit-los');
    await t.pump(const Duration(milliseconds: 2500));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 500));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    // Mitten im großen „Weiter“ hält jemand die Uhr an.
    await t.pump(const Duration(milliseconds: 100));
    await tippe(t, 'gesucht-pause');
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(seconds: 90));
    expect(k('gesucht-weiterspielen'), findsOneWidget, reason: 'Die Uhr steht');
    expect(runde(t).treffer, hasLength(2));
    await tippe(t, 'gesucht-weiterspielen');
    await t.pump(const Duration(milliseconds: 2500));
    await t.sendKeyEvent(LogicalKeyboardKey.keyD);
    await t.pump(const Duration(milliseconds: 500));
    expect([for (final w in runde(t).treffer) w.richtig], [true, false, true]);
    await tippe(t, 'gesucht-pause');
    await tippe(t, 'gesucht-abbruch');
    expect(k('gesucht-pruefen'), findsOneWidget);
    // Zur Startseite und zurück: Das Spiel geht weiter, wo es war.
    await tippe(t, 'gesucht-eintragen');
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 300));
    await tippe(t, 'gesucht-fortsetzen');
    expect(find.text('Runde 2 von 2'), findsOneWidget);
  });

  testWidgets('Ohne Sensor auf dem Handy wird getippt, und Sonderaufträge lassen sich annehmen', (t) async {
    await zeige(t);
    // Nur eine Schublade, in der geredet wird.
    for (final f in gesuchtvorrat().faecher) {
      if (f.id != 'klein') await tippe(t, 'gesucht-fach-${f.id}');
    }
    await tippe(t, 'gesucht-los');
    await tippe(t, 'gesucht-auftrag');
    await tippe(t, 'gesucht-bereit-los');
    await t.pump(const Duration(milliseconds: 1300));
    await t.pump(const Duration(milliseconds: 2500));
    await tippe(t, 'gesucht-richtig');
    await t.pump(const Duration(milliseconds: 500));
    await tippe(t, 'gesucht-weiter');
    await abwarten(t);
    expect(find.text('2 Punkte'), findsOneWidget);
  });
}
