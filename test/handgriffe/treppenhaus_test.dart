import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/treppenhaus.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/treppenhaus.dart';
import 'package:mordakte/handgriffe/treppenhaus_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

TreppenhausSpiel _neu([Map<String, Object?> dazu = const {}]) => TreppenhausSpiel({...treppenhausSzene, ...dazu});

void _still(Treppensagt was, {required Wohnungstuer tuer}) {}

List<(Treppensagt, String)> _lauf(TreppenhausSpiel s, double sek) {
  final da = <(Treppensagt, String)>[];
  for (var t = 0.0; t < sek; t += 0.05) {
    s.schritt(0.05, (w, {required tuer}) => da.add((w, tuer.id)));
  }
  return da;
}

void main() {
  group('Regeln', () {
    test('wer lange genug lauscht, hört etwas, und zwar einmal', () {
      final s = _neu()..horche(0);
      expect(_lauf(s, 1), isEmpty);
      expect(_lauf(s, 2), [(Treppensagt.hoert, 'a')]);
      s.lass();
      _lauf(s, 0.1);
      expect(s.tueren.first.ohr, 0);
      s.horche(0);
      expect(_lauf(s, 1.6), [(Treppensagt.hoert, 'a')], reason: 'beim nächsten Mal wieder');
    });

    test('angetippt geht es ein Weilchen von selbst', () {
      final s = _neu()..horche(1, allein: 2);
      expect(_lauf(s, 3), [(Treppensagt.hoert, 'b')]);
      expect(s.lauscht, null);
      s.schaue(1, allein: 1);
      expect(_lauf(s, 0.6), [(Treppensagt.sieht, 'b')]);
      expect(s.tueren[1].klappe, 1);
      _lauf(s, 1);
      expect((s.guckt, s.tueren[1].klappe), (null, 0));
    });

    test('entweder das Ohr oder das Auge', () {
      final s = _neu()..horche(0)..schaue(2);
      expect((s.lauscht, s.guckt), (null, 2));
      s.horche(1);
      expect((s.lauscht, s.guckt), (1, null));
    });

    test('richtig bleibt es an der Tür, falsch fliegt es wieder hinaus', () {
      final s = _neu();
      expect(s.bring(0, 1, _still), isTrue);
      expect(s.bring(1, 1, _still), isFalse, reason: 'eins nach dem anderen');
      s.horche(0);
      expect(s.lauscht, null, reason: 'jetzt wird geklopft');
      expect(_lauf(s, 2.2), [(Treppensagt.falsch, 'b')]);
      expect((s.lage, s.irrtum, s.dinge[0].haengt), (Treppenlage.frei, 1, null));
      s.bring(0, 0, _still);
      expect(_lauf(s, 2.6), [(Treppensagt.nimmt, 'a')]);
      expect((s.verteilt, s.dinge[0].haengt, s.bring(0, 2, _still)), (1, 0, false));
    });

    test('hängt alles, ist Schluss', () {
      final s = _neu();
      final da = <(Treppensagt, String)>[];
      for (final d in s.dinge) {
        s.bring(d.nr, s.zuHause(d).nr, _still);
        da.addAll(_lauf(s, 2.6));
      }
      expect(da.last.$1, Treppensagt.geschafft);
      expect((s.geschafft, s.fertig), (true, false));
      _lauf(s, 2);
      expect((s.fertig, s.ergebnis.guete), (true, 3));
    });

    test('Tipps bringen es zu Ende', () {
      final s = _neu();
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum, s.tipps), (true, 0, 4));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [4, 5, 6]) {
        final tueren = [for (var i = 0; i < n; i++) {'id': 't$i', 'name': 'Detektei Engel'}];
        await zeigeHandgriff(t, {...treppenhausSzene, 'tueren': tueren, 'dinge': [for (var i = 0; i < n; i++) {'id': 'd$i', 'wem': 't$i', 'bild': 'muschel'}]}, groesse: g, schluessel: Key('$n'));
        final z = t.state(find.byType(Treppenhaus)) as dynamic, p = z.plan as Treppenplan, u = z.einheit as double, alles = Offset.zero & p.g;
        expect(alles.contains(p.haus.topLeft) && alles.contains(p.stufe.bottomRight), isTrue, reason: '$n');
        expect(p.haus.overlaps(p.stufe), isFalse, reason: '$n');
        for (var i = 0; i < n; i++) {
          final r = p.tueren[i], f = p.felder[i];
          expect(f.contains(r.topLeft) && f.contains(r.bottomRight), isTrue, reason: '$n $i');
          expect(f.width * u, greaterThan(44), reason: '$n $i');
          expect(p.glas(i).overlaps(p.schlitz(i)), isFalse, reason: '$n $i');
          expect((p.amSchlitz(i, p.glas(i).center), p.amSchlitz(i, p.schlitz(i).center)), (false, true), reason: '$n $i');
          expect((p.tuerBei(p.glas(i).center), p.tuerBei(p.haken(i))), (i, i), reason: '$n $i');
          expect(p.plaetze[i].width * u, greaterThan(40), reason: '$n $i');
          expect(r.top - f.top, greaterThan(1.6), reason: '$n $i: über der Tür ist Platz für das Schild');
          for (final (j, r2) in p.tueren.indexed) {
            if (j != i) expect(r.inflate(0.6).overlaps(r2), isFalse, reason: '$n $i $j');
          }
        }
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, treppenhausSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Treppenhaus)) as dynamic, s = z.spiel as TreppenhausSpiel, p = z.plan as Treppenplan, u = z.einheit as double;
      // Lauschen: gedrückt halten.
      var f = await t.startGesture(p.glas(0).center * u);
      await warte(t, 34);
      expect((s.lauscht, s.tueren[0].ohr), (0, 1.0));
      expect(find.text('Jemand übt Klavier.'), findsOneWidget);
      // Nach unten gerutscht: Jetzt geht die Klappe auf.
      await f.moveTo(p.schlitz(0).center * u);
      await warte(t, 10);
      expect((s.lauscht, s.guckt), (null, 0));
      expect(find.text('Ein Metronom.'), findsOneWidget);
      await f.up();
      await warte(t, 2);
      expect(s.guckt, null);
      // Angetippt lauscht man von selbst ein Weilchen.
      await t.tapAt(p.glas(1).center * u);
      await warte(t, 34);
      expect(find.text('Es hämmert.'), findsOneWidget);
      await warte(t, 30);
      expect(s.lauscht, null);
      // Ein Ding antippen erzählt etwas, daneben fallen lassen ändert nichts.
      await t.tapAt(p.plaetze[1].center * u);
      await warte(t, 2);
      expect(find.text('Eine Säge.'), findsOneWidget);
      Future<void> zieh(int d, Offset wohin) async {
        final a = p.plaetze[d].center;
        f = await t.startGesture(a * u);
        for (var i = 1; i <= 6; i++) {
          await f.moveTo(Offset.lerp(a, wohin, i / 6)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 60);
      }

      await zieh(1, p.stufe.center);
      expect((s.verteilt, s.irrtum), (0, 0));
      await zieh(0, p.tueren[3].center);
      expect((s.verteilt, s.irrtum), (0, 1));
      for (var i = 0; i < 4; i++) {
        await zieh(i, p.tueren[i].center);
        expect((s.verteilt, s.irrtum), (i + 1, 1));
      }
      await warte(t, 40);
      await t.tap(find.byKey(const Key('treppenhaus-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 2));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, treppenhausSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Treppenhaus)) as dynamic, s = z.spiel as TreppenhausSpiel, p = z.plan as Treppenplan;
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
    expect(s.lauscht, null, reason: 'der erste Druck zeigt nur, wo man ist');
    await geh(p.glas(2).center);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    await warte(t, 34);
    expect(find.text('Es hupt.'), findsOneWidget);
    await warte(t, 30);
    for (var i = 0; i < 4; i++) {
      await geh(p.plaetze[i].center);
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      await geh(p.tueren[i].center);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      await warte(t, 60);
      expect((s.verteilt, s.irrtum), (i + 1, 0));
    }
    await warte(t, 40);
    await t.tap(find.byKey(const Key('treppenhaus-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
