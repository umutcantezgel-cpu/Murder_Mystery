import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/laufweg.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/laufweg.dart';
import 'package:mordakte/handgriffe/laufweg_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  const kueche = [(1, 0), (1, 1), (2, 1), (2, 2), (2, 1), (1, 1), (1, 0)], richtig = [(3, 0), (3, 1), (2, 1), (2, 2), (2, 3), (1, 3), (1, 4), (2, 4)];
  List<Laufklang?> geh(LaufwegSpiel s, List<Feld> weg) => [s.beginne(s.tuer(weg.first)!), for (final f in weg.skip(1)) s.geh(f)];

  group('Regeln', () {
    test('jeder Boden klingt anders, und Stille am Rand hört keiner', () {
      final s = LaufwegSpiel(laufwegSzene);
      expect([for (final t in s.tueren) (t.nr, t.name, t.feld)], [(1, 'Küche', (1, 0)), (2, 'Salon', (3, 0)), (3, 'Garten', (2, 4))]);
      expect(s.klangAuf((3, 2)), 'd');
      expect(s.klangAuf((1, 0)), '.', reason: 'Auf der Fußmatte hört man nichts.');
      expect(s.frei((4, 2)), isFalse, reason: 'Da steht ein Tisch.');
      expect(LaufwegSpiel.hoerbar('..pp.t|tp.'), 'pp.t|tp');
      expect(LaufwegSpiel.schritte('pp.t|tp'), 5);
    });

    test('erst zum Kreidekreis, dann hinaus', () {
      final s = LaufwegSpiel(laufwegSzene);
      expect(s.geh((2, 1)), isNull, reason: 'Ohne Tür kein Weg.');
      s.beginne(s.tueren[1]);
      expect(s.geh((3, 2)), isNull, reason: 'Nur ein Feld weit.');
      expect(s.geh((3, 1)), Laufklang.schritt);
      expect(s.geh((3, 0)), Laufklang.zurueck);
      expect(s.klang, '');
      expect(s.geh((3, 1)), Laufklang.schritt);
      expect(s.geh((3, 2)), Laufklang.schritt);
      expect(s.klang, 'pd');
      expect(s.geh((4, 2)), Laufklang.imweg);
      expect(s.geh((3, 1)), Laufklang.zurueck);
      expect(s.geh((2, 1)), Laufklang.schritt);
      expect(s.geh((2, 0)), Laufklang.schritt);
      expect(s.geh((1, 0)), Laufklang.erstziel);
      expect(s.fehler, 0);
    });

    test('es passt erst, wenn die andere Tür ausgeschlossen ist', () {
      final s = LaufwegSpiel(laufwegSzene);
      expect(geh(s, richtig).last, Laufklang.passt);
      expect(s.klang, 'ppp|ptt..');
      expect(s.offen!.nr, 1);
      expect(s.geschafft, isFalse);
      expect(geh(s, kueche).last, Laufklang.richtig);
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 3, reason: 'Ausschließen ist kein Fehler.');
      // Umgekehrt geht es genauso.
      final t = LaufwegSpiel(laufwegSzene);
      expect(geh(t, kueche).last, Laufklang.falsch);
      expect(t.verklungen, isTrue);
      expect(t.fehler, 0);
      expect(geh(t, richtig).last, Laufklang.richtig);
      final u = LaufwegSpiel(laufwegSzene);
      expect(geh(u, const [(3, 0), (3, 1), (3, 2), (2, 2), (2, 1), (2, 0), (3, 0)]).last, Laufklang.falsch);
      expect(u.fehler, 1);
    });

    test('der Finger darf schneller sein als der Schuh', () {
      final s = LaufwegSpiel(laufwegSzene)..beginne(LaufwegSpiel(laufwegSzene).tueren[1]);
      expect(s.naechstes((1, 3)), (3, 1));
      s.geh((3, 1));
      expect(s.naechstes((0, 1)), (2, 1));
      expect(s.naechstes((3, 1)), isNull);
      s.geh((3, 2));
      expect(s.naechstes((4, 2)), (4, 2), reason: 'Der Tisch steht da, das soll man merken.');
    });

    test('nur mit Tipps geht es auch', () {
      final s = LaufwegSpiel(laufwegSzene);
      expect(s.winkt, isEmpty);
      s.tipp();
      expect([for (final t in s.winkt) t.nr], [2]);
      s.tipp();
      expect([for (final t in s.winkt) t.nr], [2, 3]);
      s.tipp();
      expect(s.geht, isTrue);
      final gehoert = <Laufklang>[];
      for (var i = 0; i < 200 && s.offen == null; i++) {
        s.schritt(0.05, gehoert.add);
      }
      expect(gehoert.last, Laufklang.passt);
      s.tipp();
      expect([for (final t in s.winkt) t.nr], [1]);
      s.tipp();
      for (var i = 0; i < 300 && !s.fertig; i++) {
        s.schritt(0.05, gehoert.add);
      }
      expect(gehoert.sublist(gehoert.length - 2), [Laufklang.richtig, Laufklang.fertig]);
      expect(s.ergebnis.guete, 2);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, laufwegSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Laufweg)) as dynamic, s = z.spiel as LaufwegSpiel, p = z.plan as Laufplan, u = z.einheit as double;
      expect(p.feld * u, greaterThan(34), reason: 'Ein Feld ist groß genug für einen Finger.');
      expect(p.eigen.overlaps(p.boden) || p.gehoert.overlaps(p.eigen), isFalse);
      for (final tuer in s.tueren) {
        final r = p.tuerschild(tuer);
        expect(r.overlaps(p.boden) || r.overlaps(p.eigen) || r.left < 0 || r.right > p.g.width || r.bottom > p.g.height, isFalse, reason: '${tuer.name} hängt frei. $r');
        expect(p.tuerBei(r.center), tuer);
      }
      // Ohne Tür sagt es, wo man anfängt.
      await t.tapAt(p.mitte((0, 2)) * u);
      await warte(t, 2);
      expect(s.unterwegs, isFalse);
      // Der ganze Weg in einem Zug, viel schneller als der Schuh.
      final f = await t.startGesture(p.tuerschild(s.tueren[1]).center * u);
      await warte(t, 4);
      expect(s.hier, (3, 0));
      for (final x in richtig.skip(1).take(3)) {
        await f.moveTo(p.mitte(x) * u);
        await warte(t, 5);
      }
      await warte(t, 14);
      expect(s.amZiel, isTrue);
      for (final x in richtig.skip(4)) {
        await f.moveTo(p.mitte(x) * u);
        await warte(t, 5);
      }
      await f.up();
      await warte(t, 4);
      expect(s.offen?.nr, 1);
      expect(find.textContaining('Und aus der Küche?'), findsOneWidget);
      // Aus der Küche nur getippt: Der Schuh geht die Felder allein.
      await t.tapAt(p.mitte((1, 0)) * u);
      await warte(t, 4);
      await t.tapAt(p.mitte((1, 1)) * u);
      await warte(t, 5);
      await t.tapAt(p.mitte((2, 2)) * u);
      await warte(t, 24);
      expect(s.klang, 'spp|p');
      await t.tapAt(p.mitte((2, 1)) * u);
      await warte(t, 5);
      await t.tapAt(p.mitte((1, 1)) * u);
      await warte(t, 5);
      await t.tapAt(p.tuerschild(s.tueren[0]).center * u);
      await warte(t, 6);
      expect(find.text('Aus der Küche klingt es nach Fliesen.'), findsOneWidget);
      expect(s.geschafft, isTrue);
      await warte(t, 50);
      await t.tap(find.byKey(const Key('laufweg-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('beide Streifen lassen sich anhören', (t) async {
    await zeigeHandgriff(t, laufwegSzene, onFertig: (_) {});
    final z = t.state(find.byType(Laufweg)) as dynamic, s = z.spiel as LaufwegSpiel, p = z.plan as Laufplan, u = z.einheit as double;
    await t.tapAt(p.knopf(p.gehoert).center * u);
    await warte(t, 90);
    expect(s.unterwegs, isFalse);
    geh(s, kueche);
    await warte(t, 2);
    await t.tapAt(p.knopf(p.eigen).center * u);
    await warte(t, 90);
    expect(s.verklungen, isTrue);
  });

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, laufwegSzene, onFertig: (_) {});
    final z = t.state(find.byType(Laufweg)) as dynamic, s = z.spiel as LaufwegSpiel, p = z.plan as Laufplan;
    Future<void> hin(Offset ziel) async {
      for (final (l, r, wert) in [(LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx), (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy)]) {
        final k = wert(ziel) > wert(z.zeiger as Offset) ? r : l;
        await t.sendKeyDownEvent(k);
        for (var i = 0; i < 90 && (wert(ziel) - wert(z.zeiger as Offset)) * (k == r ? 1 : -1) > 0; i++) {
          await t.pump(const Duration(milliseconds: 20));
        }
        await t.sendKeyUpEvent(k);
      }
      await t.pump();
    }

    for (final f in richtig) {
      await hin(p.mitte(f));
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, f == (2, 2) ? 14 : 6);
    }
    expect(s.passt?.$2.nr, 3);
  });
}
