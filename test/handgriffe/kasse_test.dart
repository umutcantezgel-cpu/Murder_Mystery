import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/bild/zaehltisch.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/kasse.dart';
import 'package:mordakte/handgriffe/kasse_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

typedef _Tisch = ({dynamic z, KasseSpiel s, Kassenplan p, double u});

_Tisch _tisch(WidgetTester t) {
  final z = t.state(find.byType(Kasse)) as dynamic;
  return (z: z, s: z.spiel as KasseSpiel, p: z.plan as Kassenplan, u: z.einheit as double);
}

Future<void> _bisRuhe(WidgetTester t) async {
  await warte(t, 3);
  for (var i = 0; i < 80 && !(_tisch(t).z.still as bool); i++) {
    await warte(t, 1);
  }
}

/// Fährt in Zeilen über das ganze Tuch.
Future<void> _wische(WidgetTester t) async {
  final k = _tisch(t), r = k.p.tuch, g = await t.startGesture((r.topLeft + const Offset(1, 1)) * k.u);
  var n = 0;
  for (double y = r.top + 1; y < r.bottom + 2; y += 3, n++) {
    await g.moveTo(Offset(n.isEven ? r.right : r.left, y) * k.u);
    await t.pump(const Duration(milliseconds: 30));
  }
  await g.up();
  await _bisRuhe(t);
}

