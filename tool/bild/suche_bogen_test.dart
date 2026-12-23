// Bildwerkstatt: Antippen, Hingehen, Suchen und Finden als Bildfolge, so wie der
// Renderer es im Abend zeigt. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AKTE=<id> flutter test tool/bild/suche_bogen_test.dart
//   →  build/bild/suche_<akte>_<nr>_<schritt>.png
// RUNDE=<n> wählt die Ermittlungsrunde, PECH=1 lässt den Wurf misslingen, ZOOM, SKALA wie beim Szenenbogen.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flame/game.dart' show Vector2;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../../test/party_widgets/hilfe.dart';
import '../../test/party_widgets/klasse_hilfe.dart';

double _zahl(String n, double v) => double.tryParse(Platform.environment[n] ?? '') ?? v;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Suche', () async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
    final fall = Platform.environment['AKTE'] ?? 'schlosskeller';
    final skala = _zahl('SKALA', 1.5), breite = _zahl('BREITE', 844), hoehe = _zahl('HOEHE', 390);
    final daten = klassenDaten(fall);
    final s = PartySitzung(daten, wuerfel: Platform.environment['PECH'] == null ? const FesterWuerfel.neutral() : const FesterWuerfel.pech());
    s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(daten.kanon.pfade.first, daten.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen, runde: _zahl('RUNDE', 1).round());
    final karte = PartyKartenSession(s);
    final game = MordakteGame(session: karte)
      ..umgebung = SzenenUmgebung.nacht
      ..onGameResize(Vector2(breite, hoehe));
    game.userZoom = _zahl('ZOOM', 1.6);
    var nr = 0;
    Future<void> bild(String name) async {
      final rec = ui.PictureRecorder();
      final c = ui.Canvas(rec)..scale(skala);
      c.drawRect(ui.Rect.fromLTWH(0, 0, breite, hoehe), ui.Paint()..color = const ui.Color(0xFF0B0A0E));
      game.render(c);
      final b = await rec.endRecording().toImage((breite * skala).round(), (hoehe * skala).round());
      final png = await b.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/suche_${fall}_${'${nr++}'.padLeft(2, '0')}_$name.png').writeAsBytesSync(png!.buffer.asUint8List());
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

    // Erstes durchsuchbares Ziel der laufenden Entscheidung.
    final e = s.laufendeEntscheidung!;
    final ziel = [
      for (final o in e.optionen)
        if (s.karte.ziele[o.id] case final z? when z.person == null) z,
    ].firstOrNull ?? s.karte.ziele[e.optionen.first.id]!;
    final raster = TileGrid(daten.szenario.map);
    final f = ziel.person == null ? null : s.karte.figuren.firstWhere((f) => f.id == ziel.person);
    final zx = f?.x ?? ziel.x! + 0.5, zy = f?.y ?? ziel.y! + 0.5;
    // Freier Startplatz, ein paar Schritte entfernt im selben Raum.
    for (final d in const [(2.6, 1.6), (1.6, 2.6), (-2.6, 1.6), (2.6, -1.6), (-1.6, -2.6), (-2.6, -1.6), (1.4, 1.4), (-1.4, 1.4)]) {
      final x = zx + d.$1, y = zy + d.$2;
      if (raster.canStand(x, y, Tuning.playerRadius) && raster.roomAtPos(x, y)?.id == ziel.raum) {
        karte.setzeDetektiv(x, y);
        break;
      }
    }
    lauf(2);
    game.stick = const ui.Offset(0.001, 0.01);
    game.update(1 / 60);
    game.stick = ui.Offset.zero;
    lauf(1);
    await bild('ruhe');
    game.tippen(game.worldToScreen(zx, zy));
    lauf(0.1);
    await bild('tipp');
    lauf(0.4);
    await bild('laeuft');
    lauf(3);
    await bild('da');
    s.schlageVor(ziel.option);
    s.bestaetigen();
    for (var i = 0; i < 400 && karte.figurenPose != SzenenPose.suchen && karte.figurenPose != SzenenPose.befragen; i++) {
      lauf(1 / 30);
    }
    for (var i = 0; i < 4 && s.zug?.phase == RundenZugPhase.aktion; i++) {
      lauf(i == 0 ? 0.15 : 0.6);
      await bild('handlung$i');
    }
    for (var i = 0; i < 400 && s.zug?.phase == RundenZugPhase.aktion; i++) {
      lauf(1 / 30);
    }
    if (s.zug?.phase == RundenZugPhase.wurf) s.wuerfeln();
    if (s.zug?.phase == RundenZugPhase.tischruf) {
      s.tischruf(Tischruf.umweg);
    } else {
      s.fundGelesen();
    }
    for (final (i, dauer) in const [0.2, 0.35, 0.6, 0.6, 1.6].indexed) {
      lauf(dauer);
      await bild('ausgang$i');
    }
    game.dispose();
    await karte.dispose();
  });
}
