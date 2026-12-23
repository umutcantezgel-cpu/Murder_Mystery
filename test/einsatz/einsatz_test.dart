// Jeder Nachteinsatz lässt sich ganz und ungesehen spielen, in jeder Lage des
// Hauses, und beide Sprachen passen zusammen.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/einsatz/einsatz.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';

import 'roboter.dart';

void main() {
  // Die Startseite kennt die Nächte nur aus dem Verzeichnis und springt damit in die nächste offene.
  test('Das Verzeichnis nennt genau die Nächte, die es gibt', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(await Einsaetze.kennungen(), [for (final a in hausAkten) ...einsaetzeVon(a).map((e) => e.id)]);
  });

  final nur = Platform.environment['EINSATZ'];
  for (final akte in hausAkten) {
    final alle = einsaetzeVon(akte), en = einsaetzeVon(akte, sprache: 'en');
    test('$akte: Bilder, Kennungen und Texte stimmen', () {
      expect(alle, hasLength(3));
      for (final (i, e) in alle.indexed) {
        expect(en[i].id, e.id);
        expect(en[i].titel, isNot(e.titel));
        expect(e.funde, hasLength(3), reason: e.id);
        for (final was in [for (final f in e.funde) f.was, for (final a in e.aufgaben) ?a.was]) {
          expect(fundstuecke, contains(was), reason: '${e.id}: $was');
        }
        for (final ort in [for (final a in e.aufgaben) a.ort, for (final f in e.funde) f.ort]) {
          expect(e.verstecke, isNot(contains(ort)), reason: '${e.id}: Versteck und Aufgabe zugleich');
        }
        for (final a in e.aufgaben) {
          for (final n in a.nach) {
            expect(e.aufgaben.map((x) => x.id), contains(n), reason: '${e.id}/${a.id}');
          }
          for (final s in a.szenen) {
            if (s['auftrag'] case final String t) expect(t.length, lessThanOrEqualTo(64), reason: '${e.id}/${a.id}: $t');
          }
        }
      }
    });

    for (final e in alle) {
      if (nur != null && nur != e.id) continue;
      // Alles, was das Haus sich merken kann: gewarnt oder nicht, je Antwort.
      final worte = {
        for (final w in [...e.wachen.map((w) => w.wenn), ...e.schloesser.map((s) => s.wenn), ...e.aufgaben.map((a) => a.wenn)])
          if (w != null) w.replaceFirst('!', ''),
      }.toList();
      for (var m = 0; m < 1 << worte.length; m++) {
        final merker = {for (final (i, w) in worte.indexed) if (m >> i & 1 == 1) w};
        test('${e.id} $merker', () {
          final r = Roboter(e, merker: merker, mitFunden: true);
          addTearDown(r.dispose);
          final gut = r.spiele();
          // ignore: avoid_print
          if (Platform.environment['ZEIGE'] != null) print('${e.id} $merker (Ziel ${e.zeit} s): ${r.protokoll.join(' | ')}');
          expect(gut, isTrue, reason: r.protokoll.join('\n'));
          expect(r.karte.alarme, 0, reason: r.protokoll.join('\n'));
          expect(r.karte.gefunden, hasLength(3), reason: r.protokoll.join('\n'));
        }, timeout: const Timeout(Duration(minutes: 2)));
      }
    }
  }
}
