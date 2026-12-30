import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/ermittlung/gemeinsam/lobby.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte/ermittlung/gemeinsam/zugfolge.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/puppenhaus/gemeinsam/lage.dart';
import 'package:mordakte/puppenhaus/gemeinsam/seite.dart';
import 'package:mordakte/puppenhaus/haeuser.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../geschichte/bank_hilfe.dart';
import '../schriften.dart';
import 'runde_hilfe.dart';

Map<String, Object?> _lies(String datei) => (jsonDecode(File('content/puppenhaus/$datei.json').readAsStringSync()) as Map).cast();

void main() {
  setUpAll(ladeSchriften);
  final welt = Puppenwelt.lies(_lies('haeuser'), _lies('naechte'));
  final codes = [for (final h in welt.haeuser) h.naechte[5]];
  List<int> unschuldig(int i) => [for (var p = 0; p < welt.nacht(codes[i])!.puppen; p++) if (p != welt.nacht(codes[i])!.dieb) p];

  test('Drei planen, knobeln reihum und bekommen Punkte', () {
    final d = Diebesrunde(lies: welt.nacht);
    bool zug(String von, List<Object?> was) => d.wende((von: von, was: was));
    expect(zug('a', ['plan', codes[0]]), isFalse, reason: 'noch kein Platz am Tisch');
    expect(zug('a', ['sitz', 'a', 'b', 'c']), isTrue);
    expect(zug('a', ['plan', 'Unfug']), isFalse);
    expect(zug('a', ['plan', codes[0]]), isTrue);
    expect(zug('a', ['plan', codes[1]]), isFalse, reason: 'nur eine Nacht je Person');
    expect(zug('a', const ['los']), isFalse, reason: 'allein gibt es nichts zu knobeln');
    expect(zug('c', ['plan', codes[1]]), isTrue);
    expect(d.phase, Diebesphase.planen);
    expect(zug('b', ['plan', codes[2]]), isTrue);
    expect((d.phase, d.jetzt.von), (Diebesphase.knobeln, 'a'));
    expect(d.knobler, ['b', 'c']);

    final u = unschuldig(0);
    expect(zug('a', ['richtig', 0]), isFalse, reason: 'die eigene Nacht kennt man');
    expect(zug('b', ['falsch', 0, d.jetzt.nacht.dieb]), isFalse);
    expect(zug('b', ['falsch', 0, u[0]]), isTrue);
    expect(zug('b', ['falsch', 0, u[0]]), isFalse);
    expect(zug('c', ['tipp', 0, u[0]]), isTrue);
    expect(zug('c', const ['richtig', 1]), isFalse);
    expect(zug('a', const ['zeit', 0]), isFalse, reason: 'die Uhr läuft erst, wenn jemand es hat');
    expect(zug('c', const ['richtig', 0]), isTrue);
    expect(d.punkte(0, 'c'), 0, reason: 'erst wenn alle fertig sind');
    expect(zug('b', const ['richtig', 0]), isTrue);
    expect(d.phase, Diebesphase.stand);
    // c: drei weniger ein Tipp, einer fürs Tempo. b: drei weniger ein Irrtum. a: ein falscher Verdacht.
    expect([for (final s in d.sitze) d.punkte(0, s)], [1, 2, 3]);

    for (final s in d.sitze) {
      expect(zug(s, const ['weiter', 0]), isTrue);
    }
    expect((d.phase, d.nr, d.jetzt.von), (Diebesphase.knobeln, 1, 'c'));
    expect(zug('a', const ['richtig', 1]), isTrue);
    expect(zug('a', const ['zeit', 1]), isTrue);
    expect([d.punkte(1, 'a'), d.punkte(1, 'b'), d.punkte(1, 'c')], [4, 0, 2]);

    // Jemand geht: Die anderen spielen weiter, und die geplante Nacht bleibt auf dem Tisch.
    zug('a', const ['weiter', 1]);
    zug('c', const ['weiter', 1]);
    expect(d.phase, Diebesphase.stand);
    expect(zug('a', const ['sitz', 'a', 'c']), isTrue);
    expect((d.phase, d.nr, d.jetzt.von, d.knobler.length), (Diebesphase.knobeln, 2, 'b', 2));
    zug('a', const ['richtig', 2]);
    zug('c', const ['richtig', 2]);
    zug('a', const ['weiter', 2]);
    zug('c', const ['weiter', 2]);
    expect(d.phase, Diebesphase.ende);
    expect(d.rangliste, ['a', 'c', 'b']);
    expect([for (final s in d.rangliste) d.gesamt(s)], [9, 8, 2]);
    for (final unsinn in <List<Object?>>[const [], const ['falsch', 2], const ['falsch', '2', 1], const ['sitz'], const ['weiter'], const ['tanze']]) {
      expect(zug('a', unsinn), isFalse, reason: '$unsinn');
    }
  });

  testWidgets('Alle ziehen im selben Augenblick, jede fünfte Nachricht geht verloren, und doch zählt jeder Zug', (t) async {
    final zufall = Random(7), geraete = <String, ({Zugfolge folge, Diebesrunde lage, void Function() hole})>{};
    for (final id in const ['a', 'b', 'c', 'd']) {
      final lage = Diebesrunde(lies: welt.nacht);
      var da = 0;
      late final Zugfolge folge;
      void hole() {
        folge.zuege.skip(da).forEach(lage.wende);
        da = folge.laenge;
      }

      folge = Zugfolge(
        ich: id,
        leitet: () => id == 'a',
        darf: (z) {
          hole();
          return lage.darf(z);
        },
        sende: (m) {
          for (final an in geraete.entries) {
            if (an.key == id || zufall.nextInt(5) == 0) continue;
            Timer(Duration(milliseconds: 20 + zufall.nextInt(120)), () => an.value.folge.empfange(id, (jsonDecode(jsonEncode(m)) as Map).cast()));
          }
        },
      )..addListener(hole);
      geraete[id] = (folge: folge, lage: lage, hole: hole);
    }
    // Der Puls sagt allen regelmäßig, wie weit die anderen sind.
    final puls = Timer.periodic(const Duration(seconds: 1), (_) {
      for (final g in geraete.values) {
        g.folge.sende({'hier': g.folge.stand});
      }
    });
    final alle = geraete.values.map((g) => g.lage), folgen = geraete.values.map((g) => g.folge).toList();
    folgen.first.ziehe(['sitz', ...geraete.keys]);
    await t.pump(const Duration(seconds: 6));
    for (final (i, f) in folgen.indexed) {
      f.bestehe(['plan', codes[i]]);
    }
    await t.pump(const Duration(seconds: 30));
    expect(alle.map((l) => l.phase).toSet(), {Diebesphase.knobeln});
    for (var nr = 0; nr < 4; nr++) {
      for (final (id, g) in geraete.entries.map((e) => (e.key, e.value))) {
        if (id == g.lage.jetzt.von) continue;
        g.folge
          ..bestehe(['falsch', nr, (g.lage.jetzt.nacht.dieb + 1) % g.lage.jetzt.nacht.puppen])
          ..bestehe(['richtig', nr]);
      }
      await t.pump(const Duration(seconds: 40));
      expect(alle.map((l) => (l.nr, l.phase)).toSet(), {(nr, Diebesphase.stand)});
      for (final f in folgen) {
        f.bestehe(['weiter', nr]);
      }
      await t.pump(const Duration(seconds: 30));
    }
    expect(alle.map((l) => l.phase).toSet(), {Diebesphase.ende});
    // Dreimal falsch verdächtigt je Nacht; wer knobelt, bekommt zwei Punkte und fürs Tempo einen mehr.
    expect(alle.first.rangliste.map(alle.first.gesamt).fold(0, (a, b) => a + b), 4 * (3 + 3 * 2 + 1));
    puls.cancel();
    await t.pump(const Duration(seconds: 5));
    for (final f in folgen) {
      f.dispose();
    }
  });

  testWidgets('Ben spielt mit zwei anderen über echte Verbindungen, vom Treffen bis zur Siegerehrung', (t) async {
    SharedPreferences.setMockInitialValues({});
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final meta = MetaStore.memory()..name = 'Ben';
    final b = (await t.runAsync(() => Bankrunde.starten(gaeste: const [('Mira', LookDef()), ('Ole', LookDef())])))!;
    final mira = Tischgast(b.gaeste[0].runde, welt), ole = Tischgast(b.gaeste[1].runde, welt);

    Future<void> bis(bool Function() da, String was) async {
      for (var i = 0; i < 200 && !da(); i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 60));
      }
      expect(da(), isTrue, reason: was);
      await t.pump(const Duration(milliseconds: 400));
    }

    bool zeigt(String key) => find.byKey(ValueKey(key)).evaluate().isNotEmpty;
    Future<void> tippe(String key) async {
      await bis(() => zeigt(key), 'Knopf $key');
      await t.ensureVisible(find.byKey(ValueKey(key)));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.byKey(ValueKey(key)), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 300));
    }

    final weg = GoRouter(initialLocation: '/treffen', routes: [
      GoRoute(path: '/treffen', builder: (_, _) => const GemeinsamSeite(ziel: RundenKapitel.puppenhaus)),
      GoRoute(path: '/tisch', builder: (_, _) => const PuppenrundeSeite()),
    ]);
    b.ben.beiKapitel = (_) => weg.go('/tisch');
    await t.pumpWidget(ChangeNotifierProvider.value(
      value: meta,
      child: MaterialApp.router(theme: buildMordakteTheme(), locale: const Locale('de'), supportedLocales: L.supportedLocales, localizationsDelegates: L.localizationsDelegates, routerConfig: weg),
    ));
    await tippe('ins-puppenhaus');
    await bis(() => mira.runde.kapitel?.id == RundenKapitel.puppenhaus && ole.runde.kapitel != null, 'alle wissen, wohin');
    mira.setzDich();
    ole.setzDich();
    await bis(() => mira.lage.sitze.length == 3 && ole.lage.sitze.length == 3, 'alle sitzen');

    // Ben plant über die Oberfläche: Haus wählen, irgendeinen Weg gehen, der ans Ziel führt.
    mira.ziehe(['plan', codes[0]]);
    await bis(() => ole.lage.abgegeben(mira.id), 'Miras Nacht');
    ole.ziehe(['plan', codes[1]]);
    await planeNacht(t, 'villa');
    await tippe('plan-fertig');
    await bis(() => mira.lage.phase == Diebesphase.knobeln && ole.lage.phase == Diebesphase.knobeln, 'es geht los');

    final von = {mira.id: mira, ole.id: ole};
    for (var nr = 0; nr < 3; nr++) {
      final dieb = mira.lage.jetzt.nacht.dieb, planer = mira.lage.jetzt.von;
      for (final g in von.values) {
        if (g.id != planer) {
          g.ziehe(['richtig', nr]);
          await bis(() => mira.lage.nr > nr || mira.lage.versuch(nr, g.id).platz != null, 'gelöst');
        }
      }
      if (planer != b.ben.ich) {
        await tippe('phaus-wer');
        await tippe('dieb-$dieb');
      }
      await bis(() => mira.lage.phase == Diebesphase.stand && ole.lage.phase == Diebesphase.stand, 'Zwischenstand $nr');
      for (final g in von.values) {
        g.ziehe(['weiter', nr]);
        await bis(() => mira.lage.bereit(g.id), 'bereit');
      }
      await tippe('runde-weiter');
      await bis(() => mira.lage.nr > nr || mira.lage.phase == Diebesphase.ende, 'nächste Nacht');
    }
    await bis(() => zeigt('runde-nochmal'), 'Siegerehrung');
    expect(find.text('Dieb unter Freunden'), findsOneWidget);
    // Der Abend steht im Buch der Stammrunde.
    expect((meta.stammrunde.runden.single.spiel, meta.stammrunde.runden.single.jeder), ('puppenhaus', true));
    expect({for (final m in meta.stammrunde.mitglieder) m.name}, {'Ben', 'Mira', 'Ole'});
    expect(t.takeException(), isNull);

    // Noch eine Runde: Alle fangen neu an.
    final lauf = b.ben.kapitel!.lauf;
    await tippe('runde-nochmal');
    await bis(() => zeigt('haus-villa') && mira.runde.kapitel!.lauf != lauf, 'neue Runde');
    await t.pumpWidget(const SizedBox());
    await t.runAsync(b.schliessen);
  });
}
