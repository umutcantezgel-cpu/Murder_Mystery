import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/game/game_view.dart';
import 'package:mordakte/game/szenen_erweiterung.dart';
import 'package:mordakte/party/karte_session.dart';
import 'package:mordakte/party/rueckblende_ansicht.dart';
import 'package:mordakte/party/rueckblende_regie.dart';
import 'package:mordakte/stil/schonung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import 'hilfe.dart';
import 'klasse_hilfe.dart';

void main() {
  test('Zeitlupe: umkehrbar, stetig und nicht länger als der gleichmäßige Zeitraffer', () {
    final s = klassenSitzung(n: 6, pfad: 'ahmet');
    addTearDown(s.dispose);
    spieleBis(s, PartyPhase.finale);
    final r = RueckblendeRegie(s.rueckblende);
    expect(r.momente.keys, RueckblendeMoment.values);
    expect(r.gesamt, lessThanOrEqualTo(r.dauer / 25));
    var vorher = -1.0;
    for (var echt = 0.0; echt <= r.gesamt; echt += 0.25) {
      final zeit = r.zeitZu(echt);
      expect(zeit, greaterThan(vorher));
      expect(r.echtZu(zeit), closeTo(echt, 1e-6));
      vorher = zeit;
    }
    expect(r.zeitZu(r.gesamt + 5), r.dauer);
    expect(r.naehe(r.momente[RueckblendeMoment.schlag]!), 1);
    expect(r.naehe(0), 0);
    expect(r.naehe(r.dauer), 0);
  });

  testWidgets('Zeitleiste: Tippen springt, am Schlag liegt das Opfer kurz darauf am Boden', (t) async {
    t.view.physicalSize = const Size(400, 800);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = klassenSitzung(n: 6, pfad: 'ahmet');
    addTearDown(s.dispose);
    spieleBis(s, PartyPhase.finale);
    await t.pumpWidget(MaterialApp(locale: const Locale('de'), home: Scaffold(body: SizedBox(height: 420, child: RueckblendeAnsicht(sitzung: s)))));
    final k = t.widget<GameView>(find.byType(GameView)).session as PartyKartenSession;
    var uhr = 0.0;
    k.testUhr = () => uhr;
    k.springe(0);
    await t.pump(const Duration(milliseconds: 50));
    final opfer = s.daten.npcKennung[s.rueckblende.hervorgehoben.firstWhere((p) => p != s.rueckblende.pfad)]!;
    expect(k.haltungVon(opfer), Koerperhaltung.steht);
    expect(k.wucht, isNull);

    final r = k.regie!, leiste = t.getRect(find.byKey(const ValueKey('rueckblende-zeitleiste')));
    final anteil = r.echtZu(r.momente[RueckblendeMoment.schlag]! + 4) / r.gesamt;
    await t.tapAt(Offset(leiste.left + 18 + (leiste.width - 36) * anteil, leiste.center.dy));
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fortschritt.value, closeTo(anteil, 0.01));
    expect(k.haltungVon(opfer), Koerperhaltung.liegt);
    expect(k.wucht?.funken, isFalse);
    expect(k.naehe, 1);

    // Mit Tasten und Controller: Pfeile spulen, Eingabe springt zum nächsten Wendepunkt.
    Focus.of(t.element(find.byKey(const ValueKey('rueckblende-zeitleiste')))).requestFocus();
    await t.pump();
    k.springe(0.5);
    await t.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fortschritt.value, closeTo(0.54, 0.01));
    await t.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fortschritt.value, closeTo(0.5, 0.01));
    k.springe(0);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fortschritt.value, closeTo([for (final m in r.momente.values) r.echtZu(m) / r.gesamt].reduce(min), 0.01));

    // Ende, dann von vorn.
    uhr = 1000;
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fertig.value, isTrue);
    k.neuStarten();
    await t.pump(const Duration(milliseconds: 50));
    expect(k.fertig.value, isFalse);
    expect(k.fortschritt.value, closeTo(0, 0.01));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Im Browser beginnt der Film erst, wenn das Haus zu sehen ist', (t) async {
    Schonung.an = true;
    addTearDown(() => Schonung.an = false);
    t.view.physicalSize = const Size(700, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final s = klassenSitzung(n: 6, pfad: 'ahmet');
    addTearDown(s.dispose);
    spieleBis(s, PartyPhase.finale);
    await t.pumpWidget(MaterialApp(locale: const Locale('de'), home: Scaffold(body: RueckblendeAnsicht(sitzung: s))));
    final ansicht = t.widget<GameView>(find.byType(GameView));
    final k = ansicht.session as PartyKartenSession;
    expect(k.wartet, isTrue);
    ansicht.onBereit!(true);
    expect(k.wartet, isFalse);
    // Muss der Ort neu entstehen (etwa in einem größeren Fenster), hält der Film wieder an.
    ansicht.onBereit!(false);
    k.springe(0);
    expect(k.wartet, isTrue);
    final stand = k.fortschritt.value;
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    k.szenenSchritt(0.05);
    expect(k.fortschritt.value, stand);
    ansicht.onBereit!(true);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
    k.szenenSchritt(0.05);
    expect(k.fortschritt.value, greaterThan(stand));
    await t.pumpWidget(const SizedBox());
  });
}
