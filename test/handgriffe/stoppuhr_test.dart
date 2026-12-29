import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/stoppuhr.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/stoppuhr.dart';
import 'package:mordakte/handgriffe/stoppuhr_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  final gehoert = <Stoppding>[];
  StoppuhrSpiel neu() {
    gehoert.clear();
    return StoppuhrSpiel(stoppuhrSzene);
  }

  /// Wartet, bis es [wann] Sekunden nach der vollen Viertelstunde ist, und sagt, was unterwegs geschlagen hat.
  List<String> bis(StoppuhrSpiel s, double wann) {
    final aus = <String>[], ziel = StoppuhrSpiel.vorlauf + wann;
    if (s.t >= ziel) {
      for (final r = s.runde; s.runde == r;) {
        aus.addAll([for (final w in s.schritt(0.02, gehoert.add)) w.id]);
      }
    }
    while (s.t < ziel) {
      aus.addAll([for (final w in s.schritt(0.02, gehoert.add)) w.id]);
    }
    return aus;
  }

  group('Regeln', () {
    test('jede Viertelstunde schlägt alles einmal, zu seiner Zeit', () {
      final s = neu();
      expect(bis(s, 4.9), ['kirche', 'telefon']);
      expect(bis(s, 5.1), ['kuckuck', 'mond', 'standuhr', 'radio']);
      expect(bis(s, 0.1), ['kirche', 'telefon']);
      expect(s.runde, 1);
      expect(gehoert, isEmpty);
    });

    test('nur im richtigen Augenblick, und über Umwege zählt es auch', () {
      final s = neu();
      expect(s.druecke('kirche'), Stoppding.daneben);
      bis(s, 5.2);
      expect(s.druecke('kuckuck'), Stoppding.los);
      expect(s.druecke('kuckuck'), isNull);
      expect(s.druecke('radio'), Stoppding.gestoppt);
      expect(s.bekannt.keys, ['kirche'], reason: 'Beide gleich spät, aber wie spät, weiß man noch nicht.');
      bis(s, 0.1);
      expect(gehoert, isEmpty);
      expect(s.druecke('kirche'), Stoppding.los);
      bis(s, 5.4);
      expect(s.druecke('radio'), Stoppding.gestoppt);
      expect(s.steht, 5);
      expect(s.bekannt, {'kirche': 0, 'radio': 5, 'kuckuck': 5});
      expect(s.druecke('mond'), Stoppding.gestoppt);
      expect(s.druecke('standuhr'), Stoppding.gestoppt);
      bis(s, 0.3);
      expect(s.druecke('telefon'), Stoppding.los);
      expect(s.druecke('kirche'), Stoppding.alle);
      expect(s.bekannt['telefon'], 0);
      expect(s.phase, Stoppphase.frage);
      expect(s.druecke('mond'), Stoppding.selbst);
      expect(s.druecke('kirche'), Stoppding.nein);
      expect(s.druecke('radio'), Stoppding.ja);
      bis(s, 5);
      expect(gehoert, [Stoppding.fertig]);
      expect(s.ergebnis.guete, 2);
    });

    test('wer das Stoppen vergisst, fängt von vorn an', () {
      final s = neu();
      bis(s, 0.1);
      s.druecke('telefon');
      expect(s.laeuft, 'telefon');
      bis(s, 0.1);
      expect(gehoert, [Stoppding.vergessen]);
      expect(s.laeuft, isNull);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu();
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 0);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, stoppuhrSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Stoppuhr)) as dynamic, s = z.spiel as StoppuhrSpiel, p = z.plan as Wandplan, u = z.einheit as double;
      expect(find.text('Drück, wenn es schlägt.'), findsOneWidget);
      expect(p.kleine.length, greaterThan(14));
      // Nichts Antippbares liegt auf etwas anderem oder ragt aus dem Bild.
      for (final MapEntry(key: a, value: r) in p.ort.entries) {
        expect((Offset.zero & p.g).inflate(0.01).contains(r.topLeft) && (Offset.zero & p.g).inflate(0.01).contains(r.bottomRight), isTrue, reason: a);
        for (final MapEntry(key: b, value: q) in p.ort.entries) {
          if (a != b) expect(r.overlaps(q), isFalse, reason: '$a und $b');
        }
      }
      Future<void> tippe(String id) async {
        final w = s.werk(id);
        for (var i = 0; i < 400 && (s.t < StoppuhrSpiel.vorlauf + w.nach + 0.05 || s.t > StoppuhrSpiel.vorlauf + w.nach + 0.9); i++) {
          await warte(t, 1);
        }
        await t.tapAt(p.ort[w.art]!.center * u);
        await warte(t, 1);
      }

      await tippe('kirche');
      expect(s.laeuft, 'kirche');
      await tippe('telefon');
      expect(find.text('Pünktlich.'), findsOneWidget);
      for (final id in const ['kuckuck', 'mond', 'standuhr', 'radio']) {
        await tippe(id);
      }
      expect(s.phase, Stoppphase.frage);
      for (var i = 0; i < 200 && find.text('Nach wem gehen sie?').evaluate().isEmpty; i++) {
        await warte(t, 2);
      }
      expect(find.text('Nach wem gehen sie?'), findsOneWidget);
      await tippe('kirche');
      expect(find.text('Dann wären sie pünktlich.'), findsOneWidget);
      await tippe('radio');
      expect(s.geschafft, isTrue);
      await warte(t, 80);
      await t.tap(find.byKey(const Key('stoppuhr-fertig')));
      await warte(t, 2);
      expect(ergebnis?.geschafft, isTrue);
    });
  }
}
