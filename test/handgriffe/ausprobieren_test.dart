import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/ausprobieren.dart';
import 'package:mordakte/handgriffe/ausprobieren_spiel.dart';
import 'package:mordakte/handgriffe/bild/ausprobieren.dart';
import 'package:mordakte/handgriffe/handgriff.dart';

import 'probe.dart';
import 'szenen.dart';

void _still(Probesagt was, {Probeding? ding}) {}

AusprobierenSpiel _neu() => AusprobierenSpiel(ausprobierenSzene)..schritt(0.01, _still);

List<(Probesagt, String?)> _lauf(AusprobierenSpiel s, double dauer) {
  final da = <(Probesagt, String?)>[];
  for (var t = 0.0; t < dauer; t += 0.05) {
    s.schritt(0.05, (was, {ding}) => da.add((was, ding?.id)));
  }
  return da;
}

int _richtig(AusprobierenSpiel s) => s.dinge.indexWhere((d) => d.id == s.jetzt.art.ding);

void main() {
  group('Regeln', () {
    test('das Falsche macht Unfug, danach liegt es wieder da', () {
      final s = _neu();
      expect(s.nimm(0, _still), isTrue);
      expect((s.lage, s.irrtum), (Probelage.unfug, 1));
      expect(s.nimm(1, _still), isFalse, reason: 'eins nach dem anderen');
      _lauf(s, 2.1);
      expect((s.lage, s.ding, s.fall), (Probelage.sucht, null, 0));
    });

    test('zu jedem Unfug der passende Satz', () {
      final s = _neu();
      expect(s.unfug(5), 'Jetzt ist er halb.');
      expect(s.unfug(0), 'Das Brett ist im Weg.');
      expect(s.unfug(2), '');
    });

    test('das Richtige muss man auch richtig benutzen', () {
      final s = _neu()..nimm(1, _still);
      expect(s.lage, Probelage.benutzt);
      _lauf(s, 3);
      expect(s.lage, Probelage.benutzt, reason: 'von allein trinkt niemand');
      s.zieh(0.6);
      _lauf(s, 0.1);
      expect(s.tat, 0.6);
      s.halte(false);
      _lauf(s, 1);
      expect(s.tat, 0, reason: 'losgelassen sinkt die Tasse wieder');
      s.zieh(1);
      expect(_lauf(s, 0.1), [(Probesagt.gelingt, 'tasse')]);
      expect(s.dinge[1].benannt, isTrue);
      expect(_lauf(s, 2.2), [(Probesagt.fall, null)]);
      expect((s.fall, s.nimm(1, _still)), (1, false), reason: 'was einen Namen hat, ist vergeben');
    });

    test('ein Schnipp genügt, Drücken braucht Geduld', () {
      final s = _neu()..fall = 1;
      s
        ..nimm(5, _still)
        ..halte(true)
        ..halte(false);
      expect(_lauf(s, 0.6), [(Probesagt.gelingt, 'dochtschere')]);
      _lauf(s, 2.2);
      s
        ..fall = 3
        ..nimm(7, _still)
        ..halte(true);
      _lauf(s, 0.5);
      expect(s.tat, inExclusiveRange(0.3, 0.7));
      s.halte(false);
      _lauf(s, 1);
      expect(s.tat, 0);
      s.halte(true);
      expect(_lauf(s, 1.3), [(Probesagt.gelingt, 'weiter')]);
    });

    test('alle acht, dann ist Schluss', () {
      final s = _neu();
      final da = <(Probesagt, String?)>[];
      for (var i = 0; i < 8; i++) {
        s
          ..nimm(_richtig(s), _still)
          ..halte(true)
          ..zieh(1);
        da.addAll(_lauf(s, 3.6));
      }
      expect(da.last.$1, Probesagt.geschafft);
      expect((s.fertig, s.irrtum, s.ergebnis.guete), (true, 0, 3));
    });

    test('Tipps bringen es zu Ende', () {
      final s = _neu();
      for (var i = 0; i < 2000 && !s.fertig; i++) {
        if (i % 10 == 0) s.tipp(_still);
        s.schritt(0.05, _still);
      }
      expect((s.fertig, s.irrtum), (true, 0));
    });
  });

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('alles hat Platz: $name', (t) async {
      for (final n in const [2, 4, 5, 6, 7, 8]) {
        final dinge = (ausprobierenSzene['dinge']! as List).take(n).toList();
        await zeigeHandgriff(t, {...ausprobierenSzene, 'dinge': dinge}, groesse: g, schluessel: Key('$n'));
        final z = t.state(find.byType(Ausprobieren)) as dynamic, p = z.plan as Probierplan, u = z.einheit as double, alles = Offset.zero & p.g;
        expect(alles.contains(p.rahmen.topLeft) && alles.contains(p.brett.bottomRight), isTrue, reason: '$n');
        expect(p.rahmen.overlaps(p.brett), isFalse, reason: '$n');
        expect(p.plaetze, hasLength(n));
        for (final (i, r) in p.plaetze.indexed) {
          expect(p.brett.inflate(0.01).contains(r.topLeft) && p.brett.inflate(0.01).contains(r.bottomRight), isTrue, reason: '$n $i');
          expect(r.shortestSide * u, greaterThan(44), reason: '$n $i');
        }
        for (final f in Notlage.values) {
          expect(p.bild.deflate(1).contains(p.aussen(Probierplan.griff(f))), isTrue, reason: '$n $f');
        }
      }
    });
  }

  for (final (name, g) in const [('Handy', Size(390, 844)), ('kleines Handy', Size(360, 640)), ('Tablet', Size(820, 1180)), ('quer', Size(844, 390)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, ausprobierenSzene, groesse: g, onFertig: fertig.add);
      final z = t.state(find.byType(Ausprobieren)) as dynamic, s = z.spiel as AusprobierenSpiel, p = z.plan as Probierplan, u = z.einheit as double;
      await warte(t, 2);
      await t.tapAt(p.plaetze[0].center * u);
      await warte(t, 2);
      expect(find.text('Ein Brett mit einer Kerbe.'), findsOneWidget);
      Future<void> zieh(Offset a, Offset b, [int schritte = 6]) async {
        final f = await t.startGesture(a * u);
        for (var i = 1; i <= schritte; i++) {
          await f.moveTo(Offset.lerp(a, b, i / schritte)! * u);
          await warte(t, 1);
        }
        await f.up();
        await warte(t, 2);
      }

      // Neben dem Bild fallen lassen ändert nichts.
      await zieh(p.plaetze[0].center, p.plaetze[1].center);
      expect((s.lage, s.irrtum), (Probelage.sucht, 0));
      await zieh(p.plaetze[5].center, p.bild.center);
      expect((s.lage, s.irrtum), (Probelage.unfug, 1));
      expect(find.text('Jetzt ist er halb.'), findsOneWidget);
      await warte(t, 44);
      for (var i = 0; i < 8; i++) {
        final art = s.jetzt.art, griff = p.aussen(Probierplan.griff(art));
        await zieh(p.plaetze[_richtig(s)].center, p.bild.center);
        expect(s.lage, Probelage.benutzt, reason: '$art');
        switch (art.geste) {
          case Probiergeste.ziehen:
            await zieh(griff, griff + Offset(0, (art == Notlage.socke ? 1.1 : -1.1) * p.weg));
          case Probiergeste.tippen:
            await t.tapAt(griff * u);
          case Probiergeste.halten:
            final f = await t.startGesture(griff * u);
            await warte(t, 26);
            await f.up();
          case Probiergeste.reiben:
            final f = await t.startGesture(griff * u);
            for (var k = 0; k < 16; k++) {
              await f.moveTo((griff + Offset(0, k.isEven ? 3 : -3)) * u);
              await warte(t, 1);
            }
            await f.up();
        }
        await warte(t, 12);
        expect(s.lage, Probelage.gelingt, reason: '$art');
        await warte(t, 46);
        expect(s.fall, i + 1, reason: '$art');
      }
      await warte(t, 24);
      await t.tap(find.byKey(const Key('ausprobieren-fertig')));
      await t.pump();
      expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('nur mit Tasten, bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, ausprobierenSzene, groesse: const Size(1600, 900), onFertig: fertig.add);
    final z = t.state(find.byType(Ausprobieren)) as dynamic, s = z.spiel as AusprobierenSpiel, p = z.plan as Probierplan;
    Future<void> geh(Offset ziel, {bool Function()? bis}) async {
      for (var i = 0; i < 500; i++) {
        final d = ziel - (z.zeiger as Offset);
        if (d.dx.abs() < 1.4 && d.dy.abs() < 1.4 || (bis?.call() ?? false)) break;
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
    expect(z.zeigerSichtbar, isTrue);
    for (var i = 0; i < 8; i++) {
      final art = s.jetzt.art;
      await geh(p.plaetze[_richtig(s)].center);
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      await geh(p.bild.center);
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      expect(s.lage, Probelage.benutzt, reason: '$art');
      // Der Zeiger steht schon dort, wo man anfassen muss.
      final griff = p.aussen(Probierplan.griff(art));
      expect(((z.zeiger as Offset) - griff).distance, lessThan(0.1), reason: '$art');
      await t.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await warte(t, 2);
      bool gut() => s.lage == Probelage.gelingt;
      switch (art.geste) {
        case Probiergeste.ziehen:
          await geh(griff + Offset(0, (art == Notlage.socke ? 1.3 : -1.3) * p.weg), bis: gut);
        case Probiergeste.tippen || Probiergeste.halten:
          await warte(t, 26);
        case Probiergeste.reiben:
          for (var k = 0; k < 12 && !gut(); k++) {
            await geh(griff + Offset(0, k.isEven ? 6 : -6), bis: gut);
          }
      }
      await t.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      expect(s.lage, Probelage.gelingt, reason: '$art');
      await warte(t, 50);
      expect(s.fall, i + 1, reason: '$art');
    }
    await warte(t, 24);
    await t.tap(find.byKey(const Key('ausprobieren-fertig')));
    await t.pump();
    expect((fertig.single.geschafft, fertig.single.guete), (true, 3));
  });
}
