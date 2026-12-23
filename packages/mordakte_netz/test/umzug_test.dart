import 'dart:async';

import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:test/test.dart';

void main() {
  late PhoenixAttrappe attrappe;
  late RelayParameter relay;
  setUp(() async {
    attrappe = await PhoenixAttrappe.starten(limitErzwingen: true);
    relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
  });
  tearDown(() => attrappe.schliessen());

  test('Ein Spielstand zieht um: Code, gleiche Prüfzahl, alle Stücke, nichts im Klartext', () async {
    final alt = await UmzugsSender.oeffnen(relay: relay);
    final neu = await UmzugsEmpfaenger.verbinden(alt.code, relay: relay);
    final g = (await alt.gegenueber.firstWhere((g) => g != null))!;
    expect(neu.pruefzahl, matches(RegExp(r'^\d{4}$')));
    expect(g.pruefzahl, neu.pruefzahl);

    final stand = '{"name":"Käthe Schnüffel"}' * 12000;
    final schritte = <double>[];
    final fertig = alt.senden(g, stand, fortschritt: schritte.add);
    expect(await neu.text, stand);
    await fertig;
    expect(schritte.last, 1);
    expect(schritte.length, greaterThan(2));
    expect(attrappe.eintraege.map((e) => e.nutzlast).join(), isNot(contains('Schnüffel')));
    await alt.schliessen();
    await neu.schliessen();
  });

  test('Abbruch der Verbindung mitten im Umzug: Es geht danach weiter', () async {
    final alt = await UmzugsSender.oeffnen(relay: relay);
    final neu = await UmzugsEmpfaenger.verbinden(alt.code, relay: relay);
    final g = (await alt.gegenueber.firstWhere((g) => g != null))!;
    final stand = 'x' * 400000;
    var gekappt = false;
    unawaited(alt.senden(g, stand, fortschritt: (_) {
      if (!gekappt) unawaited(attrappe.trenneAlle());
      gekappt = true;
    }));
    expect(await neu.text, stand);
    expect(gekappt, isTrue);
    await alt.schliessen();
    await neu.schliessen();
  });

  test('Fremdes Gerät ablehnen, danach kommt das eigene dran; falscher Code findet niemanden', () async {
    final alt = await UmzugsSender.oeffnen(relay: relay);
    final fremd = await UmzugsEmpfaenger.verbinden(alt.code, relay: relay);
    alt.ablehnen();
    final eigen = await UmzugsEmpfaenger.verbinden(alt.code, relay: relay);
    final g = (await alt.gegenueber.firstWhere((g) => g != null))!;
    expect(g.pruefzahl, eigen.pruefzahl);
    await alt.senden(g, 'stand');
    expect(await eigen.text, 'stand');
    await fremd.schliessen();
    await expectLater(fremd.text, throwsA(isA<AbendFehler>()));
    await expectLater(
      UmzugsEmpfaenger.verbinden('ACDEFH', relay: relay, frist: const Duration(milliseconds: 300)),
      throwsA(isA<AbendFehler>().having((e) => e.key, 'key', 'kein_raum')),
    );
    await eigen.schliessen();
    await alt.schliessen();
  });
}
