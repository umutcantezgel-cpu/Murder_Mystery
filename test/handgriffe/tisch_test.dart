import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/tischordnung_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';

/// Drei oben, ein Stuhl am rechten Kopfende, drei unten.
const _tisch = <String, Object?>{
  'titel': 'Wer sitzt wo?',
  'auftrag': 'Vier Leute, sieben Stühle.',
  'handgriff': 'tischordnung',
  'grund': 'dielen',
  'oben': 3,
  'unten': 3,
  'rechts': 1,
  'gaeste': [
    {'id': 'a', 'name': 'Anna'},
    {'id': 'b', 'name': 'Bruno'},
    {'id': 'c', 'name': 'Frau Doktor Clemens'},
    {'id': 'd', 'name': 'Der freie Teller'},
  ],
  'marken': [
    {'id': 'kopf', 'name': 'Kopfende', 'bei': [3]},
  ],
  'regeln': [
    {'art': 'bei', 'wer': ['a', 'kopf'], 'text': 'Anna gehört ans Kopfende.'},
    {'art': 'neben', 'wer': ['b', 'a'], 'text': 'Bruno will neben Anna.'},
    {'art': 'nichtbei', 'wer': ['c', 'kopf'], 'text': 'Frau Doktor Clemens nicht ans Kopfende.'},
    {'art': 'gegenueber', 'wer': ['c', 'b'], 'text': 'Sie will ihn ansehen.'},
  ],
  'loesung': {'a': 3, 'b': 2, 'c': 4, 'd': 0},
  'ende': 'Alle sitzen.',
};

const _karten = <String, Object?>{
  'titel': 'Zwei Karten',
  'auftrag': 'Nimm sie in die Hand.',
  'handgriff': 'wenden',
  'grund': 'dielen',
  'karten': [
    {'name': 'Eine', 'vorn': 'Wir feiern\ndieses Jahr nicht', 'hinten': 'allein.'},
    {'name': 'Andere', 'vorn': 'Wir feiern\ndieses Jahr nicht', 'hinten': 'allein.\nIch schon.', 'hand': 1},
  ],
  'ende': 'Zweimal dasselbe.',
};

void main() {
  setUpAll(echteSchriften);

  test('Nachbarn, Gegenüber und Ecken am Tisch', () {
    final s = TischordnungSpiel(_tisch);
    expect(s.stuehle, 7);
    expect(s.nebeneinander(2, 3), isTrue, reason: 'über das Kopfende hinweg');
    expect(s.nebeneinander(6, 0), isFalse, reason: 'links steht kein Stuhl');
    expect([for (var i = 0; i < 7; i++) s.gegenueber(i)], [6, 5, 4, null, 2, 1, 0]);
    s
      ..setze(0, 2)
      ..setze(1, 3);
    expect(s.stimmt(s.regeln[0]), isFalse);
    expect(s.stimmt(s.regeln[1]), isTrue);
    expect(s.stimmt(s.regeln[3]), isNull, reason: 'eine steht noch');
    s.setze(0, 3);
    expect(s.sitz, [3, 2, null, null], reason: 'wer dort saß, tauscht');
    while (s.hilf() != null) {}
    expect(s.geloest, isTrue);
  });

  testWidgets('Sitzordnung: antippen, ziehen, fertig', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _tisch, onFertig: fertig.add, onStand: staende.add);
    Finder gast(int i) => find.byKey(ValueKey('gast-$i'));
    Finder stuhl(int i) => find.byKey(ValueKey('stuhl-$i'));
    await t.tapAt(t.getTopLeft(gast(0)) + Offset(t.getSize(gast(0)).width / 2, 20));
    await warte(t, 4);
    await t.tapAt(t.getCenter(stuhl(3)));
    await warte(t, 4);
    expect(staende.last, [3, -1, -1, -1]);
    for (final (g, s) in [(1, 2), (2, 4), (3, 0)]) {
      final von = t.getTopLeft(gast(g)) + Offset(t.getSize(gast(g)).width / 2, 20);
      await t.timedDragFrom(von, t.getCenter(stuhl(s)) - von, const Duration(milliseconds: 400));
      await warte(t, 5);
    }
    expect(staende.last, [3, 2, 4, 0]);
    await warte(t, 40);
    if (find.byKey(const Key('handgriff-pruefen')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const Key('handgriff-pruefen')));
      await warte(t, 40);
    }
    expect(fertig, hasLength(1));
  });

  testWidgets('Karten: ziehen dreht um, die Rückseite wird lesbar', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _karten, onFertig: fertig.add, onStand: staende.add);
    Finder karte(int i) => find.byKey(ValueKey('karte-$i'));
    expect(find.textContaining('allein', findRichText: true), findsNothing);
    await t.tapAt(t.getCenter(karte(0)));
    await warte(t);
    await t.timedDrag(karte(0), const Offset(230, 0), const Duration(milliseconds: 500));
    await warte(t, 12);
    expect(staende.last, [1, 0]);
    expect(find.textContaining('allein', findRichText: true), findsOneWidget);
    // Danach genügen die Tasten: hinlegen, zur nächsten, aufnehmen, drehen.
    for (final k in [LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.enter, LogicalKeyboardKey.arrowRight]) {
      await t.sendKeyEvent(k);
      await warte(t);
    }
    expect(staende.last, [1, 1]);
    expect(find.textContaining('Ich schon', findRichText: true), findsOneWidget);
    await t.tap(find.byKey(const Key('handgriff-pruefen')));
    await warte(t, 40);
    expect(fertig, hasLength(1));
  });
}
