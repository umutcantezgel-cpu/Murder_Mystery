import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/doppellupe.dart';
import 'package:mordakte/handgriffe/doppellupe.dart';
import 'package:mordakte/handgriffe/doppellupe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  /// Der erste Buchstabe [z] auf dem Blatt [seite], der diesen Fehler hat.
  int such(DoppellupeSpiel s, int seite, String z, [String? fehler]) => s.blaetter[seite].zeichen.indexWhere((x) => x.z == z && (fehler == null || x.fehler == fehler));

  group('Regeln', () {
    DoppellupeSpiel neu() => DoppellupeSpiel(doppellupeSzene);
    Lupending? leg(DoppellupeSpiel s, String z, [String? l, String? r]) {
      s
        ..lege(0, null)
        ..lege(1, null)
        ..lege(0, such(s, 0, z, l));
      return s.lege(1, such(s, 1, z, r));
    }

    test('jeder dritte Punkt hat ein Loch', () {
      final punkte = [for (final z in neu().blaetter[1].zeichen) if (z.z == '.') z.fehler];
      expect(punkte, ['', '', 'loch', '']);
    });

    test('gefragt wird nur bei zwei gleichen Buchstaben', () {
      final s = neu();
      expect(s.lege(0, such(s, 0, 'N')), Lupending.liegt);
      expect(s.gleiche(1), [for (final (i, z) in s.blaetter[1].zeichen.indexed) if (z.z == 'N') i]);
      expect(s.lege(1, such(s, 1, 'e')), Lupending.liegt);
      expect(s.antworte(true), isNull);
      expect(s.lege(1, such(s, 1, 'N')), Lupending.fragt);
      expect(s.lege(1, null), isNull);
      expect(s.phase, Lupenphase.sucht);
    });

    test('nur Buchstaben mit einem Fehler zählen', () {
      final s = neu();
      expect(leg(s, 'a'), Lupending.fragt);
      expect(s.antworte(false), Lupending.falsch);
      expect(s.phase, Lupenphase.fragt);
      expect(s.antworte(true), Lupending.gewoehnlich);
      expect(s.gefunden, isEmpty);
      expect(leg(s, 'e'), Lupending.fragt);
      expect(s.antworte(true), Lupending.gefunden);
      expect(leg(s, 'e'), Lupending.fragt);
      expect(s.antworte(true), Lupending.gewoehnlich);
      expect(leg(s, 'N'), Lupending.fragt);
      expect(s.antworte(true), Lupending.falsch);
      expect(s.antworte(false), Lupending.gefunden);
      expect(s.phase, Lupenphase.liest);
      expect(s.lies(1, 0), Lupending.daneben);
      expect(s.lies(0, 2), Lupending.gelesen);
      expect(s.geschafft, isTrue);
    });

    test('Tipps allein führen ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 20 && !s.geschafft; i++) {
        final (hin, _) = s.tipp();
        if (hin case (final seite, final n)?) s.lege(seite, n);
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    });
  });

  for (final (name, groesse) in const [('Handy', Size(390, 844)), ('Handy quer', Size(844, 390)), ('PC', Size(1440, 810)), ('Tablet', Size(820, 1180)), ('Kleines Handy', Size(360, 640))]) {
    testWidgets('$name: schieben, vergleichen, lesen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, doppellupeSzene, groesse: groesse, onFertig: (_) => fertig++);
      final zustand = t.state(find.byType(Doppellupe)) as dynamic, spiel = zustand.spiel as DoppellupeSpiel, plan = zustand.plan as Lupenplan, u = zustand.einheit as double;
      final glas = Rect.fromCircle(center: plan.mitte, radius: plan.radius);
      expect(glas.right, lessThan(plan.g.width));
      for (final r in plan.tasten) {
        expect(r.width, greaterThan(11));
        expect(r.right, lessThan(plan.g.width));
        // Keine Taste liegt unter dem Glas oder auf einem Blatt.
        for (final e in [r.topLeft, r.topRight, r.bottomLeft, r.bottomRight]) {
          expect((e - plan.mitte).distance, greaterThan(plan.radius + 1.5));
        }
        expect(plan.blatt.any((b) => b.overlaps(r)), isFalse);
      }
      Offset ort(int seite, int n) => (zustand.klein(seite, n) as Offset) * u;

      // Links angetippt, rechts mit dem Finger unter dem Glas zurechtgeschoben.
      await t.tapAt(ort(0, such(spiel, 0, 'e')));
      await warte(t, 10);
      expect(spiel.zeichen(0)?.z, 'e');
      await t.tapAt(ort(1, such(spiel, 1, 'e')));
      await warte(t, 10);
      expect(spiel.phase, Lupenphase.fragt);
      final g = await t.startGesture((plan.mitte + Offset(plan.radius * 0.6, plan.radius * 0.5)) * u);
      await g.moveBy(Offset(-plan.zoom * 0.62 * u, 0));
      await t.pump(const Duration(milliseconds: 20));
      expect(spiel.phase, Lupenphase.sucht);
      await g.moveBy(Offset(plan.zoom * 0.56 * u, 0));
      await g.up();
      await warte(t, 10);
      expect(spiel.zeichen(1)?.z, 'e');
      expect(spiel.phase, Lupenphase.fragt);

      // Die Naht lässt sich schieben, die Antwort bleibt offen.
      await t.dragFrom(plan.knopf(zustand.naht as double) * u, Offset(plan.weit * 2 * u, 0));
      await warte(t, 1);
      expect(zustand.naht as double, closeTo(plan.weit, 0.01));
      expect(spiel.phase, Lupenphase.fragt);
      await t.tapAt(plan.tasten[1].center * u);
      await warte(t, 2);
      expect(find.text('Sieh hin.'), findsOneWidget);
      await t.tapAt(plan.tasten[0].center * u);
      await warte(t, 2);
      expect(find.text('Beide hängen.'), findsOneWidget);

      await t.tapAt(ort(0, such(spiel, 0, 'N')));
      await warte(t, 10);
      await t.tapAt(ort(1, such(spiel, 1, 'N')));
      await warte(t, 10);
      await t.tapAt(plan.tasten[1].center * u);
      await warte(t, 2);
      expect(find.text('Eine Schwester.'), findsOneWidget);

      await t.tapAt(ort(1, 2));
      await warte(t, 2);
      expect(spiel.phase, Lupenphase.liest);
      await t.tapAt(ort(0, such(spiel, 0, 'H')));
      await warte(t, 2);
      await t.tapAt(ort(0, spiel.blaetter[0].zeichen.lastIndexWhere((z) => z.z == 'p')));
      await warte(t, 40);
      expect(spiel.fertig, isTrue);
      await t.tap(find.byKey(const Key('doppellupe-fertig')));
      await warte(t, 5);
      expect(fertig, 1);
    });
  }

  testWidgets('mit Tasten: Buchstaben antippen und antworten', (t) async {
    await zeigeHandgriff(t, doppellupeSzene, groesse: const Size(1440, 810));
    final zustand = t.state(find.byType(Doppellupe)) as dynamic, spiel = zustand.spiel as DoppellupeSpiel, plan = zustand.plan as Lupenplan;
    Future<void> hin(Offset ziel) async {
      for (final (taste, weit) in [
        (LogicalKeyboardKey.arrowRight, () => ziel.dx - (zustand.zeiger as Offset).dx),
        (LogicalKeyboardKey.arrowLeft, () => (zustand.zeiger as Offset).dx - ziel.dx),
        (LogicalKeyboardKey.arrowDown, () => ziel.dy - (zustand.zeiger as Offset).dy),
        (LogicalKeyboardKey.arrowUp, () => (zustand.zeiger as Offset).dy - ziel.dy),
      ]) {
        if (weit() < 0.5) continue;
        await t.sendKeyDownEvent(taste);
        for (var i = 0; i < 200 && weit() > 0.4; i++) {
          await t.pump(const Duration(milliseconds: 8));
        }
        await t.sendKeyUpEvent(taste);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 10);
    }

    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await warte(t, 1);
    await hin(zustand.klein(0, such(spiel, 0, 'e')) as Offset);
    expect(spiel.zeichen(0)?.z, 'e');
    await hin(zustand.klein(1, such(spiel, 1, 'e')) as Offset);
    expect(spiel.phase, Lupenphase.fragt);
    await hin(plan.tasten[0].center);
    expect(spiel.gefunden, hasLength(1));
    await warte(t, 60);
  });
}
