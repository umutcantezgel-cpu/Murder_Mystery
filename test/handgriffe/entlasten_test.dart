import 'package:flutter/material.dart' show Key;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/entlasten.dart';
import 'package:mordakte/handgriffe/entlasten.dart';
import 'package:mordakte/handgriffe/entlasten_spiel.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

EntlastenSpiel _neu([Map<String, Object?> dazu = const {}]) => EntlastenSpiel({...entlastenSzene, ...dazu});
void _still(Wiegeding _, {Verdachtslast? last, Entlastung? mit}) {}
Entlastung _nett(EntlastenSpiel s) => s.gegen.firstWhere((g) => g.nett);

void main() {
  group('Regeln', () {
    test('mit jedem Verdacht weniger kommt jemand ein Stück herunter', () {
      final s = _neu();
      expect((s.phase, s.winkel, s.uebrig), (Wiegephase.wiegen, 1.0, 4));
      var hoch = s.winkel;
      for (final l in s.lasten) {
        final was = s.lege(s.passend(l)!, l);
        expect(was, l == s.lasten.last ? Wiegeding.alle : Wiegeding.leicht);
        for (var i = 0; i < 120; i++) {
          s.schritt(0.05, _still);
        }
        expect(s.winkel, lessThan(hoch - 0.3), reason: l.id);
        hoch = s.winkel;
      }
      expect((s.phase, s.irrtum), (Wiegephase.streichen, 0));
      expect(s.winkel, closeTo(-1, 0.05), reason: 'mit beiden Füßen auf dem Tisch');
    });

    test('was nicht passt, wackelt nur', () {
      final s = _neu(), l = s.lasten.first, g = s.passend(s.lasten[1])!;
      expect(s.lege(g, l), Wiegeding.falsch);
      expect((s.uebrig, s.irrtum, g.weg), (4, 1, false));
      expect(s.schwung, greaterThan(0));
      for (var i = 0; i < 200; i++) {
        s.schritt(0.05, _still);
      }
      expect(s.winkel, closeTo(1, 0.05), reason: 'danach steht sie wie vorher');
      expect(s.lege(g, s.lasten[1]), Wiegeding.leicht);
      expect(s.lege(g, l), isNull, reason: 'schon verbraucht');
      expect(s.lege(s.passend(l)!, s.lasten[1]), isNull, reason: 'schon weg');
    });

    test('was nur nett ist, kostet nur beim ersten Mal', () {
      final s = _neu(), g = _nett(s);
      expect(s.lege(g, s.lasten[0]), Wiegeding.nichts);
      expect(s.lege(g, s.lasten[1]), Wiegeding.nichts);
      expect((s.irrtum, s.uebrig, g.weg), (1, 4, false));
    });

    test('durchstreichen geht von beiden Seiten und in Stücken', () {
      for (final zuege in const [[(0.05, 0.4), (0.4, 0.9)], [(0.95, 0.3), (0.3, 0.1)], [(-0.4, 1.6)]]) {
        final s = _neu();
        expect(s.streiche(0, 1), isNull, reason: 'erst muss alles weg sein');
        for (final l in s.lasten) {
          s.lege(s.passend(l)!, l);
        }
        Wiegeding? was;
        for (final (a, b) in zuege) {
          expect(was, isNull);
          was = s.streiche(a, b);
        }
        expect((was, s.geschafft, s.fertig), (Wiegeding.gestrichen, true, false));
        final da = <Wiegeding>[];
        for (var i = 0; i < 200; i++) {
          s.schritt(0.05, (w, {last, mit}) => da.add(w));
        }
        expect((s.fertig, s.strichVon, s.strichBis), (true, 0.0, 1.0));
        expect(da, [Wiegeding.geschafft]);
        expect(s.ergebnis.guete, 3);
      }
    });

    test('mit Tipps kommt jeder durch', () {
      final s = _neu();
      for (var i = 0; i < 3000 && !s.fertig; i++) {
        if (i % 40 == 0) s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 5));
    });

    test('auf jedem Schirm ist Platz für alles', () {
      for (final (frei, g) in const [(Rect.fromLTRB(2, 22, 55, 107), Size(57, 123.5)), (Rect.fromLTRB(2, 11, 121, 45), Size(123.5, 57)), (Rect.fromLTRB(2, 9, 110, 53), Size(112, 63)), (Rect.fromLTRB(2, 13, 95, 60), Size(97, 73))]) {
        final s = _neu(), p = Waagenplan(frei, g, s);
        for (final (i, z) in p.zellen.indexed) {
          expect((Offset.zero & g).contains(z.topLeft) && z.bottom < g.height * 0.83, isTrue, reason: '$g $i');
          for (final y in p.zellen.skip(i + 1)) {
            expect(z.deflate(0.1).overlaps(y), isFalse, reason: '$g $i');
          }
          for (final l in s.lasten) {
            expect(p.kasten(l, p.schale(links: true) + p.liegt(l)).overlaps(z), isFalse, reason: '$g ${l.id}');
          }
        }
        for (final (i, l) in s.lasten.indexed) {
          for (final x in s.lasten.skip(i + 1)) {
            expect((p.liegt(l) - p.liegt(x)).distance, greaterThan(5), reason: '$g ${l.id} ${x.id}');
          }
        }
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('Tablet', Size(1024, 768)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger ziehen: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, entlastenSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Entlasten)) as dynamic, s = z.spiel as EntlastenSpiel, p = z.plan as Waagenplan, u = z.einheit as double;
      await warte(t, 10);
      for (final l in s.lasten) {
        final von = p.zellen[s.passend(l)!.nr].center * u, nach = (z.ort(l) as Offset).translate(0, -4) * u;
        final f = await t.startGesture(von);
        for (var i = 1; i <= 8; i++) {
          await f.moveTo(Offset.lerp(von, nach, i / 8)!);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 60);
        expect(l.weg, isTrue, reason: l.id);
      }
      expect(s.phase, Wiegephase.streichen);
      final n = p.name, f = await t.startGesture(n.centerLeft * u);
      for (var i = 1; i <= 8; i++) {
        await f.moveTo(Offset.lerp(n.centerLeft, n.centerRight, i / 8)! * u);
        await warte(t, 1);
      }
      await f.up();
      await warte(t, 100);
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 0));
      await t.tap(find.byKey(const Key('entlasten-fertig')));
      await warte(t, 2);
      expect(ergebnis?.guete, 3);
    });
  }

  testWidgets('antippen reicht auch', (t) async {
    await zeigeHandgriff(t, entlastenSzene);
    final z = t.state(find.byType(Entlasten)) as dynamic, s = z.spiel as EntlastenSpiel, p = z.plan as Waagenplan, u = z.einheit as double;
    await warte(t, 4);
    // Erst einmal daneben, dann richtig.
    await t.tapAt(p.zellen[_nett(s).nr].center * u);
    await warte(t, 1);
    await t.tapAt((z.ort(s.lasten.first) as Offset).translate(0, -4) * u);
    await warte(t, 1);
    expect((s.irrtum, s.uebrig), (1, 4));
    for (final l in s.lasten) {
      await t.tapAt(p.zellen[s.passend(l)!.nr].center * u);
      await warte(t, 1);
      await t.tapAt((z.ort(l) as Offset).translate(0, -4) * u);
      await warte(t, 60);
      expect(l.weg, isTrue, reason: l.id);
    }
    await t.tapAt(p.name.center * u);
    await warte(t, 120);
    expect((s.fertig, s.irrtum), (true, 1));
  });

  testWidgets('nur mit Tasten', (t) async {
    await zeigeHandgriff(t, entlastenSzene, groesse: const Size(1600, 900));
    final z = t.state(find.byType(Entlasten)) as dynamic, s = z.spiel as EntlastenSpiel, p = z.plan as Waagenplan;
    Future<void> hin(Offset ziel) async {
      for (var i = 0; i < 900; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.distance < 1.6) break;
        final k = d.dx.abs() > d.dy.abs() ? (d.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (d.dy > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await warte(t, 1);
        await t.sendKeyUpEvent(k);
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect((s.irrtum, s.uebrig), (0, 4), reason: 'der erste Druck zeigt nur den Zeiger');
    for (final l in s.lasten) {
      await hin(p.zellen[s.passend(l)!.nr].center);
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      await hin((z.ort(l) as Offset).translate(0, -4));
      await t.sendKeyEvent(LogicalKeyboardKey.keyE);
      await warte(t, 60);
      expect(l.weg, isTrue, reason: l.id);
    }
    // Der Zeiger steht schon auf dem Namen.
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 120);
    expect((s.fertig, s.irrtum), (true, 0));
  });
}
