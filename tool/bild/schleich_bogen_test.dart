// Bildwerkstatt: ein Gespräch belauschen und jemandem folgen, als Bildfolge.
// Aufruf: flutter test tool/bild/schleich_bogen_test.dart
//   →  build/bild/schleich_<gang>_<nr>.png
// ZOOM, SKALA, BREITE, HOEHE wie beim Szenenbogen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/schleichen.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

import '../../test/game/probe_szene.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

double _zahl(String n, double v) => double.tryParse(Platform.environment[n] ?? '') ?? v;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final skala = _zahl('SKALA', 1.5), breite = _zahl('BREITE', 844), hoehe = _zahl('HOEHE', 480);

  Future<void> folge(String name, (double, double) start, Map<String, (double, double)> leute, Schleichen Function(ProbeSzene) gang, List<(double, String, void Function(ProbeSzene, MordakteGame)?)> takte) async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
    final szene = ProbeSzene(klassenDaten('ravensmoor'), start: start)
      ..leute = leute
      ..beleuchtung = const SzenenLicht(dunkel: 0.5, taschenlampe: false);
    final game = MordakteGame(session: szene)
      ..umgebung = SzenenUmgebung.nacht
      ..onGameResize(Vector2(breite, hoehe));
    game.userZoom = _zahl('ZOOM', 1.2);
    void lauf(double dauer) {
      for (var t = 0.0; t < dauer - 1e-6; t += 1 / 30) {
        game.update(1 / 30);
        final probe = ui.PictureRecorder();
        game.render(ui.Canvas(probe));
        probe.endRecording().dispose();
      }
    }

    lauf(6);
    szene.schleiche(gang(szene));
    var nr = 0;
    for (final (dauer, wort, tun) in takte) {
      tun?.call(szene, game);
      lauf(dauer);
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)..scale(skala);
      c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0A0E));
      game.render(c);
      final b = await rec.endRecording().toImage((breite * skala).round(), (hoehe * skala).round());
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/schleich_${name}_${nr++}_$wort.png').writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    }
    szene.dispose();
  }

  test('Belauschen', () async {
    final id = klassenDaten('ravensmoor').npcKennung.values.toList();
    await folge(
      'lauschen',
      (8.5, 13.6),
      {id[0]: (3.5, 12.5), id[1]: (4.5, 12.5)},
      (s) => Belauschen(s.raster, leute: {id[0]: (3.5, 12.5), id[1]: (4.5, 12.5)}, saetze: [
        LauschSatz(id[0], 'Der Brief muss heute Nacht noch verschwinden.'),
        LauschSatz(id[1], 'Er liegt längst nicht mehr dort, wo du denkst.'),
        LauschSatz(id[0], 'Dann hat ihn jemand gefunden.'),
      ]),
      [
        (0.8, 'fern', null),
        (2.2, 'nah', (s, g) => g.tippen(g.worldToScreen(4.6, 14.5))),
        (1.3, 'da', null),
        (0.7, 'unruhe', null),
        (0.9, 'blick', null),
        (1.2, 'verdacht', (s, g) => g.tippen(g.worldToScreen(6.3, 12.6))),
        (1.6, 'entdeckt', null),
      ],
    );
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('Folgen', () async {
    final id = klassenDaten('ravensmoor').npcKennung.values.first;
    await folge(
      'folgen',
      (2.5, 10.5),
      {id: (6.5, 12.5)},
      (s) => Verfolgen(s.raster, person: id, start: (6.5, 12.5), halte: const [SchleichHalt(12.5, 11.5, pause: 1, umdrehen: true), SchleichHalt(20.5, 13.5)]),
      [
        (2.6, 'los', null),
        (2.4, 'halle', (s, g) => g.tippen(g.worldToScreen(8.5, 11.5))),
        (1.0, 'unruhe', null),
        (1.0, 'umgedreht', null),
        (2.5, 'weiter', (s, g) => g.tippen(g.worldToScreen(12.5, 11.5))),
        (4.0, 'zimmer', null),
      ],
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}
