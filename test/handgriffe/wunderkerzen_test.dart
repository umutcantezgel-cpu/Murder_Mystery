import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/wunderkerzen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

const _frei = Rect.fromLTRB(2, 15, 55, 107);

/// Lässt [n] Bilder vergehen und sammelt, was geschieht.
List<Kerzenereignis> _lauf(WunderkerzenSpiel s, int n) => [
  for (var i = 0; i < n; i++)
    for (final (was, _) in s.schritt(0.02)) was,
];

/// Reißt das Streichholz an und steckt damit [i] an.
void _zuende(WunderkerzenSpiel s, int i) {
  expect(s.greife(s.holz), Kerzengriff.holz);
  for (var k = 0; k <= 10; k++) {
    s.ziehe(Offset.lerp(s.schachtel.centerRight, s.schachtel.centerLeft, k / 10)!);
    _lauf(s, 1);
  }
  expect(s.brennt, isTrue);
  s.ziehe(s.ruhe(i));
  _lauf(s, 80);
  s.lasse();
  expect(s.paare[i].an, isTrue);
}

void main() {
  setUpAll(echteSchriften);

  test('Ein Streichholz brennt nur, wenn man es schnell zieht', () {
    final s = WunderkerzenSpiel(kerzenSzene)..stelleAuf(_frei);
    s.greife(s.holz);
    for (var k = 0; k <= 200; k++) {
      s.ziehe(Offset.lerp(s.schachtel.centerRight, s.schachtel.centerLeft, k / 200)!);
      _lauf(s, 4);
    }
    expect(s.brennt, isFalse);
    s.lasse();
    _lauf(s, 60);
    expect((s.holz - s.holzRuhe).distance, lessThan(0.2));
    _zuende(s, 6);
    expect(s.holzWeg, isTrue);
  });

  test('Von da an geht es nur von Hand zu Hand, und in einer Böe gar nicht', () {
    final s = WunderkerzenSpiel(kerzenSzene)..stelleAuf(_frei);
    _zuende(s, 6);
    // Wer im Dunkeln steht, hat nichts weiterzugeben.
    expect(s.greife(s.orte[0]), Kerzengriff.dunkel);
    expect(s.haelt, isNull);
    // Bis zum Übernächsten reicht kein Arm.
    expect(s.greife(s.spitze(6)), Kerzengriff.brennt);
    s.ziehe(s.ruhe(2));
    _lauf(s, 20);
    expect(s.paare[2].glut, 0);
    s.lasse();
    // Warten, bis der Wind kommt, und dann zum Nachbarn: Es dauert, bis er vorbei ist.
    expect(_lauf(s, 400), contains(Kerzenereignis.boe));
    while (s.boe < 0.6) {
      _lauf(s, 1);
    }
    s
      ..greife(s.spitze(6))
      ..ziehe(s.ruhe(7));
    _lauf(s, 30);
    expect(s.paare[7].glut, 0);
    expect(_lauf(s, 140), contains(Kerzenereignis.angesteckt));
    expect(s.paare[7].an, isTrue);
  });

  for (final (name, frei) in const [('hoch', _frei), ('quer', Rect.fromLTRB(1.4, 9.1, 110.9, 53.3)), ('Handy quer', Rect.fromLTRB(2, 15, 121, 40))]) {
    test('$name: Jeder ist zu erreichen, und am Ende brennen alle', () {
      final s = WunderkerzenSpiel(kerzenSzene)..stelleAuf(frei);
      for (final o in s.orte) {
        expect(frei.contains(o), isTrue, reason: '$o');
      }
      for (var i = 0; i < 40 && !s.alle; i++) {
        s.tipp();
        _lauf(s, 260);
      }
      expect(s.alle, isTrue);
      expect(s.tipps, s.paare.length);
      expect(s.ergebnis.guete, 1);
    });
  }

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: Anreißen, ziehen, antippen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, kerzenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final s = WunderkerzenSpiel(kerzenSzene)..stelleAuf(frei, unten: 36 / u);
      final z = await t.startGesture(s.holzRuhe * u);
      for (var k = 0; k <= 8; k++) {
        await z.moveTo(Offset.lerp(s.schachtel.centerRight, s.schachtel.centerLeft, k / 8)! * u);
        await t.pump(const Duration(milliseconds: 16));
      }
      await z.moveTo(s.ruhe(6) * u);
      await warte(t, 40);
      await z.up();
      expect(find.text('Sechs.'), findsOneWidget);
      // Wer daneben steht, bekommt es auch, wenn man ihn nur antippt.
      for (var runde = 0; runde < 7; runde++) {
        for (var i = 0; i < 8; i++) {
          await t.tapAt(s.orte[i] * u);
          await warte(t, 45);
        }
      }
      await warte(t, 20);
      await t.tap(find.byKey(const Key('wunderkerzen-fertig')));
      await warte(t, 2);
      expect(fertig.single.guete, 3);
      expect(fertig.single.gefunden, {'kerzen'});
    });
  }
}
