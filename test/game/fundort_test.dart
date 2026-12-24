// Das Opfer eines Falls: Wer den Schlag nicht überlebt hat, liegt oder sitzt während
// der Ermittlung dort, wo man ihn fand, und steht nicht mehr bei den anderen.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/iso_math.dart';
import 'package:mordakte/game/scene/ruhestatt.dart';
import 'package:mordakte/game/scene/static_scene.dart';
import 'package:mordakte/party/karte_session.dart';

import '../party_widgets/klasse_hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final faelle = [
    for (final d in Directory('content/party').listSync().whereType<Directory>())
      if (File('${d.path}/raeume.json').existsSync()) d.uri.pathSegments[d.uri.pathSegments.length - 2],
  ]..sort();

  for (final fall in faelle) {
    final opfer = (jsonDecode(File('content/party/$fall/figuren.json').readAsStringSync()) as Map)['opfer'] as Map;
    final tot = (opfer['status'] as String).startsWith('Tot');

    test('$fall: ${tot ? 'Das Opfer ruht am Fundort' : 'Das Opfer lebt und steht bei den anderen'}', () async {
      final daten = klassenDaten(fall);
      final karte = PartyKartenSession(klassenSitzung(fall: fall, n: 6, pfad: daten.kanon.pfade.first));
      final id = daten.npcKennung[opfer['id']]!;
      final figur = karte.figurenAnsicht().npcs.firstWhere((n) => n.id == id);
      expect(figur.alive, !tot);
      expect(karte.ruhende.keys, tot ? [id] : isEmpty);
      expect(karte.figurenAnsicht().npcs.where((n) => !n.alive), hasLength(tot ? 1 : 0));
      if (tot) {
        final scene = StaticScene.build(daten.szenario);
        for (final r in daten.fundorte) {
          expect(daten.kanon.graph.raumAn(r.x, r.y), isNotNull);
          if (r.sitzt) expect(scene.sitzplatz(r.x, r.y)?.sitz, isNotNull, reason: 'Dort steht nichts, worauf man sitzen kann.');
          expect(RuhestattMaler.lage(scene, r).feld.contains(Iso.toScreen(r.x, r.y)), isTrue);
        }
      }
      await karte.dispose();
    });
  }
}
