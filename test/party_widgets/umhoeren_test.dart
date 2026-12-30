// „Hör dich um“: Die Gesprächsrunde allein zu Fuß. Geprüft wird, dass jeder an einem Ort ist, dass man in jeder Akte an
// jedes wichtige Gespräch kommt und dass die Seiten zum Lesen denselben Stand haben.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/bildschirme/solo_gespraeche.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/umhoeren/karte.dart';
import 'package:mordakte/party/umhoeren/plan.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show BotGespraech;

import 'erzaehl_hilfe.dart' show akteMitVorstellung;
import 'hilfe.dart';

const _akten = ['gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];

PartySitzung _abend(String akte, {int rollen = 7, int runde = 1}) {
  final d = akteDaten(akte), s = neueSitzung(daten: d, rollen: rollen, pfad: d.kanon.pfade.first, solo: true);
  spieleBis(s, PartyPhase.gespraeche, runde: runde);
  return s;
}

void main() {
  setUp(() {
    Umhoeren.an = true;
    Umhoeren.lieberLesen = false;
  });
  tearDown(() => Umhoeren.an = Umhoeren.lieberLesen = false);

  for (final akte in _akten) {
    test('$akte: Jeder ist nur an einem Ort, und kein wichtiges Gespräch bleibt liegen', () {
      for (final rollen in const [4, 7]) {
        for (var runde = 1; runde <= 3; runde++) {
          final s = _abend(akte, rollen: rollen, runde: runde);
          expect(UmhoerKarte.passt(s), isTrue, reason: '$akte, Runde $runde');
          final karte = UmhoerKarte(s, onHoeren: (_) {});
          final start = Pt(karte.wo.$1.floor(), karte.wo.$2.floor());
          var gehoert = 0;
          final alle = s.soloGespraeche.length;
          while (gehoert < alle) {
            final da = karte.gerade;
            expect(da, isNotEmpty, reason: '$akte, Runde $runde: nach $gehoert von $alle ist niemand mehr da');
            if (!s.kannWeiter) expect(da.any((g) => g.pflicht), isTrue, reason: '$akte, Runde $runde: Wichtiges ist offen, aber niemand redet darüber');
            final wer = [for (final g in da) ...[g.wer, ?g.partner]];
            expect(wer.toSet().length, wer.length, reason: '$akte, Runde $runde: jemand ist an zwei Orten');
            final orte = {for (final n in karte.figurenAnsicht().npcs) n.id: Offset(n.x, n.y)};
            for (final g in da) {
              final a = orte[s.daten.npcKennung[g.wer]]!, b = g.partner == null ? null : orte[s.daten.npcKennung[g.partner]]!;
              if (gehoert == 0 && b != null) expect((a - b).distance, inInclusiveRange(0.6, 2.2), reason: '$akte, Runde $runde: ${g.wer} und ${g.partner} stehen nicht beisammen');
              // Vom Anfang aus zu Fuß erreichbar, bis auf Armlänge.
              final nah = [
                for (var y = a.dy.floor() - 1; y <= a.dy.floor() + 1; y++)
                  for (var x = a.dx.floor() - 1; x <= a.dx.floor() + 1; x++)
                    if (karte.raster.walkable(x, y) && (Offset(x + 0.5, y + 0.5) - a).distance <= Tuning.interactRange) Pt(x, y),
              ];
              expect(nah.any((p) => p == start || karte.raster.findPath(start, p) != null), isTrue, reason: '$akte, Runde $runde: zu ${g.wer} führt kein Weg');
            }
            s.soloGespraechGelesen(da.first.id);
            gehoert++;
            karte
              ..bewegungReduziert = true
              ..ordne();
          }
          expect(s.kannWeiter, isTrue);
          karte.dispose();
          s.dispose();
        }
      }
    });
  }

  test('Wer mit niemandem redet, antwortet auf ein Hallo; danach geht die Taste weiter zum Nächsten', () {
    final d = akteMitVorstellung('siegel'), s = neueSitzung(daten: d, rollen: 7, pfad: d.kanon.pfade.first, solo: true);
    spieleBis(s, PartyPhase.gespraeche, runde: 1);
    final karte = UmhoerKarte(s, onHoeren: (_) => fail('Kein Gespräch'));
    karte.bewegungReduziert = true;
    String? frei;
    while (frei == null && karte.gerade.isNotEmpty) {
      final beschaeftigt = {for (final g in karte.gerade) ...[g.wer, ?g.partner]};
      frei = d.steckbriefe!.je.keys.where((f) => !beschaeftigt.contains(f) && karte.figurenAnsicht().npcs.any((n) => n.id == d.npcKennung[f])).firstOrNull;
      if (frei != null) break;
      s.soloGespraechGelesen(karte.gerade.last.id);
      karte.ordne();
    }
    expect(frei, isNotNull, reason: 'Irgendwann steht jemand allein da');
    final npc = d.npcKennung[frei]!, ort = karte.figurenAnsicht().npcs.firstWhere((n) => n.id == npc);
    karte.setzeDetektiv(ort.x + 0.8, ort.y);
    karte.szenenSchritt(0.1);
    karte.send(Interact(npc));
    expect(karte.getuschelVon(npc), d.steckbriefe!.je[frei]!.satz);
    expect(karte.npcAktion(npc), isNull, reason: 'Nicht zweimal hintereinander');
    // Ein paar Sekunden später hat er ausgeredet, und die Taste gilt immer noch dem Nächsten.
    for (var i = 0; i < 60; i++) {
      karte.szenenSchritt(0.1);
    }
    expect(karte.getuschelVon(npc), isNull);
    expect(karte.npcAktion(npc), isNull);
    karte.dispose();
    s.dispose();
  });

  test('Fetzen bleiben in ihrem Satz und verraten nie den ganzen', () {
    final f = fetzen('„Marsh, beim Dinner war Julian nervös wie ein Rennpferd. Und du hast Lord Edmund den ganzen Abend beobachtet. Warum?“');
    expect(f, ['… war Julian nervös wie …', '… Lord Edmund den ganzen …']);
    expect(fetzen(''), isEmpty);
  });

  testWidgets('Hingehen, zuhören, weitergehen: Am Ende geht es zur Ermittlung', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend('ravensmoor');
    await t.pumpWidget(MaterialApp(locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer('ravensmoor')), home: Scaffold(body: SoloGespraecheBildschirm(sitzung: s))));
    await t.pump(const Duration(milliseconds: 100));
    // Erst der Erzähler, dann das Haus.
    if (find.byKey(const ValueKey('solo-beginnen')).evaluate().isEmpty) {
      await t.tapAt(const Offset(640, 300));
      await t.pump(const Duration(seconds: 1));
    }
    for (var i = 0; i < 12 && find.byType(Umhoeren).evaluate().isEmpty; i++) {
      final weiter = find.byKey(const ValueKey('solo-beginnen'));
      weiter.evaluate().isEmpty ? await t.tapAt(const Offset(640, 300)) : await t.tap(weiter);
      await t.pump(const Duration(seconds: 1));
    }
    expect(find.byType(Umhoeren), findsOneWidget);
    final karte = t.widget<GameView>(find.byType(GameView)).session as UmhoerKarte;
    final erstes = karte.gerade.firstWhere((g) => g.pflicht);
    karte.send(Interact(s.daten.npcKennung[erstes.wer]!));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(GespraechsAnsicht), findsOneWidget);
    expect(karte.eingabeGesperrt, isTrue);
    // Escape: doch nicht. Das Gespräch steht noch da.
    Actions.invoke(FocusManager.instance.primaryFocus!.context!, const MZurueckIntent());
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(GespraechsAnsicht), findsNothing);
    expect(s.soloNotizen, isEmpty);

    for (var i = 0; i < 30 && !s.kannWeiter; i++) {
      karte.send(Interact(s.daten.npcKennung[karte.gerade.firstWhere((g) => g.pflicht).wer]!));
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.byKey(const ValueKey('umhoeren-gehoert')));
      await t.pump(const Duration(milliseconds: 600));
    }
    expect(s.soloNotizen.length, s.soloPflicht.length);
    expect(find.text(oberflaeche.umhoeren_genug.toUpperCase()).evaluate().isNotEmpty || find.text(oberflaeche.umhoeren_genug).evaluate().isNotEmpty, isTrue);
    // Weiter umhören ist erlaubt, und der Weg zur Ermittlung bleibt da.
    await t.tap(find.byKey(const ValueKey('umhoeren-weiter')));
    await t.pump(const Duration(milliseconds: 600));
    expect(karte.eingabeGesperrt, isFalse);
    await t.tap(find.byKey(const ValueKey('umhoeren-ermitteln')));
    await t.pump(const Duration(milliseconds: 100));
    expect(s.phase, PartyPhase.entscheidungen);
    expect(s.detektivAn.value, isNotNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    s.dispose();
  });

  testWidgets('Wer lieber liest, liest ab dem ersten ungehörten Gespräch und kommt später zurück ins Haus', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = _abend('siegel');
    // Zwei sind schon gehört, nicht der Reihe nach.
    s
      ..soloGespraechGelesen(s.soloPflicht[1].id)
      ..soloGespraechGelesen(s.soloPflicht[3].id);
    s.soloGespraechGelesen(s.soloPflicht[0].id);
    await t.pumpWidget(MaterialApp(locale: const Locale('de'), theme: buildMordakteTheme(akte: AkteStil.fuer('siegel')), home: Scaffold(body: SoloGespraecheBildschirm(sitzung: s))));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(Umhoeren), findsOneWidget);
    await t.tap(find.text(oberflaeche.umhoeren_nacheinander));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(Umhoeren), findsNothing);
    expect(Umhoeren.lieberLesen, isTrue);
    BotGespraech offen() => t.widget<GespraechsAnsicht>(find.byType(GespraechsAnsicht)).gespraech;
    expect(offen().id, s.soloPflicht[2].id);
    await t.tap(find.text(s.ui('ui.solo.gehoert')));
    await t.pump(const Duration(seconds: 1));
    // Das vierte war unten im Haus schon dran.
    expect(offen().id, s.soloPflicht[4].id);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    s.dispose();
  });

  testWidgets('Mit Bildschirmleser gibt es die Seiten', (t) async {
    final s = _abend('siegel');
    s.soloGespraechGelesen(s.soloPflicht[0].id);
    await t.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      theme: buildMordakteTheme(akte: AkteStil.fuer('siegel')),
      home: Builder(builder: (context) => MediaQuery(data: MediaQuery.of(context).copyWith(accessibleNavigation: true), child: Scaffold(body: SoloGespraecheBildschirm(sitzung: s)))),
    ));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(Umhoeren), findsNothing);
    expect(find.byType(GespraechsAnsicht), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    s.dispose();
  });
}
