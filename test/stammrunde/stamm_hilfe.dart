import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:mordakte/alibi/vorrat.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stammrunde/stand.dart';
import 'package:mordakte/stammrunde/vorrat.dart';

Stammrundenvorrat stammvorrat([String sprache = 'de']) => Stammrundenvorrat(jsonDecode(File('content/stammrunde/vorrat.json').readAsStringSync()) as Map<String, dynamic>, sprache);

/// Ein paar Wochen Spielabende, die letzten zwei Spiele heute.
void fuelleBuch(MetaStore meta, Alibivorrat tafel, int spiele, {int leute = 5, int saat = 3}) {
  final w = math.Random(saat), alle = [for (final p in tafel.leute.values) (name: p.name, look: p.look)], jetzt = DateTime.parse(rundentag);
  const arten = ['alibi', 'geruecht', 'augenzeuge', 'bunterabend', 'gesucht', 'maulwurf', 'kabinett', 'unruh', 'fremd'];
  for (var i = 0; i < spiele; i++) {
    final spiel = arten[i % arten.length], da = ([...alle.take(leute)]..shuffle(w)), her = (spiele - 1 - i) ~/ 2, tag = jetzt.subtract(Duration(days: her * 5));
    final zusammen = spiel == 'unruh';
    meta.stammrunde.trageEin(
      tag: '${tag.year}-${'${tag.month}'.padLeft(2, '0')}-${'${tag.day}'.padLeft(2, '0')}',
      stunde: 19 + i % 5,
      spiel: spiel,
      titel: spiel == 'fremd' ? 'Halma' : null,
      leute: da,
      sieger: zusammen ? const [] : [0],
      geschafft: zusammen ? true : null,
      jeder: i % 4 == 3,
      glanz: zusammen ? const {} : {Glanz.values[w.nextInt(Glanz.values.length)]: [w.nextInt(da.length)], Glanz.values[i % Glanz.values.length]: [0]},
    );
  }
}
