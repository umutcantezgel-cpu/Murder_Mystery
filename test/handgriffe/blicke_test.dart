import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/hochzeitsbild.dart';
import 'package:mordakte/handgriffe/blicke_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Acht Blicke treffen sich rechts vom Schnitt, der neunte geht zu Renate', () {
    final hinaus = [for (final id in Hochzeitsbild.gaeste.keys) if (Hochzeitsbild.ziel(id) == Hochzeitsbild.hund) id];
    expect(hinaus, hasLength(8));
    expect(Hochzeitsbild.hund.dx, inInclusiveRange(Hochzeitsbild.schnitt + 15, Hochzeitsbild.breite - 5));
    expect(Hochzeitsbild.ziel('gisbert'), Hochzeitsbild.gaeste['renate']!.augen);
    for (final id in hinaus) {
      // Der Blick geht nach rechts unten, nie nach oben.
      expect(Hochzeitsbild.winkel(id), inInclusiveRange(0.05, 1.2), reason: id);
    }
  });

  test('Ein Faden hält nur nah an der Pupille, die Stelle zählt erst, wenn alle hängen', () {
    final s = BlickeSpiel(blickeSzene);
    for (var i = 0; i < s.leute.length; i++) {
      expect(s.passt(i), isFalse, reason: 'am Anfang hängt jeder Faden daneben');
    }
    expect(s.halte(0), isFalse);
    s.faeden[0] = s.leute[0].winkel + 6 * math.pi / 180;
    expect(s.halte(0), isTrue);
    expect(s.faeden[0], s.leute[0].winkel);
    expect(s.tippe(Hochzeitsbild.hund), isFalse);
    for (var i = 1; i < 9; i++) {
      s.lege(i);
    }
    expect(s.tippe(const Offset(200, 50)), isFalse);
    expect(s.tippe(Hochzeitsbild.hund), isTrue);
    expect((BlickeSpiel(blickeSzene)..uebernimm(s.stand)).fertig, isTrue);
    expect((BlickeSpiel(blickeSzene)..uebernimm([99, 'x', 40])).stand, isEmpty);
  });

  test('Der Streifen lässt sich erst anlegen, wenn er offen liegt', () {
    final s = BlickeSpiel(randSzene)..streifen = BlickeSpiel.platz;
    expect(s.lasseLos(), isFalse);
    s.rolle(2);
    s.streifen = BlickeSpiel.platz + const Offset(20, 0);
    expect(s.lasseLos(), isFalse);
    s.streifen = BlickeSpiel.platz + const Offset(3, -2);
    expect(s.lasseLos(), isTrue);
    expect(s.stand, [1, 2]);
  });

  for (final szene in const [blickeSzene, randSzene]) {
    testWidgets('Mit Tipps geht es immer bis zum Ende: ${szene['id']}', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, szene, onFertig: fertig.add, onStand: staende.add);
      for (var i = 0; i < 20 && fertig.isEmpty; i++) {
        final tipp = find.byKey(const Key('handgriff-tipp'));
        if (tipp.evaluate().isEmpty) break;
        await t.tap(tipp);
        await t.pump(const Duration(milliseconds: 80));
      }
      await warte(t, 90);
      expect(fertig, hasLength(1));
      expect(staende.last, szene == randSzene ? [1, 2] : [0, 1, 2, 3, 4, 5, 6, 7, 8, 99]);
    });
  }

  testWidgets('Mit dem Finger: Ein Zug rund um die Lupe legt den Faden durch die Pupille', (t) async {
    final staende = <Object>[];
    await zeigeHandgriff(t, blickeSzene, onStand: staende.add);
    // Die Lupe liegt unter dem Bild. Ein Zug rund um ihre Mitte dreht den Faden.
    final feld = t.getRect(find.byKey(const Key('hochzeitsbild')));
    var mitte = Offset.zero;
    for (var y = feld.bottom - 60; y > feld.top + 200 && staende.isEmpty; y -= 12) {
      mitte = Offset(feld.center.dx, y);
      final w = Hochzeitsbild.winkel('vater');
      final z = await t.startGesture(mitte);
      await z.moveTo(mitte + Offset(math.cos(w), math.sin(w)) * 90);
      await t.pump(const Duration(milliseconds: 40));
      await z.up();
      await t.pump(const Duration(milliseconds: 40));
    }
    expect(staende, isNotEmpty);
    expect(staende.last, [0]);
  });

  testWidgets('Nur mit Tasten: aufrollen und anlegen', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, randSzene, onFertig: fertig.add, onStand: staende.add, ruhig: true, groesse: const Size(1200, 700));
    Future<void> taste(LogicalKeyboardKey k, int n) async {
      for (var i = 0; i < n; i++) {
        await t.sendKeyEvent(k);
        await t.pump(const Duration(milliseconds: 30));
      }
    }

    await taste(LogicalKeyboardKey.arrowDown, 15);
    expect(staende.last, [1]);
    final weg = BlickeSpiel.platz - BlickeSpiel.start;
    await taste(LogicalKeyboardKey.arrowUp, (-weg.dy / 4).round());
    await taste(LogicalKeyboardKey.arrowRight, (weg.dx / 4).round());
    await taste(LogicalKeyboardKey.enter, 1);
    await warte(t, 40);
    expect(staende.last, [1, 2]);
    expect(fertig, hasLength(1));
  });
}
