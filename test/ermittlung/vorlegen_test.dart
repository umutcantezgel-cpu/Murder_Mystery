import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/entscheidung.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../abend/online_hilfe.dart' show zeigeImThema;

final _look = LookDef.fromJson(const {});

void main() {
  const handy = Size(390, 844);

  /// Öffnet das Vorlegen mit [zahl] Fakten und gibt zurück, was die Person zu sehen bekam.
  Future<List<String>> zeige(WidgetTester t, {Set<String> kennt = const {}, int zahl = 6}) async {
    final kapitel = Kapitel({
      'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
      'start': 'a',
      'fakten': [for (var i = 0; i < zahl; i++) {'id': 'f$i', 'titel': 'Fakt $i', 'text': 'Was über Fakt $i zu sagen ist.', 'art': i == 0 ? 'gedanke' : 'ding'}],
    });
    final stand = ErmittlungsStand(kapitel, gemeinsam: {for (var i = 0; i < zahl; i++) 'f$i'}, mitgebracht: const {});
    for (var i = 0; i < zahl; i++) {
      stand.merke('f$i');
    }
    final gezeigt = <String>[];
    await zeigeImThema(t, (_) => Scaffold(body: NotizbuchFenster(stand: stand, frage: 'Was zeigst du?', look: _look, sprecher: (_) => null, gezeigt: kennt.contains, onWahl: gezeigt.add, onZu: () {}, onErtrag: (_) {})), groesse: handy);
    await t.pump(const Duration(milliseconds: 300));
    return gezeigt;
  }

  Future<void> warte(WidgetTester t, [int mal = 14]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('Ein Tipp holt die Karte nach vorn, erst der Knopf legt sie vor', (t) async {
    final gezeigt = await zeige(t);
    await t.tapAt(t.getTopRight(find.byKey(const ValueKey('fakt-f3'))) + const Offset(-20, 60));
    await warte(t);
    expect(gezeigt, isEmpty);
    expect(find.text('Was über Fakt 3 zu sagen ist.'), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('hand-vorlegen')));
    await warte(t);
    expect(gezeigt, ['f3']);
  });

  testWidgets('Vorn liegt eine Karte, die die Person noch nicht kennt', (t) async {
    final gezeigt = await zeige(t, kennt: {'f4', 'f5'});
    await t.tap(find.byKey(const ValueKey('hand-vorlegen')));
    await warte(t);
    expect(gezeigt, ['f3']);
  });

  testWidgets('Wer die Sorte wechselt, während die Karte noch fliegt, legt sie trotzdem vor', (t) async {
    final gezeigt = await zeige(t, zahl: 10);
    await t.tap(find.byKey(const ValueKey('hand-vorlegen')));
    await t.pump(const Duration(milliseconds: 60));
    await t.tap(find.text('Gedanken'));
    await warte(t);
    expect(t.takeException(), isNull);
    expect(gezeigt, hasLength(1));
  });

  testWidgets('Hochziehen legt vor, ein kurzer Zug nicht', (t) async {
    final gezeigt = await zeige(t);
    Future<void> ziehe(double hoch) async {
      final finger = await t.startGesture(t.getTopLeft(find.byKey(const ValueKey('fakt-f4'))) + const Offset(78, 50));
      for (var i = 0; i < 10; i++) {
        await finger.moveBy(Offset(0, -hoch / 10));
        await t.pump(const Duration(milliseconds: 60));
      }
      await t.pump(const Duration(milliseconds: 200));
      await finger.up();
      await warte(t);
    }

    await ziehe(40);
    expect(gezeigt, isEmpty);
    await ziehe(380);
    expect(gezeigt, ['f4']);
  });

  test('Eine Karte gilt nur als gezeigt, solange die Person nichts anderes dazu sagt', () {
    final s = ErmittlungsStand(
      Kapitel({
        'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
        'start': 'a',
        'fakten': [for (final f in ['brief', 'ring']) {'id': f, 'titel': f, 'text': f, 'art': 'ding'}],
        'gespraeche': [
          {'id': 'erst', 'person': 'p', 'ort': 'a', 'gruss': ['Guten Tag.'], 'reaktionen': [{'fakt': ['brief'], 'zeilen': ['Später.']}], 'nichts': ['Nein.']},
          {'id': 'dann', 'person': 'p', 'ort': 'a', 'wenn': ['m_dann'], 'gruss': ['Da sind Sie ja.'], 'reaktionen': [{'fakt': ['brief'], 'zeilen': ['Jetzt sage ich es.']}], 'nichts': ['Nein.']},
        ],
      }),
      gemeinsam: const {},
      mitgebracht: const {},
    );
    s
      ..merke('brief')
      ..merke('ring');
    expect([s.gezeigt('p', 'brief'), s.gezeigt('p', 'ring')], [false, false]);
    s
      ..zeige('p', 'brief')
      ..zeige('p', 'ring');
    expect([s.gezeigt('p', 'brief'), s.gezeigt('p', 'ring')], [true, true]);
    s.merke('m_dann');
    expect([s.gezeigt('p', 'brief'), s.gezeigt('p', 'ring')], [false, true]);
    expect(s.zeige('p', 'brief').zeilen.single.text, 'Jetzt sage ich es.');
    expect(s.gezeigt('p', 'brief'), isTrue);
  });

  testWidgets('Zur Seite wischen blättert nur', (t) async {
    final gezeigt = await zeige(t);
    await t.dragFrom(t.getTopLeft(find.byKey(const ValueKey('fakt-f4'))) + const Offset(78, 60), const Offset(-200, 0));
    await warte(t, 30);
    expect(gezeigt, isEmpty);
    expect(find.text('Was über Fakt 4 zu sagen ist.'), findsNothing);
  });

  testWidgets('Mit Tasten zählt jeder Druck, und E legt die Karte vor, die man gerade gewählt hat', (t) async {
    final gezeigt = await zeige(t, zahl: 10);
    String vorn() => t.widgetList<Text>(find.textContaining(' zu sagen ist.')).last.data!;
    int nummer() => int.parse(RegExp(r'\d+').firstMatch(vorn())!.group(0)!);
    final anfang = nummer();
    for (var i = 0; i < 4; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.tap(find.byKey(const ValueKey('hand-vorlegen')));
    await warte(t);
    expect(gezeigt, ['f${anfang - 4}'], reason: 'das Neueste liegt links');
  });

  testWidgets('Eine Entscheidung zählt genau einmal', (t) async {
    final gewaehlt = <String>[];
    final wahl = Wahl(const {
      'frage': 'Was sagst du?',
      'optionen': [
        {'id': 'ja', 'text': 'Ja.'},
        {'id': 'nein', 'text': 'Nein.'},
      ],
    });
    await zeigeImThema(t, (_) => Scaffold(body: WahlFenster(wahl: wahl, look: _look, onWahl: (o) => gewaehlt.add(o.id))), groesse: handy);
    await warte(t);
    await t.tap(find.text('Ja.'));
    await t.pump(const Duration(milliseconds: 40));
    await t.tap(find.text('Nein.'), warnIfMissed: false);
    await warte(t, 20);
    expect(gewaehlt, ['ja']);
  });
}
