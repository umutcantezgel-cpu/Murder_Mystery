import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/klasse.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';

const _klasse = <String, Object?>{
  'titel': 'Vom Pult aus',
  'handgriff': 'daneben',
  'kinder': [
    {'id': 'carla', 'name': 'Carla', 'text': 'Rot, und sie lacht.', 'antwort': 'Sie lacht noch mehr.'},
    {'id': 'milo', 'name': 'Milo', 'text': 'Blaugrün, mit einem Umschlag.', 'antwort': 'Er steckt ihn weg.'},
  ],
};

void main() {
  setUpAll(echteSchriften);

  test('Jedes Paar aus Farbe und Zeichen gibt es einmal, jede Farbe öfter', () {
    const k = Klassenbild.kinder;
    expect(k, hasLength(28));
    expect({for (final x in k) x.id}, hasLength(28));
    expect({for (final x in k) (x.hemd, x.zeichen)}, hasLength(28));
    for (final x in k) {
      expect(k.where((y) => y.hemd == x.hemd).length, greaterThan(1), reason: x.id);
    }
  });

  testWidgets('Antippen: Das falsche Kind ist höflich, das richtige bekommt eine Karte', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, _klasse, onFertig: fertig.add, onStand: staende.add);
    // Hochkant sitzen vier nebeneinander, das Bild füllt die freie Fläche.
    const b = Klassenbild(4);
    final feld = t.getRect(find.byType(HandgriffSzene)), breit = feld.width - 16, k0 = breit / b.groesse.width, k1 = (feld.height - 104 - 112) / b.groesse.height;
    expect(k0, greaterThan(0));
    final k = k0 < k1 ? k0 : k1;
    Offset sitz(String id) {
      final o = b.ort(Klassenbild.kinder.indexWhere((x) => x.id == id)) - b.groesse.center(Offset.zero);
      return Offset(feld.center.dx, 104 + (feld.height - 216) / 2) + o * k;
    }

    await t.tapAt(sitz('a4'));
    await t.pump();
    expect(find.textContaining('sehr höflich'), findsOneWidget);
    await t.tapAt(sitz('carla'));
    await t.pump();
    expect(find.text('Sie lacht noch mehr.'), findsOneWidget);
    expect(staende.last, 1);
    await t.tap(find.byKey(const Key('handgriff-knopf')));
    await t.pump();
    await t.tapAt(sitz('milo'));
    await t.pump();
    await t.tap(find.byKey(const Key('handgriff-knopf')));
    await warte(t, 20);
    expect(fertig.single.guete, 2, reason: 'ein Fehler');
  });

  testWidgets('Mit Pfeilen und Eingabe zeigt man auf das, was man nicht sieht', (t) async {
    final staende = <Object>[];
    await zeigeHandgriff(t, _klasse, onStand: staende.add, stand: 1, groesse: const Size(1280, 720));
    const b = Klassenbild(7);
    final weg = b.ort(2) - b.groesse.center(Offset.zero);
    Future<void> halte(LogicalKeyboardKey k, double weit) async {
      await t.sendKeyDownEvent(k);
      // Die Uhr zählt in der Probe höchstens 50 ms je Bild, also 1,3 Einheiten.
      await warte(t, (weit / 1.3).round());
      await t.sendKeyUpEvent(k);
    }

    await halte(weg.dx < 0 ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight, weg.dx.abs());
    await halte(LogicalKeyboardKey.arrowUp, weg.dy.abs());
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump();
    expect(staende.last, 2);
    expect(find.text('Milo'), findsOneWidget);
  });
}
