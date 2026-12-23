// Bildwerkstatt: Porträts (Fotoabzug der Oberfläche) aller Figuren aller Akten
// als PNG. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/portraet_bogen_test.dart  →  build/bild/portraets.png
// AKTE=schlosskeller: nur diese Akte. GROESSE=320: Kantenlänge je Bild.
// Die letzte Reihe zeigt dieselben Bilder als kleine runde Marken (44 px).
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ui/widgets/portrait.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  test('Porträtbogen', () async {
    final akte = Platform.environment['AKTE'];
    final g = double.tryParse(Platform.environment['GROESSE'] ?? '') ?? 176;
    final looks = <LookDef>[];
    for (final d in Directory('content/party').listSync().whereType<Directory>().toList()..sort((a, b) => a.path.compareTo(b.path))) {
      final datei = File('${d.path}/figuren.json');
      if (!datei.existsSync() || (akte != null && !d.path.endsWith(akte))) continue;
      final j = jsonDecode(datei.readAsStringSync()) as Map<String, dynamic>;
      for (final f in (j['figuren'] as List).cast<Map<String, dynamic>>()) {
        looks.add(LookDef.fromJson(renderLook(f.cast<String, Object?>())));
      }
    }
    const rand = 8.0, klein = 44.0;
    final spalten = math.max(1, (1960 / (g + rand)).floor());
    final zeilen = (looks.length / spalten).ceil();
    final breite = spalten * (g + rand) + rand;
    final proZeile = ((breite - rand) / (klein + rand)).floor();
    final hoehe = zeilen * (g + rand) + rand + (looks.length / proZeile).ceil() * (klein + rand);
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    c.drawRect(Rect.fromLTWH(0, 0, breite, hoehe), Paint()..color = const Color(0xFF2A2630));
    void bild(LookDef l, Offset o, double s, {bool rund = false}) {
      c.save();
      c.translate(o.dx, o.dy);
      if (rund) c.clipPath(Path()..addOval(Rect.fromLTWH(0, 0, s, s)));
      PortraitPainter(look: l).paint(c, Size.square(s));
      c.restore();
    }

    for (var i = 0; i < looks.length; i++) {
      bild(looks[i], Offset(rand + (i % spalten) * (g + rand), rand + (i ~/ spalten) * (g + rand)), g);
      bild(looks[i], Offset(rand + (i % proZeile) * (klein + rand), zeilen * (g + rand) + rand + (i ~/ proZeile) * (klein + rand)), klein, rund: true);
    }
    final fertig = await rec.endRecording().toImage(breite.round(), hoehe.round());
    final png = await fertig.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/bild').createSync(recursive: true);
    File('build/bild/portraets.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}
