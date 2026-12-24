import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/bilderschrift.dart';
import 'package:mordakte/handgriffe/bilderschrift.dart';
import 'package:mordakte/handgriffe/bilderschrift_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Das Spiel hinter dem Schirm und die Bildpunkte je Einheit.
(BilderschriftSpiel, double) _spiel(WidgetTester t) {
  final z = t.state(find.byType(Bilderwand)) as dynamic;
  return (z.spiel as BilderschriftSpiel, z.einheit as double);
}

void main() {
  setUpAll(echteSchriften);

  test('Jedes Zeichen der Wand lässt sich zeichnen', () {
    final s = BilderschriftSpiel(bilderschriftSzene);
    expect(s.zeichen.length, 48);
    expect(s.gesamt, 3);
    expect(s.zeichen.map((z) => z.art).toSet().difference(Bilderschrift.arten.keys.toSet()), isEmpty);
  });

  test('Die Wand passt auf hohe und breite Schirme', () {
    for (final r in const [Rect.fromLTWH(0, 0, 52, 90), Rect.fromLTWH(0, 0, 110, 48)]) {
      final s = BilderschriftSpiel(bilderschriftSzene)..stelleAuf(r);
      expect(s.zelle, greaterThan(7));
      for (final z in s.zeichen) {
        expect(r.inflate(0.01).contains(z.ort.topLeft) && r.inflate(0.01).contains(z.ort.bottomRight), isTrue);
      }
    }
  });

  test('Unter dem Staub zählt es erst, wenn man gewischt hat', () {
    final s = BilderschriftSpiel(bilderschriftSzene)..stelleAuf(const Rect.fromLTWH(0, 0, 52, 90));
    final i = s.zeichen.indexWhere((z) => z.gesucht && z.staub > 0), o = s.zeichen[i].ort.center;
    expect(s.tippeAn(i), isFalse);
    expect(s.daneben, 0);
    for (var k = 0; k < 10; k++) {
      s.wische(o, s.zelle * 0.4);
    }
    expect(s.tippeAn(i), isTrue);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: ein Vogel ist es nicht, dann wischen und alle drei finden', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, bilderschriftSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (s, u) = _spiel(t);
      await t.tapAt(s.zeichen.first.ort.center * u);
      await t.pump(const Duration(milliseconds: 50));
      expect(find.text('Ein Vogel.'), findsOneWidget);
      for (final z in s.zeichen.where((z) => z.gesucht)) {
        final o = z.ort.center * u;
        if (z.staub > 0) {
          final g = await t.startGesture(o);
          for (var i = 0; i < 16; i++) {
            await g.moveBy(Offset((i.isEven ? 1 : -1) * s.zelle * u * 0.3, 0));
            await t.pump(const Duration(milliseconds: 20));
          }
          await g.up();
        }
        await t.tapAt(o);
        await t.pump(const Duration(milliseconds: 50));
      }
      await warte(t, 40);
      await t.tap(find.byKey(const Key('bilderschrift-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Pfeiltasten führen die Laterne, ein Tipp auch', (t) async {
    await zeigeHandgriff(t, bilderschriftSzene, groesse: const Size(1280, 720));
    final (s, _) = _spiel(t);
    final vorher = s.ziel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 5);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    expect(s.ziel.dx, greaterThan(vorher.dx + 1));
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await warte(t, 60);
    expect((s.lampe - s.zeichen.firstWhere((z) => z.gesucht).ort.center).distance, lessThan(s.zelle));
    await t.pumpWidget(const SizedBox());
  });
}
