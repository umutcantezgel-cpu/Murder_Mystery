// Wer vor einem Spiegel steht, sieht sich darin; wer danebensteht oder dahinter, nicht. Und was an Möbeln dampft
// oder summt, sitzt an der richtigen Stelle, auch wenn das Möbel nach Osten schaut.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/belebung.dart';
import 'package:mordakte/game/scene/spiegel.dart';
import 'package:mordakte_core/mordakte_core.dart' show PropDef;

void main() {
  PropDef ding(String gestalt) => PropDef(type: 'table', x: 4, y: 6, gestalt: gestalt);

  test('Der Spiegel zeigt, wer davorsteht, und dreht ihn um', () {
    for (final art in ['standspiegel', 'schminktisch']) {
      final p = ding(art);
      expect(Spiegelglas.hat(p), isTrue);
      final sued = Spiegelglas.bild(p, east: false, x: 4.5, y: 7.6, blick: -math.pi / 2)!;
      expect(sued.blick, closeTo(math.pi / 2, 1e-9), reason: 'Wer hineinsieht, sieht sein Gesicht');
      final ost = Spiegelglas.bild(p, east: true, x: 5.6, y: 6.5, blick: math.pi)!;
      expect(math.cos(ost.blick), closeTo(1, 1e-9));
      for (final b in [sued, ost]) {
        expect(b.mass, inInclusiveRange(0.5, 0.9));
        // Kopf und Schultern (etwa 40 über den Füßen) liegen im Glas.
        expect(b.glas.contains(b.fuss.translate(0, -44 * b.mass)), isTrue, reason: art);
      }
      expect(Spiegelglas.bild(p, east: false, x: 4.5, y: 5.2, blick: 0), isNull, reason: 'dahinter');
      expect(Spiegelglas.bild(p, east: false, x: 7.5, y: 7.2, blick: 0), isNull, reason: 'daneben');
      expect(Spiegelglas.bild(p, east: false, x: 4.5, y: 9.9, blick: 0), isNull, reason: 'zu weit weg');
    }
    expect(Spiegelglas.hat(ding('ofen')), isFalse);
  });

  test('Der Kessel dampft auf dem Ofen, und im Schnee fliegt keine Biene', () {
    for (final (art, east) in [('ofen', false), ('ofen', true), ('punschkessel', true), ('bienenkasten', false)]) {
      final r = Belebung.rege(ding(art), east: east)!;
      expect(Iso.tileBounds(4, 6, 1.2, 2).contains(Iso.toScreen(r.x, r.y, r.z)), isTrue, reason: '$art $east');
    }
    expect(Belebung.rege(ding('bienenkasten'), east: false, schnee: true), isNull);
    expect(Belebung.rege(ding('klapptisch'), east: false), isNull);
  });
}
