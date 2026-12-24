import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/lampen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';

/// Vier Lampen, nur eine Lösung.
const _feld = <String, Object?>{
  'titel': 'Licht im Stollen',
  'handgriff': 'lampen',
  'feld': [
    '..#Z',
    '#1..',
    '..#.',
    'A..0',
  ],
  'ende': 'Alles hell.',
};

void main() {
  setUpAll(echteSchriften);

  test('Eine Lampe scheint geradeaus bis zum Fels', () {
    final s = LampenSpiel(_feld);
    s.weiter(s.feld(1, 0));
    expect([for (var f = 0; f < s.felder; f++) if (s.gang(f) && s.hell(f)) f], [0, 1]);
    s.weiter(0);
    expect(s.blendet(0) && s.blendet(1), isTrue);
    expect(s.daneben(s.feld(1, 1)), 1);
    s.weiter(0);
    expect(s.marken[0], LampenSpiel.kreuz);
    expect(s.blendet(1), isFalse);
  });

  test('Der Stand kommt zurück, Unsinn nicht', () {
    final s = LampenSpiel(_feld)..weiter(1);
    final t = LampenSpiel(_feld)..uebernimm(s.stand);
    expect(t.lampen, [1]);
    t.uebernimm([1, 2]);
    expect(t.lampen, [1]);
    t.uebernimm(List.filled(16, 1));
    expect(t.lampen.any((f) => !t.haken(f)), isFalse, reason: 'im Fels und am Eingang hängt nichts');
  });

  testWidgets('Aufhängen, bis alles hell ist, dann geht jemand hindurch', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _feld, onFertig: fertig.add, onStand: staende.add);
    final loesung = LampenSpiel(_feld).loesung;
    for (final f in loesung) {
      expect(fertig, isEmpty);
      await t.tapAt(t.getCenter(find.byKey(ValueKey('feld-$f'))));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect((staende.last as List).where((x) => x == 1).length, loesung.length);
    await warte(t, 60);
    expect(fertig.single.guete, 3);
  });

  testWidgets('Mit den Pfeilen, und der Tipp hängt selbst auf', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _feld, onFertig: fertig.add, onStand: staende.add, groesse: const Size(1200, 700));
    for (final k in [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.enter]) {
      await t.sendKeyEvent(k);
      await t.pump();
    }
    expect((staende.last as List).first, 1, reason: 'eine Lampe oben links');
    for (var i = 0; i < 12 && find.byKey(const Key('handgriff-tipp')).evaluate().isNotEmpty; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')), warnIfMissed: false);
      await warte(t, 3);
    }
    await warte(t, 60);
    expect(fertig, hasLength(1));
  });

  test('Jeder Stollen in den Kapiteln hat genau eine Lösung', () {
    expect(LampenSpiel(_feld).loesungen(), [
      [1, 7, 8, 13],
    ]);
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, dynamic>>()) {
        final szene = (r['szene'] as Map?)?.cast<String, Object?>();
        if (szene?['handgriff'] != 'lampen') continue;
        final s = LampenSpiel(szene!);
        expect(s.zeilen.map((z) => z.length).toSet(), hasLength(1), reason: f.path);
        expect(s.breite <= 9 && s.hoehe <= 12, isTrue, reason: f.path);
        expect(s.loesungen(), hasLength(1), reason: f.path);
      }
    }
  });
}
