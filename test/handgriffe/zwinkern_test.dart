import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/zwinkern_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Lässt es laufen und blinzelt, sobald [wann] es sagt.
List<Zwinkerereignis> _spiele(ZwinkerSpiel s, double sek, {bool Function()? wann}) {
  final was = <Zwinkerereignis>[];
  for (var t = 0.0; t < sek && !s.geschafft; t += 0.02) {
    if (wann?.call() ?? false) was.addAll(s.blinzle());
    was.addAll(s.schritt(0.02));
  }
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Wer beim dritten Lämpchen blinzelt, spielt eine makellose Leiche', () {
    final s = ZwinkerSpiel(zwinkerSzene)..blinzle();
    final was = _spiele(s, 60, wann: () => s.lampen == 3 && s.trocken > 0.1);
    expect(was.last, Zwinkerereignis.geschafft);
    expect(s.patzer, 0);
    expect(s.ergebnis.guete, 3);
  });

  test('Vor dem ersten Blinzeln geschieht nichts', () {
    final s = ZwinkerSpiel(zwinkerSzene);
    expect(_spiele(s, 5), isEmpty);
    expect(s.trocken, 0);
  });

  test('Bei Rot geblinzelt: Schnitt, und dieselbe Aufnahme noch einmal', () {
    final s = ZwinkerSpiel(zwinkerSzene)..blinzle();
    while (!s.rot) {
      s.schritt(0.02);
    }
    expect(s.blinzle(), [Zwinkerereignis.geblinzelt, Zwinkerereignis.schnitt]);
    expect(s.rot, isFalse);
    expect(s.nummer, 0);
    expect(s.patzer, 1);
  });

  test('Wer gar nichts tut, blinzelt irgendwann von selbst', () {
    final s = ZwinkerSpiel(zwinkerSzene)..blinzle();
    final was = _spiele(s, 9);
    expect(was, contains(Zwinkerereignis.schnitt));
    expect(s.patzer, 1);
  });

  test('Mit einem Tipp blinzelt es sich im richtigen Augenblick', () {
    final s = ZwinkerSpiel(zwinkerSzene)..blinzle();
    for (var i = 0; i < 3; i++) {
      s.tipp();
      final n = s.nummer;
      while (s.nummer == n) {
        s.schritt(0.02);
      }
    }
    expect(s.geschafft, isTrue);
    expect(s.patzer, 0);
    expect(s.ergebnis.guete, 1);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: einmal verpatzt, dann mit Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zwinkerSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final mitte = t.getCenter(find.byKey(const Key('zwinkern-flaeche')));
      await t.tapAt(mitte);
      for (var i = 0; i < 200 && find.text('Ruhe bitte.').evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.tapAt(mitte);
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Schnitt!'), findsOneWidget);
      for (var i = 0; i < 900 && find.byKey(const Key('zwinkern-fertig')).evaluate().isEmpty; i++) {
        if (i % 40 == 0 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')));
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.tap(find.byKey(const Key('zwinkern-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: die Leertaste blinzelt', (t) async {
    await zeigeHandgriff(t, zwinkerSzene, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    for (var i = 0; i < 200 && find.text('Ruhe bitte.').evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Ruhe bitte.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
