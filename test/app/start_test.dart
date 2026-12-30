import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/abend/abend_speicher.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/beschattung/auftrag.dart';
import 'package:mordakte/detektei/akten.dart';
import 'package:mordakte/detektei/detektei_seite.dart';
import 'package:mordakte/detektei/filmplakat.dart';
import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/geschichte_seite.dart';
import 'package:mordakte/geschichte/haelfte_bild.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../schriften.dart';

/// Die Test-Assets wie `flutter test` sie liefert (`UNIT_TEST_ASSETS`, auch mit Paketpräfix,
/// synchron): Damit gibt ein Test, der einzelne Assets ersetzt, das Bündel unverändert zurück.
Future<ByteData?> _testAsset(ByteData? nachricht) {
  final wurzel = Platform.environment['UNIT_TEST_ASSETS']!;
  final praefix = 'packages/${Platform.environment['APP_NAME']}/';
  final key = utf8.decode(nachricht!.buffer.asUint8List());
  for (final k in [key, if (key.startsWith(praefix)) key.substring(praefix.length)]) {
    final f = File('$wurzel/$k');
    if (f.existsSync()) return SynchronousFuture(ByteData.sublistView(f.readAsBytesSync()));
  }
  return SynchronousFuture(null);
}

void main() {
  // Die echten Schriften der App, damit Textbreiten wie auf dem Gerät gemessen werden.
  setUpAll(ladeSchriften);
  setUp(() {
    // Die lange Geschichte steht sonst vorn; die meisten Prüfungen gelten einer Akte.
    DetekteiSeite.zuletzt = 'schlosskeller';
    SharedPreferences.setMockInitialValues({});
  });

  AppState app() => AppState(meta: MetaStore.memory()..name = 'Test', scenarios: const {});

  /// Bildschirm eines Handys (Breite, Schriftgröße, Höhe); wird nach dem Test zurückgesetzt.
  void handy(WidgetTester tester, double breite, double schrift, {double hoehe = 844}) {
    tester.view.physicalSize = Size(breite, hoehe);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = schrift;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  /// Lässt Ladevorgänge (echte Zeit) und Übergänge ablaufen, bis [finder] etwas findet.
  Future<void> warten(WidgetTester tester, [Finder? finder]) async {
    for (var i = 0; i < 100; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
      if (finder == null || finder.evaluate().isNotEmpty) break;
    }
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Startet die App. Die Detektei liest Akten und Geschichte über rootBundle; der Zwischenspeicher
  /// wird deshalb vorab im echten Laufzeitmodus gefüllt, wie beim Start auf dem Gerät.
  Future<AppState> starte(WidgetTester tester, {String ort = Routes.start, void Function(MetaStore)? vorher}) async {
    final state = app();
    vorher?.call(state.meta);
    await tester.runAsync(() async {
      await AktenKatalog.laden();
      await Geschichte.laden();
      await Einsaetze.kennungen();
      await Beschattungen.kennungen();
      await tester.pumpWidget(MordakteApp(app: state, initialLocation: ort));
    });
    await warten(tester, find.byType(Filmplakat));
    return state;
  }

  test('App und Router starten in der Detektei', () {
    final state = app();
    final router = buildRouter(state);
    expect(Routes.start, '/');
    expect(MordakteApp(app: state).initialLocation, Routes.start);
    expect(router.routeInformationProvider.value.uri.path, Routes.start);
    router.dispose();
    state.dispose();
  });

  const akten = ['Spuk im Schlosskeller', 'Spuk im Gewölbe', 'Ravensmoor', 'Nachtexpress 1931', 'Blue Palm Motel', 'Sendeschluss 1961', 'Mord im Abendfrieden', 'Das rote Siegel', 'Zartbitter 1908', 'Letzter Tanz 1764'];

  for (final (breite, hoehe) in [(320.0, 568.0), (390.0, 844.0), (820.0, 1180.0), (844.0, 390.0), (1280.0, 800.0)]) {
    for (final schrift in [1.0, 2.0]) {
      testWidgets('Startseite: $breite × $hoehe, Schrift $schrift, ohne Überlauf', (tester) async {
        final semantik = tester.ensureSemantics();
        try {
          handy(tester, breite, schrift, hoehe: hoehe);
          final state = await starte(tester);
          // Die gewählte Akte steht groß im Bild, alle hängen als Plakat in der Reihe.
          expect(find.bySemanticsLabel('Spuk im Schlosskeller'), findsAtLeastNWidgets(1));
          expect(find.byType(Filmplakat), findsAtLeastNWidgets(2));
          expect(find.text('Akte 01  ·  4 bis 20 Personen'), findsOneWidget);
          expect(find.text('Das Buffet hinter dicken Mauern'), findsOneWidget);
          // Wer noch nie gespielt hat, kann sofort ermitteln.
          await warten(tester, find.text('Dein erster Fall'));
          for (final text in ['Sofort ermitteln', 'Eigenen Abend planen', 'Beitreten', 'Sammlung', 'Profil']) {
            expect(find.text(text), findsOneWidget, reason: text);
          }
          expect(find.byKey(const ValueKey('zum-kalender')), findsOneWidget);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
          state.dispose();
        } finally {
          semantik.dispose();
        }
      });
    }
  }

  testWidgets('Die lange Geschichte ist der erste Film: „Geschichte beginnen“ führt ins erste Kapitel, danach geht es dort weiter', (tester) async {
    DetekteiSeite.zuletzt = null;
    handy(tester, 390, 1);
    final state = await starte(tester);
    final g = (await tester.runAsync(Geschichte.laden))!;
    String pfad() => GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri.toString();
    expect(tester.widget<Filmplakat>(find.byType(Filmplakat).first).akte, 'haelfte');
    expect(find.byType(HaelfteBild), findsAtLeastNWidgets(1));
    expect(find.text('Der Fall ist gelöst. Etwas fehlt.'), findsOneWidget);
    await tester.tap(find.text('Alle Kapitel'));
    await warten(tester, find.byType(GeschichteSeite));
    expect(pfad(), '${Routes.geschichte}?teil=${g.teile.first.id}');
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();

    final neu = await starte(tester);
    await tester.tap(find.text('Geschichte beginnen'));
    await warten(tester);
    expect(pfad(), Routes.ermittlungVon(g.kapitel.first.id));
    await tester.pumpWidget(const SizedBox.shrink());
    neu.dispose();

    final mitten = await starte(tester, vorher: (m) => m.schliesseErmittlung(g.kapitel.first.id, sterne: 2, minuten: 40));
    expect(find.text('Weiter mit „${g.kapitel[1].titel}“.'), findsOneWidget);
    await tester.tap(find.text('Weiterspielen'));
    await warten(tester);
    expect(pfad(), Routes.ermittlungVon(g.kapitel[1].id));
    await tester.pumpWidget(const SizedBox.shrink());
    mitten.dispose();
  });

  testWidgets('Was für sich steht, hat ein eigenes Plakat und zählt in der langen Geschichte nicht mit', (tester) async {
    DetekteiSeite.zuletzt = 'pralinen';
    addTearDown(() => DetekteiSeite.zuletzt = null);
    handy(tester, 390, 1);
    final state = await starte(tester);
    final g = (await tester.runAsync(Geschichte.laden))!, frei = g.teile.singleWhere((t) => t.frei);
    String pfad() => GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri.toString();
    expect(find.textContaining('Geschichte in ${frei.kapitel.length} Kapiteln', findRichText: true), findsOneWidget);
    await tester.tap(find.text('Geschichte beginnen'));
    await warten(tester);
    expect(pfad(), Routes.ermittlungVon(frei.kapitel.first.id));
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
    expect(g.reihe.expand((t) => t.kapitel), isNot(contains(frei.kapitel.first)));
  });

  testWidgets('Die Startseite geht bei dem Film auf, den man zuletzt gespielt hat, nicht beim zuletzt angesehenen', (tester) async {
    DetekteiSeite.zuletzt = null;
    addTearDown(() => DetekteiSeite.zuletzt = null);
    handy(tester, 390, 1);
    late MetaStore stand;
    final state = await starte(tester, vorher: (m) => (stand = m).merkeGespielt('nacht'));
    expect(find.text('Hineinschleichen'), findsOneWidget);
    await tester.tap(find.text('Hineinschleichen'));
    await warten(tester);
    expect(stand.zuletztGespielt, 'nacht');
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();

    // Nur angesehen: Der Film steht groß da, gemerkt ist er erst nach dem Öffnen.
    DetekteiSeite.zuletzt = 'strasse';
    final neu = await starte(tester, vorher: (m) => (stand = m).merkeGespielt('nacht'));
    expect(find.text('Auftrag annehmen'), findsOneWidget);
    expect(stand.zuletztGespielt, 'nacht');
    await tester.tap(find.text('Auftrag annehmen'));
    await warten(tester);
    expect(stand.zuletztGespielt, 'strasse');
    await tester.pumpWidget(const SizedBox.shrink());
    neu.dispose();
  });

  testWidgets('Die Nachteinsätze: „Hineinschleichen“ führt in die nächste offene Nacht', (tester) async {
    DetekteiSeite.zuletzt = 'nacht';
    handy(tester, 390, 1);
    final naechte = (await tester.runAsync(Einsaetze.kennungen))!;
    String pfad() => GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri.toString();
    final state = await starte(tester);
    expect([for (final p in tester.widgetList<Filmplakat>(find.byType(Filmplakat))) p.akte], containsAllInOrder(['maskenball', 'nacht', 'strasse']));
    expect(find.text('27 Nächte zum Schleichen, allein'), findsOneWidget);
    await tester.tap(find.text('Hineinschleichen'));
    await warten(tester);
    expect(pfad(), Routes.einsatzVon(naechte[0]));
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();

    DetekteiSeite.zuletzt = 'nacht';
    final mitten = await starte(tester, vorher: (m) => m.bucheEinsatz(naechte.first, sterne: 3, sekunden: 100, gesehen: false));
    expect(find.text('2 von 81 Sternen'), findsOneWidget);
    await tester.tap(find.text('Hineinschleichen'));
    await warten(tester);
    expect(pfad(), Routes.einsatzVon(naechte[1]));
    await tester.pumpWidget(const SizedBox.shrink());
    mitten.dispose();
  });

  testWidgets('Die Beschattungen: „Auftrag annehmen“ führt in den nächsten offenen Auftrag', (tester) async {
    DetekteiSeite.zuletzt = 'strasse';
    handy(tester, 390, 1);
    final auftraege = (await tester.runAsync(Beschattungen.kennungen))!;
    String pfad() => GoRouter.of(tester.element(find.byType(Navigator).first)).state.uri.toString();
    final state = await starte(tester, vorher: (m) => m.bucheBeschattung(auftraege.first, sterne: 5));
    expect([for (final p in tester.widgetList<Filmplakat>(find.byType(Filmplakat))) p.akte], containsAllInOrder(['nacht', 'strasse']));
    expect(find.text('2 von 30 Sternen'), findsOneWidget);
    await tester.tap(find.text('Auftrag annehmen'));
    await warten(tester);
    expect(pfad(), Routes.beschattungVon(auftraege[1]));
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Die freie Altstadt: hinaus und wieder zurück zur Startseite', (tester) async {
    DetekteiSeite.zuletzt = 'altstadt';
    handy(tester, 1600, 1, hoehe: 1000);
    final state = await starte(tester, vorher: (m) => m.sichereAltstadt((Stadtstand()..erledigt.addAll(['a', 'b'])).toJson()));
    expect([for (final p in tester.widgetList<Filmplakat>(find.byType(Filmplakat))) p.akte], containsAllInOrder(['nacht', 'strasse', 'altstadt', 'buero']));
    expect(find.text('2 Gefallen getan'), findsOneWidget);
    expect(find.text('Akte ansehen'), findsNothing);
    expect(find.text('Hinausgehen'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Vier Schilder ordnen die Plakate, jedes springt zu seinem ersten, und ein Bildschirmleser liest sie getrennt', (tester) async {
    for (final (breite, hoehe) in [(1600.0, 1000.0), (390.0, 844.0)]) {
      DetekteiSeite.zuletzt = null;
      handy(tester, breite, 1, hoehe: hoehe);
      final semantik = tester.ensureSemantics();
      final state = await starte(tester);
      for (final (schild, plakat, id) in const [
        ('Partyspiele', 'Die Stammrunde', 'stammrunde'),
        ('Krimiabende', 'Spuk im Schlosskeller', 'schlosskeller'),
        ('Für zwischendurch', 'Nachteinsätze', 'nacht'),
        ('Die Geschichte', 'Die andere Hälfte', 'haelfte'),
      ]) {
        await tester.ensureVisible(find.text(schild));
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text(schild));
        await warten(tester);
        await tester.pump(const Duration(seconds: 1));
        expect(DetekteiSeite.zuletzt, id, reason: schild);
        expect(tester.getSemantics(find.text(schild)), isSemantics(label: schild, isButton: true, isSelected: true));
        expect(find.semantics.byPredicate((n) => n.label == plakat && n.flagsCollection.isButton), findsOne, reason: plakat);
        expect(tester.getRect(find.byKey(ValueKey('plakat-$id'))).left, inInclusiveRange(0, breite), reason: id);
      }
      expect(tester.takeException(), isNull);
      semantik.dispose();
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    }
  });

  testWidgets('Jedes Plakat stellt seine Akte groß ins Bild, ein zweiter Tipp öffnet sie', (tester) async {
    handy(tester, 1600, 1, hoehe: 1000);
    final state = await starte(tester);
    // Über den Schlüssel: Gerollt baut die Reihe nur noch die Plakate im Bild.
    const ids = ['gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];
    for (final (i, titel) in akten.skip(1).indexed) {
      await tester.tap(find.byKey(ValueKey('plakat-${ids[i]}')));
      await warten(tester);
      // Solange die Reihe rollt, nimmt sie keinen Tipp an.
      await tester.pump(const Duration(seconds: 1));
      final held = find.byWidgetPredicate((w) => w is MAktentitel && w.titel == titel && w.groesse > 50);
      expect(held, findsOneWidget, reason: titel);
      expect(find.text('Spielen'), findsOneWidget);
    }
    await tester.tap(find.byKey(const ValueKey('plakat-maskenball')));
    await warten(tester, find.text('Diese Akte spielen'));
    expect(find.text('Diese Akte spielen'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('„Spielen“ öffnet den Assistenten mit der gewählten Akte, Wischen blättert', (tester) async {
    handy(tester, 390, 1);
    final state = await starte(tester);
    await tester.fling(find.byType(Plakatfiguren).first, const Offset(-200, 0), 900);
    await warten(tester);
    expect(find.text('Akte 02  ·  4 bis 20 Personen'), findsOneWidget);
    await tester.tap(find.text('Spielen'));
    await warten(tester, find.text('Wie spielt ihr?'));
    expect(find.text('Wie spielt ihr?'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Ein abgelegter Abend und Plätze in Online-Abenden stehen über den Knöpfen', (tester) async {
    handy(tester, 320, 2, hoehe: 568);
    SharedPreferences.setMockInitialValues({
      AbendSpeicher.schluessel: jsonEncode({'format': PartySitzung.abendstandFormat, 'fall': 'schlosskeller', 'titel': 'Spuk im Schlosskeller', 'runde': 2}),
      'mordakte.netz.gast.sitzung': jsonEncode({'code': 'ACDEFH', 'name': 'Ada'}),
      'mordakte.netz.mordakte.relay.host': jsonEncode({'code': 'HJKLMN'}),
    });
    final state = await starte(tester);
    await warten(tester, find.text('Abend fortsetzen'));
    await warten(tester, find.byKey(const ValueKey('rueckkehr-gastgeber')));
    expect(find.byKey(const ValueKey('rueckkehr-gast')), findsOneWidget);
    expect(find.text('Dein erster Fall'), findsNothing);
    expect(tester.getRect(find.text('Abend fortsetzen')).top, lessThan(tester.getRect(find.text('Spielen')).top));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  // Der kurze Weg zu den PDFs liegt immer im ersten Bild, ohne zu rollen.
  for (final (breite, hoehe, schrift) in [(390.0, 844.0, 1.0), (320.0, 568.0, 2.0), (1280.0, 800.0, 1.0)]) {
    testWidgets('„PDFs zum Ausdrucken“ öffnet ohne Rollen die Druckmappe und führt zurück ($breite × $hoehe, Schrift $schrift)', (tester) async {
      handy(tester, breite, schrift, hoehe: hoehe);
      await tester.runAsync(() async {
        rootBundle.clear();
        await PartyDaten.laden(rootBundle);
      });
      final state = await starte(tester);
      final knopf = breite > 1000 ? find.text('PDFs zum Ausdrucken') : find.byTooltip('PDFs zum Ausdrucken');
      final ort = tester.getRect(knopf);
      expect(ort.top >= 0 && ort.bottom <= hoehe && ort.left >= 0 && ort.right <= breite, isTrue, reason: '$ort');
      await tester.tap(knopf);
      await warten(tester, find.text('Druckmappe vorbereiten'));
      expect(find.text('Druckmappe vorbereiten'), findsOneWidget);
      await tester.tap(find.text('Zurück'));
      await warten(tester, find.byType(Filmplakat));
      expect(find.byType(Filmplakat), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    });
  }

  // Am kleinsten Handy füllt der Deckel mit den Schritten den Bildschirm: Nach „Druckmappe
  // vorbereiten“ rollt die Seite zur Druckfassung, die erste Datei liegt über der Fußleiste.
  testWidgets('Druckmappe 320 × 568: nach „Druckmappe vorbereiten“ ist die erste Datei ohne Rollen im Bild', (tester) async {
    handy(tester, 320, 1, hoehe: 568);
    await tester.runAsync(() async {
      rootBundle.clear();
      await PartyDaten.laden(rootBundle);
    });
    final state = await starte(tester, ort: Routes.druckmappeVon('schlosskeller'));
    await warten(tester, find.text('Druckmappe vorbereiten'));
    await tester.tap(find.text('Druckmappe vorbereiten'));
    await warten(tester, find.text('Alles in einer Datei'));
    // Das Rollen läuft als kurze Bewegung.
    await tester.pump(const Duration(milliseconds: 400));
    final fuss = tester.getRect(find.ancestor(of: find.text('Zurück'), matching: find.byType(MKnopf))).top - MMass.s12;
    final alles = tester.getRect(find.ancestor(of: find.text('Alles in einer Datei'), matching: find.byType(MKnopf)));
    expect(alles.top, greaterThanOrEqualTo(0));
    expect(alles.bottom, lessThanOrEqualTo(fuss), reason: '„Alles in einer Datei“ endet bei ${alles.bottom}, die Fußleiste beginnt bei $fuss');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('„PDFs zum Ausdrucken“ auf der Akte: „Zurück“ führt wieder auf die Akte', (tester) async {
    handy(tester, 390, 1);
    await tester.runAsync(() async {
      rootBundle.clear();
      await PartyDaten.laden(rootBundle);
      await AkteAuszug.laden('schlosskeller');
    });
    final state = await starte(tester, ort: Routes.akteVon('schlosskeller'));
    await warten(tester, find.text('Diese Akte spielen'));
    await tester.ensureVisible(find.text('PDFs zum Ausdrucken'));
    await tester.pump();
    await tester.tap(find.text('PDFs zum Ausdrucken'));
    await warten(tester, find.text('Druckmappe vorbereiten'));
    await tester.tap(find.text('Zurück'));
    await warten(tester, find.text('Diese Akte spielen'));
    expect(find.text('Diese Akte spielen'), findsOneWidget);
    expect(find.byType(Filmplakat), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Online erklärt die fehlende öffentliche Adresse auf einem kleinen Handy', (tester) async {
    handy(tester, 320, 2);
    final state = app();
    await tester.pumpWidget(MordakteApp(app: state, initialLocation: Routes.online));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Der öffentliche Spielserver'), findsOneWidget);
    expect(find.textContaining('localhost'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  testWidgets('Ohne Akte mit Druckfassung gibt es keinen Knopf zu den PDFs, auch oben nicht', (tester) async {
    final semantik = tester.ensureSemantics();
    try {
      handy(tester, 390, 1);
      // Attrappen-Katalog: dieselben Akten, keine mit „druckspiel“. Alle übrigen Assets wie sonst.
      final katalog = jsonDecode(File(AktenKatalog.pfad).readAsStringSync()) as Map<String, dynamic>;
      for (final a in katalog['akten'] as List) {
        ((a as Map)['faehigkeiten'] as List?)?.remove('druckspiel');
      }
      final bytes = utf8.encode(jsonEncode(katalog));
      final m = tester.binding.defaultBinaryMessenger;
      m.setMockMessageHandler('flutter/assets', (n) {
        if (utf8.decode(n!.buffer.asUint8List()) == AktenKatalog.pfad) return SynchronousFuture(ByteData.sublistView(bytes));
        return _testAsset(n);
      });
      addTearDown(() {
        m.setMockMessageHandler('flutter/assets', _testAsset);
        rootBundle.clear();
      });
      rootBundle.clear();
      final state = await starte(tester);
      await warten(tester, find.byType(Filmplakat));
      expect(find.byType(Filmplakat), findsAtLeastNWidgets(1));
      expect(find.byTooltip('PDFs zum Ausdrucken'), findsNothing);
      expect(find.text('PDFs zum Ausdrucken'), findsNothing);
      expect(find.bySemanticsLabel('PDFs zum Ausdrucken'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      state.dispose();
    } finally {
      semantik.dispose();
    }
  });
}
