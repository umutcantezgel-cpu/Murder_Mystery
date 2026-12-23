// Bildwerkstatt: ein Randgespräch auf der Karte als Bildfolge, so wie der
// Renderer es zeigt. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=<id> FIGUR=<id> flutter test tool/bild/gespraech_bogen_test.dart
//   →  build/bild/gespraech_<nr>.png, alle TAKT Sekunden eines (Vorgabe 0,4)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Randgespräch', () async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
    final fall = Platform.environment['AKTE'] ?? 'ravensmoor';
    final figur = Platform.environment['FIGUR'] ?? 'gaertner';
    final takt = double.parse(Platform.environment['TAKT'] ?? '0.4');
    final bilder = int.parse(Platform.environment['FOLGE'] ?? '12');
    final skala = double.parse(Platform.environment['SKALA'] ?? '1.5');
    final daten = klassenDaten(fall);
    final s = neueSitzung(rollen: 4, pfad: daten.kanon.pfade.first, daten: daten);
    spieleBis(s, PartyPhase.entscheidungen, runde: 1);
    final karte = PartyKartenSession(s);
    final f = s.karte.figuren.firstWhere((f) => f.id == figur);
    final game = MordakteGame(session: karte)
      ..umgebung = SzenenUmgebung.nacht
      ..onGameResize(Vector2(844, 390));
    game.userZoom = double.parse(Platform.environment['ZOOM'] ?? '2');
    final map = daten.szenario.map;
    final (dx, dy) = const [(1.2, 0.3), (0.3, 1.2), (-1.2, 0.3), (0.3, -1.2)]
        .firstWhere((d) => map.charAt((f.x + d.$1).floor(), (f.y + d.$2).floor()) == '.', orElse: () => (1.0, 0.0));
    karte.setzeDetektiv(f.x + dx, f.y + dy);
    void lauf(double dauer) {
      for (var t = 0.0; t < dauer - 1e-6; t += 1 / 30) {
        game.update(1 / 30);
        final probe = ui.PictureRecorder();
        game.render(ui.Canvas(probe));
        probe.endRecording().dispose();
      }
    }

    lauf(1.5);
    game.stick = const ui.Offset(0.001, 0.01);
    game.update(1 / 60);
    game.stick = ui.Offset.zero;
    s.randgespraechBeginnen(figur);
    for (var i = 0; i < bilder; i++) {
      // Nach der Hälfte die nächste Zeile.
      if (i == bilder ~/ 2 && !s.gespraech!.fertig) s.randgespraechWaehlen(s.gespraech!.wahlen.first);
      lauf(takt);
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)..scale(skala);
      c.drawRect(const ui.Rect.fromLTWH(0, 0, 844, 390), ui.Paint()..color = const ui.Color(0xFF0B0A0E));
      game.render(c);
      final bild = await rec.endRecording().toImage((844 * skala).round(), (390 * skala).round());
      final png = await bild.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/gespraech_${'$i'.padLeft(3, '0')}.png').writeAsBytesSync(png!.buffer.asUint8List());
      bild.dispose();
    }
    game.dispose();
    await karte.dispose();
  });
}
