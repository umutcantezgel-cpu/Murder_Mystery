// Bildwerkstatt: zeichnet echte Spielbilder (Karte, Figuren, Licht, Nebel) je Akte
// als PNG, so wie der Renderer sie im Abend zeigt. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/szene_bogen_test.dart  →  build/bild/szene_<akte>_<nr>.png
// Mit AKTE=<id> nur eine Akte, KULISSE=<name> für eine andere Umgebung, BREITE/HOEHE für das Format (Vorgabe 844 × 390 quer),
// SKALA für die Auflösung (Vorgabe 2), ZOOM für den Benutzer-Zoom, ORT=x,y (mehrere mit ;) für feste Stellen,
// FOLGE=<n> und TAKT=<Sekunden> für eine Bildfolge.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';

import '../../test/party_widgets/klasse_hilfe.dart';

String? _env(String n) => Platform.environment[n];
double _zahl(String n, double v) => double.tryParse(_env(n) ?? '') ?? v;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  probeKulisse = Platform.environment['KULISSE'];

  // Alle Akten mit Raumplan, auch neue.
  final faelle = [
    for (final d in Directory('content/party').listSync().whereType<Directory>())
      if (File('${d.path}/raeume.json').existsSync()) d.uri.pathSegments[d.uri.pathSegments.length - 2],
  ]..sort();
  for (final fall in faelle) {
    if (_env('AKTE') != null && _env('AKTE') != fall) continue;
    test('Szenenbogen $fall', () async {
      await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
      final daten = klassenDaten(fall);
      final graph = daten.kanon.graph;
      final figuren = daten.karte.figuren;
      // Stellen: bei jeder dritten Figur, einen Schritt davor.
      final fest = _env('ORT')?.split(';').map((o) => o.split(',').map(double.parse).toList());
      final raster = daten.szenario.map;
      final stellen = fest != null
          ? [for (final o in fest) (o[0], o[1])]
          : [
              for (var i = 0; i < figuren.length && i < 16; i += figuren.length > 10 ? 5 : 2)
                (figuren[i].x + 1.0, figuren[i].y + 1.0),
            ];
      final n = figuren.length > 8 ? 8 : 6;
      final breite = _zahl('BREITE', 844), hoehe = _zahl('HOEHE', 390), skala = _zahl('SKALA', 2);
      for (var i = 0; i < stellen.length; i++) {
        final sitzung = klassenSitzung(fall: fall, n: n, pfad: daten.kanon.pfade.first);
        final karte = PartyKartenSession(sitzung);
        final (x, y) = stellen[i];
        final frei = raster.charAt(x.floor(), y.floor()) == '.' && graph.raumAn(x, y) != null;
        final game = MordakteGame(session: karte)
          ..kameraPassend = false
          ..umgebung = const SzenenUmgebung(mitte: ui.Color(0xFF1B1A2A), rand: ui.Color(0xFF0E0D16))
          ..onGameResize(Vector2(breite, hoehe));
        game.userZoom = _zahl('ZOOM', 1);
        karte.setzeDetektiv(frei ? x : figuren[i].x, frei ? y : figuren[i].y + 0.8, facing: -2.3);
        for (var k = 0; k < 60; k++) {
          game.update(1 / 30);
          if (k == 0) await Future<void>.delayed(const Duration(milliseconds: 1));
        }
        // Der Etablierungsschwenk läuft auf einer echten Uhr; eine Eingabe bricht ihn ab.
        game.stick = const ui.Offset(0.001, 0.06);
        game.update(1 / 60);
        game.stick = ui.Offset.zero;
        for (var k = 0; k < 40; k++) {
          game.update(1 / 30);
          // Überblendungen (Cutaway, Nebel) laufen beim Zeichnen weiter.
          final probe = ui.PictureRecorder();
          game.render(ui.Canvas(probe));
          probe.endRecording().dispose();
        }
        // FOLGE=<n>: n Bilder nacheinander, TAKT Sekunden auseinander.
        final folge = _zahl('FOLGE', 1).round(), takt = _zahl('TAKT', 0.1);
        for (var b = 0; b < folge; b++) {
          if (b > 0) {
            for (var t = 0.0; t < takt - 1e-6; t += 1 / 30) {
              game.update(1 / 30);
            }
          }
          final rec = ui.PictureRecorder();
          final c = ui.Canvas(rec)..scale(skala);
          c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0910));
          game.render(c);
          final bild = await rec.endRecording().toImage((breite * skala).round(), (hoehe * skala).round());
          final png = await bild.toByteData(format: ui.ImageByteFormat.png);
          Directory('build/bild').createSync(recursive: true);
          File('build/bild/szene_${fall}_$i${folge > 1 ? '_${'$b'.padLeft(3, '0')}' : ''}.png').writeAsBytesSync(png!.buffer.asUint8List());
          bild.dispose();
        }
        game.dispose();
        await karte.dispose();
      }
    });
  }
}
