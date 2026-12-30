// Am Treffpunkt: Die Gäste sehen, was der Gastgeber aufschlagen will, und er sieht, worauf sie Lust haben.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/gemeinsam/runde.dart';
import 'package:mordakte_core/mordakte_core.dart' show LookDef;
import 'package:mordakte_netz/io.dart';
import 'package:mordakte_netz/mordakte_netz.dart';

void main() {
  test('Vorhaben und Wünsche kommen an, auch bei Nachzüglern, und sind mit dem Aufschlagen erledigt', () async {
    final relais = await PhoenixAttrappe.starten();
    final relay = RelayParameter(url: relais.url, schluessel: relais.schluessel);
    Future<void> bis(bool Function() da) async {
      for (var i = 0; i < 200 && !da(); i++) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
      expect(da(), isTrue);
    }

    const look = LookDef();
    final ben = Ermittlungsrunde(await Gruppe.oeffnen(relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil('Ben', look)), name: 'Ben', look: look);
    Future<Ermittlungsrunde> kommt(String name) async {
      final r = Ermittlungsrunde(await Gruppe.beitreten(ben.gruppe.code, relay: relay, geheim: neuesGruppenGeheimnis(), profil: Ermittlungsrunde.profil(name, look)), name: name, look: look);
      await bis(() => ben.gruppe.klopfendeJetzt.isNotEmpty);
      ben.gruppe.aufnehmen(ben.gruppe.klopfendeJetzt.first.id);
      await bis(() => ben.mitspieler.any((m) => m.name == name && m.da) && r.gruppe.platzJetzt == GruppenPlatz.drin);
      return r;
    }

    final mira = await kommt('Mira');
    ben.plane('vogelfrei');
    mira.plane('alibi');
    await bis(() => mira.vorhaben == 'vogelfrei');
    expect(ben.vorhaben, 'vogelfrei', reason: 'Nur wer die Runde eröffnet hat, sucht aus');

    final ole = await kommt('Ole');
    await bis(() => ole.vorhaben == 'vogelfrei');
    mira.wuensche('alibi');
    ole.wuensche('bunterabend');
    await bis(() => ben.wunschliste.length == 2 && ole.wunschliste.containsKey('alibi'));
    mira.wuensche('bunterabend');
    await bis(() => ben.wunschliste['bunterabend']?.length == 2);
    expect(ben.wunschliste.keys.single, 'bunterabend');
    ole.wuensche(null);
    await bis(() => ben.wunschliste['bunterabend']?.length == 1);

    ben.beginne(RundenKapitel.spiel('bunterabend'));
    await bis(() => mira.kapitel?.id == 'bunterabend');
    expect(mira.wunsch, isNull);
    expect(ben.wunschliste, isEmpty);
    for (final r in [ole, mira, ben]) {
      await r.verlassen();
    }
    await relais.schliessen();
  });
}
