import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/alibi/gemeinsam/seite.dart' show AlibirundeTisch, AlibirundeTischState;
import 'package:mordakte/augenzeuge/gemeinsam/seite.dart' show ZeugenrundeTisch, ZeugenrundeTischState;
import 'package:mordakte/bunterabend/monokel.dart';
import 'package:mordakte/bunterabend/nummer.dart';
import 'package:mordakte/bunterabend/nummern/butler.dart';
import 'package:mordakte/bunterabend/nummern/tat.dart';
import 'package:mordakte/bunterabend/seite.dart';
import 'package:mordakte/bunterabend/tisch.dart';
import 'package:mordakte/bunterabend/torte.dart';
import 'package:mordakte/bunterabend/zwischen.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/kabinett/gemeinsam/seite.dart' show WettrundeTisch, WettrundeTischState;
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart' show MetaStore;
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/geruecht/seite.dart';
import 'package:mordakte/gesucht/gemeinsam/seite.dart';
import 'package:mordakte/hotel/gemeinsam/seite.dart';
import 'package:mordakte/unruh/runde.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../party_widgets/hilfe.dart';
import 'kleine_hilfe.dart';
import 'mitspieler.dart';
import '../butler/koenner.dart' as koenner;

void main() {
  setUpAll(echteSchriften);

  testWidgets('Ein ganzer bunter Abend zu dritt über echte Verbindungen, mit allen kleinen und fast allen großen Nummern', (t) => _abend(t));
  testWidgets('Der erste Abend hinter dem Vorhang, zu dritt über echte Verbindungen', (t) => _abend(t, staffel: true));
}

