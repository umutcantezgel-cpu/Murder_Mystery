import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/takt_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Lässt die Uhr bis [wann] laufen.
List<Taktereignis> _bis(TaktSpiel s, double wann) => [
  for (; s.zeit < wann;)
    for (final (was, _) in s.schritt(0.01)) was,
];

void main() {
  setUpAll(echteSchriften);

  test('Nach je zwei richtigen Schlägen zählt eine Gruppe mehr mit', () {
    final s = TaktSpiel(taktSzene);
    for (var i = 0; i < 6; i++) {
      _bis(s, i + 0.08);
      expect(s.klopfe(), isTrue);
      // Auf demselben Schlag zählt es nur einmal.
      expect(s.klopfe(), isNull);
      _bis(s, i + 0.3);
      expect(s.dabei, (i + 1) ~/ 2);
    }
    expect(s.zahl, 3);
    expect(s.geschafft, isTrue);
    expect(s.fertig, isFalse);
    _bis(s, 8);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('Wer danebenklopft, bringt die Letzten wieder durcheinander', () {
    final s = TaktSpiel(taktSzene);
    for (var i = 0; i < 2; i++) {
      _bis(s, i - 0.1);
      expect(s.klopfe(), isTrue);
    }
    _bis(s, 1.5);
    expect(s.dabei, 1);
    expect(s.klopfe(), isFalse);
    expect(_bis(s, 1.7), contains(Taktereignis.raus));
    expect(s.dabei, 0);
    expect(s.gut, 1);
  });

  test('Wer im Takt ist, ruft auf den Schlag dieselbe Zahl', () {
    final s = TaktSpiel(taktSzene);
    for (var i = 0; i < 4; i++) {
      _bis(s, i + 0.02);
      s.klopfe();
    }
    _bis(s, 4.05);
    final zwei = s.zaehler.take(2).toList();
    expect(zwei.map((z) => z.seit < 0.1), everyElement(isTrue));
    expect(zwei[0].zahl, zwei[1].zahl);
    expect(s.zaehler[2].dabei, isFalse);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: mit Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, taktSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      for (var i = 0; i < 6; i++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        for (var k = 0; k < 50; k++) {
          await t.pump(const Duration(milliseconds: 40));
        }
      }
      await warte(t, 40);
      await t.tap(find.byKey(const Key('takt-fertig')));
      await warte(t, 2);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.guete, 1);
    });
  }

  testWidgets('Klopfen geht mit dem Finger und mit der Taste', (t) async {
    await zeigeHandgriff(t, taktSzene, onFertig: (_) {});
    // Das erste Bild hat schon 50 ms gedauert, die Uhr läuft ab dem zweiten.
    Future<void> bis(double s, double von) async {
      for (var x = von; x < s; x += 0.02) {
        await t.pump(const Duration(milliseconds: 20));
      }
    }

    await bis(1.42, 0);
    await t.tapAt(const Offset(195, 600));
    await bis(1, 0);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await bis(0.2, 0);
    expect(find.text('Das Foyer hört auf dich.'), findsOneWidget);
    // Der nächste geht daneben.
    await bis(0.3, 0);
    await t.tapAt(const Offset(195, 600));
    await bis(0.1, 0);
    expect(find.text('Das Foyer ist sich nicht mehr sicher.'), findsOneWidget);
  });
}
