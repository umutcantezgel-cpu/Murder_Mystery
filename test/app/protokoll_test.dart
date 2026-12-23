import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/protokoll.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/ui/widgets/fehlerblatt.dart';

void main() {
  test('Das Protokoll beginnt je Lauf neu und schreibt eine Wiederholung nur einmal', () {
    final ordner = Directory.systemTemp.createTempSync('protokoll');
    addTearDown(() => ordner.deleteSync(recursive: true));
    String lies(String name) => File('${ordner.path}${Platform.pathSeparator}$name').readAsStringSync();

    final p = Protokoll.beginnen(ordner)!;
    p
      ..schreibe('KLANG fehlt')
      ..schreibe('KLANG fehlt')
      ..schreibe('FEHLER kaputt\n#0 irgendwo');
    expect('KLANG fehlt'.allMatches(lies('protokoll.txt')), hasLength(1));
    expect(lies('protokoll.txt'), allOf(startsWith('Mordakte '), contains('#0 irgendwo')));

    Protokoll.beginnen(ordner);
    expect(lies('protokoll-vorher.txt'), contains('FEHLER kaputt'));
    expect(lies('protokoll.txt'), isNot(contains('FEHLER')));
  });

  testWidgets('Das Fehlerblatt passt an jeden Platz, auch ohne Sprache darüber', (tester) async {
    await tester.pumpWidget(const Fehlerblatt());
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('de'),
      localizationsDelegates: [L.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
      supportedLocales: L.supportedLocales,
      home: Row(children: [SizedBox(width: 40, height: 20, child: Fehlerblatt()), Fehlerblatt()]),
    ));
    await tester.pump();
    expect(find.textContaining('schiefgegangen'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
