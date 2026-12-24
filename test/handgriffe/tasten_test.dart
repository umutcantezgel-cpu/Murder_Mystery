import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/tastuhr.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/tasten.dart';
import 'package:mordakte/handgriffe/tasten_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void _warte(TastenSpiel s, double sekunden) {
  for (var t = 0.0; t < sekunden; t += 1 / 60) {
    s.schritt(1 / 60);
  }
}

double _spur(TastenSpiel s, String was) => s.stuecke.where((x) => x.was == was).map((x) => x.spur).reduce(math.max);

void main() {
  setUpAll(echteSchriften);

  test('Oben liegen zwei Punkte, und wo sie sind, hängt davon ab, wie die Uhr in der Hand liegt', () {
    final s = TastenSpiel(tastenSzene);
    expect(s.fuehle(0, -0.83, 0), contains(Tastereignis.oben));
    s
      ..hebe()
      ..stelle(s.uhr.minuten)
      ..pruefe();
    _warte(s, 3.2);
    expect(s.nr, 1);
    expect(s.gestellt, 0);
    expect(s.fuehle(0, -0.83, 0), isNot(contains(Tastereignis.oben)));
    final w = 130 * math.pi / 180;
    s.hebe();
    expect(s.fuehle(math.sin(w) * 0.83, -math.cos(w) * 0.83, 0), contains(Tastereignis.oben));
  });

  test('Halb zehn: Der lange Zeiger liegt unten, der kurze links', () {
    final s = TastenSpiel(tastenSzene);
    expect(s.fuehle(0, 0.6, 0), [Tastereignis.lang]);
    expect(s.fuehle(-0.42, -0.1, 0), [Tastereignis.kurz]);
    expect(s.fuehle(0.5, -0.3, 0), isEmpty);
  });

  test('Die Erinnerung verblasst, und wer wischt, vergisst alles auf einmal', () {
    final s = TastenSpiel(tastenSzene)..fuehle(0, 0.6, 0);
    expect(_spur(s, 'lang'), 1);
    s.hebe();
    _warte(s, 4);
    expect(_spur(s, 'lang'), inExclusiveRange(0.4, 0.7));
    expect(s.fuehle(0, 0.5, 9), [Tastereignis.hastig]);
    expect(_spur(s, 'lang'), 0);
    // Am Rand darf man schnell sein.
    _warte(s, 1);
    expect(s.fuehle(0, -0.83, 9), [Tastereignis.oben]);
  });

  test('Beim langen Zeiger geht der kurze mit, über die Zwölf in beide Richtungen', () {
    final s = TastenSpiel(tastenSzene);
    for (final grad in [90, 180, 270, 359, 90]) {
      s.stelleLang(grad * math.pi / 180);
    }
    expect(s.gestellt, 75);
    for (final grad in [0, -90, -180]) {
      s.stelleLang(grad * math.pi / 180);
    }
    expect(s.gestellt, 30);
    s.stelleKurz(285 * math.pi / 180);
    expect(s.gestellt, 570);
    expect(s.pruefe(), isNull);
    expect(s.imLicht, isTrue);
  });

  test('Es sagt, welcher Zeiger nicht passt', () {
    final s = TastenSpiel(tastenSzene)..stelle(30);
    expect(s.pruefe(), 'kurz');
    s.stelle(9 * 60 - 15);
    expect(s.pruefe(), 'lang');
    s.stelle(-60);
    expect(s.pruefe(), 'beide');
    expect(s.fehler, 3);
  });

  test('Drei Tipps zeigen alles, was man wissen muss', () {
    final s = TastenSpiel(tastenSzene);
    expect([s.tipp(), s.tipp(), s.tipp(), s.tipp()], ['oben', 'lang', 'kurz', 'kurz']);
    expect(s.tipps, 3);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: zwei Uhren fühlen und stellen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, tastenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final zustand = t.state(find.byType(UhrErtasten)) as dynamic, s = zustand.spiel as TastenSpiel, plan = zustand.plan as Tastplan, u = zustand.einheit as double;
      for (var i = 0; i < 2; i++) {
        final w = s.uhr.dreh, oben = plan.uhr + Offset(math.sin(w), -math.cos(w)) * plan.r * 0.83;
        await t.tapAt(oben * u);
        await t.pump(const Duration(milliseconds: 50));
        expect(_spur(s, 'oben'), greaterThan(0.9));
        // Den kurzen Zeiger innen, den langen außen anfassen.
        final kurz = Tastuhr.kurz(s.uhr.minuten - s.uhr.minuten % 60), lang = Tastuhr.lang(s.uhr.minuten);
        await t.tapAt((plan.kopf + Offset(math.sin(kurz), -math.cos(kurz)) * plan.kr * 0.3) * u);
        await t.pump(const Duration(milliseconds: 50));
        // Halb und Viertel vor liegen auf dem kurzen Weg, wenn man über die Drei geht.
        for (var x = 0.0; x <= lang; x += math.pi / 4) {
          await t.tapAt((plan.kopf + Offset(math.sin(x), -math.cos(x)) * plan.kr * 0.9) * u);
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(s.gestellt, s.uhr.minuten);
        await t.tap(find.byKey(const Key('tasten-pruefen')));
        await warte(t, 80);
      }
      await t.tap(find.byKey(const Key('tasten-fertig')));
      await t.pump();
      expect(fertig.single.guete, 3);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('PC: Pfeiltasten führen den Daumen, ohne zu drücken', (t) async {
    await zeigeHandgriff(t, tastenSzene, groesse: const Size(1280, 720));
    final s = (t.state(find.byType(UhrErtasten)) as dynamic).spiel as TastenSpiel;
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
    await warte(t, 60);
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    expect(_spur(s, 'lang'), greaterThan(0));
    expect(s.gehetzt, 0);
    await t.pumpWidget(const SizedBox());
  });
}
