import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/spiegellicht.dart';
import 'package:mordakte/handgriffe/spiegellicht_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  SpiegellichtSpiel neu() => SpiegellichtSpiel(spiegellichtSzene);
  List<Lichtding> lauf(SpiegellichtSpiel s, double sekunden) => [for (var i = 0; i < sekunden / 0.02; i++) ...s.schritt(0.02)];

  group('Regeln', () {
    test('schräg geht es um die Ecke, längs vorbei, quer zurück', () {
      const rechts = (1, 0), hinauf = (0, -1);
      expect([for (var l = 0; l < 4; l++) Stehspiegel.weiter(rechts, l)], [(1, 0), (0, -1), (-1, 0), (0, 1)]);
      expect([for (var l = 0; l < 4; l++) Stehspiegel.weiter(hinauf, l)], [(0, 1), (1, 0), (0, -1), (-1, 0)]);
    });

    test('am Anfang fällt das Licht auf niemanden, und jeder ist zu erreichen', () {
      final s = neu();
      expect((s.trifft, s.fertig), (null, false));
      for (final w in s.wand) {
        final x = neu();
        x.loese(w.id)!.forEach(x.stelle);
        expect(x.trifft?.id, w.id);
        final was = lauf(x, 4);
        expect(was, contains(Lichtding.gefunden), reason: w.id);
        expect(x.fertig, w.ziel, reason: w.id);
      }
      expect(s.loese('F')!.length, 7);
    });

    test('im Vorbeidrehen zählt nichts, erst wenn das Licht liegen bleibt', () {
      final s = neu();
      s.loese('F')!.forEach(s.stelle);
      expect(lauf(s, 0.1), isNot(contains(Lichtding.geschafft)));
      s.drehe(0);
      expect(lauf(s, 4), isNot(contains(Lichtding.geschafft)));
      expect(s.gesehen, isNot(contains('F')));
    });

    test('ein festgeschraubter Spiegel bleibt stehen', () {
      final s = neu(), i = s.spiegel.indexWhere((x) => x.fest), l = s.spiegel[i].lage;
      s.drehe(i);
      expect((s.spiegel[i].lage, s.drehungen), (l, 0));
      expect(lauf(s, 0.1), contains(Lichtding.sitzt));
    });

    test('mit Tipps kommt jeder ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 40 && !s.fertig; i++) {
        s.tipp();
        lauf(s, 2);
      }
      expect((s.fertig, s.ergebnis.guete), (true, 1));
    });

    test('in den Geschichten kommt das Licht zu jedem Wandspiegel, und nie von allein', () {
      for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
        final roh = f.readAsStringSync();
        if (!roh.contains('"spiegellicht"')) continue;
        void suche(Object? x) {
          if (x is Map) {
            if (x['handgriff'] == 'spiegellicht') {
              final s = SpiegellichtSpiel(x.cast());
              expect((s.trifft, s.wand.where((w) => w.ziel).length), (null, 1), reason: f.path);
              for (final w in s.wand) {
                expect(s.loese(w.id), isNotNull, reason: '${f.path}: ${w.name}');
              }
            }
            x.values.forEach(suche);
          } else if (x is List) {
            x.forEach(suche);
          }
        }

        suche(jsonDecode(roh));
      }
    });
  });

  for (final (name, groesse) in const [('hoch', Size(390, 844)), ('quer', Size(844, 390)), ('PC', Size(1280, 720))]) {
    testWidgets('$name: Spiegel antippen und herumziehen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, spiegellichtSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(Spiegellicht)) as dynamic;
      final spiel = z.spiel as SpiegellichtSpiel, u = z.einheit as double;
      Offset ort(int i) => (z.plan.ort(spiel.spiegel[i].x.toDouble(), spiel.spiegel[i].y.toDouble()) as Offset) * u;
      Future<void> warte(int n) async {
        for (var k = 0; k < n; k++) {
          await t.pump(const Duration(milliseconds: 20));
        }
      }

      await warte(10);
      // Ein Tipp dreht immer um ein Achtel, und jeder Spiegel ist einzeln zu treffen.
      for (final (i, s) in spiel.spiegel.indexed) {
        if (s.fest) continue;
        final l = s.lage;
        await t.tapAt(ort(i));
        await t.pump(const Duration(milliseconds: 40));
        expect(s.lage, isNot(l), reason: 'Spiegel $i');
      }
      final ziel = spiel.loese('F')!;
      for (final (n, e) in ziel.entries.indexed) {
        if (n == 1) {
          // Einer wird gezogen statt getippt.
          final w = (z.plan.lage(e.value) as int), g = await t.startGesture(ort(e.key));
          await t.pump(const Duration(milliseconds: 40));
          final arm = Offset.fromDirection(-w * 3.14159 / 4, 9 * u);
          await g.moveBy(arm * 0.6 - Offset(0, 0.4 * (z.plan.w as double) * u));
          await t.pump(const Duration(milliseconds: 40));
          await g.moveBy(arm * 0.4);
          await t.pump(const Duration(milliseconds: 40));
          await g.up();
          expect(spiel.spiegel[e.key].lage, e.value, reason: 'gezogen');
          continue;
        }
        for (var k = 0; k < 4 && spiel.spiegel[e.key].lage != e.value; k++) {
          await t.tapAt(ort(e.key));
          await t.pump(const Duration(milliseconds: 40));
        }
        expect(spiel.spiegel[e.key].lage, e.value, reason: 'Spiegel ${e.key}');
      }
      await warte(280);
      expect((spiel.fertig, t.takeException()), (true, null));
      await t.tap(find.byKey(const Key('spiegellicht-fertig')));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Weiter').last);
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit Pfeiltasten und Leertaste', (t) async {
    await zeigeHandgriff(t, spiegellichtSzene, groesse: const Size(1280, 720));
    final z = t.state(find.byType(Spiegellicht)) as dynamic;
    final spiel = z.spiel as SpiegellichtSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var k = 0; k < 400 && z.dingBei(z.zeiger as Offset) == null; k++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 300));
    expect(z.dingBei(z.zeiger as Offset), isNotNull);
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pump(const Duration(milliseconds: 60));
    expect(spiel.drehungen, 1);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
