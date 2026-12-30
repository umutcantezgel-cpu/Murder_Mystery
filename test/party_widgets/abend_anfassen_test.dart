// Am Spieleabend lässt sich anfassen, was herumsteht: hinsetzen, Schränke öffnen, Klavier spielen. Am Fall ändert das
// nichts, und kein Möbel verrät, wo gesucht werden könnte.
import 'package:flame/game.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/game/nebenbei.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import 'hilfe.dart';

const _akten = ['ravensmoor', 'nachtexpress', 'schlosskeller', 'gewoelbe', 'abendfrieden', 'blue_palm', 'sendeschluss', 'siegel', 'zartbitter', 'maskenball'];

(PartySitzung, PartyKartenSession) _abend(String akte, {PartyDaten? daten, bool inWidget = false}) {
  final s = PartySitzung(daten ?? akteDaten(akte), wuerfel: const FesterWuerfel.neutral());
  s.einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad(s.kanon.pfade.first, s.kanon.pfade).code);
  spieleBis(s, PartyPhase.entscheidungen);
  final k = PartyKartenSession(s);
  if (!inWidget) addTearDown(k.dispose);
  return (s, k);
}

void main() {
  test('In jeder Akte antworten Möbel, und wo gesucht wird, geht nichts von selbst auf', () {
    var alle = 0, auf = 0, sitze = 0;
    for (final akte in _akten) {
      final (s, k) = _abend(akte);
      final entscheidung = s.laufendeEntscheidung!.id, wahl = {...k.wahl};
      var hier = 0;
      for (final p in s.daten.szenario.map.props) {
        final a = k.dingAktion(p.x, p.y);
        if (a == null) continue;
        hier++;
        k.benutzeDing(p.x, p.y);
        if (k.sitztAuf(p.x, p.y)) {
          sitze++;
          expect(k.dingAktion(p.x, p.y)!.aktion, oberflaeche.buero_aufstehen);
          k.benutzeDing(p.x, p.y);
          final ich = k.world.value!.detectives.first;
          expect(k.raster.canStand(ich.x, ich.y, 0.2), isTrue, reason: '$akte: ${a.name}');
        } else if (k.dinge[(p.x, p.y)] == DingStand.offen) {
          auf++;
          if (p.type != 'piano') {
            for (final h in s.daten.szenario.hotspots) {
              expect((h.x - p.x).abs() + (h.y - p.y).abs(), greaterThan(1), reason: '$akte: ${a.name} steht an ${h.id}');
            }
          }
          expect(k.dingAktion(p.x, p.y)!.aktion, p.type == 'piano' ? Nebenbei.klimpern.wort(oberflaeche) : oberflaeche.ermittlung_ding_schliessen);
        }
      }
      expect(hier, greaterThan(3), reason: akte);
      alle += hier;
      expect((s.laufendeEntscheidung!.id, s.zug, s.vorschlag), (entscheidung, null, null));
      expect(k.wahl, wahl);
    }
    // ignore: avoid_print
    print('$alle Dinge antworten am Abend, $auf gehen auf, $sitze Sitzplätze');
  });

  test('Wer sitzt, steht auf, sobald die Wahl getroffen ist, und findet seinen Weg', () {
    for (final akte in ['ravensmoor', 'nachtexpress', 'blue_palm', 'sendeschluss']) {
      final (s, k) = _abend(akte);
      final sessel = s.daten.szenario.map.props.firstWhere((p) => k.dingAktion(p.x, p.y)?.aktion == Nebenbei.hinsetzen.wort(oberflaeche));
      k.benutzeDing(sessel.x, sessel.y);
      expect(k.sitztAuf(sessel.x, sessel.y), isTrue);
      s.schlageVor(s.laufendeEntscheidung!.richtig[s.spiel.pfad]!);
      expect(k.dingAktion(sessel.x, sessel.y), isNull, reason: 'die Entscheidung liegt vor');
      s.bestaetigen();
      k.szenenSchritt(1 / 60);
      expect(k.aktionsFehler.value, isFalse, reason: akte);
      expect(k.sitztAuf(sessel.x, sessel.y), isFalse, reason: akte);
      for (var i = 0; i < 1500 && k.detektivGeht; i++) {
        k.szenenSchritt(1 / 60);
      }
      expect(k.detektivGeht, isFalse, reason: akte);
    }
  });

  testWidgets('Nur mit E: hinsetzen, aufstehen, dann zur nächsten Spur', (t) async {
    final (s, k) = _abend('nachtexpress', inWidget: true);
    final game = MordakteGame(session: k);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    Future<void> warte(int bilder) async {
      for (var i = 0; i < bilder; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
    }

    await warte(120);
    final sitz = [
      for (final p in s.daten.szenario.map.props)
        if (k.dingAktion(p.x, p.y)?.aktion == Nebenbei.hinsetzen.wort(oberflaeche)) p,
    ];
    // Eine Bank, vor der sonst nichts in Reichweite ist.
    for (final p in sitz) {
      final davor = k.raster.nearestWalkable(p.x, p.y)!;
      k.move(davor.x + 0.5, davor.y + 0.5, 0);
      await warte(20);
      if (game.target.value?.label == Nebenbei.hinsetzen.wort(oberflaeche)) break;
    }
    expect(game.target.value?.label, Nebenbei.hinsetzen.wort(oberflaeche));
    game.triggerAction();
    await warte(60);
    expect(game.target.value?.label, oberflaeche.buero_aufstehen);
    game.triggerAction();
    await warte(80);
    expect(game.target.value, isNull);
    expect(k.wahl, contains(game.zumZiel.value));
    expect(game.freieWahl, isTrue);
    game.triggerAction();
    for (var i = 0; i < 100 && s.vorschlag == null; i++) {
      await warte(20);
    }
    expect(s.vorschlag, isNotNull, reason: 'Bei der Spur angekommen, fragt die Akte nach');
    await t.pumpWidget(const SizedBox());
    await k.dispose();
  });

  test('Nachts sind draußen nur die unterwegs, die nachts wach sind, und nie dort, wo gesucht wird', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final wer = <String>{};
    for (final akte in _akten) {
      final (s, k) = _abend(akte, daten: await PartyDaten.laden(rootBundle, fall: akte));
      final aussen = [for (final r in s.daten.szenario.map.rooms) if (r.outdoor) r];
      for (var i = 0; i < 400; i++) {
        if (i % 40 == 0) {
          for (final t in k.kleines) {
            wer.add(t.art);
            if (i > 0) continue;
            expect(aussen.any((r) => t.x >= r.x && t.x < r.x + r.w && t.y >= r.y && t.y < r.y + r.h), isTrue, reason: '$akte: ${t.id}');
            expect(s.daten.szenario.hotspots.every((h) => dist(h.x + 0.5, h.y + 0.5, t.x, t.y) > 0.8), isTrue, reason: '$akte: ${t.id}');
          }
        }
        k.szenenSchritt(1 / 20);
      }
    }
    expect(wer, containsAll(['igel', 'maus', 'eidechse', 'hase', 'moewe']));
    expect(wer.intersection({'taube', 'spatz', 'dohle', 'rotkehlchen'}), isEmpty);
  });
}
