import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/klebelade.dart';
import 'package:mordakte/handgriffe/klebelade.dart';
import 'package:mordakte/handgriffe/klebelade_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  group('Regeln', () {
    KlebeladeSpiel neu() => KlebeladeSpiel(klebeladeSzene);

    Klebeding? warte(KlebeladeSpiel s, double sekunden) {
      Klebeding? was;
      for (var i = 0; i < sekunden * 60; i++) {
        was = s.schritt(1 / 60) ?? was;
      }
      return was;
    }

    /// Zieht langsam, bis der Strich im Schlitz liegt.
    void zieh(KlebeladeSpiel s) {
      for (var i = 0; i < 200 && s.ort.abs() > 0.3; i++) {
        s.ziehe(-0.25, 15);
      }
    }

    test('nur das nächste Stück lässt sich nehmen', () {
      final s = neu();
      expect(s.nimm(4), Klebeding.frueh);
      expect(s.hand, isNull);
      expect(s.nimm(0), Klebeding.genommen);
      expect(s.ort, greaterThan(10));
      expect(s.nimm(1), isNull);
    });

    test('geschnitten wird erst, wenn der Strich im Schlitz liegt', () {
      final s = neu()..nimm(0);
      expect(s.schneide(), Klebeding.daneben);
      expect(s.phase, Klebephase.zieht);
      zieh(s);
      expect(s.trifft, isTrue);
      expect(s.schneide(), Klebeding.geschnitten);
      expect(s.reibe(5), isNull);
      warte(s, 0.5);
      expect(s.reibe(5), isNull);
      expect(s.reibe(KlebeladeSpiel.reiben), Klebeding.klebt);
      expect(warte(s, 3), Klebeding.weiter);
      expect(s.stand, 1);
    });

    test('mit der glänzenden Seite nach oben geht nichts', () {
      final s = neu()..stand = 1;
      expect(s.nimm(1), Klebeding.genommen);
      final vorher = s.ort;
      expect(s.ziehe(-3, 20), Klebeding.verkehrt);
      expect(s.schneide(), Klebeding.verkehrt);
      expect(s.ort, vorher);
      expect(s.wende(), Klebeding.gedreht);
      expect(s.wende(), isNull);
      zieh(s);
      expect(s.schneide(), Klebeding.geschnitten);
    });

    test('das alte Band will langsam gezogen werden', () {
      final s = neu()
        ..stand = 4
        ..nimm(4);
      s.ziehe(-4, 20);
      final da = s.ort;
      expect(s.ziehe(-4, 90), Klebeding.zart);
      expect(s.ort, greaterThan(da));
      zieh(s);
      expect(s.trifft, isTrue);
    });

    test('losgelassen rutscht der Strich das letzte bisschen selbst', () {
      final s = neu()..nimm(0);
      s.ziehe(-s.ort + 0.7, 10);
      warte(s, 1);
      expect(s.ort, 0);
    });

    test('Tipps allein führen ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 80 && !s.geschafft; i++) {
        s.tipp();
        warte(s, 3);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180)), ('Kleines Handy', Size(360, 640))]) {
    testWidgets('$name: ziehen, schneiden, reiben', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, klebeladeSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Klebelade)) as dynamic, spiel = zustand.spiel as KlebeladeSpiel, plan = zustand.plan as Klebeplan, u = zustand.einheit as double;
      for (var n = 0; n < spiel.stuecke.length; n++) {
        expect(plan.karte(n).overlaps(plan.lade), isFalse);
      }
      expect(plan.zeiger.overlaps(Rect.fromCircle(center: plan.spule, radius: plan.radius)), isFalse);
      await t.tapAt(plan.karte(spiel.haken.indexOf(4)).center * u);
      await warte(t, 3);
      expect(find.text('Das kommt zuletzt.'), findsOneWidget);
      for (var n = 0; n < spiel.stuecke.length; n++) {
        await t.tapAt(plan.karte(spiel.haken.indexOf(n)).center * u);
        await warte(t, 5);
        expect(spiel.hand, n);
        if (spiel.verkehrt) {
          expect(find.text('Umdrehen, bitte.'), findsOneWidget);
          await t.tapAt(plan.heraus(const Offset(12, 0)) * u);
          await warte(t, 6);
          expect(spiel.verkehrt, isFalse);
        }
        if (n == 0) {
          // Zu früh geschnitten.
          final m = await t.startGesture(plan.heraus(Klebemaler.klinge) * u);
          await m.moveTo(plan.heraus(const Offset(0, 0)) * u);
          await m.up();
          await warte(t, 3);
          expect(find.text('Halt.'), findsOneWidget);
        }
        final g = await t.startGesture(plan.heraus(const Offset(15, 0)) * u);
        await g.moveBy(Offset(-2 * plan.mass * u, 0));
        for (var k = 0; k < 120 && spiel.ort.abs() > 0.3; k++) {
          // Auch das alte Band verträgt das.
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 9)));
          await g.moveBy(Offset(-math.min(0.24, spiel.ort) * plan.mass * u, 0));
          await t.pump(const Duration(milliseconds: 10));
        }
        await g.up();
        await warte(t, 3);
        expect(spiel.trifft, isTrue, reason: '$n: ${spiel.ort}');
        if (n.isEven) {
          final m = await t.startGesture(plan.heraus(Klebemaler.klinge) * u);
          for (final x in const [-3.0, 0.0, 3.0, 6.2]) {
            await m.moveTo(plan.heraus(Offset(x, -x)) * u);
            await t.pump(const Duration(milliseconds: 20));
          }
          await m.up();
        } else {
          await t.tapAt(plan.heraus(Klebemaler.klinge) * u);
        }
        expect(spiel.phase, Klebephase.klebt);
        await warte(t, 11);
        final r = await t.startGesture(plan.schlitz * u);
        for (var k = 0; k < 40 && spiel.phase == Klebephase.klebt; k++) {
          await r.moveBy(Offset((k.isEven ? 4 : -4) * plan.mass * u, 0));
          await t.pump(const Duration(milliseconds: 20));
        }
        await r.up();
        await warte(t, 3);
        expect(find.text(spiel.stuecke[n].gut), findsOneWidget);
        await warte(t, 60);
        expect(spiel.stand, n + 1);
      }
      await warte(t, 40);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('klebelade-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: nehmen, ziehen, schneiden', (t) async {
    await zeigeHandgriff(t, klebeladeSzene, groesse: const Size(1440, 810));
    final zustand = t.state(find.byType(Klebelade)) as dynamic, spiel = zustand.spiel as KlebeladeSpiel, plan = zustand.plan as Klebeplan;
    Future<void> hin(Offset ziel, [bool Function()? bis]) async {
      for (final (taste, weit) in [
        (LogicalKeyboardKey.arrowRight, () => ziel.dx - (zustand.zeiger as Offset).dx),
        (LogicalKeyboardKey.arrowLeft, () => (zustand.zeiger as Offset).dx - ziel.dx),
        (LogicalKeyboardKey.arrowDown, () => ziel.dy - (zustand.zeiger as Offset).dy),
        (LogicalKeyboardKey.arrowUp, () => (zustand.zeiger as Offset).dy - ziel.dy),
      ]) {
        if (weit() < 1.4) continue;
        await t.sendKeyDownEvent(taste);
        for (var i = 0; i < 160 && weit() > 1.4 && !(bis?.call() ?? false); i++) {
          await t.pump(const Duration(milliseconds: 16));
        }
        await t.sendKeyUpEvent(taste);
      }
    }

    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await warte(t, 1);
    await hin(plan.karte(spiel.haken.indexOf(0)).center);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 5);
    expect(spiel.hand, 0);
    await hin(plan.heraus(const Offset(20, 0)));
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    await hin(plan.heraus(const Offset(-24, 0)), () => spiel.ort < 0.6);
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 5);
    expect(spiel.trifft, isTrue, reason: '${spiel.ort}');
    await hin(plan.heraus(Klebemaler.klinge));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await warte(t, 2);
    expect(spiel.phase, Klebephase.klebt);
    await warte(t, 60);
  });
}
