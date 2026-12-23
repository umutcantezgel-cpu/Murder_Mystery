// Der Bildtakt auf dem Handy: Steht alles still, zeichnet das Spiel nur jedes
// zweite Bild (Akku). Läuft jemand, zeichnet es wieder jedes, und die Zeit im
// Spiel vergeht in beiden Fällen gleich schnell. Am Rechner bleibt jedes Bild.
import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/mordakte_game.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import 'hilfe.dart';

const _bild = Duration(microseconds: 16667);

void main() {
  late PartyKartenSession karte;

  Future<MordakteGame> zeige(WidgetTester t) async {
    final s = PartySitzung(akteDaten('schlosskeller'), wuerfel: const FesterWuerfel.neutral());
    s.einrichten(rollen: 7, detektiv: 'w', code: FallCode.fuerPfad(s.kanon.pfade.first, s.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen);
    karte = PartyKartenSession(s);
    final game = MordakteGame(session: karte);
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: GameWidget(game: game)));
    for (var i = 0; i < 300; i++) {
      await t.pump(_bild);
    }
    return game;
  }

  Future<int> bilder(WidgetTester t, MordakteGame game, int n) async {
    final vorher = game.gezeichnet;
    for (var i = 0; i < n; i++) {
      await t.pump(_bild);
    }
    return game.gezeichnet - vorher;
  }

  testWidgets('Handy: im Stillstand halber Takt, beim Laufen voller', (t) async {
    final game = await zeige(t);
    expect(await bilder(t, game, 60), inInclusiveRange(28, 42));
    final start = game.eigenePosition;
    // Irgendein Platz, der ein paar Schritte entfernt und zu Fuß erreichbar ist.
    final ziel = [
      for (var x = 0; x < 30; x++)
        for (var y = 0; y < 30; y++) Offset(x + 0.5, y + 0.5),
    ].where((p) => (p - start).distance > 4).firstWhere((p) => game.tippen(game.worldToScreen(p.dx, p.dy)));
    await bilder(t, game, 6);
    expect(await bilder(t, game, 20), greaterThanOrEqualTo(19), reason: 'unterwegs nach $ziel');
    expect(game.eigenePosition, isNot(start));
    karte.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Rechner: jedes Bild', (t) async {
    final game = await zeige(t);
    expect(await bilder(t, game, 60), 60);
    karte.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.windows));
}
