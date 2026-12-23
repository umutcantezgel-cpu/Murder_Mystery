import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/funde.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  final lang = 'Ein Satz, der nicht aufhören will, weil er alles auf einmal sagen möchte. ' * 4;
  Fakt fakt(String art, [List<String>? zeilen]) => Fakt({'id': 'f_$art', 'titel': 'Titel $art', 'text': lang, 'art': art, 'zeilen': ?zeilen});

  for (final groesse in const [Size(360, 640), Size(1600, 900)]) {
    testWidgets('Auf ${groesse.width.round()} Punkten Breite kommt jeder Fund einzeln, und am Ende geht es genau einmal weiter', (t) async {
      final neu = [fakt('ding'), fakt('aussage'), fakt('schrift', [for (var i = 0; i < 9; i++) 'Zeile $i, und noch ein paar Worte dazu.']), fakt('schrift'), fakt('gedanke')];
      var fertig = 0;
      await zeigeImThema(
        t,
        (_) => Scaffold(body: FundeTisch(neu: neu, quelle: (f) => (wer: f.art == FaktArt.aussage ? (name: 'Pell', rolle: '', look: LookDef.fromJson(const {})) : null, wo: 'Der Kamin'), onFertig: () => fertig++)),
        groesse: groesse,
      );
      for (final f in neu) {
        for (var i = 0; i < 28; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(find.text(f.titel), findsOneWidget);
        expect(fertig, 0);
        if (f.art == FaktArt.aussage) {
          // Wegwischen statt antippen.
          await t.fling(find.text(f.titel), const Offset(0, -160), 900);
        } else {
          await t.tap(find.text('Weiter'));
        }
      }
      for (var i = 0; i < 14; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(fertig, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    });
  }
}
