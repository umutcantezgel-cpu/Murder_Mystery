import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schleifbank.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/schleifen.dart';
import 'package:mordakte/handgriffe/schleifen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

List<Schleifereignis> _lauf(SchleifenSpiel s, int n) => [for (var i = 0; i < n; i++) ...s.schritt(0.02)];

/// Zieht die untere Klinge einmal ganz über den Stein und tritt dabei weiter.
List<Schleifereignis> _ziehe(SchleifenSpiel s) {
  final was = <Schleifereignis>[];
  s
    ..tritt()
    ..tritt()
    ..tritt()
    ..schiebe(1, -1);
  for (var i = 0; i < 600 && !was.contains(Schleifereignis.wechsel) && !s.geschafft; i++) {
    if (i % 60 == 0) s.tritt();
    s.schiebe(-1 / 300, -0.1);
    was.addAll(_lauf(s, 1));
  }
  s.lasse();
  return was;
}

void main() {
  setUpAll(echteSchriften);

  test('Ohne Schwung geschieht nichts, mit Schwung wird erst die eine Klinge stumpf und dann die andere', () {
    final s = SchleifenSpiel(schleifSzene);
    s.schiebe(0, -1);
    expect(_lauf(s, 50), [Schleifereignis.langsam]);
    expect(s.anteil, 0);
    expect(_ziehe(s), contains(Schleifereignis.wechsel));
    expect(s.anteil, closeTo(0.5, 0.01));
    expect(s.dreht, isTrue);
    _lauf(s, 80);
    expect(_ziehe(s), contains(Schleifereignis.geschafft));
    _lauf(s, 60);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('Der Stein läuft aus', () {
    final s = SchleifenSpiel(schleifSzene)
      ..tritt()
      ..tritt()
      ..tritt();
    expect(s.tempo, 1);
    _lauf(s, 1500);
    expect(s.tempo, 0);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: treten, drücken, ziehen, und Tipps bis zum Schluss', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, schleifSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final p = Schleifplan(frei);
      for (var i = 0; i < 3; i++) {
        await t.tapAt(p.pedal.center * u);
        await t.pump(const Duration(milliseconds: 40));
      }
      final z = await t.startGesture((p.scheitel - Offset(0, 9 * p.m)) * u);
      for (var i = 0; i <= 90; i++) {
        await z.moveTo((p.scheitel + Offset((i / 90 - 0.5) * p.klinge, 4 * p.m)) * u);
        await t.pump(const Duration(milliseconds: 40));
      }
      await z.up();
      for (var i = 0; i < 9 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
        for (var k = 0; k < 110; k++) {
          await t.pump(const Duration(milliseconds: 40));
        }
      }
      await warte(t, 20);
      await t.tap(find.byKey(const Key('schleifen-fertig')));
      await warte(t, 2);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.gefunden, {'schleifen'});
    });
  }

  testWidgets('Mit Tasten: Eingabe tritt, Pfeile führen', (t) async {
    await zeigeHandgriff(t, schleifSzene, groesse: const Size(1280, 720), onFertig: (_) {});
    // Der erste Pfeil zeigt, dass jetzt Tasten lenken.
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await t.pump(const Duration(milliseconds: 40));
    for (var i = 0; i < 4; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 40));
    }
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    final st = t.state(find.byType(Schleifstein));
    expect(((st as dynamic).spiel as SchleifenSpiel).anteil, greaterThan(0));
  });
}
