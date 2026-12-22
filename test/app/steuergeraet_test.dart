import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/steuergeraet.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  const runter = 1 << 1, a = 1 << 4, b = 1 << 5;
  void pad(int tasten, {int lx = 0, int ly = 0}) => Steuergeraet.instanz.empfange([1, tasten, lx, ly, 0, 0]);

  testWidgets('Controller wählt, drückt und geht zurück', (tester) async {
    final gedrueckt = <String>[];
    var zurueck = 0;
    await tester.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      builder: (context, kind) => Tastatur(
        zurueck: () async {
          zurueck++;
          return true;
        },
        child: kind!,
      ),
      home: Scaffold(
        body: Column(children: [
          for (final t in ['Eins', 'Zwei', 'Drei']) MKnopf(text: t, art: t == 'Zwei' ? MKnopfArt.haupt : MKnopfArt.zweit, onPressed: () => gedrueckt.add(t)),
        ]),
      ),
    ));
    await tester.pump();

    // Ohne Wahl rückt A erst den Hauptknopf in den Rahmen, der zweite Druck löst aus.
    pad(a);
    await tester.pump();
    pad(0);
    await tester.pump();
    expect(gedrueckt, isEmpty);
    pad(a);
    await tester.pump();
    pad(0);
    await tester.pump();
    expect(gedrueckt, ['Zwei']);
    expect(Eingabe.pad.value, isTrue);

    // Der Stick wandert wie das Kreuz.
    pad(0, ly: 30000);
    await tester.pump();
    pad(0);
    await tester.pump();
    pad(a);
    await tester.pump();
    pad(0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(gedrueckt, ['Zwei', 'Drei']);

    pad(b);
    await tester.pump();
    pad(0);
    expect(zurueck, 1);
    expect(HardwareKeyboard.instance.physicalKeysPressed, isEmpty);
  });

  testWidgets('Aus dem Textfeld führen Kreuz und A heraus', (tester) async {
    var gedrueckt = 0;
    final feld = FocusNode();
    addTearDown(feld.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      builder: (context, kind) => Tastatur(zurueck: () async => true, child: kind!),
      home: Scaffold(
        body: Column(children: [
          TextField(focusNode: feld),
          MKnopf(text: 'Weiter', onPressed: () => gedrueckt++),
        ]),
      ),
    ));
    Future<void> druecke(int taste) async {
      pad(taste);
      await tester.pump();
      pad(0);
      await tester.pump(const Duration(milliseconds: 300));
    }

    for (final weg in [runter, a]) {
      feld.requestFocus();
      await tester.pump();
      await druecke(weg);
      expect(feld.hasFocus, isFalse);
      await druecke(a);
    }
    expect(gedrueckt, 2);
  });

  testWidgets('Vor der Wahl führt A zur ersten Karte, nicht zu „Zurück“ oder einem Schalter', (tester) async {
    var gewaehlt = false;
    await tester.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      builder: (context, kind) => Tastatur(zurueck: () async => true, child: kind!),
      home: Scaffold(
        body: Column(children: [
          const MKnopf(text: 'Weiter', art: MKnopfArt.haupt, onPressed: null),
          MKnopf(text: 'Zurück', art: MKnopfArt.zweit, onPressed: () {}),
          MSchalter(wert: false, onChanged: (_) {}),
          InkWell(onTap: () => gewaehlt = true, child: const Text('Solo mit Bots')),
        ]),
      ),
    ));
    for (var i = 0; i < 2; i++) {
      pad(a);
      await tester.pump();
      pad(0);
      await tester.pump();
    }
    expect(gewaehlt, isTrue);
  });

  testWidgets('Halten wiederholt die Pfeile, Loslassen beendet es', (tester) async {
    await tester.pumpWidget(const SizedBox());
    var wiederholt = 0;
    bool zaehle(KeyEvent e) {
      if (e is KeyRepeatEvent) wiederholt++;
      return false;
    }

    HardwareKeyboard.instance.addHandler(zaehle);
    addTearDown(() => HardwareKeyboard.instance.removeHandler(zaehle));
    pad(runter);
    await tester.pump(const Duration(milliseconds: 300));
    expect(wiederholt, 0);
    await tester.pump(const Duration(milliseconds: 300));
    expect(wiederholt, greaterThan(0));
    pad(0);
    final bis = wiederholt;
    await tester.pump(const Duration(seconds: 1));
    expect(wiederholt, bis);
  });
}
