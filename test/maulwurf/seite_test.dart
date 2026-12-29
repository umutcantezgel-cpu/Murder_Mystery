// „Maulwurf im Haus“ über echte Tipper: an einem Gerät, das herumgeht, und zu fünft an eigenen.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/alibi/karte.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/maulwurf/maulwurf_seite.dart';
import 'package:mordakte/maulwurf/seite.dart';
import 'package:mordakte/maulwurf/tisch.dart';
import 'package:mordakte/maulwurf/vorrat.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/tischgast.dart';
import '../bunterabend/mitspieler.dart' show vorratVonPlatte;
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'maulwurf_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final vorrat = maulwurfvorrat('de'), alibi = vorratVonPlatte('de').alibi, tafel = Grossetafel(alibi, vorrat);

  void buehne(WidgetTester t, [Size groesse = const Size(360, 640)]) {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Widget app(MetaStore meta, {Widget? seite, GoRouter? weg}) => ChangeNotifierProvider.value(
    value: meta,
    child: weg != null
        ? MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg)
        : MaterialApp(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, home: seite),
  );

  testWidgets('Zum allerersten Mal: Es sitzen gleich genug Leute am Tisch', (t) async {
    buehne(t);
    await t.pumpWidget(app(MetaStore.memory(), seite: MaulwurfSeite(zurueck: '/', leute: alibi, vorrat: vorrat, saat: 8)));
    await t.pump(const Duration(milliseconds: 400));
    final s = Maulwurfspiel(t, math.Random(8));
    await s.tippe('maul-los');
    expect((s.tisch.leute.length, s.tisch.laeuft), (Maulwurftisch.mindestens, true));
  });

  testWidgets('Zu sechst an einem Gerät: Geheimes sieht nur, wer dran ist, und nach dem Bericht geht es an neue Orte', (t) async {
    buehne(t);
    final meta = MetaStore.memory();
    meta.alibi.merkeTisch([for (final g in tafel.leute.keys.take(6)) (g, tafel.leute[g]!.name)], 3, meta.alibi.arten);
    await t.pumpWidget(app(meta, seite: MaulwurfSeite(zurueck: '/', leute: alibi, vorrat: vorrat, saat: 8)));
    await t.pump(const Duration(milliseconds: 400));
    final s = Maulwurfspiel(t, math.Random(8));
    await s.tippe('maul-stufe-1');
    await s.tippe('maul-los');
    expect((s.tisch.einGeraet, s.tisch.leute.length, s.tisch.stufe, meta.maulwurf.stufe, meta.maulwurf.orte.length), (true, 6, 1, 1, 5));

    // Unterwegs steht nichts Geheimes auf dem Schirm, und ohne hinzusehen geht es nicht weiter.
    expect(find.byType(Geheimkarte), findsNothing);
    await s.tippe('reihum-ich');
    expect(find.byType(Geheimkarte), findsOneWidget);
    await s.tippe('maul-bescheid');
    expect(s.tisch.gemeldet, isEmpty);
    await s.halteKarte();
    await s.tippe('maul-bescheid');
    expect((s.tisch.gemeldet.length, s.zeigt('reihum-ich')), (1, true));

    // Mittendrin hinaus und wieder herein.
    s.seite.raus();
    await s.warte(4);
    // Inzwischen spielt eine kleinere Runde etwas anderes.
    meta.alibi.merkeTisch([('didi', 'Didi'), ('elfi', 'Elfi'), ('alwine', 'Alwine')], 3, meta.alibi.arten);
    await s.tippe('reihum-weiterspielen');
    await s.warte(4);
    expect((s.tisch.phase, s.tisch.gemeldet.length, s.seite.runde.anwesend.length), (Maulwurfphase.rollen, 1, 5));

    // Ist die Runde komplett, hat die Lampe das Gerät, ohne dass es jemand weiterreichen muss.
    while (s.tisch.phase == Maulwurfphase.rollen) {
      await s.meinZug();
    }
    expect((s.tisch.phase, s.seite.meineId, s.zeigt('reihum-ich')), (Maulwurfphase.wahl, s.tisch.leute[s.tisch.leiter].id, false));
    await s.spiele();
    expect((s.zeigt('maul-nochmal'), meta.maulwurf.spiele, meta.maulwurf.sterne), (true, 1, 3));
    final buch = meta.stammrunde.runden.single, gut = s.tisch.laterneSiegt!;
    expect((buch.spiel, buch.jeder), ('maulwurf', false));
    expect({for (final id in buch.sieger) meta.stammrunde.nameVon(id)}, {for (var i = 0; i < 6; i++) if (s.tisch.rollen[i].graebt != gut) s.tisch.leute[i].name});

    final orte = {...meta.maulwurf.orte};
    await s.tippe('maul-nochmal');
    await s.warte(4);
    expect(s.tisch.phase, Maulwurfphase.rollen);
    expect(meta.maulwurf.orte.length, 10);
    expect([for (final n in s.tisch.nachtbuch) vorrat.orte[n.ort].id].any(orte.contains), isFalse);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Zu fünft an eigenen Geräten: Alle sehen dasselbe, nur das Geheime nicht', (t) async {
    buehne(t);
    final meta = MetaStore.memory()..name = 'Ben', w = math.Random(3);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Ida', LookDef()), ('Uwe', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Maulwurftisch>(g.runde, RundenKapitel.maulwurf, () => Maulwurftisch(vorrat.fassung, vorrat.orte.length))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.maulwurf)),
      GoRoute(path: '/tisch', builder: (_, _) => MaulwurfrundeSeite(vorrat: vorrat)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(app(meta, weg: weg));
    final s = Maulwurfspiel(t, w, netz: true);
    await s.tippe('ins-buero');
    await s.bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.maulwurf), 'alle wissen, wohin');
    for (final g in gaeste.take(3)) {
      g.setzDich();
    }
    await s.bis(() => s.tisch.sitze.length == 4, 'vier sitzen');
    await s.tippe('maul-los');
    expect(s.tisch.laeuft, isFalse, reason: 'zu viert geht es noch nicht los');
    gaeste.last.setzDich();
    await s.bis(() => gaeste.every((g) => g.tisch.sitze.length == 5) && s.tisch.sitze.length == 5, 'alle sitzen');
    await s.tippe('maul-los');
    await s.bis(() => gaeste.every((g) => g.tisch.laeuft) && s.tisch.laeuft, 'es geht los');
    final ich = b.ben.ich;
    while (s.tisch.laeuft) {
      final tisch = s.tisch, nr = tisch.schritt, phase = tisch.phase;
      if (tisch.fehlen.contains(tisch.platz(ich))) await s.meinZug();
      for (final g in gaeste) {
        if (phase == Maulwurfphase.jagd && (s.tisch.phase != phase || g.platz != s.tisch.graeber.first)) continue;
        if (zugVon(g.tisch, g.id, w) case final was?) g.folge.bestehe(was);
      }
      await s.bis(() => s.tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == s.tisch.schritt), 'weiter nach $phase', () => '${[for (final x in [s.tisch, ...gaeste.map((g) => g.tisch)]) (x.schritt, x.fehlen, x.phase)]}');
      if (s.tisch.laeuft) expect(s.zeigt('reihum-ich'), isFalse);
    }
    await s.warte(6);
    expect((s.zeigt('maul-nochmal'), meta.maulwurf.spiele, meta.stammrunde.runden.single.jeder), (true, 1, true));
    for (final g in gaeste) {
      expect((g.tisch.laterneSiegt, g.tisch.gejagt), (s.tisch.laterneSiegt, s.tisch.gejagt));
    }
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
