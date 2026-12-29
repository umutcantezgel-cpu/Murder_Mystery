import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/augenzeuge/augenzeuge_seite.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stammrunde/melden.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  testWidgets('Fünf Züge an einem Gerät, und wer heute im Hinterzimmer sitzt, steht mit im Buch', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory(), vorrat = Zeugenvorrat(jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>, 'de');
    meta.stammrunde.trageEin(tag: rundentag, stunde: 20, spiel: 'fremd', titel: 'Halma', leute: const [(name: 'Mia', look: LookDef()), (name: 'Ben', look: LookDef())], sieger: const [0]);
    final weg = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => AugenzeugeSeite(zurueck: '/', saat: 4, vorrat: vorrat))]);
    addTearDown(weg.dispose);
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    Finder k(String key) => find.byKey(ValueKey(key));
    Future<void> tippe(String key) async {
      for (var i = 0; i < 120 && k(key).evaluate().isEmpty; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.ensureVisible(k(key));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(k(key));
      await t.pump(const Duration(milliseconds: 400));
    }

    await tippe('zeuge-zeile-tisch');
    await tippe('zeuge-tisch-los');
    for (var zug = 0; zug < 5; zug++) {
      for (final knopf in ['zeuge-allein', 'zeuge-weitergegeben', 'zeuge-fertig', 'zeuge-weiter']) {
        await tippe(knopf);
      }
    }
    expect(k('zeuge-ende'), findsOneWidget);
    final r = meta.stammrunde.runden.last;
    expect((meta.stammrunde.runden.length, r.spiel, r.geschafft != null, r.leute.length), (2, 'augenzeuge', true, 2));
    expect(find.byType(Pokalzeile), findsOneWidget);
    expect(k('zur-stammrunde'), findsOneWidget);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
