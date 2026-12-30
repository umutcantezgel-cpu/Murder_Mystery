// Die Anklage allein zu Fuß: In jeder Akte finden die vier einen Platz, man kommt zu jedem, alle stehen gleich da, und
// erst das Ja legt sich fest.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/bildschirme/anklage.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/umhoeren/anklagen.dart';
import 'package:mordakte/party/umhoeren/seite.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

const _akten = ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss', 'abendfrieden', 'siegel', 'zartbitter', 'maskenball'];

PartySitzung _abend(String akte) {
  final d = akte == 'schlosskeller' ? partyDaten : akteDaten(akte), s = neueSitzung(daten: d, rollen: 7, pfad: d.kanon.pfade.first, solo: true);
  spieleBis(s, PartyPhase.anklage);
  return s;
}

void main() {
  setUp(() {
    Umhoeren.an = true;
    Umhoeren.lieberLesen = false;
  });
  tearDown(() => Umhoeren.an = Umhoeren.lieberLesen = false);

  for (final akte in _akten) {
    test('$akte: Vier stehen nebeneinander, und zu jedem führt ein Weg', () {
      final s = _abend(akte);
      expect(AnklageKarte.passt(s), isTrue);
      final karte = AnklageKarte(s, onZeigen: (_) {}), a = karte.aufstellung;
      expect(a.vorn, hasLength(4));
      final alle = [...a.vorn, ...a.dahinter, a.detektiv];
      for (final (i, p) in alle.indexed) {
        expect(karte.raster.canStand(p.dx, p.dy, 0.25), isTrue);
        expect(karte.raster.roomAtPos(p.dx, p.dy)?.id, karte.raster.roomAtPos(a.detektiv.dx, a.detektiv.dy)?.id, reason: 'Alle in einem Raum');
        for (final q in alle.skip(i + 1)) {
          expect((p - q).distance, greaterThan(0.8));
        }
      }
      for (final p in a.vorn) {
        final davor = p + a.nachVorn * 0.9;
        expect((davor - p).distance, lessThanOrEqualTo(Tuning.interactRange));
        expect(karte.raster.findPath(Pt(a.detektiv.dx.floor(), a.detektiv.dy.floor()), Pt(davor.dx.floor(), davor.dy.floor())), isNotNull);
      }
      // Alle vier sind gleich gekennzeichnet.
      expect(karte.wahl.keys.toSet(), {for (final p in s.kernverdaechtige) s.daten.npcKennung[p]});
      expect(karte.wahlZiele.gold, karte.wahl.keys.toSet());
      expect(karte.wahlZiele.genannt, isFalse, reason: 'Kein „Zum Ziel“, das einen der vier aussucht');
      expect(karte, isNot(isA<SzenenSpurensuche>()), reason: 'Sonst führt „Zur nächsten Spur“ zum Nächstbesten');
      expect(karte.licht!.punkte.where((l) => l.z == 2.4).map((l) => l.farbe).toSet(), hasLength(1));
      expect(karte.figurenAnsicht().npcs.every((n) => n.alive), isTrue);
      // Sie treten erst vor und stehen dann still.
      final vorher = karte.figurenAnsicht().npcs.first;
      for (var i = 0; i < 25; i++) {
        karte.szenenSchritt(0.1);
      }
      final nachher = karte.figurenAnsicht();
      expect(Offset(nachher.npcs.first.x, nachher.npcs.first.y), a.vorn.first);
      expect((Offset(vorher.x, vorher.y) - a.vorn.first).distance, lessThan(1.2));
      expect(nachher.gehend, isEmpty);
      karte.dispose();
      s.dispose();
    });
  }

  Future<void> zeige(WidgetTester t, PartySitzung s) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1280, 720);
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      home: MediaQuery(data: const MediaQueryData(size: Size(1280, 720), disableAnimations: true), child: Scaffold(body: AnklageBildschirm(sitzung: s))),
    ));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byKey(const ValueKey('anklage-vortreten')));
    await t.pump(const Duration(milliseconds: 100));
  }

  Future<void> weg(WidgetTester t, PartySitzung s) async {
    await t.pumpWidget(const SizedBox());
    s.dispose();
    await t.pump(const Duration(seconds: 1));
  }

  testWidgets('Hingehen, nachfragen, noch nicht, dann doch: Erst das Ja klagt an', (t) async {
    final s = _abend('siegel');
    await zeige(t, s);
    final karte = t.widget<GameView>(find.byType(GameView)).session as AnklageKarte, wer = s.kernverdaechtige[1], npc = s.daten.npcKennung[wer]!;
    expect(karte.npcAktion(npc), s.ui('ui.anklage.anklagen'));
    karte.send(Interact(npc));
    await t.pump(const Duration(milliseconds: 400));
    expect(karte.eingabeGesperrt, isTrue);
    await t.tap(find.text(s.ui('ui.anklage.nein')));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(s.angeklagt, isNull);
    expect(karte.eingabeGesperrt, isFalse);
    karte.send(Interact(npc));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text(s.ui('ui.anklage.ja')));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    expect(s.angeklagt, wer);
    expect(find.byType(AnklageZuFuss), findsNothing);
    expect(t.takeException(), isNull);
    await weg(t, s);
  });

  testWidgets('Alle nebeneinander ansehen und zurück ins Haus', (t) async {
    final s = _abend('siegel');
    await zeige(t, s);
    await t.tap(find.text('Alle nebeneinander ansehen'));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(ValueKey('anklage-${s.kernverdaechtige.first}')), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('anklage-selbst')));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(AnklageZuFuss), findsOneWidget);
    await weg(t, s);
  });
}
