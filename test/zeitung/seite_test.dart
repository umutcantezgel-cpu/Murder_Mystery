import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/faelschung_spiel.dart';
import 'package:mordakte/zeitung/kreuzwort_spiel.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);
  setUp(() => Nachtkalender.uhr = () => DateTime(2026, 12, 24, 9));
  tearDown(() {
    Nachtkalender.uhr = DateTime.now;
    sprache.value = 'de';
  });

  Future<void> warte(WidgetTester t, [int n = 16]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(const Duration(milliseconds: 70));
    }
  }

  Future<MetaStore> oeffne(WidgetTester t, Size g, {String spr = 'de', MetaStore? meta, String? spiel, double schrift = 1}) async {
    rootBundle.clear();
    sprache.value = spr;
    t.view.physicalSize = g;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final m = meta ?? MetaStore.memory();
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: m,
        child: MaterialApp(
          theme: buildMordakteTheme(),
          locale: Locale(spr),
          localizationsDelegates: L.localizationsDelegates,
          supportedLocales: L.supportedLocales,
          builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: kind!),
          home: ZeitungSeite(spiel: spiel, zurueck: '/'),
        ),
      ),
    );
    await warte(t);
    return m;
  }

  Finder knopf(String key) => find.byKey(ValueKey(key));
  Future<void> tippe(WidgetTester t, String key) async {
    await t.ensureVisible(knopf(key));
    await warte(t, 4);
    await t.tap(knopf(key));
    await warte(t);
  }

  for (final (name, g, spr, schrift) in const [('Handy', Size(360, 740), 'de', 1.0), ('Handy mit großer Schrift', Size(360, 740), 'en', 1.6), ('Tablet', Size(820, 1180), 'en', 1.0), ('PC', Size(1366, 768), 'de', 1.0), ('PC breit', Size(1920, 1080), 'en', 1.0)]) {
    testWidgets('$name: Titelseite, beide Rätsel und die Mappe passen', (t) async {
      final m = await oeffne(t, g, spr: spr, schrift: schrift);
      expect(find.text(spr == 'de' ? 'Der Laternenbote' : 'The Lantern'), findsOneWidget);

      await tippe(t, 'zeitung-kreuzwort');
      final k = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel));
      for (final (w, e) in k.widget.raetsel.eintraege.indexed) {
        if (k.mounted) k.probiere(w, e.karte.gitter);
        await t.pump(const Duration(milliseconds: 60));
      }
      await warte(t, 30);
      expect(m.zeitung.kreuzwort('2026-12-24'), 3);

      // Vom Ergebnis geht es gleich weiter zum Suchbild.
      await tippe(t, 'zeitung-weiter');
      final b = t.state<FaelschungSpielState>(find.byType(FaelschungSpiel));
      for (final u in b.widget.bild.unterschiede) {
        b.tippe(u.mitte);
        await t.pump(const Duration(milliseconds: 60));
      }
      await warte(t, 30);
      expect(m.zeitung.gelesen('2026-12-24'), isTrue);

      await tippe(t, 'zeitung-titelseite');
      final anzeige = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('anzeige-'));
      await t.ensureVisible(anzeige.first);
      await warte(t, 4);
      await t.tap(anzeige.first);
      await warte(t);
      expect(m.zeitung.schnipsel, hasLength(1));
      await tippe(t, 'zeitung-mappe');
      expect(find.text(lookupL(Locale(spr)).zeitung_mappe), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('Ein angefangenes Kreuzworträtsel liegt beim nächsten Mal noch da', (t) async {
    final m = await oeffne(t, const Size(390, 844), spiel: 'kreuzwort');
    var k = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel));
    k.probiere(1, k.widget.raetsel.eintraege[1].karte.gitter);
    await warte(t);
    await t.tap(knopf('zeitung-zurueck'));
    await warte(t);
    expect(find.text('Angefangen. Der Stift liegt noch da.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await oeffne(t, const Size(390, 844), spiel: 'kreuzwort', meta: m);
    k = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel));
    expect(k.widget.buchstaben.replaceAll('.', '').length, k.widget.raetsel.eintraege[1].laenge);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('Wer das ganze Wort tippt, obwohl schon Tinte dasteht, landet trotzdem richtig', (t) async {
    await oeffne(t, const Size(390, 844), spiel: 'kreuzwort');
    final k = t.state<KreuzwortSpielState>(find.byType(KreuzwortSpiel)), r = k.widget.raetsel;
    // Erst ein Wort, dann eines, das es kreuzt, von vorn bis hinten.
    final quer = r.eintraege.indexed.firstWhere((e) => r.felder[e.$1].any((f) => r.woerterVon[f]!.length > 1)).$1;
    final kreuz = r.felder[quer].map((f) => r.woerterVon[f]!).firstWhere((w) => w.length > 1).firstWhere((w) => w != quer);
    k.probiere(quer, r.eintraege[quer].karte.gitter);
    await warte(t, 4);
    k.probiere(kreuz, r.eintraege[kreuz].karte.gitter);
    await warte(t, 4);
    expect(find.text('2 von ${r.eintraege.length} Wörtern'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('Alte Ausgaben: gestern blättert zurück, die Auflösung lässt sich umdrehen', (t) async {
    await oeffne(t, const Size(1366, 768));
    await tippe(t, 'zeitung-gestern');
    await tippe(t, 'ausgabe-1');
    expect(find.text('Mittwoch, 23. Dezember'), findsOneWidget);
    expect(knopf('ausgabe-6'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('Nach einem Rätsel liegt die Titelseite noch so da, wie man sie verlassen hat, auch im Browser', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    await oeffne(t, const Size(390, 844));
    await t.ensureVisible(knopf('zeitung-bild'));
    await warte(t, 4);
    final vorher = t.getTopLeft(knopf('zeitung-bild'));
    expect(vorher.dy, lessThan(800));
    await t.tap(knopf('zeitung-bild'));
    await warte(t);
    expect(find.byType(FaelschungSpiel), findsOneWidget);
    expect(knopf('zeitung-bild'), findsNothing, reason: 'Dahinter liegt sie unsichtbar');
    await t.tap(knopf('zeitung-zurueck'));
    await warte(t);
    expect(t.getTopLeft(knopf('zeitung-bild')), vorher);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
