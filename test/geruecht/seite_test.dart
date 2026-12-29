// „Das Gerücht“ über echte Tipper: zu viert an eigenen Geräten und zu dritt an einem, das herumgeht.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/geruecht/geruecht_seite.dart';
import 'package:mordakte/geruecht/kritzelei.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/geruecht/teile.dart';
import 'package:mordakte/geruecht/tisch.dart';
import 'package:mordakte/geruecht/titelseite.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../tool/ermittlung/tasten.dart';
import '../alibi/tischgast.dart';
import '../bunterabend/mitspieler.dart' show vorratVonPlatte, zugFuer;
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'geruecht_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final vorrat = geruechtvorrat('de');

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

  testWidgets('Zu dritt an einem Gerät: Es wandert, jemand zeichnet mit dem Finger, und am Ende steht es in der Zeitung', (t) async {
    buehne(t);
    final meta = MetaStore.memory()..name = 'Ben', leute = vorratVonPlatte('de').alibi;
    meta.alibi.merkeTisch([for (final g in leute.leute.keys.take(3)) (g, leute.leute[g]!.name)], 3, meta.alibi.arten);
    await t.pumpWidget(app(meta, seite: GeruechtSeite(zurueck: '/', leute: leute, vorrat: vorrat)));
    await t.pump(const Duration(milliseconds: 400));
    final s = Geruechtspiel(t, vorrat, math.Random(4));
    await s.tippe('geruecht-los');
    await s.warte(4);
    expect((s.tisch.einGeraet, s.tisch.leute.length, s.tisch.zettel.single.weg.length), (true, 3, 4));
    // Solange das Gerät unterwegs ist, steht der Satz nirgends.
    expect(find.byType(Kritzelblatt), findsNothing);
    expect(find.text(vorrat.satz(s.tisch.zettel.single.anfang).toUpperCase()), findsNothing);
    await s.tippe('reihum-ich');
    expect(s.zeigt('kritzelblatt'), isTrue);
    // Ein Strich zu viel, weg damit, ein neuer in Rot.
    await s.zeichne([const Offset(0.2, 0.2), const Offset(0.8, 0.8)]);
    await s.zeichne([const Offset(0.8, 0.2), const Offset(0.2, 0.8)]);
    await s.tippe('strich-zurueck');
    await s.tippe('stift-1');
    await s.zeichne([const Offset(0.3, 0.5), const Offset(0.7, 0.5)]);
    await s.tippe('geruecht-gezeichnet');
    final bild = s.tisch.zettel.single.eintraege.single.bild!;
    expect([for (final x in bild.striche) x.farbe], [0, 1]);
    expect(bild.striche.last.punkte.last.dx, closeTo(0.7, 0.03));

    // Mittendrin hinaus und wieder herein.
    final vorher = s.tisch.schritt;
    s.seite.raus();
    await s.warte(4);
    await s.tippe('reihum-weiterspielen');
    await s.warte(4);
    expect(s.tisch.schritt, vorher);
    await s.spiele();
    expect((s.zeigt('geruecht-ende'), meta.geruecht.spiele), (true, 1));
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.geschafft != null, meta.stammrunde.lauf.halter), ('geruecht', true, null), reason: 'an einem Gerät gewinnen alle zusammen');
    expect(find.byType(Extrablatt), findsOneWidget);
    await s.tippe('geruecht-raus');
    await s.warte(8);
    expect(find.byType(Extrablatt), findsOneWidget, reason: 'die Titelseite liegt in der Mappe');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Zu viert an eigenen Geräten: Alle zeichnen zugleich, stimmen ab, und jede Person sieht nur, was sie soll', (t) async {
    buehne(t);
    final meta = MetaStore.memory()..name = 'Ben', w = math.Random(6);
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef()), ('Ida', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Geruechttisch>(g.runde, RundenKapitel.geruecht, () => Geruechttisch(vorrat.fassung))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.geruecht)),
      GoRoute(path: '/tisch', builder: (_, _) => GeruechtrundeSeite(vorrat: vorrat)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(app(meta, weg: weg));
    final s = Geruechtspiel(t, vorrat, w, netz: true);
    await s.tippe('in-die-kueche');
    await s.bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.geruecht), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await s.bis(() => gaeste.every((g) => g.tisch.sitze.length == 4), 'alle sitzen');
    await s.tippe('geruecht-los');
    await s.bis(() => gaeste.every((g) => g.tisch.laeuft) && s.tisch.laeuft, 'es geht los');
    final ich = b.ben.ich;
    while (s.tisch.laeuft) {
      final tisch = s.tisch, nr = tisch.schritt, phase = tisch.phase;
      for (final g in gaeste) {
        if (phase == Geruechtphase.lesen && tisch.leute[tisch.vorleser].id != g.id) continue;
        if (zugFuer(g.tisch, g.id, w) case final was?) g.folge.bestehe(was);
      }
      if (tisch.fehlen.contains(tisch.platz(ich))) await s.meinZug();
      await s.bis(() => s.tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == s.tisch.schritt), 'weiter nach $phase', () => 'ab $nr: ${[for (final x in [s.tisch, ...gaeste.map((g) => g.tisch)]) (x.schritt, x.fehlen, x.phase)]} ${gaeste.map((g) => (g.folge.laenge, g.folge.wartet, g.platz))}');
      expect(find.byType(Walzen).evaluate().isNotEmpty && find.byType(Kritzelblatt).evaluate().isNotEmpty, isFalse);
    }
    await s.warte(6);
    expect(s.zeigt('geruecht-ende'), isTrue);
    for (final g in gaeste) {
      expect([for (final p in g.tisch.rangfolge) (p.id, p.punkte)], [for (final p in s.tisch.rangfolge) (p.id, p.punkte)]);
    }
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });

  testWidgets('Mit Tasten: Stift nehmen, aufsetzen, ziehen, absetzen, weglegen', (t) async {
    buehne(t, const Size(1280, 720));
    final striche = <Kritzel>[];
    await t.pumpWidget(app(MetaStore.memory(), seite: Center(child: Material(child: Kritzelblatt(bild: Kritzelei.leer, breite: 400, farbe: 2, dick: 1, onStrich: striche.add)))));
    final n = Focus.of(t.element(find.byType(Listener).last));
    n.requestFocus();
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 50));
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(striche.single.punkte.first, const Offset(0.5, 0.5));
    expect(striche.single.punkte.last.dx, greaterThan(0.65));
    expect(striche.single.farbe, 2);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await t.pump();
    // Danach führen die Pfeile wieder von Knopf zu Knopf.
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 50));
    expect(striche.length, 1);
  });

  testWidgets('Am Controller: vom Weiterreichen übers Zeichnen bis zum Satz auf den Walzen, ohne einmal zu tippen', (t) async {
    buehne(t, const Size(1280, 800));
    Eingabe.pad.value = true;
    addTearDown(() => Eingabe.pad.value = false);
    final meta = MetaStore.memory(), leute = vorratVonPlatte('de').alibi;
    meta.alibi.merkeTisch([for (final g in leute.leute.keys.take(3)) (g, leute.leute[g]!.name)], 3, meta.alibi.arten);
    await t.pumpWidget(app(meta, seite: GeruechtSeite(zurueck: '/', leute: leute, vorrat: vorrat)));
    await t.pump(const Duration(milliseconds: 400));
    final s = Geruechtspiel(t, vorrat, math.Random(2));
    Future<void> druecke(String key) async {
      await s.bis(() => s.zeigt(key), 'Knopf $key');
      await s.warte(10);
      expect(await geheZu(t, find.byKey(ValueKey(key))), isTrue, reason: '$key ist mit dem Kreuz nicht zu erreichen: $wegBeschreibung');
      await taste(t, LogicalKeyboardKey.enter);
      await s.warte(3);
    }

    await druecke('geruecht-los');
    await druecke('reihum-ich');
    // Zum Blatt, Stift nehmen, aufsetzen, nach rechts ziehen, absetzen, weglegen.
    await druecke('kritzelblatt');
    await taste(t, LogicalKeyboardKey.enter);
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await s.warte(6, 50);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await taste(t, LogicalKeyboardKey.enter);
    await taste(t, LogicalKeyboardKey.escape);
    await druecke('stift-3');
    await druecke('dick-2');
    await druecke('geruecht-gezeichnet');
    expect(s.tisch.zettel.single.eintraege.single.bild!.striche.length, 1);
    await druecke('reihum-ich');
    for (var i = 0; i < 3; i++) {
      await druecke('teil-$i-5');
    }
    await druecke('geruecht-geraten');
    expect(s.tisch.phase, Geruechtphase.zeichnen);
    await t.pumpWidget(const SizedBox());
  });
}
