import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/querschnitt.dart';
import 'package:mordakte/handgriffe/bild/raeume.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/querschnitt.dart';
import 'package:mordakte/handgriffe/querschnitt_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

Map<String, Object?> _dunkel() => {
  ...querschnittSzene,
  'dunkel': true,
  'form': 'schacht',
  'plaetze': [
    for (final p in querschnittSzene['plaetze']! as List)
      if ((p as Map)['wer'] != null) {...p.cast<String, Object?>(), 'klang': 'szene_ruehren', 'hoert': 'Es rührt.'},
  ],
};

void main() {
  group('Regeln', () {
    test('wer falsch steht, geht wieder heim, und wer richtig steht, macht Licht', () {
      final s = QuerschnittSpiel(querschnittSzene), danach = <Hausding>[];
      void laufe(int n) {
        for (var i = 0; i < n; i++) {
          s.schritt(0.05, (w, _) => danach.add(w));
        }
      }

      final a = s.puppen.first, recht = s.plaetze[a.platz], leer = s.plaetze.last;
      expect(s.puppen, hasLength(3));
      expect(s.besuche(leer), Hausding.leuchtet);
      laufe(10);
      expect(leer.hell, greaterThan(0.8), reason: 'Antippen leuchtet kurz hinein.');
      laufe(60);
      expect(leer.hell, lessThan(0.1), reason: 'Danach ist es wieder dunkel.');
      expect(s.stelle(a, leer), Hausding.nein);
      expect(s.stelle(a, recht), isNull, reason: 'Erst muss sie wieder heim.');
      expect(s.stelle(s.puppen.last, leer), Hausding.besetzt);
      laufe(40);
      expect(danach, [Hausding.heim]);
      expect((a.steht, leer.drin, s.fehler), (null, null, 1));
      for (final q in s.puppen) {
        expect(s.stelle(q, s.plaetze[q.platz]), Hausding.passt);
      }
      expect(s.geschafft, isTrue, reason: 'Das leere Zimmer darf leer bleiben.');
      laufe(80);
      expect(danach.last, Hausding.fertig);
      expect(recht.hell, greaterThan(0.95));
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('im Dunkeln leuchtet nichts, da hört man nur', () {
      final s = QuerschnittSpiel(_dunkel());
      expect(s.besuche(s.plaetze.first), Hausding.horcht);
      for (var i = 0; i < 20; i++) {
        s.schritt(0.05, (_, _) {});
      }
      expect(s.plaetze.first.hell, lessThan(0.01));
    });

    test('jedes Zimmer hat ein Bild, und jede Form einen Platz dafür', () {
      expect(raumbilder.length, greaterThan(40));
      for (final form in Hausform.values) {
        for (final g in const [Size(57, 123.5), Size(123.5, 57), Size(112, 63), Size(63, 112), Size(84, 84)]) {
          for (var n = 3; n <= 8; n++) {
            final p = Querschnittplan(Rect.fromLTRB(2, g.height > g.width * 0.9 ? 22 : 9, g.width - 2, g.height - 2), g, n, n, form), grund = '$form $g $n';
            for (final (i, r) in p.zellen.indexed) {
              expect(p.zellen.skip(i + 1).any((q) => q.deflate(0.1).overlaps(r.deflate(0.1))), isFalse, reason: grund);
              expect((Offset.zero & g).inflate(0.1).contains(r.topLeft) && (Offset.zero & g).inflate(0.1).contains(r.bottomRight), isTrue, reason: grund);
              if (p.schacht case final s? when n > 2 && r.width < p.haus.width - 1) expect(s.deflate(0.1).overlaps(r), isFalse, reason: 'Der Schacht läuft gerade durch: $grund');
            }
            for (final r in p.warten) {
              expect(p.haus.deflate(0.1).overlaps(r), isFalse, reason: 'Die Ablage liegt neben dem Haus. $grund');
              expect(r.shortestSide, greaterThan(4.5), reason: grund);
            }
          }
        }
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(320, 568)), ('Handy quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, querschnittSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Querschnitt)) as dynamic, s = z.spiel as QuerschnittSpiel, p = z.plan as Querschnittplan, u = z.einheit as double;
      for (final r in [...p.zellen, ...p.warten]) {
        expect(r.shortestSide * u, greaterThan(34), reason: 'Groß genug für einen Daumen.');
      }

      Future<void> trage(Puppe q, Hausplatz x) async {
        final a = p.warten[q.nr].center, b = p.zellen[x.nr].center, f = await t.startGesture(a * u);
        for (var k = 1; k <= 6; k++) {
          await f.moveTo(Offset.lerp(a, b, k / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 2);
      }

      // Hineinleuchten.
      await t.tapAt(p.zellen.last.center * u);
      await warte(t, 6);
      expect(s.plaetze.last.besucht, isTrue);
      expect(find.text('Am Kartentisch'), findsOneWidget);
      // Neben das Haus gestellt geht sie einfach wieder zurück.
      final a = s.puppen.first;
      final f = await t.startGesture(p.warten[a.nr].center * u);
      await f.moveBy(const Offset(0, 30));
      await warte(t, 2);
      expect(find.text(a.sagt), findsOneWidget, reason: 'Wen man nimmt, der erzählt.');
      await f.moveTo(p.ablage.center * u);
      await f.up();
      await warte(t, 2);
      expect((a.steht, s.fehler), (null, 0));
      // Ins falsche Zimmer, dann ins richtige.
      await trage(a, s.plaetze.last);
      expect(s.fehler, 1);
      await warte(t, 40);
      expect(a.steht, isNull);
      await trage(a, s.plaetze[a.platz]);
      expect(a.fest, isTrue);
      // Antippen und dann das Zimmer antippen geht auch.
      for (final q in [...s.wartende]) {
        await t.tapAt(p.warten[q.nr].center * u);
        await warte(t, 2);
        await t.tapAt(p.zellen[q.platz].center * u);
        await warte(t, 4);
        expect(q.fest, isTrue);
      }
      await warte(t, 70);
      expect(s.fertig, isTrue);
      await t.tap(find.byKey(const Key('querschnitt-fertig')));
      await warte(t, 4);
      expect(ergebnis!.geschafft, isTrue);
    });
  }

  testWidgets('nur mit den Tasten', (t) async {
    await zeigeHandgriff(t, querschnittSzene, groesse: const Size(1600, 900), onFertig: (_) {});
    final z = t.state(find.byType(Querschnitt)) as dynamic, s = z.spiel as QuerschnittSpiel, p = z.plan as Querschnittplan;
    Future<void> hin(Offset ziel) async {
      for (final (minus, plus, wert) in [
        (LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.arrowRight, (Offset o) => o.dx),
        (LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.arrowDown, (Offset o) => o.dy),
      ]) {
        final taste = wert(z.zeiger as Offset) > wert(ziel) ? minus : plus;
        await t.sendKeyDownEvent(taste);
        for (var i = 0; i < 400 && (wert(z.zeiger as Offset) - wert(ziel)).abs() > 1.6; i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.sendKeyUpEvent(taste);
        await warte(t, 1);
      }
    }

    for (final q in [...s.puppen]) {
      if (z.zeigerSichtbar == true) await hin(p.warten[q.nr].center);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 3);
      await hin(p.zellen[q.platz].center);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 6);
      expect(q.fest, isTrue, reason: q.name);
    }
    await warte(t, 70);
    expect((s.fertig, s.fehler), (true, 0));
  });

  testWidgets('im Dunkeln nur mit Tipps', (t) async {
    await zeigeHandgriff(t, _dunkel(), onFertig: (_) {});
    final z = t.state(find.byType(Querschnitt)) as dynamic, s = z.spiel as QuerschnittSpiel, p = z.plan as Querschnittplan, u = z.einheit as double;
    await t.tapAt(p.zellen.first.center * u);
    await warte(t, 3);
    expect(find.text('Es rührt.'), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      s.tipp();
      await warte(t, 6);
    }
    await warte(t, 70);
    expect((s.fertig, s.fehler), (true, 0));
  });
}
