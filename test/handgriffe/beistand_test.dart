import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/beistand.dart';
import 'package:mordakte/handgriffe/handgriff_szene.dart';

import '../party_widgets/hilfe.dart';
import 'probe.dart';
import 'szenen.dart';

const _tipp = Key('handgriff-tipp'), _ja = Key('handgriff-knopf'), _nein = Key('handgriff-lieber');

void main() {
  test('Wer mit jedem Tipp etwas findet, wird nicht gefragt, wer hängen bleibt, schon', () {
    final b = Beistand(id: 'zaehlt', uebernimmt: () {}, child: const SizedBox());
    addTearDown(() => Beistand.vergiss('zaehlt'));
    for (var i = 0; i < 8; i++) {
      expect(b.zaehle('$i von 8'), isFalse, reason: 'Fund $i');
    }
    // Ein Stand, der schon einmal dastand, ist kein Fortschritt.
    expect([for (final s in const ['6 von 8', '7 von 8', '6 von 8', '7 von 8']) b.zaehle(s)], [false, false, false, true]);
  });

  setUpAll(echteSchriften);

  for (final (name, groesse, schrift) in const [('Handy', Size(390, 844), 1.0), ('Handy quer', Size(844, 390), 1.0), ('kleines Handy, große Schrift', Size(320, 568), 1.6)]) {
    testWidgets('$name: Nach fünf Tipps darf man abgeben, wer ablehnt, spielt weiter', (t) async {
      var abgegeben = 0;
      await zeigeHandgriff(t, {...bilderreiheSzene, 'id': 'abgeben $name'}, groesse: groesse, schrift: schrift, onAbgeben: () => abgegeben++);
      Future<void> tippe(int n) async {
        for (var i = 0; i < n; i++) {
          expect(find.byKey(_ja), findsNothing);
          await t.tap(find.byKey(_tipp));
          await warte(t, 3);
        }
      }

      await tippe(Beistand.ab);
      expect(find.byKey(_ja), findsOneWidget);
      await t.ensureVisible(find.byKey(_nein));
      await t.tap(find.byKey(_nein));
      await warte(t);
      expect(abgegeben, 0);
      await tippe(Beistand.alle);
      await t.ensureVisible(find.byKey(_ja));
      await t.tap(find.byKey(_ja));
      await warte(t);
      expect(abgegeben, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Nur mit Tasten: N gibt Tipps, Escape macht weiter, Eingabe gibt ab', (t) async {
    var abgegeben = 0;
    await zeigeHandgriff(t, {...bilderreiheSzene, 'id': 'abgeben Tasten'}, groesse: const Size(1280, 720), onAbgeben: () => abgegeben++);
    Future<void> taste(LogicalKeyboardKey k, [int n = 1]) async {
      for (var i = 0; i < n; i++) {
        await t.sendKeyEvent(k);
        await warte(t, 3);
      }
    }

    await taste(LogicalKeyboardKey.keyN, Beistand.ab);
    expect(find.byKey(_ja), findsOneWidget);
    await taste(LogicalKeyboardKey.escape);
    expect(find.byKey(_ja), findsNothing);
    expect(find.byType(HandgriffSzene), findsOneWidget);
    await taste(LogicalKeyboardKey.keyN, Beistand.alle);
    await taste(LogicalKeyboardKey.enter);
    expect(abgegeben, 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Wo es nur zum Spaß ist, bietet es niemand an', (t) async {
    await zeigeHandgriff(t, {...bilderreiheSzene, 'id': 'abgeben Spaß'}, groesse: const Size(390, 844));
    for (var i = 0; i < 9; i++) {
      await t.tap(find.byKey(_tipp));
      await warte(t, 2);
    }
    expect(find.byKey(_ja), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
