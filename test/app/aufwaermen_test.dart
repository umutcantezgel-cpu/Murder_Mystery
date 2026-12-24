import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/app/aufwaermen.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/l10n/lookup.dart';
import 'package:mordakte/stil/thema.dart';

import '../schriften.dart';

void main() {
  setUpAll(ladeSchriften);

  test('Jedes Fundstück der Proben gibt es', () {
    expect([for (final f in Aufwaermen.funde) if (!fundstuecke.containsKey(f)) f], isEmpty);
    expect(Aufwaermen.funde.toSet().length, Aufwaermen.funde.length);
  });

  Widget seite() => MaterialApp(
    theme: buildMordakteTheme(),
    locale: const Locale('de'),
    supportedLocales: L.supportedLocales,
    localizationsDelegates: L.localizationsDelegates,
    builder: (_, child) => Aufwaermen(child: child!),
    home: const Scaffold(body: Text('Seite')),
  );

  testWidgets('Außerhalb des Browsers geschieht nichts', (t) async {
    await t.pumpWidget(seite());
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(CustomPaint).evaluate().where((e) => e.size == const Size(1, 1)), isEmpty);
  });

  testWidgets('Im Browser kommen die Proben nacheinander, warten auf Ruhe und hören dann ganz auf', (t) async {
    Aufwaermen.an = true;
    addTearDown(() => Aufwaermen.an = false);
    await t.pumpWidget(seite());
    // Alle Proben lassen sich wirklich zeichnen.
    final context = t.element(find.text('Seite'));
    for (final p in Aufwaermen.proben()) {
      final bild = await t.runAsync(() => p(context));
      expect(bild!.width, greaterThan(40));
      bild.dispose();
    }
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
    expect(SchedulerBinding.instance.hasScheduledFrame, isFalse);
  });
}
