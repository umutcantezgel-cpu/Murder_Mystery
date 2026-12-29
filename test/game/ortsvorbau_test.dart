import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/ortslager.dart';
import 'package:mordakte/game/ortsvorbau.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

/// Wer einen Abend fortsetzt, liest erst Gespräche. Währenddessen entsteht das Haus schon, damit die Karte gleich lebt.
void main() {
  final daten = klassenDaten('ravensmoor');
  late ValueNotifier<int> abend;
  late List<ProbeSzene> vorgebaut;

  setUp(() {
    Schonung.an = true;
    abend = ValueNotifier(0);
    vorgebaut = [];
    Ortslager.oeffne();
  });
  tearDown(() {
    Ortslager.schliesse();
    Schonung.an = false;
    MordakteGame.mitStandbild = true;
    abend.dispose();
    expect(Ortslager.belegt, isFalse);
    expect(Ortslager.vorbau, isNull);
  });

  Future<void> zeige(WidgetTester t, Widget seite) => t.pumpWidget(
    MaterialApp(
      theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')),
      home: Scaffold(
        body: Ortsvorbau(
          anlass: abend,
          szene: () {
            final s = ProbeSzene(daten);
            vorgebaut.add(s);
            return s;
          },
          ansicht: (_, s, bereit) => GameView(session: s, steuerung: false, stumm: true, onBereit: bereit),
          child: seite,
        ),
      ),
    ),
  );

  Future<void> warte(WidgetTester t, int ms) async {
    for (var i = 0; i < ms; i += 17) {
      await t.pump(const Duration(milliseconds: 17));
    }
  }

  Finder karte(ProbeSzene s) => find.byWidgetPredicate((w) => w is GameView && identical(w.session, s));
  int gebacken(WidgetTester t, ProbeSzene s) =>
      t.widget<GameWidget<MordakteGame>>(find.descendant(of: karte(s), matching: find.byType(GameWidget<MordakteGame>))).game!.szenenGebacken;

  testWidgets('Während man liest, entsteht der Ort hinter der Seite, und die Karte übernimmt ihn', (t) async {
    await zeige(t, const Text('Ein Gespräch'));
    await warte(t, 500);
    expect(vorgebaut, isEmpty, reason: 'erst blendet die Seite in Ruhe ein');
    await warte(t, 500);
    expect(find.byType(GameView), findsOneWidget);
    // Das fertige Bild der Welt gibt es ohne echten Browser nicht: Ab hier zählt sie auch so als da.
    MordakteGame.mitStandbild = false;
    await warte(t, 300);
    expect(find.byType(GameView), findsNothing, reason: 'steht das Haus, ist der Vorbau weg');
    expect(Ortslager.belegt, isTrue);
    expect(find.text('Ein Gespräch'), findsOneWidget);

    abend.value++;
    await warte(t, 1200);
    expect(find.byType(GameView), findsNothing, reason: 'das Haus liegt schon bereit');

    final s = ProbeSzene(daten);
    await zeige(t, GameView(session: s, steuerung: false));
    await warte(t, 1000);
    expect(gebacken(t, s), 0);
    await t.pumpWidget(const SizedBox());
    s.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets('Kommt die Karte schon vorher, räumt der Vorbau sofort das Feld', (t) async {
    await zeige(t, const Text('Ein Gespräch'));
    await warte(t, 935);
    expect(find.byType(GameView), findsOneWidget);
    final s = ProbeSzene(daten);
    await zeige(t, GameView(session: s, steuerung: false));
    await warte(t, 300);
    expect(find.byType(GameView), findsOneWidget);
    expect(gebacken(t, s), 0, reason: 'was schon steht, wird nicht noch einmal gebaut');
    abend.value++;
    await warte(t, 1200);
    expect(find.byType(GameView), findsOneWidget, reason: 'solange eine Karte zu sehen ist, baut niemand daneben');
    await t.pumpWidget(const SizedBox());
    s.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets('Außerhalb des Browsers baut niemand im Voraus', (t) async {
    Schonung.an = false;
    await zeige(t, const Text('Ein Gespräch'));
    await warte(t, 2000);
    expect(vorgebaut, isEmpty);
    await t.pumpWidget(const SizedBox());
  });
}
