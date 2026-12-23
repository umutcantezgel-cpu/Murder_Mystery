// Der Ermittlungsbogen am Bildschirm: Die Kreuze kommen aus den Funden, durchgestrichen wird
// von Hand. Wer selbst kombiniert, bekommt im Resümee keine Namen und setzt auch die Kreuze
// selbst. Beides steht im Abendstand und zählt für keine Wertung.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/l10n/gen/app_localizations_de.dart';
import 'package:mordakte/party/bildschirme/ermittlungsbogen.dart';
import 'package:mordakte/party/bildschirme/resuemee.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte/stil/stil.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';

final _de = LDe();

/// Ein Abend bis zum Ziel; [kombinieren] wie in der Einrichtung gewählt.
PartySitzung _abend(PartyPhase ziel, {bool kombinieren = false, int? runde}) {
  final s = PartySitzung(partyDaten, salz: 'bogen')
    ..einrichten(rollen: 6, detektiv: 'w', code: FallCode.fuerPfad('ahmet', partyDaten.kanon.pfade).code, kombinieren: kombinieren);
  spieleBis(s, ziel, runde: runde);
  return s;
}

/// Die Kulisse atmet immer weiter: auf das Fenster warten, nicht auf Stillstand.
Future<void> ruhe(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 700));
}

void main() {
  test('Die Kreuze sind genau die Funde, wie auf den gedruckten Indizkarten', () {
    final s = _abend(PartyPhase.anklage);
    final soll = s.spiel.ermittlung.stand(s.spiel.sichtbareFakten());
    expect(s.bogenKreuze, soll);
    expect(soll.values.expand((t) => t), isNotEmpty);
    expect(s.bogenArten, ['alibi', 'nebendelikt', 'spaetankunft', 'motiv', 'zusatzindiz', 'fundort', 'schluesselbeweis']);
    expect(() => s.bogenKreuz(s.kernverdaechtige.first, 'alibi'), throwsStateError, reason: 'Diese Kreuze setzt die App');
  });

  test('Selbst kombinieren: Das Resümee nennt weder Verdächtige noch Lage, der Bogen beginnt leer', () {
    final mit = _abend(PartyPhase.resuemee, runde: 1), ohne = _abend(PartyPhase.resuemee, runde: 1, kombinieren: true);
    expect(mit.erzaehler.where((k) => k.startsWith('resuemee.rest.')), hasLength(1));
    expect(ohne.erzaehler.where((k) => k.startsWith('resuemee.rest.') || k.startsWith('resuemee.lage.')), isEmpty);
    expect(ohne.erzaehler, [for (final k in mit.erzaehler) if (k.startsWith('resuemee.gruppe.')) k]);
    expect(ohne.bogenKreuze.values.expand((t) => t), isEmpty);
  });

  test('Kreuze und Striche überstehen das Weiterspielen am nächsten Tag und ändern keine Wertung', () {
    final s = _abend(PartyPhase.resuemee, runde: 1, kombinieren: true);
    final [a, b, ...] = s.kernverdaechtige;
    final vorher = s.spiel.sichtbareFakten();
    s
      ..bogenKreuz(a, 'motiv')
      ..bogenKreuz(b, 'alibi')
      ..bogenKreuz(b, 'alibi')
      ..bogenStreichen(b);
    final t = PartySitzung.fortsetzen(partyDaten, s.abendstand);
    expect(t.kombinieren, isTrue);
    expect(t.bogenKreuze[a], {'motiv'});
    expect(t.bogenKreuze[b], isEmpty, reason: 'Zweimal angetippt ist wieder leer');
    expect(t.bogenGestrichen, {b});
    expect(t.spiel.sichtbareFakten(), vorher);
  });

  test('Ein Abend ohne die Wahl schreibt nichts Neues in seinen Stand', () {
    final befehle = _abend(PartyPhase.resuemee, runde: 1).abendstand['befehle'] as List;
    expect(befehle.cast<Map>().where((b) => b.containsKey('kombinieren')), isEmpty);
  });

  testWidgets('Aus dem Resümee zum Bogen: Kästchen ankreuzen, Namen durchstreichen', (t) async {
    final s = _abend(PartyPhase.resuemee, runde: 1, kombinieren: true);
    await t.pumpWidget(rahmen(ResuemeeBildschirm(sitzung: s)));
    await t.pump(const Duration(seconds: 1));
    expect(find.textContaining(_de.resuemee_selbst('nein')), findsOneWidget);
    await t.ensureVisible(find.byType(ErmittlungsbogenKnopf));
    await t.tap(find.byType(ErmittlungsbogenKnopf));
    await ruhe(t);
    final p = s.kernverdaechtige.first, name = s.figurName(p);
    expect(find.text(_de.bogen_hinweis_selbst('nein')), findsOneWidget);
    final feld = find.bySemanticsLabel(_de.bogen_feld(name, s.ui('ui.druck.bogen.typ.motiv')));
    await t.ensureVisible(feld);
    await ruhe(t);
    await t.tap(feld);
    await ruhe(t);
    await t.ensureVisible(find.byKey(ValueKey('bogen-name-$p')));
    await ruhe(t);
    await t.tap(find.byKey(ValueKey('bogen-name-$p')));
    await ruhe(t);
    expect(s.bogenKreuze[p], {'motiv'});
    expect(s.bogenGestrichen, {p});
    expect(find.bySemanticsLabel(_de.bogen_gestrichen(name)), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final (breite, schrift) in [(320.0, 1.0), (320.0, 2.0), (390.0, 1.3), (900.0, 1.0)]) {
    testWidgets('Der Bogen passt: ${breite.round()} breit, Schrift $schrift', (t) async {
      t.view.physicalSize = Size(breite, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final s = _abend(PartyPhase.anklage);
      await t.pumpWidget(rahmen(MediaQuery(
        data: MediaQueryData(size: Size(breite, 800), textScaler: TextScaler.linear(schrift)),
        child: Scaffold(body: Builder(builder: (c) => MKnopf(text: 'auf', onPressed: () => zeigeErmittlungsbogen(c, s)))),
      )));
      await t.tap(find.text('auf'));
      await ruhe(t);
      expect(find.byType(ErmittlungsbogenTafel), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
