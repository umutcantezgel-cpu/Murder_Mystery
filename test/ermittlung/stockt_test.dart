// Wer lange durch die Welt läuft, ohne etwas Neues zu finden, soll nicht festsitzen: Unter dem Zettel mit dem Ziel
// rutscht ein Umschlag mit Hilfe hervor. Wer vorankommt oder unter Siegel spielt, sieht ihn nie.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  testWidgets('Nach 75 Sekunden ohne Neues liegt Hilfe bereit, und sie geht, sobald man sie liest', (t) async {
    final meta = MetaStore.memory();
    await zeigeImThema(t, (_) => ChangeNotifierProvider<MetaStore>.value(value: meta, child: Tastatur(zurueck: () async => false, child: const ErmittlungSeite(kapitel: 'geschichte_01'))), groesse: const Size(1280, 720));
    Future<void> warte(int sekunden) async {
      for (var i = 0; i < sekunden * 4; i++) {
        await t.pump(const Duration(milliseconds: 250));
      }
    }

    GameView? welt() => t.widgetList<GameView>(find.byType(GameView)).firstOrNull;
    for (var i = 0; i < 400 && welt()?.steuerung != true; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 400));
    }
    final stand = (welt()!.session as ErmittlungsKarte).stand;
    final lasche = find.text('Steckst du fest? Hier liegt eine Hilfe.');
    await warte(60);
    expect(lasche, findsNothing);
    // Etwas Neues: Die Zeit beginnt von vorn.
    stand.merke('m_probe');
    await warte(60);
    expect(lasche, findsNothing);
    await warte(20);
    expect(lasche, findsOneWidget);
    await t.tap(lasche);
    await warte(1);
    expect(find.byType(ZieleFenster), findsOneWidget);
    final ziel = stand.ziele.firstWhere((z) => !stand.erreicht(z));
    stand.hilf(ziel);
    await t.sendKeyEvent(LogicalKeyboardKey.escape);
    await warte(3);
    expect(lasche, findsNothing);
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
