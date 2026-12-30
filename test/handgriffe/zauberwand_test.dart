import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zauberwand.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zauberwand.dart';
import 'package:mordakte/handgriffe/zauberwand_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void nichts(Zaubersagt _) {}

void main() {
  group('Regeln', () {
    ZauberSpiel neu() => ZauberSpiel(zauberwandSzene);
    int wo(ZauberSpiel s, String id) => s.zeichen.indexWhere((z) => z.id == id);

    test('Das Messer teilt die Zwiebel, in welche Richtung man auch zieht, und erst alle zusammen geben die Zeile', () {
      final s = neu();
      s.ziehe(wo(s, 'messer'), wo(s, 'zwiebel'), nichts);
      expect((s.zeichen[0].bild, s.zeichen[0].bunt, s.zeichen[2].bunt, s.erledigt), ('zwiebel_klein', true, true, 0));
      expect(s.regel!.text, 'Die erste.');
      s.ziehe(wo(s, 'zwiebel2'), wo(s, 'messer'), nichts);
      expect((s.zeichen[1].bild, s.zeichen[2].bild, s.zeilen.first.da), ('zwiebel_klein', 'messer', true));
      expect(s.regel!.text, 'Die zweite.');
      expect(s.fehler, 0);
    });

    test('Was nichts miteinander zu tun hat, bleibt, wie es ist', () {
      final gesagt = <Zaubersagt>[], s = neu();
      s.ziehe(wo(s, 'vogel'), wo(s, 'ofen'), gesagt.add);
      expect((gesagt.single, s.fehler, s.zeichen.any((z) => z.bunt)), (Zaubersagt.nichts, 1, false));
      // Ein Zeichen, zu dem einem nur etwas einfällt, nimmt man beim Antippen nicht in die Hand.
      s.tippe(wo(s, 'vogel'), gesagt.add);
      expect((gesagt.last, s.hand), (Zaubersagt.ansehen, null));
    });

    test('Mehl und Wasser in beliebiger Reihenfolge, dann kneten, backen, nachsehen', () {
      for (final (a, b) in const [('aehre', 'welle'), ('welle', 'aehre')]) {
        final s = neu(), h = wo(s, 'haende'), o = wo(s, 'ofen');
        s
          ..ziehe(wo(s, a), h, nichts)
          ..ziehe(wo(s, b), h, nichts);
        expect((s.zeichen[h].bild, s.zeichen[wo(s, a)].weg, s.zeichen[wo(s, b)].weg), ('haende_beides', true, true));
        s
          ..tippe(h, nichts)
          ..tippe(h, nichts);
        expect((s.zeichen[h].bild, s.zeichen[h].stufe, s.zeilen[2].da), ('haende_beides', 2, false));
        s.tippe(h, nichts);
        expect((s.zeichen[h].bild, s.zeilen[2].da), ('teig', true));
        s.ziehe(h, o, nichts);
        expect((s.zeichen[h].bild, s.zeichen[o].bild), ('haende', 'ofen_brot'));
        expect(s.zeichen[wo(s, 'strich')].bunt, isFalse);
        s.tippe(o, nichts);
        expect((s.zeichen[o].bild, s.zeilen[3].da, s.zeichen[wo(s, 'strich')].bunt), ('ofen_aus', true, true));
      }
    });

    test('Der erste Tipp lässt leuchten, der zweite tut es, und so kommt man durch', () {
      final s = neu()..tipp(nichts);
      expect((s.glimmt, s.zeichen.any((z) => z.bunt)), (true, false));
      s.tipp(nichts);
      expect((s.glimmt, s.zeichen.first.bild), (false, 'zwiebel_klein'));
      for (var i = 0; i < 60 && !s.fertig; i++) {
        s.tipp(nichts);
      }
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, lessThan(3));
    });

    test('Jedes Bild, das eine Regel nennt, gibt es auch', () {
      final s = neu();
      expect([for (final r in s.regeln) if (!Zauberbild.kennt(r.wird)) r.wird], isEmpty);
      expect([for (final z in s.zeichen) if (!Zauberbild.glyphen.containsKey(z.bild)) z.bild], isEmpty);
    });
  });

  group('Szene', () {
    Future<List<HandgriffErgebnis>> auf(WidgetTester t, Size g) async {
      final da = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zauberwandSzene, groesse: g, onFertig: da.add);
      return da;
    }

    dynamic zustand(WidgetTester t) => t.state(find.byType(Zauberwand));
    ZauberSpiel spiel(WidgetTester t) => zustand(t).spiel as ZauberSpiel;
    Zauberplan plan(WidgetTester t) => zustand(t).plan as Zauberplan;

    for (final g in const [Size(390, 844), Size(844, 390), Size(1280, 720), Size(320, 568)]) {
      testWidgets('Ziehen und antippen, ${g.width.toInt()} breit', (t) async {
        final da = await auf(t, g), s = spiel(t), p = plan(t), u = zustand(t).einheit as double;
        // Kein Zeichen steht außerhalb der Wand, und keins liegt auf einem anderen.
        for (final (i, r) in p.orte.indexed) {
          expect(p.wand.inflate(0.5).contains(r.center), isTrue);
          for (final x in p.orte.skip(i + 1)) {
            expect((x.center - r.center).distance, greaterThan(p.zelle * 0.8));
          }
        }
        expect(p.wand.overlaps(p.heft), isFalse);
        await warte(t, 4);
        // Ins Leere gezogen: Es kehrt zurück.
        final leer = await t.startGesture(p.orte[2].center * u);
        await leer.moveTo((p.orte[2].center + const Offset(0, -2)) * u);
        expect(s.hand, 2);
        await leer.moveTo(p.heft.center * u);
        await leer.up();
        expect((s.hand, s.fehler), (null, 0));
        for (var i = 0; i < 30 && !s.fertig; i++) {
          final (_, von, nach) = s.naechstes!;
          if (von == null) {
            await t.tapAt(p.orte[nach].center * u);
          } else if (i.isEven) {
            final f = await t.startGesture(p.orte[von].center * u);
            await f.moveTo((p.orte[von].center + const Offset(0, -2)) * u);
            await f.moveTo((p.orte[nach].center + Offset(0, p.hoch ? 4 : 2)) * u);
            await f.up();
          } else {
            // Erst das eine antippen, dann das andere.
            await t.tapAt(p.orte[von].center * u);
            await warte(t, 1);
            await t.tapAt(p.orte[nach].center * u);
          }
          await warte(t, 2);
        }
        expect((s.fertig, s.fehler), (true, 0));
        await warte(t, 50);
        await t.tap(find.byKey(const Key('zauberwand-fertig')));
        await warte(t, 4);
        expect((da.single.geschafft, da.single.guete), (true, 3));
      });
    }

    testWidgets('Nur mit der Taste E kommt man durch', (t) async {
      await auf(t, const Size(1280, 720));
      final s = spiel(t);
      await warte(t, 4);
      for (var i = 0; i < 200 && !s.fertig; i++) {
        await t.sendKeyEvent(LogicalKeyboardKey.keyE);
        await warte(t, 2);
      }
      expect(s.fertig, isTrue);
    });
  });
}
