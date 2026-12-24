import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/locken_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';

/// Geradeaus wäre es kurz, aber von der Mitte aus sieht man die Erdbeere.
const _feld = <String, Object?>{
  'titel': 'Komm mit',
  'handgriff': 'locken',
  'name': 'Albert',
  'blaetter': 5,
  'feld': [
    'A..s.',
    '..s..',
    '....e',
    '.n...',
    '....Z',
  ],
  'ende': 'Angekommen.',
};

void main() {
  setUpAll(echteSchriften);

  test('Sie schaut geradeaus, und Erdbeeren gehen vor', () {
    final s = LockenSpiel(_feld);
    expect(s.blick(s.start, 0), [1, 2], reason: 'bis zum Stein');
    expect(s.lockt, isNull);
    s.lege(s.feld(2, 0));
    expect(s.lockt, 2);
    s.lege(1);
    expect(s.lockt, 1, reason: 'das nähere zuerst');
    s
      ..nimm(1)
      ..nimm(2);
    expect(s.hand, 5);
    // Nach unten: In der dritten Zeile sieht sie die Erdbeere und biegt ab.
    final (weg, beere) = s.lauf(s.start, s.feld(0, 4));
    expect(beere, s.feld(4, 2));
    expect(weg, [5, 10, 11, 12, 13, 14]);
    expect(s.weg(), isNull, reason: 'an der Erdbeere kommt hier niemand vorbei');
    final frei = LockenSpiel({..._feld, 'feld': ['A..s.', '..s..', '..s.e', '.n...', '....Z']});
    expect(frei.weg(), [20, 24]);
  });

  test('Der Stand kommt zurück, Unsinn nicht', () {
    final s = LockenSpiel(_feld)..lege(2);
    final t = LockenSpiel(_feld)..uebernimm(s.stand);
    expect([t.platz, t.hand, ...t.liegt], [0, 4, 2]);
    t.uebernimm([3, 9]);
    expect(t.platz, 0, reason: 'dort liegt ein Stein');
  });

  testWidgets('Antippen, hinlaufen, ankommen', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    final szene = {..._feld, 'feld': ['A..s.', '..s..', '..s.e', '.n...', '....Z']};
    await zeigeHandgriff(t, szene, onFertig: fertig.add, onStand: staende.add);
    Offset feld(int f) => t.getCenter(find.byKey(ValueKey('feld-$f')));
    await t.tapAt(feld(20));
    await warte(t, 80);
    expect(staende.last, [20, 4]);
    await t.tapAt(feld(24));
    await warte(t, 80);
    expect(fertig.single.guete, 3);
  });

  testWidgets('Mit den Pfeilen, und ein Blatt außer Sicht kommt zurück', (t) async {
    final staende = <Object>[];
    await zeigeHandgriff(t, _feld, onStand: staende.add, groesse: const Size(1200, 700));
    for (final k in [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.arrowDown, LogicalKeyboardKey.enter]) {
      await t.sendKeyEvent(k);
      await t.pump();
    }
    expect(staende.last, [0, 4, 6]);
    expect(find.textContaining('Das sieht Albert von dort nicht'), findsOneWidget);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(staende.last, [0, 5]);
    await warte(t, 70);
  });

  test('Jedes Feld in den Kapiteln geht auf', () {
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, dynamic>>()) {
        final szene = (r['szene'] as Map?)?.cast<String, Object?>();
        if (szene?['handgriff'] != 'locken') continue;
        final s = LockenSpiel(szene!);
        expect(s.zeilen.map((z) => z.length).toSet(), hasLength(1), reason: f.path);
        expect(s.beere(s.start), isNull, reason: f.path);
        expect(s.weg(), isNotNull, reason: f.path);
        expect(s.weg()!.length, lessThanOrEqualTo(s.genug - 2), reason: '${f.path}: zwei Blätter Luft');
      }
    }
  });
}
