// Wer nur E drückt, kommt auch in der freien Altstadt voran: Nach der Detektei bietet die Taste nicht wieder dieselbe
// Tür an, sondern den Weg zu dem, der gerade wartet.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/seite.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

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

  testWidgets('Wer vor der Tür gleich eine Richtung drückt, läuft los', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t);
    await p.warteAuf(find.byKey(const ValueKey('los')));
    MordakteGame spiel() => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    await bisDerOrtSteht(t, spiel);
    final vorher = spiel().eigenePosition;
    await t.sendKeyDownEvent(LogicalKeyboardKey.keyS);
    await p.warte(20);
    expect(find.byKey(const ValueKey('los')), findsNothing);
    await t.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    expect((spiel().eigenePosition - vorher).distance, greaterThan(0.5), reason: 'die Taste blieb unten');
    await p.schliesse();
  });

  testWidgets('Bei Herrn Wieland meint die Taste Herrn Wieland, nicht den Dackel davor', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(
      t,
      stand: Stadtstand()
        ..merker.addAll({'kennt_berta', 'kennt_wieland'})
        ..offen['wechselgeld'] = 0
        ..verfolgt = 'wechselgeld',
    );
    await p.warteAuf(find.byKey(const ValueKey('los')));
    MordakteGame spiel() => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    await bisDerOrtSteht(t, spiel);
    await p.hinaus();
    // Erst hin, dann dicht an den Dackel heran, bis er näher ist als sein Herr. Und jetzt E.
    Offset? klein(String id) => switch ((spiel().session as SzenenKleines).kleines.where((k) => k.id == id).firstOrNull) { final k? => Offset(k.x, k.y), _ => null };
    var dackelNaeher = false;
    for (var i = 0; i < 1500 && !dackelNaeher; i++) {
      await t.pump(const Duration(milliseconds: 50));
      final ich = spiel().eigenePosition, herr = spiel().figurPosition('wieland'), hund = klein('tier:baron');
      if (herr == null || hund == null) continue;
      final weit = (herr - ich).distance;
      if (weit > 3) {
        spiel().stick = Offset.zero;
        if (i % 10 == 0) spiel().geheZumZiel();
        continue;
      }
      final d = Iso.toScreen(hund.dx, hund.dy) - Iso.toScreen(ich.dx, ich.dy);
      spiel().stick = d.distance < 1 ? Offset.zero : d / d.distance;
      dackelNaeher = weit < 1.4 && (hund - ich).distance < weit - 0.1;
    }
    expect(dackelNaeher, isTrue);
    spiel().stick = Offset.zero;
    expect(spiel().target.value?.id, 'wieland');
    spiel().triggerAction();
    await p.warte();
    expect(find.byKey(const ValueKey('gespraech-weiter')), findsOneWidget);
    await p.hoereZu();
    p.seite.auf(Auflagenart.keine);
    await p.warte();
    expect(p.seite.leben!.stand.offen['wechselgeld'], 1);
    await p.schliesse();
  });

  testWidgets('Aus dem Notizbuch zu einer Person hingehen', (t) async {
    t.view.physicalSize = const Size(1280, 720);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final p = await Altstadtprobe.oeffne(t);
    await p.warteAuf(find.byKey(const ValueKey('los')));
    MordakteGame spiel() => t.widget<GameWidget<MordakteGame>>(find.byType(GameWidget<MordakteGame>)).game!;
    await bisDerOrtSteht(t, spiel);
    await p.hinaus();
    p.seite.notizbuch();
    await p.warte();
    await p.tippe('blatt-1');
    await p.tippe('wer-berta');
    await p.tippe('hingehen');
    expect(p.seite.auflage, Auflagenart.keine);
    expect(find.byKey(const ValueKey('besuch')), findsOneWidget);
    expect(spiel().tippWeg, isNotNull, reason: 'die Figur läuft gleich los');
    final gespraech = find.byKey(const ValueKey('gespraech-weiter'));
    for (var i = 0; i < 900 && gespraech.evaluate().isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(gespraech, findsOneWidget);
    expect(p.seite.leben!.besuch, isNull);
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
