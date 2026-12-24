import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ohrenzeuge/band.dart';
import 'package:mordakte/ohrenzeuge/kisten.dart';

/// Rechnet jedes Band nach: Gibt es jeden Klang, geht jeder nur, wenn er da ist, und stimmt jede
/// Antwort, die sich aus dem Band errechnen lässt?
void main() {
  for (final (nr, name) in Kisten.namen.indexed) {
    final datei = File('content/ohrenzeuge/$name.txt');
    if (!datei.existsSync()) continue;
    test('Kiste $name', () {
      final k = Kisten.lies(datei.readAsStringSync(), nr);
      expect(k.id, name);
      expect(k.baender, hasLength(6));
      for (final s in [k.name, k.unter, k.vor, k.nach, for (final p in k.leute.values) ...[p.name, p.was], for (final o in k.orte.values) o.name]) {
        _beide(s, k.id);
      }
      for (final b in k.baender) {
        for (final s in [b.titel, b.vor, b.tipp, b.nach]) {
          _beide(s, b.id);
        }
        final t = Tonband(k, b);
        final wege = b.spuren ? t.spuren.length : 0;
        expect(wege, lessThanOrEqualTo(7), reason: '${b.id}: so viele Spuren passen nicht auf den Zettel');
        expect(wege + b.fragen.length, greaterThanOrEqualTo(2), reason: b.id);
        expect(t.dauer, inInclusiveRange(7000, 75000), reason: '${b.id} dauert ${t.dauer} ms');
        for (final f in b.fragen) {
          _beide(f.text, b.id);
          for (final a in f.antworten) {
            _beide(a.text, b.id);
          }
          if (f.art == Frageart.wahl) expect(f.antworten.length, inInclusiveRange(2, 6), reason: '${b.id}: ${f.text.de}');
          if (f.art == Frageart.reihe) expect(f.antworten.length, inInclusiveRange(3, 6), reason: '${b.id}: ${f.text.de}');
          if (f.art == Frageart.stelle) expect(f.richtig, inInclusiveRange(1, t.dauer), reason: b.id);
          final p = f.pruefung;
          if (p == null) continue;
          final soll = t.rechne(p);
          final ist = switch (f.art) {
            Frageart.zahl => f.richtig,
            Frageart.reihe => [for (final a in f.antworten) a.person],
            _ => {f.antworten[f.richtig].person},
          };
          expect(ist, soll, reason: '${b.id}: ${f.text.de} ($p)');
        }
        printOnFailure('${b.id} ${t.dauer} ms, ${t.spuren.length} Spuren');
        // ignore: avoid_print
        if (Platform.environment['ZEIGE'] != null) print('${b.id} ${(t.dauer / 1000).toStringAsFixed(1)} s, Spuren ${[for (final s in t.spuren) '${s.person} ${(s.von / 1000).toStringAsFixed(1)}']}, ${t.schall.length} Klänge');
      }
    });
  }
}

void _beide(Satz s, String wo) {
  expect(s.de, isNotEmpty, reason: wo);
  expect(s.en, isNotEmpty, reason: '$wo: ${s.de}');
  // Namen dürfen gleich heißen, Sätze nicht.
  if (s.de.contains(' ') && s.de.length > 30) expect(s.en, isNot(s.de), reason: wo);
}
