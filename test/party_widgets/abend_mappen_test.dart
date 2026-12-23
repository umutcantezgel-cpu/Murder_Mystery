// Die Seiten des Abends: Rundenuhr, Befragungen und die verdeckte Wahl. Geprüft
// werden die Gestalt (gleich für alle Rollen, E-041), was der Bildschirmleser
// erfährt, und schmale Bildschirme mit großer Schrift.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/bildschirme/einrichtung.dart';
import 'package:mordakte/party/bildschirme/gruppenwahl.dart';
import 'package:mordakte/party/bildschirme/intro.dart';
import 'package:mordakte/party/bildschirme/resuemee.dart';
import 'package:mordakte/party/bildschirme/runde.dart';
import 'package:mordakte/party/bildschirme/solo_gespraeche.dart';
import 'package:mordakte/party/bildschirme/titel.dart';
import 'package:mordakte/party/gespraechsbuehne.dart' show Antwortbalken;
import 'package:mordakte/party/party_stil.dart' show PartySzene;
import 'package:mordakte/party/personenkachel.dart' show Personentafel;
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart' show FesterWuerfel;

import 'hilfe.dart';

/// Bildschirm in [breite] × 844 bei [schrift]-facher Schrift; [ruhig]: Bewegung reduzieren.
Future<void> _zeige(WidgetTester t, Widget kind, {double breite = 390, double schrift = 1, bool ruhig = false}) async {
  t.view.physicalSize = Size(breite, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetPhysicalSize);
  addTearDown(t.view.resetDevicePixelRatio);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(MaterialApp(
    theme: ThemeData.dark(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(schrift), disableAnimations: ruhig),
      child: child!,
    ),
    home: Scaffold(body: kind),
  ));
  await t.pump(const Duration(milliseconds: 500));
}

/// Die Folge der Widget-Typen unter [wurzel]: die Gestalt ohne den Wortlaut.
List<Type> _gestalt(WidgetTester t, Finder wurzel) => [
      for (final e in find.descendant(of: wurzel, matching: find.byWidgetPredicate((_) => true)).evaluate()) e.widget.runtimeType,
    ];

