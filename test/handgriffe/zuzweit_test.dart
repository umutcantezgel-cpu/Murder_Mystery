import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zuzweit.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/zuzweit.dart';
import 'package:mordakte/handgriffe/zuzweit_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Festsagt was, {required Festgast gast, required Festgast mit}) {}

ZuzweitSpiel _neu() => ZuzweitSpiel(zuzweitSzene);

List<(Festsagt, String)> _lauf(ZuzweitSpiel s, double dauer) {
  final da = <(Festsagt, String)>[];
  for (var t = 0.0; t < dauer; t += 0.05) {
    s.schritt(0.05, (was, {required gast, required mit}) => da.add((was, gast.id)));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('wer nicht passt, geht zurück, und alle stehen wieder wie vorher', () {
      final s = _neu(), vorher = [for (final g in s.gaeste) g.platz];
      expect(s.fuehre(0, 3, _still), isTrue);
      expect(s.gaeste[0].platz ^ 1, s.gaeste[3].platz, reason: 'sie stehen nebeneinander');
      expect({for (final g in s.gaeste) g.platz}, hasLength(8), reason: 'jeder hat einen Platz');
      expect(s.fuehre(1, 5, _still), isFalse, reason: 'einer nach dem anderen');
      expect(_lauf(s, 1.7), [(Festsagt.peinlich, 'a')]);
      _lauf(s, 2.1);
      expect((s.lage, s.irrtum, s.paare), (Festlage.frei, 1, 0));
      expect([for (final g in s.gaeste) g.platz], vorher);
    });

    test('wer passt, bleibt', () {
      final s = _neu()..fuehre(4, 0, _still);
      expect(_lauf(s, 1.7), [(Festsagt.lacht, 'e')]);
      expect((s.paare, s.gaeste[0].zuZweit, s.gaeste[4].zuZweit), (1, true, true));
      _lauf(s, 2);
      expect(s.fuehre(0, 1, _still), isFalse, reason: 'die beiden stört man nicht mehr');
      expect(s.fuehre(1, 4, _still), isFalse);
      expect(s.gaeste[0].platz ^ 1, s.gaeste[4].platz);
    });

    test('auch später wird kein Paar auseinandergerissen', () {
      final s = _neu();
      for (final (a, b) in const [(0, 4), (1, 2), (5, 1), (3, 6), (2, 6), (7, 3)]) {
        s.fuehre(a, b, _still);
        _lauf(s, 3.8);
        for (final g in s.gaeste.where((g) => g.zuZweit)) {
          expect(g.platz ^ 1, s.gaeste[g.partner].platz, reason: '$a $b ${g.id}');
        }
      }
      expect((s.paare, s.irrtum), (4, 2));
      _lauf(s, 1.4);
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('der erste Tipp zeigt sie, der zweite führt sie zusammen', () {
      final s = _neu()..tipp(_still);
      expect((s.zeigt, s.lage), (0, Festlage.frei));
      s.tipp(_still);
      expect((s.lage, s.a, s.b), (Festlage.redet, 4, 0));
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        s
          ..tipp(_still)
          ..schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 8));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alle haben Platz: $name', (t) async {
      for (final n in const [4, 6, 8, 10, 12]) {
        await zeigeHandgriff(
          t,
          {
            ...zuzweitSzene,
            'gaeste': [for (var i = 0; i < n; i++) {'id': 'g$i', 'name': 'Frau Nothnagel'}],
            'paare': [for (var i = 0; i < n; i += 2) {'a': 'g$i', 'b': 'g${i + 1}'}],
          },
          groesse: g,
          schluessel: Key('$n'),
        );
        final z = t.state(find.byType(Zuzweit)) as dynamic, p = z.plan as Festplan, u = z.einheit as double, alles = Offset.zero & p.g;
        expect(alles.contains(p.bild.topLeft) && alles.contains(p.bild.bottomRight), isTrue, reason: '$n');
        for (var i = 0; i < n; i++) {
          final f = p.feld(i);
          expect(p.bild.inflate(0.6).contains(f.topLeft) && p.bild.inflate(0.6).contains(f.bottomRight), isTrue, reason: '$n $i $f ${p.bild}');
          expect(f.width * u, greaterThan(44), reason: '$n $i');
          for (var j = 0; j < i; j++) {
            expect(f.deflate(0.8).overlaps(p.feld(j)), isFalse, reason: '$n $i $j');
          }
          expect((p.ort(i) - p.ort(i ^ 1)).dy, 0, reason: 'zwei stehen immer auf gleicher Höhe');
        }
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zuzweitSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Zuzweit)) as dynamic, s = z.spiel as ZuzweitSpiel, p = z.plan as Festplan, u = z.einheit as double;
      Offset bei(int i) => p.feld(s.gaeste[i].platz).center;
      await warte(t, 2);
      await t.tapAt(bei(2) * u);
      await warte(t, 2);
      expect(find.text('Cleo spielt.'), findsOneWidget);
      expect(s.gaeste[2].bekannt, isTrue);
      Future<void> zieh(int a, Offset nach) async {
        final von = bei(a), f = await t.startGesture(von * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(von, nach, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 36);
      }

      // Ins Leere gezogen geht er einfach zurück.
      await zieh(0, p.bild.topCenter + const Offset(0, 1));
      expect((s.lage, s.irrtum), (Festlage.frei, 0));
      await zieh(0, bei(3));
      expect((s.lage, s.irrtum), (Festlage.peinlich, 1));
      expect(find.text('Anna schaut weg.'), findsOneWidget);
      await warte(t, 44);
      for (final (k, a) in const [0, 5, 2, 7].indexed) {
        await zieh(a, bei(s.gaeste[a].partner));
        expect(s.paare, k + 1);
        await warte(t, 44);
      }
      await warte(t, 30);
      await t.tap(find.byKey(const Key('zuzweit-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, zuzweitSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Zuzweit)) as dynamic, s = z.spiel as ZuzweitSpiel, p = z.plan as Festplan;
    Future<void> geh(Offset ziel) async {
      for (var i = 0; i < 500; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.dx.abs() < 1.4 && d.dy.abs() < 1.4) break;
        final waag = d.dx.abs() > d.dy.abs(), x = waag ? d.dx : d.dy;
        final k = waag ? (x > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft) : (x > 0 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowUp);
        await t.sendKeyDownEvent(k);
        await t.pump(Duration(milliseconds: math.min(50, (x.abs() * 14).round())));
        await t.sendKeyUpEvent(k);
        await t.pump(const Duration(milliseconds: 10));
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(s.gaeste.any((g) => g.bekannt), isFalse, reason: 'der erste Druck zeigt nur, wo man ist');
    await geh(p.feld(s.gaeste[1].platz).center);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 2);
    expect(find.text('Bert mischt.'), findsOneWidget);
    for (final (k, a) in const [0, 1, 2, 3].indexed) {
      await geh(p.feld(s.gaeste[a].platz).center);
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      await geh(p.feld(s.gaeste[s.gaeste[a].partner].platz).center);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      await warte(t, 80);
      expect((s.paare, s.irrtum), (k + 1, 0));
    }
    await warte(t, 30);
    await t.tap(find.byKey(const Key('zuzweit-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
