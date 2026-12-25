// Zweimal schnell getippt, oder der Abend beginnt im selben Augenblick: Der Raum lehnt ab, weil er schon
// weiter ist. Das ist keine Meldung wert, die neue Ansicht zeigt es ja gleich. Bleibt der Stand, wie er war,
// sagt die Meldung weiter, woran es liegt.
import 'dart:io' show HttpOverrides;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/gast_dienst.dart';
import 'package:mordakte/abend/online/gastgeber_dienst.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte_netz/io.dart' show PhoenixAttrappe;
import 'package:mordakte_netz/mordakte_netz.dart' show RelayParameter, SpeicherAblage;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Eine Ablehnung zählt nur, wenn der Gast den neuesten Stand schon sah', () async {
    // Echte Sockets zur lokalen Attrappe (das Testgerüst sperrt HTTP sonst).
    HttpOverrides.global = null;
    SharedPreferences.setMockInitialValues({});
    final attrappe = await PhoenixAttrappe.starten();
    addTearDown(attrappe.schliessen);
    final relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
    final daten = await PartyDaten.laden(rootBundle, fall: 'ravensmoor');
    final dienst = await GastgeberDienst.neu(daten: daten, akteId: 'ravensmoor', name: 'Anna', detektiv: 'w', ablage: SpeicherAblage(), relay: relay);
    await dienst.oeffnen();
    addTearDown(dienst.schliessen);
    final gast = await GastDienst.beitreten(code: dienst.raumCode, name: 'Ben', relay: relay);
    addTearDown(() async {
      await gast.trennen();
      gast.dispose();
    });
    for (var i = 0; i < 200 && gast.daten == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    // Nichts hat sich geändert: Die Meldung kommt.
    final vorher = gast.ansicht;
    expect(await gast.ueberholt('game_running', vorher, frist: const Duration(milliseconds: 100)), isFalse);

    // Der neue Stand ist unterwegs und kommt gleich danach an: keine Meldung.
    final wunsch = gast.befehl({'typ': 'wunsch', 'rolle': daten.kanon.figuren.first['id']});
    expect(await gast.ueberholt('already_voted', vorher, frist: const Duration(seconds: 5)), isTrue);
    expect(await wunsch, isNull);

    // Andere Gründe sagt sie immer, auch wenn sich seitdem etwas getan hat.
    expect(await gast.ueberholt('zeitueberschreitung', vorher), isFalse);
    expect(await gast.ueberholt('not_ready', vorher), isFalse);
  });
}