void main() {
  testWidgets('Stimmzettel: Täterrolle und Unschuldige sehen dieselbe Gestalt', (t) async {
    final s = neueSitzung(rollen: 5, pfad: 'can');
    spieleBis(s, PartyPhase.gruppenwahl);
    await _zeige(t, GruppenwahlBildschirm(sitzung: s));
    s.zeigeVerdeckt('ahmet');
    await ruhe(t);
    final unschuldig = _gestalt(t, find.byType(PartySzene));
    expect(unschuldig, isNotEmpty);
    expect(find.text(s.ui('ui.rollen.wahl_a')), findsOneWidget);
    expect(find.text(s.ui('ui.rollen.wahl_b')), findsOneWidget);
    s.verdecken();
    await t.pump();
    s.zeigeVerdeckt('can');
    await ruhe(t);
    final taeter = _gestalt(t, find.byType(PartySzene));
    expect(find.text(partyDaten.texte.sammlung.wahlen['gw_can_1']!.sabotage!), findsOneWidget);
    expect(find.text(s.ui('ui.rollen.wahl_b')), findsOneWidget);
    expect(find.text(s.ui('ui.rollen.wahl_sabotage')), findsNothing);
    expect(taeter, unschuldig);
  });

  testWidgets('Stimmzettel: der gewählte Wahlkreis ist für den Bildschirmleser angekreuzt', (t) async {
    final semantik = t.ensureSemantics();
    final s = neueSitzung(rollen: 5);
    spieleBis(s, PartyPhase.gruppenwahl);
    await _zeige(t, GruppenwahlBildschirm(sitzung: s));
    s.zeigeVerdeckt('ahmet');
    await t.pump();
    final w = s.wahl('ahmet');
    await antippen(t, find.text(w.b));
    expect(t.getSemantics(find.text(w.b)), isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true, isButton: true));
    expect(t.getSemantics(find.text(w.a)), isSemantics(isChecked: false, isInMutuallyExclusiveGroup: true, isButton: true));
    // Der Name bleibt der Wortlaut der Wahl; die gedruckte Kennung „Option A/B“ liest niemand mit.
    expect(t.getSemantics(find.text(w.a)), isSemantics(label: w.a));
    expect(t.getSemantics(find.text(w.b)), isSemantics(label: w.b));
    semantik.dispose();
  });

  testWidgets('Stimmzettel: beide Wahlkreise stehen in derselben Schrift, auch schmal mit großer Schrift', (t) async {
    final s = neueSitzung(rollen: 5, pfad: 'can');
    spieleBis(s, PartyPhase.gruppenwahl);
    for (final rolle in ['ahmet', 'can']) {
      await _zeige(t, GruppenwahlBildschirm(sitzung: s), breite: 320, schrift: 2);
      s.zeigeVerdeckt(rolle);
      await t.pump(const Duration(milliseconds: 500));
      final w = s.wahl(rolle);
      expect(t.widget<Text>(find.text(w.a)).style!.fontSize, t.widget<Text>(find.text(w.b)).style!.fontSize, reason: rolle);
      expect(t.takeException(), isNull, reason: rolle);
      s.verdecken();
      await t.pump();
    }
  });

  testWidgets('Spielweise: Party und Solo schließen einander aus, der Haken ist für den Bildschirmleser lesbar', (t) async {
    final semantik = t.ensureSemantics();
    final s = neueSitzung()..zurEinrichtung();
    await _zeige(t, EinrichtungBildschirm(sitzung: s));
    final party = find.text(s.ui('ui.solo.party'));
    final solo = find.text(s.ui('ui.solo.solo'));
    expect(t.getSemantics(party), isSemantics(label: s.ui('ui.solo.party'), isChecked: true, isInMutuallyExclusiveGroup: true, hasCheckedState: true));
    expect(t.getSemantics(solo), isSemantics(label: s.ui('ui.solo.solo'), isChecked: false, isInMutuallyExclusiveGroup: true, hasCheckedState: true));
    await t.tap(solo);
    await t.pump();
    expect(t.getSemantics(solo), isSemantics(isChecked: true, isInMutuallyExclusiveGroup: true));
    expect(t.getSemantics(party), isSemantics(isChecked: false, isInMutuallyExclusiveGroup: true));
    semantik.dispose();
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });

  testWidgets('Ganze Wörter: ein geerbter Zeichenabstand zählt beim Verkleinern mit', (t) async {
    // Die Testschrift setzt jedes Zeichen ein Geviert breit: zehn Zeichen in 20 px sind 200 px,
    // mit 3 px geerbtem Zeichenabstand 230 px. In 210 px passt das Wort erst kleiner.
    const wort = 'Abcdefghij';
    late double g;
    await t.pumpWidget(MaterialApp(
      home: DefaultTextStyle(
        style: const TextStyle(letterSpacing: 3),
        child: Builder(builder: (context) {
          g = ganzeWorteGroesse(context, wort, const TextStyle(fontSize: 20), 210);
          return const SizedBox();
        }),
      ),
    ));
    expect(g * wort.length + 3 * wort.length, lessThanOrEqualTo(210));
    expect(g, greaterThan(13));
    await t.pumpWidget(MaterialApp(
      home: Center(
        child: SizedBox(
          width: 210,
          child: DefaultTextStyle(style: const TextStyle(letterSpacing: 3), child: MGanzeWorte('$wort $wort', stil: const TextStyle(fontSize: 20))),
        ),
      ),
    ));
    final p = t.renderObject<RenderParagraph>(find.text('$wort $wort'));
    final groesse = t.widget<Text>(find.text('$wort $wort')).style!.fontSize!;
    // Zwei Zeilen: je ein ganzes Wort. Bräche ein Wort mitten durch, wären es drei.
    expect(p.size.height, inInclusiveRange(1.5 * groesse, 2.5 * groesse));
    expect(groesse * wort.length + 3 * wort.length, lessThanOrEqualTo(210));
  });

  testWidgets('Rundenuhr: die Restzeit steht groß da, erst bei null steht „Die Zeit ist um“', (t) async {
    final s = neueSitzung(rollen: 7);
    spieleBis(s, PartyPhase.gespraeche);
    s.rundendauer = const Duration(seconds: 2);
    testAbendzeit(t, s);
    await _zeige(t, RundeBildschirm(sitzung: s));
    await erzaehlerVorbei(t);
    expect(t.widget<Text>(find.byKey(const ValueKey('rundenuhr-zeit'))).data, '00:02');
    expect(find.text(s.ui('ui.runde.zeit_um')), findsNothing);
    await t.ensureVisible(find.byTooltip(s.ui('ui.runde.start')));
    await t.tap(find.byTooltip(s.ui('ui.runde.start')));
    await t.pump(const Duration(seconds: 3));
    expect(find.text(s.ui('ui.runde.zeit_um')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Rundenuhr läuft auch bei „Bewegung reduzieren“ ohne Fehler', (t) async {
    final s = neueSitzung(rollen: 7);
    spieleBis(s, PartyPhase.gespraeche);
    s.rundendauer = const Duration(seconds: 2);
    testAbendzeit(t, s);
    await _zeige(t, RundeBildschirm(sitzung: s), ruhig: true);
    await erzaehlerVorbei(t);
    await t.ensureVisible(find.byTooltip(s.ui('ui.runde.start')));
    await t.tap(find.byTooltip(s.ui('ui.runde.start')));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('00:01'), findsOneWidget);
    await t.pump(const Duration(seconds: 2));
    expect(find.text(s.ui('ui.runde.zeit_um')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  /// Eine Sitzung der Altakte Gewölbe (Modell legacy): Pflichtgespräche und Sprechblasen wie bisher.
  PartySitzung gewoelbe({bool solo = false}) {
    final d = akteDaten('gewoelbe');
    return PartySitzung(d, wuerfel: const FesterWuerfel.neutral())
      ..einrichten(rollen: 4, detektiv: 'w', solo: solo, code: FallCode.fuerPfad(d.kanon.pfade.first, d.kanon.pfade).code);
  }

  testWidgets('Vernehmungsplan (Altakte): jede Rolle groß im Bild, Gespräche mit dem Bild der Gesprächsperson', (t) async {
    final s = gewoelbe();
    spieleBis(s, PartyPhase.gespraeche);
    await _zeige(t, RundeBildschirm(sitzung: s));
    await erzaehlerVorbei(t);
    expect(find.byType(Personentafel), findsNWidgets(4));
    for (final z in s.gespraeche(s.runde).where((z) => s.kanon.figur(z.partner) != null)) {
      expect(find.descendant(of: find.byKey(ValueKey(z.gespraech.id)), matching: find.byType(MPortrait)), findsOneWidget, reason: z.gespraech.id);
    }
  });

  testWidgets('Befragungskarte: Person, Thema, Fragen als Knöpfe; nach der Frage die Antwort in Kursive', (t) async {
    final s = neueSitzung(rollen: 4, solo: true);
    spieleBis(s, PartyPhase.gespraeche);
    final k = s.befragungen.firstWhere((k) => k.pflicht);
    Widget karte() => SingleChildScrollView(child: BefragungsKarte(sitzung: s, karte: s.befragungVon(k.rolle)!, onFrage: (f) => s.befragen(k.id, f)));
    await _zeige(t, karte());
    final blatt = find.byType(BefragungsKarte);
    expect(find.descendant(of: blatt, matching: find.byType(Personentafel)), findsOneWidget);
    expect(find.descendant(of: blatt, matching: find.text(k.thema)), findsOneWidget);
    expect(find.descendant(of: blatt, matching: find.byType(Antwortbalken)), findsNWidgets(k.fragen.length));
    s.befragen(k.id, 0);
    await _zeige(t, karte());
    expect(find.descendant(of: blatt, matching: find.byType(Antwortbalken)), findsNothing, reason: 'Nach der Frage keine Knöpfe mehr');
    final antwort = s.befragungVon(k.rolle)!.antwort!;
    expect(t.widget<Text>(find.text(antwort.first)).style, MPapierSchrift.kursiv);
    expect(find.text(s.ui('ui.befragung.erledigt')), findsOneWidget);
  });

  testWidgets('Aussage im Notizbuch (Altakte): Person, Thema, Aussage in Kursive', (t) async {
    final s = gewoelbe(solo: true);
    spieleBis(s, PartyPhase.gespraeche);
    final g = s.soloGespraeche.first;
    await _zeige(t, SingleChildScrollView(child: BotSprechblase(sitzung: s, gespraech: g)));
    final blase = find.byType(BotSprechblase);
    expect(find.descendant(of: blase, matching: find.byType(MPortrait)), findsOneWidget);
    expect(find.descendant(of: blase, matching: find.text(g.thema.toUpperCase())), findsOneWidget);
    expect(t.widget<Text>(find.text(g.text)).style, MPapierSchrift.kursiv);
  });

  for (final breite in [320.0, 390.0]) {
    for (final schrift in [1.0, 2.0]) {
      testWidgets('Seiten des Abends ohne Überlauf bei $breite px und Schrift $schrift', (t) async {
        final s = neueSitzung();
        await _zeige(t, TitelBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Titel');
        spieleBis(s, PartyPhase.intro);
        await _zeige(t, IntroBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Intro');
        spieleBis(s, PartyPhase.gespraeche);
        await _zeige(t, RundeBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Rundenbeginn');
        await erzaehlerVorbei(t);
        expect(t.takeException(), isNull, reason: 'Runde');
        spieleBis(s, PartyPhase.gruppenwahl);
        await _zeige(t, GruppenwahlBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Gruppenwahl neutral');
        s.zeigeVerdeckt(s.offeneWaehler.first);
        await t.pump(const Duration(milliseconds: 500));
        expect(t.takeException(), isNull, reason: 'Stimmzettel');
        s.verdecken();
        spieleBis(s, PartyPhase.bonus, runde: 1);
        await _zeige(t, ResuemeeBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Bonus');
        spieleBis(s, PartyPhase.resuemee, runde: 1);
        await _zeige(t, ResuemeeBildschirm(sitzung: s), breite: breite, schrift: schrift);
        expect(t.takeException(), isNull, reason: 'Resümee');
        await t.pumpWidget(const SizedBox());
      });
    }
  }
}
