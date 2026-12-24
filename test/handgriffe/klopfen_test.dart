import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/klopfen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';

const _reden = <String, Object?>{
  'titel': 'Jemand klopft',
  'handgriff': 'klopfen',
  'schritte': [
    {'hoer': 'HM', 'text': 'Das kann nur einer sein.'},
    {
      'worte': [
        {'wort': 'GEIST', 'text': 'Drüben bleibt es still.'},
        {'wort': 'DU', 'gut': true, 'text': 'Drüben lacht jemand.'},
      ],
    },
  ],
};

void main() {
  setUpAll(echteSchriften);

  test('Reihe und Spalte, und J ist ein I', () {
    expect(KlopfenSpiel.zeichen('A'), (1, 1));
    expect(KlopfenSpiel.zeichen('J'), KlopfenSpiel.zeichen('I'));
    expect(KlopfenSpiel.zeichen('Z'), (5, 5));
    expect(KlopfenSpiel.zeichen('Ä'), isNull);
    final s = KlopfenSpiel(_reden);
    expect(s.phase, KlopfPhase.hoeren);
    s.gehoert();
    expect(s.lies('X'), isFalse);
    expect(s.lies('H') && s.lies('M'), isTrue);
    expect(s.ganz, isTrue);
    s.weiter();
    expect(s.waehle(0), isFalse);
    expect(s.waehle(1), isTrue);
    // D steht in der ersten Reihe an vierter Stelle.
    s.klopf();
    expect(s.gruppe(), isNull);
    for (var i = 0; i < 4; i++) {
      s.klopf();
    }
    expect(s.gruppe(), isTrue);
    s.klopf();
    s.gruppe();
    s.klopf();
    expect(s.gruppe(), isFalse, reason: 'das war ein A');
    expect(s.buchstabe, 'U');
  });

  test('Der Stand kommt zurück, Unsinn nicht', () {
    final s = KlopfenSpiel(_reden)..uebernimm([1]);
    expect(s.phase, KlopfPhase.waehlen);
    s.uebernimm([7]);
    expect(s.schritt, 1);
  });

  testWidgets('Hören, lesen, wählen, klopfen', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _reden, onFertig: fertig.add, onStand: staende.add);
    await warte(t, 190);
    for (final b in 'HM'.split('')) {
      await t.tap(find.byKey(ValueKey('tafel-$b')));
      await t.pump(const Duration(milliseconds: 60));
    }
    expect(staende.last, [1]);
    expect(find.text('Das kann nur einer sein.'), findsOneWidget);
    await warte(t, 50);
    await t.tap(find.byKey(const ValueKey('wort-0')));
    await t.pump();
    expect(find.text('Drüben bleibt es still.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('wort-1')));
    await t.pump();
    final wand = t.getRect(find.byKey(const Key('klopfen-wand')));
    for (final n in [1, 4, 4, 5]) {
      for (var i = 0; i < n; i++) {
        await t.tapAt(wand.center.translate(0, -160));
        await t.pump(const Duration(milliseconds: 200));
      }
      await warte(t, 28);
    }
    await warte(t, 30);
    expect(fertig.single.guete, 2, reason: 'ein falsches Wort');
  });

  testWidgets('Nur mit Tasten, ohne Bewegung', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, _reden, onFertig: fertig.add, stand: [1], ruhig: true, groesse: const Size(1200, 700));
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await t.pump(const Duration(milliseconds: 50));
    }

    await taste(LogicalKeyboardKey.arrowRight);
    await taste(LogicalKeyboardKey.arrowRight);
    await taste(LogicalKeyboardKey.enter);
    for (final n in [1, 4, 4, 5]) {
      for (var i = 0; i < n; i++) {
        await taste(LogicalKeyboardKey.enter);
      }
      await taste(LogicalKeyboardKey.arrowRight);
    }
    await warte(t, 20);
    expect(fertig.single.guete, 3);
  });
}
