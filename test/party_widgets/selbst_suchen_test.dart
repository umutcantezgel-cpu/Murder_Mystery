// „Selbst nachsehen“: die Szenen in content/handgriffe/ passen zu den Akten, und
// ein selbst abgesuchtes Versteck zählt wie ein Wurf.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/handgriffe/rahmen.dart';
import 'package:mordakte/handgriffe/befragen.dart';
import 'package:mordakte/handgriffe/befragen_spiel.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte/handgriffe/handgriff.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/bildschirme/karte.dart';
import 'package:mordakte/party/bildschirme/npc_karte.dart';
import 'package:mordakte/party/bildschirme/zug_tafel.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/handarbeit.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/thema.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../handgriffe/probe.dart';
import 'hilfe.dart';

Map<String, Object?> _lies(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, Object?>;

/// Die Akte mit ihren Szenen, wie [PartyDaten.laden] sie bringt.
PartyDaten _mitHand(String fall, [Map<String, Object?>? szenen]) => PartyDaten.aus(
  (p) => _lies('content/party/$fall/$p'),
  _lies('content/scenarios/ravensmoor.json').cast<String, dynamic>(),
  fall: fall,
  basis: fall == 'schlosskeller' ? null : (p) => _lies('content/party/basis-ui/$p'),
  handarbeit: szenen ?? _lies('content/handgriffe/$fall.json'),
);

/// Sitzung im Schlosskeller, in der gleich die erste Suche der zweiten Runde gewürfelt wird.
PartySitzung _vorDemWurf(PartyDaten d, {bool gruendlich = false}) {
  final s = neueSitzung(rollen: 7, daten: d);
  spieleBis(s, PartyPhase.entscheidungen, runde: 2);
  s.schlageVor(s.laufendeEntscheidung!.optionen.firstWhere((o) => o.id == 'e2_1_ascheneimer').id);
  s.bestaetigen(gruendlich: gruendlich);
  s.aktionFertig(s.zug!.aktion);
  return s;
}

/// Runde 2 im Schlosskeller: Olli soll seine Weste zeigen, der Wurf steht an.
PartySitzung _vorOllisWeste() {
  final s = neueSitzung(rollen: 7, daten: _mitHand('schlosskeller'));
  spieleBis(s, PartyPhase.entscheidungen, runde: 2);
  while (s.laufendeEntscheidung!.id != 'e2_3') {
    s.schlageVor(s.laufendeEntscheidung!.richtig[s.spiel.pfad]!);
    s.bestaetigen();
    spieleZug(s);
  }
  s.schlageVor('e2_3_olli');
  s.bestaetigen();
  s.aktionFertig(s.zug!.aktion);
  return s;
}

/// Zwei kleine Szenen: ein offener Knopf, dann einer unter einem Tuch.
const _knoepfe = <String, Object?>{
  'stellen': {
    'e2_1_ascheneimer': [
      {'handgriff': 'nahaufnahme', 'titel': 'Eins', 'auftrag': 'Schau hin.', 'grund': 'papier', 'funde': [
        {'id': 'a', 'was': 'knopf', 'x': 50, 'y': 50, 'gross': 4, 'name': 'Ein Knopf', 'text': 'Er ist rund.'},
      ]},
      {'handgriff': 'nahaufnahme', 'titel': 'Zwei', 'auftrag': 'Schau hin.', 'grund': 'papier', 'funde': [
        {'id': 'b', 'was': 'knopf', 'x': 30, 'y': 30, 'gross': 4, 'name': 'Noch ein Knopf', 'text': 'Er ist auch rund.'},
      ]},
    ],
  },
};

/// Tippt eine Antwort an, auch wenn sie erst ins Bild gerollt werden muss.
Future<void> _tippe(WidgetTester t, String text) async {
  await t.ensureVisible(find.text(text));
  await t.pump();
  await t.tap(find.text(text));
}

Future<void> _zeige(WidgetTester t, PartySitzung s, {bool karte = false}) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: buildMordakteTheme(),
    locale: const Locale('de'),
    localizationsDelegates: L.localizationsDelegates,
    supportedLocales: L.supportedLocales,
    home: Scaffold(
      body: karte ? KartenBildschirm(sitzung: s) : SingleChildScrollView(
        child: ListenableBuilder(
          listenable: s,
          builder: (_, _) => switch (s.zug!.phase) {
            RundenZugPhase.wurf => WuerfelTafel(sitzung: s),
            _ => Wurfwort(sitzung: s, wurf: s.zug!.wurf!),
          },
        ),
      ),
    ),
  ));
  await t.pump();
}

