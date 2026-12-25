// Bildwerkstatt: Porträts (Fotoabzug der Oberfläche) aller Figuren aller Akten
// als PNG. Keine Behauptungen; nur zum Ansehen.
// Aufruf: flutter test tool/bild/portraet_bogen_test.dart  →  build/bild/portraets.png
// AKTE=schlosskeller: nur diese Akte. GROESSE=320: Kantenlänge je Bild.
// MIENEN=1: von einigen Figuren alle Stimmungen, Blinzeln und Sprechen.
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
    if (Platform.environment['MIENEN'] != null) {
      final auswahl = [for (final i in (Platform.environment['MIENEN']!.split(','))) looks[(int.tryParse(i) ?? 0) % looks.length]];
      final bilder = <PortraitPainter Function(LookDef)>[
        for (final s in PortraitStimmung.values) (l) => PortraitPainter(look: l, stimmung: s, kante: const Color(0xFFFFB45A)),
        (l) => PortraitPainter(look: l, lid: 0.55),
        (l) => PortraitPainter(look: l, lid: 1, kante: const Color(0xFF6FB6FF)),
        (l) => PortraitPainter(look: l, mund: 0.4),
        (l) => PortraitPainter(look: l, stimmung: PortraitStimmung.freundlich, mund: 0.8),
      ];
      final spalten = (bilder.length / 2).ceil();
      final rec = ui.PictureRecorder(), c = Canvas(rec);
      for (var y = 0; y < auswahl.length * 2; y++) {
        for (var x = 0; x < spalten && (y % 2) * spalten + x < bilder.length; x++) {
          c.save();
          c.translate(x * (g + 8), y * (g + 8));
          bilder[(y % 2) * spalten + x](auswahl[y ~/ 2]).paint(c, Size.square(g));
          c.restore();
        }
      }
      final i = await rec.endRecording().toImage((spalten * (g + 8)).round(), (auswahl.length * 2 * (g + 8)).round());
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/portraets_mienen.png').writeAsBytesSync((await i.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
      return;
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
