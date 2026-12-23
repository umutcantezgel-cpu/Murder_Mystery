import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/ermittlung/wand.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';
import 'kapitel_test.dart' show spiele;

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ladeSchriften();
  });

  final wand = find.byType(Fallwand);

  Future<void> haenge(WidgetTester t, ErmittlungsStand s, {double schrift = 1, void Function(Ertrag e)? onErtrag}) => zeigeImThema(
        t,
        (_) => Scaffold(
          body: NotizbuchFenster(key: ValueKey(s), stand: s, sprecher: (_) => null, merk: WandMerk(), onZu: () {}, onErtrag: onErtrag ?? (_) {}),
        ),
        schrift: schrift,
        ruhig: true,
      );

  testWidgets('In jedem Kapitel passt alles auf die Karten der Fallwand, auch bei großer Schrift', (t) async {
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!;
    for (final id in alle.kapitel) {
      final g = (await t.runAsync(() => alle.lade(id, mitgenommen: const {})))!;
      final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
      spiele(s);
      for (final schrift in [1.0, 1.3]) {
        await haenge(t, s, schrift: schrift);
        expect(t.takeException(), isNull, reason: '$id bei Schrift $schrift');
      }
    }
  });

  testWidgets('Ein Faden zwischen den richtigen Karten bringt den Gedanken, ein falscher reißt', (t) async {
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!;
    final g = (await t.runAsync(() => alle.lade('schlosskeller_03', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    final [a, b] = g.kapitel.schluesse.firstWhere((x) => x.aus.length == 2).aus.toList();
    final fremd = g.kapitel.fakten.map((f) => f.id).firstWhere((x) => x != a && !g.kapitel.schluesse.any((y) => y.aus.containsAll({a, x})));
    s.uebernimm([a, b, fremd]);

    final ertraege = <Ertrag>[];
    await haenge(t, s, onErtrag: ertraege.add);
    t.state<FallwandState>(wand).verbinde(a, fremd);
    await t.pumpAndSettle();
    expect(ertraege, isEmpty);
    expect(find.text(L.of(t.element(wand)).ermittlung_passt_nicht), findsOneWidget);

    t.state<FallwandState>(wand).verbinde(a, b);
    await t.pumpAndSettle();
    expect(ertraege, hasLength(1));
  });
}
