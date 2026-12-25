import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/unruh/druck.dart';
import 'package:mordakte/unruh/handbuch.dart';
import 'package:mordakte/unruh/haus.dart';
import 'package:mordakte/unruh/schrank.dart';
import 'package:mordakte/unruh/werk.dart';

import 'hilfe.dart';

void main() {
  Future<Handbuchdruck> heft(int auflage, String sprache) {
    final v = vorratVonPlatte(sprache);
    return Handbuchdruck.laden(buch: Handbuch(auflage), vorrat: v, papagei: v.papagei(sprache), l: lookupL(Locale(sprache)));
  }

  testWidgets('Jedes Blatt passt auf eine Seite, in beiden Sprachen und in vielen Auflagen', (t) async {
    await t.runAsync(() async {
      for (final sprache in ['de', 'en']) {
        for (final auflage in [1000, 2718, 4711, 6006, 9998]) {
          final h = await heft(auflage, sprache);
          expect(h.inhalt, [for (final w in Werk.values) if (!w.zuZweit) w]);
          for (final w in h.inhalt) {
            expect(h.gemessen(await h.blatt(w)), inInclusiveRange(200, Handbuchdruck.hoehe), reason: '$auflage $sprache ${w.name}');
          }
        }
      }
    });
  });

  testWidgets('Das Heft zu einer Auflage aus dem Haus hat jede Seite, die ihre Schränke ohne Verbindung brauchen', (t) async {
    await t.runAsync(() async {
      for (var auflage = 1; auflage <= Zimmer.values.length; auflage++) {
        final da = (await heft(auflage, 'de')).inhalt;
        expect(da.any((w) => w.zuZweit), isFalse);
        for (final p in Bauplan.haus.where((p) => p.auflage == auflage)) {
          for (final saat in [1, 7, 4711]) {
            expect(da, containsAll([for (final f in Schrank(p, saat, verbunden: false).faecher) f.werk]));
          }
        }
      }
    });
  });

  testWidgets('Die Datei ist ein PDF mit Umschlag und einem Blatt je Mechanismus', (t) async {
    await t.runAsync(() async {
      final h = await heft(2, 'en'), d = await h.datei(), inhalt = latin1.decode(d.bytes);
      expect(d.name, 'the-handbook-2.pdf');
      expect(inhalt, startsWith('%PDF'));
      expect(RegExp(r'/Type\s*/Page\b').allMatches(inhalt).length, h.inhalt.length + 1);
    });
  });
}
