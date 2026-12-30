import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/schwimmprobe.dart';
import 'package:mordakte/handgriffe/schwimmprobe_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

void main() {
  SchwimmprobeSpiel neu() => SchwimmprobeSpiel(schwimmprobeSzene);
  List<Schwimmding> lauf(SchwimmprobeSpiel s, double sekunden) => [for (var i = 0; i < sekunden / 0.02; i++) ...s.schritt(0.02)];

  group('Regeln', () {
    test('ohne Korken geht sie unter', () {
      final s = neu()..kurbele();
      final was = lauf(s, 10);
      expect(was, containsAll([Schwimmding.platsch, Schwimmding.schlecht]));
      expect((s.lage, s.fehler, s.stand), (Schwimmlage.sinkt, 1, 0));
    });

    test('die Korken gehören nach oben und auf die schwere Seite', () {
      final [patata, hauptmann, gondoliere] = neu().schwimmer;
      expect(Schwimmkoerper.probe(patata, {0, 1, 2, 3}), Schwimmlage.gut);
      expect(Schwimmkoerper.probe(patata, {0, 2, 4}), Schwimmlage.schief);
      // Der Säbel hängt links, die Laterne rechts.
      expect(Schwimmkoerper.probe(hauptmann, {0, 1, 2}), Schwimmlage.gut);
      expect(Schwimmkoerper.probe(hauptmann, {0, 1, 3}), Schwimmlage.schief);
      expect(Schwimmkoerper.probe(gondoliere, {0, 1, 3}), Schwimmlage.gut);
      expect(Schwimmkoerper.probe(gondoliere, {0, 1, 2}), Schwimmlage.schief);
    });

    test('was die Rechnung vorhersagt, geschieht auch im Zuber', () {
      for (final k in SchwimmprobeSpiel.loesungen(neu().puppe).take(4)) {
        final s = neu();
        k.forEach(s.stecke);
        s.kurbele();
        final was = lauf(s, 16);
        expect(was, containsAllInOrder([Schwimmding.platsch, Schwimmding.gut, Schwimmding.oben, Schwimmding.naechster]), reason: '$k');
        expect((s.stand, s.korken.length, s.fehler), (1, 0, 0));
      }
    });

    test('mehr Korken als im Korb gibt es nicht, aber man darf sie umstecken', () {
      final s = neu();
      [0, 1, 2, 3].forEach(s.stecke);
      expect(s.stecke(4), isFalse);
      s.trage(3, 5);
      expect(s.korken, {0, 1, 2, 5});
      s.stecke(0);
      expect((s.korken.length, s.uebrig), (3, 1));
    });

    test('mit Tipps kommt jeder ans Ziel', () {
      final s = neu();
      for (var i = 0; i < 60 && !s.geschafft; i++) {
        s.tipp();
        s.glimmt == null ? s.kurbele() : s.stecke(s.glimmt!);
        if (s.phase == Schwimmphase.senkt) lauf(s, 16);
      }
      lauf(s, 2);
      expect((s.fertig, s.fehler, s.ergebnis.guete), (true, 0, 1));
    });

    test('jede Puppe in den Geschichten kann schwimmen', () {
      for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
        final roh = f.readAsStringSync();
        if (!roh.contains('"schwimmprobe"')) continue;
        void suche(Object? x) {
          if (x is Map) {
            if (x['handgriff'] == 'schwimmprobe') {
              for (final p in SchwimmprobeSpiel(x.cast()).schwimmer) {
                expect(SchwimmprobeSpiel.loesungen(p).length, greaterThan(1), reason: '${f.path}: ${p.name}');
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
    testWidgets('$name: Korken ziehen, kurbeln, schwimmen', (t) async {
      var fertig = 0;
      await zeigeHandgriff(t, schwimmprobeSzene, groesse: groesse, onFertig: (_) => fertig++);
      final z = t.state(find.byType(SchwimmprobeSzene)) as dynamic;
      final spiel = z.spiel as SchwimmprobeSpiel, u = z.einheit as double;
      Future<void> warte(int n) async {
        for (var k = 0; k < n; k++) {
          await t.pump(const Duration(milliseconds: 20));
        }
      }

      for (var p = 0; p < 3; p++) {
        final ziel = SchwimmprobeSpiel.loesungen(spiel.puppe).first;
        for (final (i, tasche) in ziel.indexed) {
          if (i.isEven) {
            final g = await t.startGesture((z.korb as Offset) * u);
            await t.pump(const Duration(milliseconds: 60));
            await g.moveTo(Offset.lerp(z.korb as Offset, z.tasche(tasche) as Offset, 0.5)! * u);
            await t.pump(const Duration(milliseconds: 60));
            await g.moveTo((z.tasche(tasche) as Offset) * u);
            await t.pump(const Duration(milliseconds: 60));
            await g.up();
          } else {
            await t.tapAt((z.tasche(tasche) as Offset) * u);
          }
          await t.pump(const Duration(milliseconds: 60));
        }
        expect(spiel.korken, ziel, reason: 'Puppe $p');
        await t.tapAt((z.kurbel as Offset) * u);
        await warte(700);
        expect(spiel.stand, p + 1);
      }
      expect(t.takeException(), isNull);
      await t.tap(find.byKey(const Key('schwimmprobe-fertig')));
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Weiter').last);
      expect(fertig, 1);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 9));
    });
  }

  testWidgets('mit Pfeiltasten und Leertaste', (t) async {
    await zeigeHandgriff(t, schwimmprobeSzene, groesse: const Size(1280, 720));
    final z = t.state(find.byType(SchwimmprobeSzene)) as dynamic;
    final spiel = z.spiel as SchwimmprobeSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    for (var k = 0; k < 400 && z.dingBei(z.zeiger as Offset) == null; k++) {
      await t.pump(const Duration(milliseconds: 20));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    await t.pump(const Duration(milliseconds: 300));
    if (z.dingBei(z.zeiger as Offset) is int) {
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pump(const Duration(milliseconds: 60));
      expect(spiel.korken, isNotEmpty);
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 9));
  });
}
