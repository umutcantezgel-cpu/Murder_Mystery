import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zwerge.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/zwerge.dart';
import 'package:mordakte/handgriffe/zwerge_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Das Spiel hinter dem Schirm und die Bildpunkte je Einheit.
(ZwergeSpiel, double) _spiel(WidgetTester t) {
  final z = t.state(find.byType(Zwergenregal)) as dynamic;
  return (z.spiel as ZwergeSpiel, z.einheit as double);
}

void main() {
  setUpAll(echteSchriften);

  test('Jeder Zwerg lässt sich zeichnen, und die Schilder liegen durcheinander', () {
    final s = ZwergeSpiel(zwergeSzene);
    expect(s.zwerge.map((z) => z.art).toSet(), Zwergenbild.arten.keys.toSet());
    expect(s.stapel.toSet().length, 12);
    expect(s.stapel, isNot([for (var i = 0; i < 12; i++) i]));
  });

  test('Schild und Regal liegen auf hohen und breiten Schirmen nebeneinander, nicht übereinander', () {
    for (final r in const [Rect.fromLTWH(0, 0, 52, 90), Rect.fromLTWH(0, 0, 110, 48), Rect.fromLTWH(0, 0, 118, 32)]) {
      final s = ZwergeSpiel(zwergeSzene)..stelleAuf(r);
      expect(s.brett.overlaps(s.regal), isFalse);
      expect(r.inflate(0.01).contains(s.regal.topLeft) && r.inflate(0.01).contains(s.regal.bottomRight), isTrue);
      expect(s.zwerge.first.ort.width, greaterThan(9));
    }
  });

  test('Weiter legt ein Schild nach hinten, falsch behält man es', () {
    final s = ZwergeSpiel(zwergeSzene), erstes = s.stapel.first;
    s.weiter();
    expect(s.stapel.last, erstes);
    expect(s.haenge((s.stapel.first + 1) % 12), isFalse);
    expect(s.stapel.length, 12);
    expect(s.haenge(s.stapel.first), isTrue);
    expect(s.gehaengt, 1);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: einmal daneben, eines gezogen, elf angetippt', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zwergeSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (s, u) = _spiel(t);
      await t.tapAt(s.zwerge[(s.stapel.first + 1) % 12].ort.center * u);
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Das passt nicht.'), findsOneWidget);
      final g = await t.startGesture(s.brett.center * u);
      for (var i = 0; i < 6; i++) {
        await g.moveBy((s.zwerge[s.stapel.first].ort.center - s.brett.center) * u / 6);
        await t.pump(const Duration(milliseconds: 20));
      }
      await g.up();
      await t.pump(const Duration(milliseconds: 50));
      expect(s.gehaengt, 1);
      while (!s.geschafft) {
        await t.tapAt(s.zwerge[s.stapel.first].ort.center * u);
        await t.pump(const Duration(milliseconds: 50));
      }
      await warte(t, 60);
      await t.tap(find.byKey(const Key('zwerge-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: mit den Pfeiltasten zum Zwerg, mit Enter umhängen', (t) async {
    await zeigeHandgriff(t, zwergeSzene, groesse: const Size(1280, 720));
    final (s, _) = _spiel(t);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(s.stapel.length, 12);
    final ziel = s.zwerge[s.stapel.first].ort, z = t.state(find.byType(Zwergenregal)) as dynamic;
    Future<void> halte(LogicalKeyboardKey k, bool Function() bis) async {
      await t.sendKeyDownEvent(k);
      for (var i = 0; i < 90 && !bis(); i++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.sendKeyUpEvent(k);
    }

    await halte(LogicalKeyboardKey.arrowRight, () => (z.zeiger as Offset).dx > ziel.center.dx);
    final hoch = ziel.center.dy < (z.zeiger as Offset).dy;
    await halte(hoch ? LogicalKeyboardKey.arrowUp : LogicalKeyboardKey.arrowDown, () => hoch ? (z.zeiger as Offset).dy < ziel.center.dy : (z.zeiger as Offset).dy > ziel.center.dy);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(s.gehaengt, 1);
    await t.pumpWidget(const SizedBox());
  });
}
