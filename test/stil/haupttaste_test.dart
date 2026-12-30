// Am PC zeigt der eine Hauptknopf jeder Seite die Taste E, und sie gilt gleich beim ersten Druck. Sie steht nicht da,
// solange E etwas anderes täte.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/tastatur.dart';
import 'package:mordakte/stil/stil.dart';

void main() {
  final taste = find.byType(MTaste);
  var gedrueckt = 0;

  Future<void> zeige(WidgetTester t, {Widget inhalt = const SizedBox(), List<Widget>? knoepfe, Size groesse = const Size(1280, 720), bool film = false}) async {
    gedrueckt = 0;
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final aktionen = knoepfe ?? [MKnopf(text: 'Zurück', art: MKnopfArt.zweit, onPressed: () {}), MKnopf(text: 'Weiter', onPressed: () => gedrueckt++)];
    await t.pumpWidget(
      MaterialApp(
        theme: buildMordakteTheme(),
        builder: (_, seite) => Tastatur(zurueck: () async => true, child: seite!),
        home: Scaffold(body: film ? MFilmszene(text: inhalt, aktionen: aktionen) : MRahmen(titel: 'Titel', aktionen: aktionen, child: inhalt)),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> e(WidgetTester t) async {
    await t.sendKeyEvent(LogicalKeyboardKey.keyE, character: 'e');
    await t.pump(const Duration(milliseconds: 100));
  }

  for (final film in [false, true]) {
    testWidgets('Der erste Druck auf E gilt, ${film ? 'Filmszene' : 'Rahmen'}', (t) async {
      await zeige(t, film: film);
      expect(taste, findsOneWidget);
      await e(t);
      expect(gedrueckt, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  }

  testWidgets('Im Textfeld ist E ein Buchstabe', (t) async {
    await zeige(t, inhalt: const TextField(autofocus: true));
    expect(taste, findsNothing);
    MFokus.loslassen();
    await t.pumpAndSettle();
    expect(taste, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('Unter einem Fenster, bei zwei Hauptknöpfen, gesperrt oder auf dem Handy steht keine Taste da', (t) async {
    await zeige(t);
    showDialog<void>(context: t.element(find.text('Titel')), builder: (_) => const AlertDialog(content: Text('Fenster'))).ignore();
    await t.pumpAndSettle();
    expect(taste, findsNothing);
    await zeige(t, knoepfe: [MKnopf(key: const ValueKey(1), text: 'Links', onPressed: () {}), MKnopf(key: const ValueKey(2), text: 'Rechts', onPressed: () {})]);
    expect(taste, findsNothing);
    await zeige(t, knoepfe: const [MKnopf(key: ValueKey(3), text: 'Weiter', onPressed: null)]);
    expect(taste, findsNothing);
    await zeige(t, groesse: const Size(390, 844));
    expect(taste, findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
}
