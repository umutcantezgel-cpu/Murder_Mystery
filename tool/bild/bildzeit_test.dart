// Bildwerkstatt: misst, wie lange ein Spielbild braucht (Aufnahme auf dem
// UI-Faden und Rastern in Software) und wie lang seine Zeichenliste ist. Die
// Zahlen taugen zum Vergleich zweier Stände auf demselben Rechner, nicht als
// Bildrate eines Handys.
// Aufruf: flutter test tool/bild/bildzeit_test.dart   (AKTE=<id> nur eine Akte,
// WAHL=1 mit den Zeichen einer laufenden Entscheidung)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final fall in ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm']) {
    final nur = Platform.environment['AKTE'];
    if (nur != null && nur != fall) continue;
    test('Bildzeit $fall', () async {
      final daten = klassenDaten(fall);
      final figuren = daten.karte.figuren;
      final sitzung = klassenSitzung(fall: fall, n: figuren.length > 8 ? 8 : 6, pfad: daten.kanon.pfade.first);
      // WAHL=1: mitten in der ersten Entscheidung, mit den Zeichen der Wahl.
      if (Platform.environment['WAHL'] == '1') spieleBis(sitzung, PartyPhase.entscheidungen);
      final karte = PartyKartenSession(sitzung);
      final game = MordakteGame(session: karte)
        ..kameraPassend = false
        ..umgebung = const SzenenUmgebung(mitte: ui.Color(0xFF1B1A2A), rand: ui.Color(0xFF0E0D16))
        ..onGameResize(Vector2(844, 390));
      karte.setzeDetektiv(figuren[2].x, figuren[2].y + 0.8, facing: -2.3);
      ui.Picture aufnehmen() {
        final rec = ui.PictureRecorder();
        game.render(ui.Canvas(rec)..scale(2));
        return rec.endRecording();
      }

      for (var k = 0; k < 90; k++) {
        game.update(1 / 30);
        if (k > 60) aufnehmen().dispose();
      }
      final aufnahme = <int>[], rastern = <int>[], umfang = <int>[];
      for (var k = 0; k < 24; k++) {
        game.update(1 / 60);
        final uhr = Stopwatch()..start();
        final bild = aufnehmen();
        aufnahme.add(uhr.elapsedMicroseconds);
        umfang.add(bild.approximateBytesUsed);
        uhr
          ..reset()
          ..start();
        final img = await bild.toImage(1688, 780);
        await img.toByteData();
        rastern.add(uhr.elapsedMicroseconds);
        img.dispose();
        bild.dispose();
      }
      String mitte(List<int> l) => ((l..sort())[l.length ~/ 2] / 1000).toStringAsFixed(1);
      debugPrint('$fall: Aufnahme ${mitte(aufnahme)} ms, Rastern ${mitte(rastern)} ms, Zeichenliste ${mitte(umfang)} kB (Median aus ${aufnahme.length})');
    });
  }
}
