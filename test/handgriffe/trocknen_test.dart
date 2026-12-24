import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/trocknen.dart';
import 'package:mordakte/handgriffe/trocknen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Dreht den Hut mit [tempo] (im Bogenmaß je Sekunde), bis er trocken ist.
TrocknenSpiel _trockne(double Function(TrocknenSpiel) tempo) {
  final s = TrocknenSpiel(trockenSzene);
  while (!s.geschafft && s.zeit < 200) {
    s
      ..schwung = tempo(s)
      ..schritt(1 / 30);
  }
  return s;
}

/// Wie nass die Seite ist, die gerade am Feuer hängt.
double _vorn(TrocknenSpiel s) => [
  for (var i = 0; i < TrocknenSpiel.seiten; i++)
    if (math.cos(s.richtung(i) - TrocknenSpiel.feuer) > 0.85) s.nass[i],
].reduce((a, b) => a + b);

void main() {
  setUpAll(echteSchriften);

  test('Langsam und gleichmäßig wird er trocken und passt noch einem Kind', () {
    final s = _trockne((_) => 0.8);
    expect(s.zeit, inInclusiveRange(14, 34));
    expect(s.passt, lessThanOrEqualTo(1));
    expect(s.angebrannt, 0);
    expect(s.ergebnis.guete, 3);
  });

  test('Wer nasse Seiten länger ans Feuer hält, ist schneller fertig und hat den größeren Hut', () {
    final gleich = _trockne((_) => 2), klug = _trockne((s) => _vorn(s) < 0.9 ? 1.6 : 0.25);
    expect(klug.zeit, lessThan(gleich.zeit));
    expect(klug.groesse, greaterThan(gleich.groesse));
  });

  test('Kreiseln macht nur Wind, Stillhalten brennt an, und kleiner als ein Eierwärmer wird er nie', () {
    expect(_trockne((_) => 5).zeit, greaterThan(50));
    final s = _trockne((_) => 0);
    expect(s.angebrannt, greaterThan(3));
    expect(s.passt, 3);
    expect(s.groesse, greaterThan(0.3));
  });

  test('Der Tipp dreht die nasseste Seite zum Feuer', () {
    final s = TrocknenSpiel(trockenSzene)..tipp(), nasseste = s.nass.indexOf(s.nass.reduce(math.max));
    for (var i = 0; i < 60; i++) {
      s.schritt(1 / 30);
    }
    expect(math.cos(s.richtung(nasseste) - TrocknenSpiel.feuer), greaterThan(0.8));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: mit dem Finger drehen, bis kein Tropfen mehr fällt', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, trockenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final o = t.getCenter(find.byKey(const Key('trocknen-flaeche')));
      for (var i = 0; i < 90 && find.byKey(const Key('trocknen-fertig')).evaluate().isEmpty; i++) {
        final g = await t.startGesture(o);
        for (var k = 0; k < 8; k++) {
          await g.moveBy(const Offset(5, 0));
          await t.pump(const Duration(milliseconds: 50));
        }
        await g.up();
        await warte(t, 3);
      }
      await t.tap(find.byKey(const Key('trocknen-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.guete, greaterThanOrEqualTo(2));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: die Pfeiltasten drehen auch', (t) async {
    await zeigeHandgriff(t, trockenSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(HutTrocknen)) as dynamic).spiel as TrocknenSpiel, vorher = s.winkel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 10);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    expect(s.winkel, greaterThan(vorher + 0.5));
    await t.pumpWidget(const SizedBox());
  });
}
