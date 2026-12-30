// Jeder Fund der langen Kapitel hat ein Bild, und jedes Bild gibt es wirklich.
import 'package:flutter_test/flutter_test.dart';
import 'package:mordakte/ermittlung/fundbilder.dart';
import 'package:mordakte/ermittlung/kapitel.dart';
import 'package:mordakte/ermittlung/laden.dart';
import 'package:mordakte/geschichte/schattenriss.dart';
import 'package:mordakte/handgriffe/bild/fundstuecke.dart';
import 'package:mordakte_core/mordakte_core.dart' show gestaltHoehen, propCatalog;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Kein Fund bleibt beim gelben Schild', () async {
    final alle = await Ermittlungen.verzeichnis(), fehler = <String>[];
    for (final id in [...alle.kapitel, ...alle.wartende]) {
      for (final f in (await alle.lade(id, mitgenommen: const {})).kapitel.fakten) {
        if (f.art != FaktArt.ding) continue;
        if (rissZu(f.id) case final wer?) {
          if (!schattenrisse.containsKey(wer)) fehler.add('$id: ${f.id} zeigt „$wer“, den gibt es nicht als Schattenriss');
          continue;
        }
        final bild = fundbild(f.id, akte: f.akte);
        if (bild == null) {
          fehler.add('$id: ${f.id} („${f.titel}“) braucht einen Eintrag in lib/ermittlung/fundbilder.dart');
        } else if (bild.startsWith('moebel:')) {
          final [art, ...gestalt] = bild.substring(7).split('/');
          if (!propCatalog.containsKey(art) || gestalt.any((g) => !gestaltHoehen.containsKey(g))) fehler.add('$id: ${f.id}: Möbel „$bild“ gibt es nicht');
        } else {
          final dinge = [for (final w in bild.split(' ')) w.split('#').first];
          if (dinge.length > 4) fehler.add('$id: ${f.id}: höchstens vier Dinge auf einem Bild');
          for (final w in dinge) {
            if (!fundstuecke.containsKey(w)) fehler.add('$id: ${f.id}: „$w“ ist nicht gezeichnet');
          }
        }
      }
    }
    expect(fehler, isEmpty, reason: fehler.join('\n'));
  });
}
