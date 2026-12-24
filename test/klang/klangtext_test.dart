import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/klang.dart';
import 'package:mordakte/klang/klangtext.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte_klang/mordakte_klang.dart' show fernNamen, geraeuschNamen, musikDatei;

void main() {
  test('Jedes Geräusch mit Text gibt es, und jeder ferne Laut hat einen Text', () {
    final l = lookupL(const Locale('de'));
    expect(klangtexte.where((n) => l.klangtext(n).isEmpty), isEmpty);
    expect(klangtexte, containsAll([for (final n in fernNamen.keys) 'fern_$n']));
    expect(klangtexte.where((n) => !n.startsWith('fern_') && !n.startsWith('quelle_') && !geraeuschNamen.containsKey(n)), isEmpty);
    expect(klangtexte.where((n) => n.startsWith('quelle_') && !File('assets/klang/${musikDatei(n)}').existsSync()), isEmpty);
  });

  testWidgets('Die Zeile liegt über der App, lässt Berührungen durch und verschwindet wieder', (t) async {
    var getippt = 0;
    await t.pumpWidget(KlangUntertitel(child: MaterialApp(home: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => getippt++))));
    Klang.instanz.zuLesen.value = (name: 'turmglocke', nr: 1);
    await t.pumpAndSettle();
    expect(find.text('[ Die Turmuhr schlägt ]'), findsOneWidget);
    await t.tapAt(t.getCenter(find.text('[ Die Turmuhr schlägt ]')));
    expect(getippt, 1);
    // Der nächste Schlag hält dieselbe Zeile fest.
    await t.pump(const Duration(seconds: 3));
    Klang.instanz.zuLesen.value = (name: 'turmglocke', nr: 2);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('[ Die Turmuhr schlägt ]'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    await t.pumpAndSettle();
    expect(find.text('[ Die Turmuhr schlägt ]'), findsNothing);
    Klang.instanz.zuLesen.value = null;
  });
}
