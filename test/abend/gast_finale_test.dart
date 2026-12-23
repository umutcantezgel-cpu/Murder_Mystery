// Was ein Online-Gast von den Funden und vom Finale sieht: am PC die Pinnwand, am Handy das
// Notizbuch, im Finale den Zeitraffer der Tatnacht und in der Auflösung zu jedem Text die Person.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/aufloesungsblatt.dart';
import 'package:mordakte/party/bildschirme/erzaehlerpult.dart' show VorleserKarte;
import 'package:mordakte/party/diashow_ansicht.dart';
import 'package:mordakte/party/pinnwand.dart';
import 'package:mordakte/party/rueckblende_ansicht.dart';

import '../party_widgets/erzaehl_hilfe.dart' show erzaehlDaten;
import 'online_hilfe.dart';

const _pc = Size(1280, 800), _handy = Size(390, 844);

void main() {
  Future<void> zeige(WidgetTester t, String phase, Size g, {String pfad = 'ahmet'}) async {
    await t.pumpWidget(const SizedBox.shrink());
    final raum = testRaum(pfad: pfad);
    starte(raum);
    spieleBisPhase(raum, phase, pfad: pfad);
    await zeigeImThema(t, (c) => gastSeite(c, raum.zustandFuer('g1'), daten: erzaehlDaten), groesse: g);
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
  }

  testWidgets('Zwischenresümee und Anklage: Pinnwand am PC, Notizbuch am Handy', (t) async {
    for (final phase in ['resuemee', 'anklage']) {
      await zeige(t, phase, _pc);
      expect(find.byType(Pinnwand), findsOneWidget, reason: phase);
      expect(find.text('NOTIZBUCH'), findsNothing, reason: phase);
      await zeige(t, phase, _handy);
      expect(find.byType(Pinnwand), findsNothing, reason: phase);
      expect(find.text('NOTIZBUCH', skipOffstage: false), findsOneWidget, reason: phase);
    }
  });

  testWidgets('Während der Einleitung liegt am PC das Bild des Abends auf dem Tisch', (t) async {
    await zeige(t, 'intro', _pc);
    expect(find.byType(DiashowAnsicht), findsOneWidget);
    expect(find.byType(VorleserKarte), findsOneWidget);
    await zeige(t, 'intro', _handy);
    expect(find.byType(DiashowAnsicht), findsNothing);
    expect(find.byType(VorleserKarte), findsOneWidget);
  });

  testWidgets('Der Zeitraffer kommt erst mit dem Finale', (t) async {
    await zeige(t, 'anklage', _handy);
    expect(find.byType(RueckblendeAnsicht), findsNothing);
    for (final g in [_pc, _handy]) {
      await zeige(t, 'finale', g);
      expect(find.byType(RueckblendeAnsicht), findsOneWidget);
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Auflösung: zu jeder Person ein Blatt mit Foto, Verdächtige mit Stempel', (t) async {
    for (final g in [_pc, _handy]) {
      await zeige(t, 'aufloesung', g, pfad: 'can');
      final koepfe = t.widgetList<AufloesungsKopf>(find.byType(AufloesungsKopf, skipOffstage: false)).toList();
      expect(koepfe, hasLength(greaterThanOrEqualTo(4)));
      expect([for (final k in koepfe) if (k.urteil == AufloesungsUrteil.ueberfuehrt) k], hasLength(1));
      expect([for (final k in koepfe) if (k.urteil == AufloesungsUrteil.entlastet) k], hasLength(3));
    }
  });
}
