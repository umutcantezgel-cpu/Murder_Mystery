import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/klappenschrank.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/vermittlung_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void _lauf(VermittlungSpiel s, double sek) {
  for (var t = 0.0; t < sek; t += 0.02) {
    s.schritt(0.02);
  }
}

void main() {
  setUpAll(echteSchriften);

  test('Einer wird verbunden, einer wartet, und dann ruft man selbst an', () {
    final s = VermittlungSpiel(schrankSzene);
    expect([for (final l in s.leitungen) l.blinkt], [true, true, false]);
    expect(s.horche(2), isNull);
    expect(s.darfZiehen(1), isFalse);
    expect(s.horche(0), 'Ist der Ofen aus?');
    expect(s.stecke(0, 0), isFalse);
    expect(s.stecke(0, 1), isTrue);
    expect(s.leitungen[2].blinkt, isFalse);
    _lauf(s, 1.2);
    expect(s.leitungen[2].blinkt, isTrue);
    expect(s.horche(1), isNotNull);
    expect(s.leitungen[1].versorgt, isTrue);
    expect(s.kurbelDran, isFalse);
    expect(s.stecke(2, 2), isTrue);
    expect(s.kurbelDran, isTrue);
    s.drehe(-3);
    expect(s.gedreht, 0);
    var halbe = 0;
    for (var i = 0; i < 70; i++) {
      if (s.drehe(0.3)) halbe++;
    }
    expect(halbe, 6);
    expect(s.geschafft, isTrue);
    expect(s.fertig, isFalse);
    _lauf(s, 1);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
    expect(s.ergebnis.gefunden, {'vermittlung'});
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: hineinhorchen, stecken und kurbeln', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, schrankSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final p = Schrankplan(frei, 3, 3, kurbel: true);
      await t.tapAt(p.oben[1] * u);
      await t.pump(const Duration(milliseconds: 40));
      expect(find.text('Geht es ihr gut? Ich warte.'), findsOneWidget);
      // Gezogen und falsch gesteckt, dann angetippt und richtig gesteckt.
      await t.dragFrom(p.oben[0] * u, (p.unten[0] - p.oben[0]) * u);
      await t.pump(const Duration(milliseconds: 40));
      expect(find.text('Da drin ist alles auf Sendung!'), findsOneWidget);
      await t.tapAt(p.oben[0] * u);
      await t.pump(const Duration(milliseconds: 40));
      expect(find.text('Ist der Ofen aus?'), findsOneWidget);
      await t.tapAt(p.unten[1] * u);
      await t.pump(const Duration(milliseconds: 40));
      expect(find.text('Im Foyer atmet jemand auf.'), findsOneWidget);
      await warte(t, 14);
      await t.dragFrom(p.oben[2] * u, (p.unten[2] - p.oben[2]) * u);
      await warte(t, 2);
      expect(find.text('Jetzt die Kurbel.'), findsOneWidget);
      final g = await t.startGesture((p.achse + Offset(0, -p.arm)) * u);
      for (var i = 1; i <= 80; i++) {
        await g.moveTo((p.achse + Offset.fromDirection(i * 0.25 - math.pi / 2, p.arm)) * u);
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await warte(t, 12);
      await t.tap(find.byKey(const Key('vermittlung-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Handy: mit Tipps bis zum Schluss', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, schrankSzene, onFertig: fertig.add);
    for (var i = 0; i < 20 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t, 14);
    }
    await t.tap(find.byKey(const Key('vermittlung-fertig')));
    await t.pump();
    expect(fertig.single.guete, 1);
  });

  testWidgets('PC: mit Pfeilen und Eingabe', (t) async {
    await zeigeHandgriff(t, schrankSzene, groesse: const Size(1280, 720));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump(const Duration(milliseconds: 20));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 40));
    expect(find.text('Ist der Ofen aus?'), findsOneWidget);
  });
}
