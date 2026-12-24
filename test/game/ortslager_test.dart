import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/ortslager.dart';
import 'package:mordakte/session/game_session.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

/// Am Abend blendet eine Seite in die nächste über, und jede hat ihre eigene Karte.
Widget _seite(GameSession s) => MaterialApp(
  theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
  home: AnimatedSwitcher(
    duration: const Duration(milliseconds: 500),
    child: GameView(key: ObjectKey(s), session: s, steuerung: false),
  ),
);

void main() {
  for (final browser in [false, true]) {
    testWidgets('Die nächste Seite des Abends übernimmt den fertigen Ort${browser ? ' (Browser)' : ''}', (t) async {
      Schonung.an = browser;
      addTearDown(() => Schonung.an = false);
      final daten = klassenDaten('ravensmoor');
      final eins = ProbeSzene(daten), zwei = ProbeSzene(daten), drei = ProbeSzene(daten);
      final spiele = <MordakteGame>[];
      Future<MordakteGame> zeige(GameSession s) async {
        await t.pumpWidget(_seite(s));
        for (var i = 0; i < 60; i++) {
          await t.pump(const Duration(milliseconds: 17));
        }
        return t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
      }

      Ortslager.oeffne();
      spiele.add(await zeige(eins));
      spiele.add(await zeige(zwei));
      // Außerhalb des Browsers wartet die zweite Seite nicht, sie baut selbst.
      expect([for (final g in spiele) g.szenenGebacken], [1, browser ? 0 : 1]);
      expect(spiele.last.szenenImSpeicher, {daten.szenario.id});

      await t.pumpWidget(const SizedBox());
      expect(Ortslager.belegt, isTrue);
      expect((await zeige(drei)).szenenGebacken, 0);
      await t.pumpWidget(const SizedBox());
      Ortslager.schliesse();
      expect(Ortslager.belegt, isFalse, reason: 'nach dem Abend bleibt nichts im Speicher');
      expect(t.takeException(), isNull);
      for (final s in [eins, zwei, drei]) {
        s.dispose();
      }
    });
  }

  testWidgets('Ohne Abend wirft jede Seite ihren Ort weg', (t) async {
    final s = ProbeSzene(klassenDaten('ravensmoor'));
    await t.pumpWidget(_seite(s));
    await t.pump(const Duration(milliseconds: 17));
    await t.pumpWidget(const SizedBox());
    expect(Ortslager.belegt, isFalse);
    s.dispose();
  });
}
