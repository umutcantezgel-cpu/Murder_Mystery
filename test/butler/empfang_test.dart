// „Großer Empfang“: die Regeln in vielen ausgelosten Abenden, die Streiche und eine Partie über echte Tipper.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/butler/aufgabe.dart' show Seite;
import 'package:mordakte/butler/buehne.dart';
import 'package:mordakte/butler/gemeinsam/lauf.dart';
import 'package:mordakte/butler/gemeinsam/seite.dart';
import 'package:mordakte/butler/gemeinsam/tisch.dart';
import 'package:mordakte/butler/spielwerk.dart';
import 'package:mordakte/butler/streich.dart';
import 'package:mordakte/butler/vorrat.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/l10n/gen/app_localizations_en.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../alibi/tischgast.dart';
import '../bunterabend/mitspieler.dart' show zugFuer;
import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'koenner.dart' show dieneMit;

void main() {
  setUpAll(echteSchriften);
  final j = jsonDecode(File('content/butler/vorrat.json').readAsStringSync()) as Map<String, Object?>, v = Butlervorrat(j, 'de');
  const namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanna', 'Ida'];

  List<Object?> sitze(Iterable<int> wer) => ['sitz', for (final i in wer) ['p$i', namen[i]]];
  bool zug(Empfangstisch t, int wer, List<Object?> was) => t.wende((von: 'p$wer', was: was));
  Empfangstisch tisch(int n, {int saat = 3, (int, int) art = Empfangstisch.kurz, bool streiche = true}) {
    final t = Empfangstisch(vorrat: v);
    expect(zug(t, 0, sitze([for (var i = 0; i < n; i++) i])), isTrue);
    expect(zug(t, 0, ['los', saat, art.$1, art.$2, streiche, Empfangstisch.fassung()]), isTrue);
    return t;
  }

  /// Alle geben ab: `null` schläft, sonst geschafft und Tausendstel.
  void gibAb(Empfangstisch t, List<(bool, int)?> wie) {
    final nr = t.schritt;
    for (final (i, e) in wie.indexed) {
      if (e != null) expect(zug(t, i, ['fertig', nr, e.$1, e.$2]), isTrue);
    }
    if (wie.contains(null)) expect(zug(t, wie.indexWhere((e) => e != null), ['weiter', nr]), isTrue);
  }

  test('Zwei bis acht Leute: Jeder Empfang geht zu Ende, und jeder Punkt lässt sich nachzählen', () {
    for (var n = Empfangstisch.mindestens; n <= Empfangstisch.hoechstens; n++) {
      for (final art in [Empfangstisch.kurz, Empfangstisch.lang]) {
        final t = tisch(n, art: art, saat: n * 31), w = math.Random(n), gab = <String>[], zimmer = <int>[], hinten = <String>{};
        var zuege = 0, klingeln = 0, schritt = -1;
        while (t.laeuft) {
          expect(++zuege, lessThan(3000), reason: 'hier geht es nicht weiter');
          if (t.schritt != schritt) {
            schritt = t.schritt;
            expect(t.frist, inInclusiveRange(2, 120));
            if (t.phase == Empfangsphase.klingel) {
              klingeln++;
              if (!t.haupt) {
                gab.add(t.aufgabe);
                if (t.klingel == 0) zimmer.add(t.zimmer);
              }
            }
            if (t.phase == Empfangsphase.streich) {
              hinten.add(t.schelm!);
              expect(t.opfer, isNotEmpty);
              expect(t.opfer.any((d) => d.id == t.schelm), isFalse);
              expect(t.opfer.length, greaterThanOrEqualTo(math.min(2, n - 1)), reason: 'es gibt etwas auszusuchen');
              if (n > 4) expect(t.opfer, isNot(contains(t.rangfolge.lastWhere((d) => d.id != t.schelm))), reason: 'wer hinten liegt, hat Ruhe');
              expect(t.streichwahl.toSet().length, 3);
            }
          }
          final wer = w.nextInt(n), was = zugFuer(t, 'p$wer', w);
          expect(was == null || zug(t, wer, was), isTrue);
        }
        expect((klingeln, gab.length, gab.toSet().length), (art.$1 * art.$2 + 1, art.$1 * art.$2, art.$1 * art.$2));
        expect(zimmer.toSet().length, art.$1, reason: 'jeder Gang in einem anderen Zimmer');
        for (final d in t.leute) {
          expect(d.gespielt, klingeln);
          expect(d.punkte, inInclusiveRange(d.geschafft + d.flink + d.standhaft + d.gelungen, d.geschafft + 2 + d.flink + d.standhaft + d.gelungen));
        }
        expect(t.leute.fold(0, (s, d) => s + d.flink), lessThanOrEqualTo(klingeln));
      }
    }
  });

  test('Ein Punkt fürs Schaffen, einer fürs Tempo, und wer am schnellsten war, spielt jemandem einen Streich', () {
    final t = tisch(4), waehler = t.platz(t.waehler!)!;
    expect((t.phase, t.zurWahl.length, t.gang), (Empfangsphase.gang, 3, 0));
    expect(zug(t, (waehler + 1) % 4, ['zimmer', t.schritt, 0]), isFalse, reason: 'nur eine Person wählt');
    expect(zug(t, waehler, ['zimmer', t.schritt, 2]), isTrue);
    expect((t.phase, t.zimmer), (Empfangsphase.klingel, t.zurWahl[2]));
    expect(v.auftraege[t.aufgabe]!.zimmer!.index, t.zimmer);
    gibAb(t, [(true, 2000), (true, 1500), (false, 900), (true, 3000)]);
    expect(t.phase, Empfangsphase.hauben);
    expect([for (final d in t.leute) d.dazu], [1, 2, 0, 1]);
    expect(t.schelm, 'p1');
    expect(zug(t, 3, ['weiter', t.schritt]), isTrue);
    expect(t.phase, Empfangsphase.streich);
    // Cem liegt hinten und hat Ruhe. Sich selbst trifft man nicht.
    expect([for (final d in t.opfer) d.id], ['p0', 'p3']);
    final art = t.streichwahl.first.name;
    expect(zug(t, 1, ['streich', t.schritt, 'p2', art]), isFalse);
    expect(zug(t, 0, ['streich', t.schritt, 'p3', art]), isFalse);
    expect(zug(t, 1, ['streich', t.schritt, 'p0', 'erfunden']), isFalse);
    expect(zug(t, 1, ['streich', t.schritt, 'p0', art]), isTrue);
    expect((t.phase, t.klingel, t.anschlag!.wen), (Empfangsphase.klingel, 1, 'p0'));
    // Ada bleibt ruhig und bekommt dafür einen Punkt mehr.
    gibAb(t, [(true, 4000), (true, 2500), (true, 2000), (true, 2400)]);
    expect([for (final d in t.leute) d.dazu], [2, 1, 2, 1]);
    zug(t, 0, ['weiter', t.schritt]);
    expect([for (final d in t.opfer) d.id], isNot(contains('p0')), reason: 'niemanden trifft es zweimal hintereinander');
    zug(t, 2, ['streich', t.schritt, t.opfer.first.id, t.streichwahl.last.name]);
    final wen = t.platz(t.anschlag!.wen)!;
    gibAb(t, [for (var i = 0; i < 4; i++) (i != wen, 2000 + 200 * i)]);
    expect(t.abrechnung['p2']!.hereingelegt, isTrue);
    expect(t.leute[2].gelungen, 1);
  });

  test('Wer schläft oder geht, hält niemanden auf, und wer aufwacht, dient wieder mit', () {
    final t = tisch(3, streiche: false);
    zug(t, t.platz(t.waehler!)!, ['zimmer', t.schritt, 0]);
    gibAb(t, [(true, 1000), null, (true, 1200)]);
    expect((t.leute[1].schlaeft, t.leute[1].dazu, t.abrechnung.containsKey('p1')), (true, null, false));
    zug(t, 0, ['weiter', t.schritt]);
    expect(t.phase, Empfangsphase.klingel, reason: 'ohne Streiche geht es gleich weiter');
    expect(t.fehlen, [0, 2]);
    expect(zug(t, 1, ['da']), isTrue);
    expect(t.fehlen, [0, 1, 2]);
    gibAb(t, [(true, 1000), (true, 900), (true, 1200)]);
    // Cem geht, Dora kommt. Sie dient mit, sobald es wieder klingelt.
    zug(t, 0, ['weiter', t.schritt]);
    zug(t, 0, ['fertig', t.schritt, true, 1000]);
    zug(t, 1, ['fertig', t.schritt, true, 1000]);
    expect(t.phase, Empfangsphase.klingel);
    zug(t, 0, sitze([0, 1, 3]));
    expect(t.phase, Empfangsphase.hauben, reason: 'auf Cem wartet niemand mehr');
    expect((t.platz('p3'), t.leute[3].dazu), (3, null));
    // Allein ruht der Empfang.
    zug(t, 0, sitze([0]));
    expect((t.ruht, zug(t, 0, ['weiter', t.schritt])), (true, false));
  });

  test('Alle Geräte klingeln gleich, und gemächlich zu dienen ist beim Vergleichen kein Nachteil', () {
    final t = tisch(2), l = LDe();
    zug(t, t.platz(t.waehler!)!, ['zimmer', t.schritt, 1]);
    ({bool gut, int ms}) spiele(bool gemaechlich) {
      final lauf = Empfangslauf(t, l, ich: 'p0', gemaechlich: gemaechlich), w = Spielwerk(lauf, gemaechlich: gemaechlich);
      w.druck(0, const Offset(1, 1));
      expect(w.akt, Akt.brett, reason: 'beim Empfang blättert niemand vor');
      for (var i = 0; i < 4000 && w.akt != Akt.ende; i++) {
        w.tick(1 / 60);
        if (w.akt == Akt.spiel && w.plaetze.first.a!.t > 1 && w.plaetze.first.a!.offen) w.plaetze.first.a!.gut();
      }
      return lauf.ergebnis!;
    }

    final flott = spiele(false), sacht = spiele(true);
    expect((flott.gut, sacht.gut), (true, true));
    expect((flott.ms - sacht.ms).abs(), lessThan(60));
  });

  test('Auf der großen Bühne spielt niemand: Nichts geht daneben, und am Ende steht das Bild', () {
    final t = tisch(2);
    zug(t, t.platz(t.waehler!)!, ['zimmer', t.schritt, 1]);
    final lauf = Empfangslauf(t, LDe()), w = Spielwerk(lauf, zuschauer: true);
    for (var i = 0; i < 4000 && w.akt != Akt.ende; i++) {
      w.tick(1 / 60);
    }
    expect((w.akt, lauf.ergebnis, w.plaetze.first.entschieden), (Akt.ende, null, null));
  });

  test('Kopfüber drückt man da, wo man hinzeigt, und jeder Streich hat Namen und Satz', () {
    expect((Streich.kopf.pfeil(Seite.links), Streich.dunkel.pfeil(Seite.links)), (Seite.rechts, Seite.links));
    expect((Streich.kopf.heraus(const Offset(100, 150), 3) - const Offset(300, 250)).distance, lessThan(0.01));
    expect((Streich.puppe.heraus(const Offset(200, 200), 3) - const Offset(200, 200)).distance, lessThan(0.01));
    for (final l in [LDe(), LEn()]) {
      final saetze = {for (final s in Streich.values) ...[l.emp_streich_name(s.name), l.emp_trifft_dich(s.name, 'Ada'), l.emp_trifft(s.name, 'Ada', 'Ben')]};
      expect(saetze.length, 3 * Streich.values.length);
      expect(saetze, everyElement(isNotEmpty));
    }
  });

  testWidgets('Zu dritt über echte Tipper: Zimmer wählen, dienen, Hauben, Streich, bis zum Treppchen', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Empfangstisch>(g.runde, RundenKapitel.butler, () => Empfangstisch(vorrat: v))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.butler)),
      GoRoute(path: '/tisch', builder: (_, _) => EmpfangSeite(vorrat: v)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    Future<void> warte([int mal = 1]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
        await t.pump(const Duration(milliseconds: 40));
      }
    }

    Future<void> bis(bool Function() da, String was, [int mal = 2500]) async {
      for (var i = 0; i < mal && !da(); i++) {
        await warte();
      }
      expect(da(), isTrue, reason: was);
    }

    Finder knopf(String key) => find.byKey(ValueKey(key));
    Future<void> tippe(String key) async {
      await bis(() => knopf(key).evaluate().isNotEmpty, 'Knopf $key');
      await t.ensureVisible(knopf(key));
      await warte(2);
      await t.tap(knopf(key));
      await warte(2);
    }

    EmpfangTischState seite() => t.state(find.byType(EmpfangTisch));
    Empfangstisch meiner() => seite().tisch;
    await tippe('an-die-glocken');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.butler), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    await tippe('empfang-los');
    await bis(() => gaeste.every((g) => g.tisch.laeuft) && meiner().laeuft, 'es geht los');
    final ich = b.ben.ich, gesehen = <Empfangsphase>{};
    var geschafft = 0;
    while (meiner().laeuft) {
      final x = meiner(), schritt = x.schritt;
      gesehen.add(x.phase);
      await warte(3);
      switch (x.phase) {
        case Empfangsphase.gang when x.waehler == ich:
          await tippe('empfang-zimmer-1');
        case Empfangsphase.gang when x.waehler != null:
          expect(find.text(L.of(seite().context).emp_waehlt(x.diener(x.waehler!)!.name)), findsWidgets);
          gaeste.firstWhere((g) => g.id == x.waehler).ziehe('zimmer', 0);
        case Empfangsphase.klingel:
          final w = seite().werk!;
          expect(find.byType(Butlerbuehne), findsOneWidget);
          await dieneMit(t, w);
          await bis(() => meiner().ergebnisse.containsKey(ich), 'abgegeben');
          if (meiner().ergebnisse[ich]!.$1) geschafft++;
          await warte();
          expect(find.byType(Butlerbuehne), findsNothing);
          for (final (i, g) in gaeste.indexed) {
            g.ziehe('fertig', i == 0, 90000);
          }
        case Empfangsphase.streich when x.schelm == ich:
          final wen = x.opfer.first.id, was = x.streichwahl.last;
          await tippe('streich-${was.name}');
          await tippe('opfer-$wen');
          await bis(() => meiner().anschlag != null, 'der Streich gilt');
          expect((meiner().anschlag!.wen, meiner().anschlag!.was), (wen, was));
        // Hier geht es von selbst weiter. Das wartet der Test nur einmal ab.
        case Empfangsphase.gang || Empfangsphase.hauben when x.nr != 1:
          seite().zieh('weiter');
        default:
      }
      await bis(() => meiner().schritt > schritt, 'weiter nach ${x.phase.name}');
      await bis(() => gaeste.every((g) => g.tisch.schritt == meiner().schritt), 'überall gleich');
    }
    await warte(10);
    expect(gesehen, {Empfangsphase.gang, Empfangsphase.klingel, Empfangsphase.hauben, Empfangsphase.streich});
    expect(knopf('empfang-ende'), findsOneWidget);
    expect((meiner().diener(ich)!.geschafft, meiner().rangfolge.first.id, meta.butler.empfaenge), (geschafft, ich, 1));
    expect(meta.butler.gekonnt, greaterThan(5), reason: 'auch der Übungsraum merkt es sich');
    for (final g in gaeste) {
      expect([for (final p in g.tisch.rangfolge) (p.id, p.punkte)], [for (final p in meiner().rangfolge) (p.id, p.punkte)]);
    }
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
