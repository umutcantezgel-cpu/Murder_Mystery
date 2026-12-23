// Bildwerkstatt: Bilder der Diashow zur Einleitung und der Rückblende im
// Finale (Schlosskeller) als PNG, so wie der Renderer sie zeigt. Keine
// Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/rueckblende_bogen_test.dart
//   →  build/bild/dia_<nr>.png, build/bild/rueckblende_<nr>.png
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/dia_session.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

const _breite = 844.0, _hoehe = 390.0;
final double _skala = double.tryParse(Platform.environment['SKALA'] ?? '') ?? 1.5;

/// Wie `_DiashowAnsichtState._sepia`.
const _sepia = ui.ColorFilter.matrix(<double>[0.545, 0.577, 0.142, 0, 0, 0.262, 0.765, 0.126, 0, 0, 0.204, 0.401, 0.348, 0, 0, 0, 0, 0, 1, 0]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
  });

  test('Diashow', () async {
    final show = Diashow.ausJson(jsonDecode(File('content/welt/schlosskeller/diashow.json').readAsStringSync()) as Map<String, Object?>);
    for (var i = 0; i < show.dias.length; i++) {
      var uhr = 0.0;
      final s = DiaSession(klassenDaten(), show, nr: i, testUhr: () => uhr);
      final game = MordakteGame(session: s)
        ..umgebung = SzenenUmgebung.nacht
        ..onGameResize(Vector2(_breite, _hoehe));
      for (var k = 0; k < 90; k++) {
        uhr += 1 / 30;
        _schritt(game);
      }
      await _speichern(game, 'dia_$i', show.dias[i].kamera.zoom, sepia: show.dias[i].stimmung == DiaStimmung.rueckblick);
      game.dispose();
      s.dispose();
    }
  });

  test('Rückblende', () async {
    final s = neueSitzung(rollen: 7, pfad: partyDaten.kanon.pfade.first, daten: klassenDaten());
    spieleBis(s, PartyPhase.finale);
    final k = PartyKartenSession(s, rueckblendeModus: true);
    var uhr = 0.0;
    // ignore: invalid_use_of_visible_for_testing_member
    k.testUhr = () => uhr;
    final game = MordakteGame(session: k)
      ..umgebung = SzenenUmgebung.nacht
      ..onGameResize(Vector2(_breite, _hoehe));
    final rb = s.rueckblende;
    final dauer = rb.schritte.last.minus(rb.schritte.first) / k.zeitraffer;
    const teile = 6;
    var nr = 0;
    while (nr < teile) {
      uhr += 1 / 30;
      _schritt(game, zeichnen: uhr > dauer * (nr + 0.5) / teile - 1.2);
      if (uhr >= dauer * (nr + 0.5) / teile) await _speichern(game, 'rueckblende_${nr++}', 1);
    }
    game.dispose();
    k.dispose();
  });
}

void _schritt(MordakteGame game, {bool zeichnen = true}) {
  game.update(1 / 30);
  if (!zeichnen) return;
  // Überblendungen laufen beim Zeichnen weiter.
  final probe = ui.PictureRecorder();
  game.render(ui.Canvas(probe));
  probe.endRecording().dispose();
}

/// [zoom] vergrößert um die Bildmitte, wie die Ansicht der Diashow.
/// [sepia] legt denselben Farbton darüber wie die Ansicht beim Rückblick.
Future<void> _speichern(MordakteGame game, String name, double zoom, {bool sepia = false}) async {
  final rec = ui.PictureRecorder();
  final c = ui.Canvas(rec)
    ..scale(_skala)
    ..translate(_breite / 2, _hoehe / 2)
    ..scale(zoom)
    ..translate(-_breite / 2, -_hoehe / 2);
  c.drawRect(const ui.Rect.fromLTWH(0, 0, _breite, _hoehe), ui.Paint()..color = const ui.Color(0xFF0B0A0E));
  if (sepia) c.saveLayer(null, ui.Paint()..colorFilter = _sepia);
  game.render(c);
  if (sepia) c.restore();
  final bild = await rec.endRecording().toImage((_breite * _skala).round(), (_hoehe * _skala).round());
  final png = await bild.toByteData(format: ui.ImageByteFormat.png);
  Directory('build/bild').createSync(recursive: true);
  File('build/bild/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  bild.dispose();
}
