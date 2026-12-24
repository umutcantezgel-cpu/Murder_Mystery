import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';
import 'package:mordakte/handgriffe/scheibe.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/stil/stil.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

Finder _rad(int i) => find.byKey(ValueKey('raedchen-$i'));
const _pruefen = Key('handgriff-pruefen'), _tipp = Key('handgriff-tipp');

void main() {
  setUpAll(echteSchriften);

  group('Zahlenschloss', () {
    testWidgets('Rädchen antippen und ziehen, dann den Knopf', (t) async {
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, zahlenschlossSzene, onFertig: fertig.add, onStand: staende.add);
      final h = t.getSize(_rad(0)).height;
      // Unter der Mitte angetippt kommt die nächste Ziffer, darüber die vorige.
      for (var i = 0; i < 4; i++) {
        await t.tapAt(t.getCenter(_rad(1)) + Offset(0, h * 0.35));
        await warte(t);
      }
      expect(staende.last, [0, 4, 0, 0]);
      await t.tapAt(t.getCenter(_rad(1)) - Offset(0, h * 0.35));
      await warte(t);
      expect(staende.last, [0, 3, 0, 0]);
      // Nach unten gezogen läuft es rückwärts, über die Null hinweg.
      await t.timedDragFrom(t.getCenter(_rad(2)), Offset(0, h * 0.47 * 4), const Duration(seconds: 1));
      await warte(t);
      expect(staende.last, [0, 3, 6, 0]);
      await t.tap(find.byKey(_pruefen));
      await warte(t, 20);
      expect(fertig, isEmpty);
      await t.timedDragFrom(t.getCenter(_rad(3)), Offset(0, h * 0.47 * 5), const Duration(seconds: 1));
      await warte(t);
      await t.tap(find.byKey(_pruefen));
      await warte(t, 45);
      expect(fertig.single.guete, 2);
    });

    testWidgets('Löst es ein Fenster ab, gehören ihm die Tasten sofort', (t) async {
      final staende = <Object>[], offen = ValueNotifier(0);
      await t.pumpWidget(MaterialApp(
        theme: buildMordakteTheme(),
        locale: const Locale('de'),
        localizationsDelegates: L.localizationsDelegates,
        supportedLocales: L.supportedLocales,
        home: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: offen,
            builder: (_, stufe, _) => Stack(
              children: [
                // Die Spielwelt dahinter hatte die Tasten zuerst.
                const Focus(autofocus: true, child: SizedBox.expand()),
                if (stufe == 1) MFokusFang(child: TextButton(onPressed: () {}, child: const Text('öffnen'))),
                if (stufe == 2) HandgriffSzene(szene: zahlenschlossSzene, onStand: staende.add, onFertig: (_) {}, onZurueck: () {}),
              ],
            ),
          ),
        ),
      ));
      await t.pump();
      for (final stufe in [1, 2]) {
        offen.value = stufe;
        await t.pump();
        await t.pump(const Duration(milliseconds: 50));
      }
      await t.sendKeyEvent(LogicalKeyboardKey.digit3, character: '3');
      await warte(t);
      expect(staende.last, [3, 0, 0, 0]);
    });

    testWidgets('Ziffern tippen, Eingabe öffnet', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zahlenschlossSzene, onFertig: fertig.add);
      for (final (k, z) in [(LogicalKeyboardKey.digit0, '0'), (LogicalKeyboardKey.digit3, '3'), (LogicalKeyboardKey.digit6, '6'), (LogicalKeyboardKey.digit4, '4')]) {
        await t.sendKeyEvent(k, character: z);
        await warte(t, 3);
      }
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await warte(t, 3);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 45);
      expect(fertig.single.guete, 3);
    });

    testWidgets('erst die Hilfen, dann stellt der Tipp ein Rädchen nach dem anderen', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, zahlenschlossSzene, onFertig: fertig.add, stand: [9, 9, 9, 9]);
      await t.tap(find.byKey(_tipp));
      await warte(t, 3);
      expect(find.text('Ein gewöhnliches Jahr, kein Schaltjahr.'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await t.tap(find.byKey(_tipp));
        await warte(t);
      }
      await t.tap(find.byKey(_pruefen));
      await warte(t, 45);
      expect(fertig.single.guete, 1);
    });
  });

  group('Geheimscheibe', () {
    test('verschiebt nur Buchstaben', () {
      expect(verschiebe('Ab z, 9', 1), 'BC A, 9');
      expect(verschiebe(verschiebe('HENRY', -8), 8), 'HENRY');
    });

    testWidgets('mit dem Finger drehen, bis der Satz stimmt', (t) async {
      final lesen = t.ensureSemantics();
      final fertig = <HandgriffErgebnis>[], staende = <Object>[];
      await zeigeHandgriff(t, scheibeSzene, onFertig: fertig.add, onStand: staende.add);
      final unten = find.bySemanticsLabel('Geheimscheibe');
      expect(t.getSemantics(unten), isSemantics(value: 'YZM NXCGPZNNZG GDZBO PIOZM YZM YMDOOZI NOPAZ'));
      // Gegen den Uhrzeigersinn, fünf Buchstaben weit, in kleinen Schritten um die Mitte.
      final mitte = Offset(195, (t.getBottomLeft(unten).dy + 12 + 728) / 2);
      Offset auf(double k) => mitte + Offset.fromDirection(-k / 26 * 6.2832, 100);
      final g = await t.startGesture(auf(0));
      for (var k = 0.5; k <= 5; k += 0.5) {
        await g.moveTo(auf(k));
        await t.pump(const Duration(milliseconds: 60));
      }
      for (var k = 0; k < 12; k++) {
        await g.moveTo(auf(5 + (k.isEven ? 0.001 : 0)));
      }
      await g.up();
      await warte(t, 12);
      expect(staende.last, [5]);
      expect(t.getSemantics(unten), isSemantics(value: 'DER SCHLUESSEL LIEGT UNTER DER DRITTEN STUFE'));
      await t.tap(find.byKey(_pruefen));
      await warte(t, 45);
      expect(fertig.single.guete, 3);
      lesen.dispose();
    });

    testWidgets('Pfeiltasten drehen, falsch geprüft geht es weiter', (t) async {
      final fertig = <HandgriffErgebnis>[];
      await zeigeHandgriff(t, scheibeSzene, onFertig: fertig.add, stand: [7]);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t);
      expect(fertig, isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await warte(t);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await warte(t, 45);
      expect(fertig.single.guete, 2);
    });
  });

  testWidgets('Rädchen und Scheibe drehen sich mit, wenn jemand anderes dreht', (t) async {
    final fertig = <HandgriffErgebnis>[], staende = <Object>[];
    await zeigeHandgriff(t, zahlenschlossSzene, onStand: staende.add);
    await zeigeHandgriff(t, zahlenschlossSzene, stand: [0, 3, 6, 5], onStand: staende.add, onFertig: fertig.add);
    await warte(t);
    expect(staende, isEmpty);
    await t.tap(find.byKey(_pruefen));
    await warte(t, 45);
    expect(fertig, hasLength(1));

    await zeigeHandgriff(t, scheibeSzene, stand: [7]);
    await zeigeHandgriff(t, scheibeSzene, stand: [25], onStand: staende.add);
    await warte(t);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await warte(t);
    expect(staende.last, [0]);
  });

  for (final s in [zahlenschlossSzene, scheibeSzene]) {
    testWidgets('${s['handgriff']}: doppelte Schrift, wenig Bewegung und breiter Schirm', (t) async {
      for (final g in const [Size(360, 640), Size(1280, 720), Size(2560, 1080)]) {
        final fertig = <HandgriffErgebnis>[];
        await zeigeHandgriff(t, s, groesse: g, schrift: 2, ruhig: true, onFertig: fertig.add, schluessel: ValueKey(g));
        for (var i = 0; i < 7; i++) {
          await t.tap(find.byKey(_tipp));
          await warte(t, 2);
        }
        await t.tap(find.byKey(_pruefen));
        await warte(t, 12);
        expect(fertig.single.geschafft, isTrue, reason: '$g');
      }
    });
  }
}
