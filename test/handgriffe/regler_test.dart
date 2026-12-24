import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/mischpult.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/regler_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Jemand mit ruhiger Hand: Ist es zu laut, zieht er zurück, ist es zu leise, schiebt er nach.
List<Reglerereignis> _spiele(ReglerSpiel s, double sek, {bool achtsam = true}) {
  final was = <Reglerereignis>[];
  for (var t = 0.0; t < sek && !s.geschafft; t += 0.02) {
    if (achtsam) s.schiebe(((0.58 / s.atem) - s.ziel) * 0.2);
    was.addAll(s.schritt(0.02));
  }
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Wer mitatmet, schafft es beim ersten Mal', () {
    final s = ReglerSpiel(reglerSzene);
    final was = _spiele(s, 20);
    expect(was.first, isNot(Reglerereignis.geschafft));
    expect(was, contains(Reglerereignis.hoert));
    expect(was, isNot(contains(Reglerereignis.pfeift)));
    expect(was.last, Reglerereignis.geschafft);
    expect(s.runden, 0);
    expect(s.ergebnis.guete, 3);
  });

  test('Er geht schwer, und wer zu weit schiebt, hört es', () {
    final s = ReglerSpiel(reglerSzene)..schiebe(1);
    expect(s.ziel, lessThan(0.3));
    s.schritt(0.05);
    expect(s.stand, lessThan(0.02));
    var gepfiffen = false;
    for (var i = 0; i < 500; i++) {
      s.schiebe(0.2);
      gepfiffen = gepfiffen || s.schritt(0.02).contains(Reglerereignis.pfeift);
    }
    expect(gepfiffen, isTrue);
  });

  test('Ist der Zeiger oben und die Nadel nicht im Grünen, läuft er noch einmal an', () {
    final s = ReglerSpiel(reglerSzene)
      ..fass()
      ..lasse();
    expect(_spiele(s, 17, achtsam: false), contains(Reglerereignis.nochmal));
    expect(s.geschafft, isFalse);
    expect(s.sekunde, lessThan(50));
    _spiele(s, 20);
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 2);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: schieben, und mit Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, reglerSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final p = Pultplan(frei, 5);
      final g = await t.startGesture(p.griff(0) * u);
      for (var i = 0; i < 40; i++) {
        await g.moveBy(Offset(0, -p.weg * u / 60));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(find.text('Da ist sie.'), findsOneWidget);
      await g.up();
      for (var i = 0; i < 700 && find.byKey(const Key('regler-fertig')).evaluate().isEmpty; i++) {
        if (i % 100 == 0 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty) await t.tap(find.byKey(const Key('handgriff-tipp')));
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.tap(find.byKey(const Key('regler-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('PC: mit den Pfeiltasten', (t) async {
    await zeigeHandgriff(t, reglerSzene, groesse: const Size(1280, 720));
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    expect(find.text('Da ist sie.'), findsOneWidget);
  });
}
