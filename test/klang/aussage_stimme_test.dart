import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
import 'package:mordakte/l10n/gen/app_localizations.dart';
import 'package:mordakte/party/bildschirme/befragung.dart';
import 'package:mordakte/party/bildschirme/gespraech_szene.dart';
import 'package:mordakte/party/bildschirme/solo_gespraeche.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/party/stimme.dart';
import 'package:mordakte_core/mordakte_core.dart';
import 'package:mordakte_core/runden.dart';

import '../party_widgets/hilfe.dart';

/// Schreibt mit, wer wann beginnt und wer verstummt.
class _Stimme extends Stimme {
  _Stimme(this.ablauf);

  final List<String> ablauf;
  Completer<bool>? _laeuft;

  @override
  bool get verfuegbar => true;

  @override
  Future<bool> sprich(String text) async => true;

  @override
  Future<bool> sprichAussage(String akte, String kennung, String text) {
    ablauf.add('$akte/$kennung');
    return (_laeuft = Completer<bool>()).future;
  }

  @override
  void stopp() {
    if (_laeuft == null) return;
    ablauf.add('still');
    _laeuft?.complete(false);
    _laeuft = null;
  }
}

void main() {
  testWidgets('Solo: Jede Figur spricht ihre Aussage, die nächste beginnt von selbst; ohne Aufnahme kein Knopf', (t) async {
    final ablauf = <String>[];
    Stimme.testStimme = () => _Stimme(ablauf);
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    final d = akteDaten('ravensmoor');
    final s = PartySitzung(d, wuerfel: const FesterWuerfel.neutral())
      ..einrichten(rollen: 4, detektiv: 'w', solo: true, code: FallCode.fuerPfad(d.kanon.pfade.first, d.kanon.pfade).code);
    spieleBis(s, PartyPhase.gespraeche);
    final [eins, zwei, drei, ...] = s.soloGespraeche;
    Aufnahmen.instanz.verzeichnis = {
      'ravensmoor': {for (final g in [eins, zwei]) g.id: Aufnahmen.pruefsumme(g.text)},
    };
    s.stimmeAn = true;
    await t.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: Scaffold(body: SoloGespraecheBildschirm(sitzung: s))));
    await erzaehlerVorbei(t);
    await t.pump();
    expect(ablauf, ['ravensmoor/${eins.id}']);

    Future<void> gehoert() async {
      final f = find.text(s.ui('ui.solo.gehoert'));
      await t.ensureVisible(f);
      await t.tap(f);
      await t.pump();
      await t.pump();
    }

    await gehoert();
    expect(ablauf, ['ravensmoor/${eins.id}', 'still', 'ravensmoor/${zwei.id}']);
    // Antippen hält an und lässt sie noch einmal sprechen.
    await t.tap(find.byIcon(Icons.stop_rounded));
    await t.pump();
    await t.tap(find.byIcon(Icons.volume_up_rounded));
    await t.pump();
    expect(ablauf.sublist(3), ['still', 'ravensmoor/${zwei.id}']);
    // Zur dritten gibt es keine Aufnahme.
    await gehoert();
    expect(drei.id, isNot(zwei.id));
    expect(find.byIcon(Icons.volume_up_rounded), findsNothing);
    expect(ablauf, hasLength(6));
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });

  testWidgets('Am breiten Bildschirm spricht nur, wer gerade dran ist, und die nächste Person folgt auf „Gehört“', (t) async {
    t.view.physicalSize = const Size(1280, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final ablauf = <String>[];
    Stimme.testStimme = () => _Stimme(ablauf);
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    final d = akteDaten('ravensmoor');
    final s = PartySitzung(d, wuerfel: const FesterWuerfel.neutral())
      ..einrichten(rollen: 4, detektiv: 'w', solo: true, code: FallCode.fuerPfad(d.kanon.pfade.first, d.kanon.pfade).code);
    spieleBis(s, PartyPhase.gespraeche);
    final liste = s.soloGespraeche.toList();
    Aufnahmen.instanz.verzeichnis = {
      'ravensmoor': {for (final g in liste) g.id: Aufnahmen.pruefsumme(g.text)},
    };
    s.stimmeAn = true;
    s.soloGespraechGelesen(liste[0].id);
    s.soloGespraechGelesen(liste[1].id);
    await t.pumpWidget(MaterialApp(theme: ThemeData.dark(), home: Scaffold(body: SoloGespraecheBildschirm(sitzung: s))));
    await erzaehlerVorbei(t);
    await t.pump(const Duration(milliseconds: 200));
    expect(ablauf, ['ravensmoor/${liste[2].id}']);
    await t.tap(find.text(s.ui('ui.solo.gehoert')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(ablauf, ['ravensmoor/${liste[2].id}', 'still', 'ravensmoor/${liste[3].id}']);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });

  testWidgets('Gespräch auf der Karte: Jede Antwort bringt die nächste Szene zu Gehör', (t) async {
    final ablauf = <String>[];
    Stimme.testStimme = () => _Stimme(ablauf);
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    final s = PartySitzung(akteDaten('ravensmoor'), wuerfel: const FesterWuerfel.neutral());
    s.einrichten(rollen: 4, detektiv: 'w', code: FallCode.fuerPfad('butler', s.kanon.pfade).code);
    spieleBis(s, PartyPhase.entscheidungen, runde: 1);
    s
      ..stimmeAn = true
      ..randgespraechBeginnen('gaertner');
    final g = s.gespraech!.gespraech;
    Aufnahmen.instanz.verzeichnis = {
      'ravensmoor': {for (final k in g.knoten.entries) 'gespraech.gaertner.${g.id}.${k.key}': Aufnahmen.pruefsumme(k.value.text)},
    };
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: L.localizationsDelegates,
      supportedLocales: L.supportedLocales,
      locale: const Locale('de'),
      home: Scaffold(body: SingleChildScrollView(child: ListenableBuilder(listenable: s, builder: (_, _) => GespraechsSzene(sitzung: s)))),
    ));
    await t.pump();
    final erste = s.gespraech!.kennung;
    expect(erste, 'gespraech.gaertner.${g.id}.${g.start}');
    s.randgespraechWaehlen(s.gespraech!.wahlen.first);
    await t.pump();
    await t.pump();
    expect(ablauf, ['ravensmoor/$erste', 'still', 'ravensmoor/${s.gespraech!.kennung}']);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });

  testWidgets('Befragung im Schlosskeller: Die Antwort spricht, sobald gefragt ist, ältere nur auf Knopfdruck', (t) async {
    final ablauf = <String>[];
    Stimme.testStimme = () => _Stimme(ablauf);
    addTearDown(() => Stimme.testStimme = null);
    addTearDown(() => Aufnahmen.instanz.verzeichnis = const {});
    // Ein zweiter gleicher Abend verrät vorab, was die Figuren antworten.
    final [s, vorab] = [for (var i = 0; i < 2; i++) neueSitzung(rollen: 4, solo: true)];
    for (final x in [s, vorab]) {
      spieleBis(x, PartyPhase.gespraeche);
    }
    final eins = s.befragungen.firstWhere((k) => k.pflicht);
    final zwei = s.befragungen.firstWhere((k) => !k.pflicht);
    s.befragen(eins.id, 0);
    for (final k in [eins, zwei]) {
      vorab.befragen(k.id, 0);
    }
    Aufnahmen.instanz.verzeichnis = {
      'schlosskeller': {for (final k in vorab.befragungen) if (k.antwort case final a?) k.id: Aufnahmen.pruefsumme(a.join(' '))},
    };
    vorab.dispose();
    s.stimmeAn = true;
    await t.pumpWidget(MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: SingleChildScrollView(child: ListenableBuilder(listenable: s, builder: (_, _) => BefragungsListe(sitzung: s, onFrage: s.befragen)))),
    ));
    await t.pump();
    expect(ablauf, isEmpty);
    expect(find.byIcon(Icons.volume_up_rounded), findsOneWidget);
    await t.ensureVisible(find.byKey(ValueKey('wahl-${zwei.id}')));
    await t.tap(find.byKey(ValueKey('wahl-${zwei.id}')));
    await t.pump();
    await t.ensureVisible(find.text(zwei.fragen.first));
    await t.tap(find.text(zwei.fragen.first));
    await t.pump();
    await t.pump();
    expect(ablauf, ['schlosskeller/${zwei.id}']);
    await t.pumpWidget(const SizedBox());
    s.dispose();
  });
}