Future<void> _abend(WidgetTester t, {bool staffel = false}) async {
  SharedPreferences.setMockInitialValues({});
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('mordakte/geraet'), (_) async => null);
  t.view.physicalSize = const Size(360, 640);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final uhr = StreamController<void>.broadcast(sync: true);
  addTearDown(uhr.close);
  final meta = MetaStore.memory()..name = 'Ben', vorrat = vorratVonPlatte('de'), w = math.Random(6);
  final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
  // Ole spielt auf Englisch mit.
  final gaeste = [Buntgegner(b.gaeste[0].runde, vorrat.regeln), Buntgegner(b.gaeste[1].runde, vorratVonPlatte('en').regeln)];

  Future<void> bis(bool Function() da, String was, {int mal = 250, int ms = 60}) async {
    for (var i = 0; i < mal && !da(); i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(Duration(milliseconds: ms));
    }
    expect(da(), isTrue, reason: was);
    expect(t.takeException(), isNull, reason: was);
  }

  bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
  Future<void> tippe(String key) async {
    await bis(() => zeigt(key), 'Knopf $key');
    await t.pump(const Duration(milliseconds: 400));
    final wo = find.byKey(ValueKey(key));
    if (Scrollable.maybeOf(t.element(wo)) != null) await Scrollable.ensureVisible(t.element(wo), alignment: 0.5);
    await t.pump(const Duration(milliseconds: 60));
    await t.tap(wo);
    await t.pump(const Duration(milliseconds: 60));
    expect(t.takeException(), isNull, reason: key);
  }

  final weg = GoRouter(initialLocation: '/treffen', routes: [
    GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.bunterabend)),
    GoRoute(path: '/tisch', builder: (_, _) => BunterabendSeite(vorrat: vorrat, sekunden: uhr.stream)),
  ]);
  b.ben.beiKapitel = (_) => weg.go('/tisch');
  await t.pumpWidget(ChangeNotifierProvider.value(
    value: meta,
    child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
  ));
  await tippe('an-die-buehne');
  expect(b.ben.gruppe.maxLeute, 8);
  await bis(() => gaeste.every((g) => g.runde.kapitel?.id == RundenKapitel.bunterabend), 'alle wissen, wohin');
  for (final g in gaeste) {
    g.setzDich();
  }
  await bis(() => gaeste.every((g) => g.tisch.sitze.length == 3), 'alle sitzen');
  final seite = t.state<BunterabendTischState>(find.byType(BunterabendTisch)), ich = b.ben.ich;
  // Mit der Staffel zusammen kommt jede Art von großer Nummer vor. Die kleinen teilen sich dieser Test und reihum_test.
  final kennungen = [ich, for (final g in gaeste) g.id]..sort();
  final saat = Iterable<int>.generate(200000).firstWhere((s) {
    final p = (staffel ? Abendlaenge.staffel : Abendlaenge.normal).programm(3, math.Random(s)).toSet();
    return staffel ? p.containsAll([Nummernart.wette, Nummernart.unruh, Nummernart.hotel, Nummernart.fehlt, Nummernart.applaus]) : p.containsAll([Nummernart.gesucht, Nummernart.geruecht, Nummernart.zug, Nummernart.skizze, Nummernart.glas, Nummernart.monokel, Nummernart.butler]);
  });
  await bis(() => zeigt('bunt-los'), 'die Bühne');
  if (staffel) {
    await tippe('bunt-was-1');
    await bis(() => zeigt('folge-2'), 'die zwölf Abende');
    await tippe('folge-2');
    expect(find.textContaining(vorrat.staffel.folgen[1].titel), findsNothing, reason: 'der zweite Abend ist noch zu');
  }
  seite.ziehFrei(['los', saat, (staffel ? Abendlaenge.staffel : Abendlaenge.normal).index, 1, <String>[], <int>[], <int>[], <String>[], <int>[], vorrat.regeln.fassung, 'de', staffel ? 0 : -1, 0]);
  await bis(() => gaeste.every((g) => g.tisch.laeuft) && seite.tisch.laeuft, 'es geht los');
  expect([for (final p in seite.tisch.leute) p.id], kennungen);

  final gespielt = <Nummernart>{};
  while (seite.tisch.laeuft) {
    final tisch = seite.tisch, nr = tisch.schritt;
    Future<void> weiter(String was, {int mal = 250}) => bis(() => seite.tisch.schritt > nr && gaeste.every((g) => g.tisch.schritt == seite.tisch.schritt), was, mal: mal);
    switch (tisch.phase) {
      case Buntphase.kulisse when tisch.hinten != ich:
        await tippe('verdaechtig-1');
        for (final g in gaeste) {
          g.spiele(w);
        }
        // Erst wenn es auch am eigenen Gerät angekommen ist, kann jemand den Fund zeigen oder behalten.
        await bis(() => [tisch, for (final g in gaeste) g.tisch].every((t) => t.ort != null || t.schritt > nr), 'jemand sieht sich um');
        for (final g in gaeste) {
          g.spiele(w);
        }
        await weiter('zurück aus der Kulisse');
      case Buntphase.kulisse:
        await tippe('ort-${vorrat.staffel.folgen[0].orte[tisch.offeneOrte.first].ort.name}');
        await tippe(tisch.funde.length.isEven ? 'vorhang-zeigen' : 'vorhang-behalten');
        await weiter('Ben war hinter dem Vorhang');
        expect(tisch.funde.last.wer, ich);
      case Buntphase.verdacht:
        await tippe('verdaechtig-${tisch.fall!.tat}');
        await tippe('vorhang-klage');
        await bis(() => tisch.verdacht[ich] == tisch.fall!.tat, 'angeklagt');
        for (final g in gaeste) {
          g.spiele(w);
        }
        await weiter('alle haben jemanden in Verdacht');
      case Buntphase.ansage || Buntphase.aufloesung || Buntphase.tafel || Buntphase.vorspiel || Buntphase.fund || Buntphase.gestaendnis:
        for (final g in gaeste) {
          g.spiele(w);
        }
        await tippe('bunt-weiter');
        await weiter('weiter nach ${tisch.phase}');
      case Buntphase.zwischen:
        gespielt.add(tisch.art);
        for (final g in gaeste) {
          g.spiele(w);
        }
        switch (tisch.art) {
          case Nummernart.vonuns:
            await tippe('vonuns-1');
            expect(tisch.antworten[ich], 1);
          case Nummernart.glas:
            expect(zeigt('glas-gib'), isFalse, reason: 'erst schauen');
            await t.pump(const Duration(seconds: 8));
            await t.pump(const Duration(seconds: 1));
            await tippe('glas-gib');
            expect(tisch.antworten[ich], Glas.hoechstens ~/ 2);
          case Nummernart.zwoelf:
            await tippe('zwoelf-los');
            final ganz = (Umlauf(tisch.saat).sekunden * 1000).round();
            for (var ms = 0; ms < ganz - 400; ms += 100) {
              await t.pump(const Duration(milliseconds: 100));
            }
            await t.tap(find.byKey(const ValueKey('zwoelf-jetzt')));
            await t.pump();
            expect(tisch.antworten[ich], isNegative);
            expect(tisch.abstand(tisch.antworten[ich]!), lessThan(900));
          case Nummernart.butler:
            await bis(() => find.byType(Butlernummer).evaluate().isNotEmpty, 'das Klingelbrett');
            await koenner.dieneMit(t, t.state<ButlernummerState>(find.byType(Butlernummer)).werk!);
            await bis(() => tisch.antworten.containsKey(ich) || tisch.schritt > nr, 'achtmal geklingelt');
            if (tisch.antworten[ich] case final x?) expect(Klingelsturm.patzer(x), 0);
          case Nummernart.teilen:
            await teileTorte(t, schief: 15);
            expect(Torte.daneben(tisch.antworten[ich]!), lessThan(400));
          case Nummernart.fehlt:
            await findeWasFehlt(t);
            expect(tisch.antworten[ich], lessThan(1500));
          case Nummernart.monokel:
            await maleMonokel(t, ei: 0.04);
            expect(Monokel.daneben(tisch.antworten[ich]!), inInclusiveRange(30, 160));
          case Nummernart.applaus:
            await klatscheNach(t, daneben: 30);
            expect(tisch.antworten[ich], inInclusiveRange(10, 80));
          default:
            await tippe('tat-los');
            final haus = t.state<TatorthausState>(find.byType(Tatorthaus));
            var getippt = 0;
            for (var i = 0; i < 2000 && !tisch.antworten.containsKey(ich); i++) {
              await t.pump(const Duration(milliseconds: 40));
              if (haus.siehtDieb case final f?) {
                await t.tap(find.byKey(ValueKey('tat-fenster-$f')));
                getippt++;
              }
            }
            expect(getippt, Tatort.diebe);
            expect(tisch.antworten[ich], lessThan(5 * 200));
        }
        await weiter('alle haben ${tisch.art} beantwortet');
      case Buntphase.nummer:
        gespielt.add(tisch.art);
        final lauf = tisch.nummernlauf;
        var seit = 0, zuletzt = -1;
        await bis(() {
          if (seite.tisch.phase != Buntphase.nummer) return true;
          if (zuletzt != seite.tisch.nummernzuege.length) (seit, zuletzt) = (0, seite.tisch.nummernzuege.length);
          if (++seit > 200) fail('${tisch.art} hängt bei $zuletzt');
          for (final g in gaeste) {
            g.spiele(w);
          }
          // Ben spielt auf der Seite der Nummer mit, nicht auf unserer.
          final void Function(List<Object?>) zieh = switch (tisch.art) {
            Nummernart.zug => t.state<ZeugenrundeTischState>(find.byType(ZeugenrundeTisch)).ziehFrei,
            Nummernart.wette => t.state<WettrundeTischState>(find.byType(WettrundeTisch)).ziehFrei,
            Nummernart.unruh => t.state<UnruhrundeTischState>(find.byType(UnruhrundeTisch)).ziehFrei,
            Nummernart.geruecht => t.state<GeruechtrundeTischState>(find.byType(GeruechtrundeTisch)).ziehFrei,
            Nummernart.gesucht => t.state<FahndungsrundeTischState>(find.byType(FahndungsrundeTisch)).ziehFrei,
            Nummernart.hotel => t.state<HotelrundeTischState>(find.byType(HotelrundeTisch)).ziehFrei,
            _ => t.state<AlibirundeTischState>(find.byType(AlibirundeTisch)).ziehFrei,
          };
          if (zugFuer(seite.tisch.nummer!, ich, w) case final was?) zieh(was);
          return false;
        }, '${tisch.art} läuft durch', mal: 5000);
        expect(seite.tisch.nummernlauf, lauf);
        await weiter('${tisch.art} ist zu Ende');
      case Buntphase.ende:
    }
  }
  if (!staffel) expect(gespielt.length, greaterThanOrEqualTo(8));
  await bis(() => zeigt('bunt-ende'), 'Schlussapplaus');
  expect(meta.bunterabend.abende, 1);
  expect([for (final r in meta.stammrunde.runden) r.spiel], ['bunterabend'], reason: 'die einzelnen Nummern zählen nicht für sich');
  expect(meta.bunterabend.gehabt, isNotEmpty);
  if (staffel) {
    expect((meta.bunterabend.gespielt(0), meta.bunterabend.richtig(0), meta.bunterabend.naechsteFolge(12)), (true, true, 1));
  } else {
    expect((meta.alibi.gehabt.isEmpty, meta.augenzeuge.gehabt.isEmpty), (false, false), reason: 'auch die großen Spiele merken sich, was dran war');
  }
  for (final g in gaeste) {
    expect([for (final p in g.tisch.leute) (p.punkte, p.siege, p.stimmen)], [for (final p in seite.tisch.leute) (p.punkte, p.siege, p.stimmen)]);
  }
  await tippe('bunt-nochmal');
  await bis(() => gaeste.every((g) => g.tisch.laeuft), 'Zugabe');
  await t.pumpWidget(const SizedBox());
  await t.runAsync(b.schliessen);
}
