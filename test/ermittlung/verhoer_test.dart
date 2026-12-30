import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/verhoer.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  Future<void> warte(WidgetTester t, [int mal = 24]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('Ein Beweis aus der Hand trifft den Satz, auf dem er losgelassen wird', (t) async {
    final kapitel = Kapitel({
      'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
      'start': 'a',
      'fakten': [for (var i = 0; i < 6; i++) {'id': 'f$i', 'titel': 'Fakt $i', 'text': 'Was über Fakt $i zu sagen ist.', 'art': 'ding'}],
      'verhoere': [
        {
          'id': 'v', 'person': 'p', 'titel': 'Pell und die Uhr',
          'runden': [
            {'hilfe': 'Denk an die Uhr.', 'behauptungen': [for (var i = 0; i < 3; i++) {'text': 'Behauptung $i.', if (i == 1) 'bricht': ['f5']}]},
          ],
        },
      ],
    });
    final v = kapitel.verhoere.first;
    final s = ErmittlungsStand(kapitel, gemeinsam: {for (var i = 0; i < 6; i++) 'f$i'}, mitgebracht: const {});
    for (var i = 0; i < 6; i++) {
      s.merke('f$i');
    }
    final belegt = <(int, String)>[];
    await zeigeImThema(
      t,
      (_) => Scaffold(
        body: VerhoerFenster(stand: s, verhoer: v, sprecher: (name: 'Pell', rolle: 'Der Butler', look: LookDef.fromJson(const {})), onNachhaken: (_) {}, onWidersprechen: (_) {}, onBeleg: (i, f) => belegt.add((i, f)), onZu: () {}),
      ),
      groesse: const Size(390, 844),
    );
    await warte(t);
    final fakt = s.notizbuch.last.id;
    final karte = find.byKey(ValueKey('karte-$fakt'));
    Future<void> ziehe(Offset nach) async {
      final von = t.getTopLeft(karte) + const Offset(40, 30);
      final zug = await t.startGesture(von);
      for (var i = 1; i <= 10; i++) {
        await zug.moveTo(Offset.lerp(von, nach, i / 10)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      await zug.up();
      await warte(t);
    }

    // Daneben losgelassen, springt die Karte zurück in die Hand.
    await ziehe(const Offset(195, 120));
    expect(belegt, isEmpty);
    await ziehe(t.getCenter(find.byKey(const ValueKey('satz-1'))));
    expect(belegt, [(1, fakt)]);
    // Karte und Satz antippen geht auch.
    await t.tapAt(t.getTopLeft(karte) + const Offset(40, 30));
    await warte(t, 6);
    await t.tap(find.byKey(const ValueKey('satz-0')));
    await warte(t, 6);
    await t.tap(find.text('Widersprechen'));
    await warte(t);
    expect(belegt.last, (0, fakt));
    // Mit Tasten: E auf dem Satz, der schon dran war, führt zum Widersprechen, noch einmal E widerspricht.
    FokusRahmen.zeigen();
    addTearDown(FokusRahmen.verbergen);
    Focus.of(t.element(find.descendant(of: find.byKey(const ValueKey('satz-1')), matching: find.byType(Row)))).requestFocus();
    await warte(t, 6);
    for (var i = 0; i < 2; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t);
    }
    expect(belegt.last, (0, fakt), reason: 'erst gehört, dann der Knopf');
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t);
    expect(belegt.last, (1, fakt));
    expect(t.takeException(), isNull);
  });

  for (final (groesse, was) in [(const Size(1280, 720), 'Laptop'), (const Size(1920, 1080), 'Full HD')]) {
    testWidgets('$was: Die Sätze beginnen unter der Überschrift, auch wenn sie zwei Zeilen braucht', (t) async {
      final kapitel = Kapitel({
        'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
        'start': 'a',
        'verhoere': [
          {
            'id': 'v', 'person': 'p', 'titel': 'Frau Sommerfeld, das blaue Band und der Montag',
            'runden': [
              {'hilfe': 'H', 'behauptungen': [for (var i = 0; i < 4; i++) {'text': 'Ich habe an diesem Abend niemanden gesehen, und mich hat auch niemand gesehen, das sage ich zum $i. Mal.'}]},
            ],
          },
        ],
      });
      final s = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
      await zeigeImThema(
        t,
        (_) => Scaffold(
          body: VerhoerFenster(stand: s, verhoer: kapitel.verhoere.first, sprecher: (name: 'Frau Sommerfeld', rolle: '', look: LookDef.fromJson(const {})), onNachhaken: (_) {}, onWidersprechen: (_) {}, onBeleg: (_, _) {}, onZu: () {}),
        ),
        groesse: groesse,
      );
      await warte(t);
      final runde = t.getRect(find.textContaining('Runde'));
      expect(t.getRect(find.byKey(const ValueKey('satz-0'))).top, greaterThanOrEqualTo(runde.bottom));
      expect(t.takeException(), isNull);
    });
  }
}
