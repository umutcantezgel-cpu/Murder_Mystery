// Store-Paket (M8): Längen der Felder nach den Grenzen von Play und App Store, die
// Tonregeln des Kanons (kein Alkohol, kein Rauchen) und kein Täter in den Texten.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte_core/mordakte_core.dart';

String _lies(String pfad) => File('store/metadata/$pfad').readAsStringSync();

/// Titel der Akten, wie das Spiel sie in [sprache] zeigt.
List<String> _titel(String sprache) {
  final akten = jsonDecode(File('content/party/akten.json').readAsStringSync()) as Map<String, Object?>;
  final texte = sprache == 'de'
      ? const <String, Object?>{}
      : (jsonDecode(File('content/sprachen/$sprache/gemeinsam.json').readAsStringSync()) as Map<String, Object?>)['texte']! as Map<String, Object?>;
  return [for (final a in akten['akten']! as List) (texte[(a as Map)['titel']] ?? a['titel']) as String];
}

void main() {
  const felder = {
    'android': {'title.txt': 30, 'short_description.txt': 80, 'full_description.txt': 4000, 'changelogs/default.txt': 500},
    'ios': {'name.txt': 30, 'subtitle.txt': 30, 'promotional_text.txt': 170, 'description.txt': 4000, 'keywords.txt': 100, 'release_notes.txt': 4000},
  };
  final grenzen = {
    for (final MapEntry(key: store, value: dateien) in felder.entries)
      for (final sprache in ['de-DE', 'en-US'])
        for (final MapEntry(key: datei, value: laenge) in dateien.entries) '$store/$sprache/$datei': laenge,
  };

  test('Jedes Feld hält die Grenze seines Stores ein und ist nicht leer', () {
    for (final e in grenzen.entries) {
      final t = _lies(e.key).trim();
      expect(t, isNotEmpty, reason: e.key);
      expect(t.runes.length, lessThanOrEqualTo(e.value), reason: '${e.key}: ${t.runes.length} Zeichen');
    }
  });

  test('Tonregeln des Kanons gelten auch im Store', () {
    final regeln = jsonDecode(File('content/party/textregeln.json').readAsStringSync()) as Map<String, Object?>;
    final pruefer = Textpruefer(regeln);
    for (final datei in grenzen.keys.where((d) => d.contains('/de-DE/'))) {
      // Die Satzlänge gilt für Vorlesetexte, nicht für Listen im Store.
      final befunde = pruefer.pruefe(TextQuelle(ort: datei, text: _lies(datei), vorlesen: false)).where((b) => !b.regel.startsWith('Satzlänge'));
      expect(befunde.map((b) => '${b.regel}: ${b.auszug}'), isEmpty, reason: datei);
    }
  });

  test('Kein Täter und keine Lösung in den Store-Texten', () {
    final texte = [for (final d in grenzen.keys) _lies(d)].join('\n');
    for (final akte in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball']) {
      final fall = jsonDecode(File('content/party/$akte/fall.json').readAsStringSync()) as Map<String, Object?>;
      final figuren = jsonDecode(File('content/party/$akte/figuren.json').readAsStringSync()) as Map<String, Object?>;
      final kern = {for (final k in fall['kernverdaechtige'] as List) k as String};
      for (final f in figuren['figuren'] as List) {
        final figur = f as Map;
        final name = RegExp('(?<![\\p{L}])${RegExp.escape(figur['name'] as String)}(?![\\p{L}])', unicode: true);
        if (kern.contains(figur['id'])) expect(name.hasMatch(texte), isFalse, reason: '$akte: ${figur['name']}');
      }
    }
  });

  test('Der Store nennt jede Akte des Spiels, und die Zahl passt zur Liste', () {
    // Der Text darf voraus sein (eine Akte in Arbeit), aber keine fertige Akte auslassen.
    const zahlen = {'SECHS': 6, 'SIEBEN': 7, 'ACHT': 8, 'NEUN': 9, 'ZEHN': 10, 'SIX': 6, 'SEVEN': 7, 'EIGHT': 8, 'NINE': 9, 'TEN': 10};
    for (final sprache in ['de-DE', 'en-US']) {
      final text = _lies('android/$sprache/full_description.txt');
      final liste = RegExp(r'([A-ZÄÖÜ]+) (?:AKTEN|CASES)\n((?:•.*\n)+)').firstMatch(text)!;
      expect('•'.allMatches(liste.group(2)!).length, zahlen[liste.group(1)], reason: '$sprache: ${liste.group(1)}');
      for (final titel in _titel(sprache.substring(0, 2))) {
        expect(liste.group(2), contains(titel), reason: '$sprache: Akte fehlt in der Beschreibung');
      }
    }
  });

  test('Rechtstexte für Web und App sind aus store/recht gesetzt', () {
    final lauf = Process.runSync('python3', ['tool/store/rechtstexte.py', '--pruefen']);
    expect(lauf.exitCode, 0, reason: '${lauf.stderr}');
  });

  test('Die Webseite zum Spiel nennt jede Akte', () {
    for (final (seite, sprache) in [('spiel.html', 'de'), ('game.html', 'en')]) {
      final text = File('web/$seite').readAsStringSync();
      for (final titel in _titel(sprache)) {
        expect(text, contains('aria-label="$titel"'), reason: '$seite (tool/store/webseite_texte.mjs)');
      }
    }
  });

  test('Android und iOS beschreiben dasselbe', () {
    for (final sprache in ['de-DE', 'en-US']) {
      expect(_lies('ios/$sprache/description.txt'), _lies('android/$sprache/full_description.txt'));
    }
  });
}
