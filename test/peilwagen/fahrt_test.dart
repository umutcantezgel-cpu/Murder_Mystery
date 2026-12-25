import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/peilwagen/fahrt.dart';
import 'package:mordakte/peilwagen/lose.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/peilwagen/stadt.dart';

String _hole(String n) => File('content/peilwagen/$n.txt').readAsStringSync();
final buch = Peilbuch.lies(_hole('stadt'), _hole('besetzung'), [for (var i = 1; i <= Peilbuch.zahl; i++) _hole(Peilbuch.datei(i))], _hole('kurz'), _hole('immer'), _hole('jagd'));

void main() {
  final stadt = buch.stadt;

  test('Der Stadtplan hängt zusammen, und nichts steht aufeinander', () {
    for (final e in stadt.ecken.keys) {
      expect(stadt.weg('posthof', e), isNotEmpty, reason: e);
    }
    final alle = [...stadt.haeuser.values.map((h) => (h.id, h.ort)), ...stadt.ecken.values.map((e) => (e.id, e.ort))];
    for (final (i, (a, oa)) in alle.indexed) {
      for (final (b, ob) in alle.skip(i + 1)) {
        expect((oa - ob).distance, greaterThan(3.2), reason: '$a und $b');
      }
    }
  });

  for (final n in buch.naechte) {
    test('Nacht ${n.nr}, ${n.name.de}: mit zwei Strichen zu finden', () {
      if (n.freunde.isNotEmpty) {
        final f = Fahrt(stadt, n);
        for (final x in n.freunde) {
          f.stelle(richtung(f.standort, stadt.zeichen[x.zeichen]!.ort));
          expect(f.ziehe(), isTrue);
        }
        final ziel = stadt.haeuser[n.sender.single.spur.single.haus]!;
        for (final s in f.striche) {
          expect(daneben(s.von, s.winkel, ziel.ort) < 2, s.sicher, reason: '${s.wer} ${daneben(s.von, s.winkel, ziel.ort)}');
        }
        // Kein anderes Haus liegt auf allen vier Strichen.
        for (final h in stadt.haeuser.values.where((h) => h != ziel)) {
          expect(f.striche.where((s) => s.sicher).every((s) => daneben(s.von, s.winkel, h.ort) < 3), isFalse, reason: h.id);
        }
        expect(f.laeute(ziel.id), Klingel.gefunden);
        return;
      }
      if (!n.tuer) return;
      for (final s in n.gesucht) {
        final wege = Loesung.alle(stadt, n, s);
        expect(wege, isNotEmpty);
        // ignore: avoid_print
        print('Nacht ${n.nr} ${s.id}: ${wege.first.minuten} von ${n.minuten} Minuten über ${wege.first.ecken}, dort stehen ${wege.first.haeuser}');
        expect(wege.first.minuten, lessThanOrEqualTo(n.minuten * (n.gesucht.length > 1 ? 0.5 : 0.75)));
        expect(wege.length, greaterThan(3), reason: 'Es soll mehr als einen Weg geben.');
      }
    });
  }

  test('Lose Nächte gehen auf und sind für alle gleich', () {
    for (var saat = 1; saat <= 40; saat++) {
      for (var schwer = 1; schwer <= 3; schwer++) {
        final a = LoseNacht.lose(buch, saat, schwer), b = LoseNacht.lose(buch, saat, schwer);
        expect([for (final s in a.nacht.sender) '${s.id} ${s.spur.single.haus}'], [for (final s in b.nacht.sender) '${s.id} ${s.spur.single.haus}']);
        expect((a.nacht.uhr, a.nacht.minuten, a.nacht.suchen, a.nacht.start), (b.nacht.uhr, b.nacht.minuten, b.nacht.suchen, b.nacht.start));
        expect(a.nacht.minuten, inInclusiveRange(15, 100), reason: a.fund);
        for (final s in a.nacht.sender) {
          expect(Loesung.alle(stadt, a.nacht, s), isNotEmpty, reason: '${a.fund} ${s.id}');
          expect(a.nacht.szene('tuer ${s.id}'), isNotEmpty);
        }
      }
    }
    expect(LoseNacht.ausFund('4711.2'), (4711, 2));
    for (final falsch in [null, '', '0.1', '12.4', '12345.1', 'x.1']) {
      expect(LoseNacht.ausFund(falsch), isNull);
    }
  });
}
