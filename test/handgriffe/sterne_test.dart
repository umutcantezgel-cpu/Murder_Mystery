import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/sterne_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Der Polarstern liegt fünf Abstände hinter dem Wagen, und Norden stimmt', () {
    for (final nord in [0, 45, 135, 270]) {
      final s = SterneSpiel({...sterneSzene, 'nord': nord});
      expect(s.bisPolar, closeTo(5.2, 0.4));
      expect(s.polGetroffen(5), isTrue);
      expect(s.polGetroffen(4), isFalse);
      // Verlängert man die Zeigersterne, trifft man ihn.
      expect((s.verlaengert(s.bisPolar) - s.polarstern).distance, lessThan(4));
      s
        ..weiter()
        ..weiter();
      // Süden liegt dem Polarstern gegenüber.
      final pol = (s.polarstern.direction * 180 / 3.14159265 + 90) % 360, sued = s.gesucht * 45;
      expect(((pol - sued) % 360 - 180).abs(), lessThan(2));
    }
  });

  test('Nur richtige Linien bleiben, und kein Stern liegt auf einem anderen', () {
    final s = SterneSpiel(sterneSzene), a = s.stern('wagen', 0), b = s.stern('wagen', 1), c = s.stern('wagen', 5);
    expect(s.verbinde(a, b), SternZug.neu);
    expect(s.verbinde(b, a), SternZug.schon);
    expect(s.verbinde(a, c), SternZug.falsch);
    expect(s.stand, [0, 0]);
    for (var i = 0; i < s.sterne.length; i++) {
      for (var j = 0; j < i; j++) {
        expect((s.sterne[i].$1 - s.sterne[j].$1).distance, greaterThan(1.2), reason: '$i und $j');
      }
    }
    s.uebernimm([9, 1]);
    expect(s.schritt, 0);
    s.uebernimm([3, 0, 77]);
    expect((s.schritt, s.gezogen.length), (3, 1));
  });

  testWidgets('Mit Tipps geht es immer bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, sterneSzene, onFertig: fertig.add, onStand: staende.add);
    for (var i = 0; i < 80 && fertig.isEmpty; i++) {
      final tipp = find.byKey(const Key('handgriff-tipp'));
      if (tipp.evaluate().isEmpty) break;
      await t.tap(tipp);
      await t.pump(const Duration(milliseconds: 60));
    }
    await warte(t, 30);
    expect(staende.last, [5]);
    expect(fertig, hasLength(1));
  });

  testWidgets('Nur mit Tasten: Polarstern und Süden', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, {...sterneSzene, 'schritte': (sterneSzene['schritte']! as List).sublist(1, 3)}, onFertig: fertig.add, onStand: staende.add, ruhig: true, groesse: const Size(1200, 700));
    Future<void> taste(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await t.pump(const Duration(milliseconds: 50));
    }

    // In welche Richtung der Strich wächst, hängt vom Himmel ab.
    final vor = SterneSpiel(sterneSzene).zeiger, r = vor.$2 - vor.$1;
    for (var i = 0; i < 8; i++) {
      await taste(r.dx > 0 ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft);
    }
    await taste(LogicalKeyboardKey.enter);
    expect(staende.last, [1]);
    final ziel = (SterneSpiel(sterneSzene)..uebernimm([2])).gesucht;
    for (var i = 0; i <= ziel; i++) {
      await taste(LogicalKeyboardKey.arrowRight);
    }
    await taste(LogicalKeyboardKey.enter);
    await warte(t, 30);
    expect(fertig.single.guete, 3);
  });
}
