// Hinweiszettel für Neulinge auf dem Handy eines Gastes (lib/party/ersthinweis.dart): je Sitz und
// Abschnitt der passende Zettel, nur einmal, auch auf einem kleinen Handy mit großer Schrift. Dazu
// das Notizbuch vor der Anklage.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/ersthinweis.dart';

import 'online_hilfe.dart';

final _l = LDe();

Finder _zettel(Ersthinweis h) => find.byKey(ValueKey('ersthinweis-${h.name}'));

Future<void> _zeige(WidgetTester t, LiveGast gast, MetaStore? stand, {Size groesse = const Size(390, 2400), double schrift = 1}) => zeigeImThema(
      t,
      (_) => stand == null ? gastSeiteLive(gast) : ErsthinweisBereich(stand: stand, child: gastSeiteLive(gast)),
      groesse: groesse,
      schrift: schrift,
      ruhig: true,
    );

void main() {
  for (final (groesse, schrift) in [(const Size(390, 2400), 1.0), (const Size(320, 640), 2.0)]) {
    testWidgets('Gast mit Rolle: ein Zettel je Abschnitt bei ${groesse.width} px und Schrift $schrift', (t) async {
      final stand = MetaStore.memory()..setzeHinweise(true);
      final raum = testRaum();
      starte(raum);
      for (final (phase, hinweis) in [
        ('rollen', Ersthinweis.gastRolle),
        ('gespraeche', Ersthinweis.gastGespraech),
        ('entscheidungen', Ersthinweis.gastErmittlung),
        ('gruppenwahl', Ersthinweis.gastWahl),
        ('anklage', Ersthinweis.gastAnklage),
      ]) {
        spieleBisPhase(raum, phase);
        final gast = LiveGast(raum, spielerId: 'g1');
        await _zeige(t, gast, stand, groesse: groesse, schrift: schrift);
        expect(_zettel(hinweis), findsOneWidget, reason: phase);
        expect(t.takeException(), isNull, reason: phase);
        // Eine neue Ansicht des Raums räumt den Zettel nicht weg.
        gast.geaendert();
        await t.pump();
        expect(_zettel(hinweis), findsOneWidget, reason: phase);
        final knopf = find.text(_l.tipp_verstanden);
        expect(knopf, findsOneWidget, reason: phase);
        await t.ensureVisible(knopf);
        await t.tap(knopf);
        await t.pump();
        expect(_zettel(hinweis), findsNothing, reason: phase);
        expect(stand.hinweisOffen(hinweis.name), isFalse, reason: phase);
      }
      await t.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('Gast auf dem Detektiv-Sitz: eigene Zettel bei ${groesse.width} px und Schrift $schrift', (t) async {
      final stand = MetaStore.memory()..setzeHinweise(true);
      final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
      for (final (phase, hinweis) in [
        ('gespraeche', Ersthinweis.gastFragen),
        ('entscheidungen', Ersthinweis.gastKarte),
        ('anklage', Ersthinweis.anklage),
      ]) {
        spieleBisSitz(raum, phase, detektiv: 'g1', leiter: 'gastgeber', ersteEntscheidung: phase == 'entscheidungen');
        await _zeige(t, LiveGast(raum, spielerId: 'g1'), stand, groesse: groesse, schrift: schrift);
        expect(_zettel(hinweis), findsOneWidget, reason: phase);
        expect(find.text(_l.tipp_verstanden), findsOneWidget, reason: phase);
        expect(t.takeException(), isNull, reason: phase);
      }
      await t.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Gast auf dem Erzähler-Sitz: Der Zettel erklärt das Vorlesen', (t) async {
    final stand = MetaStore.memory()..setzeHinweise(true);
    final raum = sitzRaum(detektiv: 'gastgeber', erzaehler: 'g1');
    spieleBisSitz(raum, 'intro', detektiv: 'gastgeber', leiter: 'g1');
    await _zeige(t, LiveGast(raum, spielerId: 'g1'), stand);
    expect(_zettel(Ersthinweis.gastVorlesen), findsOneWidget);
    spieleBisSitz(raum, 'entscheidungen', detektiv: 'gastgeber', leiter: 'g1');
    await _zeige(t, LiveGast(raum, spielerId: 'g1'), stand);
    expect(find.byType(ErstHinweis), findsNothing, reason: 'Er ermittelt nicht mit');
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Vor der Anklage schlagen alle Gäste nach, was gefunden wurde', (t) async {
    final raum = sitzRaum(detektiv: 'g1', erzaehler: 'gastgeber');
    spieleBisSitz(raum, 'anklage', detektiv: 'g1', leiter: 'gastgeber');
    final funde = [for (final f in (raum.zustandFuer('g1')['notizbuch'] as Map).values) ...(f as List).cast<String>()];
    expect(funde, isNotEmpty);
    for (final spieler in ['g1', 'g2']) {
      await _zeige(t, LiveGast(raum, spielerId: spieler), null, groesse: const Size(390, 6000));
      expect(find.text(funde.first), findsOneWidget, reason: spieler);
      expect(find.text(_l.tipp_verstanden), findsNothing, reason: 'ohne Bereich kein Zettel');
    }
    await t.pumpWidget(const SizedBox.shrink());
  });
}