void main() {
  setUpAll(echteSchriften);

  test('In jedem Kapitel stimmt höchstens eine Rinne je Häufchen nicht, und genau ein Schuh klickt', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final j = jsonDecode(f.readAsStringSync());
      if (j is! Map || j['raetsel'] is! List) continue;
      for (final r in (j['raetsel'] as List).cast<Map<String, Object?>>()) {
        final szene = r['szene'];
        if (szene is! Map || szene['handgriff'] != 'kasse') continue;
        n++;
        final s = KasseSpiel(szene.cast<String, Object?>());
        for (final h in s.haufen) {
          expect([for (var i = 0; i < 8; i++) if (h.soll[i] != h.ist[i]) i].length, lessThan(2), reason: '${f.path} ${h.id}');
          expect(h.fremd.every(fundstuecke.containsKey), isTrue);
        }
        if (s.gaenger.isEmpty) continue;
        expect(s.haufen.where((h) => h.abweichung < 0), hasLength(1));
        expect(s.gaenger.where((g) => g.hat), hasLength(1));
        expect(s.gaenger.where((g) => !g.hat).every((g) => fundstuecke.containsKey(g.klebt)), isTrue);
      }
    }
    expect(n, greaterThan(0));
  });

  test('Erst sortieren, dann urteilen, und zu den Schuhen geht es erst, wenn alles gezählt ist', () {
    final s = KasseSpiel(kasseSzene);
    expect(s.oeffne(0), isTrue);
    expect(s.oeffne(1), isFalse, reason: 'immer nur eins auf dem Tuch');
    expect(s.urteile(null), isFalse);
    expect(s.fehler, 0, reason: 'noch nichts gezählt, also auch kein Fehler');
    s.offen!.stuecke.toList().forEach(s.wische);
    expect(s.urteile(3), isFalse);
    expect(s.fehler, 1);
    expect(s.urteile(null), isTrue);
    s.raeume();
    expect(s.phase, Kassenphase.waehlen);
    s.oeffne(1);
    s.offen!.stuecke.toList().forEach(s.wische);
    expect(s.offen!.falsch, 6);
    expect(s.offen!.abweichung, -2);
    expect(s.urteile(6), isTrue);
    s.raeume();
    expect(s.phase, Kassenphase.gehen);
    s.lassGehen(0);
    expect(s.zeigeSohle(), isFalse);
    s.zurueckZumGehen();
    s.lassGehen(1);
    expect(s.zeigeSohle(), isTrue);
    s.loese();
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 2);
  });

  test('Tipps führen bis ans Ziel', () {
    final s = KasseSpiel(kasseSzene);
    expect(s.tipp(), 'haufen');
    s.oeffne(s.gezeigterHaufen!);
    expect(s.tipp(), 'wische');
    s.offen!.stuecke.toList().forEach(s.wische);
    expect(s.tipp(), 'vergleiche');
    expect(s.zaehltMit(s.offen!), isTrue);
    expect(s.tipp(), 'stimmt');
    s.urteile(null);
    s.raeume();
    s.oeffne(1);
    s.offen!.stuecke.toList().forEach(s.wische);
    s.tipp();
    expect(s.tipp(), 'rinne');
    s.urteile(s.gezeigteRinne);
    s.raeume();
    for (var i = 0; i < 2; i++) {
      expect(s.tipp(), 'hoer');
      s.lassGehen(s.gezeigterGaenger!);
    }
    expect(s.tipp(), 'person');
    expect(s.gaenger[s.gezeigterGaenger!].hat, isTrue);
  });

  test('Auf jedem Tuch liegt jede Münze frei', () {
    for (final (frei, g) in const [(Rect.fromLTRB(2.3, 15, 54.8, 107), Size(57, 123.6)), (Rect.fromLTRB(2.3, 15.2, 121, 41), Size(123.6, 57)), (Rect.fromLTRB(1.4, 9.1, 110.6, 53), Size(112, 63))]) {
      for (final anzahl in [2, 3, 4]) {
        final p = Kassenplan(frei, g, anzahl);
        expect(p.tuch.width, greaterThan(20), reason: '$g, $anzahl');
        for (final n in [6, 21, 40]) {
          final o = p.streue(n, n);
          expect(o, hasLength(n), reason: '$g, $anzahl');
          for (final (i, a) in o.indexed) {
            expect(p.tuch.contains(a), isTrue);
            for (final b in o.skip(i + 1)) {
              expect((a - b).distance, greaterThan(1.6 * p.m), reason: '$n auf $g');
            }
          }
        }
      }
    }
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('quer', Size(844, 390), 1.0), ('PC', Size(1280, 720), 1.0), ('große Schrift', Size(360, 740), 1.6)]) {
    testWidgets('Vom ersten Häufchen bis zur Sohle: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, kasseSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      await warte(t);
      final (:z, :s, :p, :u) = _tisch(t);
      expect((Offset.zero & p.g).contains(p.inRinne(7, 7)), isTrue);
      await t.tapAt(p.topfOrt(0) * u);
      await _bisRuhe(t);
      await _wische(t);
      expect(s.offen!.sortiert, isTrue);
      await t.tap(find.byKey(const Key('kasse-stimmt')));
      await _bisRuhe(t);
      expect(s.phase, Kassenphase.waehlen);
      await t.tapAt(p.topfOrt(1) * u);
      await _bisRuhe(t);
      await _wische(t);
      await t.tapAt(p.inRinne(6, 1) * u);
      await _bisRuhe(t);
      expect(s.phase, Kassenphase.gehen);
      await t.tapAt((p.steht(1) - Offset(0, 20 * p.gross)) * u);
      await warte(t, 32);
      expect(s.geht!.wer, 'hilde');
      await t.tap(find.byKey(const Key('kasse-schuh')));
      await warte(t);
      final g = await t.startGesture(p.klebestelle * u);
      for (var i = 1; i < 14 && !s.geschafft; i++) {
        await g.moveTo((p.klebestelle + Offset(-2.0 * i, 0.3 * i)) * u);
        await t.pump(const Duration(milliseconds: 30));
      }
      await g.up();
      expect(s.geschafft, isTrue);
      await warte(t, 26);
      await t.tap(find.byKey(const Key('kasse-fertig')));
      await warte(t);
      await t.tap(find.text('Weiter').last);
      await warte(t);
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Wer nur kurz zieht, dem schnappt die Münze zurück', (t) async {
    await zeigeHandgriff(t, kasseSzene);
    await warte(t);
    final (:z, :s, :p, :u) = _tisch(t);
    for (var i = 0; i < 2; i++) {
      s.oeffne(i);
      s.offen!.stuecke.toList().forEach(s.wische);
      s.urteile(s.offen!.falsch);
      s.raeume();
    }
    s.lassGehen(1);
    await warte(t, 32);
    await t.tap(find.byKey(const Key('kasse-schuh')));
    await warte(t);
    await t.dragFrom(p.klebestelle * u, Offset(6 * u, 0));
    await warte(t, 20);
    expect(s.phase, Kassenphase.sohle);
    expect(t.takeException(), isNull);
  });

  testWidgets('Nur mit Tasten: Eine Handvoll Münzen im Vorbeifahren', (t) async {
    await zeigeHandgriff(t, kasseSzene, groesse: const Size(1280, 720));
    await warte(t);
    final (:z, :s, :p, :u) = _tisch(t);
    // Der Zeiger steht schon auf dem ersten Häufchen.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await _bisRuhe(t);
    expect(s.offen?.id, 'eintritt');
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await warte(t, 3);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 9);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
    await warte(t, 6);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(s.offen!.stuecke.where((x) => x.weg), isNotEmpty);
  });
}
