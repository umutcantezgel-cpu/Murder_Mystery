// Würfelt die Nächte des Puppenhauses und schreibt sie als Codes nach content/puppenhaus/naechte.json.
//
//   dart run tool/puppenhaus/naechte.dart            alle Häuser
//   dart run tool/puppenhaus/naechte.dart villa      nur dieses Haus, die anderen bleiben
//   dart run tool/puppenhaus/naechte.dart tage       die Nächte der Tage nach content/puppenhaus/tage.json
//
// Dieselben Zahlen geben immer dieselben Nächte. Wer Stufen oder Regeln ändert, ändert damit alle:
// Die Sterne im Spielstand hängen an der Nummer der Nacht, nicht an ihrem Inhalt.
import 'dart:convert';
import 'dart:io';

import 'package:mordakte/puppenhaus/bauer.dart';
import 'package:mordakte/puppenhaus/code.dart';

/// Sechzehn Nächte je Haus, von leicht nach schwer ([stufen]).
const _plan = {
  'villa': [0, 0, 0, 1, 1, 1, 1, 1, 2, 2, 1, 2, 2, 2, 2, 3],
  'hotel': [0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3, 2, 3, 2, 3, 3],
  'museum': [1, 1, 2, 2, 2, 2, 2, 3, 2, 3, 3, 3, 3, 3, 3, 4],
  'theater': [1, 2, 2, 2, 3, 2, 3, 3, 3, 3, 4, 3, 4, 3, 4, 4],
  'burg': [2, 2, 2, 3, 3, 3, 3, 4, 3, 4, 3, 4, 4, 4, 4, 5],
  'dampfer': [2, 2, 3, 3, 3, 4, 3, 4, 4, 4, 4, 5, 4, 5, 5, 5],
};

/// Die Nacht des Tages, von Montag bis Sonntag.
const _woche = [0, 1, 2, 2, 3, 4, 5];
const _wochen = 52;

void main(List<String> nur) {
  final haeuser = ((jsonDecode(File('content/puppenhaus/haeuser.json').readAsStringSync()) as Map)['haeuser'] as List).cast<Map<String, Object?>>();
  if (nur.contains('tage')) return _tage(haeuser);
  final ziel = File('content/puppenhaus/naechte.json');
  final alles = ziel.existsSync() ? (jsonDecode(ziel.readAsStringSync()) as Map).cast<String, Object?>() : <String, Object?>{};
  for (final (i, h) in haeuser.indexed) {
    final id = h['id']! as String;
    if (nur.isNotEmpty && !nur.contains(id)) continue;
    final codes = <String>[], zeile = StringBuffer();
    for (final (j, stufe) in _plan[id]!.indexed) {
      final n = wuerfleNacht(i * 100 + j + 1, haus: i, tueren: h['tueren']! as int, stufe: stufe, dinge: (h['dinge']! as List).length);
      codes.add(Nachtcode.schreibe(n));
      zeile.write(' $stufe:${n.saetze.length}/${knifflig(n).toStringAsFixed(1)}');
    }
    alles[id] = codes;
    stdout.writeln('$id (Stufe:Sätze/verzwickt)$zeile');
  }
  ziel.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert({for (final h in haeuser) h['id']! as String: ?alles[h['id']]})}\n');
}

/// Jeden Tag ein anderes Haus; weil es sechs sind, wandern sie durch die Woche.
void _tage(List<Map<String, Object?>> haeuser) {
  final codes = [
    for (var i = 0; i < _wochen * 7; i++)
      () {
        final h = i % haeuser.length;
        return Nachtcode.schreibe(wuerfleNacht(20000 + i, haus: h, tueren: haeuser[h]['tueren']! as int, stufe: _woche[i % 7], dinge: (haeuser[h]['dinge']! as List).length));
      }(),
  ];
  File('content/puppenhaus/tage.json').writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(codes)}\n');
  stdout.writeln('${codes.length} Tage, ${codes.toSet().length} verschiedene');
}
