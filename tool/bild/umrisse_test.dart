// Misst, wie viel von seinem Rechteck jedes Ding der Nahaufnahme wirklich bedeckt.
// Aufruf nach neuen oder geänderten Dingen: flutter test tool/bild/umrisse_test.dart
//   →  lib/handgriffe/bild/umrisse.g.dart, zum Ansehen mit ZEIGE=harke,spaten auch als Punktbild
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';

import '../../test/handgriffe/umriss_hilfe.dart';

void main() {
  testWidgets('Umrisse', (t) async {
    final aus = StringBuffer('// Erzeugt von tool/bild/umrisse_test.dart, nicht von Hand ändern.\n/// Je Ding 16 Zeilen zu 16 Feldern. Was fehlt, füllt sein Rechteck fast aus.\nconst Map<String, String> umrisse = {\n');
    final zeige = (Platform.environment['ZEIGE'] ?? '').split(',');
    await t.runAsync(() async {
      for (final was in fundstuecke.keys.toList()..sort()) {
        final u = await misstUmriss(was);
        if (u == null) continue;
        aus.writeln("  '$was': '$u',");
        if (zeige.contains(was)) {
          stdout.writeln('$was\n${[for (var i = 0; i < 16; i++) int.parse(u.substring(i * 4, i * 4 + 4), radix: 16).toRadixString(2).padLeft(16, '0').replaceAll('0', ' .').replaceAll('1', ' #')].join('\n')}');
        }
      }
    });
    File('lib/handgriffe/bild/umrisse.g.dart').writeAsStringSync('$aus};\n');
  });
}
