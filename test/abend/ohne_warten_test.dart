// Ein Gast legt sein Gerät weg: Nach einer Weile bekommt der Gastgeber einen Knopf und macht ohne ihn weiter,
// beim Lesen der Rollen, beim Stimmen und beim Würfeln. Vorher drängt nichts.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/gastgeber_sitzung.dart';
import 'package:mordakte/abend/online/gastgeber_wartet.dart';
import 'package:mordakte/party/bildschirme/zug_tafel.dart';
import 'package:mordakte/party/ohne_warten.dart';
import 'package:mordakte_core/mordakte_core.dart' show Ermittlung;
import 'package:mordakte_core/runden.dart';

import '../party_widgets/hilfe.dart' show partyDaten;
import 'online_hilfe.dart';

void main() {
  const cleo = 'Cleopatra';
  final knopf = find.byType(OhneWartenKnopf);

  testWidgets('Rollen: erst nach zwei Minuten, dann geht es ohne Cleo weiter', (t) async {
    final raum = testRaum();
    starte(raum);
    raum.nachricht('g1', {'typ': 'rollenGelesen'});
    final s = GastgeberSitzung(TestAbendDienst(raum));
    await zeigeImThema(t, (c) => Scaffold(body: GastgeberRollenWarten(sitzung: s)), groesse: const Size(320, 640), schrift: 2);
    await t.pump(const Duration(seconds: 100));
    expect(knopf, findsNothing, reason: 'Wer noch liest, wird nicht gedrängt');
    await t.pump(const Duration(seconds: 25));
    expect(t.takeException(), isNull);
    expect(find.text('Ohne $cleo weiter'), findsOneWidget);
    s.vertreten();
    await t.pump();
    expect(raum.wartetAuf, isEmpty);
    expect(raum.gelesen, hasLength(2));
    expect(s.letzterFehler, isNull);
    await t.pumpWidget(const SizedBox.shrink());
    s.dispose();
  });

  testWidgets('Gruppenwahl: Sind beide getrennt, dauert es nur Sekunden', (t) async {
    final raum = testRaum();
    starte(raum);
    spieleBisPhase(raum, 'gruppenwahl');
    raum
      ..verbunden('g1', false)
      ..verbunden('g2', false);
    final s = GastgeberSitzung(TestAbendDienst(raum));
    await zeigeImThema(t, (c) => Scaffold(body: GastgeberGruppenwahl(sitzung: s)), groesse: const Size(320, 640), schrift: 2);
    expect(knopf, findsNothing);
    await t.pump(const Duration(seconds: 9));
    expect(t.takeException(), isNull);
    expect(find.text('Nicht länger warten'), findsOneWidget);
    s.vertreten();
    await t.pump();
    expect([raum.wartetAuf, s.alleGestimmt], [isEmpty, true]);
    await t.pumpWidget(const SizedBox.shrink());
    s.dispose();
  });

  testWidgets('Wurf: Der Gastgeber würfelt für den Gast', (t) async {
    final raum = testRaum();
    starte(raum);
    bisGastWurf(raum);
    final s = GastgeberSitzung(TestAbendDienst(raum));
    final vorher = raum.partieFuerGastgeber!.wuerfe.length;
    await zeigeImThema(t, (c) => Scaffold(body: ListenableBuilder(listenable: s, builder: (_, _) => s.zug?.phase == RundenZugPhase.wurf ? WuerfelTafel(sitzung: s) : const SizedBox())), groesse: const Size(320, 640));
    expect([s.darfWuerfeln, knopf.evaluate().length], [false, 0]);
    await t.pump(const Duration(seconds: 26));
    expect(t.takeException(), isNull);
    expect(find.text('Für Ben würfeln').evaluate().length + find.text('Für $cleo würfeln').evaluate().length, 1);
    s.vertreten();
    await t.pump();
    expect(raum.partieFuerGastgeber!.wuerfe, hasLength(vorher + 1));
    await t.pumpWidget(const SizedBox.shrink());
    s.dispose();
  });
}

/// Spielt bis zu einem Wurf, den ein Gast hat.
void bisGastWurf(SchlosskellerRaum raum) {
  for (var i = 0; i < 40; i++) {
    final z = raum.partieFuerGastgeber!.zug;
    if (z?.phase == RundenZugPhase.wurf && raum.wuerfelPate != 'gastgeber') return;
    schritt(raum, Ermittlung(partyDaten.kanon), 'ahmet');
  }
  fail('Kein Wurf eines Gastes');
}
