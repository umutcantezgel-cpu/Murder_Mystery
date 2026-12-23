import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/wachrufe.dart';

void main() {
  final alle = (jsonDecode(File('assets/klang/wachrufe.json').readAsStringSync()) as Map).cast<String, dynamic>();

  test('Jede Wache der Nachteinsätze hat etwas zu sagen, auf Deutsch und Englisch', () {
    for (final akte in (jsonDecode(File('content/einsaetze/index.json').readAsStringSync()) as Map)['akten'] as List) {
      final roh = jsonDecode(File('content/einsaetze/$akte.json').readAsStringSync());
      for (final e in (roh is Map ? roh['einsaetze'] : roh) as List) {
        for (final w in (e as Map)['wachen'] as List) {
          final id = (w as Map)['id'] as String, haus = alle[akte] as Map, eigen = haus[id] as Map?;
          expect(eigen, isNotNull, reason: '$akte $id');
          final arten = {...?haus[eigen!['wie']] as Map?, ...eigen};
          for (final art in ['runde', 'horcht', 'sucht', 'nichts', 'halt', 'weg', 'hab', if (w['schlaeft'] == true) 'schlaf']) {
            final saetze = (arten[art] as List?)?.cast<Map>() ?? const [];
            expect(saetze, isNotEmpty, reason: '$akte $id $art');
            for (final s in saetze) {
              for (final l in ['de', 'en']) {
                expect(s[l], isA<String>());
                expect(RegExp(r'\d').hasMatch(s[l] as String), isFalse, reason: 'Ziffern liest die Stimme falsch: ${s[l]}');
              }
            }
          }
        }
      }
    }
  });

  test('Wachen rufen, was sie gerade tun, das Wichtigere zuerst, und nur in Hörweite', () {
    final rufe = Wachrufe('ravensmoor', zufall: math.Random(3))..nimm((alle['ravensmoor'] as Map).cast<String, dynamic>(), 'de');
    List<String> von(String id, String art) => [for (final s in ((alle['ravensmoor'] as Map)[id] as Map)[art] as List) (s as Map)['de'] as String];
    Wachlage diener = Wachlage.runde, knecht = Wachlage.schlaeft;
    var weit = 3.0;
    void warte(double s) {
      for (var i = 0; i < s * 20; i++) {
        rufe.schritt(0.05, 0, 0, [(id: 'w_diener', x: weit, y: 0, lage: diener, frei: true), (id: 'w_knecht', x: 0, y: 4, lage: knecht, frei: false)]);
      }
    }

    warte(0.1);
    expect(rufe.schlaefer().single.$1, 'quelle_schnarchen');
    diener = Wachlage.horcht;
    warte(0.5);
    expect(von('w_diener', 'horcht'), contains(rufe.textVon('w_diener')));
    // Der Ruf fällt dem Horchen ins Wort.
    diener = Wachlage.jagt;
    warte(0.1);
    expect(von('w_diener', 'halt'), contains(rufe.textVon('w_diener')));
    knecht = Wachlage.horcht;
    warte(0.4);
    expect(rufe.textVon('w_knecht'), isNull);
    expect(rufe.schlaefer(), isEmpty);
    rufe.gefasst();
    expect(von('w_diener', 'hab'), contains(rufe.textVon('w_diener')));

    // Weit weg hört man nichts.
    rufe.neu();
    weit = 30;
    diener = Wachlage.runde;
    warte(0.1);
    diener = Wachlage.horcht;
    warte(1);
    expect(rufe.spricht, isNot('w_diener'));
    rufe.dispose();
  });

  test('Auf der Runde brummen sie, solange der Detektiv in der Nähe ist', () {
    final rufe = Wachrufe('siegel', zufall: math.Random(1))..nimm((alle['siegel'] as Map).cast<String, dynamic>(), 'en');
    final gehoert = <String>{};
    rufe.addListener(() => gehoert.addAll([?rufe.textVon('w_waechter2')]));
    for (var i = 0; i < 20 * 120; i++) {
      rufe.schritt(0.05, 0, 0, [(id: 'w_waechter2', x: 3, y: 2, lage: Wachlage.runde, frei: true)]);
    }
    expect(gehoert.length, 3);
    rufe.dispose();
  });
}
