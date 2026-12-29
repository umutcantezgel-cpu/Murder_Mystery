// Spielt einen Abend allein bis zu einer Phase vor und schreibt den Stand so, wie ihn die App
// speichert. Damit lässt sich im Browser mitten in einen Abend springen: Inhalt der Datei als
// `localStorage`-Einträge setzen, Seite neu laden, Abend fortsetzen.
//   FALL=schlosskeller PHASE=finale RUNDE=3 ZIEL=/tmp/abend.json flutter test --no-pub tool/abend/stand_test.dart
// Der lange Abend: FASSUNG=lang (nur Akten mit Langfassung).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/abend/abend_speicher.dart';
import 'package:mordakte/party/daten.dart';
import 'package:mordakte/party/sitzung.dart';
import 'package:mordakte_core/mordakte_core.dart';

import '../../test/party_widgets/hilfe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Stand schreiben', () async {
    final e = Platform.environment, runde = e['RUNDE'];
    final daten = await PartyDaten.laden(rootBundle, fall: e['FALL'] ?? 'schlosskeller');
    // Mit den echten Würfeln: Beim Fortsetzen fallen sie aus demselben Salz noch einmal genauso.
    final s = PartySitzung(daten, salz: e['SALZ'] ?? 'abendprobe')
      ..einrichten(rollen: int.parse(e['ROLLEN'] ?? '7'), detektiv: 'w', solo: true, fassung: Abendfassung.values.byName(e['FASSUNG'] ?? 'kurz'), code: FallCode.fuerPfad(e['PFAD'] ?? daten.kanon.pfade.first, daten.kanon.pfade).code);
    spieleBis(s, PartyPhase.values.byName(e['PHASE'] ?? 'finale'), runde: runde == null ? null : int.parse(runde));
    // Lässt sich der Stand wirklich wieder aufnehmen?
    PartySitzung.fortsetzen(daten, jsonDecode(jsonEncode(s.abendstand)) as Map<String, Object?>);
    final ziel = File(e['ZIEL'] ?? '/tmp/abend.json');
    ziel.writeAsStringSync(jsonEncode({'flutter.${AbendSpeicher.schluessel}': jsonEncode(jsonEncode(s.abendstand))}));
    stdout.writeln('${daten.fall}: ${s.phase.name}, Runde ${s.runde} in ${ziel.path}');
  });
}
