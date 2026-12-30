import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/statuen.dart';
import 'package:mordakte/handgriffe/statuen_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  StatuenSpiel neu() => StatuenSpiel(statuenSzene);
  List<(Statuenereignis, int)> lauf(StatuenSpiel s, double sekunden, double Function(int) weit) => [for (var i = 0; i < sekunden / 0.02; i++) ...s.schritt(0.02, weit)];
  int karteVon(StatuenSpiel s, int i) => s.karten.indexOf(i);

  group('Regeln', () {
    test('wer still steht, hat keine Karte und regt sich nie', () {
      final s = neu();
      expect({for (final i in s.karten) s.statuen[i].id}, {'nico', 'tazio', 'ginevra', 'fiammetta'});
      final wer = {for (final (w, i) in lauf(s, 60, (_) => 2)) if (w == Statuenereignis.regung) i};
      expect(wer, s.karten.toSet());
    });

    test('im Licht steht jeder still, und wer dabei ertappt wird, erstarrt', () {
      final s = neu();
      expect(lauf(s, 40, (_) => 0.5).where((e) => e.$1 == Statuenereignis.regung), isEmpty);
      var hell = false, erstarrt = 0;
      for (var k = 0; k < 4000; k++) {
        hell = s.regung.values.any((t) => t > 0.5);
        for (final (w, _) in s.schritt(0.02, (_) => hell ? 0.5 : 2)) {
          if (w == Statuenereignis.erstarrt) erstarrt++;
        }
      }
      expect(erstarrt, greaterThan(5));
      expect(s.regung.length, lessThanOrEqualTo(2));
    });

    test('die richtige Karte erkennt, die falsche zeigt, wer es wirklich ist', () {
      final s = neu(), i = s.karten.first, anders = s.statuen.indexWhere((x) => !x.zappelt);
      s
        ..waehleFigur(anders)
        ..waehleKarte(0);
      expect(s.schritt(0.02, (_) => 2), contains((Statuenereignis.falsch, anders)));
      expect((s.fehler, s.hebt, s.figur, s.karte), (1, anders, null, null));
      expect(s.gesehen, {anders});
      lauf(s, 4, (_) => 2);
      expect(s.hebt, null);
      s
        ..waehleKarte(0)
        ..waehleFigur(i);
      expect(s.erkannt, {i});
      s.waehleFigur(i);
      expect(s.figur, null);
    });

    test('mit Tipps kommt man immer durch', () {
      final s = neu();
      while (!s.geschafft) {
        s
          ..tipp()
          ..tipp();
        s.waehleKarte(karteVon(s, s.figur!));
        lauf(s, 1, (_) => 2);
      }
      lauf(s, 2, (_) => 2);
      expect((s.fertig, s.fehler, s.ergebnis.guete), (true, 0, 1));
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1280, 720))]) {
    testWidgets('$name: alle vier erkennen, einmal antippen, einmal ziehen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, statuenSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Statuen)) as dynamic, spiel = z.spiel as StatuenSpiel, u = z.einheit as double;
      Offset figur(int i) => ((z.fuesse as List<Offset>)[i] - Offset(0, 14 * (z.g as double))) * u;
      for (final (k, i) in spiel.karten.indexed) {
        final karte = (z.karten as List<Rect>)[k].center * u;
        if (k.isEven) {
          await t.tapAt(figur(i));
          await t.pump(const Duration(milliseconds: 60));
          await t.tapAt(karte);
        } else {
          final g = await t.startGesture(karte);
          await g.moveTo(Offset.lerp(karte, figur(i), 0.5)!);
          await t.pump(const Duration(milliseconds: 60));
          await g.moveTo(figur(i));
          await t.pump(const Duration(milliseconds: 60));
          await g.up();
        }
        await t.pump(const Duration(milliseconds: 100));
        expect(spiel.erkannt.length, k + 1);
      }
      expect(spiel.fehler, 0);
      for (var k = 0; k < 120; k++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.tap(find.byKey(const Key('statuen-fertig')));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Weiter').last);
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit Pfeiltasten und Leertaste', (t) async {
    await zeigeHandgriff(t, statuenSzene, groesse: const Size(1280, 720));
    final z = t.state(find.byType(Statuen)) as dynamic, spiel = z.spiel as StatuenSpiel;
    Future<void> halte(LogicalKeyboardKey k, bool Function() bis) async {
      if (bis()) return;
      await t.sendKeyDownEvent(k);
      for (var n = 0; n < 400 && !bis(); n++) {
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.sendKeyUpEvent(k);
    }

    for (final i in [...spiel.karten]) {
      final f = (z.fuesse as List<Offset>)[i];
      double x() => (z.licht as Offset).dx - f.dx;
      await halte(LogicalKeyboardKey.arrowRight, () => x() > -1);
      await halte(LogicalKeyboardKey.arrowLeft, () => x() < 1);
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump(const Duration(milliseconds: 40));
      expect(spiel.figur, i);
      for (var n = 0; n < 6 && spiel.karten[z.tastenkarte as int] != i; n++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump(const Duration(milliseconds: 40));
      expect(spiel.erkannt, contains(i));
    }
    expect(spiel.fehler, 0);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
