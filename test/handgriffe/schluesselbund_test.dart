import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schluesselbund.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/schluesselbund.dart';
import 'package:mordakte/handgriffe/schluesselbund_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Dreht in [x], bis es offen ist oder klemmt, und wartet, bis wieder Ruhe ist.
List<Bunddings> _dreh(SchluesselbundSpiel s, Schloss x, [double w = 0.2]) {
  final danach = <Bunddings>[];
  void hoere(Bunddings d, Schloss _) => d == Bunddings.rastet ? null : danach.add(d);
  for (var i = 0; i < 80 && x.drin != null && !x.offen && x.seitKlemmt > 90; i++) {
    s.drehe(x, w, hoere);
  }
  for (var i = 0; i < 40; i++) {
    s.schritt(0.05, hoere);
  }
  return danach;
}

void main() {
  group('Regeln', () {
    test('jeder falsche Schlüssel sagt, warum', () {
      final s = SchluesselbundSpiel(schluesselbundSzene);
      final [tor, tuer, vitrine, kasten] = s.schloesser;
      final [brezel, herz, winzig, hand, gelb, blank, flach, krone, zierlich] = s.schluessel;
      expect([for (final x in s.schloesser) s.richtiger(x)], [hand, blank, zierlich, winzig]);
      expect(SchluesselbundSpiel.probe(gelb, vitrine), Bunddings.stift);
      expect(SchluesselbundSpiel.probe(brezel, vitrine), Bunddings.klemmt);
      expect(SchluesselbundSpiel.probe(krone, vitrine), Bunddings.stift);
      expect(SchluesselbundSpiel.probe(gelb, tor), Bunddings.zuDuenn);
      expect(SchluesselbundSpiel.probe(herz, tuer), Bunddings.klemmt);
      expect(SchluesselbundSpiel.probe(winzig, tor), Bunddings.rund);
      expect(SchluesselbundSpiel.probe(hand, kasten), Bunddings.schlitz);
      expect(SchluesselbundSpiel.probe(flach, kasten), Bunddings.klemmt);
      expect(s.stecke(gelb, vitrine), Bunddings.stift);
      expect((s.irrtum, gelb.steckt), (1, null));
    });

    test('der falsche klemmt und geht zurück, der richtige dreht sich herum', () {
      final s = SchluesselbundSpiel(schluesselbundSzene), tor = s.schloesser[0], krone = s.schluessel[7], hand = s.schluessel[3];
      expect(s.stecke(krone, tor), Bunddings.steckt);
      expect(_dreh(s, tor), [Bunddings.klemmt, Bunddings.zurueck]);
      expect((krone.steckt, tor.drin, s.irrtum), (null, null, 1));
      // Wer es sich anders überlegt, tauscht einfach.
      s.stecke(krone, tor);
      expect(s.stecke(hand, tor), Bunddings.steckt);
      expect((krone.steckt, hand.steckt), (null, tor));
      expect(_dreh(s, tor, -0.2).toSet(), {Bunddings.falschherum});
      expect(_dreh(s, tor), [Bunddings.offen]);
      expect(s.stecke(krone, tor), isNull);
      for (final x in s.schloesser.skip(1)) {
        s.stecke(s.richtiger(x)!, x);
        expect(_dreh(s, x).first, Bunddings.offen);
      }
      expect((s.geschafft, s.fertig, s.ergebnis.guete), (true, true, 2));
    });

    test('nur mit Tipps', () {
      final s = SchluesselbundSpiel(schluesselbundSzene);
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        s
          ..tipp()
          ..schritt(0.05, (_, _) {});
      }
      expect((s.fertig, s.irrtum), (true, 0));
    });

    test('alles hat Platz', () {
      for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(63, 112), Size(84, 84)]) {
        for (var m = 1; m <= 4; m++) {
          final s = SchluesselbundSpiel({...schluesselbundSzene, 'schloesser': (schluesselbundSzene['schloesser']! as List).take(m).toList()}), p = Bundplan(Rect.fromLTRB(2, g.height > g.width * 0.9 ? 22 : 9, g.width - 2, g.height - 2), g, s), grund = '$g $m';
          expect(p.stufe, greaterThan(0.65), reason: grund);
          for (final x in s.schloesser) {
            final z = p.zellen[x.nr], o = p.loecher[x.nr];
            expect(z.overlaps(p.bund), isFalse, reason: grund);
            expect(Rect.fromCircle(center: o, radius: p.radius(x)).overlaps(p.schilder[x.nr].deflate(0.3)), isFalse, reason: grund);
            expect(z.inflate(0.5).contains(o - Offset(0, p.radius(x))) && z.inflate(0.5).contains(o + Offset(0, p.radius(x))), isTrue, reason: '$grund ${x.name}');
          }
          for (final k in s.schluessel) {
            final o = p.haken[k.nr];
            expect(o.dx > p.bund.left + 1.5 && o.dx + Bundplan.stiel + k.bart.length * p.stufe < p.bund.right + 1, isTrue, reason: '$grund ${k.nr}');
            expect(p.abstand(k, o + Offset(0, p.lang(k) * 0.5)), lessThan(1), reason: grund);
          }
        }
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, schluesselbundSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Schluesselbund)) as dynamic, s = z.spiel as SchluesselbundSpiel, p = z.plan as Bundplan, u = z.einheit as double;
      await t.tapAt(p.zellen[0].center * u);
      await warte(t, 2);
      expect(find.text('Das alte Tor.'), findsOneWidget);
      for (final x in s.schloesser) {
        final k = s.richtiger(x)!, von = p.haken[k.nr] + Offset(0, p.lang(k) * 0.55);
        // Die einen zieht man hinüber, die anderen tippt man an.
        if (x.nr.isEven) {
          final f = await t.startGesture(von * u), hin = p.loecher[x.nr] + const Offset(0, 7);
          for (var i = 1; i <= 8; i++) {
            await f.moveTo(Offset.lerp(von, hin, i / 8)! * u);
            await warte(t, 1);
          }
          expect(find.text(k.text), findsOneWidget);
          await f.up();
        } else {
          await t.tapAt(von * u);
          await warte(t, 2);
          await t.tapAt(p.loecher[x.nr] * u);
        }
        await warte(t, 3);
        expect(x.drin, k, reason: x.name);
        if (x.nr == 1) {
          for (var i = 0; i < 6 && !x.offen; i++) {
            await t.tapAt(p.loecher[x.nr] * u);
            await warte(t, 2);
          }
        } else {
          final m = p.loecher[x.nr], f = await t.startGesture((m + const Offset(4, 0)) * u);
          for (var i = 1; i <= 80 && !x.offen; i++) {
            await f.moveTo((m + Offset.fromDirection(i * 0.25, 4)) * u);
            await t.pump(const Duration(milliseconds: 16));
          }
          await f.up();
        }
        expect(x.offen, isTrue, reason: x.name);
        await warte(t, 10);
      }
      await warte(t, 40);
      expect((s.fertig, s.irrtum), (true, 0));
      await t.tap(find.byKey(const Key('schluesselbund-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, schluesselbundSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Schluesselbund)) as dynamic, s = z.spiel as SchluesselbundSpiel, p = z.plan as Bundplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        for (var i = 0; i < 80; i++) {
          final d = wert(ziel) - wert(z.zeiger as Offset);
          if (d.abs() < 1) break;
          final k = d < 0 ? minus : plus;
          await t.sendKeyDownEvent(k);
          await t.pump(Duration(milliseconds: d.abs() > 6 ? 50 : 16));
          await t.sendKeyUpEvent(k);
          await t.pump(const Duration(milliseconds: 16));
        }
      }
    }

    Future<void> druck() async {
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 2);
    }

    await druck();
    expect(z.zeigerSichtbar, isTrue);
    // Der erste Druck hat den ersten Schlüssel gewählt. Jetzt den richtigen.
    final k = s.schluessel[3];
    await hin(p.haken[k.nr] + Offset(0, p.lang(k) * 0.8));
    await druck();
    await hin(p.loecher[0]);
    await druck();
    expect(s.schloesser[0].drin, k);
    for (var i = 0; i < 8 && !s.schloesser[0].offen; i++) {
      await druck();
    }
    expect(s.schloesser[0].offen, isTrue);
  });
}
