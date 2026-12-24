import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/sitze.dart';
import 'package:mordakte_core/mordakte_core.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Sitzplatz? auf(String typ, {String? gestalt, bool east = false, bool rueck = false}) => Sitzplatz.auf(PropDef(type: typ, gestalt: gestalt, x: 3, y: 4), east: east, rueck: rueck);

  test('Wer sitzt, schaut, wohin das Möbel schaut', () {
    expect(auf('chair')!.blick, math.pi / 2);
    expect(auf('chair', east: true)!.blick, 0);
    expect(auf('chair', rueck: true)!.blick, -math.pi / 2);
    expect(auf('chair', east: true, rueck: true)!.blick, math.pi);
    // Eine Bank ohne Rückseite dreht sich nicht um.
    expect(auf('party_bank', rueck: true)!.davor, isFalse);
    // Ein Tisch ist kein Sitz, ein Stuhl mit Tuba auch nicht.
    expect(auf('table'), isNull);
    expect(auf('chair', gestalt: 'tuba'), isNull);
  });

  test('Die Lehne verdeckt die Hüfte, nicht den Kopf und nicht die freie Seite', () {
    final sitz = auf('chair', rueck: true)!, vorn = sitz.lehne(3, 4), mitte = Iso.toScreen(3.5, 4.5, sitz.hoehe / Iso.unitZ);
    expect(vorn.contains(mitte.translate(-12, -10)), isTrue);
    expect(vorn.contains(mitte.translate(14, -4)), isFalse);
  });

  test('Im Kapitel bleibt auf seinem Stuhl, wer darauf gestellt wird', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_22', mitgenommen: const {});
    final karte = ErmittlungsKarte(g.daten, ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    final wo = {for (final n in karte.figurenAnsicht().npcs) n.id: (n.x, n.y)};
    expect(wo.values, containsAll([(35.5, 5.5), (36.5, 5.5), (41.5, 7.5)]));
  });

  test('Auf dem Hocker dreht man sich in jede Richtung, im Theater schauen alle zur Bühne', () {
    final hocker = auf('chair', gestalt: 'schemel', east: true, rueck: true)!;
    expect(hocker.blick, math.pi);
    // Er hat keine Lehne, die vor der Figur stehen könnte.
    expect(hocker.davor, isFalse);
    final reihe = auf('seat', gestalt: 'theatersitze')!;
    expect(reihe.blick, -math.pi / 2);
    expect(reihe.versatz.dx, lessThan(0));
  });

  test('In jedem Kapitel kommt man an alle heran, die sitzen, und auf jedem Platz sitzt nur einer', () async {
    final alle = await Ermittlungen.verzeichnis();
    var plaetze = 0;
    for (final id in alle.kapitel) {
      final g = await alle.lade(id, mitgenommen: const {});
      final karte = ErmittlungsKarte(g.daten, ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), onZiel: ({stelle, person}) {});
      final sitze = {
        for (final m in g.daten.szenario.map.props)
          if (Sitzplatz.auf(m, east: false, rueck: false) != null) (m.x, m.y),
      };
      final graph = g.daten.kanon.graph;
      final leute = {...g.kapitel.personen};
      void pruefe(String wann) {
        final besetzt = <(int, int)>{};
        for (final MapEntry(key: wer, value: wo) in leute.entries) {
          if (wo == null || wo.ort != null) continue;
          final platz = (wo.x.floor(), wo.y.floor());
          if (!sitze.contains(platz)) continue;
          plaetze++;
          expect(besetzt.add(platz), isTrue, reason: '$id, $wann: $wer sitzt auf einem besetzten Platz');
          final raum = graph.raumAn(wo.x, wo.y)?.id;
          final daneben = [
            for (var dy = -1; dy <= 1; dy++)
              for (var dx = -1; dx <= 1; dx++) (platz.$1 + dx + 0.5, platz.$2 + dy + 0.5),
          ];
          expect(daneben.any((p) => graph.raumAn(p.$1, p.$2)?.id == raum && karte.raster.canStand(p.$1, p.$2, Tuning.playerRadius)), isTrue, reason: '$id, $wann: An $wer kommt man nicht heran');
        }
      }

      pruefe('am Anfang');
      for (final e in g.kapitel.ereignisse) {
        leute.addAll(e.personen);
        pruefe(e.id);
      }
      karte.dispose();
    }
    expect(plaetze, greaterThan(200));
  });
}
