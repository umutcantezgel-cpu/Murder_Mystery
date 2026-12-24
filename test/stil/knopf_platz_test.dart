// Wer rasch weiterklickt, klickt immer auf dieselbe Stelle. Dort darf nie „Überspringen“
// oder „Vorheriges Gespräch“ auftauchen.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  final weiter = MKnopf(text: 'Weiter', onPressed: () {});
  final vorher = MKnopf(text: 'Vorheriges', art: MKnopfArt.zweit, onPressed: () {});
  final ueber = MKnopf(text: 'Überspringen', art: MKnopfArt.leise, onPressed: () {});

  Future<void> zeige(WidgetTester t, Widget seite) => t.pumpWidget(MaterialApp(home: Scaffold(body: seite)));

  for (final daneben in [false, true]) {
    testWidgets('Filmszene am PC: „Weiter“ bleibt an seinem Platz, sonst steht dort nichts (Bild daneben: $daneben)', (t) async {
      t.view
        ..physicalSize = const Size(1280, 720)
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      Widget szene(List<Widget> knoepfe) => MFilmszene(bild: const ColoredBox(color: Colors.black), bildDaneben: daneben, aktionen: knoepfe, text: const Text('Ein Satz.'));

      await zeige(t, szene([weiter]));
      final platz = t.getRect(find.widgetWithText(MKnopf, 'Weiter'));
      for (final knoepfe in [
        [vorher, weiter],
        [weiter, ueber],
      ]) {
        await zeige(t, szene(knoepfe));
        expect(t.getRect(find.widgetWithText(MKnopf, 'Weiter')), platz);
      }
      await zeige(t, szene([ueber]));
      expect(t.getRect(find.widgetWithText(MKnopf, 'Überspringen')).overlaps(platz), isFalse);
    });
  }

  testWidgets('Doppelseite: „Weiter“ bleibt an seinem Platz', (t) async {
    t.view
      ..physicalSize = const Size(1280, 720)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget seite(List<Widget> knoepfe) => MRahmen(titel: 'Titel', aktionen: knoepfe, child: const Text('Inhalt'));

    await zeige(t, seite([weiter]));
    final platz = t.getRect(find.widgetWithText(MKnopf, 'Weiter'));
    await zeige(t, seite([weiter, vorher]));
    expect(t.getRect(find.widgetWithText(MKnopf, 'Weiter')), platz);
  });
}
