// Das Gruppenfoto am Ende des Abends: In jeder Akte und bei jeder Personenzahl
// steht jede Figur frei auf dem Boden, und keine verdeckt eine andere ganz.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/party/gruppenfoto.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';
import 'klasse_hilfe.dart';

void main() {
  for (final fall in const ['schlosskeller', 'gewoelbe', 'ravensmoor', 'nachtexpress', 'blue_palm']) {
    test('$fall: Alle haben bei jeder Personenzahl einen freien Platz', () {
      final daten = klassenDaten(fall), karte = daten.szenario.map, raster = TileGrid(karte);
      final sitzung = PartySitzung(daten);
      addTearDown(sitzung.dispose);
      for (var n = sitzung.minRollen; n <= sitzung.maxRollen; n++) {
        final a = Fotoaufstellung.finde(raster, karte.rooms, n);
        final alle = [...a.plaetze, a.detektiv];
        expect(a.plaetze, hasLength(n));
        expect(a.reihen.fold(0, (x, y) => x + y), n);
        for (final (i, p) in alle.indexed) {
          expect(raster.canStand(p.dx, p.dy, 0.16), isTrue, reason: '$n Personen, Platz $i');
          for (final q in alle.skip(i + 1)) {
            expect((p - q).distance, greaterThan(0.5), reason: '$n Personen');
          }
        }
        // Ein Bild, ein Raum: Keine Wand trennt die Gruppe.
        expect({for (final p in alle) karte.roomAt(p.dx.floor(), p.dy.floor())?.id}, hasLength(1), reason: '$n Personen');
      }
    });
  }

  testWidgets('Am Ende hängt das Foto mit den Namen am Tisch über der Akte', (t) async {
    t.view.physicalSize = const Size(400, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = klassenSitzung(n: 12, pfad: 'ahmet');
    addTearDown(s.dispose);
    s.namen[s.besetzt.first] = 'Kim';
    spieleBis(s, PartyPhase.ende);
    await t.pumpWidget(MaterialApp(
      locale: const Locale('de'),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(400, 900), disableAnimations: true),
        child: Scaffold(body: SingleChildScrollView(child: Gruppenfoto.sitzung(s))),
      ),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Kim'), findsOneWidget);
    for (final r in s.besetzt) {
      expect(find.textContaining(s.spielerName(r)), findsWidgets);
    }
    // Wer es war, steht auf dem Bild anders da als die anderen (siehe SzenenFoto.taeter).
    final szene = t.widget<GameView>(find.byType(GameView)).session as GruppenfotoSzene;
    expect((szene.jubel, szene.taeter), (s.ende.richtig, s.daten.npcKennung['ahmet']));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
  });
}
