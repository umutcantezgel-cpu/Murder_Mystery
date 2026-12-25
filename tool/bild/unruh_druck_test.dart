// Bildwerkstatt: das Handbuch zum „Haus Unruh“ als PDF. Keine Behauptungen; nur zum Ansehen.
// Aufruf: AUFLAGE=4711 SPRACHE=en flutter test --no-pub tool/bild/unruh_druck_test.dart   →  build/bild/unruh_handbuch_<auflage>_<sprache>.pdf
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/unruh/druck.dart';
import 'package:mordakte/unruh/handbuch.dart';

import '../../test/unruh/hilfe.dart';

void main() {
  final auflage = int.parse(Platform.environment['AUFLAGE'] ?? '4711'), sprache = Platform.environment['SPRACHE'] ?? 'de';
  testWidgets('Handbuch $auflage', (t) async {
    final v = vorratVonPlatte(sprache);
    await t.runAsync(() async {
      final d = await (await Handbuchdruck.laden(buch: Handbuch(auflage), vorrat: v, papagei: v.papagei(sprache), l: lookupL(Locale(sprache)))).datei();
      File('build/bild/unruh_handbuch_${auflage}_$sprache.pdf')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(d.bytes);
      stdout.writeln('${d.name}: ${d.bytes.length ~/ 1024} kB');
    });
  });
}
