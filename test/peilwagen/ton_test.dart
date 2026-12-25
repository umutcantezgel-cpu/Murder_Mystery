import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/peilwagen/funk.dart';
import 'package:mordakte/peilwagen/nacht.dart';
import 'package:mordakte/ohrenzeuge/band.dart' show Satz;

String _hole(String n) => File('content/peilwagen/$n.txt').readAsStringSync();

/// Was man im Wagen hört: Jede Zeile ist gesprochen, jede Sendung ist gemischt, und die Mitschrift kommt mit.
void main() {
  final buch = Peilbuch.lies(_hole('stadt'), _hole('besetzung'), [for (var i = 1; i <= Peilbuch.zahl; i++) _hole(Peilbuch.datei(i))], _hole('kurz'), _hole('immer'), _hole('jagd'));
  final zeiten = jsonDecode(File('assets/klang/stimme/peilwagen.json').readAsStringSync()) as Map<String, dynamic>;
  final sender = {
    for (final n in buch.naechte)
      for (final s in n.sender) Funkzeiten.name(s): s,
    for (final k in buch.kleine) Funkzeiten.name(k.sender): k.sender,
    for (final j in buch.jagden) Funkzeiten.name(j.sender): j.sender,
  };

  for (final sprache in const ['de', 'en']) {
    final ordner = 'assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}peilwagen';
    String sagt(Satz s) => sprache == 'de' ? s.de : s.en;

    test('jede Sendung ist gemischt und so lang, wie die Mitschrift glaubt ($sprache)', () {
      for (final MapEntry(key: name, value: s) in sender.entries) {
        final {'dauer': num dauer, 'zeiten': List<dynamic> ab} = zeiten[name][sprache] as Map<String, dynamic>;
        expect(ab, hasLength(s.zeilen.length), reason: name);
        expect([...ab]..sort(), ab, reason: name);
        expect(ab.last as num, lessThan(dauer), reason: name);
        expect(File('$ordner/funk_$name.ogg').existsSync(), isTrue, reason: name);
      }
      // Zwei auf derselben Welle laufen gleich lang im Kreis.
      for (final n in buch.naechte.where((n) => n.gleichlauf)) {
        expect({for (final s in n.sender) zeiten[Funkzeiten.name(s)][sprache]['dauer']}, hasLength(1), reason: n.name.de);
      }
    });

    test('jede Zeile im Wagen und an der Tür ist gesprochen ($sprache)', () {
      final band = Kapitelstimme.aus('peilwagen', File('$ordner/zeilen.band').readAsBytesSync());
      expect([
        for (final r in [
          for (final n in buch.naechte) ...[...n.szenen.values.expand((s) => s), for (final f in n.freunde) Rede(f.wer, f.text)],
          ...buch.immer.values.expand((s) => s),
          for (final k in buch.kleine) ...k.tuer,
          ...buch.jagdrufe.values.expand((s) => s),
          for (final j in buch.jagden) ...j.szenen.values.expand((s) => s),
        ])
          if (!band.hat(r.wer, sagt(r.text))) '${r.wer}: ${sagt(r.text)}',
      ], isEmpty);
    });
  }
}
