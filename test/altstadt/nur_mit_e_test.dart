// Wer nur E drückt, kommt auch in der freien Altstadt voran: Nach der Detektei bietet die Taste nicht wieder dieselbe
// Tür an, sondern den Weg zu dem, der gerade wartet.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/seite.dart';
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

  testWidgets('Antworten mit Ziffern, umblättern mit Ziffern, eine gehörte Geschichte nachlesen', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t, tastatur: true);
    await p.hinaus();
    final leben = p.seite.leben!, vorher = {...leben.stand.gehoert};
    p.seite.rede(leben.sprich('berta'));
    await p.warte();
    for (var i = 0; i < 20 && find.byKey(const ValueKey('antwort-0')).evaluate().isEmpty; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyE, character: 'e');
      await p.warte();
    }
    final letzte = [for (var i = 0; i < 9; i++) if (find.byKey(ValueKey('antwort-$i')).evaluate().isNotEmpty) i].length;
    expect(letzte, greaterThan(1));
    await t.sendKeyEvent(LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + letzte), character: '$letzte');
    await p.warte();
    expect(find.byKey(const ValueKey('antwort-0')), findsNothing, reason: 'die letzte Antwort verabschiedet sich');
    p.seite.auf(Auflagenart.keine);
    await p.warte();

    final neu = leben.stand.gehoert.difference(vorher);
    p.seite.auf(Auflagenart.notizbuch);
    await p.warte();
    await t.sendKeyEvent(LogicalKeyboardKey.digit2, character: '2');
    await p.warte();
    await p.tippe('wer-berta');
    if (neu.isNotEmpty) await p.tippe('geschichte-${neu.first}');
    expect(t.takeException(), isNull);
    await t.sendKeyEvent(LogicalKeyboardKey.keyN, character: 'n');
    await p.warte();
    expect(p.seite.auflage, Auflagenart.keine);
    await p.schliesse();
  });
}
