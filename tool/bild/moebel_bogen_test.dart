// Bildwerkstatt: zeichnet alle Requisiten einzeln und groß als Bogen
// (ohne Licht, auf ruhigem Boden). Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/moebel_bogen_test.dart  →  build/bild/moebel.png
// Mit AKTE=<id> für die Farben einer Akte, SKALA=<f> für den Maßstab (Vorgabe 2,4),
// NUR=<a,b,…> für einzelne Requisiten, OST=1 für die Blickrichtung nach Osten,
// GESTALT=1 für die Dinge aus `gestaltHoehen` (Telefonzelle, Jukebox, …),
// OFFEN=<0…1> nur Möbel, die aufgehen, so weit offen (mit REIHE=<n> je Zeile).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/ding_oeffnung.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Möbelbogen', () async {
    await (FontLoader('Inter')..addFont(rootBundle.load('assets/fonts/Inter-SemiBold.ttf'))).load();
    final env = Platform.environment;
    final d = await PartyDaten.laden(rootBundle, fall: env['AKTE'] ?? 'ravensmoor');
    final scene = StaticScene.build(d.szenario);
    final nur = env['NUR']?.split(',');
    final gestalten = env['GESTALT'] == '1';
    final offen = double.tryParse(env['OFFEN'] ?? '');
    final hoehen = offen != null ? {for (final a in DingOeffnung.arten) a: 1.0} : gestalten ? gestaltHoehen : {for (final e in propCatalog.entries) e.key: e.value.height};
    final arten = [
      for (final e in hoehen.entries)
        if (e.value > 0.2 && (nur == null || nur.contains(e.key))) e.key,
    ];
    final skala = double.tryParse(env['SKALA'] ?? '') ?? 2.4;
    final jeReihe = int.tryParse(env['REIHE'] ?? '') ?? 9;
    const b = 86.0, h = 128.0;
    final reihen = (arten.length / jeReihe).ceil();
    final rec = ui.PictureRecorder();
    final c = Canvas(rec)..scale(skala);
    c.drawRect(Rect.fromLTWH(0, 0, jeReihe * b, reihen * h), Paint()..color = const Color(0xFF4A4038));
    for (var i = 0; i < arten.length; i++) {
      final fuss = Offset((i % jeReihe + 0.5) * b, (i ~/ jeReihe + 1) * h - 34);
      c.save();
      c.translate(fuss.dx, fuss.dy);
      c.save();
      Iso.applyGround(c);
      c.drawRect(const Rect.fromLTWH(-0.5, -0.5, 1, 1), Paint()..color = const Color(0xFF5A4E44));
      c.restore();
      final m = Iso.toScreen(3.5, 3.5);
      c.translate(-m.dx, -m.dy);
      final p = gestalten || (offen != null && gestaltHoehen.containsKey(arten[i])) ? PropDef(type: 'cabinet', x: 3, y: 3, gestalt: arten[i]) : PropDef(type: arten[i], x: 3, y: 3);
      scene.propPainter.paint(c, p, east: env['OST'] == '1', offen: offen != null);
      scene.propPainter.paintDynamic(c, p, 1.3, east: env['OST'] == '1', night: 1);
      if (offen != null) DingOeffnung(scene.pal).male(c, p, offen, east: env['OST'] == '1');
      c.restore();
      TextPainter(
        text: TextSpan(text: arten[i], style: const TextStyle(fontFamily: 'Inter', fontSize: 7, color: Color(0xFFE8DCC8))),
        textDirection: TextDirection.ltr,
      )
        ..layout()
        ..paint(c, Offset((i % jeReihe) * b + 6, (i ~/ jeReihe + 1) * h - 13));
    }
    final bild = await rec.endRecording().toImage((jeReihe * b * skala).round(), (reihen * h * skala).round());
    final png = await bild.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/moebel.png').writeAsBytesSync(png!.buffer.asUint8List());
    scene.dispose();
  });
}
