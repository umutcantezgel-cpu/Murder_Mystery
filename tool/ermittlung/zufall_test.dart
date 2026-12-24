// Sucht Sackgassen: spielt Kapitel viele Male in zufälliger Reihenfolge durch und nennt, wo es nicht weitergeht.
// `bauen.py` geht immer denselben, braven Weg. Wer erst den Koffer öffnet und dann fragt, sieht mehr.
//   flutter test --no-pub tool/ermittlung/zufall_test.dart       alle Kapitel, je 40 Mal
//   KAP=geschichte_15,nachtexpress_08 MAL=300 …                  nur diese, öfter
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';

import 'zuege.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Kein Kapitel hat eine Sackgasse', () async {
    final alle = await Ermittlungen.verzeichnis();
    final nur = Platform.environment['KAP']?.split(',');
    final mal = int.parse(Platform.environment['MAL'] ?? '40');
    final mitgenommen = <String>{}, sackgassen = <String>[];
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: mitgenommen);
      final k = g.kapitel;
      mitgenommen.addAll([for (final f in k.fakten) if (f.bleibt) f.id]);
      if (nur != null && !nur.contains(id)) continue;
      final wo = <String, int>{};
      for (var i = 0; i < mal; i++) {
        final zufall = Random(i);
        final s = ErmittlungsStand(k, mitgebracht: g.mitgebracht);
        final gezeigt = <String>{};
        for (var n = 0; !s.zuEnde && n < 6000; n++) {
          final z = zuege(s, gezeigt);
          if (z.isEmpty) break;
          z[zufall.nextInt(z.length)].tu();
        }
        if (s.zuEnde) continue;
        final satz = 'letztes Ziel ${s.ziele.last.id}, es fehlt ${[for (final f in k.fakten) if (!s.weiss(f.id)) f.id].join(', ')}';
        wo[satz] = (wo[satz] ?? 0) + 1;
      }
      sackgassen.addAll([for (final e in wo.entries) '$id, ${e.value} von $mal Mal: ${e.key}']);
    }
    expect(sackgassen, isEmpty, reason: sackgassen.join('\n'));
  }, timeout: Timeout.none);
}
