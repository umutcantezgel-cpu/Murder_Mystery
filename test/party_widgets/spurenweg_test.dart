// „Deine Spuren“ in der Auflösung: Was gewählt wurde, was heiß war und was es sonst gewesen wäre.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/anklage.dart';
import 'package:mordakte/party/bildschirme/aufloesung.dart';
import 'package:mordakte/party/pinnwand.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/spurenweg.dart';
import 'package:mordakte/stil/widgets/m_fokus_fang.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

/// Ein Abend in Sendeschluss, der in [daneben] die zweitbeste Möglichkeit wählt.
PartySitzung _abend(Set<String> daneben, {bool solo = true}) {
  final s = neueSitzung(daten: akteDaten('sendeschluss'), rollen: 7, pfad: 'vera', solo: solo);
  for (var runde = 1; runde <= 3; runde++) {
    spieleBis(s, PartyPhase.entscheidungen, runde: runde);
    while (s.laufendeEntscheidung != null || s.zug != null) {
      if (s.zug == null) {
        final e = s.laufendeEntscheidung!, richtig = e.richtig[s.spiel.pfad]!;
        s.schlageVor(daneben.contains(e.id) ? s.optionen(e.id).firstWhere((o) => o.id != richtig).id : richtig);
        s.bestaetigen();
      }
      spieleZug(s);
    }
  }
  spieleBis(s, PartyPhase.anklage);
  return s;
}

void main() {
  testWidgets('Daneben steht, welche Spur heißer war und warum', (t) async {
    t.view.physicalSize = const Size(1280, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend({'e1_1', 'e2_1'});
    spieleBis(s, PartyPhase.aufloesung);
    await t.pumpWidget(rahmen(ListenableBuilder(listenable: s, builder: (context, _) => AufloesungBildschirm(sitzung: s))));
    await alleAufloesen(t);
    expect(find.byType(Spurenweg), findsOneWidget);
    expect(find.text('Deine Spuren'), findsOneWidget);
    expect(find.textContaining('7 von 9 waren heiß.'), findsOneWidget);
    // Das beste Ende ist erreicht, also kein Wort davon, was dafür fehlt.
    expect(find.textContaining('alles beweisen'), findsNothing);
    final e = s.spiel.ermittlung.entscheidung('e1_1');
    expect(find.textContaining('Heißer war: ${e.option(e.richtig['vera']!).text}. ${e.begruendungFuer('vera')!.text}'), findsOneWidget);
    expect(find.textContaining('Heiße Spur: '), findsNWidgets(7));
  });

  testWidgets('Reicht es nicht für das beste Ende, steht da, wie viele Spuren es braucht', (t) async {
    t.view.physicalSize = const Size(390, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend({'e1_1', 'e1_2', 'e2_1', 'e3_1'}, solo: false);
    spieleBis(s, PartyPhase.aufloesung);
    await t.pumpWidget(rahmen(ListenableBuilder(listenable: s, builder: (context, _) => AufloesungBildschirm(sitzung: s))));
    await alleAufloesen(t);
    expect(find.text('Eure Spuren'), findsOneWidget);
    expect(find.text('5 von 9 waren heiß. Ab 7 heißen Spuren könnt ihr alles beweisen.'), findsOneWidget);
  });

  testWidgets('Escape führt von der Fallwand zurück zur Anklage', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend(const {});
    await t.pumpWidget(rahmen(AnklageBildschirm(sitzung: s)));
    await zurAnklage(t);
    await antippen(t, find.byKey(const ValueKey('zur-fallwand')));
    expect(find.byType(Pinnwand), findsOneWidget);
    Actions.invoke(FocusManager.instance.primaryFocus!.context!, const MZurueckIntent());
    await ruhe(t);
    expect(find.byType(Pinnwand), findsNothing);
    expect(find.byKey(const ValueKey('zur-fallwand')), findsOneWidget);
  });
}
