import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/gebote_spiel.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

void main() {
  setUpAll(echteSchriften);

  test('Nur wer bietet, hebt etwas und schaut dabei den Hammer an', () {
    for (final ruhig in [false, true]) {
      final s = GeboteSpiel(geboteSzene);
      while (!s.fertig) {
        final wer = s.jetzt!.wer;
        var gesehen = 0;
        for (var i = 0; i < 130; i++) {
          for (final z in s.ziele) {
            final bietet = s.hoch(z, ruhig: ruhig) > 0.35 && s.schaut(z, ruhig: ruhig);
            if (z != wer) expect(bietet, isFalse, reason: '$z in Runde ${s.runde}');
            if (z == wer && bietet) gesehen++;
          }
          s.zeit += 0.1;
        }
        // Lange genug, um es auch zu sehen.
        expect(gesehen, greaterThan(35), reason: wer);
        expect(s.tippe(wer), isTrue);
      }
      expect(s.preis, 650);
    }
  });

  test('Dreimal rufen, dann von vorn. Wer falsch tippt, verliert nichts', () {
    final s = GeboteSpiel(geboteSzene), rufe = <int>[];
    for (var i = 0; i < 160; i++) {
      final r = s.schritt(0.1);
      if (r != null) rufe.add(r);
    }
    expect(rufe.take(5), [1, 2, 3, 0, 1].take(rufe.length.clamp(0, 5)));
    expect(rufe, contains(0));
    expect(s.tippe('edda'), isFalse);
    expect(s.stand, [0]);
    expect((GeboteSpiel(geboteSzene)..uebernimm([2])).preis, 600);
    expect((GeboteSpiel(geboteSzene)..uebernimm('x')).runde, 0);
  });

  testWidgets('Mit Tipps geht es immer bis zum Ende', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, geboteSzene, onFertig: fertig.add, onStand: staende.add);
    for (var i = 0; i < 12 && fertig.isEmpty; i++) {
      final tipp = find.byKey(const Key('handgriff-tipp'));
      if (tipp.evaluate().isEmpty) break;
      await t.tap(tipp);
      await warte(t, 13);
    }
    await warte(t, 40);
    expect(staende.last, [3]);
    expect(fertig, hasLength(1));
  });

  testWidgets('Nur mit Tasten, und ein falscher Tipp ruft Protest', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, geboteSzene, onFertig: fertig.add, onStand: staende.add, ruhig: true, groesse: const Size(1200, 700));
    var hier = -1;
    Future<void> tippe(String wer) async {
      final ziel = GeboteSpiel(geboteSzene).ziele.indexOf(wer);
      while (hier != ziel) {
        await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        hier = (hier + 1) % 9;
      }
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 26);
    }

    await tippe('edda');
    expect(find.text('Mir ist nur warm.'), findsOneWidget);
    expect(staende, isEmpty);
    await tippe('zobel');
    await tippe('siebenhaar');
    await tippe('bild');
    await warte(t, 30);
    expect(staende.last, [3]);
    expect(fertig.single.guete, 2);
  });
}
