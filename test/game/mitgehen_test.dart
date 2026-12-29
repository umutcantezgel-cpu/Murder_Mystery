import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../party_widgets/klasse_hilfe.dart';
import 'probe_szene.dart';

/// Eine Person, die man ansprechen kann.
class _Strasse extends ProbeSzene {
  _Strasse(super.daten);
  final List<Command> gesagt = [];

  (double, double) get hier => (detektivX, detektivY);

  @override
  String? npcAktion(String npcId) => 'Ansprechen';

  @override
  void send(Command command) => gesagt.add(command);
}

void main() {
  testWidgets('Wen man anspricht, der darf weitergehen: Die Figur geht mit', (t) async {
    final daten = klassenDaten('ravensmoor');
    final s = _Strasse(daten);
    final wer = daten.npcKennung.values.first;
    final (ix, iy) = s.hier;
    // Vier Kacheln weit frei: dort steht die Person, und so weit kann sie noch gehen.
    final richtung = [(1.0, 0.0), (0.0, 1.0), (-1.0, 0.0), (0.0, -1.0)].firstWhere((r) => s.raster.freieBahn(ix, iy, ix + r.$1 * 4.5, iy + r.$2 * 4.5, 0.3));
    var weit = 2.0;
    void stelle() {
      s.leute = {wer: (ix + richtung.$1 * weit, iy + richtung.$2 * weit)};
      s.zeigeWelt();
    }

    stelle();
    final game = MordakteGame(session: s);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 25));
    }
    final (px, py) = s.leute![wer]!;
    expect(game.tippen(game.worldToScreen(px, py, 0.6)), isTrue);
    for (var i = 0; i < 160 && s.gesagt.isEmpty; i++) {
      weit = (weit + 0.06).clamp(0, 4.4);
      stelle();
      await t.pump(const Duration(milliseconds: 25));
    }
    expect(weit, greaterThan(2.5), reason: 'sie ist wirklich weitergegangen');
    expect(s.gesagt.whereType<Interact>().map((c) => c.target), [wer]);
    await t.pumpWidget(const SizedBox());
    game.dispose();
    await s.dispose();
  });
}
