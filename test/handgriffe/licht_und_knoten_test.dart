// Blinken und Knoten: erst die Regeln, dann beides am Bildschirm.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/blinken_spiel.dart';
import 'package:mordakte/handgriffe/funk_spiel.dart' show morseTafel;
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/knoten_spiel.dart';

import 'probe.dart';
import 'szenen.dart';

/// Alle Szenen einer Art, auch die aus den Kapiteln.
Iterable<(String, Map<String, Object?>)> alle(String art, Map<String, Object?> probe) sync* {
  yield ('Probe', probe);
  for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>()) {
    if (!f.path.endsWith('.json')) continue;
    final text = f.readAsStringSync();
    if (!text.contains('"$art"')) continue;
    for (final r in (jsonDecode(text) as Map)['raetsel'] as List? ?? const []) {
      if (r case {'szene': final Map s} when s['handgriff'] == art) yield ('${f.path} ${r['id']}', s.cast<String, Object?>());
    }
  }
}

void main() {
  test('Kurz und lang ergeben Buchstaben, ein falsches Licht beginnt den Buchstaben neu', () {
    final s = BlinkenSpiel(blinkenSzene);
    expect(s.phase, BlinkPhase.senden);
    expect(s.licht(lang: false), isNull);
    expect(s.licht(lang: false), isFalse, reason: 'P ist kurz, lang, lang, kurz');
    expect(s.lichter, 0);
    for (final b in 'POST'.split('')) {
      expect(s.buchstabe, b);
      final code = morseTafel[b]!;
      for (var i = 0; i < code.length; i++) {
        expect(s.licht(lang: code[i] == '-'), i == code.length - 1 ? isTrue : isNull);
      }
    }
    expect(s.ganz, isTrue);
    s.weiter();
    expect(s.phase, BlinkPhase.sehen);
    s.gesehen();
    expect(s.lies('N'), isFalse);
    expect(s.lies('K'), isTrue);
    s.weiter();
    expect(s.phase, BlinkPhase.fertig);
  });

  test('Jedes Blinken lässt sich senden und lesen, in beiden Sprachen', () {
    for (final (wo, szene) in alle('blinken', blinkenSzene)) {
      final s = BlinkenSpiel(szene);
      expect(s.schritte, isNotEmpty, reason: wo);
      for (final x in s.schritte) {
        expect(x.wort, matches(RegExp(r'^[A-Z]{1,6}$')), reason: wo);
      }
      while (s.phase != BlinkPhase.fertig) {
        if (s.phase == BlinkPhase.sehen) {
          expect(s.tafel, hasLength(12), reason: wo);
          expect(s.tafel.toSet().containsAll(s.wort.split('')), isTrue, reason: wo);
        }
        s.weiter();
      }
    }
  });

  test('Sieben Kreuzungen: Nur der richtige Knoten hält, und sein Spiegelbild', () {
    final gut = <int>[];
    for (var bits = 0; bits < 128; bits++) {
      final s = KnotenSpiel(knotenSzene)..uebernimm([1, bits, 0]);
      if (s.falsch == null) gut.add(bits);
    }
    expect(gut, hasLength(2));
    expect(gut.first ^ gut.last, 127);
    // Mit Tipps kommt man von überall hin, ohne dass die Hilfe es sich anders überlegt.
    for (var bits = 0; bits < 128; bits++) {
      final s = KnotenSpiel(knotenSzene)..uebernimm([1, bits, 0]);
      var n = 0;
      while (s.falsch != null) {
        s.kippe(s.falsch!);
        expect(++n, lessThanOrEqualTo(3));
      }
    }
    for (final (wo, szene) in alle('knoten', knotenSzene)) {
      final s = KnotenSpiel(szene);
      expect(s.spruch, hasLength(3), reason: wo);
      expect(s.fehler.keys, containsAll(KnotenSpiel.gruppen.keys), reason: wo);
    }
  });

  testWidgets('Blinken: halten und loslassen, dann die Antwort lesen', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, blinkenSzene, onFertig: fertig.add, onStand: staende.add);
    final m = t.getCenter(find.byKey(const Key('blinken-flaeche')));
    for (final b in 'POST'.split('')) {
      for (final z in morseTafel[b]!.split('')) {
        final g = await t.startGesture(m);
        await warte(t, 1);
        for (var i = 0; i < (z == '-' ? 14 : 3); i++) {
          await t.pump(const Duration(milliseconds: 40));
        }
        await g.up();
        await t.pump(const Duration(milliseconds: 40));
      }
    }
    expect(staende.last, [1]);
    final k = find.byKey(const ValueKey('blinken-K'));
    for (var i = 0; i < 200 && k.evaluate().isEmpty; i++) {
      await warte(t, 1);
    }
    await t.tap(k);
    await warte(t, 90);
    expect(fertig.single.guete, 3);
  });

  testWidgets('Blinken mit Tasten, ruhigem Bild und Tipps', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, blinkenSzene, onFertig: fertig.add, ruhig: true, groesse: const Size(1200, 700), schrift: 1.3);
    await t.tap(find.text('Kurz'));
    await warte(t, 1);
    await t.sendKeyDownEvent(LogicalKeyboardKey.space);
    await warte(t, 12);
    await t.sendKeyUpEvent(LogicalKeyboardKey.space);
    await warte(t, 1);
    for (var i = 0; i < 9; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t, 1);
    }
    await warte(t, 10);
    await t.tap(find.byKey(const ValueKey('blinken-K')));
    await warte(t, 60);
    expect(fertig, hasLength(1));
    expect(t.takeException(), isNull);
  });

  testWidgets('Knoten: führen, kippen, im richtigen Moment ziehen', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, knotenSzene, onFertig: fertig.add, onStand: staende.add);
    for (var i = 0; i < 40; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    }
    await warte(t, 2);
    expect(staende.last, [1, 0, 0]);
    final ziehen = find.byKey(const Key('knoten-ziehen'));
    await t.tap(ziehen);
    await warte(t, 2);
    expect(find.textContaining('das ist ein Stein'), findsOneWidget);
    for (final (i, unten) in KnotenSpiel.loesung.indexed) {
      if (unten) await t.tapAt(t.getCenter(find.byKey(ValueKey('kreuzung-$i'))));
      await warte(t, 1);
    }
    for (var i = 0; i < 160 && ziehen.evaluate().isNotEmpty; i++) {
      await t.tap(ziehen);
      await warte(t, 2);
    }
    await warte(t, 40);
    expect(fertig.single.guete, 2, reason: 'einmal zu früh gezogen');
  });

  testWidgets('Knoten: das Ende mit dem Finger ziehen, quer und in großer Schrift, den Rest mit Tipps', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, knotenSzene, onFertig: fertig.add, onStand: staende.add, ruhig: true, groesse: const Size(1200, 700), schrift: 1.3);
    for (var i = 0; i < 30; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyT);
      await warte(t, 1);
    }
    expect((staende.last as List).first, 1);
    for (var i = 0; i < 3; i++) {
      await t.sendKeyEvent(LogicalKeyboardKey.keyF);
      await warte(t, 5);
    }
    await warte(t, 30);
    expect(fertig, hasLength(1));
    expect(t.takeException(), isNull);
  });

  testWidgets('Wer Arne lesen lässt, bekommt eine Antwort', (t) async {
    final fertig = <HandgriffErgebnis>[];
    await zeigeHandgriff(t, relingSzene, onFertig: fertig.add);
    await warte(t, 20);
    await t.tap(find.text('Rufen'));
    await warte(t, 3);
    expect(find.textContaining('hält die Karte fest'), findsOneWidget);
    await warte(t, 860);
    expect(fertig.single.guete, 2);
  });
}
