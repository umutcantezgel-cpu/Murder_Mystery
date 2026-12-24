// Der Anfang eines Kapitels: Über ein langsames Netz braucht das Stimmband mehrere
// Sekunden. Der Vorspann wartet darauf höchstens einen Augenblick.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bausteine.dart';
import 'package:mordakte/ermittlung/seite.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:provider/provider.dart';

import '../abend/online_hilfe.dart' show zeigeImThema;

void main() {
  testWidgets('Fehlt die Stimme noch, zeigt der Knopf das sofort, und der Vorspann beginnt ohne sie', (t) async {
    // Dateien vom Gerät kommen im Test erst mit runAsync an: So lange lädt das Band noch.
    Aufnahmen.instanz.ort = (datei) => datei.endsWith('zeilen.band') ? datei : null;
    addTearDown(() => Aufnahmen.instanz.ort = null);
    final meta = MetaStore.memory();
    await zeigeImThema(t, (_) => ChangeNotifierProvider<MetaStore>.value(value: meta, child: const ErmittlungSeite(kapitel: 'geschichte_01')), groesse: const Size(1280, 720));
    final weiter = find.text('Weiter');
    for (var i = 0; i < 100 && weiter.evaluate().isEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(Lesung), findsNothing);
    await t.tap(weiter);
    await t.pump(const Duration(milliseconds: 50));
    expect(find.byIcon(Icons.hourglass_top_rounded), findsOneWidget);
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.byType(Lesung), findsOneWidget);
    expect(t.widget<Lesung>(find.byType(Lesung)).stimme, isNull);

    // Mitten im Vorspann kommt sie an: Die Szene bleibt an ihrer Zeile.
    await t.tap(weiter);
    await t.pump(const Duration(milliseconds: 400));
    final stand = t.state(find.byType(Lesung));
    for (var i = 0; i < 40 && t.widget<Lesung>(find.byType(Lesung)).stimme == null; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 25)));
      await t.pump();
    }
    expect(t.widget<Lesung>(find.byType(Lesung)).stimme?.gibtEs, isTrue);
    expect(t.state(find.byType(Lesung)), same(stand));
    expect(t.takeException(), isNull);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
