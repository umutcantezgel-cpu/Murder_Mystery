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
}
