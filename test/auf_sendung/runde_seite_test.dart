import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/auf_sendung/runde_seite.dart';
import 'package:mordakte/auf_sendung/sendung_seite.dart';
import 'package:mordakte/auf_sendung/stueck.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';

/// Eine Folge an zwei Geräten über ein echtes Relais: aufteilen, ausprobieren, auf Sendung gehen, greifen.
void main() {
  setUpAll(Programm.laden);

  testWidgets('Das Studio teilt auf, am anderen Gerät liegt der eigene Teil, und ein Griff dort klingt hier', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = (await t.runAsync(Programm.laden))!;
    final b = (await t.runAsync(Bankrunde.starten))!, mira = b.gaeste.single.runde;
    int uhr() => t.binding.clock.now().millisecondsSinceEpoch;

    Future<void> bis(bool Function() da, String was) async {
      for (var i = 0; i < 80 && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(da(), isTrue, reason: was);
    }

    Future<void> zeige(Widget seite) => t.pumpWidget(ChangeNotifierProvider.value(
          value: MetaStore.memory(),
          child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), localizationsDelegates: L.localizationsDelegates, supportedLocales: L.supportedLocales, home: seite),
        ));

    b.ben.beginne(RundenKapitel.sendung(1));
    await bis(() => mira.kapitel?.id == RundenKapitel.sendungId(1), 'Mira erfährt, was gespielt wird');
    final post = <Map<String, Object?>>[];
    mira.beiFunk = (von, m) => post.add(m);
    List<Object?>? plan() => post.where((m) => m['plan'] != null).lastOrNull?['plan'] as List?;

    // Das Studio.
    await zeige(SendungsrundeSeite(onZu: () {}, uhr: uhr));
    await bis(() => plan()?.length == 2, 'Der Plan kommt an');
    expect(find.text('Mira'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('runde-ich')));
    await t.tap(find.byKey(const ValueKey('runde-ich')));
    await bis(() => plan()?.length == 1, 'Das Studio lässt Mira allein greifen');
    await t.ensureVisible(find.byKey(const ValueKey('runde-los')));
    await t.tap(find.byKey(const ValueKey('runde-los')));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(SendungSeite), findsOneWidget);
    await bis(() => post.any((m) => m['s'] != null), 'Der Stand kommt an');
    // Wer mittendrin geht, macht allen zu.
    await t.pumpWidget(const SizedBox());
    await bis(() => post.any((m) => m['zu'] != null), 'Das Ende kommt an');

    // Miras Gerät.
    Ermittlungsrunde.laufend.value = mira;
    final griffe = <List<Object?>>[];
    b.ben.beiFunk = (von, m) {
      if (m['da'] != null) b.ben.funke({'plan': [[mira.ich, 'Mira', p.folgen.first.tisch]], 'fern': 0, 'los': 0});
      if (m['h'] case final List<Object?> h) griffe.add(h);
    };
    await zeige(SendungsrundeSeite(key: const ValueKey('mira'), onZu: () {}, uhr: uhr));
    await bis(() => find.byKey(ValueKey('ding-${p.folgen.first.tisch.first}')).evaluate().isNotEmpty, 'Der eigene Teil liegt da');
    b.ben.funke({'plan': [[mira.ich, 'Mira', p.folgen.first.tisch]], 'fern': 0, 'los': 1});
    await bis(() => find.byType(SendungSeite).evaluate().isNotEmpty, 'Es geht los');
    await t.tap(find.byKey(ValueKey('ding-${p.folgen.first.tisch.first}')), warnIfMissed: false);
    await bis(() => griffe.isNotEmpty, 'Der Griff kommt im Studio an');
    expect(griffe.first.first, p.folgen.first.tisch.first);

    await t.pumpWidget(const SizedBox());
    Ermittlungsrunde.laufend.value = null;
    await t.runAsync(b.schliessen);
    await t.pump(const Duration(seconds: 4));
  });
}
