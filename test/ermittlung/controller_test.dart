// Auf der Karte gehören die Pfeile den Füßen. Am Controller kommt man trotzdem an alles, was darüberliegt: X führt zu
// den Knöpfen, B zurück. Ganze Kapitel ohne Maus spielt `TASTEN=1 python3 tool/ermittlung/durchspielen.py`.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  testWidgets('X führt von der Karte zu Zettel, Notizbuch und Wohin, B zurück', (t) async {
    addTearDown(() {
      Eingabe.pad.value = false;
      FokusRahmen.verbergen();
    });
    Eingabe.pad.value = true;
    FokusRahmen.zeigen();
    final meta = MetaStore.memory();
    await zeigeImThema(t, (_) => ChangeNotifierProvider<MetaStore>.value(value: meta, child: Tastatur(zurueck: () async => false, child: const ErmittlungSeite(kapitel: 'geschichte_01'))), groesse: const Size(1280, 720));
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      for (var i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    // Vom Titelbild durch den Vorspann bis auf die Karte, alles mit der Eingabetaste.
    GameView? welt() => t.widgetList<GameView>(find.byType(GameView)).firstOrNull;
    for (var i = 0; i < 400 && welt()?.steuerung != true; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await taste(LogicalKeyboardKey.enter);
    }
    final ErmittlungsStand stand = (welt()!.session as ErmittlungsKarte).stand;
    expect(stand.ziele, isNotEmpty);
    bool gewaehlt(Finder f) => find.descendant(of: find.byWidget(primaryFocus!.context!.widget), matching: f).evaluate().isNotEmpty || find.ancestor(of: find.byWidget(primaryFocus!.context!.widget), matching: f).evaluate().isNotEmpty;

    expect(primaryFocus!.debugLabel, 'Ermittlung');
    await taste(LogicalKeyboardKey.keyL);
    expect(gewaehlt(find.byType(ZielZettel)), isTrue);
    await taste(LogicalKeyboardKey.arrowRight);
    expect(gewaehlt(find.byIcon(Icons.menu_book_rounded)), isTrue);
    await taste(LogicalKeyboardKey.arrowRight);
    expect(gewaehlt(find.byIcon(Icons.map_outlined)), isTrue);
    await taste(LogicalKeyboardKey.escape);
    expect(primaryFocus!.debugLabel, 'Ermittlung');

    await taste(LogicalKeyboardKey.keyL);
    await taste(LogicalKeyboardKey.enter);
    expect(find.byType(ZieleFenster), findsOneWidget);
    await taste(LogicalKeyboardKey.escape);
    await taste(LogicalKeyboardKey.keyN);
    expect(find.byType(NotizbuchFenster).evaluate().isNotEmpty || welt()!.steuerung == false, isTrue);
    await taste(LogicalKeyboardKey.escape);
    expect(primaryFocus!.debugLabel, 'Ermittlung');
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });
}
