import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/elstern/stadtbild.dart';
import 'package:mordakte/elstern/vorrat.dart';

/// Alle Städte auf einem Bogen. `STUNDE=22`, `NUR=paris,rom`. Legt `build/bild/elstern_staedte.png` ab.
void main() {
  testWidgets('Stadtbilder', (tester) async {
    final v = Elsternvorrat(jsonDecode(File('content/elstern/vorrat.json').readAsStringSync()) as Map<String, Object?>, 'de');
    final nur = Platform.environment['NUR']?.split(','), stunde = int.parse(Platform.environment['STUNDE'] ?? '12');
    final staedte = [for (final s in v.staedte.values) if (nur == null || nur.contains(s.id)) s];
    final spalten = staedte.length < 5 ? 2 : 6, b = staedte.length < 5 ? 900.0 : 330.0, h = b * 0.56;
    await tester.runAsync(() async {
      final r = ui.PictureRecorder(), c = Canvas(r), zeilen = (staedte.length / spalten).ceil();
      for (final (i, s) in staedte.indexed) {
        c
          ..save()
          ..translate((i % spalten) * (b + 6), (i ~/ spalten) * (h + 6));
        Stadtbild(stadt: s.id, bild: s.bild, zeit: 1440 + (stunde + (nur == null && Platform.environment['STUNDE'] == null ? i % 3 * 5 : 0)) * 60).paint(c, Size(b, h));
        c.restore();
      }
      final bild = await r.endRecording().toImage((spalten * (b + 6)).round(), (zeilen * (h + 6)).round());
      final png = await bild.toByteData(format: ui.ImageByteFormat.png);
      Directory('build/bild').createSync(recursive: true);
      File('build/bild/elstern_staedte.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
