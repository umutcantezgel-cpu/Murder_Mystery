import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/laufwaage.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/waage.dart';
import 'package:mordakte/handgriffe/waage_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

List<Waagereignis> _warte(WaageSpiel s, double sekunden) => [for (var t = 0.0; t < sekunden; t += 1 / 60) ...s.schritt(1 / 60)];

void _wieg(WaageSpiel s) => s
  ..stelleZehner(s.last ~/ 10)
  ..stelleEiner(s.last % 10);

void main() {
  setUpAll(echteSchriften);

  test('Der Balken zeigt, ob es zu viel oder zu wenig ist, und erst im Gleichgewicht zählt es', () {
    final s = WaageSpiel(waageSzene)..stelleZehner(4);
    expect(_warte(s, 2), isEmpty);
    expect(s.neigung, greaterThan(0.3));
    s.stelleZehner(5);
    _warte(s, 2);
    expect(s.neigung, lessThan(-0.2));
    // Auch ein Kilo sieht man.
    s
      ..stelleZehner(4)
      ..stelleEiner(7);
    _warte(s, 2);
    expect(s.neigung, greaterThan(0.15));
    s.stelleEiner(8);
    expect(_warte(s, 2.5), [Waagereignis.gewogen]);
    expect(s.gewogen, {-1});
  });

  test('Wer nicht stillsitzt, wippt nur ein wenig: Es wird trotzdem gewogen', () {
    final s = WaageSpiel(waageSzene)..lege(2);
    _wieg(s);
    _warte(s, 20);
    expect(s.gewogen, {2});
  });

  test('Man darf erst urteilen, wenn gewogen ist, und nur eine lügt', () {
    final s = WaageSpiel(waageSzene)..lege(0);
    expect(s.spruchreif, isFalse);
    _wieg(s);
    _warte(s, 3);
    expect(s.spruchreif, isTrue);
    expect(s.beschuldige(), isFalse);
    expect(s.fehler, 1);
    s.lege(2);
    _wieg(s);
    _warte(s, 3);
    expect(s.beschuldige(), isTrue);
    expect(s.ergebnis.guete, 2);
  });

  test('Mit Tipps kommt man immer ans Ziel', () {
    final s = WaageSpiel(waageSzene);
    for (var i = 0; i < 12 && !s.geschafft; i++) {
      s.tipp();
      if (s.gezeigt case final g?) s.lege(g);
      _warte(s, 3);
      if (s.auf == s.luegt && s.spruchreif) s.beschuldige();
    }
    expect(s.geschafft, isTrue);
    expect(s.ergebnis.guete, 1);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: auflegen, schieben, urteilen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, waageSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(Teppichwaage)) as dynamic, s = zustand.spiel as WaageSpiel, plan = zustand.plan as Waageplan, u = zustand.einheit as double;
      // Antippen legt auf, noch einmal antippen nimmt herunter, ziehen geht auch.
      await t.tapAt(plan.her(plan.wartet(0)) * u);
      await warte(t);
      expect(s.auf, 0);
      await t.tapAt(plan.her(plan.platz + Offset(-plan.rolle.width * 0.4, 0)) * u);
      await warte(t);
      expect(s.auf, isNull);
      final g = await t.startGesture(plan.her(plan.wartet(2)) * u);
      for (var k = 0.2; k <= 1; k += 0.2) {
        await g.moveTo(plan.her(Offset.lerp(plan.wartet(2), plan.platz, k)!) * u);
        await t.pump(const Duration(milliseconds: 40));
      }
      await g.up();
      await warte(t);
      expect(s.auf, 2);
      // Die Gewichte sitzen auf dem Balken, der schräg steht.
      await t.tapAt(plan.her(plan.angel + plan.zehner(11) + const Offset(0, -3)) * u);
      await warte(t);
      await t.tapAt(plan.her(plan.angel + plan.einer(1)) * u);
      await warte(t, 40);
      expect(s.stand, 111);
      await t.tap(find.byKey(const Key('waage-urteil')));
      await warte(t, 30);
      await t.tap(find.byKey(const Key('waage-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Eingabetaste legt auf, wo der Zeiger steht', (t) async {
    await zeigeHandgriff(t, waageSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(Teppichwaage)) as dynamic).spiel as WaageSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(s.auf, 0);
    await t.pumpWidget(const SizedBox());
  });
}
