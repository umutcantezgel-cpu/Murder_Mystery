import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/rohrpost_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Alle Rohrpost-Aufgaben in den Kapiteln, dazu die aus der Probe.
Iterable<(String, Map<String, Object?>)> _alle() sync* {
  yield ('Probe', rohrpostSzene);
  for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
    final text = f.readAsStringSync();
    if (!text.contains('"rohrpost"')) continue;
    for (final r in ((jsonDecode(text) as Map)['raetsel'] as List?) ?? const []) {
      if (r case {'szene': final Map s} when s['handgriff'] == 'rohrpost') yield ('${f.path} ${r['id']}', s.cast<String, Object?>());
    }
  }
}

void main() {
  setUpAll(echteSchriften);

  test('Jede Büchse stößt die Weichen hinter sich um', () {
    final s = RohrpostSpiel(rohrpostSzene);
    s.gestellt = [0, 0, 1, 0, 0, 1];
    s.zurueck();
    expect(s.stimmt, isTrue);
    expect(s.fahrt().ziel, 'kueche');
    expect(s.kommtAn(), isTrue);
    expect(s.jetzt, [1, 1, 1, 1, 0, 1]);
    s.stelle(0);
    expect(s.jetzt.first, 1, reason: 'unter Druck stellt man nichts');
    s.zurueck();
    expect(s.jetzt, [0, 0, 1, 0, 0, 1]);
  });

  test('Eine festgerostete Weiche rührt sich nicht', () {
    final s = RohrpostSpiel(const {
      'weichen': [
        {'id': 'a', 'x': 50, 'y': 80, 'links': 'l', 'rechts': 'r', 'klemmt': true, 'steht': 'rechts'},
      ],
      'stationen': [
        {'id': 'l', 'x': 20, 'y': 20, 'name': 'L'},
        {'id': 'r', 'x': 80, 'y': 20, 'name': 'R'},
      ],
      'buechsen': [
        {'nach': 'r', 'name': 'eins'},
        {'nach': 'r', 'name': 'zwei'},
      ],
    });
    s.stelle(0);
    expect(s.gestellt, [1]);
    expect(s.probe([1]), ['r', 'r']);
    s.uebernimm([0]);
    expect(s.gestellt, [1]);
  });

  test('Jede Aufgabe hat genau eine Lösung und steht nicht schon richtig', () {
    for (final (wo, szene) in _alle()) {
      final s = RohrpostSpiel(szene);
      expect(s.loesungen, hasLength(1), reason: wo);
      expect(s.stimmt, isFalse, reason: wo);
      final ziele = {for (final w in s.weichen) ...[w.links, w.rechts]};
      for (final z in ziele) {
        expect(s.weichen.any((w) => w.id == z) || s.stationen.any((x) => x.id == z), isTrue, reason: '$wo: $z');
      }
      // Wohin eine offene Büchse fährt, folgt schon aus denen davor.
      final offen = s.buechsen.indexWhere((b) => b.offen);
      if (offen < 0) continue;
      final frei = RohrpostSpiel({
        ...szene,
        'buechsen': [for (final (i, b) in szene.liste('buechsen').indexed) if (i < offen) b],
      });
      expect({for (final l in frei.loesungen) s.probe(l)[offen]}, {s.buechsen[offen].nach}, reason: wo);
    }
  });

  testWidgets('Erst kommt alles zurück, dann stellt man um, und der Hebel tut den Rest', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, rohrpostSzene, onFertig: fertig.add, onStand: staende.add);
    final hebel = find.byKey(const Key('rohrpost-hebel'));
    await t.tap(hebel);
    await warte(t, 52);
    expect(find.textContaining('kommt zurück'), findsOneWidget);
    await warte(t, 60);
    final s = RohrpostSpiel(rohrpostSzene), gut = s.loesungen.single;
    for (final (i, x) in gut.indexed) {
      if (x != s.gestellt[i]) await t.tapAt(t.getCenter(find.byKey(ValueKey('weiche-$i'))));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(staende.last, gut);
    for (var i = 0; i < s.buechsen.length; i++) {
      await t.tap(hebel);
      await warte(t, 55);
    }
    await warte(t, 60);
    expect(fertig.single.guete, 2, reason: 'einmal falsch geschickt');
  });

  testWidgets('Mit Tasten und Tipps geht es auch, quer und in großer Schrift', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, rohrpostSzene, onFertig: fertig.add, groesse: const Size(1200, 700), schrift: 1.3);
    for (var i = 0; i < 6; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t, 3);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await t.pump();
    for (var i = 0; i < 5; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyF);
      await warte(t, 55);
    }
    await warte(t, 60);
    expect(fertig, hasLength(1));
    expect(t.takeException(), isNull);
  });
}
