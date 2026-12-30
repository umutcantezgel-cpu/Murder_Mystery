import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/handyfoto.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/handgriffe/handyfoto.dart';
import 'package:mordakte/handgriffe/handyfoto_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  Handyding ding(HandyfotoSpiel s, String art) => s.dinge.firstWhere((d) => d.art == art);
  List<Offset> um(HandyfotoSpiel s, String art, [double k = 1.2]) {
    final (o, g) = HandyfotoSpiel.ort(art, s.zeit);
    return HandyfotoSpiel.ring(o, g * k);
  }

  group('Regeln', () {
    test('ein Kreis zählt nur, wenn er rund, zu und nah genug ist', () {
      final s = HandyfotoSpiel(handyfotoSzene)..spule(0.6, null);
      final ring = um(s, 'tasche');
      expect(s.kreise(ring.take(12).toList()).$1, Handyklang.offen);
      expect(s.kreise([for (var i = 0; i < 20; i++) Offset(30.0 + i, 50)]).$1, Handyklang.offen);
      expect(s.kreise(HandyfotoSpiel.ring(const Offset(50, 50), 40)).$1, Handyklang.gross);
      expect(s.kreise(HandyfotoSpiel.ring(const Offset(2, 40), 3)).$1, Handyklang.leer);
      expect(s.fehler, 0, reason: 'Danebenmalen ist kein Fehler.');
      expect(s.kreise(ring), (Handyklang.richtig, ding(s, 'tasche')));
      expect(s.kreise(ring).$1, Handyklang.schon);
      // Andersherum gemalt gilt auch.
      s.spule(0.56, null);
      expect(s.kreise(um(s, 'glitzer').reversed.toList()).$1, Handyklang.richtig);
    });

    test('was nur kurz seltsam ist, muss man im richtigen Augenblick erwischen', () {
      final s = HandyfotoSpiel(handyfotoSzene)..spule(0.3, null);
      expect(s.kreise(um(s, 'gemaelde')).$1, Handyklang.nichts);
      expect(s.fehler, 1);
      s.spule(0.77, null);
      expect(s.kreise(um(s, 'gemaelde')).$1, Handyklang.richtig);
      expect(s.kreise(um(s, 'umschlag')), (Handyklang.falsch, ding(s, 'umschlag')));
      expect(s.fehler, 2);
    });

    test('beim Spulen hört man, wenn hinten etwas anfängt', () {
      final s = HandyfotoSpiel(handyfotoSzene), gehoert = <String>[];
      s.spiele();
      for (var i = 0; i < 200; i++) {
        s.schritt(0.02, (was, d) => gehoert.add('${was.name} ${d?.art}'));
      }
      expect(s.zeit, 1);
      expect(s.spielt, isFalse);
      expect(gehoert, ['regt tasche', 'regt glitzer', 'regt gemaelde']);
    });

    test('beim Heranholen bleibt die Stelle, wo sie ist, und nie sieht man über den Rand', () {
      final s = HandyfotoSpiel(handyfotoSzene);
      const an = Offset(30, 60);
      Offset schirm(Offset p) => (p - s.mitte) * s.nah;
      final vorher = schirm(an);
      s.zoome(1.8, an, sofort: true);
      expect((schirm(an) - vorher).distance, lessThan(0.01));
      final r = math.Random(4);
      for (var i = 0; i < 300; i++) {
        switch (r.nextInt(3)) {
          case 0:
            s.zoome(0.6 + r.nextDouble(), Offset(r.nextDouble() * 100, r.nextDouble() * 100), sofort: true);
          case 1:
            s.schiebe(Offset(r.nextDouble() * 60 - 30, r.nextDouble() * 60 - 30));
          case _:
            s.tippe(Offset(r.nextDouble() * 100, r.nextDouble() * 100));
            for (var k = 0; k < 60; k++) {
              s.schritt(0.02, (_, _) {});
            }
        }
        final b = 50 / s.nah;
        expect(s.nah, inInclusiveRange(0.999, 4.001));
        expect(s.mitte.dx - b > -0.1 && s.mitte.dx + b < 100.1 && s.mitte.dy - b > -0.1 && s.mitte.dy + b < 100.1, isTrue, reason: '$i ${s.mitte} ${s.nah}');
      }
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('quer', Size(844, 390)), ('klein', Size(360, 640)), ('PC', Size(1600, 900))]) {
    testWidgets('mit dem Finger: $name', (t) async {
      HandgriffErgebnis? ergebnis;
      await zeigeHandgriff(t, handyfotoSzene, groesse: groesse, onFertig: (e) => ergebnis = e);
      final z = t.state(find.byType(Handyfoto)) as dynamic, s = z.spiel as HandyfotoSpiel, plan = z.plan as Handyplan, u = z.einheit as double;
      final g = plan.gehaeuse;
      for (final r in [plan.bild, plan.streifen, ...plan.knoepfe, if (plan.hoch) ...plan.funde]) {
        expect(g.contains(r.topLeft) && g.contains(r.bottomRight), isTrue, reason: '$r in $g');
      }
      expect(plan.bild.overlaps(plan.streifen) || plan.bild.overlaps(plan.leiste) || plan.streifen.overlaps(plan.leiste), isFalse);
      if (plan.hoch) expect(plan.funde.first.left, greaterThan(plan.knoepfe.last.right));
      for (final d in s.dinge) {
        final (o, _) = HandyfotoSpiel.ort(d.art, 0.5);
        expect(plan.bild.contains(plan.aufSchirm(o)), isTrue, reason: d.art);
      }
      expect(plan.knoepfe.first.width * u, greaterThan(36), reason: 'Fingerbreit.');
      // Es läuft einmal von selbst.
      await warte(t, 90);
      expect(s.zeit, 1);
      for (final d in s.gesucht) {
        await t.tapAt(Offset(plan.beiZeit(d.bis > 0.99 ? 0.6 : (d.von + d.bis) / 2), plan.streifen.center.dy) * u);
        await warte(t, 4);
        final ort = HandyfotoSpiel.ort(d.art, s.zeit).$1;
        await t.tapAt(plan.aufSchirm(ort) * u);
        await warte(t, 20);
        expect(s.nah, closeTo(2.1, 0.02));
        final ring = um(s, d.art), f = await t.startGesture(plan.aufSchirm(ring.first) * u);
        for (final q in ring) {
          await f.moveTo(plan.aufSchirm(q) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        await f.up();
        await warte(t, 4);
        expect(d.kreis, isNotNull, reason: d.art);
        expect(find.text(d.text), findsOneWidget);
        if (s.geschafft) break;
        await t.tapAt(plan.knoepfe[1].center * u);
        await warte(t, 20);
        expect(s.nah, closeTo(1, 0.02));
      }
      await warte(t, 50);
      await t.tap(find.byKey(const Key('handyfoto-fertig')));
      await warte(t, 4);
      expect(ergebnis?.guete, 3);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('zwei Finger holen heran und malen dabei keinen Kreis', (t) async {
    await zeigeHandgriff(t, handyfotoSzene, groesse: const Size(390, 844));
    final z = t.state(find.byType(Handyfoto)) as dynamic, s = z.spiel as HandyfotoSpiel, plan = z.plan as Handyplan, u = z.einheit as double;
    final m = plan.bild.center * u, a = await t.startGesture(m - const Offset(30, 0), pointer: 7);
    await a.moveBy(const Offset(-4, 0));
    final b = await t.startGesture(m + const Offset(30, 0), pointer: 8);
    for (var i = 0; i < 12; i++) {
      await a.moveBy(const Offset(-5, 0));
      await b.moveBy(const Offset(5, 0));
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(s.nah, inInclusiveRange(2.4, 3.2));
    await a.up();
    // Der andere Finger liegt noch, das ist kein Kreis und kein Tippen.
    await b.moveBy(const Offset(-40, 60));
    await b.up();
    await warte(t, 4);
    final nah = s.nah;
    expect(s.fehler, 0);
    // Danach gilt wieder ein Finger allein, ein zweiter daneben stört ihn nicht.
    final c = await t.startGesture(Offset(plan.beiZeit(0.2), plan.streifen.center.dy) * u, pointer: 9);
    await c.moveTo(Offset(plan.beiZeit(0.5), plan.streifen.center.dy) * u);
    await t.pump();
    expect(s.zeit, closeTo(0.5, 0.02));
    await c.up();
    expect(s.nah, nah);
    expect(t.takeException(), isNull);
  });

  testWidgets('mit den Tasten', (t) async {
    await zeigeHandgriff(t, handyfotoSzene, groesse: const Size(1280, 800));
    final z = t.state(find.byType(Handyfoto)) as dynamic, s = z.spiel as HandyfotoSpiel, plan = z.plan as Handyplan;
    await t.sendKeyEvent(LogicalKeyboardKey.pageUp);
    for (var i = 0; i < 17; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.pageDown);
    }
    expect(s.zeit, closeTo(0.595, 0.03));
    // Der Zeiger wandert auf die Tasche, und ein Druck malt den Kreis.
    Future<void> geh(LogicalKeyboardKey k, bool Function() da) async {
      await t.sendKeyDownEvent(k);
      for (var i = 0; i < 200 && !da(); i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await t.sendKeyUpEvent(k);
    }

    final ziel = plan.aufSchirm(HandyfotoSpiel.ort('tasche', s.zeit).$1);
    double x() => (z.zeiger as Offset).dx;
    double y() => (z.zeiger as Offset).dy;
    if (x() < ziel.dx) {
      await geh(LogicalKeyboardKey.arrowRight, () => x() >= ziel.dx);
    } else {
      await geh(LogicalKeyboardKey.arrowLeft, () => x() <= ziel.dx);
    }
    if (y() < ziel.dy) {
      await geh(LogicalKeyboardKey.arrowDown, () => y() >= ziel.dy);
    } else {
      await geh(LogicalKeyboardKey.arrowUp, () => y() <= ziel.dy);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 4);
    expect(s.dinge.firstWhere((d) => d.art == 'tasche').kreis, isNotNull);
    expect(t.takeException(), isNull);
  });
}
