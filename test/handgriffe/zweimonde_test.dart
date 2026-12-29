import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zweimonde.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zweimonde.dart';
import 'package:mordakte/handgriffe/zweimonde_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  MondSpiel neu() => MondSpiel(zweimondeSzene);

  /// Bis alle stehen, bei denen es noch mit einem Mond geht.
  void bisHalbZehn(MondSpiel s) {
    s
      ..stelle('fundus')
      ..drehe()
      ..stelle('foyer')
      ..drehe()
      ..stelle('saal')
      ..drehe()
      ..stelle('unten');
  }

  group('Regeln', () {
    test('richtig heißt: der richtige Ort, und der Bauch zeigt richtig herum', () {
      final s = neu();
      expect(s.links, isFalse, reason: 'Am Anfang sieht er falsch herum, damit man das Drehen lernt.');
      expect(s.stelle('saal'), Monding.falsch);
      expect(s.drehe(), Monding.gedreht);
      expect(s.drehe(), Monding.gedreht);
      expect(s.stelle('fundus'), Monding.seite);
      expect(s.n, 0);
      expect(s.drehe(), Monding.gestellt);
      expect(s.minute, 21 * 60);
      expect(s.stelle('foyer'), Monding.gestellt);
      expect(s.stelle('saal'), Monding.seite);
      expect(s.drehe(), Monding.gestellt);
      expect(s.fehler, 1);
    });

    test('zur selben Zeit an zwei Orten: erst wackelt es, dann sind es zwei', () {
      final s = neu();
      bisHalbZehn(s);
      expect(s.n, 4);
      expect(s.stelle('strasse'), Monding.zugleich);
      expect(s.ort, 'unten');
      expect(s.drehe(), isNull);
      expect(s.stelle('saal'), Monding.falsch);
      expect(s.ort, 'unten');
      expect(s.stelle('strasse'), Monding.doppelt);
      expect(s.zwei, isTrue);
      expect(s.waehle('strasse'), isNull);
      expect(s.waehle('garderobe'), isNull);
      expect(s.waehle('foyer'), Monding.nein);
      expect(s.waehle('saal'), Monding.geschafft);
      expect([for (var i = 0; i < 90; i++) ?s.schritt(0.05)], [Monding.fertig]);
      expect(s.ergebnis.guete, 2);
    });

    test('nur mit Tipps kommt man durch', () {
      final s = neu()..stelle('heizung');
      for (var i = 0; i < 40 && !s.geschafft; i++) {
        s.tipp();
      }
      expect(s.geschafft, isTrue);
      expect(s.fehler, 1);
    });
  });

  for (final groesse in const [Size(390, 844), Size(844, 390), Size(1280, 720)]) {
    testWidgets('Von Hand auf ${groesse.width.toInt()} mal ${groesse.height.toInt()}', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, zweimondeSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(ZweiMonde)) as dynamic, s = z.spiel as MondSpiel, p = z.plan as Mondplan, u = z.einheit as double;
      Offset mitte(Offset fuss) => fuss - Offset(0, p.puppe * 0.5);
      Offset fuss() => s.ort == null ? p.anfang : p.stand(s.ort!);
      Future<void> zieh(String ort) async {
        final von = mitte(fuss()), nach = mitte(p.stand(ort)), g = await t.startGesture(von * u);
        for (var i = 1; i <= 4; i++) {
          await g.moveTo(Offset.lerp(von, nach, i / 4)! * u);
          await warte(t, 1);
        }
        await g.up();
        await warte(t, 24);
      }

      await warte(t, 6);
      expect(find.text('Ein Karton wird zum Theater.'), findsOneWidget);
      await zieh('fundus');
      expect(find.text('Falsch herum.'), findsOneWidget);
      await t.tapAt(mitte(fuss()) * u);
      await warte(t, 10);
      expect(s.n, 1);
      expect(find.text('Unter dem Dach.'), findsOneWidget);
      // Ins Zimmer tippen geht auch.
      await t.tapAt((p.raum['foyer']!.topLeft + const Offset(3, 8)) * u);
      await warte(t, 24);
      expect(s.n, 2);
      await zieh('saal');
      await t.tapAt(mitte(fuss()) * u);
      await warte(t, 10);
      await zieh('unten');
      await t.tapAt(mitte(fuss()) * u);
      await warte(t, 10);
      expect(s.n, 4);

      await zieh('strasse');
      expect(s.klebt, isTrue);
      expect(s.zwei, isFalse);
      expect(find.text('Er ist doch schon unten.'), findsOneWidget);
      await zieh('strasse');
      expect(s.zwei, isTrue);
      await warte(t, 120);
      expect(find.text('Wo war der andere?'), findsOneWidget);
      await t.tapAt(p.raum['saal']!.center * u);
      await warte(t, 90);
      await t.tap(find.byKey(const Key('zweimonde-fertig')));
      await warte(t, 4);
      expect(ergebnis?.geschafft, isTrue);
      expect(ergebnis?.guete, 3);
    });
  }
}
