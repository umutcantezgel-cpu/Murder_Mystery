// Das Standbild (lib/game/scene/standbild.dart) spart nur Arbeit: Das Bild
// muss aussehen, als wäre alles neu gezeichnet.
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/party/karte_session.dart';

import 'klasse_hilfe.dart';

const _b = 844, _h = 390;

Future<ui.Image> _bild(MordakteGame game) async {
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec)..drawRect(ui.Rect.fromLTWH(0, 0, _b * 1.0, _h * 1.0), ui.Paint()..color = const ui.Color(0xFF0B0910));
  game.render(c);
  final pic = rec.endRecording();
  final img = await pic.toImage(_b, _h);
  pic.dispose();
  return img;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => MordakteGame.mitStandbild = true);

  for (final fall in ['ravensmoor', 'gewoelbe', 'blue_palm']) {
    test('$fall: gleiches Bild mit und ohne Standbild', () async {
      final daten = klassenDaten(fall);
      final figuren = daten.karte.figuren;
      final karte = PartyKartenSession(klassenSitzung(fall: fall, n: 6, pfad: daten.kanon.pfade.first));
      final game = MordakteGame(session: karte)
        ..kameraPassend = false
        ..onGameResize(Vector2(_b * 1.0, _h * 1.0));
      karte.setzeDetektiv(figuren[2].x, figuren[2].y + 0.8, facing: -2.3);
      for (final lauf in [ui.Offset.zero, const ui.Offset(0.7, 0.4), const ui.Offset(-0.6, 0.6)]) {
        game.stick = lauf;
        for (var k = 0; k < 90; k++) {
          game.update(1 / 30);
          if (k == 50) game.stick = ui.Offset.zero;
          final rec = ui.PictureRecorder();
          game.render(ui.Canvas(rec));
          rec.endRecording().dispose();
        }
        final gemalt = game.standbilderGemalt;
        expect(gemalt, greaterThan(0));
        final mit = await _bild(game);
        expect(game.standbilderGemalt, gemalt, reason: 'In Ruhe wird nichts neu gemalt.');
        MordakteGame.mitStandbild = false;
        final ohne = await _bild(game);
        MordakteGame.mitStandbild = true;
        final a = (await mit.toByteData())!.buffer.asUint8List(), b = (await ohne.toByteData())!.buffer.asUint8List();
        final ordner = Platform.environment['STANDBILD_ORDNER'];
        if (ordner != null) {
          for (final (n, i) in [('mit', mit), ('ohne', ohne)]) {
            File('$ordner/${fall}_${n}_${lauf.dx}.png').writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          }
        }
        final (mittel, grob) = _abstand(a, b);
        printOnFailure('$fall $lauf: Abstand $mittel, grobe Bildpunkte $grob');
        // Die Bildstücke sind einmal mehr abgetastet: feine Kanten weichen leicht ab.
        expect(mittel, lessThan(1.2));
        expect(grob, lessThan(_b * _h * 0.002));
        mit.dispose();
        ohne.dispose();
      }
    });
  }
}

/// Mittlerer Abstand je Farbwert und Zahl der Bildpunkte mit grobem Abstand.
(double, int) _abstand(Uint8List a, Uint8List b) {
  var summe = 0, grob = 0;
  for (var i = 0; i < a.length; i += 4) {
    var m = 0;
    for (var k = 0; k < 3; k++) {
      final d = (a[i + k] - b[i + k]).abs();
      summe += d;
      if (d > m) m = d;
    }
    if (m > 40) grob++;
  }
  return (summe / (a.length * 0.75), grob);
}
