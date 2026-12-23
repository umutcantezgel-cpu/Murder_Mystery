// Breite Seiten am PC: In der Gruppenwahl liegt je Person ein Umschlag auf dem Tisch, der nach der
// Wahl versiegelt ist. In der Auflösung trägt jedes Blatt einer verdächtigen Person einen Stempel.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/aufloesung.dart';
import 'package:mordakte/party/bildschirme/gruppenwahl.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/mappe/abend1_bausteine.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

void main() {
  late PartyDaten d;

  Future<void> zeige(WidgetTester t, Widget seite, Size g, {double schrift = 1}) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = g;
    addTearDown(t.view.reset);
    await t.pumpWidget(rahmen(MediaQuery(
      data: MediaQueryData(size: g, disableAnimations: true, textScaler: TextScaler.linear(schrift)),
      child: KeyedSubtree(key: UniqueKey(), child: seite),
    )));
    await t.pump();
    expect(t.takeException(), isNull);
  }

  testWidgets('Gruppenwahl: ein Umschlag je Person, versiegelt nach der Wahl', (t) async {
    await t.runAsync(() async => d = await PartyDaten.laden(rootBundle));
    for (final rollen in [5, 12, 20]) {
      final s = PartySitzung(d)..einrichten(rollen: rollen, detektiv: 'w');
      spieleBis(s, PartyPhase.gruppenwahl);
      final erste = s.offeneWaehler.first;
      s.zeigeVerdeckt(erste);
      s.stimme(erste, kooperativ: true);
      for (final schrift in [1.0, 1.6]) {
        await zeige(t, GruppenwahlBildschirm(sitzung: s), const Size(1280, 800), schrift: schrift);
        final umschlaege = t.widgetList<MUmschlag>(find.byType(MUmschlag, skipOffstage: false));
        expect(umschlaege.where((u) => u.offen), hasLength(s.offeneWaehler.length));
        expect(umschlaege.where((u) => !u.offen), hasLength(1));
      }
      await zeige(t, GruppenwahlBildschirm(sitzung: s), const Size(390, 844));
      expect(find.byType(MUmschlag), findsNothing);
    }
  });

  testWidgets('Auflösung: überführt oder übersehen, alle anderen Verdächtigen entlastet', (t) async {
    await t.runAsync(() async => d = await PartyDaten.laden(rootBundle));
    for (final richtig in [true, false]) {
      final s = PartySitzung(d)..einrichten(rollen: 5, detektiv: 'w');
      spieleBis(s, PartyPhase.anklage);
      s.anklagen(richtig ? s.spiel.pfad : s.kernverdaechtige.firstWhere((r) => r != s.spiel.pfad));
      spieleBis(s, PartyPhase.aufloesung);
      for (final g in const [Size(1920, 1080), Size(1280, 800), Size(390, 844)]) {
        await zeige(t, AufloesungBildschirm(sitzung: s), g);
        Finder stempel(String text) => find.byWidgetPredicate((w) => w is MStempel && w.text == text, skipOffstage: false);
        expect(stempel('Entlastet'), findsNWidgets(s.kernverdaechtige.length - 1));
        expect(stempel('Überführt'), richtig ? findsOneWidget : findsNothing);
        expect(stempel('Übersehen'), richtig ? findsNothing : findsOneWidget);
      }
    }
  });
}
