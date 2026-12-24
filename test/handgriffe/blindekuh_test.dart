import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/blindekuh_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Geht immer dorthin, wo es zuletzt ein Geräusch gab. Steht alles still, bleiben die Ringe stehen, und man sucht sich einen aus.
double _fange(BlindeKuhSpiel s, {bool ruhig = false}) {
  var zeit = 0.0;
  while (s.gefangen == null && zeit < 120) {
    final ziel = ruhig ? s.frei.first : ([...s.frei]..sort((a, b) => a.alt.compareTo(b.alt))).first, d = (ziel.alt > 90 ? s.wo : ziel.ring) - s.wo;
    s.schritt(1 / 30, d.distance < 0.1 ? Offset.zero : d / math.max(1, d.distance), ruhig: ruhig);
    zeit += 1 / 30;
  }
  return zeit;
}

void main() {
  setUpAll(echteSchriften);

  test('Wer den Geräuschen folgt, erwischt jeden, hochkant, quer und ohne Bewegung', () {
    for (final (feld, ruhig) in const [(Size(9, 13), false), (Size(15, 9), false), (Size(9, 9), false), (Size(18, 5.5), false), (Size(9, 13), true)]) {
      final s = BlindeKuhSpiel(kuhSzene)..stelleAuf(feld);
      for (var i = 0; i < 3; i++) {
        expect(_fange(s, ruhig: ruhig), lessThan(60), reason: '$feld, Runde $i, ruhig $ruhig');
        expect(s.wahl, contains(s.gefangen!.id));
        expect(s.wahl, contains('tim'));
        expect(s.rate(s.gefangen!.id), isTrue);
      }
      expect(s.fertig, isTrue);
    }
  });

  test('Niemand steht je in einer Säule oder außerhalb', () {
    final s = BlindeKuhSpiel(kuhSzene)..stelleAuf(const Size(9, 13));
    for (var i = 0; i < 4000; i++) {
      s.schritt(1 / 30, Offset(math.cos(i / 40), math.sin(i / 57)));
      if (s.gefangen != null) s.rate('tim');
      for (final p in [s.wo, for (final g in s.gaeste) g.wo]) {
        expect(p.dx, inInclusiveRange(0.3, 8.7));
        expect(p.dy, inInclusiveRange(0.3, 12.7));
        for (final m in s.saeulen) {
          expect((p - m).distance, greaterThan(0.6));
        }
      }
    }
  });

  test('Falsch geraten: Er entwischt, und nichts geht verloren', () {
    final s = BlindeKuhSpiel(kuhSzene);
    _fange(s);
    final g = s.gefangen!;
    expect(s.rate('tim'), isFalse);
    expect(s.gefangen, isNull);
    expect(s.frei, hasLength(3));
    expect((g.wo - s.wo).distance, greaterThan(3));
    // Tipps streichen nur falsche Namen.
    _fange(s);
    for (var i = 0; i < 3; i++) {
      expect(s.streiche(), isNot(s.gefangen!.id));
    }
    expect(s.streiche(), isNull);
    expect((BlindeKuhSpiel(kuhSzene)..uebernimm(['olli'])).frei, hasLength(2));
    expect((BlindeKuhSpiel(kuhSzene)..uebernimm(['fremd'])).frei, hasLength(3));
    expect((BlindeKuhSpiel(kuhSzene)..uebernimm(7)).frei, hasLength(3));
  });

  for (final (name, groesse, schrift, runden) in const [('Handy', Size(390, 844), 1.0, 3), ('Handy, große Schrift', Size(360, 640), 1.6, 1), ('Handy quer', Size(844, 390), 1.0, 1), ('PC', Size(1280, 720), 1.0, 1)]) {
    testWidgets('$name: laufen, horchen, raten bis zum Ende', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, {...kuhSzene, 'genug': runden}, groesse: groesse, schrift: schrift, onFertig: fertig.add, onStand: staende.add);
      for (var runde = 0; runde < runden; runde++) {
        // Der Tipp hält jemanden fest, dann in Schlangenlinien durchs ganze Feld, bis einer am Ärmel hängt.
        final haende = find.byKey(const Key('kuh-haende'));
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        final (frei, u) = freieFlaeche(t);
        final platz = Rect.fromLTRB(frei.left * u, frei.top * u, frei.right * u, frei.bottom * u);
        final z = await t.startGesture(platz.center);
        for (var i = 0; i < 26 && haende.evaluate().isEmpty; i++) {
          await z.moveTo(Offset(platz.left + platz.width * (i % 4 == 0 || i % 4 == 3 ? 0.06 : 0.94), platz.top + platz.height * (0.06 + 0.88 * ((i ~/ 2) % 13 / 12))));
          for (var j = 0; j < 180 && haende.evaluate().isEmpty; j++) {
            await t.pump(const Duration(milliseconds: 50));
          }
        }
        await z.up();
        expect(haende, findsOneWidget, reason: 'Runde $runde');
        // Erst fühlen, dann Namen: Davor nimmt kein Name etwas an.
        final tipp = find.byKey(const Key('handgriff-tipp'));
        for (var i = 0; i < 5; i++) {
          await t.tap(tipp);
          await warte(t, 3);
        }
        final offen = find.byWidgetPredicate((w) => w is Semantics && w.properties.enabled == true && w.properties.button == true && w.key == null && w.excludeSemantics);
        expect(offen, findsOneWidget);
        await t.ensureVisible(offen);
        await warte(t, 3);
        await t.tap(offen);
        await warte(t, 8);
        await t.tap(find.text('Weiter'.toUpperCase()).evaluate().isEmpty ? find.text('Weiter') : find.text('Weiter'.toUpperCase()));
        await warte(t, 8);
      }
      await warte(t, 40);
      expect((staende.last as List).toSet(), hasLength(runden));
      expect(fertig, hasLength(1));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Mit den Pfeiltasten geht man, wählt einen Namen und sagt ihn', (t) async {
    final staende = <Object>[];
    await zeigeHandgriff(t, kuhSzene, groesse: const Size(1280, 720), ruhig: true, onStand: staende.add);
    final haende = find.byKey(const Key('kuh-haende'));
    Future<void> gehe(LogicalKeyboardKey k, int bilder) async {
      await t.sendKeyDownEvent(k);
      for (var j = 0; j < bilder && haende.evaluate().isEmpty; j++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.sendKeyUpEvent(k);
    }

    // In die Ecke, dann in Bahnen durch das Feld.
    await gehe(LogicalKeyboardKey.arrowLeft, 80);
    await gehe(LogicalKeyboardKey.arrowUp, 50);
    for (var i = 0; i < 7; i++) {
      await gehe(i.isEven ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft, 130);
      await gehe(LogicalKeyboardKey.arrowDown, 9);
    }
    expect(haende, findsOneWidget);
    for (var i = 0; i < 5; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t, 2);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 6);
    expect(staende.last as List, hasLength(1));
  });
}
