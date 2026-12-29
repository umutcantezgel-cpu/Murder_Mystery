import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/augenzeuge/gemeinsam/seite.dart';
import 'package:mordakte/augenzeuge/gemeinsam/tisch.dart';
import 'package:mordakte/augenzeuge/gesicht.dart';
import 'package:mordakte/augenzeuge/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'runde_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final roh = jsonDecode(File('content/augenzeuge/vorrat.json').readAsStringSync()) as Map<String, dynamic>;

  testWidgets('Ben spielt mit zwei anderen über echte Verbindungen, vom Treffen bis zur Siegerehrung', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    // Ole spielt auf Englisch mit.
    final mira = Zeugengast(b.gaeste[0].runde, Zeugenvorrat(roh, 'de')), ole = Zeugengast(b.gaeste[1].runde, Zeugenvorrat(roh, 'en')), gaeste = [mira, ole];

    Future<void> bis(bool Function() da, String was) async {
      for (var i = 0; i < 250 && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
        await t.pump(const Duration(milliseconds: 60));
      }
      expect(da(), isTrue, reason: was);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: was);
    }

    bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
    Future<void> tippe(String key) async {
      await bis(() => zeigt(key), 'Knopf $key');
      final wo = find.byKey(ValueKey(key));
      if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(wo);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.takeException(), isNull, reason: key);
    }

    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.augenzeuge)),
      GoRoute(path: '/tisch', builder: (_, _) => ZeugenrundeSeite(vorrat: Zeugenvorrat(roh, 'de'))),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await tippe('an-den-zug');
    expect(b.ben.gruppe.maxLeute, 8);
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.augenzeuge), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    await tippe('zeuge-los');
    final seite = t.state<ZeugenrundeTischState>(find.byType(ZeugenrundeTisch));
    await bis(() => gaeste.every((g) => g.tisch.laeuft) && seite.tisch.laeuft, 'es geht los');

    final w = math.Random(4), ich = b.ben.ich;
    var amFenster = 0, gebaut = 0;
    while (seite.tisch.laeuft) {
      final tisch = seite.tisch, nr = tisch.schritt, meiner = tisch.zeuge == ich;
      Future<void> weiter(String was) => bis(() => tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == tisch.schritt), was);
      switch (tisch.phase) {
        case Zeugenphase.zug when meiner:
          amFenster++;
          await tippe('zeuge-ab');
          await bis(() => zeigt('zeuge-gesehen'), 'der Zug ist vorbei');
          expect(find.text(seite.widget.vorrat!.vorgaben[tisch.vorgabe]), findsOneWidget);
          await tippe('zeuge-gesehen');
          await weiter('gesehen');
        case Zeugenphase.zug:
          expect(zeigt('zeuge-ab'), isFalse, reason: 'den Zug sieht nur eine Person');
          gaeste.firstWhere((g) => g.id == tisch.zeuge).ziehe('gesehen');
          await weiter('gesehen');
        case Zeugenphase.bauen:
          for (final g in gaeste.where((g) => g.id != tisch.zeuge)) {
            g.ziehe('bild', tisch.ziel.fast(w, 3).kennung);
          }
          if (!meiner) {
            gebaut++;
            for (final g in Griff.values) {
              await tippe('griff-${g.name}');
              await tippe('teil-${tisch.ziel[g]}');
            }
            await tippe('zeuge-fertig');
          }
          await weiter('alle Bilder sind da');
        case Zeugenphase.galerie:
          final runde = tisch.album.last;
          if (runde.zeuge != ich) expect(tisch.leute[tisch.platz(ich)!].dazu, Gesicht.hoechstens);
          await bis(() => zeigt('zeuge-weiter'), 'Galerie');
          for (final g in gaeste) {
            g.ziehe('fertig');
          }
          await tippe('zeuge-weiter');
          await weiter('nächster Zug');
        case Zeugenphase.ende:
          break;
      }
    }
    expect((amFenster, gebaut), (1, 2));
    await bis(() => zeigt('zeuge-ende'), 'Siegerehrung');
    expect(seite.tisch.rangfolge.first.name, 'Ben');
    expect((meta.augenzeuge.spiele, meta.augenzeuge.gehabt.length), (1, 3));
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.nameVon(meta.stammrunde.lauf.halter!)), ('augenzeuge', 'Ben'));
    for (final g in gaeste) {
      expect([for (final m in g.tisch.leute) m.punkte], [for (final m in seite.tisch.leute) m.punkte]);
    }
    await tippe('zeuge-nochmal');
    await bis(() => gaeste.every((g) => g.tisch.laeuft), 'Revanche');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
