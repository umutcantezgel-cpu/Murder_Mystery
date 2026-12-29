import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/faehrte.dart';
import 'package:mordakte/handgriffe/faehrte.dart';
import 'package:mordakte/handgriffe/faehrte_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  FaehrteSpiel neu([Map<String, Object?> mehr = const {}]) => FaehrteSpiel({...faehrteSzene, ...mehr});

  /// Geht mit der Laterne eine ganze Spur entlang und sammelt, was dabei geschieht.
  List<Faehrtending> gehe(FaehrteSpiel s, Iterable<Offset> weg) => [
    for (final o in weg) ...[
      for (var i = 0; i < 12; i++) ?(s..leuchte(o)).schritt(0.05),
    ],
  ];

  group('Regeln', () {
    test('die Abdrücke wechseln ab, liegen im Hof und zeigen, wohin es geht', () {
      final s = neu();
      for (final spur in s.spuren) {
        for (final (i, a) in spur.drucke.indexed) {
          expect(FaehrteSpiel.hof.inflate(2).contains(a.ort), isTrue, reason: '${spur.id} $i ${a.ort}');
          expect(a.links, i.isOdd);
        }
      }
      final hin = s.spuren.first.drucke;
      expect(hin.where((a) => a.halt).length, 3);
      expect((hin.first.ort - FaehrteSpiel.tueren['keller']!).distance, lessThan(6));
      expect((hin.last.ort - FaehrteSpiel.tueren['torhaus']!).distance, lessThan(6));
      expect(hin.last.dreh.abs(), lessThan(1.3), reason: 'Die Spitze zeigt zur Tür hinauf.');
    });

    test('alles der Reihe nach: lesen, von Nahem ansehen, absuchen, Schilder, Tür', () {
      final s = neu();
      expect(s.gefunden, 0);
      final was = gehe(s, [for (final a in s.spuren[0].drucke) a.ort]);
      expect(was, containsAllInOrder([Faehrtending.gelesen, Faehrtending.halt, Faehrtending.spur]));
      gehe(s, [for (final a in s.spuren[1].drucke) a.ort]);
      expect(s.ganz(0) && s.ganz(1), isTrue);
      expect(s.ganz(2), isFalse, reason: 'Der Fuchs ist eine Zugabe.');
      expect(s.phase, Faehrtenphase.lesen);
      expect(s.nurLupe, isTrue);

      // Rechts ist nichts zu sehen, links fehlt der Stollen.
      final d = s.spuren[1].drucke, mitte = d.length ~/ 2, rechts = d[mitte].links ? mitte + 1 : mitte;
      expect(s.betrachte(1, rechts), Faehrtending.andere);
      expect(s.gesehen, isEmpty);
      expect(s.tippe(d[rechts].ort), isNull, reason: 'Erst die Lupe weglegen.');
      expect(s.tippe(d[rechts + 1].ort), Faehrtending.lupe);
      expect(s.phase, Faehrtenphase.lesen);
      expect(s.betrachte(0, 1), Faehrtending.lupe);
      expect(s.phase, Faehrtenphase.suche);

      expect(gehe(s, s.zellen), contains(Faehrtending.leer));
      expect(s.phase, Faehrtenphase.folge);
      expect(s.stecke(const Offset(66, 43)), isNull);
      expect(s.stecke(d[mitte + 3].ort), Faehrtending.falsch);
      expect(s.stecke(s.spuren[0].drucke[2].ort), Faehrtending.gereiht);
      expect([for (final x in s.schilder) x.$1], [0, 1]);
      expect(s.phase, Faehrtenphase.wo);
      expect(s.tippe(FaehrteSpiel.tueren['torhaus']!), Faehrtending.nein);
      expect(s.tippe(FaehrteSpiel.tueren['turm']!), Faehrtending.da);
      expect(s.geschafft, isTrue);
      final lauf = [for (var i = 0; i < 1200; i++) ?s.schritt(0.05)];
      expect(lauf.where((x) => x == Faehrtending.tritt).length, s.anzahl);
      expect(lauf.last, Faehrtending.fertig);
      expect(s.ergebnis.guete, 2);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu();
      for (var i = 0; i < 80 && !s.geschafft; i++) {
        s
          ..tipp()
          ..schritt(0.05);
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 0);
    });

    test('wer frei wählen darf, muss nicht alles gelesen haben', () {
      final s = neu({'frei': 1, 'folge': const <String>[], 'suche': ''});
      expect(s.tippe(FaehrteSpiel.tueren['keller']!), Faehrtending.nein);
      expect(s.tippe(FaehrteSpiel.tueren['turm']!), Faehrtending.da);
      expect(s.laeufe, [0, 1]);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, faehrteSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Faehrte)) as dynamic, s = z.spiel as FaehrteSpiel, p = z.plan as Hofplan, u = z.einheit as double;
      await warte(t, 4);
      expect(find.text('Leuchte.'), findsOneWidget);
      expect(p.von(p.zu(const Offset(12, 30))), offsetMoreOrLessEquals(const Offset(12, 30), epsilon: 0.001));

      // Mit dem Finger den Spuren nach.
      final g = await t.startGesture(p.zu(s.spuren[0].drucke.first.ort) * u);
      for (final spur in s.spuren.take(2)) {
        for (final a in spur.drucke) {
          await g.moveTo((p.zu(a.ort) + const Offset(0, 4)) * u);
          await warte(t, 3);
        }
      }
      await warte(t, 12);
      await g.up();
      expect(s.nurLupe, isTrue);
      for (final i in const [1, 0]) {
        final d = s.spuren[i].drucke, k = d.length ~/ 2 + (d[d.length ~/ 2].links ? 0 : 1);
        await t.tapAt(p.zu(d[k].ort) * u);
        await warte(t, 3);
        expect(find.text(s.spuren[i].lupe), findsOneWidget);
        await t.tapAt(p.zu(d[k].ort) * u);
        await warte(t, 3);
      }
      expect(s.phase, Faehrtenphase.suche);
      final such = await t.startGesture(p.zu(s.zellen.first) * u);
      for (final o in s.zellen) {
        await such.moveTo((p.zu(o) + const Offset(0, 4)) * u);
        await warte(t, 3);
      }
      await such.up();
      await warte(t, 3);
      expect(s.phase, Faehrtenphase.folge);
      final schild = await t.startGesture((z.schildplatz(0) as Offset) * u);
      await schild.moveBy(const Offset(12, 0));
      await warte(t, 2);
      await schild.moveTo((p.zu(s.spuren[0].drucke[2].ort) - const Offset(0, 1.6)) * u);
      await warte(t, 2);
      await schild.up();
      await warte(t, 3);
      expect(s.phase, Faehrtenphase.wo);
      await t.tapAt(p.zu(FaehrteSpiel.tueren['turm']!) * u);
      await warte(t, 3);
      expect(s.geschafft, isTrue);
      for (var i = 0; i < 60 && !s.fertig; i++) {
        await warte(t, 10);
      }
      await warte(t, 2);
      await t.tap(find.byKey(const Key('faehrte-fertig')));
      await t.pump();
      expect(ergebnis?.geschafft, isTrue);
    });
  }
}
