// Der Gast-Detektiv wählt auf der Karte: Wer ein Ziel der laufenden Frage
// antippt, merkt dessen Option vor wie in der Liste; daneben geschieht nichts.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/gast_karte_session.dart';
import 'package:mordakte/game/game_view.dart';

import 'online_hilfe.dart';

void main() {
  testWidgets('Antippen auf der Karte merkt die Option vor', (t) async {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
    final ben = LiveGast(raum, spielerId: 'g1');
    await zeigeImThema(t, (c) => gastSeiteLive(ben));
    spieleBisSitz(raum, 'entscheidungen', detektiv: 'g1', leiter: 'gastgeber', ersteEntscheidung: true);
    ben.geaendert();
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    final ansicht = find.byKey(const ValueKey('gast-karte'));
    final karte = t.widget<GameView>(ansicht).session as GastKarteSession;
    expect(karte.wahl, isNotEmpty);
    expect(karte.vorgemerkt, isNull);
    t.widget<GameView>(ansicht).onWahl!('niemand');
    await t.pump();
    expect(karte.markiert, isNull);
    // Rasterweise tippen, bis ein Ziel getroffen ist: echte Finger, echte Stelle.
    final feld = t.getRect(ansicht);
    for (var y = feld.top + 20; y < feld.bottom && karte.markiert == null; y += 24) {
      for (var x = feld.left + 20; x < feld.right && karte.markiert == null; x += 24) {
        await t.tapAt(Offset(x, y));
        await t.pump();
      }
    }
    final option = karte.markiert;
    expect(option, isNotNull);
    expect(karte.wahl.keys, contains(karte.vorgemerkt));
    expect(karte.optionZu(karte.vorgemerkt!), option);
    expect(find.byKey(const ValueKey('option-bestaetigen')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
