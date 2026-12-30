import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/doppelsinn.dart';
import 'package:mordakte/handgriffe/doppelsinn.dart';
import 'package:mordakte/handgriffe/doppelsinn_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Funksagt was, Doppelsatz? satz) {}

DoppelsinnSpiel _neu() => DoppelsinnSpiel(doppelsinnSzene);

List<Funksagt> _lauf(DoppelsinnSpiel s, double dauer) {
  final da = <Funksagt>[];
  for (var t = 0.0; t < dauer; t += 0.05) {
    s.schritt(0.05, (was, _) => da.add(was));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('ein zu deutlicher Satz geht daneben und liegt danach wieder da', () {
      final s = _neu();
      expect(_lauf(s, 0.1), [Funksagt.botschaft]);
      expect(s.sende(0, _still), isTrue);
      expect(s.sende(2, _still), isFalse, reason: 'einer nach dem anderen');
      expect(_lauf(s, 3.2), [Funksagt.denkt, Funksagt.daneben]);
      _lauf(s, 2.4);
      expect((s.lage, s.irrtum, s.nummer, s.uebrig.length), (Funklage.still, 1, 0, 4));
    });

    test('ein guter Satz zur falschen Nachricht bleibt für später', () {
      final s = _neu()..sende(1, _still);
      expect(_lauf(s, 3.2), [Funksagt.botschaft, Funksagt.denkt, Funksagt.daneben]);
      _lauf(s, 2.4);
      s.sende(2, _still);
      expect(_lauf(s, 5.2), [Funksagt.denkt, Funksagt.versteht, Funksagt.botschaft]);
      expect((s.nummer, s.saetze[2].gesagt, s.passt(1)), (1, true, true));
      expect(s.sende(2, _still), isFalse, reason: 'schon gesagt');
      s.sende(1, _still);
      expect(_lauf(s, 5.2), [Funksagt.denkt, Funksagt.versteht, Funksagt.geschafft]);
      _lauf(s, 1);
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 1, 3));
    });

    test('der erste Tipp lässt den Zettel leuchten, der zweite liest ihn vor', () {
      final s = _neu()..tipp(_still);
      expect((s.glimmt, s.lage), (2, Funklage.still));
      s.tipp(_still);
      expect((s.glimmt, s.lage, s.satz), (null, Funklage.sendet, 2));
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        s
          ..tipp(_still)
          ..schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 4));
    });

    test('so lange der Satz klingt, denkt noch niemand', () {
      final s = _neu()
        ..sende(2, _still)
        ..sendezeit = 4;
      expect(_lauf(s, 3.8), [Funksagt.botschaft]);
      expect(_lauf(s, 0.4), [Funksagt.denkt]);
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alle Zettel haben Platz: $name', (t) async {
      for (final n in const [2, 5, 9]) {
        await zeigeHandgriff(
          t,
          {
            ...doppelsinnSzene,
            'botschaften': [{'id': 'a', 'text': 'Der Schlüssel liegt unter dem Blumentopf im dritten Hinterhof.'}],
            'saetze': [
              for (var i = 0; i < n; i++) {if (i == 0) 'fuer': 'a' else 'art': 'wirr', 'freund': 'gurke', 'fremd': 'flut', 'text': i.isEven ? 'Kurz.' : 'Wir erwarten hohen Besuch um halb sechs. Bleiben Sie bis dahin bitte alle sitzen.'},
            ],
          },
          groesse: g,
          schluessel: Key('$n'),
        );
        await warte(t, 3);
        final zustand = t.state(find.byType(Doppelsinn)) as dynamic, plan = zustand.plan as Funkplan, u = zustand.einheit as double;
        final zettel = [for (var i = 0; i < n; i++) zustand.zettel(i) as Rect];
        for (final (i, z) in zettel.indexed) {
          expect(z.height * u, greaterThan(12), reason: '$n $i');
          expect(z.bottom, lessThanOrEqualTo(plan.liste.bottom + 0.1), reason: '$n $i');
          if (i > 0) expect(z.top, greaterThan(zettel[i - 1].bottom), reason: '$n $i');
        }
        expect(plan.alles.overlaps(plan.liste), isFalse);
        expect(plan.gedanke(true).overlaps(plan.gedanke(false)), isFalse);
      }
    });

    testWidgets('mit dem Finger: ziehen, daneben, antippen, geschafft: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, doppelsinnSzene, groesse: g, onFertig: fertig.add);
      await warte(t, 4);
      final zustand = t.state(find.byType(Doppelsinn)) as dynamic, spiel = zustand.spiel as DoppelsinnSpiel, plan = zustand.plan as Funkplan, u = zustand.einheit as double;
      Offset wo(int i) => (zustand.zettel(i) as Rect).center * u;
      Future<void> zieh(int i, Offset nach) async {
        final von = wo(i), f = await t.startGesture(von);
        for (var k = 1; k <= 6; k++) {
          await f.moveTo(Offset.lerp(von, nach, k / 6)!);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 1);
      }

      await zieh(2, wo(3));
      expect(spiel.lage, Funklage.still, reason: 'wer den Zettel nur verschiebt, sagt noch nichts');
      await zieh(0, plan.mikro * u);
      expect((spiel.lage, spiel.satz), (Funklage.sendet, 0));
      await warte(t, 62);
      expect(spiel.lage, Funklage.daneben);
      expect(find.text('Sie nimmt den Bleistift.'), findsOneWidget);
      await warte(t, 50);
      await zieh(2, plan.freund.center * u);
      await warte(t, 110);
      expect(spiel.nummer, 1);
      await t.tapAt(wo(1));
      await warte(t, 135);
      expect((spiel.fertig, spiel.irrtum), (true, 1));
      await t.tap(find.byKey(const Key('doppelsinn-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, doppelsinnSzene, groesse: const Size(1600, 900));
    await warte(t, 4);
    final zustand = t.state(find.byType(Doppelsinn)) as dynamic, spiel = zustand.spiel as DoppelsinnSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(spiel.satz, 0, reason: 'der erste Druck nimmt gleich den ersten Zettel');
    await warte(t, 115);
    expect(spiel.lage, Funklage.still);
    for (var i = 0; i < 200 && (zustand.zeiger as Offset).dy < (zustand.zettel(2) as Rect).center.dy; i++) {
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
      await warte(t, 1);
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 110);
    expect(spiel.nummer, 1);
  });
}
