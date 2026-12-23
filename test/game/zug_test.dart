import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/scene/zug.dart';

import '../party_widgets/klasse_hilfe.dart';

void main() {
  test('Nachtexpress: Wagen, Stoßstellen und Plattform kommen aus dem Raumplan', () {
    final karte = klassenDaten('nachtexpress').szenario.map;
    final zug = Zug.aus(karte, 'gleis')!;
    final vorn = zug.fronten.where((f) => !f.plattform && f.kante == karte.height).single;
    expect(vorn.fugen, [13.5, 21.5]);
    expect(zug.fronten.where((f) => f.plattform), hasLength(1));

    // Ein Geländer steht nur auf Wandkacheln, nie auf begehbarem Boden, und
    // nie an einem Innenraum.
    var kacheln = 0;
    for (var y = 0; y < karte.height; y++) {
      for (var x = 0; x < karte.width; x++) {
        if (zug.gelaender(x, y) == 0) continue;
        kacheln++;
        expect(karte.charAt(x, y), isNot('.'));
        for (final (dx, dy) in const [(0, 1), (1, 0), (0, -1), (-1, 0)]) {
          expect(karte.roomAt(x + dx, y + dy)?.outdoor ?? true, isTrue);
        }
      }
    }
    expect(kacheln, greaterThan(8));
  });

  test('Andere Orte haben keinen Zug', () {
    expect(Zug.aus(klassenDaten('ravensmoor').szenario.map, 'garten'), isNull);
  });
}
