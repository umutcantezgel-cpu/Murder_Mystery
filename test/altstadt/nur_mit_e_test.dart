// Wer nur E drückt, kommt auch in der freien Altstadt voran: Nach der Detektei bietet die Taste nicht wieder dieselbe
// Tür an, sondern den Weg zu dem, der gerade wartet.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';

import '../party_widgets/hilfe.dart';
import 'seiten.dart';

void main() {
  setUpAll(echteSchriften);

  testWidgets('Von der Tür der Detektei zu dem, der wartet', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t);
    await p.warteAuf(find.byKey(const ValueKey('los')));
    MordakteGame spiel() => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    await bisDerOrtSteht(t, spiel);
    await p.hinaus();
    await p.warte(10);
    expect(spiel().target.value?.id, 'tuer');
    spiel().triggerAction();
    await p.tippe('weiterbummeln');
    await p.warte(20);
    expect(spiel().target.value, isNull);
    final wer = spiel().zumZiel.value;
    expect(wer, isNotNull);
    spiel().triggerAction();
    final gespraech = find.byKey(const ValueKey('gespraech-weiter'));
    for (var i = 0; i < 400 && gespraech.evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(gespraech, findsOneWidget, reason: 'bei $wer angekommen');
    await p.schliesse();
  });
}
