import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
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

  testWidgets('Am PC spannt F den Faden, und keine Karte bleibt unter dem Blatt liegen', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    t.view
      ..physicalSize = const Size(1280, 720)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final alle = (await t.runAsync(Ermittlungen.verzeichnis))!;
    final g = (await t.runAsync(() => alle.lade('schlosskeller_03', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    final [a, b] = g.kapitel.schluesse.firstWhere((x) => x.aus.length == 2).aus.toList();
    s.uebernimm([for (final f in g.kapitel.fakten) if (!g.kapitel.schluesse.any((x) => x.gibt.contains(f.id))) f.id]);
    final ertraege = <Ertrag>[];
    await haenge(t, s, onErtrag: ertraege.add);
    Finder karte(String id) => find.byKey(ValueKey('wand-$id'));
    // Jede Karte aufschlagen: Sie liegt danach neben dem Blatt, nicht darunter.
    for (final f in s.notizbuch) {
      t.state<FallwandState>(wand).zeige(f.id);
      await t.pumpAndSettle();
      await t.tapAt(t.getCenter(karte(f.id)));
      await t.pumpAndSettle();
      expect(find.text(L.of(t.element(wand)).ermittlung_schliessen), findsOneWidget, reason: f.id);
      expect(t.getRect(karte(f.id)).right, lessThan(1280 - 560 + 8), reason: f.id);
      await t.tap(find.text(L.of(t.element(wand)).ermittlung_schliessen));
      await t.pumpAndSettle();
    }
    t.state<FallwandState>(wand).zeige(a);
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(karte(a)));
    await t.pumpAndSettle();
    await t.sendKeyEvent(LogicalKeyboardKey.keyF);
    await t.pumpAndSettle();
    expect(find.text(L.of(t.element(wand)).ermittlung_faden_wohin), findsOneWidget);
    t.state<FallwandState>(wand).zeige(b);
    await t.pumpAndSettle();
    await t.tapAt(t.getCenter(karte(b)));
    await t.pumpAndSettle(const Duration(milliseconds: 100));
    expect(ertraege, hasLength(1));
    debugDefaultTargetPlatformOverride = null;
  });
}
