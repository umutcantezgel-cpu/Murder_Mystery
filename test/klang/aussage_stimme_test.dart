import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/klang/aufnahmen.dart';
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
}
