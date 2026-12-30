// Was von einem Handgriff in der Welt bleibt: Jeder Eintrag gehört zu einem Handgriff, den es gibt, ist gezeichnet
// und steht im Haus. Und was man findet, steigt als Foto auf.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/bleibt.dart';
import 'package:mordakte/ermittlung/karte.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/ermittlung/stand.dart';
import 'package:mordakte/game/scene/kleintiere.dart';
import 'package:mordakte/game/szenen_erweiterung.dart' show SzenenPose;
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Was bleibt, gehört zu einem Handgriff, ist gezeichnet und steht im Haus', () async {
    final alle = await Ermittlungen.verzeichnis();
    for (final MapEntry(key: kapitel, value: liste) in bleibendes.entries) {
      final g = await alle.lade(kapitel, mitgenommen: const {});
      final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
      // Die Tiere im Freien und die Ente im Becken sind immer da, und was mit `!` beginnt, bis der Handgriff getan ist.
      expect(karte.kleines.where((k) => !k.id.startsWith('tier/') && !RegExp('^(umbau|!|/)').hasMatch(k.id)), isEmpty, reason: '$kapitel: Vorher steht noch nichts da');
      final griffe = {
        for (final s in g.kapitel.stellen) ...{'stelle:${s.id}', for (final h in s.handgriffe) 'griff:${s.id}.${h.id}'},
        for (final e in g.kapitel.ereignisse) 'ereignis:${e.id}',
        for (final v in g.kapitel.verhoere) 'verhoer:${v.id}',
      };
      // Mehreres kann mit demselben Ereignis verschwinden, darum erst einmal alles zählen.
      for (final b in liste.where((b) => b.nach.startsWith('!'))) {
        expect(karte.kleines.where((k) => k.id.startsWith('${b.nach}/${b.was}/')).length, b.zahl, reason: '$kapitel: ${b.was} hat keinen Platz');
      }
      for (final b in liste) {
        if (b.nach.isEmpty) continue;
        final weg = b.nach.startsWith('!'), griff = b.nach.substring(weg ? 1 : 0);
        expect(griffe, contains(griff), reason: kapitel);
        expect(Kleintiere.arten.contains(b.was) || fundstuecke.containsKey(b.was), isTrue, reason: '$kapitel: ${b.was} ist nicht gezeichnet');
        int da() => karte.kleines.where((k) => k.id.startsWith('${b.nach}/${b.was}/')).length;
        stand.merke(griff);
        expect(da(), weg ? 0 : b.zahl, reason: '$kapitel: ${b.was} ${weg ? 'bleibt liegen' : 'hat keinen Platz'}');
      }
      for (final k in karte.kleines) {
        expect(g.daten.kanon.graph.raumAn(k.x, k.y), isNotNull, reason: '$kapitel: ${k.id} steht in keinem Raum');
        expect(k.aktion, isNull, reason: 'Es ist nur zum Ansehen da');
      }
      await karte.dispose();
      stand.dispose();
    }
  });

  test('Beim Untersuchen nimmt man die Lupe, und jeder Fund steigt mit seinem Foto auf', () async {
    final g = await (await Ermittlungen.verzeichnis()).lade('geschichte_01', mitgenommen: const {});
    final stand = ErmittlungsStand(g.kapitel, mitgebracht: g.mitgebracht), karte = ErmittlungsKarte(g.daten, stand, onZiel: ({stelle, person}) {});
    addTearDown(karte.dispose);
    final tisch = g.kapitel.stellen.firstWhere((s) => s.id == 'dein_schreibtisch');
    karte.versetze(tisch.platz);
    expect(karte.figurenPose, isNull);
    karte.halte(still: true, stelle: tisch);
    expect(karte.figurenPose, SzenenPose.suchen);
    karte.halte(still: false);
    expect(karte.figurenPose, isNull);

    expect(karte.ausgang, isNull);
    final fakt = {for (final f in g.kapitel.fakten) f.id: f};
    karte.feiere([fakt['f_ausweis']!], const Offset(4.5, 4.5));
    expect((karte.ausgang!.nummer, karte.ausgang!.fotos.length, karte.ausgang!.person), (1, 1, false));
    // Wer etwas erzählt bekommt, steckt ein Notizblatt ein; ein bloßer Gedanke fliegt nirgendwohin.
    karte.feiere([fakt['f_klavier']!], const Offset(4.5, 4.5));
    expect((karte.ausgang!.nummer, karte.ausgang!.person), (2, true));
    karte.feiere([fakt['f_nur_halb']!], const Offset(4.5, 4.5));
    expect(karte.ausgang!.nummer, 2);
  });
}
