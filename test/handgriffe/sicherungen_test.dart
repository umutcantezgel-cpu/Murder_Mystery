import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/kasten.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/sicherungen.dart';
import 'package:mordakte/handgriffe/sicherungen_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

/// Lässt [sekunden] vergehen und zählt, wie oft es knallt.
int _warte(SicherungenSpiel s, double sekunden) {
  final vorher = s.geknallt;
  for (var t = 0.0; t < sekunden; t += 1 / 60) {
    s.schritt(1 / 60);
  }
  return s.geknallt - vorher;
}

void main() {
  setUpAll(echteSchriften);

  test('Es gibt genau eine Lösung', () {
    final s = SicherungenSpiel(sicherungsSzene);
    var wege = 0;
    for (var m = 0; m < 64; m++) {
      final wahl = [for (var i = 0; i < 6; i++) if (m >> i & 1 == 1) s.verbraucher[i].braucht];
      if (wahl.length == 4 && wahl.reduce((a, b) => a + b) <= 10) wege++;
    }
    expect(wege, 1);
    expect(s.loesung, {0, 2, 3, 5});
  });

  test('Zu viel macht die Sicherung heiß, nach dem Knall ist alles aus, bis eine neue drin ist', () {
    final s = SicherungenSpiel(sicherungsSzene);
    expect(s.schalte(1), 'Es blubbert.');
    expect(_warte(s, 5), 0);
    s.schalte(4);
    expect(_warte(s, 3), 1);
    expect(s.heil, isFalse);
    expect(s.strom, 0);
    expect(s.leuchtet(1), isFalse);
    // Wer die Vielfraße anlässt, braucht gleich die nächste.
    s.drehe(3 * math.pi);
    expect(s.heil, isTrue);
    expect(_warte(s, 3), 1);
    s
      ..schalte(1)
      ..schalte(4)
      ..drehe(3 * math.pi);
    expect(_warte(s, 3), 0);
  });

  test('Vier Dinge und genau zehn halten, der Text kommt nur beim ersten Mal', () {
    final s = SicherungenSpiel(sicherungsSzene);
    expect(s.schalte(0), 'Oh.');
    expect(s.schalte(0), isNull);
    expect(s.schalte(0), isNull);
    for (final i in [2, 3, 5]) {
      s.schalte(i);
    }
    expect(_warte(s, 2.5), 0);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('Der Tipp nennt zuerst, was aus muss', () {
    final s = SicherungenSpiel(sicherungsSzene)..schalte(1);
    s.tipp();
    expect(s.gezeigt, 1);
    s.schalte(1);
    s.tipp();
    expect(s.gezeigt, 0);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: es knallt, eine neue Sicherung, dann die richtigen vier', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, sicherungsSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(Sicherungskasten)) as dynamic, s = zustand.spiel as SicherungenSpiel, plan = zustand.plan as Kastenplan, u = zustand.einheit as double;
      Future<void> tippe(int i) async {
        await t.tapAt(plan.schalter(i) * u);
        await t.pump(const Duration(milliseconds: 50));
      }

      await tippe(1);
      await tippe(4);
      for (var i = 0; i < 60 && s.heil; i++) {
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(s.geknallt, 1);
      await tippe(1);
      await tippe(4);
      // Im Kreis um die Sicherung ziehen.
      final o = plan.sicherung, r = plan.sockel;
      final g = await t.startGesture((o + Offset(r, 0)) * u);
      for (var w = 0.0; w < 10 && !s.heil; w += 0.3) {
        await g.moveTo((o + Offset.fromDirection(w, r)) * u);
        await t.pump(const Duration(milliseconds: 20));
      }
      await g.up();
      expect(s.heil, isTrue);
      for (final i in s.loesung) {
        await tippe(i);
      }
      await warte(t, 50);
      await t.tap(find.byKey(const Key('sicherungen-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Eingabetaste schaltet, wo der Zeiger steht', (t) async {
    await zeigeHandgriff(t, sicherungsSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(Sicherungskasten)) as dynamic).spiel as SicherungenSpiel;
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(s.an[0], isTrue);
    await t.pumpWidget(const SizedBox());
  });
}
