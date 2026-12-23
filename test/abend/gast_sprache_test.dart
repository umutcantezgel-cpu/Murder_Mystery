// Ein Gast liest den Abend in der Sprache des Gastgebers: Rollen, Fragen und Funde kommen fertig von
// dort, die Oberfläche und die Akte ziehen nach. Danach gilt wieder die eigene Sprache.
import 'dart:io' show HttpOverrides;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/online/gast_dienst.dart';
import 'package:mordakte/abend/online/gastgeber_dienst.dart';
import 'package:mordakte/l10n/sprache.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte_netz/mordakte_netz.dart' show RelayParameter, SpeicherAblage;
import 'package:mordakte_netz/io.dart' show PhoenixAttrappe;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sprache.value = 'de');

  for (final (gastgeber, geraet) in [('de', 'en'), ('en', 'de')]) {
    test('Gastgeber $gastgeber, Handy $geraet: Der Gast liest $gastgeber und danach wieder $geraet', () async {
      // Echte Sockets zur lokalen Attrappe (das Testgerüst sperrt HTTP sonst).
      HttpOverrides.global = null;
      SharedPreferences.setMockInitialValues({});
      final attrappe = await PhoenixAttrappe.starten();
      addTearDown(attrappe.schliessen);
      final relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
      sprache.value = gastgeber;
      final daten = await PartyDaten.laden(rootBundle, fall: 'ravensmoor');
      final dienst = await GastgeberDienst.neu(daten: daten, akteId: 'ravensmoor', name: 'Anna', detektiv: 'w', ablage: SpeicherAblage(), relay: relay);
      await dienst.oeffnen();
      addTearDown(dienst.schliessen);

      sprache.value = geraet;
      final gast = await GastDienst.beitreten(code: dienst.raumCode, name: 'Ben', relay: relay);
      for (var i = 0; i < 200 && gast.daten == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(sprache.value, gastgeber);
      expect(gast.daten!.kanon.fall['untertitel'], daten.kanon.fall['untertitel']);

      await gast.trennen();
      gast.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(sprache.value, geraet);
    });
  }
}
