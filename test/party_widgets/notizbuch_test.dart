// Das Notizbuch: Aussagen, Funde und Würfe als Reiter, und der Filter über die Gesichter. Er sucht
// nur im Wortlaut und verrät nichts, was nicht dasteht.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/bildschirme/notizbuch.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart' show PartyPhase;

import 'hilfe.dart';

void main() {
  final l = LDe();

  Future<void> oeffnen(WidgetTester t, Widget seite, {Size groesse = const Size(390, 844), double schrift = 1}) async {
    t.view.physicalSize = groesse;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(rahmen(MediaQuery(data: MediaQueryData(size: groesse, textScaler: TextScaler.linear(schrift)), child: seite)));
    await t.pump(const Duration(milliseconds: 600));
  }

  testWidgets('Ein Gesicht zeigt nur, was die Person sagt oder wo ihr Name fällt', (t) async {
    final s = neueSitzung(rollen: 6, solo: true);
    spieleBis(s, PartyPhase.entscheidungen, runde: 2);
    await oeffnen(t, NotizbuchSeite(sitzung: s));
    final alle = s.befragungsNotizen;
    expect(alle, isNotEmpty);
    expect(find.byType(BefragungsKarte), findsNWidgets(alle.length));

    final wer = alle.first.rolle, name = s.figurName(wer);
    Finder gesicht(String id) => find.byKey(ValueKey('notiz-person-$id'));
    if (gesicht(wer).evaluate().isEmpty) fail('Für $wer fehlt das Gesicht');
    await t.ensureVisible(gesicht(wer));
    await t.tap(gesicht(wer));
    await t.pump(const Duration(milliseconds: 400));
    final karten = t.widgetList<BefragungsKarte>(find.byType(BefragungsKarte)).map((k) => k.karte);
    expect(karten.map((k) => k.rolle), contains(wer));
    for (final k in karten) {
      expect(k.rolle == wer || [k.thema, ...k.fragen, for (final z in k.antwortKarten ?? const <List<String>>[]) ...z].any((x) => x.contains(name)), isTrue, reason: k.id);
    }

    // Noch ein Tipp: wieder alles.
    await t.tap(gesicht(wer));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.byType(BefragungsKarte), findsNWidgets(alle.length));

    await t.tap(find.text(l.notizbuch_funde));
    await t.pump(const Duration(milliseconds: 400));
    for (final f in s.funde.values.expand((x) => x)) {
      expect(find.text(f.text), findsWidgets);
    }
    expect(t.takeException(), isNull);
    s.dispose();
  });

  testWidgets('Am Anfang steht nur, dass noch nichts notiert ist', (t) async {
    final s = neueSitzung(rollen: 4);
    await oeffnen(t, NotizbuchSeite(sitzung: s));
    final satz = s.ui('ui.karte.notizbuch_leer');
    expect(find.textContaining(satz, findRichText: true), findsOneWidget);
    expect(find.byType(MKnopf), findsNWidgets(2));
    s.dispose();
  });

  for (final (groesse, schrift) in [(const Size(320, 640), 1.0), (const Size(320, 640), 2.0), (const Size(1280, 800), 1.0)]) {
    testWidgets('Passt: ${groesse.width.round()} breit, Schrift $schrift', (t) async {
      final s = neueSitzung(rollen: 6, solo: true);
      spieleBis(s, PartyPhase.anklage);
      await oeffnen(t, NotizbuchSeite(sitzung: s), groesse: groesse, schrift: schrift);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      s.dispose();
    });
  }
}
