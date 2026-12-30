import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/tastenplan.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/tastenplan.dart';
import 'package:mordakte/handgriffe/tastenplan_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

TastenplanSpiel _neu([Map<String, Object?> dazu = const {}]) => TastenplanSpiel({...tastenplanSzene, ...dazu});
Planraum _r(TastenplanSpiel s, String id) => s.raeume.firstWhere((r) => r.id == id);
void _still(Tastending _, {Planraum? raum, Plantaste? taste, String text = ''}) {}

void main() {
  group('Regeln', () {
    test('zwei Oktaven, und jede Taste liegt dort, wo sie auf dem Klavier liegt', () {
      expect(plantasten, hasLength(24));
      expect({for (final t in plantasten) t.note}, {for (var n = 48; n < 72; n++) n});
      final l = [...plantasten]..sort((a, b) => a.platz.compareTo(b.platz));
      expect([for (final t in l) t.note], [for (var n = 48; n < 72; n++) n]);
      expect({for (final t in plantasten) if (t.schwarz) t.note % 12}, {1, 3, 6, 8, 10});
      expect([for (final (i, t) in plantasten.indexed) t.nr == i], everyElement(isTrue));
    });

    test('die Farbe ist die Seite, der Platz sagt, wie weit links', () {
      final s = _neu();
      expect(s.raumVon(plantasten.first).id, 'zimmer');
      expect(s.raumVon(plantasten[weisse - 1]).id, 'winter');
      expect(s.raumVon(plantasten[weisse]).id, 'keller');
      expect(s.raumVon(plantasten.last).id, 'terrasse');
      expect(s.tasteFuer(_r(s, 'zimmer')).note, 48, reason: 'der tiefste Ton im Haus');
      expect(s.tasteFuer(_r(s, 'eingang')).schwarz, isTrue);
      for (final dazu in const <Map<String, Object?>>[{}, {'berg': 'schwarz'}, {'spiegel': true}, {'berg': 'schwarz', 'spiegel': true}]) {
        final s = _neu(dazu);
        for (final r in s.raeume) {
          expect(s.raumVon(s.tasteFuer(r)), r, reason: '$dazu ${r.id}');
          expect(s.tastenFuer(r).every((t) => t.schwarz == (r.berg == s.schwarzIstBerg)), isTrue);
        }
        // Zusammen gehören die Zimmern alle Tasten, und keine zweien.
        expect([for (final r in s.raeume) ...s.tastenFuer(r)], hasLength(24));
      }
      expect(_neu({'spiegel': true}).raumVon(plantasten.first).id, 'winter');
      expect(_neu({'berg': 'schwarz'}).raumVon(plantasten.first).id, 'keller');
    });

    test('zuhören: der Ton kommt immer wieder, bis das Zimmer stimmt', () {
      final s = _neu(), was = <Tastending>[];
      void warte(double sek) {
        for (var i = 0; i < sek * 20; i++) {
          s.schritt(0.05, (w, {raum, taste, text = ''}) => was.add(w));
        }
      }

      warte(6);
      expect(was, [Tastending.ton, Tastending.ton]);
      expect(s.zeige(_r(s, 'keller')), Tastending.nein);
      expect(s.spiele(plantasten.first), isNull, reason: 'die Tasten sind noch nicht dran');
      expect(s.zeige(_r(s, 'zimmer')), Tastending.raum);
      expect((s.stelle, s.irrtum, s.gesucht!.id), (1, 1, 'eingang'));
      expect(s.zeige(_r(s, 'eingang')), Tastending.raum);
      expect(s.zeige(_r(s, 'winter')), Tastending.alle);
      expect(s.phase, Hausphase.spielen);
      expect(s.zeige(_r(s, 'winter')), isNull);
    });

    test('spielen: erst wenn jemand da ist, dann antwortet das Klavier', () {
      final s = _neu({'hoert': ''}), was = <(Tastending, String)>[];
      void warte(double sek) {
        for (var i = 0; i < sek * 20; i++) {
          s.schritt(0.05, (w, {raum, taste, text = ''}) => was.add((w, text)));
        }
      }

      expect(s.phase, Hausphase.spielen);
      expect(s.spiele(plantasten[weisse + 4]), isNull, reason: 'noch ist niemand da');
      for (var i = 0; i < 200 && !s.wartet; i++) {
        warte(0.05);
      }
      expect((s.besucht!.id, was.single.$1), ('kueche', Tastending.da));
      expect(s.spiele(plantasten.first), Tastending.anders);
      expect(s.raeume.first.seitNein, 0);
      // Jede Taste des Zimmers gilt.
      final t = s.tastenFuer(_r(s, 'kueche'));
      expect(t, isNotEmpty);
      expect(s.spiele(t.last), Tastending.taste);
      expect(s.spiele(t.last), isNull, reason: 'nur einmal anschlagen');
      warte(1.2);
      expect(was.last, (Tastending.echo, 'Vierzig Tassen und ein Ton.'));
      expect(s.warDa(_r(s, 'kueche')), isTrue);
    });

    test('wer nie drückt, kommt trotzdem ans Ende', () {
      final s = _neu({'hoert': ''});
      var spaet = 0;
      for (var i = 0; i < 4000 && !s.fertig; i++) {
        s.schritt(0.05, (w, {raum, taste, text = ''}) => spaet += w == Tastending.spaet ? 1 : 0);
      }
      expect((s.fertig, spaet > 2, s.ergebnis.guete < 2), (true, true, true));
    });

    test('ohne Eile wartet das Klavier', () {
      final s = _neu({'hoert': '', 'eile': 0});
      for (var i = 0; i < 2000; i++) {
        s.schritt(0.05, _still);
      }
      expect((s.wartet, s.verpasst), (true, 0));
    });

    test('mit Tipps kommt jeder durch', () {
      final s = _neu();
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        if (i % 40 == 0) s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.verpasst), (true, 0, 0));
    });

    test('auf jedem Schirm trifft man, was man meint', () {
      for (final (frei, g) in const [(Rect.fromLTRB(2, 22, 55, 107), Size(57, 123.5)), (Rect.fromLTRB(2, 11, 121, 45), Size(123.5, 57)), (Rect.fromLTRB(2, 9, 110, 53), Size(112, 63)), (Rect.fromLTRB(2, 13, 95, 60), Size(97, 73))]) {
        final s = _neu(), b = Tastenblatt(frei, g, s);
        for (final r in s.raeume) {
          expect(b.raumBei(b.raeume[r.nr].center), r, reason: '$g ${r.id}');
        }
        for (final t in plantasten) {
          expect(b.tasteBei(b.griff(t)), t, reason: '$g ${t.nr}');
        }
        expect(b.tastatur.bottom, lessThan(g.height * 0.83));
        expect(b.haus.overlaps(b.tastatur), isFalse);
        expect(b.tasteBei(b.haus.center), isNull);
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('Tablet', Size(1024, 768)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, tastenplanSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Tastenplan)) as dynamic, s = z.spiel as TastenplanSpiel, b = z.blatt as Tastenblatt, u = z.einheit as double;
      while (s.phase == Hausphase.hoeren) {
        await warte(t, 12);
        await t.tapAt(b.raeume[s.gesucht!.nr].center * u);
        await warte(t, 2);
      }
      for (var i = 0; i < 600 && !s.fertig; i++) {
        if (s.wartet) await t.tapAt(b.griff(s.tasteFuer(s.gesucht!)) * u);
        await warte(t, 1);
      }
      expect((s.fertig, s.irrtum, s.verpasst), (true, 0, 0));
      await warte(t, 3);
      await t.tap(find.byKey(const Key('tastenplan-fertig')));
      await warte(t, 4);
      expect((ergebnis!.geschafft, ergebnis!.guete), (true, 3));
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, tastenplanSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Tastenplan)) as dynamic, s = z.spiel as TastenplanSpiel, b = z.blatt as Tastenblatt;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        for (var i = 0; i < 120; i++) {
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

    // Der erste Druck zeigt nur, wo man ist.
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect((z.zeigerSichtbar, s.irrtum), (true, 0));
    for (var i = 0; i < 400 && !s.fertig; i++) {
      if (s.phase == Hausphase.hoeren) {
        await hin(b.raeume[s.gesucht!.nr].center);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      } else if (s.wartet) {
        await hin(b.griff(s.tasteFuer(s.gesucht!)));
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      }
      await warte(t, 2);
    }
    expect((s.fertig, s.irrtum, s.verpasst), (true, 0, 0));
  });
}
