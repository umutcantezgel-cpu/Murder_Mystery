import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/tischdecken.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tischdecken.dart';
import 'package:mordakte/handgriffe/tischdecken_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  DeckSpiel neu() => DeckSpiel(tischdeckenSzene);

  group('Regeln', () {
    test('die Glocke zählt nach und sagt, was fehlt', () {
      final s = neu();
      expect(s.laeute(), Deckding.zuwenig);
      for (var i = 0; i < DeckSpiel.stuehle; i++) {
        expect(s.stelle(i), Deckding.teller);
      }
      expect(s.stelle(3), isNull, reason: 'Da steht schon einer.');
      expect(s.laeute(), Deckding.mitte);
      s.stelle(DeckSpiel.hocker);
      expect(s.laeute(), Deckding.hocker);
      s.stelle(DeckSpiel.mitte);
      expect(s.laeute(), Deckding.hocker);
      expect(s.nimm(DeckSpiel.hocker), Deckding.weg);
      expect(s.lege(0), isNull, reason: 'Erst die Teller.');
      expect(s.laeute(), Deckding.stimmt);
      expect(s.nimm(0), isNull);
      expect(s.fehler, 4);
    });

    test('erst neun Löffel, dann neun Servietten', () {
      final s = neu();
      s.richtig.forEach(s.stelle);
      s.laeute();
      for (final (i, p) in s.richtig.indexed) {
        expect(s.lege(p), i == 8 ? Deckding.alleLoeffel : Deckding.loeffel);
        if (i < 8) expect(s.lege(p), isNull);
      }
      for (final (i, p) in s.richtig.indexed) {
        expect(s.lege(p), i == 8 ? Deckding.gedeckt : Deckding.serviette);
      }
      expect(s.geschafft, isTrue);
      expect([for (var i = 0; i < 90; i++) ?s.schritt(0.05)], [Deckding.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu()..stelle(DeckSpiel.hocker);
      for (var i = 0; i < 90 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 0);
      expect(s.offen.length, s.fenster.length);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, tischdeckenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(TischDecken)) as dynamic, s = z.spiel as DeckSpiel, p = z.plan as Deckplan, u = z.einheit as double;
      await warte(t, 6);
      expect(find.text('Wer wohnt da eigentlich?'), findsOneWidget);
      await t.tapAt(p.scheibe[1].center * u);
      await warte(t, 4);
      expect(find.text('Ein Klavier mit einer Dame.'), findsOneWidget);

      // Ziehen, antippen, wieder wegnehmen, umstellen.
      Future<void> zieh(Offset von, Offset nach) async {
        final g = await t.startGesture(von * u);
        for (var i = 1; i <= 3; i++) {
          await g.moveTo(Offset.lerp(von, nach, i / 3)! * u);
          await warte(t, 1);
        }
        await g.up();
        await warte(t, 3);
      }

      await zieh(p.stapel, p.platz[0]);
      expect(s.teller, {0});
      await t.tapAt(p.platz[DeckSpiel.hocker] * u);
      await warte(t, 2);
      await zieh(p.platz[DeckSpiel.hocker], p.platz[1]);
      expect(s.teller, {0, 1});
      await t.tapAt(p.platz[1] * u);
      await warte(t, 2);
      expect(s.teller, {0});
      await zieh(p.platz[0], p.haus.center);
      expect(s.teller, isEmpty);
      for (final i in s.richtig) {
        await t.tapAt(p.platz[i] * u);
        await warte(t, 2);
      }
      await t.tapAt(p.glocke * u);
      await warte(t, 10);
      expect(s.phase, Deckphase.loeffel);
      expect(find.text('Stimmt. Jetzt die Löffel.'), findsOneWidget);
      for (var runde = 0; runde < 2; runde++) {
        final g = await t.startGesture(p.tafel.topLeft * u);
        for (final i in const [0, 2, 4, 7, 5, 3, 1, 6, 8]) {
          await g.moveTo(p.platz[i] * u);
          await warte(t, 1);
        }
        await g.up();
        await warte(t, 2);
      }
      expect(s.geschafft, isTrue);
      await warte(t, 90);
      await t.tap(find.byKey(const Key('tischdecken-fertig')));
      await warte(t, 4);
      expect(ergebnis?.geschafft, isTrue);
      expect(ergebnis?.guete, 3);
    });
  }
}
