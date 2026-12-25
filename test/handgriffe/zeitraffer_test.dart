import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/zeitraffer.dart';
import 'package:mordakte/handgriffe/zeitraffer.dart';
import 'package:mordakte/handgriffe/zeitraffer_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    ZeitrafferSpiel neu([Map<String, Object?> mehr = const {}]) => ZeitrafferSpiel({...zeitrafferSzene, ...mehr});

    Zeitding? warte(ZeitrafferSpiel s, double sekunden) {
      Zeitding? was;
      for (var i = 0; i < sekunden * 60; i++) {
        final x = s.schritt(1 / 60);
        if (x != null && x != Zeitding.tick) was = x;
      }
      return was;
    }

    /// Dreht in kleinen Stücken und sagt, was dabei zuerst geschah.
    Zeitding? dreh(ZeitrafferSpiel s, double umdrehungen) {
      Zeitding? was;
      for (var i = 0; i < 40; i++) {
        final x = s.dreh(umdrehungen * 2 * math.pi / 40);
        if (x != null && x != Zeitding.tick) was ??= x;
      }
      return was;
    }

    test('die Uhr geht nur so weit, wie man den Film kennt', () {
      final s = neu();
      expect(s.wartet, isTrue);
      expect(s.um(s.ort), 16 * 60);
      expect(dreh(s, 1), Zeitding.stoss);
      expect(s.ort, 0);
      expect(s.blick, greaterThan(0));
      expect(s.nimm(0), Zeitding.genommen);
      expect(s.wartet, isFalse);
      expect(dreh(s, 0.5), isNull);
      expect(s.um(s.ort), closeTo(16 * 60 + 22.5, 0.1));
      expect(dreh(s, 0.6), Zeitding.halt);
      expect(s.um(s.ort), 16 * 60 + 45);
    });

    test('zurückdrehen geht immer, und weiter erst, wenn man wieder an der Lücke ist', () {
      final s = neu()..nimm(0);
      dreh(s, 1.1);
      dreh(s, -0.4);
      expect(s.ort, closeTo(0.6, 0.02));
      expect(s.nimm(1), isNull);
      expect(dreh(s, 0.5), Zeitding.halt);
      expect(s.nimm(1), Zeitding.genommen);
    });

    test('die falsche Hand kommt umsonst', () {
      final s = neu();
      expect(s.nimm(6), Zeitding.frueh);
      expect(s.falsch, 6);
      expect(s.nimm(0), isNull);
      warte(s, 1.4);
      expect(s.falsch, isNull);
      expect(s.nimm(0), Zeitding.genommen);
    });

    test('von allein läuft er bis zur nächsten Lücke, und am Ende ist Schluss', () {
      final s = neu();
      for (var n = 0; n < s.schritte.length; n++) {
        expect(s.nimm(n), Zeitding.genommen);
        s.laeuft = true;
        expect(warte(s, 5), n == s.schritte.length - 1 ? Zeitding.fertig : Zeitding.halt);
      }
      expect(s.geschafft, isTrue);
      warte(s, 3);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });

    test('Tipps allein führen ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        warte(s, 5);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180)), ('Kleines Handy', Size(360, 640))]) {
    testWidgets('$name: Hand nehmen, an der Uhr drehen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, zeitrafferSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Zeitraffer)) as dynamic, spiel = zustand.spiel as ZeitrafferSpiel, plan = zustand.plan as Zeitplan, u = zustand.einheit as double;
      // Nichts liegt übereinander, und alles ist auf dem Bildschirm.
      for (var n = 0; n < 7; n++) {
        final r = plan.karte(n);
        expect((Offset.zero & (groesse / u)).contains(r.topLeft) && (Offset.zero & (groesse / u)).contains(r.bottomRight), isTrue, reason: '$n');
        for (var k = 0; k < n; k++) {
          expect(r.deflate(0.01).overlaps(plan.karte(k)), isFalse, reason: '$n $k');
        }
        expect(plan.film.overlaps(r), isFalse);
        expect(r.shortestSide * u, greaterThan(34));
      }
      await t.tapAt(plan.karte(spiel.marken.indexOf(1)).center * u);
      await warte(t, 3);
      expect(find.text('Noch nichts zu schneiden.'), findsOneWidget);
      await warte(t, 30);
      for (var n = 0; n < spiel.schritte.length; n++) {
        await t.tapAt(plan.karte(spiel.marken.indexOf(n)).center * u);
        await warte(t, 2);
        expect(spiel.stand, n + 1);
        expect(find.text(spiel.schritte[n].text), findsOneWidget);
        if (n.isEven) {
          // Selbst kurbeln.
          final g = await t.startGesture(plan.griff(spiel.ort) * u);
          final von = math.atan2((plan.griff(spiel.ort) - plan.uhr).dy, (plan.griff(spiel.ort) - plan.uhr).dx);
          for (var k = 1; k <= 26; k++) {
            final w = von + k * 0.26;
            await g.moveTo((plan.uhr + Offset(math.cos(w), math.sin(w)) * plan.radius) * u);
            await t.pump(const Duration(milliseconds: 16));
          }
          await g.up();
          await warte(t, 3);
        } else {
          await warte(t, 100);
        }
        expect(spiel.ort, n + 1);
        if (n < 6) expect(find.text(spiel.schritte[n + 1].nachher), findsOneWidget);
        await warte(t, 5);
      }
      await warte(t, 60);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('zeitraffer-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('die Uhr antippen lässt den Film laufen und hält ihn an', (t) async {
    await zeigeHandgriff(t, zeitrafferSzene, groesse: const Size(390, 844));
    final zustand = t.state(find.byType(Zeitraffer)) as dynamic, spiel = zustand.spiel as ZeitrafferSpiel, plan = zustand.plan as Zeitplan, u = zustand.einheit as double;
    await t.tapAt(plan.uhr * u);
    await warte(t, 2);
    expect(find.text('Das Blatt ist fort.'), findsOneWidget);
    await t.tapAt(plan.karte(spiel.marken.indexOf(0)).center * u);
    await warte(t, 10);
    expect(spiel.laeuft, isTrue);
    await t.tapAt(plan.uhr * u);
    await warte(t, 2);
    expect(spiel.laeuft, isFalse);
    final steht = spiel.ort;
    await warte(t, 5);
    expect(spiel.ort, steht);
    await warte(t, 60);
  });

  testWidgets('mit Tasten: Karte wählen und die Uhr laufen lassen', (t) async {
    await zeigeHandgriff(t, zeitrafferSzene, groesse: const Size(1440, 810));
    final zustand = t.state(find.byType(Zeitraffer)) as dynamic, spiel = zustand.spiel as ZeitrafferSpiel, plan = zustand.plan as Zeitplan;
    final ziel = plan.karte(spiel.marken.indexOf(0)).center;
    for (final (taste, weit) in [
      (LogicalKeyboardKey.arrowRight, () => ziel.dx - (zustand.zeiger as Offset).dx),
      (LogicalKeyboardKey.arrowLeft, () => (zustand.zeiger as Offset).dx - ziel.dx),
      (LogicalKeyboardKey.arrowUp, () => (zustand.zeiger as Offset).dy - ziel.dy),
    ]) {
      if (weit() < 1.5) continue;
      await t.sendKeyDownEvent(taste);
      for (var i = 0; i < 80 && weit() > 1.5; i++) {
        await t.pump(const Duration(milliseconds: 30));
      }
      await t.sendKeyUpEvent(taste);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 3);
    expect(spiel.stand, 1);
    expect(spiel.laeuft, isTrue);
    await warte(t, 100);
    expect(spiel.ort, 1);
  });
}
