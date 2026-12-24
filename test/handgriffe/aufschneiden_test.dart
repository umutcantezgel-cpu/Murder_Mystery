import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/aufschneiden_spiel.dart';
import 'package:mordakte/handgriffe/bild/schnittgut.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Führt die Hand mit [tempo] an der Kante entlang, [neben] daneben.
Schnitthindernis? _schneide(AufschneidenSpiel s, double tempo, {Offset neben = Offset.zero}) {
  Schnitthindernis? erstes;
  for (var hand = s.geschnitten, i = 0; i < 2000 && !s.durch && erstes == null; i++) {
    hand += tempo * 0.02;
    erstes = s.fuehre(s.stelle(hand) + neben);
    s.schritt(0.02);
  }
  return erstes;
}

void main() {
  setUpAll(echteSchriften);

  for (final was in Schnittgut.values) {
    test('${was.name}: langsam geht es auf, zu schnell oder daneben bleibt sie stehen', () {
      final s = AufschneidenSpiel({...schnittSzene, 'was': was.name});
      s.schritt(2);
      expect(_schneide(s, 60), Schnitthindernis.zuSchnell);
      s.schritt(2);
      final bis = s.geschnitten;
      expect(bis, lessThan(s.laenge / 2));
      expect(s.fuehre(s.ort + const Offset(0, 40)), Schnitthindernis.daneben);
      s.schritt(2);
      expect(s.geschnitten, bis);
      expect(_schneide(s, 12), isNull);
      expect(s.durch, isTrue);
      expect(s.fertig, isFalse);
      s.schritt(2);
      expect(s.fertig, isTrue);
      expect(s.ergebnis.guete, 3);
    });
  }

  test('Drei Tipps schneiden auch dann ganz durch, wenn man sie gleich hintereinander nimmt', () {
    final s = AufschneidenSpiel(schnittSzene);
    s
      ..tipp()
      ..tipp()
      ..tipp();
    for (var i = 0; i < 400; i++) {
      s.schritt(0.05);
    }
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 1);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: Schere nehmen, ansetzen, entlangführen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, schnittSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final spiel = AufschneidenSpiel(schnittSzene), p = Schnittbild.platz(Schnittgut.lavendel);
      final (frei, u) = freieFlaeche(t);
      final mass = math.min(frei.width / p.width, frei.height / p.height);
      Offset ort(Offset o) => (frei.center + (o - p.center) * mass) * u;
      final z = await t.startGesture(ort(const Offset(12, 27)));
      for (var i = 1; i <= 10; i++) {
        await z.moveTo(Offset.lerp(ort(const Offset(12, 27)), ort(spiel.bahn.first), i / 10)!);
        await t.pump(const Duration(milliseconds: 16));
      }
      for (var i = 0; i < 500; i++) {
        await z.moveTo(ort(spiel.stelle(i * 0.2)));
        await t.pump(const Duration(milliseconds: 16));
      }
      await z.up();
      await warte(t, 40);
      await t.tap(find.byKey(const Key('aufschneiden-fertig')));
      await warte(t, 10);
      expect(find.text('Es riecht nach Lavendel.'), findsOneWidget);
      await t.tap(find.text('Weiter').last);
      await warte(t, 4);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.gefunden, {'schnitt'});
    });
  }

  testWidgets('Drei Tipps, und der Brief ist offen', (t) async {
    await zeigeHandgriff(t, schnittSzene, groesse: const Size(1280, 720), onFertig: (_) {});
    // Der Tipp setzt sie an und schneidet das erste Stück.
    await t.tap(find.byKey(const Key('handgriff-tipp')));
    await warte(t, 30);
    for (var i = 0; i < 2; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t, 30);
    }
    await warte(t, 60);
    expect(find.byKey(const Key('aufschneiden-fertig')), findsOneWidget);
  });
}
