import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/input/action_button.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

void main() {
  testWidgets('Solange die Welt hinter dem Vorhang entsteht, gibt es nichts zu greifen', (t) async {
    Schonung.an = true;
    addTearDown(() {
      Schonung.an = false;
      MordakteGame.mitStandbild = true;
    });
    final s = ProbeSzene(klassenDaten('ravensmoor'));
    await t.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
      home: GameView(session: s),
    ));
    await t.pump(const Duration(milliseconds: 17));
    final spiel = t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    expect(spiel.bereit.value, isFalse);
    expect(find.byType(ActionButton).hitTestable(), findsNothing);
    expect(t.widget<Visibility>(find.ancestor(of: find.byType(ActionButton), matching: find.byType(Visibility)).first).visible, isFalse);
    await t.sendKeyEvent(LogicalKeyboardKey.keyE);
    expect(spiel.gehandelt.value, isFalse);

    // Das fertige Bild der Welt gibt es ohne echten Browser nicht: Ab hier zählt die Welt auch so als da.
    MordakteGame.mitStandbild = false;
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 17));
    }
    await t.pump(const Duration(milliseconds: 17));
    expect(spiel.bereit.value, isTrue);
    expect(find.byType(ActionButton).hitTestable(), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });
}
