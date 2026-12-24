// ignore_for_file: invalid_use_of_protected_member
// Klicks in der Spielwelt eines Kapitels: Eine Stelle liegt meist auf dem freien
// Boden vor einem Möbel. Wer das Möbel anklickt, will zur Stelle, auch wenn
// jemand davorsteht.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';

void main() {
  testWidgets('Ein Klick auf die Briefkästen führt zum Zettel, nicht zu Herrn Kubin davor', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    s.geschieht(g.kapitel.ereignisse.firstWhere((e) => e.id == 'streit'));
    final zettel = s.stellen.firstWhere((x) => x.id == 'briefkaesten');
    expect(s.personen.keys, contains('kubin'));

    final ziele = <String>[];
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) => ziele.add(stelle?.id ?? person!));
    final (zx, zy) = karte.platz(zettel.platz)!;
    karte.stelleDetektiv(zx - 1.2, zy);
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    // Erst fliegt die Kamera 4,6 Sekunden lang über das Haus. Auf einem schnellen Rechner ist sie vorher noch weit weg.
    for (var i = 0; i < 320; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    // Herr Kubin steht genau da, wo der Zettel gelesen wird, und nah bei den Kästen.
    final kasten = g.daten.kanon.graph.einrichtung['briefkaesten']!;
    Offset kaesten() => game.worldToScreen(kasten.x + 0.5, kasten.y + 0.5, 0.4);
    for (final dx in [-12.0, 0.0, 12.0, 24.0]) {
      for (final dy in [-16.0, 0.0, 14.0]) {
        expect(game.zielUnter(kaesten() + Offset(dx, dy)), 'briefkaesten', reason: '$dx, $dy');
      }
    }
    expect(game.tippen(kaesten()), isTrue);
    for (var i = 0; i < 400 && ziele.isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(ziele, ['briefkaesten']);
    // Wer ihn selbst anklickt, redet mit ihm.
    ziele.clear();
    karte.stelleDetektiv(zx - 1.2, zy);
    for (var i = 0; i < 200; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(game.tippen(game.worldToScreen(zx, zy, 1.5)), isTrue);
    for (var i = 0; i < 400 && ziele.isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(ziele, ['kubin']);
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });

  testWidgets('Der Gong hängt in der Ecke der Küche: Ein Klick führt auf die Kachel schräg davor', (t) async {
    final g = (await t.runAsync(() async => (await Ermittlungen.verzeichnis()).lade('nachtexpress_02', mitgenommen: const {})))!;
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht);
    s.geschieht(g.kapitel.ereignisse.firstWhere((e) => e.id == 'e_salon'));
    final gong = s.stellen.firstWhere((x) => x.id == 'counter_28_12');
    final ziele = <String>[];
    final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) => ziele.add(stelle?.id ?? person!));
    final (x, y) = karte.platz(gong.platz)!;
    karte.stelleDetektiv(x - 3, y - 1);
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    for (var i = 0; i < 200; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    final ort = g.daten.kanon.graph.einrichtung['counter_28_12']!;
    expect(game.tippen(game.worldToScreen(ort.x + 0.5, ort.y + 0.5, 0.4)), isTrue);
    for (var i = 0; i < 400 && ziele.isEmpty; i++) {
      await t.pump(const Duration(milliseconds: 16));
    }
    expect(ziele, ['counter_28_12']);
    await t.pumpWidget(const SizedBox());
    await karte.dispose();
    s.dispose();
  });
}
