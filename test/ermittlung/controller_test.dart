// Auf der Karte gehören die Pfeile den Füßen. Am Controller kommt man trotzdem an alles, was darüberliegt: X führt zu
// den Knöpfen, B zurück. Ganze Kapitel ohne Maus spielt `TASTEN=1 python3 tool/ermittlung/durchspielen.py`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/fenster.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;
import '../schriften.dart';

void main() {
  // Mit den echten Breiten stehen die Wörter im Bericht in einer Reihe.
  setUpAll(ladeSchriften);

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

  testWidgets('In einer Szene schlägt Pfeil hoch auf, was vorhin gesagt wurde', (t) async {
    await zeigeImThema(
      t,
      (_) => Tastatur(
        zurueck: () async => false,
        child: Lesung(zeilen: [for (final x in ['Erst dies.', 'Dann das.', 'Und nun hier.']) Zeile(x)], sprecher: (_) => null, ich: (name: 'Du', rolle: '', look: LookDef.fromJson(const {})), onFertig: () {}),
      ),
      groesse: const Size(1280, 720),
    );
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 60));
      }
    }

    Finder alte(String x) => find.byWidgetPredicate((w) => w is Text && w.textSpan?.toPlainText() == x);
    for (var i = 0; i < 6 && find.text('Und nun hier.').evaluate().isEmpty; i++) {
      await taste(LogicalKeyboardKey.enter);
    }
    expect(alte('Dann das.'), findsOneWidget);
    expect(alte('Erst dies.'), findsNothing);
    await taste(LogicalKeyboardKey.arrowUp);
    expect(alte('Erst dies.'), findsOneWidget);
    expect(find.text('Und nun hier.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Im Bericht springt die Auswahl von Lücke zu Lücke, am Ende auf „Abschließen“', (t) async {
    addTearDown(FokusRahmen.verbergen);
    final kapitel = Kapitel(jsonDecode(File('content/ermittlung/ravensmoor/07.json').readAsStringSync()) as Map<String, dynamic>);
    final stand = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
    var fertig = 0;
    FokusRahmen.zeigen();
    await zeigeImThema(t, (_) => Tastatur(zurueck: () async => false, child: Scaffold(body: BerichtFenster(stand: stand, onRichtig: () => fertig++, onZu: () {}))), groesse: const Size(1280, 720));
    await t.pump(const Duration(milliseconds: 300));
    final bericht = kapitel.bericht!;
    while (!stand.berichtVoll) {
      // Welche Lücke offen ist, zeigt die Farbe; ihre Wörter stehen da, das erste ist gewählt.
      final offen = bericht.luecken.keys.firstWhere((k) => t.widget<Material>(find.ancestor(of: find.byKey(ValueKey('luecke-$k')), matching: find.byType(Material)).first).color == const Color(0x73FFC531));
      final x = bericht.luecken[offen]!, wort = find.widgetWithText(Wortkarte, bericht.listen[x.liste]![x.wort].text);
      for (var n = 0; n < 4 && find.ancestor(of: find.byWidget(primaryFocus!.context!.widget), matching: wort).evaluate().isEmpty; n++) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await t.pump(const Duration(milliseconds: 200));
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pump(const Duration(milliseconds: 200));
      expect(stand.eingesetzt(offen), x.wort, reason: offen);
    }
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(seconds: 2));
    expect(fertig, 1);
  });

  testWidgets('Im Bericht führt schon das erste E zu den Wörtern, und die Pfeile lassen keine Lücke aus', (t) async {
    FokusRahmen.verbergen();
    addTearDown(FokusRahmen.verbergen);
    final kapitel = Kapitel(jsonDecode(File('content/ermittlung/abendfrieden/07.json').readAsStringSync()) as Map<String, dynamic>);
    final stand = ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {});
    await zeigeImThema(t, (_) => Tastatur(zurueck: () async => false, child: Scaffold(body: BerichtFenster(stand: stand, onRichtig: () {}, onZu: () {}))), groesse: const Size(1280, 720));
    await t.pump(const Duration(milliseconds: 300));
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await t.pump(const Duration(milliseconds: 200));
      await t.pump(const Duration(milliseconds: 200));
    }

    bool aufWort() => primaryFocus!.context!.findAncestorWidgetOfExactType<Wortkarte>() != null;
    String? luecke() => switch (primaryFocus!.context!.findAncestorWidgetOfExactType<InkWell>()?.key) { ValueKey<String>(:final value) when value.startsWith('luecke-') => value.substring(7), _ => null };
    await taste(LogicalKeyboardKey.keyE);
    expect(aufWort(), isTrue, reason: 'Das erste E wählt ein Wort');
    final alle = [for (final satz in kapitel.bericht!.saetze) for (final m in RegExp(r'\{([^{}]+)\}').allMatches(satz)) m.group(1)!];
    for (final k in alle) {
      await taste(LogicalKeyboardKey.keyE);
      expect(stand.eingesetzt(k), 0);
    }
    // Vom Abschließen zurück aufs Blatt, dann Zeile für Zeile hinauf und Lücke für Lücke hinunter.
    await taste(LogicalKeyboardKey.arrowUp);
    expect(luecke(), 'grund');
    final hinauf = [luecke()];
    for (var i = 0; i < 3; i++) {
      await taste(LogicalKeyboardKey.arrowUp);
      hinauf.add(luecke());
    }
    expect(hinauf.sublist(0, 3), ['grund', 'beweis', 'geraet']);
    expect(hinauf.last, anyOf('wer', 'wann'));
    while (luecke() != 'wer') {
      await taste(LogicalKeyboardKey.arrowLeft);
    }
    final hinunter = [luecke()];
    for (var i = 1; i < alle.length; i++) {
      await taste(LogicalKeyboardKey.arrowRight);
      hinunter.add(luecke());
    }
    expect(hinunter, alle);
    // E auf der offenen Lücke schließt sie nicht, sondern führt zu ihren Wörtern.
    await taste(LogicalKeyboardKey.keyE);
    expect(aufWort(), isTrue);
  });
}
