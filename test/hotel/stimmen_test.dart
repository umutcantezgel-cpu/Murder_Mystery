// Emmerich Leise erzählt alles selbst. Wer an `content/hotel/zimmer.json` (geschrieben in `tool/hotel/`) oder an seinen
// Sätzen in den ARB-Dateien etwas ändert, muss es neu aufnehmen (`werkstatt/stimme.py hotel`), sonst bleibt er da still.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/hotel/vorrat.dart';
import 'package:mordakte/klang/kapitelstimme.dart';

void main() {
  for (final s in ['de', 'en']) {
    test('Herr Leise erzählt jede Geschichte und antwortet auf jede Frage ($s)', () {
      final band = Kapitelstimme.aus('hotel', File('assets/klang/stimme/${s == 'de' ? '' : 'en/'}hotel/zeilen.band').readAsBytesSync());
      final v = Hotelvorrat(jsonDecode(File('content/hotel/zimmer.json').readAsStringSync()) as Map<String, dynamic>, s);
      final knoepfe = jsonDecode(File('lib/l10n/app_$s.arb').readAsStringSync()) as Map<String, Object?>;
      final alle = {
        for (final z in v.zimmer) ...[
          z.raetsel,
          z.loesung,
          ...z.winke,
          for (final f in z.falsch) f.antwort,
          for (final f in z.fragen) ?f.dazu,
        ],
        for (final n in v.nacht) ...n.absaetze,
        for (final k in ['gruss', 'wieder', 'alle', 'nun', 'letzter_zu', for (var i = 1; i < 5; i++) 'glocke_$i']) knoepfe['hotel_$k']! as String,
        for (final k in ['ja', 'nein', 'egal']) '${knoepfe['hotel_$k']}.',
      };
      expect(alle.length, greaterThan(700));
      expect([for (final t in alle) if (!band.hat('leise', t)) t], isEmpty, reason: s);
      band.dispose();
    });
  }
}
