// Auf dem Steam Deck (1280 × 800) ragten die Knöpfe der linken Spalte aus dem Bild,
// sobald Titel und Beilage hoch wurden.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  testWidgets('Die Knöpfe der Doppelseite stehen immer ganz im Bild, die Beilage nimmt den Rest', (t) async {
    t.view
      ..physicalSize = const Size(1280, 746)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var platz = 0.0;
    Future<void> zeige(String titel) => t.pumpWidget(MaterialApp(
          home: Scaffold(
            body: MRahmenBeilage(
              beilage: LayoutBuilder(
                builder: (_, c) {
                  platz = c.maxHeight;
                  return const SizedBox(height: 200);
                },
              ),
              child: MRahmen(
                titel: titel,
                untertitel: 'Ein Satz, der erklärt, was in diesem Abschnitt zu tun ist. ' * 2,
                aktionen: [
                  MKnopf(text: 'Weiter', onPressed: () {}),
                  MKnopf(text: 'Zurück', art: MKnopfArt.zweit, onPressed: () {}),
                ],
                child: const Text('Inhalt'),
              ),
            ),
          ),
        ));

    await zeige('Kurz');
    final viel = platz;
    expect(t.getRect(find.text('Weiter')).bottom, lessThan(746));
    await zeige('Ein langer Titel, der über mehrere Zeilen läuft und Platz braucht');
    await t.pump();
    expect(platz, lessThan(viel));
    expect(platz, greaterThanOrEqualTo(MRahmenBeilage.mindestens));
    expect(t.getRect(find.text('Weiter')).bottom, lessThan(746));
    // Die Hauptaktion steht zuunterst, damit sie von Seite zu Seite an derselben Stelle bleibt.
    expect(t.getRect(find.text('Zurück')).bottom, lessThan(t.getRect(find.text('Weiter')).top));
  });
}
