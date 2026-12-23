// Bildwerkstatt: das erste Bild einer Akte. So steht die Kamera zu Beginn, bevor sie zum
// Detektiv fährt: ganzer Schauplatz samt Umgebung, je Akte ein PNG. Nur zum Ansehen.
// Aufruf: flutter test tool/bild/auftakt_bogen_test.dart  →  build/bild/auftakt_<akte>.png
// Mit AKTE=<id> nur eine Akte, KULISSE=<name> für eine andere Umgebung, BREITE/HOEHE für das Format (Vorgabe 844 × 390 quer),
// FOLGE=<n> für den Ablauf in n Bildern.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';

import '../../test/party_widgets/klasse_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  probeKulisse = Platform.environment['KULISSE'];
  final env = Platform.environment;
  final breite = double.parse(env['BREITE'] ?? '844'), hoehe = double.parse(env['HOEHE'] ?? '390');
  final faelle = [
    for (final d in Directory('content/party').listSync().whereType<Directory>())
      if (File('${d.path}/raeume.json').existsSync()) d.uri.pathSegments[d.uri.pathSegments.length - 2],
  ]..sort();
  for (final fall in faelle) {
    if (env['AKTE'] != null && env['AKTE'] != fall) continue;
    test('Auftakt $fall', () async {
      final daten = klassenDaten(fall);
      final n = daten.karte.figuren.length > 8 ? 8 : 6;
      final karte = PartyKartenSession(klassenSitzung(fall: fall, n: n, pfad: daten.kanon.pfade.first));
      final game = MordakteGame(session: karte)
        ..kameraPassend = false
        ..umgebung = const SzenenUmgebung(mitte: ui.Color(0xFF1B1A2A), rand: ui.Color(0xFF0E0D16))
        ..onGameResize(Vector2(breite, hoehe));
      game.update(1 / 30);
      await Future<void>.delayed(const Duration(milliseconds: 1));
      for (var k = 0; k < 6; k++) {
        game.update(1 / 30);
        final probe = ui.PictureRecorder();
        game.render(ui.Canvas(probe));
        probe.endRecording().dispose();
      }
      // Die Fahrt läuft auf einer echten Uhr: FOLGE=<n> Bilder über knapp fünf Sekunden.
      final folge = int.parse(env['FOLGE'] ?? '1');
      final uhr = Stopwatch()..start();
      for (var b = 0; b < folge; b++) {
        while (uhr.elapsedMilliseconds < b * 5000 / (folge - 1).clamp(1, 999)) {
          await Future<void>.delayed(const Duration(milliseconds: 15));
          game.update(1 / 60);
        }
        final rec = ui.PictureRecorder();
        final c = ui.Canvas(rec)..scale(2);
        c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0910));
        game.render(c);
        final bild = await rec.endRecording().toImage((breite * 2).round(), (hoehe * 2).round());
        final png = await bild.toByteData(format: ui.ImageByteFormat.png);
        Directory('build/bild').createSync(recursive: true);
        File('build/bild/auftakt_$fall${folge > 1 ? '_${'$b'.padLeft(2, '0')}' : ''}.png').writeAsBytesSync(png!.buffer.asUint8List());
        bild.dispose();
      }
      game.dispose();
      await karte.dispose();
    });
  }
}
