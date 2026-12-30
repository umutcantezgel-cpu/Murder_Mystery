import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schreibprobe.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/schreibprobe.dart';
import 'package:mordakte/handgriffe/schreibprobe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  void warten(SchreibprobeSpiel s, double sekunden, [void Function(Probeding was, String z)? melde]) {
    for (var i = 0; i < sekunden * 20; i++) {
      s.schritt(0.05, melde ?? (_, _) {});
    }
  }

  group('Regeln', () {
    test('ein Zettel hat achtzehn Zeichen je Zeile und die Macken seiner Maschine', () {
      final s = SchreibprobeSpiel(schreibprobeSzene), z = s.zettel.first;
      expect(z.zeilen, 3);
      expect([for (var y = 0; y < 3; y++) z.zeichen.where((k) => k.y == y).map((k) => k.z).join()], ['Kaffeegibtes', 'immer,aucham', 'Abend.']);
      expect(z.zeichen.every((k) => k.x < SchreibprobeSpiel.spalten), isTrue);
      expect(z.vonHier, isTrue);
      expect([for (final i in s.zettel[1].anders) s.zettel[1].zeichen[i].z], ['e', 'e', 'a', 'e']);
      expect([for (var i = 0; i < 3; i++) s.gesucht(i)], [false, true, false]);
    });

    test('tippen: Was die Maschine nicht kann, bleibt leer', () {
      final s = SchreibprobeSpiel(schreibprobeSzene), gehoert = <(Probeding, String)>[];
      expect(s.lege(), isNull);
      expect(s.nimm(2), Probeding.nimmt);
      expect(s.nimm(2), isNull);
      s.schlag();
      warten(s, 1, (was, z) => gehoert.add((was, z)));
      expect(gehoert, [(Probeding.tippt, 'W'), (Probeding.leer, 'e'), (Probeding.tippt, 'r')]);
      expect(s.zurueck(), Probeding.zurueck);
      expect(s.dran, isNull);
      s.nimm(2);
      expect(s.da, 0, reason: 'Jeder Zettel fängt von vorn an.');
      s.schlag(99);
      warten(s, 2, (was, z) => gehoert.add((was, z)));
      expect(gehoert.last.$1, Probeding.getippt);
      expect(gehoert.where((x) => x.$1 == Probeding.zeile), hasLength(1));
    });

    test('gefunden ist erst bewiesen, wenn auch die Gegenprobe stimmt', () {
      final s = SchreibprobeSpiel(schreibprobeSzene)..nimm(1);
      s.schlag(99);
      warten(s, 2);
      expect(s.lege(), Probeding.anders);
      expect(s.nimm(0), isNull, reason: 'Erst zu Ende ansehen.');
      final danach = <Probeding>[];
      warten(s, 5, (was, _) => danach.add(was));
      expect(danach, [Probeding.weg]);
      expect(s.gegenprobe, isTrue);
      expect(s.geschafft, isFalse);
      expect(s.nimm(1), isNull, reason: 'Der ist schon verglichen.');
      s.nimm(0);
      s.schlag(99);
      warten(s, 2);
      expect(s.lege(), Probeding.gleich);
      warten(s, 5, (was, _) => danach.add(was));
      expect(danach.sublist(1), [Probeding.geschafft, Probeding.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('wer sucht, was von hier ist, darf einmal zum Kennenlernen danebenliegen', () {
      final s = SchreibprobeSpiel({
        ...schreibprobeSzene,
        'gesucht': 'hier',
        'proben': 0,
        'zettel': [
          {'text': 'Eins, aber anders.', 'macken': {'e': 'fehlt', 'a': 'schief'}},
          {'text': 'Zwei ist gar keins.', 'macken': {'e': 'fehlt'}},
          {'text': 'Drei ist es am Ende.'},
        ],
      });
      for (final (i, f) in [(0, 0), (1, 1), (2, 1)]) {
        s.nimm(i);
        s.schlag(99);
        warten(s, 2);
        s.lege();
        warten(s, 5);
        expect(s.fehler, f);
      }
      expect(s.fertig, isTrue);
    });

    test('nur mit Tipps geht es auch', () {
      final s = SchreibprobeSpiel(schreibprobeSzene);
      s.tipp();
      expect(s.glimmt, 1);
      expect(s.dran, isNull);
      for (var i = 0; i < 12 && !s.fertig; i++) {
        s.tipp();
        warten(s, 4);
      }
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, schreibprobeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Schreibprobe)) as dynamic, s = z.spiel as SchreibprobeSpiel, p = z.plan as Probenplan, u = z.einheit as double;
      expect(p.probe.left >= 0 && p.probe.right <= p.g.width, isTrue);
      if (p.hoch) expect(p.auflage(3).dy - p.probe.center.dy, greaterThan(6), reason: 'Der Zettel verdeckt nicht, was gerade getippt wird.');
      // Ohne Zettel passiert auf den Tasten nichts.
      if (!p.hoch) {
        await t.tapAt(p.taste(14) * u);
        await warte(t, 2);
        expect(s.dran, isNull);
      }
      for (final i in [1, 0]) {
        await t.tapAt(p.ort(i) * u);
        await warte(t, 10);
        expect(s.dran, i);
        if (i == 1) {
          for (var n = 0; n < 40 && !s.getippt; n++) {
            await t.tapAt(p.taste(n % 32) * u);
            await warte(t, 3);
          }
        } else {
          // Über die Tasten streichen und dann liegen lassen geht auch.
          final f = await t.startGesture(p.taste(11) * u);
          for (var n = 12; n < 22; n++) {
            await f.moveTo(p.taste(n) * u);
            await warte(t, 1);
          }
          await warte(t, 90);
          await f.up();
        }
        expect(s.getippt, isTrue);
        await warte(t, 10);
        final f = await t.startGesture(p.probe.center * u);
        await f.moveTo(Offset.lerp(p.probe.center, p.auflage(s.jetzt!.zeilen), 0.5)! * u);
        await warte(t, 2);
        expect(s.gelegt, isFalse);
        await f.moveTo(p.auflage(s.jetzt!.zeilen) * u);
        await warte(t, 2);
        await f.up();
        await warte(t, 3);
        expect(s.gelegt, isTrue);
        if (i == 1) expect(find.text('Hier sitzt jedes e.'), findsOneWidget);
        await warte(t, 90);
      }
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('schreibprobe-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('am PC tippt man auf der richtigen Tastatur', (t) async {
    await zeigeHandgriff(t, schreibprobeSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Schreibprobe)) as dynamic, s = z.spiel as SchreibprobeSpiel, p = z.plan as Probenplan;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 8);
    expect(s.dran, 0, reason: 'Der Zeiger steht schon auf dem ersten Zettel.');
    for (final k in [LogicalKeyboardKey.keyT, LogicalKeyboardKey.keyA, LogicalKeyboardKey.keyS]) {
      await t.sendKeyEvent(k);
      await warte(t, 6);
    }
    expect(s.da, 9);
    // Mit einer einzigen Taste geht es auch: gedrückt halten, bis die Glocke kommt, dann noch einmal.
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await warte(t, 100);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    expect(s.getippt, isTrue);
    await warte(t, 4);
    expect(((z.zeiger as Offset) - p.probe.center).distance, lessThan(0.1));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 4);
    expect(s.urteile, {0: true});
  });
}
