// Bildwerkstatt: die Hintergrundbilder der Oberfläche (`assets/kulissen/`). Zeichnet je Akte
// die leeren Räume an den Kamerastellen der Einstimmung mit dem Renderer des Spiels. Diese Stellen
// sind geprüft: Dort liegt nie etwas, das man finden kann (R15).
// Aufruf: flutter test tool/bild/kulissen_test.dart  →  build/kulissen/<akte>_<kapitel>.png
// AKTE=<id> nur eine Akte, BREITE/HOEHE (Vorgabe 1920 × 1200), NAH für den Zoom (Vorgabe 1.7).
// Danach: tool/bild/kulissen.sh wählt aus und verkleinert.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/dia_session.dart';
import 'package:mordakte/party/einstimmungsbilder.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final env = Platform.environment;
  double zahl(String n, double v) => double.tryParse(env[n] ?? '') ?? v;
  final breite = zahl('BREITE', 1920), hoehe = zahl('HOEHE', 1200), nah = zahl('NAH', 1.7);
  final akten = [
    for (final d in Directory('content/party').listSync().whereType<Directory>())
      if (File('${d.path}/raeume.json').existsSync()) d.uri.pathSegments[d.uri.pathSegments.length - 2],
  ]..sort();
  for (final akte in akten) {
    if (env['AKTE'] != null && env['AKTE'] != akte) continue;
    test('Kulissen $akte', () async {
      final daten = await PartyDaten.laden(rootBundle, fall: akte);
      final show = einstimmungsbilder(daten);
      if (show == null) return;
      final leer = Diashow.ausBildern(akte, [
        for (final d in show.dias)
          if (d.baustein.startsWith('vorgeschichte.')) Dia(baustein: d.baustein, kamera: d.kamera, figuren: const []),
      ], trocken: false);
      for (final (i, dia) in leer.dias.indexed) {
        final szene = DiaSession(daten, leer, nr: i, testUhr: () => 0);
        // Halbe Rechengröße, doppelt aufgelöst: So bleiben Linien und Licht wie im Spiel.
        final game = MordakteGame(session: szene)
          ..kameraPassend = false
          ..umgebung = SzenenUmgebung.nacht
          ..onGameResize(Vector2(breite / 1.5, hoehe / 1.5));
        game.userZoom = nah * (dia.kamera.zoom / 1.5);
        for (var k = 0; k < 60; k++) {
          game.update(1 / 30);
          if (k % 10 == 0) await Future<void>.delayed(const Duration(milliseconds: 2));
        }
        final rec = ui.PictureRecorder();
        final c = ui.Canvas(rec)..scale(1.5);
        c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = SzenenUmgebung.nacht.rand);
        game.render(c);
        final bild = await rec.endRecording().toImage(breite.round(), hoehe.round());
        final png = await bild.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/kulissen').createSync(recursive: true);
        File('build/kulissen/${akte}_${dia.baustein.split('.').last}.png').writeAsBytesSync(png!.buffer.asUint8List());
        bild.dispose();
        game.dispose();
        await szene.dispose();
      }
    });
  }
}
