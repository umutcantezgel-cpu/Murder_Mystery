import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/leitung.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/leitung.dart';
import 'package:mordakte/handgriffe/leitung_spiel.dart';

import 'probe.dart';

const _szene = <String, Object?>{
  'titel': 'Zwei Minuten',
  'handgriff': 'leitung',
  'id': 'leitung',
  'abdruecke': ['Der erste.', 'Der zweite.', 'Der dritte.', 'Der vierte.'],
  'rohre': [
    {'id': 'kuehlraum', 'text': 'Eiskalt.'},
    {'id': 'probiersaal', 'text': 'Hier liegt der Staub noch wie Schnee.'},
  ],
  'heiss': 'Autsch.',
  'da': 'Pling.',
  'ende': 'Da.',
};

void main() {
  group('Regeln', () {
    test('Das Netz hat keine Kreise, und jedes falsche Rohr hängt an der Leitung', () {
      final s = LeitungSpiel(_szene), weg = LeitungSpiel.netz.first.punkte;
      expect(s.stuecke.length, s.knoten.length - 1);
      for (final r in LeitungSpiel.netz.skip(1)) {
        expect(weg, contains(r.punkte.first), reason: r.id);
        expect(r.punkte.skip(1).any(weg.contains), isFalse, reason: r.id);
      }
      expect(weg, containsAll(LeitungSpiel.abdruecke));
      // Jedes Stück läuft gerade, sonst bleibt die Hand hängen.
      for (final x in s.stuecke) {
        final d = s.knoten[x.b] - s.knoten[x.a];
        expect(d.dx == 0 || d.dy == 0, isTrue);
      }
    });

    test('Von Biegung zu Biegung kommt man an und findet alle fünf Abdrücke', () {
      final s = LeitungSpiel(_szene);
      var n = 0;
      while (!s.geschafft && n++ < 20) {
        s.zieh(s.weiter, 200);
      }
      expect(s.geschafft, isTrue);
      expect(s.gefunden, hasLength(5));
      expect(s.ergebnis.guete, 3);
    });

    test('Heiß wirft einen zurück, kalt sagt nur etwas', () {
      final s = LeitungSpiel(_szene)..zieh(const Offset(8, 30), 200);
      s.zieh(const Offset(8, 12), 200);
      expect(s.rohr.id, 'pfeife');
      var was = Leitungsereignis.nichts;
      for (var i = 0; i < 60 && was == Leitungsereignis.nichts; i++) {
        was = s.schritt(0.05);
      }
      expect(was, Leitungsereignis.heiss);
      expect(s.ort, const Offset(8, 30));
      s.zieh(const Offset(23, 30), 200);
      expect(s.zieh(const Offset(34, 30), 200).$2, Leitungsereignis.falsch);
      expect(s.zieh(const Offset(28, 30), 200).$2, isNot(Leitungsereignis.falsch), reason: 'Gesagt wird es nur einmal.');
      expect(s.fehler, 2);
    });

    test('Knapp an der Biegung vorbei rutscht die Hand um die Ecke', () {
      final s = LeitungSpiel(_szene)..zieh(const Offset(8, 28), 200);
      expect(s.rohr.id, 'pfeife');
      s.zieh(s.ort + const Offset(1.4, 0), 6);
      expect(s.ort, const Offset(8, 30));
      s.zieh(const Offset(20, 30), 6);
      expect(s.ort, const Offset(14, 30));
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1366, 768))]) {
    testWidgets('$name: mit dem Finger, mit Antippen und mit Tipps', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, _szene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Leitung)) as dynamic, s = z.spiel as LeitungSpiel, p = z.plan as Leitungsplan, u = z.einheit as double;
      Offset o(double x, double y) => p.ort(Offset(x, y)) * u;
      // Gezogen: um die erste Ecke, ohne genau zu zielen.
      final g = await t.startGesture(o(8, 40));
      for (final (x, y) in const [(9.0, 30.0), (24.0, 31.0), (22.0, 13.0)]) {
        await g.moveTo(o(x, y));
        await warte(t, 14);
      }
      await g.up();
      expect(s.ort, const Offset(23, 14));
      expect(find.text('Der erste.'), findsOneWidget);
      // Angetippt: Sie läuft von selbst bis dorthin.
      await t.tapAt(o(41, 14));
      await warte(t, 16);
      expect(s.ort, const Offset(41, 14));
      await t.tapAt(o(60, 14));
      await warte(t, 9);
      expect(find.text('Eiskalt.'), findsOneWidget);
      // Der Rest geht mit Tipps.
      for (var i = 0; !s.geschafft && i < 20; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyT);
        await warte(t, 18);
      }
      expect(s.geschafft, isTrue);
      await warte(t, 40);
      await t.tap(find.byKey(const Key('leitung-fertig')));
      await warte(t, 2);
      expect(find.text('Da.'), findsOneWidget);
      await t.tap(find.text('Weiter').last);
      await warte(t, 2);
      expect(ergebnis?.geschafft, isTrue);
    });
  }

  testWidgets('Mit den Pfeiltasten um zwei Ecken', (t) async {
    await zeigeHandgriff(t, _szene, groesse: const Size(1366, 768));
    final s = (t.state(find.byType(Leitung)) as dynamic).spiel as LeitungSpiel;
    Future<void> halte(LogicalKeyboardKey k, int n) async {
      await t.sendKeyDownEvent(k);
      await warte(t, n);
      await t.sendKeyUpEvent(k);
      await warte(t, 3);
    }

    await halte(LogicalKeyboardKey.arrowUp, 10);
    await halte(LogicalKeyboardKey.arrowRight, 12);
    await halte(LogicalKeyboardKey.arrowUp, 13);
    expect(s.gefunden, isNotEmpty);
  });
}
