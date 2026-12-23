import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/online_teile.dart' show CodeKacheln;
import 'package:mordakte/geraet/spielstand.dart';
import 'package:mordakte/geraet/umzug_seite.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ein Gerät, auf dem schon gespielt wurde.
Map<String, Object> _stand(String name, int xp, int abende) => {
      'mordakte.name': name,
      'mordakte.progress': jsonEncode({'xp': xp}),
      'mordakte.akten': jsonEncode({
        'schlosskeller': {'gespielt': abende, 'enden': <String>['ende_meister'], 'bestPunkte': 7},
      }),
      'mordakte.karten': jsonEncode({
        'v': 1,
        'besitz': <String, Object>{'lupe_$name': {'n': 2}},
        'deck': <String>[],
      }),
      'mordakte.ermittlung.lesezeichen': <String>['siegel_02', 'siegel_03'],
      'mordakte.ermittlung.anteil': 1.0,
      'mordakte.netz.gast.sitzung': 'bleibt hier',
      'mordakte.ton.musik': 0.4,
    };

void main() {
  Future<String> packeAls(Map<String, Object> werte) {
    SharedPreferences.setMockInitialValues(werte);
    return Spielstand.packen();
  }

  test('Einsetzen ersetzt den Spielstand samt neuer Schlüssel, Einstellungen bleiben, Zurückholen tauscht', () async {
    final text = await packeAls(_stand('Käthe', 5000, 12));
    expect(text, isNot(contains('bleibt hier')));
    final info = Spielstand.info(text);
    expect((info.name, info.abende), ('Käthe', 12));
    expect(Spielstand.belegt(info), isTrue);

    SharedPreferences.setMockInitialValues({'mordakte.name': 'Otto', 'mordakte.nur_otto': 3, 'mordakte.ton.musik': 0.9, 'mordakte.netz.host': 'x'});
    final meta = await MetaStore.load();
    var gemeldet = 0;
    meta.addListener(() => gemeldet++);
    await Spielstand.einsetzen(text, meta);
    final p = await SharedPreferences.getInstance();
    expect(meta.name, 'Käthe');
    expect(meta.akten['schlosskeller']!.gespielt, 12);
    expect(meta.besitz.keys, ['lupe_Käthe']);
    expect(gemeldet, greaterThan(0));
    expect(p.getStringList('mordakte.ermittlung.lesezeichen'), ['siegel_02', 'siegel_03']);
    expect(p.getDouble('mordakte.ermittlung.anteil'), 1);
    expect(p.getDouble('mordakte.ton.musik'), 0.9);
    expect(p.getString('mordakte.netz.host'), 'x');
    expect(p.containsKey('mordakte.nur_otto'), isFalse);

    await Spielstand.zurueckholen(meta);
    expect((meta.name, meta.akten.length, p.getInt('mordakte.nur_otto')), ('Otto', 0, 3));
    await Spielstand.zurueckholen(meta);
    expect(meta.name, 'Käthe');
  });

  test('Unlesbares und Stände einer neueren Fassung lassen den eigenen Spielstand in Ruhe', () async {
    SharedPreferences.setMockInitialValues(_stand('Otto', 10, 1));
    final meta = await MetaStore.load();
    for (final text in ['', '[]', '{"mordakte":2,"werte":{}}']) {
      await expectLater(Spielstand.einsetzen(text, meta), throwsFormatException);
    }
    expect(meta.name, 'Otto');
    expect(await Spielstand.vorheriger(), isNull);
  });

  group('Seite', () {
    late PhoenixAttrappe attrappe;
    late RelayParameter relay;

    Future<void> starten(WidgetTester t) async {
      HttpOverrides.global = null;
      await t.runAsync(() async => attrappe = await PhoenixAttrappe.starten());
      relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
    }

    Future<void> zeige(WidgetTester t, MetaStore meta) => t.pumpWidget(ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            home: UmzugSeite(relay: relay),
          ),
        ));

    Future<void> warte(WidgetTester t, Finder f) async {
      for (var i = 0; i < 300 && f.evaluate().isEmpty; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 10));
      }
      expect(f, findsOneWidget);
    }

    /// Führt [f] auf dem anderen Gerät aus; dazwischen baut sich die Seite neu auf.
    Future<T> drueben<T>(WidgetTester t, Future<T> Function() f) async {
      late Future<T> lauf;
      var fertig = false;
      await t.runAsync(() async => lauf = f()..whenComplete(() => fertig = true).ignore());
      for (var i = 0; i < 300 && !fertig; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 10));
      }
      return (await t.runAsync(() => lauf)) as T;
    }

    Future<void> tippe(WidgetTester t, String text) async {
      await t.ensureVisible(find.text(text));
      // In echter Zeit, damit auch das Netz der Seite in echter Zeit läuft.
      await t.runAsync(() => t.tap(find.text(text)));
      await t.pump();
    }

    Finder kacheln(String zeichen) => find.byWidgetPredicate((w) => w is CodeKacheln && w.zeichen == zeichen);

    Future<void> ende(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await drueben(t, attrappe.schliessen);
      await t.pump(const Duration(seconds: 30));
    }

    testWidgets('Altes Gerät: Code zeigen, Zahl vergleichen, senden', (t) async {
      SharedPreferences.setMockInitialValues(_stand('Käthe', 5000, 12));
      await starten(t);
      await zeige(t, (await t.runAsync(MetaStore.load))!);
      await tippe(t, 'Code zeigen');
      final code = find.byType(CodeKacheln);
      await warte(t, code);
      final neu = await drueben(t, () => UmzugsEmpfaenger.verbinden(RaumCode.lesen(t.widget<CodeKacheln>(code).zeichen)!, relay: relay));
      await warte(t, kacheln(neu.pruefzahl));
      await tippe(t, 'Ja, senden');
      await warte(t, find.text('Angekommen'));
      expect(Spielstand.info(await drueben(t, () => neu.text)).name, 'Käthe');
      await drueben(t, neu.schliessen);
      await ende(t);
    });

    testWidgets('Neues Gerät: falscher Code, dann Zahl zeigen, warnen, übernehmen, zurückholen anbieten', (t) async {
      final text = await packeAls(_stand('Käthe', 5000, 12));
      SharedPreferences.setMockInitialValues(_stand('Otto', 0, 1));
      await starten(t);
      final meta = (await t.runAsync(MetaStore.load))!;
      await zeige(t, meta);
      final alt = await drueben(t, () => UmzugsSender.oeffnen(relay: relay));
      await tippe(t, 'Code eingeben');
      await t.enterText(find.byKey(const ValueKey('umzug-code')), 'abc');
      await tippe(t, 'Verbinden');
      expect(find.textContaining('Diesen Code gibt es nicht'), findsOneWidget);
      // Beim sechsten Zeichen verbindet sich die Seite von selbst.
      await t.runAsync(() => t.enterText(find.byKey(const ValueKey('umzug-code')), alt.code.toLowerCase()));
      final g = (await drueben(t, () => alt.gegenueber.firstWhere((g) => g != null)))!;
      await warte(t, kacheln(g.pruefzahl));
      await drueben(t, () => alt.senden(g, text));
      await warte(t, find.text('Übernehmen'));
      expect(find.textContaining('Käthe'), findsOneWidget);
      expect(find.textContaining('Er ersetzt den Spielstand auf diesem Gerät: Otto, Anwärter, 1 Abend.'), findsOneWidget);
      await tippe(t, 'Übernehmen');
      await warte(t, find.text('Übernommen'));
      expect(meta.name, 'Käthe');
      await drueben(t, alt.schliessen);
      await ende(t);
      expect(Spielstand.info((await Spielstand.vorheriger())!).name, 'Otto');
    });
  });
}
