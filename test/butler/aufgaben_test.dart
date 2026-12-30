import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/butler/aufgabe.dart';
import 'package:mordakte/butler/haupt.dart';
import 'package:mordakte/butler/werk.dart';

import 'koenner.dart';

List<String> butlerworte(String art) => switch (art) {
  'lauschen' => const ['Der Gärtner hat die Rosen heimlich gegossen.'],
  'zahlen' => const ['Eins', 'Zwei', 'Drei', 'Vier', 'Fünf', 'Sechs'],
  'namen' => const ['Graf Humbug', 'Baronin von Husch', 'Konsul Knitter', 'Fräulein Fiedel', 'Oberst Ofenrohr'],
  _ => const ['Wort'],
};

void main() {
  for (final tasten in [false, true]) {
    test('Jede Aufgabe ist zu schaffen, ${tasten ? 'nur mit Tasten' : 'mit dem Finger'}', () {
      final daneben = <String>[];
      for (final (name, neu) in {...aufgaben, ...hauptgaenge}.entries.map((e) => (e.key, e.value))) {
        for (var schwer = 0; schwer < 3; schwer++) {
          var gut = 0;
          for (var saat = 0; saat < 25; saat++) {
            final a = neu((schwer: schwer, z: math.Random(saat * 7 + schwer), worte: butlerworte)), h = Hand(), k = Koenner(a, h, tasten: tasten);
            while (a.offen && a.t < a.dauer) {
              k.tick(1 / 60);
              a.vergeht(1 / 60, h);
            }
            if (a.ausgang ?? a.durchhalten) gut++;
          }
          if (gut < 23) daneben.add('$name $schwer: $gut von 25');
        }
      }
      expect(daneben, isEmpty);
    });
  }

  test('Wer nichts tut, schafft fast nichts', () {
    const ruhig = {'lachen'};
    for (final (name, neu) in {...aufgaben, ...hauptgaenge}.entries.map((e) => (e.key, e.value))) {
      if (ruhig.contains(name)) continue;
      var gut = 0;
      for (var saat = 0; saat < 25; saat++) {
        final a = neu((schwer: 1, z: math.Random(saat), worte: butlerworte)), h = Hand();
        while (a.offen && a.t < a.dauer) {
          a.vergeht(1 / 60, h);
        }
        if (a.ausgang ?? a.durchhalten) gut++;
      }
      expect(gut, lessThan(8), reason: name);
    }
  });

  test('Malen geht in jedem Augenblick, breit und hoch', () {
    for (final (name, neu) in {...aufgaben, ...hauptgaenge}.entries.map((e) => (e.key, e.value))) {
      for (final ganz in const [Rect.fromLTRB(0, -120, 400, 520), Rect.fromLTRB(-160, 0, 560, 400)]) {
        for (final tut in const [true, false]) {
          final a = neu((schwer: 2, z: math.Random(5), worte: butlerworte)), h = Hand(), k = Koenner(a, h);
          for (var i = 0; i < 420 || (a is Hauptgang && a.offen); i++) {
            if (tut) k.tick(1 / 60);
            a.vergeht(1 / 60, h);
            if (!tut && a.t >= a.dauer && a.offen) a.schlecht();
            if (i % 9 != 0) continue;
            final r = PictureRecorder(), c = Canvas(r);
            a.maleHinten(c, ganz);
            final stand = c.getSaveCount();
            a.male(c, ganz);
            expect(c.getSaveCount(), stand, reason: name);
            r.endRecording().dispose();
          }
        }
      }
    }
  });
}
