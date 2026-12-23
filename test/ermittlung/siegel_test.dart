import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/block.dart';
import 'package:mordakte/ermittlung/gemeinsam/abgleich.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/siegel.dart';
import 'package:mordakte/ermittlung/stand.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  final kapitel = Kapitel({
    'format': 'ermittlung/1', 'id': 'k', 'akte': 'siegel', 'nr': 1, 'titel': 'T', 'untertitel': '', 'minuten': 1,
    'start': 'a',
    'ziele': [
      {'id': 'z', 'text': 'Öffne die Kassette.', 'fertig': ['m_auf'], 'hilfen': ['Sieh dir den Schreibtisch an.']},
    ],
  });
  ErmittlungsStand stand([Json? alt]) => ErmittlungsStand(kapitel, gemeinsam: const {}, mitgebracht: const {}, stand: alt);

  Future<void> warte(WidgetTester t, [int mal = 24]) async {
    for (var i = 0; i < mal; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  test('Ohne Siegel gibt es nichts zu brechen, mit Siegel bricht es beim dritten Fehler', () {
    final ohne = stand()..entdeckt('r');
    expect((ohne.siegelHeil, ohne.siegelRisse), (false, 0));
    final s = stand()..merke(ErmittlungsStand.siegelMerkmal);
    for (final (risse, heil) in const [(0, true), (1, true), (2, true), (3, false), (3, false)]) {
      expect((s.siegelRisse, s.siegelHeil), (risse, heil));
      // Nach einer Pause sieht das Siegel genauso aus.
      final wieder = stand(s.alsJson());
      expect((wieder.siegelRisse, wieder.siegelHeil), (risse, heil));
      s.entdeckt('r');
    }
    expect(Abgleich.teilbar(ErmittlungsStand.siegelMerkmal), isFalse, reason: 'Ein Siegel gibt es nur allein');
  });

  testWidgets('Ein Riss springt ins Bild, eine Hilfe bricht das Siegel', (t) async {
    final s = stand()..merke(ErmittlungsStand.siegelMerkmal);
    await zeigeImThema(t, (_) => Scaffold(body: Stack(children: [ZieleFenster(stand: s, onZu: () {}), SiegelWacht(stand: s)])), groesse: const Size(360, 640));
    await warte(t);
    expect(find.byType(Goldsiegel), findsNothing);
    s.entdeckt('r');
    await warte(t, 16);
    expect(find.text('Das Siegel hält noch einen Fehler aus.'), findsOneWidget);
    await warte(t, 50);
    expect(find.byType(Goldsiegel), findsNothing);
    expect(find.text('Hilfe (bricht das Siegel)'), findsOneWidget);
    await t.tap(find.byType(Umschlag));
    await warte(t, 24);
    expect(find.textContaining('Das Siegel ist gebrochen'), findsOneWidget);
    expect(s.siegelHeil, isFalse);
    await warte(t, 50);
    expect(t.takeException(), isNull);
  });

  testWidgets('Auf der Titelseite drückt man es auf und nimmt es wieder ab', (t) async {
    var an = false;
    await zeigeImThema(t, (_) => Scaffold(body: StatefulBuilder(builder: (_, setze) => Center(child: SiegelWahl(an: an, onWahl: (x) => setze(() => an = x))))), groesse: const Size(320, 568));
    await warte(t, 4);
    for (final soll in [true, false]) {
      await t.tap(find.byKey(const ValueKey('siegel-wahl')));
      await warte(t, 8);
      expect(an, soll);
      expect(t.widget<Goldsiegel>(find.byType(Goldsiegel)).blass, !soll);
    }
    expect(t.takeException(), isNull);
  });
}
