import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/rueckblick.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  Fakt fakt(String id, [String art = 'ding']) => Fakt({'id': id, 'titel': 'Titel $id', 'text': 'Text $id.', 'art': art});

  test('Der Rückblick nimmt fünf Bilder: die letzten drei Gedanken und das Neueste, in der Reihenfolge der Funde', () {
    final fakten = [for (var i = 0; i < 4; i++) ...[fakt('d$i'), fakt('g$i', 'gedanke')], fakt('blatt_x')];
    expect(rueckblickAus(fakten).map((b) => b.fakt.id), ['g1', 'd2', 'g2', 'd3', 'g3']);
    expect(rueckblickAus(fakten.take(1)).map((b) => b.fakt.id), ['d0']);
  });

  for (final groesse in const [Size(360, 640), Size(1600, 900)]) {
    testWidgets('Auf ${groesse.width.round()} Punkten Breite tippt man sich Bild für Bild bis zum Ziel', (t) async {
      var fertig = 0;
      await zeigeImThema(
        t,
        (_) => Scaffold(body: RueckblickFenster(titel: 'Kapitel', bilder: rueckblickAus([for (var i = 0; i < 3; i++) fakt('d$i')]), kulisse: 'siegel', ziel: 'Sprich mit Pell.', onFertig: () => fertig++)),
        groesse: groesse,
      );
      await t.pump(const Duration(milliseconds: 100));
      for (var i = 0; i < 3; i++) {
        expect(find.text('Text d$i.'), findsWidgets);
        await t.tap(find.byKey(const ValueKey('rueckblick-tippen')));
        for (var n = 0; n < 16; n++) {
          await t.pump(const Duration(milliseconds: 50));
        }
      }
      expect(find.text('Überspringen'), findsNothing);
      // Das letzte Bild bleibt stehen, bis man selbst weitergeht.
      await t.pump(const Duration(seconds: 20));
      expect(fertig, 0);
      await t.tap(find.text('Weiter ermitteln'));
      expect(fertig, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
