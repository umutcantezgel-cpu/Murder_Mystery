// Beim Gehen malt der Browser nur neu, wo jemand geht, alles andere liegt als Bild bereit (lib/game/welt_im_browser.dart).
// Mitten im Schritt muss das aussehen, als wäre alles neu gezeichnet: ohne Löcher, ohne halbe Figuren, ohne alte Schatten.
//   GANG_ORDNER=/tmp/gang flutter test test/ermittlung/browser_gang_test.dart   legt beide Bilder und den Abstand ab
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/altstadt/stand.dart';
import 'package:mordakte/ermittlung/kapitel.dart' show Platz;
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/stil/schonung.dart';

import '../altstadt/hilfe.dart';
import '../altstadt/karte_test.dart' show karteFuer;

const _b = 960, _h = 540;

Future<ui.Image> _bild(MordakteGame game) async {
  final rec = ui.PictureRecorder();
  game.render(ui.Canvas(rec)..drawColor(const ui.Color(0xFF0B0910), ui.BlendMode.src));
  final p = rec.endRecording();
  final b = await p.toImage(_b, _h);
  p.dispose();
  return b;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() {
    MordakteGame.mitStandbild = true;
    Schonung.an = false;
  });

  // Am Kai steht die ganze Klasse in der Sonne auf dem Schnee.
  const kai = ['hinauf24', 'abend24', 'neun24', 'einwurf24', 'barfuss24', 'aufbruch24', 'auftrag24', 'aufstellen24'];
  for (final (id, ereignisse) in [('nachtexpress_08', const <String>[]), ('gewoelbe_06', const <String>[]), ('geschichte_24', kai)]) {
    test('$id: Mitten im Schritt sieht das Bild aus wie frisch gemalt', () async {
      Schonung.an = true;
      final g = await (await Ermittlungen.verzeichnis()).lade(id, mitgenommen: const {});
      final stand = ErmittlungsStand(g.kapitel, gemeinsam: const {'m_vorspann'}, mitgebracht: g.mitgebracht);
      for (final e in ereignisse) {
        stand.geschieht(g.kapitel.ereignisse.firstWhere((x) => x.id == e));
      }
      final karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      if (ereignisse.isNotEmpty) karte.versetze(Platz.kachel(13.5, 17.5));
      final game = MordakteGame(session: karte)..onGameResize(Vector2(_b * 1.0, _h * 1.0));
      Future<void> laufe(int bilder) async {
        for (var i = 0; i < bilder; i++) {
          await Future<void>.delayed(Duration.zero); // der Zustand der Karte kommt als Strom
          game.update(1 / 30);
          final rec = ui.PictureRecorder();
          game.render(ui.Canvas(rec));
          rec.endRecording().dispose();
        }
      }

      await laufe(150); // so lange entsteht der Ort hinter dem Vorhang
      game.bereit.value = true; // sonst meldet das der Takt des Fensters
      var gegangen = 0;
      for (final lauf in const [ui.Offset(-1, 0), ui.Offset(1, 0), ui.Offset(0, 1), ui.Offset(0, -1)]) {
        game.stick = lauf;
        await laufe(14);
        final hier = game.eigenePosition;
        await laufe(1);
        if ((game.eigenePosition - hier).distance > 0.03) gegangen++;
        // Wo viele beieinander stehen, dreht sich einer nach dem anderen um. Die Zeit steht, bis alle dran waren.
        for (var i = 0; i < 24; i++) {
          final rec = ui.PictureRecorder();
          game.render(ui.Canvas(rec));
          rec.endRecording().dispose();
        }
        final mit = await _bild(game);
        MordakteGame.mitStandbild = Schonung.an = false;
        final ohne = await _bild(game);
        MordakteGame.mitStandbild = Schonung.an = true;
        final a = (await mit.toByteData())!.buffer.asUint8List(), b = (await ohne.toByteData())!.buffer.asUint8List();
        final (mittel, grob, abstand) = _abstand(a, b);
        if (Platform.environment['GANG_ORDNER'] case final ordner?) {
          Directory(ordner).createSync(recursive: true);
          debugPrint('$id $lauf: Abstand $mittel, grobe Bildpunkte $grob');
          for (final (n, bild) in [('mit', mit), ('ohne', ohne), ('abstand', await _alsBild(abstand))]) {
            File('$ordner/${id}_${lauf.dx.round()}_${lauf.dy.round()}_$n.png').writeAsBytesSync((await bild.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          }
        }
        // Schritte, Atem und Licht laufen im Browser in Stufen und kleiner gemalt. Das Pflaster am Kai hat im Schneelicht
        // viele feine Kanten.
        expect(mittel, lessThan(ereignisse.isEmpty ? 1.8 : 3.2), reason: '$lauf');
        expect(grob, lessThan(_b * _h * 0.002), reason: '$lauf');
        mit.dispose();
        ohne.dispose();
      }
      expect(gegangen, greaterThan(1), reason: 'Der Detektiv soll dabei wirklich gehen.');
      await karte.dispose();
      stand.dispose();
    });
  }

  for (final zeit in [0, 2]) {
    test('Quer durch die Altstadt (${const ['Tag', '', 'Abend'][zeit]}): Jedes Straßenstück ist fertig, bevor man es sieht', () async {
      Schonung.an = true;
      final karte = karteFuer(neuesLeben(stadtInhalt(), stand: Stadtstand()..zeit = zeit));
      final game = MordakteGame(session: karte)..onGameResize(Vector2(_b * 1.0, _h * 1.0));
      Future<void> laufe(int bilder) async {
        for (var i = 0; i < bilder; i++) {
          await Future<void>.delayed(Duration.zero);
          game.update(1 / 30);
          final rec = ui.PictureRecorder();
          game.render(ui.Canvas(rec));
          rec.endRecording().dispose();
        }
      }

      await laufe(150);
      game.bereit.value = true;
      await laufe(60); // Eine Sekunde steht jeder erst einmal da.
      var weg = 0.0, ort = game.eigenePosition;
      for (final (i, (lauf, bilder)) in const [(ui.Offset(1, 0), 150), (ui.Offset(0, 1), 90), (ui.Offset(-1, 0), 200), (ui.Offset(0, -1), 90), (ui.Offset(1, 1), 120)].indexed) {
        game.stick = lauf;
        await laufe(bilder);
        weg += (game.eigenePosition - ort).distance;
        ort = game.eigenePosition;
        final mit = await _bild(game);
        MordakteGame.mitStandbild = Schonung.an = false;
        final ohne = await _bild(game);
        MordakteGame.mitStandbild = Schonung.an = true;
        final (mittel, grob, abstand) = _abstand((await mit.toByteData())!.buffer.asUint8List(), (await ohne.toByteData())!.buffer.asUint8List());
        if (Platform.environment['GANG_ORDNER'] case final ordner?) {
          Directory(ordner).createSync(recursive: true);
          debugPrint('altstadt $zeit $lauf: Abstand $mittel, grobe Bildpunkte $grob, ${game.eigenePosition}');
          for (final (n, bild) in [('mit', mit), ('ohne', ohne), ('abstand', await _alsBild(abstand))]) {
            File('$ordner/altstadt${zeit}_${i}_$n.png').writeAsBytesSync((await bild.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
          }
        }
        expect(mittel, lessThan(2.4), reason: '$lauf');
        mit.dispose();
        ohne.dispose();
      }
      expect(weg, greaterThan(20), reason: 'Er soll wirklich weit gehen.');
      expect(game.stueckeZuSpaet, 0);
      await karte.dispose();
    });
  }
}

Future<ui.Image> _alsBild(Uint8List punkte) async {
  final puffer = await ui.ImmutableBuffer.fromUint8List(punkte);
  final codec = await ui.ImageDescriptor.raw(puffer, width: _b, height: _h, pixelFormat: ui.PixelFormat.rgba8888).instantiateCodec();
  return (await codec.getNextFrame()).image;
}

/// Mittlerer Abstand je Farbwert, Zahl der Bildpunkte mit grobem Abstand und der Abstand als Bild.
(double, int, Uint8List) _abstand(Uint8List a, Uint8List b) {
  final bild = Uint8List(a.length);
  var summe = 0, grob = 0;
  for (var i = 0; i < a.length; i += 4) {
    var m = 0;
    for (var k = 0; k < 3; k++) {
      final d = (a[i + k] - b[i + k]).abs();
      summe += d;
      if (d > m) m = d;
    }
    if (m > 40) grob++;
    bild[i] = bild[i + 1] = bild[i + 2] = m > 63 ? 255 : m * 4;
    bild[i + 3] = 255;
  }
  return (summe / (a.length * 0.75), grob, bild);
}
