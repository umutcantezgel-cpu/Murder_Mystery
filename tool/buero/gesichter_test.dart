// Schreibt das Aussehen aller Leute aus besuche.txt nach tool/buero/gesichter.json. Nur nötig, wenn jemand Neues dazukommt.
//   flutter test --no-pub tool/buero/gesichter_test.dart && python3 tool/buero/bauen.py
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Gesichter', () async {
    final leute = <String, String>{};
    for (final z in File('tool/buero/besuche.txt').readAsLinesSync()) {
      if (!z.startsWith('@wer ')) continue;
      final [id, quelle, ...] = [for (final t in z.substring(5).split(' | ')) t.trim()];
      leute[id] = quelle;
    }
    final aus = <String, Object?>{};
    for (final MapEntry(key: id, value: quelle) in leute.entries) {
      final (ort, wer) = switch (quelle.split(':')) { [final o, final w] => (o, w), _ => (quelle, id) };
      if (RegExp(r'_\d+$').hasMatch(ort)) {
        final s = ort.lastIndexOf('_');
        final j = jsonDecode(File('content/ermittlung/${ort.substring(0, s)}/${ort.substring(s + 1)}.json').readAsStringSync()) as Map;
        aus[id] = (j['neue'] as List).cast<Map>().firstWhere((p) => p['id'] == wer)['look'];
      } else {
        final d = await Ermittlungen.ort(ort);
        aus[id] = d.szenario.suspectById[d.npcKennung[wer] ?? wer]!.look.toJson();
      }
    }
    File('tool/buero/gesichter.json').writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(aus)}\n');
  });
}
