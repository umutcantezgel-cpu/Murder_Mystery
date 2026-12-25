import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/fundstelle.dart';
import 'package:mordakte/ermittlung/gespraech.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  final kapitel = Kapitel({
    'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
    'start': 'a',
    'fakten': [for (var i = 0; i < 3; i++) {'id': 'f$i', 'titel': 'Fakt $i', 'text': 'Text $i.', 'art': 'ding'}],
    'gespraeche': [
      {
        'person': 'p', 'ort': 'a', 'gruss': ['Guten Tag.'],
        'themen': [for (var i = 0; i < 8; i++) {'id': 't$i', 'frage': 'Eine ziemlich lange Frage mit der Nummer $i, die sicher umbricht?', 'zeilen': ['Antwort $i.']}],
      },
    ],
    'stellen': [
      {
        'id': 's', 'ort': 'a', 'titel': 'Der Kamin', 'text': ['Es brennt.'],
        'handgriffe': [for (var i = 0; i < 6; i++) {'id': 'g$i', 'text': 'Den Zettel Nummer $i ansehen', 'zeilen': ['Da steht $i.']}],
      },
    ],
  });
  ErmittlungsStand stand() {
    final s = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
    for (var i = 0; i < 3; i++) {
      s.merke('f$i');
    }
    return s;
  }

  Future<void> warte(WidgetTester t, [int mal = 20]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  for (final groesse in const [Size(360, 640), Size(1600, 900)]) {
    testWidgets('Auf ${groesse.width.round()} Punkten Breite ist jede von acht Fragen erreichbar und wird einmal gestellt', (t) async {
      final gestellt = <String>[];
      var gezeigt = 0;
      await zeigeImThema(
        t,
        (_) => Scaffold(body: GespraechsFenster(stand: stand(), person: 'p', sprecher: (name: 'Pell', rolle: 'Der Butler', look: LookDef.fromJson(const {})), onThema: (x) => gestellt.add(x.id), onZeigen: () => gezeigt++, onVerhoer: (_) {}, onZu: () {})),
        groesse: groesse,
      );
      await warte(t);
      await t.tap(find.text('Etwas zeigen'));
      expect(gezeigt, 1);
      final letzte = find.byKey(const ValueKey('frage-t7'));
      await t.ensureVisible(letzte);
      await warte(t);
      await t.tap(letzte);
      await t.tap(letzte, warnIfMissed: false);
      await warte(t);
      expect(gestellt, ['t7']);
    });

    testWidgets('Auf ${groesse.width.round()} Punkten Breite hängen alle Handgriffe an der Stelle', (t) async {
      final gegriffen = <String>[];
      await zeigeImThema(t, (_) => Scaffold(body: StellenFenster(stand: stand(), stelle: kapitel.stellen.first, onGriff: (h) => gegriffen.add(h.id), onZu: () {})), groesse: groesse);
      await warte(t);
      final letzter = find.byKey(const ValueKey('griff-g5'));
      await t.ensureVisible(letzter);
      await warte(t);
      await t.tap(letzter);
      await warte(t);
      expect(gegriffen, ['g5']);
    });
  }

  testWidgets('Mit E allein kommt man durch jede Frage und jeden Handgriff und danach wieder hinaus', (t) async {
    final s = stand();
    final getan = <String>[];
    var zu = 0;
    Future<void> druecke(Widget fenster) async {
      await zeigeImThema(t, (_) => Scaffold(body: Tastatur(zurueck: () async => false, child: fenster)), groesse: const Size(1280, 720));
      await warte(t);
      for (var i = 0; i < 24 && zu == 0; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
        await warte(t);
      }
    }

    // Der erste Druck wählt, jeder weitere fragt; nach der achten Frage geht es hinaus statt im Kreis.
    await druecke(
      StatefulBuilder(
        // Nach jeder Antwort öffnet die Seite das Fenster neu.
        builder: (_, neu) => GespraechsFenster(
          key: ValueKey(getan.length),
          stand: s,
          person: 'p',
          sprecher: (name: 'Pell', rolle: 'Der Butler', look: LookDef.fromJson(const {})),
          onThema: (x) => neu(() {
            getan.add(x.id);
            s.frage(x);
          }),
          onZeigen: () {},
          onVerhoer: (_) {},
          onZu: () => zu++,
        ),
      ),
    );
    expect((getan.toSet().length, getan.length, zu), (8, 8, 1));

    getan.clear();
    zu = 0;
    await druecke(
      StatefulBuilder(
        builder: (_, neu) => StellenFenster(
          key: ValueKey(getan.length),
          stand: s,
          stelle: kapitel.stellen.first,
          onGriff: (h) => neu(() {
            getan.add(h.id);
            s.greife(kapitel.stellen.first, h);
          }),
          onZu: () => zu++,
        ),
      ),
    );
    expect((getan.toSet().length, getan.length, zu), (6, 6, 1));
  });

  testWidgets('Ein falscher Bericht bleibt offen, ein richtiger wird gestempelt und geht dann weiter', (t) async {
    final k = Kapitel({
      'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
      'start': 'a',
      'bericht': {
        'titel': 'Bericht', 'saetze': ['Es war {wer}.'],
        'luecken': {'wer': {'liste': 'leute', 'wort': 1}},
        'listen': {'leute': [{'text': 'Pell'}, {'text': 'Silas'}]},
      },
    });
    final s = ErmittlungsStand(k, gemeinsam: const {}, mitgebracht: const {});
    var fertig = 0;
    await zeigeImThema(t, (_) => Scaffold(body: BerichtFenster(stand: s, onRichtig: () => fertig++, onZu: () {})), groesse: const Size(390, 844));
    await warte(t, 4);
    await t.tap(find.text('Pell'));
    await warte(t, 4);
    await t.tap(find.byIcon(Icons.task_alt_rounded));
    await warte(t, 40);
    expect(fertig, 0);
    await t.tap(find.byKey(const ValueKey('luecke-wer')));
    await warte(t, 4);
    await t.tap(find.text('Silas'));
    await warte(t, 4);
    await t.tap(find.byIcon(Icons.task_alt_rounded));
    await warte(t, 10);
    expect(fertig, 0);
    expect(find.byType(MStempel), findsOneWidget);
    await warte(t, 40);
    expect(fertig, 1);
  });

  test('Das Zeichen am Anhänger passt zum Handgriff, auf Deutsch und Englisch', () {
    expect(griffZeichen('Den obersten Zettel lesen'), griffZeichen('Read the top note'));
    expect(griffZeichen('Daran riechen'), griffZeichen('Smell it'));
    expect(griffZeichen('„Hast du Marcy gesehen?“'), Icons.chat_bubble_outline_rounded);
  });
}
