// „Hotel Sonderbar“ mit einem Gerät für jeden: die Regeln in vielen ausgelosten Nächten und eine Partie über echte Tipper.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/hotel/gemeinsam/seite.dart';
import 'package:mordakte/hotel/gemeinsam/tisch.dart';
import 'package:mordakte/hotel/gespraech.dart';
import 'package:mordakte/hotel/stand.dart';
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
import 'hotel_hilfe.dart';

void main() {
  setUpAll(echteSchriften);
  final v = hotelvorrat(), regeln = Gaestetisch.regeln(v);
  const namen = ['Ada', 'Ben', 'Cem', 'Dora', 'Emil', 'Fee', 'Gus', 'Hanna', 'Ida', 'Jon'];

  List<Object?> sitze(Iterable<int> wer) => ['sitz', for (final i in wer) ['p$i', namen[i]]];
  Gaestetisch tisch(int n, {int zimmer = 1, int saat = 3, Map<int, List<int>> kennt = const {}}) {
    final t = Gaestetisch(regeln);
    expect(t.wende((von: 'p0', was: sitze([for (var i = 0; i < n; i++) i]))), isTrue);
    for (final MapEntry(:key, :value) in kennt.entries) {
      expect(t.wende((von: 'p$key', was: ['kennt', ...value])), isTrue);
    }
    expect(t.wende((von: 'p0', was: ['los', saat, zimmer, t.fassung])), isTrue);
    return t;
  }

  bool zug(Gaestetisch t, int wer, List<Object?> was) => t.wende((von: 'p$wer', was: was));

  test('Zwei bis zehn Leute: Jede Nacht geht zu Ende, und jeder Punkt lässt sich nachzählen', () {
    for (var n = Gaestetisch.mindestens; n <= Gaestetisch.hoechstens; n++) {
      for (final zimmer in Gaestetisch.runden) {
        final t = tisch(n, zimmer: zimmer, saat: n * 31 + zimmer), w = math.Random(n * zimmer), dran = <int>{};
        var zuege = 0;
        expect(t.nacht.toSet().length, zimmer);
        while (t.laeuft) {
          expect(++zuege, lessThan(4000), reason: 'hier geht es nicht weiter');
          if (t.phase == Spaetphase.fragen) {
            dran.add(t.dran);
            expect(t.klingeln.containsKey(t.dran), isFalse, reason: 'wer es weiß, fragt nicht mehr');
            expect(t.angebot, isNotEmpty);
            expect(t.angebot.toSet().length, t.angebot.length);
            expect(t.angebot.every((f) => t.sichtbar(f) && !t.gefragt.any((g) => g.frage == f)), isTrue);
          }
          final wer = w.nextInt(n), was = zugFuer(t, 'p$wer', w);
          if (was != null) expect(zug(t, wer, was), isTrue);
        }
        expect(t.runde + 1, zimmer);
        for (final m in t.leute) {
          expect(m.punkte, inInclusiveRange(m.funde + m.richtige, m.funde + 6 * m.richtige));
        }
        if (zimmer == 5 && n < 6) expect(dran.length, n, reason: 'alle kommen dran');
      }
    }
  });

  test('Früh klingeln lohnt sich, und nach dem Klingeln ist man mit Fragen fertig', () {
    final t = tisch(3), erster = t.dran, zweiter = (erster + 1) % 3, dritter = (erster + 2) % 3;
    expect(zug(t, zweiter, ['frag', t.schritt, t.angebot.first]), isFalse, reason: 'nur wer dran ist, fragt');
    expect(zug(t, zweiter, ['tipp', 0, 0]), isFalse, reason: 'erst klingeln');
    expect(zug(t, zweiter, ['klingel', 0]), isTrue);
    expect(zug(t, zweiter, ['klingel', 0]), isFalse);
    expect(zug(t, zweiter, ['tipp', 0, 0]), isTrue);
    expect(zug(t, zweiter, ['tipp', 0, 1]), isFalse, reason: 'gesagt ist gesagt');
    expect(t.dran, erster);
    expect(zug(t, erster, ['frag', t.schritt, t.angebot.first]), isTrue);
    expect(t.dran, dritter, reason: 'wer geklingelt hat, wird übersprungen');
    // Zwei fragen weiter, bis es nichts mehr zu fragen gibt.
    while (t.phase == Spaetphase.fragen) {
      expect(zug(t, t.dran, ['frag', t.schritt, t.angebot.first]), isTrue);
    }
    expect(t.phase, Spaetphase.letzte);
    expect(t.gefragt.length, v.zimmer[t.nr].fragen.length, reason: 'jede Frage ist einmal gestellt');
    expect(t.funde.length, v.zimmer[t.nr].funde.length);
    expect(zug(t, erster, ['tipp', 0, 0]), isTrue);
    expect(zug(t, dritter, ['tipp', 0, 2]), isTrue);
    expect(t.phase, Spaetphase.aufloesung);
    expect([for (final i in [zweiter, erster, dritter]) t.leute[i].punkte - t.leute[i].funde], [6, 1, 0]);
    expect(t.leute.fold(0, (s, m) => s + m.funde), t.funde.length);
  });

  test('Was jemand am Tisch schon kennt, kommt zuletzt, und Zimmer neunundvierzig bleibt zu', () {
    final frei = {4, 11, 40}, t = tisch(3, zimmer: 3, kennt: {0: [for (var i = 0; i < 49; i++) if (!frei.contains(i) && i.isEven) i], 2: [for (var i = 0; i < 49; i++) if (!frei.contains(i) && i.isOdd) i]});
    expect(t.nacht.toSet(), frei);
    for (var saat = 0; saat < 200; saat++) {
      expect(tisch(2, zimmer: 5, saat: saat).nacht, isNot(contains(Hotelstand.letzter - 1)));
    }
  });

  test('Wer geht oder kommt, hält nichts auf', () {
    final t = tisch(4, zimmer: 3), weg = t.dran;
    t.wende((von: 'p${(weg + 1) % 4}', was: sitze([for (var i = 0; i < 4; i++) if (i != weg) i])));
    expect(t.dran == weg, isFalse);
    final andere = [for (var i = 0; i < 4; i++) if (i != weg) i];
    // Alle übrigen wissen es, die weggegangene Person hält nichts auf.
    for (final i in andere) {
      zug(t, i, ['klingel', 0]);
    }
    expect(t.phase, Spaetphase.letzte);
    for (final i in andere) {
      zug(t, i, ['tipp', 0, 0]);
    }
    expect((t.phase, t.leute[weg].dazu), (Spaetphase.aufloesung, null));
    // Jemand Neues kommt und fragt ab dem nächsten Zimmer mit.
    t.wende((von: 'p${andere.first}', was: sitze([...andere, 7])));
    expect(t.platz('p7'), isNull);
    expect(zug(t, andere.first, ['ohne', t.schritt]), isFalse, reason: 'erst selbst weiter, dann drängeln');
    for (final i in andere) {
      zug(t, i, ['bereit', t.schritt]);
    }
    expect((t.runde, t.platz('p7')), (1, 4));
    // Allein erzählt Herr Leise nicht weiter.
    t.wende((von: 'p${andere.first}', was: sitze([andere.first])));
    expect(t.ruht, isTrue);
    expect(zug(t, andere.first, ['klingel', 1]), isFalse);
  });

  testWidgets('Zu dritt über echte Tipper: fragen, klingeln, die Erklärung wählen, die Lösung lesen', (t) async {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
    t.view.physicalSize = const Size(360, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    final gaeste = [for (final g in b.gaeste) Tischgast<Gaestetisch>(g.runde, RundenKapitel.hotel, () => Gaestetisch(regeln))];
    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.hotel)),
      GoRoute(path: '/tisch', builder: (_, _) => HotelrundeSeite(vorrat: v)),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    Future<void> warte([int mal = 1]) async {
      for (var i = 0; i < mal; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 8)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> bis(bool Function() da, String was, [int mal = 200]) async {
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

    Gaestetisch meiner() => t.state<HotelrundeTischState>(find.byType(HotelrundeTisch)).tisch;
    Future<void> gleich() => bis(() => gaeste.every((g) => g.tisch.schritt == meiner().schritt && g.tisch.tipps.length == meiner().tipps.length && g.tisch.klingeln.length == meiner().klingeln.length), 'überall gleich');
    await tippe('an-die-rezeption');
    await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.hotel), 'alle wissen, wohin');
    for (final g in gaeste) {
      g.setzDich();
    }
    await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
    await tippe('spaet-los');
    await bis(() => gaeste.every((g) => g.tisch.laeuft) && meiner().laeuft, 'es geht los');
    final ich = b.ben.ich;
    Tischgast<Gaestetisch> gast(int platz) => gaeste.firstWhere((g) => g.id == meiner().leute[platz].id);
    expect(meiner().zimmerzahl, 3);
    for (var runde = 0; runde < 3; runde++) {
      final meins = meiner().platz(ich)!, z = v.zimmer[meiner().nr];
      await bis(() => find.text(z.titel.toUpperCase()).evaluate().isNotEmpty || find.text(z.titel).evaluate().isNotEmpty, 'das Zimmer steht oben');
      expect(find.textContaining(z.loesung), findsNothing);
      // Zwei Runden lang wird gefragt, dann klingelt hier jemand.
      while (meiner().phase == Spaetphase.fragen && meiner().gefragt.length < 6) {
        final tisch = meiner(), nr = tisch.schritt, f = tisch.angebot.first;
        if (tisch.dran == meins) {
          await tippe('spaet-frage-$f');
        } else {
          expect(knopf('spaet-frage-$f'), findsNothing, reason: 'fragen darf nur, wer dran ist');
          gast(tisch.dran).ziehe('frag', f);
        }
        await bis(() => meiner().schritt > nr, 'die Frage ist gestellt');
        await gleich();
        await warte(3);
        expect(find.textContaining(z.fragen[f].text), findsWidgets, reason: 'die Frage hören alle');
        expect(knopf('spaet-antwort'), findsOneWidget);
      }
      await tippe('spaet-klingel');
      await bis(() => meiner().klingeln.containsKey(meins), 'geklingelt');
      expect(meiner().klingeln[meins], 6);
      final stelle = Gespraech(z).erklaerungen.indexOf(runde == 1 ? 2 : 0);
      await tippe('spaet-erklaerung-$stelle');
      await tippe('spaet-sagen');
      await bis(() => meiner().tipps.containsKey(meins), 'gesagt');
      await gleich();
      await warte(3);
      expect(knopf('spaet-abgegeben'), findsOneWidget);
      expect(knopf('spaet-klingel'), findsNothing);
      for (final (i, g) in gaeste.indexed) {
        g.folge.bestehe(['klingel', runde]);
        await bis(() => meiner().klingeln.length == 2 + i, 'es klingelt');
        await gleich();
      }
      for (final (i, g) in gaeste.indexed) {
        g.folge.bestehe(['tipp', runde, i]);
        await bis(() => meiner().tipps.length == 2 + i, 'gesagt');
        await gleich();
      }
      await bis(() => meiner().phase == Spaetphase.aufloesung, 'die Lösung');
      await warte(4);
      expect(find.text(z.loesung), findsOneWidget);
      expect(meta.hotel.erzaehlt(z.nummer), isTrue);
      final nr = meiner().schritt;
      await tippe('spaet-weiter');
      for (final g in gaeste) {
        g.ziehe('bereit');
      }
      await bis(() => meiner().schritt > nr, 'weiter');
      await gleich();
    }
    await warte(6);
    expect(meiner().phase, Spaetphase.ende);
    expect(knopf('spaet-ende'), findsOneWidget);
    final ben = meiner().leute[meiner().platz(ich)!];
    expect((ben.richtige, ben.punkte), (2, ben.funde + 2 * Gaestetisch.wertNach(6)));
    for (final g in gaeste) {
      expect([for (final p in g.tisch.rangfolge) (p.id, p.punkte)], [for (final p in meiner().rangfolge) (p.id, p.punkte)]);
    }
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
