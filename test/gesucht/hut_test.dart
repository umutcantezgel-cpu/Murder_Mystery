// „Der Hut“: die Regeln an vielen ausgelosten Abenden, dann ein ganzer Abend über die Knöpfe.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/gesucht/gesucht_seite.dart';
import 'package:mordakte/gesucht/hut.dart';
import 'package:mordakte/gesucht/stand.dart';
import 'package:mordakte/gesucht/vorrat.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';
import 'gesucht_hilfe.dart';
import 'hut_hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  List<Zettel> stapel(int n) => [for (var i = 0; i < n; i++) (text: 'Zettel $i', eigen: i.isEven)];

  test('Jeder Zettel wird in jeder Runde genau einmal erraten, auch mit Unterbrechung', () {
    for (var saat = 0; saat < 60; saat++) {
      final z = math.Random(saat), banden = 1 + z.nextInt(4), n = 8 + z.nextInt(20);
      var s = Hutspiel(zettel: stapel(n), banden: [for (var i = 0; i < banden; i++) i], sekunden: 60, zugabe: saat.isEven, zufall: z);
      final arten = s.arten.length;
      final erraten = [for (var r = 0; r < arten; r++) <int>{}];
      var zuege = 0;
      while (!s.vorbei) {
        expect(zuege++, lessThan(1000));
        final runde = s.runde, dran = s.amZug, treffer = <({int nr, bool richtig})>[], drin = [...s.drin];
        var zeit = s.zeit.toDouble();
        while (zeit > 0 && drin.isNotEmpty) {
          final nr = drin.removeAt(0), ja = z.nextBool();
          treffer.add((nr: nr, richtig: ja));
          if (!ja) drin.add(nr);
          zeit -= 1 + z.nextDouble() * 12;
        }
        final leer = drin.isEmpty, rest = leer ? math.max(0.0, zeit) : 0.0, ergebnis = Hutspiel.einmal(treffer);
        for (final MapEntry(:key, :value) in ergebnis.entries) {
          if (value) expect(erraten[runde].add(key), isTrue, reason: 'Zettel $key kam in Runde $runde zweimal.');
        }
        s.trageEin((treffer: treffer, rest: rest, dauer: {for (final t in treffer) t.nr: 2.5}), ergebnis);
        if (s.vorbei) break;
        // Wer den Hut leert und noch Zeit hat, spielt weiter, sonst ist die nächste Bande dran.
        expect(s.amZug, leer && rest >= Hutspiel.restlohnt ? dran : (dran + 1) % banden);
        expect(s.runde, leer ? runde + 1 : runde);
        if (z.nextInt(4) == 0) s = Hutspiel.aus(s.toJson(), z)!;
      }
      expect(erraten.every((r) => r.length == n), isTrue);
      expect(s.summen.fold(0, (a, b) => a + b), n * arten);
      expect(s.hartnaeckig, isNotNull);
    }
  });

  test('Gleiche Zettel erkennt der Hut auch anders geschrieben, Unlesbares wirft er weg', () {
    expect(Hutspiel.schluessel('Der Hund!'), Hutspiel.schluessel('hund'));
    expect(Hutspiel.schluessel('Omas  Kartoffelsalat'), Hutspiel.schluessel('omas kartoffelsalat.'));
    expect(Hutspiel.schluessel('Das Ei'), isNot(Hutspiel.schluessel('Das Eis')));
    expect(Hutspiel.schluessel('Köln'), isNot(Hutspiel.schluessel('Kln')));
    for (final j in [null, 3, const <String, Object?>{}, {'zettel': 4}, {...Hutspiel(zettel: stapel(9), banden: [0], sekunden: 60).toJson(), 'drin': 'x'}]) {
      expect(Hutspiel.aus(j), isNull);
    }
  });

  test('Eigene Zettel landen einmal in der Schublade, fremde nie', () {
    final meta = MetaStore.memory();
    void spiele(List<Zettel> z) => meta.gesucht.merkeHutstart(Hutspiel(zettel: z, banden: [0, 1], sekunden: 45));
    spiele([(text: 'Der Hund', eigen: true), (text: 'Fremd', eigen: false), (text: 'Tante Gerda', eigen: true)]);
    spiele([(text: 'hund', eigen: true), (text: 'Tante Inge', eigen: true)]);
    expect(meta.gesucht.eigene, ['Der Hund', 'Tante Gerda', 'Tante Inge']);
    expect(meta.gesucht.hutlauf, isNotNull);
    meta.gesucht.wirfZettelWeg('Der Hund');
    expect(meta.gesucht.eigene, ['Tante Gerda', 'Tante Inge']);
    spiele([for (var i = 0; i < 80; i++) (text: 'A$i', eigen: true)]);
    for (var j = 0; j < 4; j++) {
      spiele([for (var i = 0; i < 80; i++) (text: 'B$j $i', eigen: true)]);
    }
    expect(meta.gesucht.eigene.length, Gesuchtstand.schublade);
  });

  void buehne(WidgetTester t, Size groesse) {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget app(MetaStore meta, Gesuchtvorrat v, {bool hut = false, Key? key}) => ChangeNotifierProvider.value(
    value: meta,
    child: MaterialApp(
      theme: buildMordakteTheme(),
      locale: const Locale('de'),
      supportedLocales: L.supportedLocales,
      localizationsDelegates: L.localizationsDelegates,
      home: GesuchtSeite(key: key, zurueck: '/', hut: hut, vorrat: v, leute: gesichter(), saat: 4),
    ),
  );

  testWidgets('Am kleinen Handy: zu dritt schreiben, unterbrechen, drei Runden, und die Zettel sind danach eine Schublade', (t) async {
    buehne(t, const Size(360, 640));
    final meta = MetaStore.memory(), v = gesuchtvorrat(), s = Hutspieler(t);
    await t.pumpWidget(app(meta, v));
    await s.warte();
    await s.tippe('gesucht-hut');
    const zettel = ['Tante Gerda', 'Der Bus um sieben', 'Kartoffelsalat', 'Unser Keller', 'Ein Gummistiefel', 'Der Nachbar mit dem Laubbläser', 'Zahnpasta', 'Oma auf dem Trampolin', 'Mein altes Fahrrad'];
    for (final (i, text) in zettel.indexed) {
      if (i > 0 && i % 3 == 0) await s.tippe('hut-naechste');
      await s.schreibe(text);
      expect(s.abend.zettel.length, i + 1);
      expect(s.zeigt('hut-naechste'), i % 3 == 2, reason: 'Nach dreien geht das Handy weiter.');
    }
    // Zweimal dasselbe kommt nicht hinein.
    await s.tippe('hut-noch-einer');
    await s.schreibe('tante gerda!');
    expect((s.abend.zettel.length, s.zeigt('hut-meldung')), (9, true));
    await s.tippe('hut-ziehen');
    expect(s.abend.zettel.last.eigen, isFalse);

    // Weglegen und wiederkommen: Alles liegt noch im Hut.
    await t.pumpWidget(app(meta, v, hut: true, key: const ValueKey('neu')));
    await s.warte();
    expect(s.abend.zettel.length, 10);
    await s.tippe('hut-los');
    await s.rate((_) => true);
    await s.tippe('hut-eintragen');
    final stand = s.abend.spiel!.toJson();
    await t.pumpWidget(app(meta, v, hut: true, key: const ValueKey('noch einmal')));
    await s.warte();
    expect(s.abend.spiel!.toJson()['punkte'], stand['punkte'], reason: 'Der Abend geht weiter, wo er war.');
    await s.spiele();
    expect(s.zeigt('hut-ende'), isTrue);
    final fertig = s.abend.spiel!;
    expect(fertig.summen.fold(0, (a, b) => a + b), 30);
    expect((meta.gesucht.huete, meta.gesucht.spiele, meta.gesucht.hutlauf, meta.gesucht.eigene.length), (1, 1, null, 9));

    await s.tippe('hut-nochmal');
    await s.tippe('hut-alte');
    expect(s.abend.zettel.length, 9);
    await s.tippe('hut-schublade');
    await s.tippe('hut-weg-0');
    expect(meta.gesucht.eigene.length, 8);
    await s.tippe('hut-schublade-zu');
    await s.tippe('hut-leeren');
    await s.tippe('hut-leeren');
    expect(s.abend.zettel, isEmpty);
  });

  testWidgets('Am Rechner alle zusammen mit Zugabe, der Hut nur mit fremden Zetteln', (t) async {
    buehne(t, const Size(1280, 720));
    final meta = MetaStore.memory(), s = Hutspieler(t, saat: 9);
    await t.pumpWidget(app(meta, gesuchtvorrat(), hut: true));
    await s.warte();
    await s.tippe('hut-auffuellen');
    await s.tippe('gesucht-banden-1');
    await s.tippe('hut-zugabe');
    await s.tippe('hut-los');
    await s.spiele();
    expect((s.zeigt('hut-ende'), s.abend.spiel!.summe(0), meta.gesucht.eigene.length), (true, 80, 0));
  });

  testWidgets('Zwölf eigene Zettel sind eine Schublade im gewöhnlichen Spiel', (t) async {
    buehne(t, const Size(390, 844));
    final meta = MetaStore.memory(), s = Hutspieler(t);
    meta.gesucht.merkeHutstart(Hutspiel(zettel: [for (var i = 0; i < 12; i++) (text: 'Eigener Zettel $i', eigen: true)], banden: [0, 1], sekunden: 45));
    await t.pumpWidget(app(meta, gesuchtvorrat()));
    await s.warte();
    expect(s.zeigt('gesucht-fach-eigene'), isTrue);
  });
}