Future<void> _oeffne(WidgetTester t) async {
  await t.ensureVisible(find.byKey(const Key('selbst-suchen')));
  await t.tap(find.byKey(const Key('selbst-suchen')));
  await warte(t);
}

Future<void> _finde(WidgetTester t, double x, double y) async {
  await t.tapAt(stelle(t, x, y));
  await warte(t);
  await t.tap(find.text('Sichern'));
  await warte(t, 10);
}

void main() {
  // Szenen dürfen vor ihrer Akte da sein; geprüft wird, was man spielen kann.
  final spielbar = {for (final a in _lies('content/party/akten.json')['akten']! as List) (a as Map)['id']};
  final akten = (_lies('content/handgriffe/index.json')['akten']! as List).cast<String>().where(spielbar.contains);

  testWidgets('Was jemand im Gespräch herzeigt, steht neben ihm auf dem Ergebnisblatt', (t) async {
    final d = _mitHand('abendfrieden'), s = neueSitzung(rollen: 7, daten: d, pfad: d.kanon.pfade.first);
    Future<void> zeige(String wahl) => t.pumpWidget(rahmen(FundKarte(sitzung: s, ziel: d.karte.ziele[wahl]!, funde: d.karte.ermittlung.aufdecken(wahl, d.kanon.pfade.first), onGelesen: () {})));
    await zeige('e1_2_hannes');
    await t.pump(const Duration(seconds: 1));
    expect(t.widget<FundBild>(find.byType(FundBild)).was, 'rezeptheft');
    // Walter erzählt nur, und ohne Szenen bleibt das Blatt wie es war.
    await zeige('e1_2_walter');
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(FundBild), findsNothing);
    final ohne = akteDaten('abendfrieden');
    expect(neueSitzung(rollen: 7, daten: ohne, pfad: ohne.kanon.pfade.first).gezeigt('e1_2_hannes'), isNull);
  });

  for (final akte in akten) {
    test('$akte: Szenen passen zu Suchen, Fakten und Zeichnungen', () {
      final d = _mitHand(akte), erm = d.karte.ermittlung, h = d.handarbeit!;
      final suchen = {for (final e in erm.entscheidungen) for (final o in e.optionen) if (!o.ziel.containsKey('person')) o.id: o};
      final personen = {for (final e in erm.entscheidungen) for (final o in e.optionen) if (o.ziel['person'] case final String p) o.id: p};
      final gespraeche = {for (final s in h.stellen) if (h.roh(s).first['handgriff'] == 'befragen') s};
      // Jede Person, zu der man gehen kann, lässt sich auch selbst fragen.
      expect(gespraeche, personen.keys.toSet());
      for (final stelle in gespraeche) {
        final s = h.roh(stelle).single;
        expect(s['person'], personen[stelle], reason: stelle);
        if (s['fund'] case final String was) expect(fundstuecke.keys, contains(was), reason: stelle);
        expect(LookDef.fromJson(renderLook(d.kanon.figur(personen[stelle]!)!)), isNotNull, reason: '$stelle: Die Person ist zu sehen');
        expect(s.text('titel'), isNotEmpty);
        expect(s.text('auftrag').length, inInclusiveRange(8, 62), reason: '$stelle: zwei Zeilen auf dem Handy');
        final spiel = Befragung(s);
        expect(spiel.schluss, isNotEmpty, reason: stelle);
        expect(spiel.schritte.length, inInclusiveRange(2, 3), reason: stelle);
        for (final schritt in spiel.schritte) {
          switch (schritt) {
            case Tontreffen(:final antworten):
              expect([for (final a in antworten) a.gut]..sort(), [0, 1, 2], reason: stelle);
            case Gesichtlesen(:final saetze, :final antwort):
              expect(saetze.length, inInclusiveRange(3, 4), reason: stelle);
              expect(saetze.where((s) => s.falsch).length, 1, reason: stelle);
              expect(saetze.every((s) => !s.falsch || s.verrat != s.miene), isTrue, reason: '$stelle: die Miene ändert sich nicht');
              expect(antwort, isNotEmpty, reason: stelle);
            case Schweigen(:final sekunden, :final bruch, :final dann):
              expect(sekunden, inInclusiveRange(4, 9), reason: stelle);
              expect([bruch, dann], everyElement(isNotEmpty), reason: stelle);
          }
        }
      }
      expect(suchen.keys, containsAll(h.stellen.where((s) => !gespraeche.contains(s))));
      // Alles, was auf der Karte liegt und nicht an einer Person steckt, geht von Hand.
      final reineSuchen = {for (final e in erm.entscheidungen) if (istSuche(e)) for (final o in e.optionen) if (suchen.containsKey(o.id)) o.id};
      expect(h.stellen.where(reineSuchen.contains).length, greaterThanOrEqualTo(reineSuchen.length - 2));
      for (final stelle in h.stellen.where((s) => !gespraeche.contains(s))) {
        for (final s in h.roh(stelle)) {
          expect(HandgriffArt.von(s['handgriff']), isNotNull, reason: stelle);
          expect(s.text('titel'), isNotEmpty);
          expect(s.text('auftrag').length, inInclusiveRange(8, 62), reason: '$stelle: zwei Zeilen auf dem Handy');
          for (final j in [s, ...s.liste('funde'), ...s.liste('dinge')]) {
            for (final f in [if (j['fakt'] case final String f) f, ...Handarbeit.ohne(j)]) {
              expect(suchen[stelle]!.fakten, contains(f), reason: '$stelle: fremder Fakt');
            }
            if (j['was'] case final String was) expect(fundstuecke.keys, contains(was), reason: stelle);
          }
        }
        for (final pfad in erm.pfade) {
          final szenen = h.szenen(stelle, (f) => erm.gibtEs(f, pfad));
          expect(szenen, isNotEmpty);
          for (final s in szenen.where((s) => s['handgriff'] == 'nahaufnahme')) {
            final funde = s.liste('funde'), ids = {for (final f in funde) f['id']};
            expect(ids.length, funde.length);
            expect(funde, isNotEmpty, reason: '$stelle in $pfad: nichts zu finden');
            for (final (i, a) in funde.indexed) {
              for (final b in funde.skip(i + 1)) {
                expect((a.zahl('x') - b.zahl('x')).abs() > 7 || (a.zahl('y') - b.zahl('y')).abs() > 7, isTrue, reason: '$stelle in $pfad: ${a['id']} auf ${b['id']}');
              }
            }
            for (final d in s.liste('dinge')) {
              if (d['ueber'] case final u?) expect(ids, contains(u), reason: '$stelle in $pfad');
            }
          }
        }
      }
    });
  }

  testWidgets('Zwei Szenen ohne Tipp: Erfolg, Fund und Nachtminuten wie beim Würfeln', (t) async {
    final s = _vorDemWurf(_mitHand('schlosskeller', _knoepfe)), minuten = s.restMinuten;
    await _zeige(t, s);
    expect(find.textContaining('Ohne Tipp wird es ein Erfolg, mit Tipp ein Teilerfolg.'), findsOneWidget);
    await _oeffne(t);
    expect(find.text('Eins'), findsOneWidget);
    await _finde(t, 50, 50);
    expect(find.text('Zwei'), findsOneWidget);
    expect(s.zug!.phase, RundenZugPhase.wurf);
    await _finde(t, 30, 30);
    expect(s.zug!.phase, RundenZugPhase.fund);
    expect(s.zug!.wurf!.vonHand, isTrue);
    expect(s.zug!.wurf!.stufe, Stufe.erfolg);
    expect(s.restMinuten - minuten, const ZugParameter().erfolgGewinn);
    expect(s.zug!.funde, isNotEmpty);
    expect(find.text('Selbst gefunden, ganz ohne Hilfe'), findsOneWidget);
    expect(t.takeException(), isNull);

    // Der gespeicherte Abend geht genau hier weiter.
    final r = PartySitzung.fortsetzen(s.daten, jsonDecode(jsonEncode(s.abendstand)) as Map<String, Object?>);
    expect(r.zug!.phase, RundenZugPhase.fund);
    expect(r.wuerfe.last.zeile, 'e2_1#1:hand=E');
    expect(r.zug!.funde.length, s.zug!.funde.length);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Mit Tipp ein Teilerfolg, gründlich ist ein Tipp frei', (t) async {
    for (final (gruendlich, stufe) in [(false, Stufe.teilerfolg), (true, Stufe.erfolg)]) {
      final s = _vorDemWurf(_mitHand('schlosskeller', _knoepfe), gruendlich: gruendlich);
      await _zeige(t, s);
      await _oeffne(t);
      await t.tap(find.byKey(const Key('handgriff-tipp')));
      await warte(t);
      await _finde(t, 50, 50);
      await _finde(t, 30, 30);
      expect(s.zug!.wurf!.stufe, stufe);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Selbst fragen auf der Karte: jeder Ton getroffen spart Nachtminuten, ein Stolperer nicht', (t) async {
    for (final daneben in [false, true]) {
      final s = neueSitzung(rollen: 7, daten: _mitHand('schlosskeller'));
      spieleBis(s, PartyPhase.entscheidungen);
      s.schlageVor('e1_1_joanna');
      s.bestaetigen();
      expect(s.gespraechsszene, isNull, reason: 'Erst hingehen, dann fragen');
      s.aktionFertig(s.zug!.aktion);
      final minuten = s.restMinuten, funde = s.letzterFund!.funde;
      await _zeige(t, s, karte: true);
      expect(find.byType(FundKarte), findsNothing);
      final spiel = t.state<BefragenState>(find.byType(Befragen)).spiel;
      final antworten = (spiel.jetzt! as Tontreffen).antworten;
      if (daneben) {
        // Am Rechner geht es auch ganz ohne Maus: Ziffer für die Antwort, Eingabetaste für weiter.
        await t.sendKeyEvent(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + antworten.indexWhere((a) => a.gut == 0)));
        await warte(t);
        await t.sendKeyEvent(LogicalKeyboardKey.enter);
      } else {
        await _tippe(t, antworten.firstWhere((a) => a.gut == 2).text);
        await warte(t);
        await t.tap(find.byKey(const Key('befragen-weiter')));
      }
      // Drei Sätze lang nur zuhören, dann den falschen antippen.
      await warte(t, 180);
      await _tippe(t, (spiel.jetzt! as Gesichtlesen).saetze.firstWhere((s) => s.falsch).text);
      await warte(t);
      await t.tap(find.byKey(const Key('befragen-weiter')));
      await warte(t);
      expect(find.textContaining('Nachtminuten'), daneben ? findsNothing : findsOneWidget);
      expect(s.gespraechsszene, isNotNull);
      await t.tap(find.byKey(const Key('befragen-zuhoeren')));
      await warte(t);
      expect(s.restMinuten - minuten, daneben ? 0 : const ZugParameter().gespraechGewinn);
      expect(find.byType(FundKarte), findsOneWidget);
      expect(s.letzterFund!.funde, funde);
      expect(t.takeException(), isNull);

      // Der gespeicherte Abend fragt nicht noch einmal.
      final r = PartySitzung.fortsetzen(s.daten, jsonDecode(jsonEncode(s.abendstand)) as Map<String, Object?>);
      expect(r.gespraechsszene, isNull);
      expect(r.restMinuten, s.restMinuten);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Selbst fragen: wer nicht mag, überspringt; ohne Szenen kommt die Aussage sofort', (t) async {
    final s = neueSitzung(rollen: 7, daten: _mitHand('schlosskeller'));
    spieleBis(s, PartyPhase.entscheidungen);
    s.schlageVor('e1_1_joanna');
    s.bestaetigen();
    s.aktionFertig(s.zug!.aktion);
    final minuten = s.restMinuten;
    await _zeige(t, s, karte: true);
    await t.tap(find.byKey(const Key('befragen-ueberspringen')));
    await warte(t);
    expect(s.restMinuten, minuten);
    expect(find.byType(FundKarte), findsOneWidget);
    await t.pumpWidget(const SizedBox());

    final ohne = neueSitzung(rollen: 7);
    spieleBis(ohne, PartyPhase.entscheidungen);
    ohne.schlageVor('e1_1_joanna');
    ohne.bestaetigen();
    ohne.aktionFertig(ohne.zug!.aktion);
    expect(ohne.gespraechsszene, isNull);
  });

  testWidgets('Eine Person bei einer Suche: fragen statt würfeln', (t) async {
    final s = _vorOllisWeste();
    expect(s.selbstFragen, isTrue);
    await _zeige(t, s);
    expect(find.textContaining('Triffst du den Ton'), findsOneWidget);
    expect(s.handfund.was, 'weste');
    s.vonHand(Stufe.erfolg);
    await warte(t);
    expect(s.gespraechsszene, isNull);
    expect(s.selbstGefragt(s.wuerfe.last), isTrue);
    expect(find.text('Selbst gefragt, jeden Ton getroffen'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Gefragt wird vor Ort, über der Karte, und zurück geht es zum Würfel', (t) async {
    final s = _vorOllisWeste();
    await _zeige(t, s, karte: true);
    await _oeffne(t);
    expect(find.byType(Befragen), findsOneWidget);
    expect(find.byType(WuerfelTafel), findsNothing);
    expect(find.byType(KartenBildschirm), findsOneWidget);
    await t.tap(find.text('Zurück'));
    await warte(t);
    expect(find.byType(Befragen), findsNothing);
    expect(find.byType(WuerfelTafel), findsOneWidget);
    expect(s.zug!.phase, RundenZugPhase.wurf);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Wer zurückgeht, kann weiter würfeln', (t) async {
    final s = _vorDemWurf(_mitHand('schlosskeller', _knoepfe));
    await _zeige(t, s);
    await _oeffne(t);
    await t.tap(find.byKey(const Key('handgriff-zurueck')));
    await warte(t);
    expect(s.zug!.phase, RundenZugPhase.wurf);
    await t.ensureVisible(find.text('Würfeln'));
    await t.tap(find.text('Würfeln'));
    await warte(t);
    expect(s.zug!.wurf!.vonHand, isFalse);
    await t.pumpWidget(const SizedBox());
  });

  test('Ohne Szenen, im Auftakt und online bleibt es beim Würfeln', () {
    expect(_vorDemWurf(partyDaten).handszenen, isEmpty);
    final s = neueSitzung(rollen: 7, daten: _mitHand('schlosskeller', _knoepfe));
    spieleBis(s, PartyPhase.entscheidungen);
    expect(s.handszenen, isEmpty);
  });
}
