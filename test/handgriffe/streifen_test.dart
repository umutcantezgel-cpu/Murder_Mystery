import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/streifen.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/streifen.dart';
import 'package:mordakte/handgriffe/streifen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

Map<String, Object?> _szene(int n, String id, [Map<String, Object?> mehr = const {}]) => {
  'id': id,
  'zeilen': [for (var i = 0; i < n; i++) 'Zeile $i'],
  ...mehr,
};

/// Zieht den Streifen [i] unter den Streifen davor.
Future<void> _unter(WidgetTester t, dynamic zustand, int i, {int bilder = 24}) async {
  final s = zustand.spiel as StreifenSpiel, plan = zustand.plan as Streifenplan, u = zustand.einheit as double, orte = plan.orte(s.gruppen);
  final von = orte[i]!, ziel = Offset(von.dx, orte[i - 1]!.dy + plan.hoehen[i - 1] / 2 + (von.dy < orte[i - 1]!.dy ? 0.6 : plan.hoehen[i] / 2));
  final g = await t.startGesture(von * u);
  for (var k = 1; k <= bilder; k++) {
    await g.moveTo(Offset.lerp(von, ziel, k / bilder)! * u);
    await t.pump(const Duration(milliseconds: 40));
  }
  await g.up();
  await warte(t);
}

void main() {
  setUpAll(echteSchriften);

  test('Am Anfang liegt nichts schon richtig untereinander', () {
    for (var n = 3; n <= 9; n++) {
      for (var k = 0; k < 60; k++) {
        final s = StreifenSpiel(_szene(n, 'probe$k'));
        expect(s.gruppen.expand((g) => g).toSet(), hasLength(n));
        for (var i = 0; i + 1 < n; i++) {
          expect(s.gruppen[i + 1].first, isNot(s.gruppen[i].last + 1), reason: '$n Zeilen, $k: ${s.gruppen}');
        }
      }
    }
  });

  test('Was passt, rastet ein und bleibt zusammen', () {
    final s = StreifenSpiel(_szene(5, 'x'));
    for (var i = 1; i < 5; i++) {
      final g = s.gruppeVon(i), davor = s.gruppeVon(i - 1);
      if (g == davor) continue;
      s.halte(g, g < davor ? davor : davor + 1);
      expect(s.lege(), contains(i - 1));
    }
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('In Spiegelschrift passt nichts, bis beide umgedreht sind', () {
    final s = StreifenSpiel(_szene(3, 'y', {'spiegel': true}));
    s
      ..wende(0)
      ..halte(s.gruppeVon(1), s.gruppeVon(0) + (s.gruppeVon(1) > s.gruppeVon(0) ? 1 : 0));
    expect(s.lege(), isEmpty);
    expect(s.wende(1), isTrue);
    expect(s.fuege(), [0]);
  });

  test('Mit Tipps kommt man immer ans Ziel', () {
    for (final mehr in const [<String, Object?>{}, {'spiegel': true}]) {
      final s = StreifenSpiel(_szene(7, 'z', mehr));
      for (var i = 0; i < 12 && !s.geschafft; i++) {
        if (s.tipp() case (final a, final b)?) {
          final g = s.gruppeVon(b), davor = s.gruppeVon(a);
          s
            ..halte(g, g < davor ? davor : davor + 1)
            ..lege();
        }
      }
      expect(s.geschafft, isTrue);
      expect(s.ergebnis.guete, 1);
    }
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: aneinanderlegen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, streifenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(StreifenFuegen)) as dynamic, s = zustand.spiel as StreifenSpiel, plan = zustand.plan as Streifenplan;
      expect(plan.grad * (zustand.einheit as double), greaterThan(10), reason: 'zu klein zum Lesen');
      for (var i = 1; i < 4; i++) {
        if (s.gruppeVon(i) != s.gruppeVon(i - 1)) await _unter(t, zustand, i);
      }
      expect(s.geschafft, isTrue, reason: '${s.gruppen}');
      await warte(t, 60);
      await t.tap(find.byKey(const Key('streifen-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Verkohltes bricht, wenn man reißt, und hält, wenn man langsam zieht', (t) async {
    await zeigeHandgriff(t, {...streifenSzene, 'bild': 'asche', 'heikel': true});
    final zustand = t.state(find.byType(StreifenFuegen)) as dynamic, s = zustand.spiel as StreifenSpiel;
    final i = [for (var i = 1; i < 4; i++) i].firstWhere((i) => (s.gruppeVon(i) - s.gruppeVon(i - 1)).abs() > 1, orElse: () => 1);
    await _unter(t, zustand, i, bilder: 2);
    await t.pump(const Duration(milliseconds: 40));
    final schnell = s.fehler;
    await _unter(t, zustand, i, bilder: 40);
    expect(s.fehler, schnell);
    expect(s.gruppeVon(i), s.gruppeVon(i - 1));
    await t.pumpWidget(const SizedBox());
  });
}
