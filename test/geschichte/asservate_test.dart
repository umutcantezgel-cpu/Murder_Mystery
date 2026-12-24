import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/ablage.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/asservate.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/meta/meta_store.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, List<String>> bestand;
  Future<Sortierrunde?> mische(MetaStore m, bool akten, int kaesten, int samen) =>
      Sortierspiel.mische(m, nachAkten: akten, kaesten: kaesten, detektei: 'D', kapitel: (nr) => 'Kapitel $nr', zufall: math.Random(samen));

  MetaStore meta(Iterable<String> kapitel) {
    final m = MetaStore.memory();
    for (final k in kapitel) {
      m.schliesseErmittlung(k, sterne: 2, minuten: 50, mitgenommen: bestand[k]!.skip(bestand[k]!.length > 6 ? 1 : 0));
    }
    return m;
  }

  setUpAll(() async {
    bestand = Asservate.bestand(await Ermittlungen.verzeichnis());
    // Vor der Uhr der Seitentests laden.
    await mische(meta(['geschichte_01', 'schlosskeller_01', 'schlosskeller_02']), true, 3, 1);
  });

  test('Jedes Stück steht mit Titel in seinem Kapitel', () async {
    final alle = await Asservate.laden(bestand.keys);
    expect({for (final x in alle) x.fakt.id}, {for (final x in bestand.values) ...x});
    expect([for (final x in alle) if (!bestand[x.kapitel]!.contains(x.fakt.id) || x.fakt.titel.isEmpty) x.fakt.id], isEmpty);
  });

  test('Sortieren geht, sobald es zwei Kästen gibt, und nur mit eigenen Funden', () async {
    expect(Sortierspiel.moeglich(meta(['geschichte_01']), bestand, nachAkten: true), isFalse);
    expect(Sortierspiel.moeglich(meta(['geschichte_01']), bestand, nachAkten: false), isFalse);
    final m = meta(['geschichte_01', 'schlosskeller_01', 'schlosskeller_02', 'schlosskeller_03', 'gewoelbe_01', 'ravensmoor_01']);
    for (final akten in const [true, false]) {
      for (final (kaesten, samen) in const [(3, 1), (4, 2), (3, 3), (4, 4)]) {
        final r = (await mische(m, akten, kaesten, samen))!;
        expect(r.kaesten.length, akten ? kaesten : 3);
        expect(r.stapel.length, Sortierspiel.laenge);
        expect({for (final x in r.stapel) x.stueck.fakt.id}.length, r.stapel.length);
        for (final x in r.stapel) {
          expect(m.mitgenommen, contains(x.stueck.fakt.id));
          expect(r.kaesten[x.kasten].id, akten ? Kartei.reiheVon(x.stueck.kapitel) : x.stueck.kapitel);
        }
      }
    }
  });

  testWidgets('Eine Runde ohne Fehler bringt das Abzeichen, gezogen oder getippt', (t) async {
    final m = meta(['geschichte_01', 'schlosskeller_01', 'schlosskeller_02']);
    final r = (await t.runAsync(() => mische(m, true, 3, 5)))!;
    await zeigeImThema(t, (_) => AblageSeite(meta: m, nachAkten: true, zufall: math.Random(5), onZu: () {}), groesse: const Size(360, 640));
    final karte = find.byKey(const ValueKey('ablage-karte'));
    for (var i = 0; i < 40 && karte.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 20));
    }
    for (final (i, x) in r.stapel.indexed) {
      final kasten = find.byKey(ValueKey('ablage-${x.kasten}'));
      if (i.isEven) {
        await t.tap(kasten);
      } else {
        await t.timedDragFrom(t.getCenter(karte), t.getCenter(kasten) - t.getCenter(karte), const Duration(milliseconds: 200));
      }
      await t.pump(const Duration(milliseconds: 20));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(milliseconds: 20));
    }
    expect(find.text('12 von 12 richtig'), findsOneWidget);
    expect(m.geschichteGetan(Abzeichen.ablage.tat), isTrue);
    expect(m.ablageSerie, 12);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Was falsch lag, steht danach da', (t) async {
    final m = meta(['geschichte_01', 'schlosskeller_01', 'schlosskeller_02']);
    await zeigeImThema(t, (_) => AblageSeite(meta: m, nachAkten: true, zufall: math.Random(5), onZu: () {}), groesse: const Size(1280, 720));
    for (var i = 0; i < 40 && find.byKey(const ValueKey('ablage-karte')).evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 20));
    }
    for (var i = 0; i < Sortierspiel.laenge; i++) {
      await t.tap(find.byKey(const ValueKey('ablage-0')));
      await t.pump(const Duration(milliseconds: 20));
      await t.pump(const Duration(milliseconds: 1400));
      await t.pump(const Duration(milliseconds: 20));
    }
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Im falschen Kasten gelandet'), findsOneWidget);
    expect(find.byType(Stueckbild, skipOffstage: false), findsWidgets);
    expect(m.geschichteGetan(Abzeichen.ablage.tat), isFalse);
    // Auch ohne Maus lässt sich ein Stück noch einmal ansehen.
    final seite = Navigator.of(t.element(find.byType(AblageSeite)));
    expect(seite.canPop(), isFalse);
    Focus.of(t.element(find.descendant(of: find.byKey(const ValueKey('daneben-0'), skipOffstage: false), matching: find.byType(Stueckbild, skipOffstage: false)))).requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 600));
    expect(seite.canPop(), isTrue);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
