import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/steckdosen.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/steckdosen.dart';
import 'package:mordakte/handgriffe/steckdosen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  SteckdosenSpiel neu() => SteckdosenSpiel(steckdosenSzene);
  List<Steckding> laufe(SteckdosenSpiel s, double sekunden) => [for (var t = 0.0; t < sekunden; t += 0.05) ?s.schritt(0.05)];
  const kaffee = 1, handy = 2, verstaerker = 3, kette = 4;

  group('Regeln', () {
    test('was fest steckt, bleibt; jede Dose nimmt nur einen Stecker', () {
      final s = neu();
      expect(s.dosen, [0, null, null, null]);
      expect(s.loesung, {kaffee, verstaerker});
      expect(s.ziehe(0), isNull);
      expect(s.stecke(kaffee, 0), isNull);
      expect(s.stecke(kaffee, 2), Steckding.steckt);
      expect(s.stecke(kaffee), isNull, reason: 'Er steckt schon.');
      expect(s.stecke(handy, 2), isNull);
      expect(s.stecke(handy), Steckding.steckt);
      expect(s.dosen, [0, handy, kaffee, null]);
      expect(s.last, 3220);
      expect(s.ziehe(kaffee), Steckding.gezogen);
      expect(s.last, 1820);
    });

    test('zwei, die sich vertragen: Es bleibt hell, und das wird einmal gesagt', () {
      final s = neu()
        ..stecke(kaffee)
        ..stecke(kette);
      expect(laufe(s, 6), [Steckding.hell]);
      s
        ..ziehe(kette)
        ..stecke(kette);
      expect(laufe(s, 6), isEmpty);
      expect(s.dunkel, isNull);
    });

    test('alle drei hineinstecken macht dunkel, gilt aber nicht', () {
      final s = neu()
        ..stecke(kaffee)
        ..stecke(handy)
        ..stecke(verstaerker);
      expect(laufe(s, 2), [Steckding.zuviel]);
      expect(s.stecke(kette), isNull);
      expect(laufe(s, SteckdosenSpiel.wartet), [Steckding.wieder]);
      expect(s.dosen, [0, null, null, null]);
      expect(s.fehler, 1);
      s
        ..stecke(verstaerker)
        ..stecke(kaffee);
      expect(laufe(s, 2), [Steckding.knall]);
      expect(s.geschafft, isTrue);
      expect(s.fertig, isFalse);
      expect(laufe(s, SteckdosenSpiel.stille + 0.1), [Steckding.fertig]);
      expect(s.ergebnis.guete, 2);
    });

    test('allein mit Tipps kommt man ans Ziel, auch wenn das Falsche steckt', () {
      final s = neu()
        ..stecke(handy)
        ..stecke(kette);
      for (var i = 0; !s.geschafft && i < 20; i++) {
        s.tipp();
        laufe(s, 0.5);
      }
      laufe(s, 3);
      expect(s.geschafft, isTrue);
    });
  });

  testWidgets('Das Kabel hängt, folgt der Hand und schwingt aus', (t) async {
    final k = Kabel(const Offset(10, 10), 12);
    for (var i = 0; i < 200; i++) {
      k.schritt(0.016, const Offset(10, 10), null, 12);
    }
    expect((k.ende - const Offset(10, 22)).distance, lessThan(1.5));
    expect(k.winkel.abs(), lessThan(0.05));
    for (var i = 0; i < 60; i++) {
      k.schritt(0.016, const Offset(10, 10), const Offset(50, 40), 12);
    }
    expect(k.ende, const Offset(50, 40));
    expect(k.weg.getBounds().bottom, lessThan(60));
    for (var i = 0; i < 600; i++) {
      k.schritt(0.016, const Offset(10, 10), null, 12);
    }
    expect((k.ende - const Offset(10, 22)).distance, lessThan(2));
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('Tablet', Size(810, 1080)), ('PC', Size(1366, 768))]) {
    testWidgets('$name: ziehen, antippen, herausziehen, bis es knallt', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, steckdosenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Steckdosen)) as dynamic, s = z.spiel as SteckdosenSpiel, p = z.plan as Steckplan, u = z.einheit as double;
      Offset stecker(int i) => p.anfang[i] + Offset(0, p.haengt(i) + 4);
      for (var i = 1; i < s.geraete.length; i++) {
        expect((Offset.zero & p.g).contains(stecker(i)), isTrue, reason: '$i');
        for (var j = 1; j < i; j++) {
          expect((stecker(i) - stecker(j)).distance, greaterThan(5), reason: '$i und $j');
        }
      }
      // Auf das Gerät tippen steckt seinen Stecker ein.
      await t.tapAt(p.ort[handy].center * u);
      await warte(t, 3);
      expect(s.steckt(handy), isTrue);
      expect(find.text('Drei Prozent.'), findsOneWidget);
      // Einen Stecker in die dritte Dose ziehen.
      final g = await t.startGesture(stecker(kaffee) * u);
      await g.moveTo((p.dose(2) - const Offset(2, 3)) * u);
      await warte(t, 2);
      await g.up();
      await warte(t, 3);
      expect(s.dosen[2], kaffee);
      // Den falschen wieder herausziehen und fallen lassen.
      final raus = s.dosen.indexOf(handy), h = await t.startGesture(p.dose(raus) * u);
      await h.moveBy(Offset(0, -6 * u));
      await h.moveBy(Offset(0, -4 * u));
      await warte(t, 1);
      expect(s.steckt(handy), isFalse);
      await h.moveTo(p.anfang[handy] * u);
      await h.up();
      await warte(t, 10);
      expect(s.steckt(handy), isFalse);
      expect(s.geschafft, isFalse);
      await t.dragFrom(stecker(verstaerker) * u, (p.dose(raus) - const Offset(0, 5) - stecker(verstaerker)) * u);
      await warte(t, 100);
      expect(s.geschafft, isTrue);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('steckdosen-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }
}
