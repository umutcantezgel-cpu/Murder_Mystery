import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/ohrenzeuge/band.dart';
import 'package:mordakte/ohrenzeuge/band_seite.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';
import 'package:mordakte/ohrenzeuge/ohrenzeuge_seite.dart';
import 'package:mordakte/ohrenzeuge/wuerfel.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(Kisten.laden);
  final kisten = [for (final (i, n) in Kisten.namen.indexed) Kisten.lies(File('content/ohrenzeuge/$n.txt').readAsStringSync(), i)];

  testWidgets('das erste Band: Schuhe in die Spuren legen, antworten, Licht an', (t) async {
    t.view
      ..physicalSize = const Size(1440, 2200)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory();
    var fertig = false;
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: BandSeite(kiste: kisten.first, band: kisten.first.baender.first, titel: 'Probe', kennung: 'laden.1', onGeloest: () => fertig = true, onZu: () {}),
      ),
    ));
    Future<void> tippe(String key) async {
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.tap(find.byKey(ValueKey(key)));
      await t.pump(const Duration(milliseconds: 200));
    }

    for (final (i, wer) in ['wimmer', 'krautwurst', 'ferdl'].indexed) {
      await tippe('schuh-$wer');
      await tippe('spur-$i');
    }
    await tippe('antwort-0-${kisten.first.baender.first.fragen.first.richtig}');
    await tippe('ohr-pruefen');
    expect(fertig, isFalse, reason: 'Zwei Paar Schuhe sind vertauscht.');
    for (final (i, wer) in [(1, 'ferdl'), (2, 'krautwurst')]) {
      await tippe('schuh-$wer');
      await tippe('spur-$i');
    }
    await tippe('ohr-pruefen');
    await t.pump(const Duration(seconds: 3));
    expect(fertig, isTrue);
    expect(meta.baender['laden.1'], 2);
    expect(find.text('Licht an!'), findsOneWidget);
  });

  test('ein loses Band findet man an seinem Fund wieder', () {
    expect(LoseBaender.ausFund(LoseBaender.fund(4711, 4)), (4711, 4));
    for (final falsch in [null, '', '0.4', '4711', '4711.8', '4711.4.1', 'x.1', '100000.1']) {
      expect(LoseBaender.ausFund(falsch), isNull, reason: '$falsch');
    }
  });

  testWidgets('ein geschicktes Band liegt gleich im Gerät', (t) async {
    t.view
      ..physicalSize = const Size(1440, 2200)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: MetaStore.memory(),
      child: MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: const OhrenzeugeSeite(fund: '4711.2', von: ' Anna ', zurueck: '/'),
      ),
    ));
    for (var i = 0; i < 20 && find.byType(BandSeite).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 100));
    }
    final (kiste, band) = LoseBaender.lose(kisten, 4711, 2);
    final seite = t.widget<BandSeite>(find.byType(BandSeite));
    expect(seite.band.zeilen, band.zeilen);
    expect(seite.titel, '${kiste.name.text}, Fund von Anna');
  });

  for (final sprache in ['de', 'en']) {
    test('Poldi und Ida haben für alles, was sie sagen, eine Aufnahme ($sprache)', () {
      final band = Kapitelstimme.aus('ohrenzeuge', File('assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}ohrenzeuge/zeilen.band').readAsBytesSync());
      final stumm = [
        for (final s in [
          for (final k in kisten) ...[k.brief, k.vor, k.nach, for (final b in k.baender) ...[b.vor, b.tipp, b.nach]],
          for (var i = 0; i < 300; i++)
            if (LoseBaender.lose(kisten, i, i % 7 + 1).$2 case final b) ...[b.vor, b.tipp, b.nach],
        ])
          if (s.de.isNotEmpty)
            for (final a in Satz.absaetze(sprache == 'de' ? s.de : s.en))
              if (Satz.stimme(a) case (final wer, final wort) when !band.hat(wer, wort)) a,
      ];
      expect(stumm.toSet(), isEmpty);
    });
  }
}
