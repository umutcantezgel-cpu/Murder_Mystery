import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/alibi_seite.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/alibi/stand.dart';
import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/alibi/zeichenblatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    const kanal = MethodChannel('mordakte/geraet');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(kanal, (_) async => null);
  });
  final roh = jsonDecode(File('content/alibi/vorrat.json').readAsStringSync()) as Map<String, dynamic>;

  for (final (name, groesse, sprache, dazu) in const [('Handy, zu dritt', Size(360, 640), 'de', 0), ('PC, zu acht', Size(1280, 720), 'en', 5)]) {
    testWidgets('Ein ganzes Spiel ($name)', (t) async {
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final vorrat = Alibivorrat(roh, sprache), meta = MetaStore.memory();
      meta.alibi.merkeTisch([for (final g in vorrat.leute.entries.take(3)) (g.key, g.value.name)], 3, {...Rundenart.values});
      await t.pumpWidget(ChangeNotifierProvider.value(
        value: meta,
        child: MaterialApp(theme: buildMordakteTheme(), locale: Locale(sprache), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: AlibiSeite(zurueck: '/', saat: 4, vorrat: vorrat)),
      ));
      final seite = t.state<AlibiSeiteState>(find.byType(AlibiSeite));
      Future<void> warte([int ms = 400]) async {
        for (var i = 0; i < ms ~/ 100; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> tippe(String key) async {
        final wo = find.byKey(ValueKey(key));
        await t.ensureVisible(wo);
        await warte(200);
        await t.tap(wo);
        await warte();
        expect(t.takeException(), isNull, reason: key);
      }

      await warte();
      for (var i = 0; i < dazu; i++) {
        await tippe('alibi-dazu');
      }
      await t.enterText(find.byType(TextField).first, 'Mia');
      await tippe('alibi-los');
      expect(seite.spiel!.leute, hasLength(3 + dazu));
      expect(seite.spiel!.leute.first.name, 'Mia');
      while (seite.spiel!.phase != Alibiphase.ende) {
        final s = seite.spiel!, n = s.leute.length;
        switch (s.phase) {
          case Alibiphase.ansage:
            await tippe('alibi-austeilen');
          case Alibiphase.karten:
            // Ohne die Karte gesehen zu haben, geht es nicht weiter, und losgelassen liegt sie wieder verdeckt.
            final dran = s.dran, geheim = Kartentext.fuer(L.of(t.element(find.byType(Geheimkarte))), s, dran).text;
            await t.tap(find.byKey(const ValueKey('alibi-gemerkt')), warnIfMissed: false);
            await warte();
            expect(s.dran, dran);
            expect(find.text(geheim), findsNothing);
            final finger = await t.startGesture(t.getCenter(find.byType(Geheimkarte)));
            await warte(1000);
            expect(find.text(geheim), findsOneWidget);
            await finger.up();
            await warte();
            expect(find.text(geheim), findsNothing);
            await tippe('alibi-gemerkt');
          case Alibiphase.fragen:
            if (s.genug) {
              await tippe('alibi-genug');
            } else if (s.jetzt.wen == null) {
              await tippe('alibi-drei');
              await warte(4000);
              await tippe('alibi-weiter');
            } else {
              await tippe('alibi-andere');
              await tippe('alibi-weiter');
            }
          case Alibiphase.zeichnen:
            final blatt = t.getRect(find.byType(Zeichenblatt)), stift = await t.startGesture(blatt.center);
            await stift.moveBy(const Offset(20, 10));
            await stift.moveBy(const Offset(20, -30));
            await stift.up();
            await warte();
            await tippe('alibi-strich');
          case Alibiphase.beraten:
            // In der zweiten Runde wird offen gezeigt.
            if (s.runde == 1) {
              await tippe('alibi-zeigt');
              await warte(4000);
              await tippe('alibi-gezeigt');
            } else {
              await tippe('alibi-abstimmen');
            }
          case Alibiphase.stimmen:
            if (s.runde != 1) await tippe('alibi-ich');
            await tippe('alibi-verdacht-${s.dran == s.r.falsch ? (s.dran + 1) % n : s.r.falsch}');
            await tippe('alibi-einwerfen');
          case Alibiphase.auftritt:
            await warte(9000);
            await tippe('alibi-nach-auftritt');
          case Alibiphase.raten:
            await tippe('alibi-tipp-${s.r.richtig}');
            await tippe('alibi-geraten');
          case Alibiphase.stand:
            await warte(1500);
            await tippe('alibi-naechste');
          case Alibiphase.ende:
            break;
        }
      }
      // Jede Runde wurde aufgedeckt: Alle anderen haben zwei Punkte, das falsche Alibi zwei fürs Wissen.
      expect([for (final p in seite.spiel!.leute) p.punkte], everyElement(6));
      expect(meta.alibi.spiele, 1);
      expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.leute.length, meta.stammrunde.lauf.halter), ('alibi', seite.spiel!.leute.length, null), reason: 'steht es bei allen gleich, gewinnt niemand');
      expect(find.byKey(const ValueKey('zur-stammrunde')), findsOneWidget);
      expect(meta.alibi.sterne, 3);
      expect(meta.alibi.leute.first.$2, 'Mia');
      final buch = await t.runAsync(Skizzenbuch.lies);
      expect(buch!.single.striche, isNotEmpty);
      await tippe('alibi-tisch');
      await tippe('alibi-buch');
      expect(find.text(buch.single.motiv), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
