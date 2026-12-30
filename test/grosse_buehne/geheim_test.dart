// Auf dem großen Bildschirm steht nie, was nur auf ein Handy gehört: nicht das gesuchte Wort, nicht der Ort auf den Karten,
// nicht der Satz auf den Zetteln und nicht die Lösung des Nachtportiers.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/alibi/gemeinsam/tisch.dart';
import 'package:mordakte/alibi/spiel.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/gesucht/gemeinsam/tisch.dart';
import 'package:mordakte/hotel/gemeinsam/tisch.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../bunterabend/mitspieler.dart';
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Ein Abend auf der Bühne verrät nichts', (t) async {
    SharedPreferences.setMockInitialValues({});
    rootBundle.clear();
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(1600, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    addTearDown(() => Buntertisch.probeprogramm = null);
    final vorrat = vorratVonPlatte('de'), w = math.Random(5);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Yusuf', LookDef())], alsBuehne: true)))!;
    final gaeste = [for (final g in b.gaeste) Buntgegner(g.runde, vorrat.regeln)];
    b.ben.beginne(RundenKapitel.spiel(RundenKapitel.bunterabend));
    Future<void> warte(int mal) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
        await t.pump(const Duration(milliseconds: 90));
      }
    }

    await warte(4);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: MetaStore.memory()..name = 'Bühne',
        child: MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: BunterabendSeite(vorrat: vorrat, sekunden: const Stream.empty())),
      ),
    );
    await warte(8);
    for (final g in gaeste) {
      g.setzDich();
    }
    await warte(12);
    Buntertisch.probeprogramm = const [Nummernart.gesucht, Nummernart.verhoer, Nummernart.geruecht, Nummernart.hotel];
    gaeste.first.folge.bestehe(['los', 4, 1, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, 'de', -1, 0]);
    await warte(8);

    /// Was gerade nur auf Handys stehen darf.
    List<String> geheim(Object? n) => switch (n) {
      final Fahndungstisch f when f.phase == Fahndungsphase.raten => [if (f.begriff case final i?) vorrat.gesucht.faecher[f.fach].begriffe[i]],
      final Alibitisch a when const {Alibiphase.karten, Alibiphase.fragen, Alibiphase.beraten, Alibiphase.stimmen}.contains(a.spiel?.phase) => [
        for (final o in [a.spiel!.r.ort, a.spiel!.r.anderer]) if (o != null) ...[vorrat.alibi.orte[o].wo, vorrat.alibi.orte[o].name],
      ],
      final Geruechttisch g when g.phase == Geruechtphase.zeichnen || g.phase == Geruechtphase.raten => [for (final z in g.zettel) vorrat.geruecht.satz(z.anfang)],
      final Gaestetisch h when h.phase == Spaetphase.fragen || h.phase == Spaetphase.letzte => [vorrat.hotel.zimmer[h.nr].loesung, vorrat.hotel.zimmer[h.nr].richtig],
      _ => const [],
    };

    final tisch = t.state<BunterabendTischState>(find.byType(BunterabendTisch)), geprueft = <String>{};
    Object? stand() => (tisch.tisch.schritt, tisch.tisch.nummer?.schritt);
    void schau() {
      final nummer = tisch.tisch.nummer, weg = geheim(nummer);
      if (weg.isEmpty) return;
      final zuSehen = [for (final r in t.widgetList<RichText>(find.byType(RichText))) r.text.toPlainText().toLowerCase()];
      for (final g in weg) {
        expect(zuSehen.where((x) => x.contains(g.toLowerCase())), isEmpty, reason: 'Auf der Bühne steht „$g“ (${tisch.tisch.art.name})');
      }
      geprueft.add(tisch.tisch.art.name);
    }

    for (var runde = 0; runde < 400 && tisch.tisch.laeuft; runde++) {
      final vorher = stand();
      await warte(3);
      schau();
      for (var i = 0; i < 60 && stand() == vorher; i++) {
        gaeste[i % gaeste.length].spiele(w);
        await warte(1);
      }
      if (stand() == vorher) await warte(80);
    }
    expect(geprueft, {'gesucht', 'verhoer', 'geruecht', 'hotel'});
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
    await t.pump(const Duration(seconds: 12));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
