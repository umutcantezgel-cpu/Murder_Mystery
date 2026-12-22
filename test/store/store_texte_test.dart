// Store-Paket (M8): Längen der Felder nach den Grenzen von Play und App Store, die
// Tonregeln des Kanons (kein Alkohol, kein Rauchen) und kein Täter in den Texten.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte_core/mordakte_core.dart';

String _lies(String pfad) => File('store/metadata/$pfad').readAsStringSync();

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
    for (final akte in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm']) {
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

  test('Der Store nennt so viele Akten, wie es im Spiel gibt', () {
    final akten = jsonDecode(File('content/party/akten.json').readAsStringSync()) as Map<String, Object?>;
    final anzahl = (akten['akten'] as List).length;
    for (final (sprache, muster) in [('de-DE', RegExp(r'[A-ZÄÖÜ]+ AKTEN\n((?:•.*\n)+)')), ('en-US', RegExp(r'[A-Z]+ CASES\n((?:•.*\n)+)'))]) {
      final liste = muster.firstMatch(_lies('android/$sprache/full_description.txt'))?.group(1);
      expect('•'.allMatches(liste ?? '').length, anzahl, reason: '$sprache: Beschreibung an content/party/akten.json anpassen');
    }
  });

  test('Rechtstexte für Web und App sind aus store/recht gesetzt', () {
    final lauf = Process.runSync('python3', ['tool/store/rechtstexte.py', '--pruefen']);
    expect(lauf.exitCode, 0, reason: '${lauf.stderr}');
  });

  test('Android und iOS beschreiben dasselbe', () {
    for (final sprache in ['de-DE', 'en-US']) {
      expect(_lies('ios/$sprache/description.txt'), _lies('android/$sprache/full_description.txt'));
    }
  });
}
