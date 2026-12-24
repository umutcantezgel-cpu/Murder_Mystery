import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/app.dart';
import 'package:mordakte/app/app_state.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/geschichte/geschichte.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ermittlung/kapitel_test.dart' show spiele;
import '../schriften.dart';

void main() {
  late Ermittlungen alle;
  setUpAll(() async {
    await ladeSchriften();
    alle = await Ermittlungen.verzeichnis();
    await Geschichte.laden();
  });
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// Spielt [kapitel] in Gedanken durch und schließt es ab.
  Future<ErmittlungsStand> loese(MetaStore m, String kapitel) async {
    final g = await alle.lade(kapitel, mitgenommen: const {});
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    spiele(s);
    m.schliesseErmittlung(kapitel, sterne: 3, minuten: 40, protokoll: Kartei.mitschrift(g.kapitel, s.weiss));
    return s;
  }

  test('Auf der Karte steht, was gefragt wurde, das Neueste zuerst', () async {
    final m = MetaStore.memory()..name = 'Test';
    expect(await Kartei.laden(m, 'siegel'), isEmpty);
    await loese(m, 'siegel_01');
    final s = await loese(m, 'siegel_02');
    final karten = await Kartei.laden(m, 'siegel');
    expect(karten, isNotEmpty);
    for (final k in karten) {
      expect(k.wer.name, isNotEmpty);
      expect([for (final p in k.protokolle) p.nr], [for (final p in k.protokolle) p.nr]..sort((a, b) => b - a));
    }
    final themen = {for (final g in s.kapitel.gespraeche) for (final t in g.themen) if (s.gefragt(t)) t.frage};
    final fragen = {for (final k in karten) for (final p in k.protokolle) if (p.kapitel == 'siegel_02') for (final w in p.worte) if (!w.beweis) ?w.frage};
    expect(fragen, themen);
    expect(Kartei.kennt(m, alle.kapitel, 'siegel_03', karten.first.id), isTrue);
    expect(Kartei.kennt(m, alle.kapitel, 'siegel_03', 'niemand'), isFalse);
    expect(Kartei.kennt(m, alle.kapitel, 'siegel_01', karten.first.id), isFalse);
    // Mitten im Kapitel zählt nur, was davor war.
    expect({for (final k in await Kartei.laden(m, 'siegel', vor: 'siegel_02')) for (final p in k.protokolle) p.nr}, {1});
  });

  test('Auf der Karte steht keine Antwort, die noch niemand gegeben hat', () async {
    var mehrfach = 0;
    for (final id in alle.kapitel) {
      final k = await alle.lies(id);
      for (final g in k.gespraeche) {
        for (final (i, r) in g.reaktionen.indexed) {
          for (final f in r.fakten) {
            final andere = {
              for (final h in k.gespraeche.where((h) => h.person == g.person))
                for (final (n, q) in h.reaktionen.indexed)
                  if (q.fakten.contains(f)) '+${h.id}:$n:$f',
            };
            if (andere.length < 2) continue;
            mehrfach++;
            // Nur diese eine Antwort ist gefallen.
            final da = {'gruss:${g.id}', 'gezeigt:${g.person}:$f', 'reaktion:${g.id}:$i:$f'};
            expect(Kartei.mitschrift(k, da.contains).intersection(andere), {'+${g.id}:$i:$f'}, reason: '$id ${g.id}');
            // Ein älterer Stand kennt nur das Gespräch. Aus den anderen darf nichts herüberrutschen.
            final alt = Kartei.mitschrift(k, {'gruss:${g.id}', 'gezeigt:${g.person}:$f', ...g.wenn, ...r.wenn, ...r.gibt}.contains);
            expect(alt.intersection(andere).every((x) => x.startsWith('+${g.id}:')), isTrue, reason: '$id ${g.id}');
          }
        }
      }
    }
    expect(mehrfach, greaterThan(20));
  });

  test('Zu jedem Kapitel lassen sich die Karten schreiben', () async {
    final m = MetaStore.memory()..name = 'Test';
    // Ältere Spielstände haben keine Mitschrift.
    for (final k in alle.kapitel) {
      m.schliesseErmittlung(k, sterne: 1, minuten: 40);
    }
    for (final reihe in {for (final k in alle.kapitel) Kartei.reiheVon(k)}) {
      final karten = await Kartei.laden(m, reihe);
      expect({for (final k in karten) for (final p in k.protokolle) p.kapitel}, {for (final k in alle.kapitel) if (Kartei.reiheVon(k) == reihe) k}, reason: reihe);
    }
  });

  testWidgets('Karte ziehen, ein Protokoll aufschlagen, zurück in den Kasten', (t) async {
    t.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Future<void> warte() async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    final m = MetaStore.memory()..name = 'Test';
    for (final k in ['geschichte_01', 'siegel_01', 'siegel_02']) {
      m.schliesseErmittlung(k, sterne: 1, minuten: 40);
    }
    await t.pumpWidget(MordakteApp(app: AppState(meta: m, scenarios: const {}), initialLocation: '${Routes.geschichteKartei}?reihe=siegel'));
    await warte();
    final karte = find.byKey(const ValueKey('person-konrad'));
    expect(karte, findsOneWidget);
    await t.ensureVisible(karte);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(karte);
    await warte();
    expect(find.byKey(const ValueKey('protokoll-siegel_02')), findsOneWidget);
    expect(find.byKey(const ValueKey('wechsel-0')), findsOneWidget, reason: 'Das Neueste liegt offen');
    await t.tap(find.text('Kapitel 2'));
    await warte();
    expect(find.byKey(const ValueKey('wechsel-0')), findsNothing);
    await t.tap(find.byTooltip('Schließen'));
    await warte();
    expect(find.byType(KarteiAuszug), findsNothing);

    await t.ensureVisible(find.byKey(const ValueKey('reihe-geschichte')));
    await t.tap(find.byKey(const ValueKey('reihe-geschichte')));
    await warte();
    expect(find.byKey(const ValueKey('person-walter')), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 1));
  });
}
