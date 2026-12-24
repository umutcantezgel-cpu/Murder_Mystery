import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/schminkspiegel.dart';
import 'package:mordakte/handgriffe/gluehbirnen_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Links herum geht sie heraus, rechts herum wird sie nur fester', () {
    final s = GluehbirnenSpiel(birnenSzene);
    expect(s.seite, Spiegelseite.links);
    expect(s.dunkel, {Spiegelseite.oben});
    expect(s.drehe(0, 0.8), isNull);
    expect(s.drehe(0, 1), isFalse);
    expect(s.fehler, 1);
    var raus = false;
    for (var i = 0; i < 40 && !raus; i++) {
      raus = s.drehe(0, -0.3) == true;
    }
    expect(raus, isTrue);
    expect(s.draussen, 1);
    // Der Tipp nimmt die, die schon am lockersten ist.
    s.drehe(3, -2);
    expect(s.tipp(), 3);
    for (var i = 0; i < 100; i++) {
      s.schritt(0.05);
    }
    expect(s.draussen, 2);
    expect(s.alle, isFalse);
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: im Kreis drehen, antippen, Tipp', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, birnenSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final r = t.getRect(find.byKey(const Key('gluehbirnen-flaeche'))), m = Spiegelmass(r.size, EdgeInsets.zero);
      Offset ort(int i) => r.topLeft + m.birne(Spiegelseite.links, i);
      expect(r.contains(ort(0)) && r.contains(ort(5)), isTrue);
      // Die erste im Kreis, links herum.
      final z = await t.startGesture(ort(0) + const Offset(10, 0));
      for (var i = 1; i <= 60; i++) {
        await z.moveTo(ort(0) + Offset.fromDirection(-i * 0.28, 24));
        await t.pump(const Duration(milliseconds: 16));
      }
      await z.up();
      expect(find.textContaining(RegExp('^1 ')), findsOneWidget);
      // Die zweite durch Antippen.
      for (var i = 0; i < 6; i++) {
        await t.tapAt(ort(1));
        await warte(t, 6);
      }
      expect(find.textContaining(RegExp('^2 ')), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await t.tap(find.byKey(const Key('handgriff-tipp')));
        await warte(t, 24);
      }
      await warte(t, 40);
      await t.tap(find.byKey(const Key('gluehbirnen-fertig')));
      await warte(t, 4);
      expect(fertig.single.geschafft, isTrue);
      expect(fertig.single.gefunden, {'birnen'});
    });
  }

  testWidgets('Mit Tasten: Zeiger hin, gedrückt halten', (t) async {
    await zeigeHandgriff(t, birnenSzene, groesse: const Size(1280, 720), onFertig: (_) {});
    // Der Zeiger liegt am Anfang schon auf der dritten Birne.
    await t.sendKeyDownEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 16));
    await t.sendKeyUpEvent(LogicalKeyboardKey.arrowRight);
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < (GluehbirnenSpiel.gewinde / 5.5 / 0.05).ceil() + math.max(2, 4); i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 4);
    expect(find.textContaining(RegExp('^1 ')), findsOneWidget);
  });
}
