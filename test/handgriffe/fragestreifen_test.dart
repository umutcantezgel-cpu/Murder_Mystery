import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fragestreifen.dart';
import 'package:mordakte/handgriffe/fragestreifen.dart';
import 'package:mordakte/handgriffe/fragestreifen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  /// Zieht jeden Streifen auf das Wort mit dieser Kennung.
  void stell(FragestreifenSpiel s, List<String> worte) {
    for (final (i, w) in worte.indexed) {
      s.zieh(i, s.streifen[i].worte.indexWhere((x) => x.id == w) - s.steht[i]);
    }
  }

  group('Regeln', () {
    FragestreifenSpiel neu() => FragestreifenSpiel(fragestreifenSzene);

    test('zuerst steht auf keinem Streifen das richtige Wort', () {
      for (var i = 0; i < 40; i++) {
        final s = FragestreifenSpiel({...fragestreifenSzene, 'id': 'frage$i'});
        for (var j = 0; j < s.streifen.length; j++) {
          expect(s.wort(j).richtig, isFalse, reason: 'frage$i, Streifen $j');
        }
      }
    });

    test('geantwortet wird mit dem ersten Satz, der passt', () {
      final s = neu();
      stell(s, ['papier', 'katze', 'gefressen']);
      expect(s.antwort, 'Den Speiseplan. Nur die Ecke mit dem Fisch.');
      stell(s, ['womit', 'katze', 'gefressen']);
      expect(s.antwort, 'Das sagt sie keinem.');
      stell(s, ['womit', 'lord', 'gefressen']);
      expect(s.antwort, 'Das hat noch niemand gefragt.');
    });

    test('je mehr stimmt, desto näher; falsche Fragen kosten nichts', () {
      final s = neu();
      stell(s, ['womit', 'katze', 'gefressen']);
      expect(s.stelle(), Frageding.gefragt);
      expect(s.nah, 0);
      stell(s, ['papier', 'crane', 'gefressen']);
      expect(s.stelle(), Frageding.naeher);
      expect(s.nah, 2);
      stell(s, ['papier', 'katze', 'gefressen']);
      expect(s.stelle(), Frageding.weiter);
      expect(s.nah, 1);
      stell(s, ['papier', 'crane', 'geschnitten']);
      expect(s.stelle(), Frageding.richtig);
      expect(s.stelle(), isNull);
      expect(s.zieh(0, 1), isNull);
      expect(s.fertig, isFalse);
      expect(s.schritt(3), Frageding.fertig);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('im Kreis: Hinter dem letzten Wort kommt wieder das erste', () {
      final s = neu(), erst = s.wort(0).id;
      for (var i = 0; i < 4; i++) {
        s.zieh(0, -1);
      }
      expect(s.wort(0).id, erst);
    });

    test('mit Tipps allein kommt man hin', () {
      final s = neu();
      expect(s.tipp(), isNull);
      expect(s.glimmt, 0);
      expect(s.tipp(), Frageding.gezogen);
      expect(s.wort(0).richtig, isTrue);
      for (var i = 0; i < 12 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180)), ('Kleines Handy', Size(360, 640))]) {
    testWidgets('$name: Streifen ziehen und fragen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, fragestreifenSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Fragestreifen)) as dynamic, spiel = zustand.spiel as FragestreifenSpiel, plan = zustand.plan as Frageplan, u = zustand.einheit as double;
      final schirm = Offset.zero & groesse;
      for (var i = 0; i < spiel.streifen.length; i++) {
        final f = plan.fenster(i);
        expect(schirm.contains(f.topLeft * u) && schirm.contains(f.bottomRight * u), isTrue);
        expect(f.height * u, greaterThan(38));
      }

      // Antippen schiebt weiter, links zurück.
      final f = plan.fenster(0), vorher = spiel.steht[0];
      await t.tapAt(f.centerRight.translate(-2, 0) * u);
      await warte(t, 3);
      expect(spiel.steht[0], (vorher + 1) % 4);
      await t.tapAt(f.centerLeft.translate(2, 0) * u);
      await warte(t, 3);
      expect(spiel.steht[0], vorher);

      // Eine falsche Frage bekommt eine Antwort.
      await t.tapAt(plan.knopf * u);
      await warte(t, 3);
      expect(spiel.gefragt, hasLength(1));
      expect(find.text(spiel.antwort), findsOneWidget);

      for (var i = 0; i < spiel.streifen.length; i++) {
        final r = plan.fenster(i);
        for (var n = 0; n < 6 && !spiel.wort(i).richtig; n++) {
          await t.dragFrom(r.centerRight.translate(-4, 0) * u, Offset(-r.width * 0.8 * u, 0));
          await warte(t, 4);
        }
        expect(spiel.wort(i).richtig, isTrue, reason: 'Streifen $i');
      }
      await t.tapAt(plan.knopf * u);
      await warte(t, 3);
      expect(find.text('Die Schlüssel klirren nicht mehr.'), findsOneWidget);
      await warte(t, 60);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('fragestreifen-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: Pfeile ziehen, Eingabe fragt', (t) async {
    await zeigeHandgriff(t, fragestreifenSzene, groesse: const Size(1440, 810));
    final spiel = (t.state(find.byType(Fragestreifen)) as dynamic).spiel as FragestreifenSpiel;
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await warte(t, 2);
    }

    // Der erste Druck zeigt nur, wo man ist.
    await taste(LogicalKeyboardKey.arrowDown);
    for (var i = 0; i < spiel.streifen.length; i++) {
      for (var n = 0; n < 6 && !spiel.wort(i).richtig; n++) {
        await taste(LogicalKeyboardKey.arrowRight);
      }
      expect(spiel.wort(i).richtig, isTrue, reason: 'Streifen $i');
      if (i < spiel.streifen.length - 1) await taste(LogicalKeyboardKey.arrowDown);
    }
    await taste(LogicalKeyboardKey.enter);
    expect(spiel.geschafft, isTrue);
  });
}
