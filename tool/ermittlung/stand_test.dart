// Spielt ein Kapitel bis zu einem Merkmal vor und schreibt den Stand so, wie ihn die App speichert. Damit
// lässt sich im Browser mitten in ein Kapitel springen: Inhalt der Datei als `localStorage`-Eintrag setzen,
// Seite neu laden, Kapitel öffnen.
//   KAP=geschichte_01 BIS=verhoer:v_sommerfeld ZIEL=/tmp/stand.json flutter test --no-pub tool/ermittlung/stand_test.dart
// Mehrere Merkmale mit Komma: bis alle gelten. Ohne BIS bis kurz vor dem Bericht. FERTIG=geschichte_01,geschichte_02 trägt dazu gelöste Kapitel ein.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

import '../../test/ermittlung/kapitel_test.dart' show spiele;

class _Da implements Exception {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stand schreiben', () async {
    final e = Platform.environment;
    final kap = e['KAP']!, bis = e['BIS'], fertig = (e['FERTIG'] ?? '').split(',').where((x) => x.isNotEmpty);
    final alle = await Ermittlungen.verzeichnis();
    final mitgenommen = <String>{};
    for (final id in alle.kapitel.takeWhile((id) => id != kap)) {
      final s = ErmittlungsStand((await alle.lade(id, mitgenommen: mitgenommen)).kapitel, gemeinsam: const {}, mitgebracht: const {});
      spiele(s);
      mitgenommen.addAll(s.bleibende.map((f) => f.id));
      s.dispose();
    }
    final g = await alle.lade(kap, mitgenommen: mitgenommen);
    final s = ErmittlungsStand(g.kapitel, gemeinsam: const {}, mitgebracht: g.mitgebracht)..merke('m_vorspann');
    try {
      spiele(s, jeSchritt: () {
        if (bis == null ? s.berichtOffen : bis.split(',').every(s.weiss)) throw _Da();
      });
    } on _Da {
      // So weit sollte es gehen.
    }
    final eintraege = {
      'flutter.mordakte.ermittlung.$kap': jsonEncode({...s.alsJson(), 'zeit': DateTime.now().millisecondsSinceEpoch}),
      'flutter.mordakte.ermittlungen': jsonEncode({
        'fertig': {for (final f in fertig) f: [3, 20]},
        'merker': const <String>[],
        'mitgenommen': mitgenommen.toList(),
      }),
    };
    File(e['ZIEL'] ?? '/tmp/stand.json').writeAsStringSync(jsonEncode({for (final x in eintraege.entries) x.key: jsonEncode(x.value)}));
    stdout.writeln('Stand von $kap: ${s.ziele.where((z) => !s.erreicht(z)).map((z) => z.text).join(' ')}');
  });
}
