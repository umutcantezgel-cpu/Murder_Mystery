import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/bild/telefon.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/waehlscheibe_spiel.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

List<Waehlereignis> _lauf(WaehlscheibeSpiel s) => [
  for (var i = 0; i < 900 && (s.lebt || i == 0); i++) ...s.schrittWeiter(0.02),
];

void main() {
  setUpAll(echteSchriften);

  test('Nur bis zum Anschlag zählt, und die richtige Nummer verbindet', () {
    final s = WaehlscheibeSpiel(waehlSzene)..fass(2);
    s.drehe(1);
    expect(s.lasse(), isFalse);
    _lauf(s);
    expect(s.gewaehlt, '');
    for (final z in [2, 4, 1, 0]) {
      s.fass(z);
      expect(s.drehe(7), isTrue);
      expect(s.lasse(), isTrue);
      expect(s.dreh, closeTo(WaehlscheibeSpiel.weg(z), 0.001));
      _lauf(s);
    }
    expect(s.verbunden, isTrue);
    expect(s.fertig, isTrue);
    expect(s.ergebnis.guete, 3);
  });

  test('Wer sich verwählt, fängt von vorn an, und schnelles Tippen reiht sich ein', () {
    final s = WaehlscheibeSpiel(waehlSzene);
    for (final z in [9, 9, 9, 9, 9]) {
      s.waehle(z);
    }
    expect(_lauf(s), contains(Waehlereignis.falsch));
    expect(s.gewaehlt, '');
    for (final z in [2, 4, 1, 0]) {
      s.waehle(z);
    }
    // Ein Finger dazwischen hält nichts auf.
    s
      ..schrittWeiter(0.02)
      ..fass(7)
      ..lasse();
    expect(_lauf(s), contains(Waehlereignis.verbunden));
  });

  test('Tipps wählen Ziffer für Ziffer und legen vorher auf, was falsch ist', () {
    final s = WaehlscheibeSpiel(waehlSzene)..waehle(7);
    _lauf(s);
    for (var i = 0; i < 4; i++) {
      s.tipp();
      _lauf(s);
    }
    expect(s.verbunden, isTrue);
    expect(s.ergebnis.guete, 1);
  });

  test('Jeder Zettel in den Kapiteln passt zu seiner Nummer', () {
    var n = 0;
    for (final f in Directory('content/ermittlung').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json') && !f.path.endsWith('index.json'))) {
      final k = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
      for (final r in (k['raetsel'] as List? ?? const []).cast<Map<String, Object?>>()) {
        final s = (r['szene'] as Map?)?.cast<String, Object?>() ?? const {};
        if (s['handgriff'] != 'waehlscheibe') continue;
        n++;
        expect(s.text('nummer'), matches(RegExp(r'^\d{3,6}$')), reason: '${f.path} ${r['id']}');
        expect(s.worte('zettel').length, inInclusiveRange(1, 4), reason: '${f.path} ${r['id']}');
        expect(s.worte('falsch'), isNotEmpty, reason: '${f.path} ${r['id']}');
      }
    }
    expect(n, greaterThanOrEqualTo(5));
  });

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('PC, große Schrift', Size(1280, 720), 1.4)]) {
    testWidgets('$name: drehen, tippen und verbinden', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, waehlSzene, groesse: groesse, schrift: schrift, onFertig: fertig.add);
      final (frei, u) = freieFlaeche(t);
      final p = Telefonplan(frei);
      Future<void> drehe(int z, double weit) async {
        final g = await t.startGesture(p.loch(z) * u);
        for (var w = 0.0; w < weit; w += 0.2) {
          await g.moveTo((p.mitte + Offset.fromDirection(Telefonplan.winkel(z) + w, p.lochkreis)) * u);
          await t.pump(const Duration(milliseconds: 16));
        }
        await g.up();
        await warte(t, 40);
      }

      await drehe(2, 0.8);
      expect(find.text('Ganz bis zum Anschlag drehen, sonst zählt es nicht.'), findsOneWidget);
      await drehe(2, WaehlscheibeSpiel.weg(2) + 0.4);
      await drehe(4, WaehlscheibeSpiel.weg(4) + 0.4);
      await t.tapAt(p.loch(1) * u);
      await t.pump(const Duration(milliseconds: 40));
      await t.tapAt(p.loch(0) * u);
      await warte(t, 90);
      await t.tap(find.byKey(const Key('waehlscheibe-fertig')));
      await t.pump();
      expect(fertig.single.geschafft, isTrue);
      expect(t.takeException(), isNull);
      expect(math.max(p.zettel.right, p.mitte.dx + p.radius) * u, lessThanOrEqualTo(groesse.width));
    });
  }

  testWidgets('PC: mit den Zifferntasten, und die Rücktaste legt auf', (t) async {
    await zeigeHandgriff(t, waehlSzene, groesse: const Size(1280, 720));
    Future<void> tippe(LogicalKeyboardKey k, String z) async {
      await t.sendKeyEvent(k, character: z);
      await warte(t, 60);
    }

    await tippe(LogicalKeyboardKey.digit5, '5');
    await t.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tippe(LogicalKeyboardKey.digit2, '2');
    await tippe(LogicalKeyboardKey.digit4, '4');
    await tippe(LogicalKeyboardKey.digit1, '1');
    await tippe(LogicalKeyboardKey.digit0, '0');
    await warte(t, 30);
    expect(find.byKey(const Key('waehlscheibe-fertig')), findsOneWidget);
  });
}
