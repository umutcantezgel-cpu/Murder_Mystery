import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mordakte/app/router.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/geschichte/kartei.dart';
import 'package:mordakte/geschichte/wege.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../ermittlung/kapitel_test.dart' show spiele;

/// Löst [k] und trägt es ein, wie es die Kapitelseite tut.
ErmittlungsStand loese(MetaStore m, Kapitel k, Map<String, Fakt> mitgebracht, {int wahl = 0, Json? ab, bool mitschrift = true}) {
  final s = ErmittlungsStand(k, mitgebracht: mitgebracht, stand: ab);
  spiele(s, wahl: wahl);
  m.schliesseErmittlung(
    k.id,
    sterne: 2,
    minuten: 60,
    merker: s.neueMerker,
    verworfen: k.wahlMerker.difference(s.neueMerker),
    verlauf: mitschrift ? s.verlauf : null,
    wege: mitschrift ? {for (final x in s.merkmale) if (x.startsWith('wahl:')) x.substring(5)} : const {},
  );
  return s;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Ermittlungen alle;

  setUpAll(() async {
    alle = await Ermittlungen.verzeichnis();
    for (final id in ['blue_palm_01', 'blue_palm_02']) {
      await alle.lade(id, mitgenommen: const {});
    }
    await Wege.laden(MetaStore.memory(), ['blue_palm_01', 'blue_palm_02']);
  });

  test('An jeder Weggabelung kann man noch einmal abbiegen, und jeder Weg führt ans Ende', () async {
    var abzweige = 0;
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: const {});
      final m = MetaStore.memory();
      final erst = loese(m, g.kapitel, g.mitgebracht);
      for (final e in g.kapitel.wahlen) {
        final ab = ErmittlungsStand.abzweig(m.verlauf(id), e.id);
        if (ab == null) continue;
        for (var wahl = 1; wahl < e.wahl!.optionen.length; wahl++) {
          final s = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht, stand: ab);
          expect(s.offeneWahl?.id, e.id, reason: id);
          spiele(s, wahl: wahl);
          expect(s.zuEnde, isTrue, reason: '$id: nach ${e.id}=${e.wahl!.optionen[wahl].id} offen: ${[for (final z in s.ziele) if (!s.erreicht(z)) z.id]}');
          expect(s.merkmale, contains('wahl:${e.id}=${e.wahl!.optionen[wahl].id}'));
          s.dispose();
          abzweige++;
        }
      }
      erst.dispose();
    }
    expect(abzweige, greaterThan(100));
  });

  test('Beim zweiten Mal gilt nur noch die neue Entscheidung, gegangen bleiben beide Wege', () async {
    final g = await alle.lade('blue_palm_02', mitgenommen: const {});
    final k = g.kapitel, e = k.wahlen.first;
    String merker(int i) => e.wahl!.optionen[i].gibt.firstWhere((x) => x.startsWith('g_'));
    final m = MetaStore.memory();
    loese(m, k, g.mitgebracht);
    expect(m.merker, contains(merker(0)));
    loese(m, k, g.mitgebracht, wahl: 1, ab: ErmittlungsStand.abzweig(m.verlauf(k.id), e.id));
    expect(m.merker, contains(merker(1)));
    expect(m.merker, isNot(contains(merker(0))));
    final gabel = Wege.gabeln(k, m).first;
    expect(gabel.jetzt, e.wahl!.optionen[1].id);
    expect(gabel.gegangen, {for (final o in e.wahl!.optionen.take(2)) o.id});
    expect(m.doppelteWege, greaterThan(0));
  });

  test('Ohne Mitschrift verraten die Merker den Weg', () async {
    final g = await alle.lade('blue_palm_02', mitgenommen: const {});
    final m = MetaStore.memory();
    loese(m, g.kapitel, g.mitgebracht, wahl: 1, mitschrift: false);
    final gabel = Wege.gabeln(g.kapitel, m).first;
    expect((gabel.jetzt, gabel.offen), (g.kapitel.wahlen.first.wahl!.optionen[1].id, false));
  });

  test('Jede Folge zeigt auf ein späteres Kapitel derselben Akte', () {
    for (final MapEntry(key: merker, value: ziele) in alle.folgen.entries) {
      expect(ziele, isNotEmpty, reason: merker);
      expect({for (final z in ziele) Kartei.reiheVon(z)}.length, 1, reason: merker);
    }
  });

  testWidgets('Auf der Seite abbiegen führt zurück vor die Entscheidung', (t) async {
    final m = MetaStore.memory();
    late final Kapitel k;
    await t.runAsync(() async {
      final g = await alle.lade('blue_palm_02', mitgenommen: const {});
      k = g.kapitel;
      loese(m, k, g.mitgebracht);
    });
    final weg = GoRouter(initialLocation: '${Routes.geschichteWege}?kapitel=blue_palm_02', routes: [
      GoRoute(path: Routes.geschichteWege, builder: (_, s) => WegeSeite(kapitel: s.uri.queryParameters['kapitel'])),
      GoRoute(path: Routes.ermittlung, builder: (_, s) => Text('Kapitel ${s.pathParameters['nr']}')),
    ]);
    await zeigeImThema(t, (_) => ChangeNotifierProvider.value(value: m, child: Router.withConfig(config: weg)));
    final e = k.wahlen.first, knopf = find.byKey(ValueKey('abbiegen-${e.wahl!.optionen[1].id}'));
    for (var i = 0; i < 60 && knopf.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 40));
    }
    await t.ensureVisible(knopf);
    await t.pump();
    await t.tap(knopf);
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.text('Abbiegen'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Kapitel 02'), findsOneWidget);
    final s = ErmittlungsStand(k, stand: m.ermittlungsStand(k.id));
    expect(s.offeneWahl?.id, e.id);
    expect(t.takeException(), isNull);
  });
}
