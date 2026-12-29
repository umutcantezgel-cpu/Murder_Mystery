import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/krapfen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/krapfen.dart';
import 'package:mordakte/handgriffe/krapfen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  KrapfenSpiel neu() => KrapfenSpiel(krapfenSzene);
  List<Krapfending> laufe(KrapfenSpiel s, double sekunden) => [for (var t = 0.0; t < sekunden; t += 0.05) ?s.schritt(0.05)];
  List<Krapfending?> iss(KrapfenSpiel s, int i) => [s.nimm(i), s.beiss(), s.beiss(), s.beiss()];

  group('Regeln', () {
    test('drei Bisse, dann ist er weg; angebissen bleibt er liegen', () {
      final s = neu();
      expect(s.beiss(), isNull);
      expect(s.nimm(0), Krapfending.vor);
      expect(s.leg(), Krapfending.zurueck);
      expect(s.nimm(1), Krapfending.vor);
      expect(s.nimm(0), Krapfending.vor, reason: 'Was noch heil ist, darf man tauschen.');
      expect(s.beiss(), Krapfending.gebissen);
      expect(s.nimm(1), isNull);
      expect(s.leg(), isNull);
      expect(s.beiss(), Krapfending.gebissen);
      expect(s.beiss(), Krapfending.gegessen);
      expect(s.weg(0), isTrue);
      expect(s.nimm(0), isNull);
      expect(s.gegessen, 1);
    });

    test('alle bis auf den einen', () {
      final s = neu();
      iss(s, 3);
      iss(s, 0);
      expect(iss(s, 1).last, Krapfending.uebrig);
      expect(s.geschafft, isTrue);
      expect(s.nimm(2), isNull);
      expect(laufe(s, 4), [Krapfending.fertig]);
      expect(s.ergebnis.guete, 3);
    });

    test('Senf: erst brennt es, dann kommt ein neues Blech', () {
      final s = neu();
      iss(s, 0);
      s.nimm(s.senf);
      expect(s.heikel, isTrue);
      expect(s.beiss(), Krapfending.senf);
      expect(s.nimm(1), isNull);
      expect(s.heikel, isFalse);
      expect(laufe(s, 5), [Krapfending.neu]);
      expect(s.gegessen, 0);
      expect(s.vorn, isNull);
      expect(s.fehler, 1);
    });

    test('nur mit Tipps kommt man durch, ohne einmal in den Senf zu beißen', () {
      final s = neu()..nimm(2);
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 0);
      expect(s.ergebnis.guete, 2);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, krapfenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(KrapfenEssen)) as dynamic, s = z.spiel as KrapfenSpiel, p = z.plan as Krapfenplan, u = z.einheit as double;
      await warte(t, 6);
      expect(find.text('Er liegt nicht am Rand.'), findsOneWidget);

      // Ziehen: In der Hand merkt man es dem Gesicht an. Zurück aufs Blech geht auch.
      final g = await t.startGesture(p.platz(s.senf) * u);
      await g.moveTo((p.platz(s.senf) + const Offset(0, 4)) * u);
      await warte(t, 6);
      expect(s.heikel, isTrue);
      await g.moveTo(p.platz(s.senf) * u);
      await warte(t, 10);
      await g.moveTo((p.platz(s.senf) + const Offset(1, 0)) * u);
      await g.up();
      await warte(t, 6);

      for (var i = 0; i < s.reihe.length; i++) {
        if (i == s.senf) continue;
        if (i == 1) {
          final zug = await t.startGesture(p.platz(i) * u);
          await zug.moveTo((p.platz(i) + const Offset(0, 5)) * u);
          await warte(t, 3);
          await zug.moveTo(p.serviette * u);
          await zug.up();
        } else {
          await t.tapAt(p.platz(i) * u);
        }
        await warte(t, 8);
        expect(s.vorn, i);
        for (var n = 0; n < KrapfenSpiel.ganz; n++) {
          await t.tapAt(p.serviette * u);
          await warte(t, 4);
        }
        expect(s.weg(i), isTrue, reason: s.reihe[i].id);
        if (i == 0) {
          expect(find.text('Zucker bis an die Ohren.'), findsOneWidget);
          // Wer jemanden antippt, hört die Hinweise noch einmal.
          await t.tapAt(Offset(p.wer, p.tisch - 8) * u);
          await warte(t, 4);
          expect(find.text('Er liegt nicht am Rand.'), findsOneWidget);
        }
      }
      expect(s.geschafft, isTrue);
      await warte(t, 60);
      await t.tap(find.byKey(const Key('krapfen-fertig')));
      await warte(t, 4);
      expect(ergebnis?.geschafft, isTrue);
      expect(ergebnis?.guete, 3);
    });
  }
}
