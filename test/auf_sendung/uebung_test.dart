import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/regie.dart' show Sprecher;
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/auf_sendung/tisch.dart';
import 'package:mordakte/auf_sendung/uebung.dart';
import 'package:mordakte/auf_sendung/uebung_seite.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

void main() {
  late Programm p;
  late Zettel z;
  setUpAll(() async {
    p = await Programm.laden();
    z = await Zettel.laden();
  });

  test('zu jedem Ding gibt es drei Zettel, und jeder redet, der hier arbeitet', () {
    for (final d in Dinge.alle) {
      expect(z.rufe.where((r) => r.ding == d), hasLength(3), reason: d);
    }
    expect(z.rufe.map((r) => r.ding).toSet().difference(Dinge.alle.toSet()), isEmpty);
    expect([for (final r in z.reden) if (!p.ensemble.stimmen.containsKey(r.rolle) || r.text.de.isEmpty || r.text.en.isEmpty) r.text.de], isEmpty);
    expect([for (final r in z.rufe) if (Dinge.art(r.ding) != Dingart.tipp && r.mal > 1) r.ding], isEmpty, reason: 'Was läuft, zählt man nicht.');
  });

  testWidgets('fünfzig Griffe, dann drei Tassen Kaffee', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory();
    final u = Uebung(z, Sprecher.stumm(), uhr: () => t.binding.clock.now().millisecondsSinceEpoch, zufall: math.Random(5));
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp(locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: UebungSeite(programm: p, zettel: z, uebung: u, onZu: () {})),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(u.tisch.dinge, hasLength(4));
    await t.ensureVisible(find.byKey(const ValueKey('uebung-los')));
    await t.tap(find.byKey(const ValueKey('uebung-los')));
    final auf = <String>{};
    for (var i = 0; i < 20000 && u.lage != Lage.vorbei; i++) {
      await t.pump(const Duration(milliseconds: 60));
      auf.addAll(u.tisch.dinge);
      if (u.lage != Lage.ruf || i.isOdd) continue;
      if (u.punkte < 50) {
        await t.tap(find.byKey(ValueKey('ding-${u.ruf!.ding}')));
      } else if (u.tassen == 3) {
        final falsch = u.tisch.dinge.firstWhere((d) => d != u.ruf!.ding);
        await t.tap(find.byKey(ValueKey('ding-$falsch')));
        await t.pump(const Duration(milliseconds: 60));
        expect(u.statt, falsch);
      }
    }
    expect((u.punkte, u.tassen, u.tisch.dinge.length), (50, 0, Uebung.plaetze));
    expect(auf.length, 14, reason: 'Vier am Anfang, dann alle fünf Griffe etwas Neues.');
    await t.pump(const Duration(milliseconds: 100));
    expect(meta.uebungRekord, 50);
    expect(find.text('Flinke Finger'), findsOneWidget);
    expect(find.text('50 Griffe'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('uebung-nochmal')));
    await t.tap(find.byKey(const ValueKey('uebung-nochmal')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('uebung-los')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
