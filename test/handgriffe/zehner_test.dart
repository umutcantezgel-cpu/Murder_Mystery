import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

const _rohr = <String, Object?>{
  'titel': 'Durchs Fernrohr',
  'handgriff': 'fernrohr',
  'ziele': [
    {'id': 'vier', 'ort': 'zehner', 'name': 'Der Vierte', 'text': 'Er sitzt noch oben.'},
    {'id': 'eins', 'ort': 'wetterhahn', 'name': 'Der Erste', 'text': 'Er sitzt auf dem Hahn.'},
  ],
};

const _still = <String, Object?>{
  'titel': 'Drei Uhr',
  'handgriff': 'stille',
  'weile': 2,
  'momente': [
    {'text': 'Deine Nase juckt.', 'knopf': 'Kratzen'},
    {'text': 'Jemand müsste ihm Mut machen.', 'knopf': 'Rufen'},
  ],
};

void main() {
  setUpAll(echteSchriften);

  testWidgets('Schwenken und scharf stellen findet beide', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _rohr, onFertig: fertig.add, onStand: staende.add, groesse: const Size(1280, 720));
    // Der Turm steht rechts oben, die Schärfe steht noch zu weit in der Ferne.
    Future<void> halte(LogicalKeyboardKey k, int zehntel) async {
      await t.sendKeyDownEvent(k);
      await warte(t, zehntel);
      await t.sendKeyUpEvent(k);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyT);
    await t.pump();
    expect(find.text('Weiter rechts.'), findsOneWidget);
    // In der Probe zählt die Uhr höchstens 50 ms je Bild, also 1,7 Einheiten je Schritt.
    await halte(LogicalKeyboardKey.arrowRight, 38);
    await halte(LogicalKeyboardKey.arrowUp, 36);
    expect(staende.last, isEmpty, reason: 'noch unscharf');
    for (var i = 0; i < 5; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.numpadSubtract);
    }
    await warte(t, 24);
    expect(staende.last, ['vier']);
    expect(find.text('Der Vierte'), findsOneWidget);
    await t.tap(find.byKey(const Key('handgriff-knopf')));
    await t.pump();
    for (var i = 0; i < 10; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.numpadAdd);
    }
    await halte(LogicalKeyboardKey.arrowLeft, 53);
    await halte(LogicalKeyboardKey.arrowDown, 4);
    await warte(t, 24);
    expect(staende.last, ['vier', 'eins']);
    await t.tap(find.byKey(const Key('handgriff-knopf')));
    await warte(t, 40);
    expect(fertig.single.guete, 2, reason: 'ein Tipp');
  });

  testWidgets('Wer nichts tut, sieht ihn springen', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, _still, onFertig: fertig.add);
    await warte(t, 20);
    expect(find.text('Deine Nase juckt.'), findsOneWidget);
    await warte(t, 260);
    expect(fertig.single.guete, 3);
  });

  testWidgets('Auf der Bank rückt er näher, und wer etwas sagt, verscheucht ihn', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, {..._still, 'bild': 'bank'}, onFertig: fertig.add);
    await warte(t, 70);
    expect(find.text('Jemand müsste ihm Mut machen.'), findsOneWidget);
    await t.tap(find.text('Rufen'));
    await t.pump();
    expect(find.textContaining('rückt wieder ein Stück weg'), findsOneWidget);
    await warte(t, 380);
    expect(fertig.single.guete, 2);
  });

  testWidgets('Ein Druck, und er geht einen Schritt zurück', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, _still, onFertig: fertig.add);
    await warte(t, 70);
    expect(find.text('Jemand müsste ihm Mut machen.'), findsOneWidget);
    await t.tap(find.text('Rufen'));
    await t.pump();
    expect(find.textContaining('einen Schritt zurück'), findsOneWidget);
    await warte(t, 60);
    expect(find.text('Deine Nase juckt.'), findsOneWidget);
    await warte(t, 320);
    expect(fertig.single.guete, 2);
  });

  testWidgets('Hedda antwortet, wenn man nach der Frage nichts mehr sagt', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, {...sesselSzene, 'weile': 2}, onFertig: fertig.add, groesse: const Size(1200, 700));
    await warte(t, 25);
    await t.tap(find.text('Etwas Nettes sagen'));
    await t.pump();
    expect(find.text('„Zu früh“, sagt sie zum Fenster.'), findsOneWidget);
    await warte(t, 260);
    expect(fertig, hasLength(1));
    expect(t.takeException(), isNull);
  });
}
