import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/detektei/dienstausweis.dart' show detektivAussehen;
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/auftakt/auftakt.dart';
import 'package:mordakte/geschichte/auftakt/brief.dart';
import 'package:mordakte/geschichte/auftakt/strasse.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';

void main() {
  late GeladenesKapitel kapitel;
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    kapitel = await (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {});
  });

  Finder knopf(String was) => find.byKey(ValueKey('auftakt-$was'));

  Future<({int Function() fertig, Future<void> Function(double) warte})> auf(WidgetTester t, Size g, {Locale sprache = const Locale('de')}) async {
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var n = 0;
    await t.pumpWidget(
      MaterialApp(
        theme: buildMordakteTheme(),
        locale: sprache,
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Scaffold(body: Auftakt(kapitel: kapitel.kapitel, look: detektivAussehen(MetaStore.memory()), onFertig: () => n++, onRaus: () {})),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    Future<void> warte(double s) async {
      for (var i = 0; i < s * 25; i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
    }

    await warte(0.4);
    return (fertig: () => n, warte: warte);
  }

  testWidgets('Von der Straße bis zum Titel, mit dem Hauptknopf', (t) async {
    final a = await auf(t, const Size(1280, 720));
    expect(find.textContaining('Es regnet auf eine Straße'), findsOneWidget);
    await t.tap(knopf('los'));
    await a.warte(15);
    await t.tap(knopf('brief'));
    await a.warte(3);
    expect(find.byType(AuftaktBrief), findsOneWidget);
    // Der erste Druck schreibt den Brief zu Ende, der zweite steckt ihn ein.
    await t.tap(knopf('ein'));
    await a.warte(0.2);
    await t.tap(knopf('ein'));
    await a.warte(12);
    await t.tap(knopf('laeuten'));
    await a.warte(0.6);
    await t.tap(knopf('laeuten'));
    await a.warte(3);
    expect(find.textContaining('Es war immer offen'), findsOneWidget);
    await t.tap(knopf('ein'));
    await a.warte(9);
    expect(a.fertig(), 1);
  });

  testWidgets('Wer nur zusieht, kommt trotzdem an, und jeder Satz war zu lesen', (t) async {
    final a = await auf(t, const Size(390, 844)), da = <String>{};
    for (var i = 0; i < 160 && a.fertig() == 0; i++) {
      await a.warte(1);
      for (final z in kapitel.kapitel.vorspann) {
        if (find.text(z.text).evaluate().isNotEmpty) da.add(z.text);
      }
      if (find.byType(AuftaktBrief).evaluate().isNotEmpty) da.add(kapitel.kapitel.vorspann[2].text);
      expect(t.takeException(), isNull);
    }
    expect(a.fertig(), 1);
    expect(da, hasLength(4));
  });

  testWidgets('Mit gehaltener Taste geht man, losgelassen steht man', (t) async {
    final a = await auf(t, const Size(1280, 720));
    final stand = ((t.widgetList<CustomPaint>(find.byType(CustomPaint)).firstWhere((p) => p.painter is Strassenmaler).painter!) as Strassenmaler).stand;
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyD);
    await a.warte(2);
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyD);
    await a.warte(0.6);
    final x = stand.x;
    expect(x, greaterThan(Strassenplan.start + 20));
    await a.warte(1);
    expect(stand.x, closeTo(x, 0.5));
    await t.tap(knopf('ueberspringen'));
    await t.pump();
    expect(a.fertig(), 1);
  });

  testWidgets('Wer nur im Takt E drückt, kommt durch und überspringt nichts', (t) async {
    final a = await auf(t, const Size(1280, 720)), da = <String>{};
    var druck = 0;
    for (; druck < 160 && a.fertig() == 0; druck++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      for (var i = 0; i < 3; i++) {
        await a.warte(0.2);
        for (final z in kapitel.kapitel.vorspann) {
          if (find.text(z.text).evaluate().isNotEmpty) da.add(z.text);
        }
        if (find.byType(AuftaktBrief).evaluate().isNotEmpty) da.add(kapitel.kapitel.vorspann[2].text);
      }
      expect(t.takeException(), isNull);
    }
    expect(a.fertig(), 1);
    expect(da, hasLength(4));
  });

  testWidgets('Mit doppelter Schrift am kleinen Handy läuft nichts über', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final a = await auf(t, const Size(360, 640), sprache: const Locale('en'));
    await a.warte(1);
    expect(t.takeException(), isNull);
  });

  test('Der Brief teilt sich in Satz und Unterschrift', () {
    expect(AuftaktBrief.teile('„Ich habe Ihren Bericht gelesen. Marlies Engel.“'), ('Ich habe Ihren Bericht gelesen.', 'Marlies Engel'));
    expect(AuftaktBrief.teile('“I have read it. Marlies Engel.”'), ('I have read it.', 'Marlies Engel'));
  });
}
