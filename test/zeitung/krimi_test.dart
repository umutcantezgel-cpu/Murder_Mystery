import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/tage.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/zeitung/krimi.dart';
import 'package:mordakte/zeitung/stand.dart';
import 'package:mordakte/zeitung/zeitung_seite.dart';
import 'package:provider/provider.dart';

import '../schriften.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(ladeSchriften);
  tearDown(() {
    Nachtkalender.uhr = DateTime.now;
    sprache.value = 'de';
  });

  test('Jede Woche hat ihren Krimi, festliche Wochen haben ihren eigenen', () async {
    final v = await Krimivorrat.laden('de'), en = await Krimivorrat.laden('en');
    expect(v.woche(DateTime(2026, 12, 24)).titel, 'Der Stern auf der Tanne');
    expect(v.woche(DateTime(2026, 12, 27)).kennung, '2026-12-21', reason: 'Sonntag gehört zur selben Woche');
    expect(v.woche(DateTime(2027, 1, 3)).titel, 'Zwölf Schläge');
    expect(v.woche(DateTime(2027, 12, 25)).titel, 'Der Stern auf der Tanne', reason: 'auch im nächsten Jahr');
    final gewoehnlich = [for (var i = 0; i < v.anzahl; i++) v.woche(DateTime(2027, 1, 4 + i * 7)).titel];
    expect(gewoehnlich.take(v.anzahl - 2).toSet(), hasLength(v.anzahl - 2), reason: 'Erst wenn alle dran waren, kommt einer wieder');
    for (var i = 0; i < v.anzahl; i++) {
      final k = v.woche(DateTime(2026, 12, 21 + i * 7)), e = en.woche(k.montag);
      expect(e.wars, k.wars);
      for (var p = 0; p < 5; p++) {
        expect(k.entlastetAm(p) == null, p == k.wars, reason: '${k.titel}, Person ${p + 1}');
      }
      for (var t = 1; t <= 7; t++) {
        expect(k.anriss(t).length, inInclusiveRange(10, 170), reason: '${k.titel}, Teil $t: ${k.anriss(t)}');
        expect(e.anriss(t).length, inInclusiveRange(10, 170), reason: '${e.titel}, part $t: ${e.anriss(t)}');
      }
    }
  });

  test('Der Sammelband hat zwölf Fälle und verrät keinen, der noch in der Zeitung kommt', () async {
    final v = await Krimivorrat.laden('de');
    for (final tag in [DateTime(2026, 12, 24), DateTime(2027, 1, 6), DateTime(2027, 5, 2), DateTime(2028, 9, 9)]) {
      final band = [for (final k in v.sammelband(tag)) k.titel];
      expect(band.toSet(), hasLength((v.anzahl - 2) ~/ 2), reason: '$tag');
      for (var w = 0; w < 10; w++) {
        expect(band, isNot(contains(v.woche(DateTime(tag.year, tag.month, tag.day + w * 7)).titel)), reason: '$tag, Woche $w');
      }
    }
    // Der Fall der letzten Woche liegt obenauf und gilt als gelöst, wenn er es in seiner Woche war.
    final obenauf = v.sammelband(DateTime(2027, 1, 13)).first, woche = v.woche(DateTime(2027, 1, 6));
    expect((obenauf.titel, obenauf.woche, obenauf.kennung == woche.kennung), (woche.titel, woche.kennung, false));
    final s = Zeitungsstand({})..loeseKrimi(woche.kennung, richtig: true);
    expect(s.krimiKennung(fall: obenauf.kennung, woche: obenauf.woche), woche.kennung);
    // Angefangenes bleibt auch dann liegen, wenn seine Woche lange her ist.
    expect(v.sammelband(DateTime(2027, 6), dabei: (k) => k.nummer == obenauf.nummer).where((k) => k.nummer == obenauf.nummer), hasLength(1));
  });

  test('Ein früher richtiger Tipp zählt mehr, nach der Auflösung ändert sich nichts mehr', () {
    Map<String, Object?> j = {};
    final s = Zeitungsstand({}, (neu) => j = neu)
      ..streicheVerdacht('w', 2)
      ..tippe('w', 2, 2);
    expect(s.krimi('w').gestrichen, isEmpty, reason: 'Wer der Tipp ist, ist nicht mehr durchgestrichen');
    s
      ..tippe('w', 3, 4)
      ..loeseKrimi('w', richtig: true)
      ..tippe('w', 1, 7)
      ..streicheVerdacht('w', 0);
    final neu = Zeitungsstand(j);
    expect((neu.krimi('w').tipp, neu.krimi('w').tag, neu.krimi('w').richtig, neu.krimi('w').gestrichen.length), (3, 4, true, 0));
    expect((neu.sterne, neu.krimisRichtig), (2, 1));
  });

  Future<void> warte(WidgetTester t, [int n = 14]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
      await t.pump(const Duration(milliseconds: 70));
    }
  }

  for (final (name, g, spr, schrift) in const [('Handy', Size(360, 740), 'de', 1.0), ('Handy mit großer Schrift', Size(360, 740), 'en', 1.6), ('PC', Size(1366, 768), 'de', 1.0)]) {
    testWidgets('$name: mitraten von Donnerstag bis Sonntag', (t) async {
      rootBundle.clear();
      sprache.value = spr;
      Nachtkalender.uhr = () => DateTime(2026, 12, 24, 9);
      t.view.physicalSize = g;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = MetaStore.memory(), l = lookupL(Locale(spr));
      Future<void> oeffne() async {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          ChangeNotifierProvider.value(
            value: meta,
            child: MaterialApp(
              theme: buildMordakteTheme(),
              locale: Locale(spr),
              localizationsDelegates: L.localizationsDelegates,
              supportedLocales: L.supportedLocales,
              builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: kind!),
              home: const ZeitungSeite(zurueck: '/'),
            ),
          ),
        );
        await warte(t);
      }

      Future<void> tippe(String key) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await warte(t, 4);
        await t.tap(find.byKey(ValueKey(key)));
        await warte(t, 8);
      }

      await oeffne();
      await tippe('zeitung-krimi');
      expect(find.text(l.zeitung_krimi_teil(4)), findsOneWidget);
      expect(find.text(l.zeitung_krimi_weiter(spr == 'de' ? 'Freitag' : 'Friday')), findsOneWidget);
      await tippe('krimi-strich-1');
      await tippe('krimi-tipp-3');
      expect(meta.zeitung.krimi('2026-12-21'), isA<Krimistand>().having((s) => (s.tipp, s.tag, s.gestrichen.single), 'Stand', (3, 4, 1)));

      Nachtkalender.uhr = () => DateTime(2026, 12, 27, 9);
      await oeffne();
      expect(find.text(l.zeitung_krimi_ende_heute), findsOneWidget);
      await tippe('zeitung-krimi');
      await tippe('krimi-aufloesen');
      expect(meta.zeitung.krimi('2026-12-21').richtig, isTrue);
      expect(find.text(l.zeitung_krimi_lohn(2, spr == 'de' ? 'Donnerstag' : 'Thursday')), findsOneWidget);
      expect(find.text(l.zeitung_krimi_wars), findsOneWidget);
      expect(find.byKey(const ValueKey('krimi-tipp-0')), findsNothing);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }

  for (final (name, g, spr, schrift) in const [('Handy', Size(360, 740), 'de', 1.0), ('Handy mit großer Schrift', Size(360, 740), 'en', 1.6), ('PC', Size(1366, 768), 'de', 1.0)]) {
    testWidgets('$name: ein Heft aus dem Sammelband an einem Stück', (t) async {
      rootBundle.clear();
      sprache.value = spr;
      Nachtkalender.uhr = () => DateTime(2026, 12, 24, 9);
      t.view.physicalSize = g;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final meta = MetaStore.memory(), l = lookupL(Locale(spr));
      final fall = (await t.runAsync(() => Krimivorrat.laden(spr)))!.sammelband(Nachtkalender.heute).first;
      rootBundle.clear();
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: meta,
          child: MaterialApp(
            theme: buildMordakteTheme(),
            locale: Locale(spr),
            localizationsDelegates: L.localizationsDelegates,
            supportedLocales: L.supportedLocales,
            builder: (context, kind) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift)), child: kind!),
            home: const ZeitungSeite(zurueck: '/'),
          ),
        ),
      );
      await warte(t);
      Future<void> tippe(String key) async {
        await t.ensureVisible(find.byKey(ValueKey(key)));
        await warte(t, 4);
        await t.tap(find.byKey(ValueKey(key)));
        await warte(t, 10);
      }

      await tippe('zeitung-sammelband');
      expect(find.text(l.zeitung_sammel_stand(0, 12)), findsOneWidget);
      await tippe('heft-${fall.nummer}');
      expect(find.text(fall.teile[1].text), findsNothing);
      await tippe('krimi-blaettern');
      expect(find.text(fall.teile[1].text), findsOneWidget);
      await tippe('krimi-tipp-${fall.wars}');
      expect(meta.zeitung.krimi(fall.kennung).tag, 2);
      for (var i = 2; i < 6; i++) {
        await tippe('krimi-blaettern');
      }
      expect(find.byKey(const ValueKey('krimi-blaettern')), findsNothing);
      await tippe('krimi-aufloesen');
      expect((meta.zeitung.krimi(fall.kennung).richtig, meta.zeitung.sterne), (true, 3));
      await tippe('krimi-naechster');
      expect(find.text(fall.titel), findsNothing);
      await t.binding.handlePopRoute();
      await warte(t);
      expect(find.text(l.zeitung_sammel_stand(1, 12)), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }
}
