import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/brief_satz.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/schraffur_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

SchraffurSpiel _spiel() {
  final s = SchraffurSpiel(schraffurSzene), satz = BriefSatz(schraffurSzene, s.blatt);
  s.beschrifte(satz.zeilen);
  satz.dispose();
  return s;
}

void main() {
  setUpAll(echteSchriften);

  testWidgets('Nur wo Schrift steht, zählt das Reiben', (t) async {
    final s = _spiel(), b = s.blatt;
    expect(s.anteil, 0);
    // Am unteren Rand steht nichts mehr.
    s.reibe(Offset(b.left, b.bottom - 1), Offset(b.left + 14, b.bottom - 1));
    expect(s.anteil, 0);
    for (var y = b.top; y < b.bottom && !s.gelegt; y += 4) {
      s.reibe(Offset(b.left, y), Offset(b.right, y));
    }
    expect(s.gelegt, isTrue);
    expect(s.fertig, isFalse);
    s.finde(s.stellen.first);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
    expect(s.ergebnis.gefunden, {'block', 'null'});
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: reiben, lesen, fertig', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, schraffurSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final flaeche = find.byKey(const Key('schraffur-flaeche')), tipp = find.byKey(const Key('handgriff-tipp'));
      final r = t.getRect(flaeche), z = await t.startGesture(r.topLeft + Offset(r.width * 0.2, r.height * 0.15));
      for (var i = 0; i < 60; i++) {
        await z.moveTo(r.topLeft + Offset(r.width * (i.isEven ? 0.95 : 0.05), r.height * (0.12 + i * 0.013)));
        await t.pump(const Duration(milliseconds: 20));
      }
      await z.up();
      await warte(t, 12);
      // Der Tipp zeigt die Stelle, angetippt wird sie mit dem Zeiger der Tasten oder dem Finger; hier alle paar Punkte.
      await t.tap(tipp);
      await warte(t, 2);
      final weiter = find.text('WEITER').evaluate().isEmpty ? find.text('Weiter') : find.text('WEITER');
      for (var y = 0.12; y < 0.9 && weiter.evaluate().isEmpty; y += 0.045) {
        for (var x = 0.3; x < 0.75 && weiter.evaluate().isEmpty; x += 0.05) {
          await t.tapAt(r.topLeft + Offset(r.width * x, r.height * y));
          await t.pump(const Duration(milliseconds: 20));
        }
      }
      await warte(t, 6);
      expect(find.text('Null Euro'), findsOneWidget);
      await t.tap(weiter.last);
      await warte(t, 6);
      await t.tap(find.byKey(const Key('schraffur-fertig')));
      await warte(t, 6);
      expect(fertig.single.gefunden, contains('null'));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('Mit Tipps kommt jede Zeile von selbst durch', (t) async {
    await zeigeHandgriff(t, schraffurSzene);
    for (var i = 0; i < 9; i++) {
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t, 4);
    }
    expect(find.text('Lies diese Stelle noch einmal.'), findsOneWidget);
  });

  testWidgets('Mit den Pfeiltasten und gehaltener Leertaste geht es auch', (t) async {
    await zeigeHandgriff(t, schraffurSzene, groesse: const Size(1280, 720));
    await t.sendKeyDownEvent(LogicalKeyboardKey.enter);
    for (var i = 0; i < 26; i++) {
      final hin = i.isEven ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;
      await t.sendKeyDownEvent(hin);
      for (var j = 0; j < 30; j++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.sendKeyUpEvent(hin);
      await t.sendKeyDownEvent(LogicalKeyboardKey.arrowUp);
      for (var j = 0; j < 2; j++) {
        await t.pump(const Duration(milliseconds: 40));
      }
      await t.sendKeyUpEvent(LogicalKeyboardKey.arrowUp);
    }
    await t.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await warte(t, 6);
    // Gelesen wird erst, wenn genug zu sehen ist.
    expect(find.text('Welche Stelle verrät etwas? Tippe sie an.'), findsOneWidget);
  });
}
