import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/schreibmaschine.dart';
import 'package:mordakte/app/steuergeraet.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/l10n/lookup.dart';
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

  testWidgets('Aus dem Textfeld führt das Kreuz heraus', (tester) async {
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

    feld.requestFocus();
    await tester.pump();
    await druecke(runter);
    expect(feld.hasFocus, isFalse);
    await druecke(a);
    expect(gedrueckt, 1);
  });

  testWidgets('Die Schreibmaschine füllt zwei Felder und schickt sie ab', (tester) async {
    final code = TextEditingController(), name = TextEditingController();
    addTearDown(code.dispose);
    addTearDown(name.dispose);
    final gesendet = <String>[], geaendert = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      locale: const Locale('de'),
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      builder: (context, kind) => Tastatur(zurueck: () async => true, child: kind!),
      home: Scaffold(
        body: Column(children: [
          MKnopf(text: 'Oben', art: MKnopfArt.zweit, onPressed: () {}),
          TextField(controller: code, textCapitalization: TextCapitalization.characters, textInputAction: TextInputAction.next),
          TextField(
            controller: name,
            maxLength: 6,
            textCapitalization: TextCapitalization.words,
            onChanged: geaendert.add,
            onSubmitted: gesendet.add,
          ),
        ]),
      ),
    ));
    await tester.pump();
    Future<void> druecke(int taste) async {
      pad(taste);
      await tester.pump();
      pad(0);
      await tester.pump(const Duration(milliseconds: 300));
    }

    const links = 1 << 2, rechts = 1 << 3, x = 1 << 6, y = 1 << 7, start = 1 << 10;
    final maschine = Schreibmaschine.instanz;
    // Vorbeigehen öffnet sie nicht, erst A im Feld.
    Focus.of(tester.element(find.text('Oben'))).requestFocus();
    await tester.pump();
    await druecke(runter);
    expect(Schreibmaschine.textfeld, isNotNull);
    expect(maschine.offen, isFalse);
    await druecke(a);
    expect(maschine.offen, isTrue);

    // Q, darunter A, zurück hoch zu Q, daneben W; der Raumcode bleibt groß und ohne Leerzeichen.
    await druecke(a);
    await druecke(runter);
    await druecke(a);
    await druecke(1 << 0);
    await druecke(rechts);
    await druecke(a);
    await druecke(y);
    expect(code.text, 'QAW');
    await druecke(x);
    expect(code.text, 'QA');

    // Start geht zum nächsten Feld, und die Maschine bleibt stehen.
    await druecke(start);
    expect(maschine.offen, isTrue);
    await druecke(a);
    await druecke(rechts);
    await druecke(a);
    await druecke(y);
    await druecke(links);
    await druecke(a);
    expect(name.text, 'Qw Q', reason: 'Jedes Wort beginnt groß.');
    for (var i = 0; i < 4; i++) {
      await druecke(a);
    }
    expect(name.text, 'Qw Qqq', reason: 'Die Höchstlänge des Feldes gilt.');
    expect(geaendert.last, 'Qw Qqq');
    await druecke(start);
    expect(maschine.offen, isFalse);
    expect(gesendet, ['Qw Qqq']);

    // Ein Finger auf der Taste schreibt auch, eine echte Taste räumt die Maschine weg.
    await tester.tap(find.byType(TextField).last);
    await druecke(a);
    await druecke(x);
    await tester.tap(find.bySemanticsLabel('e'));
    await tester.pump();
    expect(name.text, 'Qw Qqe');
    expect(maschine.offen, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.pump();
    expect(maschine.offen, isFalse);

    // Verschwindet die Seite samt Feld, geht die Maschine mit.
    await druecke(a);
    expect(find.text('Fertig'), findsWidgets);
    await tester.pumpWidget(MaterialApp(
      theme: buildMordakteTheme(),
      locale: const Locale('de'),
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      builder: (context, kind) => Tastatur(zurueck: () async => true, child: kind!),
      home: Scaffold(body: MKnopf(text: 'Neu', onPressed: () {})),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Fertig'), findsNothing);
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
