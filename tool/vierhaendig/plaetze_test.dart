// Was man zum Schreiben einer Stelle für vier Hände wissen muss: Worum es im Kapitel geht, wer da ist und an welchem
// Möbel noch nichts liegt.
//
//   AKTE=ravensmoor flutter test --no-pub tool/vierhaendig/plaetze_test.dart
//
// Schreibt nach build/vierhaendig/<akte>.txt.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte_core/mordakte_core.dart' show Tuning;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final akte = Platform.environment['AKTE'];
  test('Plätze', () async {
    final v = await Ermittlungen.verzeichnis(rootBundle);
    final aus = <String, StringBuffer>{};
    for (final id in v.kapitel) {
      final reihe = id.substring(0, id.lastIndexOf('_'));
      if (akte != null && akte != reihe) continue;
      final g = await v.lade(id, mitgenommen: const {}), k = g.kapitel, s = ErmittlungsStand(k);
      final karte = ErmittlungsKarte(g.daten, s, onZiel: ({stelle, person}) {});
      final graph = g.daten.kanon.graph, b = aus[reihe] ??= StringBuffer();
      final belegt = [for (final st in k.stellen) ?karte.platz(st.platz), for (final p in s.personen.values) ?karte.platz(p)];
      b
        ..writeln('== $id: ${k.titel}. ${k.untertitel} (${k.akte}, ${k.zeit})')
        ..writeln('   Leute: ${[for (final p in s.personen.entries) if (!k.tot.contains(p.key)) '${p.key}@${karte.raumVon(p.value)}'].join(', ')}')
        ..writeln('   Stellen: ${[for (final st in k.stellen) st.titel].join(', ')}');
      final raeume = <String, List<String>>{};
      for (final e in graph.einrichtung.values) {
        final raum = graph.raumAn(e.x + 0.5, e.y + 0.5)?.id;
        if (raum == null || !karte.betretbar(raum) || k.dinge.containsKey(e.id)) continue;
        final x = e.x + 0.5, y = e.y + 0.5;
        if (belegt.any((p) => math.sqrt((p.$1 - x) * (p.$1 - x) + (p.$2 - y) * (p.$2 - y)) < 1.6)) continue;
        if (![for (final (dx, dy) in const [(0, 1), (1, 0), (-1, 0), (0, -1)]) karte.raster.canStand(x + dx, y + dy, Tuning.playerRadius)].any((x) => x)) continue;
        (raeume[raum] ??= []).add('${e.id}=${e.name}');
      }
      for (final r in raeume.entries) {
        // Von gleichen Stühlen genügt einer.
        final namen = <String>{};
        b.writeln('   ${graph.raeume[r.key]!.anzeigename}: ${[for (final e in r.value) if (namen.add(e.split('=').last)) e].take(9).join(', ')}');
      }
      await karte.dispose();
    }
    Directory('build/vierhaendig').createSync(recursive: true);
    for (final e in aus.entries) {
      File('build/vierhaendig/${e.key}.txt').writeAsStringSync('${e.value}');
    }
  }, timeout: const Timeout(Duration(minutes: 5)));
}
