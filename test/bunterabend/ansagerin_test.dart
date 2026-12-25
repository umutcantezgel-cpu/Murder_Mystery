// Philomena sagt alles, was auf ihren Karten steht, in beiden Sprachen. Nur wo ein Name aus der
// Runde vorkommt, bleibt sie stumm. Nach einer Textänderung: `werkstatt/stimme.py bunterabend`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/bunterabend/ansagerin.dart';
import 'package:mordakte/bunterabend/buehne.dart';
import 'package:mordakte/klang/kapitelstimme.dart';
import 'package:mordakte/ui/widgets/portrait.dart';

void main() {
  test('Jede Ansage, jede Frage und jeder Satz zur Tafel ist aufgenommen', () {
    final j = jsonDecode(File('content/bunterabend/vorrat.json').readAsStringSync()) as Map<String, Object?>;
    for (final sprache in ['de', 'en']) {
      final band = Kapitelstimme.aus('bunterabend', File('assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}bunterabend/zeilen.band').readAsBytesSync());
      final alle = [
        for (final teil in ['ansagen', 'tafel']) for (final liste in (j[teil]! as Map).values) ...(liste as List),
        ...j['fragen']! as List,
      ].map((t) => (t as Map)[sprache] as String);
      expect([for (final t in alle) if (!t.contains('{wer}') && !band.hat('philomena', t)) t], isEmpty, reason: sprache);
      band.dispose();
    }
  });

  test('Hinter dem Vorhang reden alle selbst, vom ersten Satz bis zum Geständnis', () {
    final folgen = ((jsonDecode(File('content/bunterabend/staffel.json').readAsStringSync()) as Map)['folgen'] as List).cast<Map<String, Object?>>();
    for (final sprache in ['de', 'en']) {
      final band = Kapitelstimme.aus('bunterabend', File('assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}bunterabend/zeilen.band').readAsBytesSync());
      String t(Object? x) => (x! as Map)[sprache] as String;
      final alle = [
        for (final f in folgen) ...[
          for (final s in f['vorspiel']! as List) ('philomena', t(s)),
          for (final p in (f['leute']! as List).cast<Map>()) (p['wer'] as String, t(p['sagt'])),
          for (final z in (f['loesung']! as List).cast<Map>()) (z['wer'] as String, t(z['text'])),
        ],
      ];
      expect([for (final (wer, text) in alle) if (!band.hat(wer, text)) '$wer: $text'], isEmpty, reason: sprache);
      band.dispose();
    }
  });

  test('An der Abendkasse redet Kassandra selbst', () {
    for (final sprache in ['de', 'en']) {
      final band = Kapitelstimme.aus('bunterabend', File('assets/klang/stimme/${sprache == 'de' ? '' : 'en/'}bunterabend/zeilen.band').readAsBytesSync());
      final texte = (jsonDecode(File('lib/l10n/app_$sprache.arb').readAsStringSync()) as Map<String, Object?>).entries.where((e) => e.key.startsWith('kasse_spruch_'));
      expect(texte.length, greaterThan(20));
      expect([for (final e in texte) if (!band.hat('kassandra', e.value! as String)) e.key], isEmpty, reason: sprache);
      band.dispose();
    }
  });

  testWidgets('Solange sie redet, lebt das Bild auf der Bühne', (t) async {
    final a = _Redet();
    await t.pumpWidget(Center(child: Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 400, child: Buehne(hoehe: 200, ansagerin: a)))));
    expect(find.byType(LebendesPortrait), findsNothing);
    a.los();
    await t.pump();
    expect(find.byType(LebendesPortrait), findsOneWidget);
    await t.pump(const Duration(milliseconds: 200));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    a.dispose();
  });
}

class _Redet extends Ansagerin {
  bool _an = false;
  @override
  bool get redet => _an;
  void los() {
    _an = true;
    notifyListeners();
  }
}
