// Stellen, an denen ein Abend nur mit Tastatur oder Controller hängen blieb: Doppeldruck beim
// Abschnittswechsel, verschwindende Knöpfe, Fenster ohne Pause dazwischen, gesperrte Flächen.
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/handgriffe/rahmen.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/fokus_rahmen.dart';
import 'package:mordakte/stil/stil.dart';

Future<void> _zeigen(WidgetTester t, Widget kind) async {
  addTearDown(FokusRahmen.verbergen);
  await t.pumpWidget(MaterialApp(
    builder: (_, child) => MediaQuery(
      data: const MediaQueryData(size: Size(800, 600), navigationMode: NavigationMode.directional),
      child: Tastatur(zurueck: () async => false, child: child!),
    ),
    home: Scaffold(body: kind),
  ));
  await t.pump();
}

Future<void> _taste(WidgetTester t, LogicalKeyboardKey k) async {
  await t.sendKeyEvent(k);
  await t.pump();
  await t.pump();
}

String? _gewaehlt() {
  String? text;
  void suche(Element e) {
    if (text == null && e.widget is Text) text = (e.widget as Text).data;
    e.visitChildren(suche);
  }

  (primaryFocus?.context as Element?)?.visitChildren(suche);
  return primaryFocus is FocusScopeNode ? null : text;
}

