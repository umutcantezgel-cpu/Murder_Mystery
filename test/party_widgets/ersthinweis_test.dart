// Hinweise für den ersten Abend (lib/party/ersthinweis.dart): Jeder Zettel liegt an seiner Stelle,
// kommt nur einmal und passt auch auf ein kleines Handy mit großer Schrift.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/meta/meta_store.dart';
import 'package:mordakte/party/bildschirme/karte.dart';
import 'package:mordakte/party/bildschirme/zug_tafel.dart';
import 'package:mordakte/party/ersthinweis.dart';
import 'package:mordakte/party/party_seite.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

final _l = LDe();

MetaStore _neu() => MetaStore.memory()..setzeHinweise(true);

Finder _zettel(Ersthinweis h) => find.byKey(ValueKey('ersthinweis-${h.name}'));

Future<void> _zeige(WidgetTester t, PartySitzung s, MetaStore? stand, {Size groesse = const Size(390, 844), double schrift = 1}) async {
  t.view.physicalSize = groesse;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final seite = Scaffold(body: ListenableBuilder(listenable: s, builder: (context, _) => bildschirm(s)));
  await t.pumpWidget(MaterialApp(
    theme: ThemeData.dark(),
    builder: (context, kind) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift), disableAnimations: true),
      child: kind!,
    ),
    home: stand == null ? seite : ErsthinweisBereich(stand: stand, child: seite),
  ));
  await t.pump();
}

void main() {
  test('Ein neues Gerät zeigt Hinweise, nach dem Einschalten kommen gelesene wieder', () {
    final m = _neu();
    expect(m.hinweisOffen('karte'), isTrue);
    m.hinweisGelesen('karte');
    expect(m.hinweisOffen('karte'), isFalse);
    expect(m.hinweisOffen('wuerfel'), isTrue);
    m.setzeHinweise(false);
    expect(m.hinweisOffen('wuerfel'), isFalse);
    m.setzeHinweise(true);
    expect(m.hinweisOffen('karte'), isTrue);
  });

  for (final (groesse, schrift) in [(const Size(390, 844), 1.0), (const Size(320, 640), 2.0), (const Size(1280, 800), 1.0)]) {
    for (final (phase, hinweis) in [
      (PartyPhase.gespraeche, Ersthinweis.gespraech),
      (PartyPhase.entscheidungen, Ersthinweis.karte),
      (PartyPhase.gruppenwahl, Ersthinweis.wahl),
      (PartyPhase.resuemee, Ersthinweis.resuemee),
      (PartyPhase.anklage, Ersthinweis.anklage),
    ]) {
      testWidgets('${phase.name}: Hinweis einmal bei ${groesse.width} px und Schrift $schrift', (t) async {
        final stand = _neu();
        final s = neueSitzung();
        spieleBis(s, phase);
        await _zeige(t, s, stand, groesse: groesse, schrift: schrift);
        if (phase == PartyPhase.gespraeche) await erzaehlerVorbei(t);
        expect(_zettel(hinweis), findsOneWidget);
        expect(t.takeException(), isNull);
        final knopf = find.text(_l.tipp_verstanden);
        await t.ensureVisible(knopf);
        await t.tap(knopf);
        await t.pump();
        expect(_zettel(hinweis), findsNothing);
        expect(stand.hinweisOffen(hinweis.name), isFalse);
        await t.pumpWidget(const SizedBox());
        await _zeige(t, s, stand, groesse: groesse, schrift: schrift);
        if (phase == PartyPhase.gespraeche) await erzaehlerVorbei(t);
        expect(_zettel(hinweis), findsNothing);
        await t.pumpWidget(const SizedBox());
      });
    }
  }

  for (final (fall, hinweis) in [('schlosskeller', Ersthinweis.fragen), ('gewoelbe', Ersthinweis.zuhoeren)]) {
    testWidgets('Solo in $fall: $hinweis, Karte in der Du-Form', (t) async {
      final stand = _neu();
      final s = neueSitzung(rollen: 5, solo: true, daten: akteDaten(fall), pfad: akteDaten(fall).kanon.pfade.first);
      spieleBis(s, PartyPhase.gespraeche);
      await _zeige(t, s, stand);
      expect(_zettel(hinweis), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      spieleBis(s, PartyPhase.entscheidungen);
      await _zeige(t, s, stand);
      expect(find.text(_l.tipp_karte('ja')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Ungelesen verschwindet der Zettel mit seinem Abschnitt und gilt als gelesen', (t) async {
    final stand = _neu();
    final s = neueSitzung();
    spieleBis(s, PartyPhase.entscheidungen);
    await _zeige(t, s, stand);
    expect(_zettel(Ersthinweis.karte), findsOneWidget);
    s.schlageVor(s.laufendeEntscheidung!.optionen.first.id);
    s.bestaetigen();
    await t.pump();
    await t.pump();
    expect(_zettel(Ersthinweis.karte), findsNothing);
    expect(stand.hinweisOffen(Ersthinweis.karte.name), isFalse);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Der Würfel erklärt sich beim ersten Wurf', (t) async {
    final stand = _neu();
    final s = neueSitzung();
    spieleBis(s, PartyPhase.entscheidungen, runde: 2);
    s.schlageVor(s.laufendeEntscheidung!.optionen.first.id);
    s.bestaetigen();
    s.aktionFertig(s.zug!.aktion);
    await _zeige(t, s, stand);
    expect(find.byType(WuerfelTafel), findsOneWidget);
    expect(_zettel(Ersthinweis.wuerfel), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(stand.hinweisOffen(Ersthinweis.wuerfel.name), isFalse);
  });

  testWidgets('Ohne den Bereich des Abends bleibt alles still', (t) async {
    final s = neueSitzung();
    spieleBis(s, PartyPhase.entscheidungen);
    await _zeige(t, s, null);
    expect(find.byType(KartenBildschirm), findsOneWidget);
    expect(_zettel(Ersthinweis.karte), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
