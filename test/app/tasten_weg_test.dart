// Stellen, an denen ein Abend nur mit Tastatur oder Controller hängen blieb: Doppeldruck beim
// Abschnittswechsel, verschwindende Knöpfe, Fenster ohne Pause dazwischen, gesperrte Flächen.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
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
}
