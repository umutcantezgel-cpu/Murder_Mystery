// Bildwerkstatt: ein Zimmer, wie man es vorfindet, und dasselbe Zimmer, nachdem
// jemand alles angefasst hat: Möbel offen, Tür abgeschlossen, Lampen aus.
// Aufruf: AKTE=<id> ORT=x,y flutter test tool/bild/dinge_bogen_test.dart
//   →  build/bild/dinge_<akte>_<schritt>.png
// ZOOM, SKALA wie beim Szenenbogen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/scene/ding_oeffnung.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';

import '../../test/game/probe_szene.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

double _zahl(String n, double v) => double.tryParse(Platform.environment[n] ?? '') ?? v;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Dinge', () async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
    final akte = Platform.environment['AKTE'] ?? 'ravensmoor';
    final ort = (Platform.environment['ORT'] ?? '12.5,5.0').split(',').map(double.parse).toList();
    final skala = _zahl('SKALA', 1.5), breite = _zahl('BREITE', 844), hoehe = _zahl('HOEHE', 480);
    final daten = klassenDaten(akte);
    final szene = ProbeSzene(daten, start: (ort[0], ort[1]))..beleuchtung = const SzenenLicht(dunkel: 0.55, taschenlampe: false);
    final game = MordakteGame(session: szene)
      ..umgebung = SzenenUmgebung.nacht
      ..onGameResize(Vector2(breite, hoehe));
    game.userZoom = _zahl('ZOOM', 1.2);
    var nr = 0;
    Future<void> bild(String name) async {
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)..scale(skala);
      c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0A0E));
      game.render(c);
      final b = await rec.endRecording().toImage((breite * skala).round(), (hoehe * skala).round());
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/dinge_${akte}_${nr++}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
      b.dispose();
    }

    void lauf(double dauer) {
      for (var t = 0.0; t < dauer - 1e-6; t += 1 / 30) {
        game.update(1 / 30);
        final probe = ui.PictureRecorder();
        game.render(ui.Canvas(probe));
        probe.endRecording().dispose();
      }
    }

    lauf(6);
    await bild('vorher');
    for (final p in daten.szenario.map.props) {
      if (DingOeffnung.kann(p)) szene.dinge[(p.x, p.y)] = DingStand.offen;
    }
    for (final t in daten.kanon.graph.tueren.values) {
      for (final k in t.kacheln) {
        szene.dinge[(k.x, k.y)] = DingStand.verschlossen;
      }
    }
    lauf(0.35);
    await bild('mitten');
    lauf(1.5);
    await bild('offen');
    for (final p in daten.szenario.map.props) {
      if (p.spec.light) szene.dinge[(p.x, p.y)] = DingStand.aus;
    }
    lauf(1);
    await bild('dunkel');
    szene.dispose();
  }, timeout: const Timeout(Duration(minutes: 5)));
}