void main() {
  testWidgets('Hält die Fläche die Tasten, gilt schon der erste Druck auf den Knopf mit dem E', (t) async {
    var gedrueckt = 0;
    await _zeigen(
      t,
      Focus(
        autofocus: true,
        skipTraversal: true,
        child: Column(children: [MKnopf(text: 'Klingeln', taste: 'E', onPressed: () => gedrueckt++), MKnopf(text: 'Überspringen', art: MKnopfArt.leise, onPressed: () {})]),
      ),
    );
    await _taste(t, LogicalKeyboardKey.keyE);
    expect(gedrueckt, 1);
    expect(_gewaehlt(), 'Klingeln');
  });

  testWidgets('Ein schneller zweiter Druck auf „Weiter“ überspringt keinen Abschnitt', (t) async {
    final nr = ValueNotifier(1);
    var zuFrueh = 0;
    await _zeigen(
      t,
      ValueListenableBuilder(
        valueListenable: nr,
        builder: (_, n, _) => MAbschnittswechsel(
          child: Column(
            key: ValueKey(n),
            children: [
              MKnopf(text: 'Nebenan $n', art: MKnopfArt.zweit, onPressed: () {}),
              MKnopf(text: 'Weiter $n', onPressed: () => nr.value == n ? nr.value++ : zuFrueh++),
            ],
          ),
        ),
      ),
    );
    await t.tap(find.text('Weiter 1'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 80));
    await t.tap(find.text('Weiter 1'), warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 80));
    expect((nr.value, zuFrueh), (2, 0), reason: 'Doppelklick');
    await t.pump(const Duration(seconds: 1));

    // Mit Tasten: Der neue Abschnitt steht gleich auf seinem Hauptknopf.
    await _taste(t, LogicalKeyboardKey.enter);
    expect(_gewaehlt(), 'Weiter 2');
    await _taste(t, LogicalKeyboardKey.enter);
    expect(_gewaehlt(), 'Weiter 3');
    await _taste(t, LogicalKeyboardKey.enter);
    expect((nr.value, zuFrueh), (3, 0), reason: 'Zweimal Eingabe');
    await t.pump(const Duration(seconds: 1));
    expect(_gewaehlt(), 'Weiter 3');
  });

  testWidgets('Ein Gespräch beginnt mit Tasten bei der ersten Frage, nicht beim Schließen', (t) async {
    final getan = <String>[];
    Widget fenster(int nr) => Localizations.override(
      context: t.element(find.byType(Scaffold)),
      locale: const Locale('de'),
      delegates: L.localizationsDelegates,
      child: ErmittlungsFenster(
        key: ValueKey(nr),
        titel: 'Julian',
        onZu: () => getan.add('zu'),
        kinder: [for (final f in const ['Frage 1', 'Frage 2']) WahlZeile(f, onTap: () => getan.add(f))],
        knoepfe: [MKnopf(text: 'Zeigen', art: MKnopfArt.zweit, onPressed: () => getan.add('Zeigen'))],
      ),
    );
    final nr = ValueNotifier(0);
    await _zeigen(t, ValueListenableBuilder(valueListenable: nr, builder: (_, n, _) => n == 0 ? const SizedBox() : fenster(n)));
    // Mit der Maus geöffnet: Die erste Pfeiltaste wählt die erste Frage.
    nr.value = 1;
    await t.pump();
    await t.pump();
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Frage 1');
    // Mit Tasten geöffnet: Sie steht schon im Rahmen, die Eingabe fragt, statt zu schließen.
    nr.value = 2;
    await t.pump();
    await t.pump();
    expect(_gewaehlt(), 'Frage 1');
    await _taste(t, LogicalKeyboardKey.enter);
    expect(getan, ['Frage 1']);
    // Schließen bleibt mit den Pfeilen erreichbar.
    await _taste(t, LogicalKeyboardKey.arrowUp);
    await _taste(t, LogicalKeyboardKey.enter);
    expect(getan, ['Frage 1', 'zu']);
  });

  testWidgets('Verschwindet der gedrückte Knopf, rückt die Wahl zum nächsten an seiner Stelle', (t) async {
    final fragen = ValueNotifier(['Frage 1', 'Frage 2', 'Frage 3']);
    await _zeigen(
      t,
      Column(children: [
        MKnopf(text: 'Leiste', art: MKnopfArt.leise, onPressed: () {}),
        const SizedBox(height: 200),
        ValueListenableBuilder(
          valueListenable: fragen,
          builder: (_, liste, _) => Column(children: [
            for (final f in liste) MTipp(key: ValueKey(f), onTap: () => fragen.value = [...liste]..remove(f), child: SizedBox(height: 60, child: Text(f))),
          ]),
        ),
      ]),
    );
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Leiste');
    await _taste(t, LogicalKeyboardKey.arrowDown);
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Frage 2');
    await _taste(t, LogicalKeyboardKey.enter);
    await t.pump();
    expect(fragen.value, ['Frage 1', 'Frage 3']);
    expect(_gewaehlt(), 'Frage 3');
  });

  testWidgets('Nach der Antwort steht die Wahl auf „Beenden“, nicht auf dem Vorleseknopf dazwischen', (t) async {
    final fertig = ValueNotifier(false);
    await _zeigen(
      t,
      ValueListenableBuilder(
        valueListenable: fertig,
        builder: (_, f, _) => Column(
          children: [
            MNebensache(child: InkWell(onTap: () {}, child: const Text('Vorlesen'))),
            const SizedBox(height: 40),
            if (!f) MKnopf(text: 'Antwort 1', art: MKnopfArt.zweit, onPressed: () => fertig.value = true),
            const SizedBox(height: 300),
            if (f) MKnopf(text: 'Beenden', onPressed: () {}),
          ],
        ),
      ),
    );
    await _taste(t, LogicalKeyboardKey.enter);
    expect(_gewaehlt(), 'Antwort 1');
    await _taste(t, LogicalKeyboardKey.enter);
    await t.pump();
    expect(fertig.value, isTrue);
    expect(_gewaehlt(), 'Beenden');
  });

  testWidgets('Löst ein Fenster das andere ab, behält das neue die Tasten; danach geht es zurück zur Seite', (t) async {
    final fenster = ValueNotifier<String?>(null);
    await _zeigen(
      t,
      ValueListenableBuilder(
        valueListenable: fenster,
        builder: (_, offen, _) => Column(children: [
          MKnopf(text: 'Seite', onPressed: () => fenster.value = 'A'),
          if (offen != null) MFokusFang(key: ValueKey(offen), child: MKnopf(text: offen, onPressed: () => fenster.value = offen == 'A' ? 'B' : null)),
        ]),
      ),
    );
    await _taste(t, LogicalKeyboardKey.enter);
    expect(_gewaehlt(), 'Seite');
    for (final erwartet in ['A', 'B', 'Seite']) {
      await _taste(t, LogicalKeyboardKey.enter);
      await t.pump();
      expect(_gewaehlt(), erwartet);
    }
  });

  testWidgets('An gesperrten Flächen halten die Pfeile nicht an', (t) async {
    await _zeigen(
      t,
      Column(children: [
        MTipp(onTap: () {}, child: const SizedBox(height: 60, child: Text('oben'))),
        const MTipp(onTap: null, child: SizedBox(height: 60, child: Text('gesperrt'))),
        MTipp(onTap: () {}, child: const SizedBox(height: 60, child: Text('unten'))),
      ]),
    );
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'oben');
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'unten');
  });

  testWidgets('Ein Regler hält das Steuerkreuz nicht fest: links und rechts stellen, hoch und runter gehen weiter', (t) async {
    var wert = 0.5;
    await _zeigen(
      t,
      // Wie am Rechner: Dort nimmt ein Slider sonst alle vier Pfeile.
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 600)),
        child: StatefulBuilder(
          builder: (_, neu) => Column(children: [
            MKnopf(text: 'oben', onPressed: () {}),
            MReglerZeile(text: 'Lautstärke', wert: wert, stufen: 10, onChanged: (v) => neu(() => wert = v)),
            MKnopf(text: 'unten', art: MKnopfArt.zweit, onPressed: () {}),
          ]),
        ),
      ),
    );
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'oben');
    await _taste(t, LogicalKeyboardKey.arrowDown);
    await _taste(t, LogicalKeyboardKey.arrowRight);
    expect(wert, closeTo(0.6, 0.001));
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'unten');
    expect(wert, closeTo(0.6, 0.001));
  });

  testWidgets('Aus einer Fläche, die selbst auf Tasten hört, geht es hinein und innen weiter, nicht auf sie zurück', (t) async {
    final flaeche = FocusNode();
    addTearDown(flaeche.dispose);
    await _zeigen(
      t,
      Focus(
        focusNode: flaeche,
        autofocus: true,
        child: SizedBox.expand(
          child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            MTipp(onTap: () {}, child: const SizedBox(height: 60, child: Text('oben'))),
            MTipp(onTap: () {}, child: const SizedBox(height: 60, child: Text('unten'))),
          ]),
        ),
      ),
    );
    expect(primaryFocus, flaeche);
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'oben');
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'unten');
    await _taste(t, LogicalKeyboardKey.arrowUp);
    expect(_gewaehlt(), 'oben');
  });

  testWidgets('Aus der Leiste zurück in die Spalte verpufft kein Pfeil', (t) async {
    Widget knopf(String text) => MKnopf(text: text, art: MKnopfArt.zweit, onPressed: () {});
    await _zeigen(
      t,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          knopf('Leiste'),
          FocusTraversalGroup(child: Column(children: [knopf('Oben'), knopf('Unten')])),
        ],
      ),
    );
    final weg = <String?>[];
    for (final k in [
      ...List.filled(3, LogicalKeyboardKey.arrowDown),
      ...List.filled(3, LogicalKeyboardKey.arrowUp),
      ...List.filled(2, LogicalKeyboardKey.arrowDown),
    ]) {
      await _taste(t, k);
      weg.add(_gewaehlt());
    }
    expect(weg, ['Leiste', 'Oben', 'Unten', 'Oben', 'Leiste', 'Leiste', 'Oben', 'Unten']);
  });

  testWidgets('Blättert der Hauptknopf weiter, landet die Wahl nicht auf „Zurück“ an seiner alten Stelle', (t) async {
    final nr = ValueNotifier(0);
    await _zeigen(
      t,
      ValueListenableBuilder(
        valueListenable: nr,
        builder: (_, n, _) => Column(
          key: ValueKey(n),
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            MKnopf(text: 'Weiter $n', onPressed: () => nr.value++),
            if (n > 0) MKnopf(text: 'Zurück $n', art: MKnopfArt.zweit, onPressed: () => nr.value--),
          ],
        ),
      ),
    );
    await _taste(t, LogicalKeyboardKey.enter);
    for (var i = 1; i < 4; i++) {
      await _taste(t, LogicalKeyboardKey.enter);
      await t.pump();
      expect(_gewaehlt(), 'Weiter $i');
    }
  });

  testWidgets('Fehlt auf der nächsten Seite noch eine Wahl, landet die Wahl auf der ersten Karte, nicht auf „Zurück“', (t) async {
    final nr = ValueNotifier(0);
    await _zeigen(
      t,
      // Ohne Steuerkreuz gibt ein gesperrter Knopf die Wahl ab, so war es im Browser.
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(navigationMode: NavigationMode.traditional),
          child: ValueListenableBuilder(
            valueListenable: nr,
            builder: (_, n, _) => Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (n > 0) InkWell(onTap: () {}, child: const Text('Karte')),
                MKnopf(text: n > 0 ? 'Zurück' : 'Abbrechen', art: MKnopfArt.zweit, onPressed: () => nr.value = 0),
                MKnopf(text: 'Weiter', onPressed: n > 0 ? null : () => nr.value++),
              ],
            ),
          ),
        ),
      ),
    );
    for (var i = 0; i < 3 && nr.value == 0; i++) {
      await _taste(t, LogicalKeyboardKey.keyE);
    }
    await t.pump();
    await t.pump();
    expect(_gewaehlt(), 'Karte');
  });

  testWidgets('Eine Karte, die höher ist als ihr Fenster, lässt sich ganz lesen, und danach kommt „Schließen“', (t) async {
    await _zeigen(
      t,
      MKarteikartenDialog(
        titel: 'Wer macht was?',
        inhalt: Column(
          children: [
            MKnopf(text: 'Oben', onPressed: () {}),
            for (final n in ['Eins', 'Zwei'])
              InkWell(key: ValueKey(n), onTap: () {}, child: SizedBox(height: 700, width: 300, child: Text(n))),
          ],
        ),
        aktionen: [MKnopf(text: 'Schließen', art: MKnopfArt.zweit, onPressed: () {})],
      ),
    );
    // Was von jeder Karte zu sehen war, solange sie gewählt war.
    final gesehen = <String, (double, double)>{}, weg = <String>[];
    final fenster = t.getRect(find.byType(RollFlaeche));
    for (var i = 0; i < 14 && weg.lastOrNull != 'Schließen'; i++) {
      await _taste(t, LogicalKeyboardKey.arrowDown);
      await t.pump(const Duration(milliseconds: 300));
      final name = _gewaehlt()!;
      if (weg.lastOrNull != name) weg.add(name);
      final karte = primaryFocus!.rect;
      final (von, bis) = gesehen[name] ?? (double.infinity, 0.0);
      gesehen[name] = (math.min(von, math.max(0, fenster.top - karte.top)), math.max(bis, math.min(karte.height, fenster.bottom - karte.top)));
    }
    expect(weg, ['Oben', 'Eins', 'Zwei', 'Schließen']);
    expect((gesehen['Eins'], gesehen['Zwei']), ((0.0, 700.0), (0.0, 700.0)));
  });

  testWidgets('In einer gewöhnlichen Liste ist jeder Text zu lesen und jeder Knopf zu erreichen', (t) async {
    await _zeigen(
      t,
      ListView(
        children: [
          for (final (nr, name) in ['Eins', 'Zwei', 'Drei'].indexed) ...[SizedBox(height: 1500, child: Text('Text $nr')), MKnopf(text: name, onPressed: () {})],
          const SizedBox(height: 1500, child: Text('Schluss')),
        ],
      ),
    );
    final rolle = t.state<ScrollableState>(find.byType(Scrollable)).position;
    Future<List<String>> bis(LogicalKeyboardKey pfeil, bool Function() da) async {
      final weg = <String>[];
      for (var i = 0; i < 60 && !da(); i++) {
        final vorher = rolle.pixels;
        await _taste(t, pfeil);
        await t.pump(const Duration(milliseconds: 300));
        // Kein Druck überspringt mehr, als ins Bild passt.
        expect((rolle.pixels - vorher).abs(), lessThanOrEqualTo(600));
        if (_gewaehlt() case final name? when weg.lastOrNull != name) weg.add(name);
      }
      return weg;
    }

    expect(await bis(LogicalKeyboardKey.arrowDown, () => rolle.extentAfter == 0), ['Eins', 'Zwei', 'Drei']);
    expect(await bis(LogicalKeyboardKey.arrowUp, () => rolle.extentBefore == 0), ['Drei', 'Zwei', 'Eins']);
    expect(t.takeException(), isNull);
  });

  testWidgets('Geht hinter einem offenen Dialog ein Fenster auf, bleibt die Wahl im Dialog', (t) async {
    final karte = ValueNotifier(false), hinten = FocusNode();
    addTearDown(hinten.dispose);
    late BuildContext seite;
    await _zeigen(
      t,
      Builder(builder: (c) {
        seite = c;
        return Column(
          children: [
            Focus(focusNode: hinten, child: const SizedBox(width: 50, height: 50)),
            ValueListenableBuilder(valueListenable: karte, builder: (_, da, _) => da ? MFokusFang(child: MKnopf(text: 'Karte', onPressed: () {})) : const SizedBox()),
          ],
        );
      }),
    );
    FokusRahmen.zeigen();
    showDialog<void>(context: seite, builder: (c) => Dialog(child: MKnopf(text: 'Schließen', onPressed: () => Navigator.pop(c)))).ignore();
    await t.pumpAndSettle();
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Schließen');
    karte.value = true;
    await t.pump();
    await t.pump();
    expect(_gewaehlt(), 'Schließen');

    // Reißt die Seite die Wahl trotzdem an sich, holt der nächste Druck sie zurück, ohne sonst etwas zu tun.
    for (final k in [LogicalKeyboardKey.arrowUp, LogicalKeyboardKey.enter]) {
      hinten.requestFocus();
      await t.pump();
      await _taste(t, k);
      expect(_gewaehlt(), 'Schließen');
    }

    // Nach dem Dialog ist das Fenster dran.
    await _taste(t, LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Karte');
  });

  testWidgets('Hält eine Fläche die Tasten, rückt Eingabe erst den Hauptknopf in den Rahmen und drückt ihn dann', (t) async {
    var los = 0;
    await _zeigen(t, Focus(autofocus: true, child: Center(child: MKnopf(text: 'Rotes Licht an', onPressed: () => los++))));
    await _taste(t, LogicalKeyboardKey.enter);
    expect((_gewaehlt(), los), ('Rotes Licht an', 0));
    await _taste(t, LogicalKeyboardKey.enter);
    expect(los, 1);
  });

  testWidgets('Nach einem Klick mit der Maus hören die nächsten Schritte noch auf die Tasten', (t) async {
    final nr = ValueNotifier(1);
    await _zeigen(
      t,
      ValueListenableBuilder(
        valueListenable: nr,
        builder: (_, n, _) => MKnopf(
          key: ValueKey(n),
          text: 'Schritt $n',
          onPressed: () {
            MFokus.loslassen();
            nr.value++;
          },
        ),
      ),
    );
    await t.tap(find.text('Schritt 1'));
    await t.pump();
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Schritt 2');
  });

  testWidgets('Fragt ein Fenster nach etwas Endgültigem, führt E allein nie zum Ja, mit einem Pfeil schon', (t) async {
    final antworten = <bool?>[];
    late BuildContext seite;
    void frage() => showDialog<bool>(
          context: seite,
          builder: (c) => MKarteikartenDialog(titel: 'Du klagst Konrad an.', text: 'Das ist endgültig.', aktionen: [
            MKnopf(text: 'Noch nicht', art: MKnopfArt.zweit, onPressed: () => Navigator.pop(c, false)),
            MKnopf(text: 'Ja', art: MKnopfArt.gefahr, onPressed: () => Navigator.pop(c, true)),
          ]),
        ).then(antworten.add);
    await _zeigen(t, Builder(builder: (c) => Center(child: MKnopf(text: 'Anklagen', onPressed: () {
      seite = c;
      frage();
    }))));
    for (var i = 0; i < 40 && antworten.length < 3; i++) {
      await _taste(t, LogicalKeyboardKey.keyE);
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(antworten, [false, false, false]);
    for (var i = 0; i < 4 && _gewaehlt() != 'Noch nicht'; i++) {
      await _taste(t, LogicalKeyboardKey.keyE);
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(_gewaehlt(), 'Noch nicht');
    await _taste(t, LogicalKeyboardKey.arrowRight);
    expect(_gewaehlt(), 'Ja');
    await _taste(t, LogicalKeyboardKey.keyE);
    await t.pump(const Duration(milliseconds: 400));
    expect(antworten.last, isTrue);
  });

  testWidgets('E drückt den gewählten Knopf, im Textfeld bleibt es ein Buchstabe', (t) async {
    var gedrueckt = 0;
    await _zeigen(t, Column(children: [const TextField(), MKnopf(text: 'Weiter', onPressed: () => gedrueckt++)]));
    await _taste(t, LogicalKeyboardKey.keyE);
    await _taste(t, LogicalKeyboardKey.keyE);
    expect(gedrueckt, 1, reason: 'erst wählen, dann drücken, wie bei der Eingabetaste');
    await t.tap(find.byType(TextField));
    await t.pump();
    expect(await t.sendKeyEvent(LogicalKeyboardKey.keyE), isFalse, reason: 'die Taste gehört dem Textfeld');
    expect(gedrueckt, 1);
  });

  testWidgets('In einem Handgriff führt E nie aus Versehen hinaus und verbraucht keinen Tipp', (t) async {
    var zurueck = 0, tipps = 0, gestempelt = 0;
    await _zeigen(
      t,
      Localizations(
        locale: const Locale('de'),
        delegates: L.localizationsDelegates,
        child: HandgriffRahmen(
          titel: 'Was fehlt?',
          auftrag: 'Stemple die Antwort.',
          onZurueck: () => zurueck++,
          onTipp: () => tipps++,
          szene: Center(child: TextButton(onPressed: () => gestempelt++, child: const Text('Die Glocke'))),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await _taste(t, LogicalKeyboardKey.keyE);
    }
    expect((zurueck, tipps, gestempelt), (0, 0, 3), reason: 'der erste Druck wählt, die anderen drücken');
  });

  test('Niemand legt die Wahl an MFokus.loslassen vorbei ab', () {
    final orte = [for (final f in Directory('lib').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart') && !f.path.endsWith('m_fokus_fang.dart') && f.readAsStringSync().contains('unfocus()')) f.path];
    expect(orte, isEmpty);
  });

  testWidgets('Die Szene hinter den Knöpfen fängt „hoch“ und „runter“ nicht ab, erst danach ist sie dran', (t) async {
    final szene = FocusNode(debugLabel: 'Szene');
    addTearDown(szene.dispose);
    MFokus.alsSzene(szene);
    await _zeigen(
      t,
      Stack(
        children: [
          Positioned.fill(child: FocusScope(child: Focus(focusNode: szene, child: const SizedBox.expand()))),
          Positioned(left: 20, top: 20, child: MKnopf(text: 'Oben', onPressed: () {})),
          Positioned(left: 20, bottom: 20, child: MKnopf(text: 'Unten', onPressed: () {})),
        ],
      ),
    );
    FokusRahmen.zeigen();
    FokusRahmen.waehle(Focus.of(t.element(find.text('Unten'))));
    await t.pump();
    await _taste(t, LogicalKeyboardKey.arrowUp);
    expect(_gewaehlt(), 'Oben');
    await _taste(t, LogicalKeyboardKey.arrowDown);
    expect(_gewaehlt(), 'Unten');
    // Seitwärts liegt nur noch die Karte.
    await _taste(t, LogicalKeyboardKey.arrowRight);
    expect(szene.hasPrimaryFocus, isTrue);
  });
}
