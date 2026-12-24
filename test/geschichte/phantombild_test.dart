import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/abzeichen.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/geschichte/phantombild.dart';
import 'package:mordakte/meta/meta_store.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Ermittlungen alle;

  MetaStore meta(bool Function(String kapitel) welche) {
    final m = MetaStore.memory();
    for (final k in alle.kapitel.where(welche)) {
      m.schliesseErmittlung(k, sterne: 2, minuten: 50);
    }
    return m;
  }

  setUpAll(() async {
    alle = await Ermittlungen.verzeichnis();
    // Vor der Uhr der Seitentests laden.
    await Phantombild.mische(meta((k) => k.startsWith('ravensmoor')), 'ravensmoor');
  });

  test('In jeder Akte hat jeder Streifen genau ein richtiges Bild und genug andere', () async {
    final m = meta((_) => true);
    for (final reihe in {for (final k in alle.kapitel) Kartei.reiheVon(k)}) {
      final leute = (await Phantombild.bekannte(m, reihe))!;
      for (var samen = 0; samen < 6; samen++) {
        final runde = Phantombild.rundeAus(leute, math.Random(samen));
        expect(runde.length, Phantombild.gesichter);
        expect({for (final g in runde) g.wer.wer.name}.length, runde.length);
        for (final g in runde) {
          for (var i = 0; i < 4; i++) {
            final da = g.streifen[i], wer = g.wer.wer;
            expect(da[g.richtig[i]], wer.look);
            expect(da.length, greaterThanOrEqualTo(3), reason: '$reihe ${wer.name} Streifen $i');
            for (final (n, x) in da.indexed) {
              if (n != g.richtig[i]) expect(Phantombild.verschieden(x, wer.look, i), isTrue);
            }
          }
        }
      }
    }
  });

  test('Wer zu wenige kennt, bekommt keine Runde', () async {
    expect(await Phantombild.mische(meta((k) => k == 'geschichte_01'), 'geschichte'), isNull);
  });

  testWidgets('Alle Streifen richtig geschoben bringen das Abzeichen', (t) async {
    final m = meta((k) => k.startsWith('ravensmoor'));
    final runde = (await t.runAsync(() => Phantombild.mische(m, 'ravensmoor', zufall: math.Random(9))))!;
    final semantik = t.ensureSemantics();
    await zeigeImThema(t, (_) => PhantombildSeite(meta: m, reihe: 'ravensmoor', zufall: math.Random(9), onZu: () {}), ruhig: true);
    final pruefen = find.byKey(const ValueKey('phantom-pruefen'));
    for (var i = 0; i < 60 && pruefen.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 40));
    }
    for (final g in runde) {
      for (var i = 0; i < 4; i++) {
        for (var n = 0; n < Phantombild.auswahl; n++) {
          if (t.getSemantics(find.byKey(ValueKey('schiene-$i'))).value.contains('Bild ${g.richtig[i] + 1} von')) break;
          await t.tap(find.byKey(ValueKey('schieb-$i-rechts')));
          await t.pump();
        }
      }
      await t.tap(pruefen);
      await t.pump();
      expect(find.text('4 von 4 Streifen richtig'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('phantom-weiter')));
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('20 von 20 Streifen'), findsOneWidget);
    expect(m.phantomBeste, 20);
    expect(m.geschichteGetan(Abzeichen.phantom.tat), isTrue);
    expect(t.takeException(), isNull);
    semantik.dispose();
  });
}
