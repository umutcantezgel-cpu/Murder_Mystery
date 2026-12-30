import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show geraeuschNamen;

/// Ein falsch geschriebener Name bleibt einfach still. Darum gibt es jedes Geräusch, das irgendwo im Spiel beim Namen gerufen wird.
void main() {
  test('jedes gerufene Geräusch gibt es auch', () {
    final ruf = RegExp(r'\b(?:spiele|klinge|_klinge)\(\s*([^,;]*?)[,)]'), name = RegExp(r"'([a-z_0-9]+)'"), fehlt = <String>[];
    var gefunden = 0;
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      final t = f.readAsStringSync();
      for (final m in ruf.allMatches(t)) {
        // Bei `x == 'a' ? 'b' : 'c'` zählt nur, was hinter dem Fragezeichen steht.
        final worte = m[1]!.contains('{') ? '' : m[1]!, ab = worte.indexOf('?');
        for (final n in name.allMatches(ab < 0 ? worte : worte.substring(ab))) {
          gefunden++;
          if (!geraeuschNamen.containsKey(n[1])) fehlt.add('${f.path}: ${n[1]}');
        }
      }
    }
    expect(gefunden, greaterThan(300));
    expect(fehlt, isEmpty, reason: 'Diese Namen gibt es nicht, dort bliebe es still.');
  });

  test('jede genannte Atmosphäre gibt es auch als Datei', () {
    final da = {for (final f in Directory('assets/klang').listSync(recursive: true).whereType<File>()) f.uri.pathSegments.last.split('.').first};
    final fehlt = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'))) {
      for (final m in RegExp(r"'(atmo_[a-z0-9_]+)'").allMatches(f.readAsStringSync())) {
        if (!da.contains(m[1])) fehlt.add('${f.path}: ${m[1]}');
      }
    }
    expect(fehlt, isEmpty, reason: 'Diese Orte blieben still.');
  });
}
