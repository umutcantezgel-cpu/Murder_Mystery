// Jedes Ding, das in einer Szene zum Absuchen nur daliegt, antwortet mit einem Satz.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bemerkungen.dart';
import 'package:mordakte/l10n/sprache.dart';

void main() {
  test('Kein Ding bleibt stumm, auch nicht auf Englisch', () {
    final stumm = <String>{};
    void suche(Object? j) {
      if (j is List) return j.forEach(suche);
      if (j is! Map) return;
      if (j['funde'] is List && j['dinge'] is List) {
        for (final d in (j['dinge'] as List).cast<Map<String, Object?>>()) {
          if ((d['text'] ?? '') == '') stumm.add(d['was'] as String);
        }
      }
      j.values.forEach(suche);
    }

    for (final f in Directory('content').listSync(recursive: true).whereType<File>()) {
      if (f.path.endsWith('.json') && !f.path.contains('/sprachen/')) suche(jsonDecode(f.readAsStringSync()));
    }
    expect(stumm, isNotEmpty);
    addTearDown(() => sprache.value = 'de');
    for (final was in stumm) {
      sprache.value = 'de';
      final deutsch = bemerkungZu(was, 0);
      expect(deutsch, isNotNull, reason: '„$was“ hat noch keinen Satz in lib/handgriffe/bemerkungen.dart.');
      sprache.value = 'en';
      expect(bemerkungZu(was, 0), isNot(deutsch));
      expect(bemerkungZu(was, 1), isNotNull);
    }
  });
}
