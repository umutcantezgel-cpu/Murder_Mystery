import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/kabinett/turnier.dart';
import 'package:mordakte/kabinett/turnier_seite.dart';
import 'package:mordakte/kabinett/werkstatt.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:provider/provider.dart';

import '../party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final w = Werkstatt(jsonDecode(File('content/kabinett/vorrat.json').readAsStringSync()) as Json, 'de');

  test('Punkte: der Stempel zählt, und die Schnellsten bekommen etwas dazu', () {
    expect(Turnier.rechne([(guete: 3, sekunden: 60), (guete: 1, sekunden: 20)]), [3, 3]);
    expect(Turnier.rechne([(guete: 3, sekunden: 60), (guete: 0, sekunden: 5)]), [5, 0]);
    expect(Turnier.rechne([(guete: 2, sekunden: 40), (guete: 2, sekunden: 30), (guete: 3, sekunden: 90)]), [3, 4, 3]);
    expect(Turnier.rechne([(guete: 2, sekunden: 30), (guete: 2, sekunden: 30), (guete: 1, sekunden: 50)]), [4, 4, 2]);
    expect(Turnier.rechne([(guete: 0, sekunden: 30), (guete: 0, sekunden: 30)]), [0, 0]);
  });

  test('Jedes Turnier geht zu Ende, jeder ist gleich oft dran, und keine Schublade kommt zweimal', () {
    for (var saat = 0; saat < 200; saat++) {
      final r = Random(saat), n = 2 + r.nextInt(5), runden = const [3, 5, 7][r.nextInt(3)];
      final t = Turnier(leute: [for (var i = 0; i < n; i++) Mitspieler('$i', 'P$i')], runden: runden, stufe: 1, arten: w.frische, saat: saat);
      final arten = <String>[], aufgaben = <int>{}, gewaehlt = List.filled(n, 0);
      while (t.phase != TurnierPhase.ende) {
        switch (t.phase) {
          case TurnierPhase.aussuchen:
            expect(t.auswahl.toSet(), hasLength(3));
            expect(t.leute[t.waehlt].punkte, t.leute.map((p) => p.punkte).reduce(min));
            gewaehlt[t.waehlt]++;
            t.waehle(t.auswahl[r.nextInt(3)]);
            arten.add(t.art!);
            expect(t.dran, t.waehlt);
          case TurnierPhase.spielen:
            expect(aufgaben.add(t.aufgabe.saat), isTrue);
            expect(t.aufgabe.art, t.art);
            t.fertig((guete: r.nextInt(4), sekunden: 1 + r.nextInt(120)));
          case _:
            t.weiter();
        }
      }
      expect(arten.toSet(), hasLength(runden), reason: '$saat');
      for (final p in t.leute) {
        expect(p.zuege, hasLength(runden));
        expect(p.punkte, inInclusiveRange(0, t.hoechstens));
      }
      final rang = t.rangfolge;
      for (var i = 1; i < n; i++) {
        expect(rang[i - 1].punkte, greaterThanOrEqualTo(rang[i].punkte));
      }
    }
  });

  for (final (name, groesse) in const [('Handy', Size(360, 640)), ('PC', Size(1280, 720))]) {
    testWidgets('Ein ganzes Turnier zu dritt ($name)', (t) async {
      t.view.physicalSize = groesse;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      var zu = false;
      final meta = MetaStore.memory();
      await t.pumpWidget(ChangeNotifierProvider.value(value: meta, child: MaterialApp(
        theme: buildMordakteTheme(),
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: TurnierSeite(werkstatt: w, saat: 5, onZu: () => zu = true),
      )));
      Future<void> tippe(String key) async {
        final f = find.byKey(ValueKey(key));
        await t.ensureVisible(f);
        await t.pump(const Duration(milliseconds: 400));
        await t.tap(f);
        await t.pump(const Duration(milliseconds: 400));
      }

      await tippe('turnier-dazu');
      expect(find.byType(TextField), findsNWidgets(3));
      await t.enterText(find.byType(TextField).first, 'Mia');
      await tippe('turnier-los');
      final TurnierSeiteState seite = t.state(find.byType(TurnierSeite));
      expect(seite.turnier!.leute.first.name, 'Mia');
      while (seite.turnier!.phase != TurnierPhase.ende) {
        switch (seite.turnier!.phase) {
          case TurnierPhase.aussuchen:
            await tippe('turnier-lade-1');
          case TurnierPhase.spielen:
            await tippe('turnier-bereit');
            final szene = t.widget<HandgriffSzene>(find.byType(HandgriffSzene));
            // Aufgeben fragt nach. Wer weiterspielt, bleibt an der Aufgabe.
            szene.onZurueck!();
            await t.pump(const Duration(milliseconds: 600));
            await t.tap(find.text('Weiterspielen'));
            await t.pump(const Duration(milliseconds: 600));
            expect(seite.turnier!.phase, TurnierPhase.spielen);
            szene.onFertig(const HandgriffErgebnis(geschafft: true, guete: 3));
            await t.pump(const Duration(milliseconds: 400));
          case _:
            await t.pump(const Duration(seconds: 2));
            await tippe('turnier-weiter');
        }
        expect(t.takeException(), isNull, reason: '${seite.turnier!.phase}');
      }
      expect(find.byKey(const ValueKey('turnier-revanche')), findsOneWidget);
      expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.leute.length, meta.stammrunde.mitglieder.any((m) => m.name == 'Mia')), ('kabinett', 3, true));
      await tippe('turnier-revanche');
      expect(seite.turnier!.phase, TurnierPhase.aussuchen);
      expect(seite.turnier!.leute.first.punkte, 0);
      expect(zu, isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    });
  }
}
