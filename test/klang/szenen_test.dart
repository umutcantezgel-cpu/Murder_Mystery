import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte_klang/mordakte_klang.dart';

void main() {
  const ordner = 'assets/klang/stimme';

  test('Geräusche gelten nur für den Wortlaut, an dem sie gemessen wurden', () {
    final a = Aufnahmen.instanz
      ..verzeichnis = {
        'ravensmoor': {'intro.start': 5, 'runde.2.start': 6},
      }
      ..einsaetzeLesen('{"ravensmoor":{"intro.start":{"p":5,"e":[[120,"donner",0.9,1500,1]]},"runde.2.start":{"p":7,"e":[[90,"fern_knarz",1,0,1]]}}}');
    expect(a.einsaetze('$ordner/ravensmoor/intro-start.ogg'), [(ms: 120, klang: 'donner', laut: 0.9, halt: 1500, mal: 1)]);
    expect(a.einsaetze('$ordner/ravensmoor/runde-2-start.ogg'), isEmpty);
  });

  test('Jede vertonte Szene hat ihre Aufnahme, ihre Geräusche und beide Sprachen', () {
    Map<String, dynamic> lies(String name) => jsonDecode(File('$ordner/$name.json').readAsStringSync()) as Map<String, dynamic>;
    final index = lies('index'), szenen = lies('einsaetze');
    final bekannt = {'dunkel', ...geraeuschNamen.keys, ...szenenNamen, for (final n in fernNamen.keys) 'fern_$n'};
    for (final MapEntry(key: platz, value: Map texte) in szenen.entries) {
      for (final MapEntry(key: kennung, value: Map szene) in texte.entries) {
        expect((index[platz] as Map)[kennung], szene['p'], reason: '$platz $kennung: werkstatt/einsaetze.py neu laufen lassen');
        final folge = szene['e'] as List;
        expect(bekannt, containsAll({for (final e in folge) (e as List)[1]}), reason: '$platz $kennung');
        expect([for (final e in folge) (e as List)[0] as int], [for (final e in folge) (e as List)[0] as int]..sort());
      }
      expect(szenen.keys, contains(platz.startsWith('en/') ? platz.substring(3) : 'en/$platz'));
    }
  });
}
