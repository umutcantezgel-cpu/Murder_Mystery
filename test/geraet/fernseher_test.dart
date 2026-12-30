// Das Spiel am Fernseher: Größe, Vorwahl, fünf Tasten der Fernbedienung.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/einsatz/kopf.dart';
import 'package:mordakte/geraet/fernseher.dart';
import 'package:mordakte/geraet/steuerung.dart';
import 'package:mordakte/kasse/angebot.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/kopieren.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final bote = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;

  setUp(() => Fernseher.ist = true);
  tearDown(() {
    Fernseher.ist = Eingabe.pad.value = Eingabe.fernbedienung.value = false;
    FokusRahmen.verbergen();
  });

  Future<void> auf(WidgetTester t, {String weg = Routes.grosseBuehne}) async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    // Android meldet am Fernseher 960 × 540 Einheiten.
    t.view.physicalSize = const Size(1920, 1080);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    bote.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    Steuerung.starten();
    await t.runAsync(() => t.pumpWidget(MordakteApp(app: AppState(meta: MetaStore.memory()..name = 'Ben', scenarios: const {}), initialLocation: weg)));
    for (var i = 0; i < 20; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
      await t.pump(const Duration(milliseconds: 60));
    }
  }

  Future<void> druecke(WidgetTester t, int knopf, {Duration lang = const Duration(milliseconds: 30)}) async {
    for (final bits in [1 << knopf, 0]) {
      await bote.handlePlatformMessage('mordakte/steuerung', const StandardMethodCodec().encodeMethodCall(MethodCall('pad', <int>[1, bits, 0, 0, 0, 0, 1])), (_) {});
      await t.pump(lang);
    }
    await t.pump(const Duration(milliseconds: 200));
  }

  Future<void> zurueck(WidgetTester t) async {
    unawaited(bote.handlePlatformMessage('flutter/navigation', const JSONMethodCodec().encodeMethodCall(const MethodCall('popRoute')), (_) {}));
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  testWidgets('Die Bühne steht in fester Größe da, und der wichtigste Knopf ist schon gewählt', (t) async {
    await auf(t);
    final knopf = find.byKey(const ValueKey('buehne-aufbauen'));
    expect(MediaQuery.sizeOf(t.element(knopf)), const Size(1280, 720));
    expect(FokusRahmen.sichtbar, isTrue);
    expect(FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<MKnopf>()?.key, const ValueKey('buehne-aufbauen'));
    await druecke(t, 0);
    expect(FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<MKnopf>()?.key, const ValueKey('buehne-ohne-handys'));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });

  testWidgets('In einer Szene ist OK gehalten das X, kurz gedrückt die Eingabe', (t) async {
    await auf(t);
    final tasten = <LogicalKeyboardKey>[], szene = FocusNode();
    addTearDown(szene.dispose);
    MFokus.alsSzene(szene);
    await t.pumpWidget(
      MaterialApp(
        home: Focus(
          focusNode: szene,
          autofocus: true,
          onKeyEvent: (_, e) {
            if (e is KeyDownEvent) tasten.add(e.logicalKey);
            return KeyEventResult.handled;
          },
          child: const SizedBox.expand(),
        ),
      ),
    );
    await t.pump();
    await druecke(t, 4);
    expect(tasten, [LogicalKeyboardKey.enter]);
    tasten.clear();
    await druecke(t, 4, lang: const Duration(milliseconds: 600));
    expect(tasten, [LogicalKeyboardKey.keyL]);
    await t.pump(const Duration(seconds: 12));
  });

  testWidgets('Über der Spielwelt kommt man zu Kamera und Notizbuch und wieder zurück', (t) async {
    await auf(t);
    final szene = FocusNode();
    addTearDown(szene.dispose);
    MFokus.alsSzene(szene);
    var bilder = 0;
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Material(
          child: Focus(
            focusNode: szene,
            autofocus: true,
            onKeyEvent: (_, e) => e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.keyL && Weltkopf.zuDenKnoepfen() ? KeyEventResult.handled : KeyEventResult.ignored,
            child: Weltkopf(
              hinaus: 'Zurück',
              onHinaus: () {},
              rechts: [KopfKnopf(icon: Icons.photo_camera, text: 'Kamera', taste: 'F', pad: 'X', onTap: () => bilder++)],
            ),
          ),
        ),
      ),
    );
    await t.pump();
    expect(szene.hasPrimaryFocus, isTrue);
    await druecke(t, 4, lang: const Duration(milliseconds: 600));
    expect(szene.hasPrimaryFocus, isFalse);
    await druecke(t, 4);
    expect(bilder, 1);
    expect(szene.hasPrimaryFocus, isTrue);
    await t.pump(const Duration(seconds: 12));
  });

  testWidgets('Zurück fragt zuerst die Fläche, die alle Pfeile braucht', (t) async {
    await auf(t);
    var gefragt = 0;
    final jetzt = FocusManager.instance.primaryFocus!;
    MFokus.beiZurueck(jetzt, () => ++gefragt > 0);
    await zurueck(t);
    expect(gefragt, 1);
    expect(find.byKey(const ValueKey('buehne-aufbauen')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });

  testWidgets('Statt der Zwischenablage kommt ein Quadrat fürs Handy', (t) async {
    late BuildContext ort;
    await t.pumpWidget(
      MordakteApp(app: AppState(meta: MetaStore.memory()..name = 'Ben', scenarios: const {}), initialLocation: Routes.grosseBuehne),
    );
    await t.pump(const Duration(milliseconds: 100));
    ort = t.element(find.byType(Scaffold).first);
    unawaited(kopiereMitMeldung(ort, 'Sieben Punkte\nhttps://beispiel.de/#/butler', 'kopiert'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('Sieben Punkte'), findsOneWidget);
    expect(find.text('kopiert'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 12));
  });

  test('Partyspiele an einem Gerät führen am Fernseher auf die Große Bühne', () {
    final gesucht = Angebot('gesucht', von: 2, bis: 9, zeiten: const [Zeit.kurz], lust: const {Lust.lachen}, womit: Womit.einGeraet, weg: Routes.gesucht);
    expect(gesucht.zu(4), Routes.grosseBuehne);
    Fernseher.ist = false;
    expect(gesucht.zu(4), Routes.gesucht);
  });
}
