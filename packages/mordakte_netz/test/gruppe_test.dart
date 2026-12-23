import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';
import 'package:test/test.dart';

import 'relay_hilfe.dart' show warteBis;

void main() {
  late PhoenixAttrappe attrappe;
  late RelayParameter relay;
  setUp(() async {
    attrappe = await PhoenixAttrappe.starten(limitErzwingen: true);
    relay = RelayParameter(url: attrappe.url, schluessel: attrappe.schluessel);
  });
  tearDown(() => attrappe.schliessen());

  Future<Gruppe> gast(String code, String geheim, String name, {Duration frist = const Duration(seconds: 45)}) =>
      Gruppe.beitreten(code, relay: relay, geheim: geheim, profil: {'name': name}, frist: frist);
  Future<GruppenMitglied> klopft(Gruppe g) async => (await g.klopfende.firstWhere((l) => l.isNotEmpty)).first;
  Future<void> drin(Gruppe g) => g.platz.firstWhere((p) => p == GruppenPlatz.drin);

  final a = neuesGruppenGeheimnis(), b = neuesGruppenGeheimnis(), c = neuesGruppenGeheimnis();

  test('Drei Geräte: Einlass, jeder hört jeden, nichts im Klartext', () async {
    final host = await Gruppe.oeffnen(relay: relay, geheim: a, profil: {'name': 'Käthe'});
    final eins = await gast(host.code, b, 'Björn');
    final m = await klopft(host);
    expect(m.profil['name'], 'Björn');
    await eins.platz.firstWhere((p) => p == GruppenPlatz.wartet);
    host.aufnehmen(m.id);
    await drin(eins);
    final zwei = await gast(host.code, c, 'Çelik');
    host.aufnehmen((await klopft(host)).id);
    await drin(zwei);
    await warteBis(() => host.leuteJetzt.length == 2 && eins.leuteJetzt.length == 2 && zwei.leuteJetzt.length == 2);
    expect({for (final l in eins.leuteJetzt) l.profil['name']}, {'Käthe', 'Çelik'});
    expect(eins.leuteJetzt.every((l) => l.da), isTrue);

    final gehoert = <String>[];
    host.post.listen((p) => gehoert.add('host ${p.inhalt['text']}'));
    zwei.post.listen((p) => gehoert.add('zwei ${p.inhalt['text']}'));
    eins
      ..sende({'text': 'Schau, Käse!'})
      ..sende({'text': 'zweite'});
    await warteBis(() => gehoert.length == 4);
    expect(gehoert.where((g) => g.startsWith('host')), ['host Schau, Käse!', 'host zweite']);
    final klartext = attrappe.eintraege.map((e) => e.nutzlast).join();
    for (final w in ['Käse', 'Björn', 'Çelik', b]) {
      expect(klartext, isNot(contains(w)));
    }

    // Wer geht, ist sofort als weg zu sehen, sein Platz bleibt.
    await zwei.schliessen();
    await warteBis(() => host.leuteJetzt.where((l) => !l.da).length == 1);
    expect(host.leuteJetzt.length, 2);
    await eins.schliessen();
    await host.schliessen();
  });

  test('Funkloch, Neustart des Gastgebers mit demselben Code, Bekannte ohne Rückfrage', () async {
    var host = await Gruppe.oeffnen(relay: relay, geheim: a, profil: {'name': 'Käthe'});
    final code = host.code, schluessel = host.schluessel!;
    final eins = await gast(code, b, 'Björn');
    host.aufnehmen((await klopft(host)).id);
    await drin(eins);

    await attrappe.trenneAlle();
    final da = <Object?>[];
    host.post.listen((p) => da.add(p.inhalt['n']));
    await eins.verbunden.firstWhere((v) => v);
    await host.verbunden.firstWhere((v) => v);
    await warteBis(() {
      eins.sende({'n': 1});
      return da.isNotEmpty;
    });

    final bekannt = {...host.bekannt};
    await host.schliessen();
    host = await Gruppe.oeffnen(relay: relay, geheim: a, profil: {'name': 'Käthe'}, schluessel: schluessel, bekannt: bekannt);
    expect(host.code, code);
    final post = <Object?>[];
    host.post.listen((p) => post.add(p.inhalt['n']));
    await warteBis(() => host.leuteJetzt.any((l) => l.da));
    await warteBis(() {
      eins.sende({'n': 2});
      return post.contains(2);
    });
    await eins.schliessen();
    await host.schliessen();
  });

  test('Abgelehnt, voll, und der Puls trägt den Stand', () async {
    final host = await Gruppe.oeffnen(relay: relay, geheim: a, profil: {'name': 'Käthe'}, maxLeute: 2);
    final fremd = await gast(host.code, c, 'Fremd');
    host.ablehnen((await klopft(host)).id);
    await fremd.platz.firstWhere((p) => p == GruppenPlatz.abgelehnt);
    await fremd.schliessen();

    final eins = await gast(host.code, b, 'Björn', frist: const Duration(milliseconds: 900));
    host.aufnehmen((await klopft(host)).id);
    await drin(eins);
    eins.pulsInhalt = () => {'stand': 7};
    expect((await host.pulse.firstWhere((p) => p.inhalt['stand'] != null)).inhalt['stand'], 7);

    final spaet = await gast(host.code, neuesGruppenGeheimnis(), 'Spät');
    await spaet.platz.firstWhere((p) => p == GruppenPlatz.voll);
    await spaet.schliessen();
    await eins.schliessen();
    await host.schliessen();
  });
}
